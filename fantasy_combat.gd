extends RefCounted

const Power := preload("res://fantasy_power.gd")
const Lan := preload("res://lan_session.gd")

class Shot:
	var owner
	var ally_target
	var position: Vector2
	var direction: Vector2
	var remaining: float
	var damage: int
	var wave: bool
	var age := 0.0
	var charge: float
	var healed := false
	var hit: Array = []

	func _init(fighter, heading: Vector2, range_limit: float, amount: int, energy := 0.0) -> void:
		owner = fighter
		position = fighter.position + heading * 11.0
		direction = heading
		remaining = range_limit
		damage = amount
		charge = energy
		wave = energy > 0.0

var shots: Array[Shot] = []
var effects: Array[Dictionary] = []
var judgments: Array[Dictionary] = []
var realm := false


func reset() -> void:
	shots.clear()
	effects.clear()
	judgments.clear()
	realm = false


func tick_effects(delta: float) -> void:
	for index in range(effects.size() - 1, -1, -1):
		effects[index].left -= delta
		if effects[index].left <= 0.0:
			effects.remove_at(index)


func clip_pose(fighter, aim: Vector2, kind: int, duration: float, distance: float, end := Vector2.ZERO) -> void:
	effects.append({"kind": kind, "at": fighter.position, "heading": aim, "left": duration,
		"length": duration, "size": distance, "end": end})


func advance(battle, fighter, delta: float) -> void:
	var power: Power = fighter.fantasy
	power.ward_cooldown = _down(power.ward_cooldown, delta)
	power.blink_cooldown = _down(power.blink_cooldown, delta)
	power.attack_left = _down(power.attack_left, delta * battle._fantasy_attack_rate(fighter))
	if power.grace_left <= 0.0:
		return
	power.grace_tick += minf(power.grace_left, delta)
	while power.grace_tick >= 0.999999:
		power.grace_tick -= 1.0
		for ally in battle._fantasy_allies(fighter):
			if fighter.position.distance_squared_to(ally.position) <= Power.FIELD_RADIUS * Power.FIELD_RADIUS:
				_heal(battle, ally, Power.GRACE_HEAL)
	power.grace_left = _down(power.grace_left, delta)
	if power.grace_left == 0.0:
		fighter.position = _land(battle, fighter, fighter.position)


func _down(seconds: float, delta: float) -> float:
	return 0.0 if seconds <= delta + 0.000001 else seconds - delta


func control(battle, fighter, other, move: Vector2, attack_action: StringName, skill: int, delta: float) -> void:
	var power: Power = fighter.fantasy
	fighter.pose_time += delta
	fighter.walking = false
	if fighter.health <= 0 or fighter.stun_left > 0.0 or fighter.knockback_ticks > 0:
		power.held = 0.0
		power.released_charge = 0.0
		battle._advance_knockback(fighter, other)
		return
	if not move.is_zero_approx():
		fighter.facing = move.normalized()
	if fighter.summon_owner == null and (battle._wking_extra_inputs(fighter) & Lan.WKING_BLINK) != 0 and power.blink_cooldown == 0.0:
		_blink(battle, fighter)
	match skill:
		0:
			if power.ward_cooldown == 0.0:
				cast_ward(battle, fighter)
		1:
			if power.grace_left == 0.0:
				power.grace_left = Power.GRACE_SECONDS
				power.grace_tick = 0.0
				clip_pose(fighter, fighter.facing, Power.Cue.GRACE, 0.75, Power.FIELD_RADIUS)
		2:
			if not power.spent:
				power.spent = true
				power.held = 0.0
				cast_judgment(battle, fighter, true)
	var held: bool = battle._attack_held(fighter, attack_action)
	var pressed: bool = battle._attack_pressed(fighter, attack_action)
	if power.stance:
		if held:
			power.held += delta * battle._fantasy_attack_rate(fighter)
		elif power.held > 0.0:
			power.released_charge = power.held
			power.held = 0.0
		elif pressed and power.attack_left == 0.0:
			sword(battle, fighter, other, 0.0)
		if power.released_charge > 0.0 and power.attack_left == 0.0:
			sword(battle, fighter, other, power.released_charge)
			power.released_charge = 0.0
	elif (held or pressed) and power.attack_left == 0.0:
		_swing(fighter, 0.24)
		cast_orb(battle, fighter)
	fighter.attack_tick = -1 if power.attack_left == 0.0 else (0 if power.attack_left > 0.18 else 7)
	var previous: Vector2 = fighter.position
	battle._translate(fighter, other, move * Power.MOVE_SPEED * battle._movement_scale(fighter) * delta)
	fighter.walking = not previous.is_equal_approx(fighter.position)


func cast_ward(battle, fighter) -> void:
	fighter.fantasy.ward_cooldown = Power.WARD_SECONDS
	for ally in battle._fantasy_allies(fighter):
		ally.fantasy_boost = Power.WARD_SECONDS
		ally.fantasy_shield = roundi(ally.max_health * Power.SHIELD_SHARE)
		clip_pose(ally, ally.facing, Power.Cue.WARD, 0.62, 41.0)


func _swing(fighter, recovery: float) -> void:
	var power: Power = fighter.fantasy
	var style := power.combo
	power.combo = (style + 1) % 3
	power.attack_left = recovery
	clip_pose(fighter, fighter.facing, style, 0.22 if not power.stance else 0.30, 27.0 if not power.stance else 49.0)


func sword(battle, fighter, other, held_for: float) -> void:
	_swing(fighter, 0.28)
	if held_for >= Power.CHARGE_THRESHOLD:
		shots.append(Shot.new(fighter, fighter.facing, 72.0 + 112.0 * held_for,
			Power.BLADE_DAMAGE + roundi(8.0 * held_for), held_for))
		return
	var hit := false
	for target in battle._combat_targets(other):
		if battle._fantasy_allied(fighter, target):
			continue
		var offset: Vector2 = target.position - fighter.position
		if offset.length_squared() <= 55.0 * 55.0 and offset.normalized().dot(fighter.facing) >= 0.22 and battle.cover.first_hit(fighter.position, target.position) == null:
			battle._receive_push_hit(fighter, target, fighter.facing, Power.BLADE_DAMAGE)
			clip_pose(target, fighter.facing, Power.Cue.IMPACT, 0.31, 34.0)
			hit = true
	battle.cover.strike(fighter.position, fighter.facing, 54.0, 0.22, Power.BLADE_DAMAGE, fighter.half_damage)
	if hit:
		_heal(battle, fighter, Power.ORB_HEAL)


func cast_orb(battle, fighter) -> void:
	var orb := Shot.new(fighter, fighter.facing, 245.0, Power.ORB_DAMAGE)
	orb.ally_target = _select_orb_ally(battle, fighter, orb.position)
	shots.append(orb)


func _select_orb_ally(battle, owner, at: Vector2):
	var best = null
	var score := INF
	for ally in battle._fantasy_allies(owner):
		if owner == ally:
			continue
		var distance := at.distance_squared_to(ally.position)
		# The map diagonal is smaller than the penalty for targeting full health.
		var candidate := distance + (0.0 if ally.health < ally.max_health else 10000000.0)
		if candidate < score:
			best = ally
			score = candidate
	return best


func step_shots(battle, delta: float) -> void:
	for index in range(shots.size() - 1, -1, -1):
		var shot := shots[index]
		shot.age += delta
		if shot.ally_target != null:
			if shot.ally_target.health <= 0 or not battle._fantasy_allied(shot.owner, shot.ally_target):
				shot.ally_target = _select_orb_ally(battle, shot.owner, shot.position)
			if shot.ally_target == null or _step_healing_orb(battle, shot, delta):
				shots.remove_at(index)
			continue
		var distance := minf(shot.remaining, delta * (370.0 if shot.wave else 310.0))
		var next := shot.position + shot.direction * distance
		var wall = battle.cover.first_hit(shot.position, next, 4.0)
		var first: float = 2.0 if wall == null else wall.fraction
		var width := Power.wave_half_width(shot.charge) if shot.wave else 0.0
		if battle._willow_intercepts(shot.owner, shot.position, next, 12.0 if shot.wave else 4.0, minf(first, 1.0), width):
			shots.remove_at(index)
			continue
		var contact = null
		var recipients: Array = battle._combat_targets(battle._opponent_of(shot.owner))
		if not shot.wave:
			recipients.append_array(battle._fantasy_allies(shot.owner))
		for target in recipients:
			if target == shot.owner or shot.hit.has(target):
				continue
			if shot.wave:
				var offset: Vector2 = target.position - shot.position
				var forward := offset.dot(shot.direction)
				var padding := 5.0 * float(battle._body_scale(target))
				if forward < -padding or forward > distance + Power.WAVE_DEPTH + padding:
					continue
				if wall != null and forward >= first * distance:
					continue
				if absf(offset.dot(shot.direction.orthogonal())) <= Power.wave_half_width(shot.charge) + padding:
					_hit_shot(battle, shot, target)
				continue
			var near := Geometry2D.get_closest_point_to_segment(target.position, shot.position, next)
			var size := 13.0 * float(battle._body_scale(target))
			if target.position.distance_squared_to(near) > size * size:
				continue
			var fraction := shot.position.distance_to(near) / maxf(0.01, distance)
			if fraction >= first:
				continue
			first = fraction
			contact = target
		if contact != null:
			_hit_shot(battle, shot, contact)
		elif wall != null and shot.damage > 0:
			battle.cover.damage(wall.obstacle, shot.damage, shot.owner.half_damage)
		if contact != null or wall != null or not battle.cover.bounds.grow(9.0).has_point(next) or distance >= shot.remaining:
			shots.remove_at(index)
			continue
		shot.remaining -= distance
		shot.position = next


func _step_healing_orb(battle, shot: Shot, delta: float) -> bool:
	var target = shot.ally_target
	var offset: Vector2 = target.position - shot.position
	var arrived := offset.length() <= 12.0 + 330.0 * delta or shot.age >= 3.5
	var next := shot.position + offset.normalized() * 330.0 * delta
	if battle._willow_intercepts(shot.owner, shot.position, target.position if arrived else next, 4.0):
		return true
	if arrived:
		_hit_shot(battle, shot, target)
		return true
	shot.direction = offset.normalized()
	shot.position = next
	return false


func _hit_shot(battle, shot: Shot, target) -> void:
	shot.hit.append(target)
	var friendly: bool = battle._fantasy_allied(shot.owner, target)
	clip_pose(target, shot.direction, Power.Cue.HEAL if friendly else Power.Cue.IMPACT, 0.32, 31.0 if shot.wave else 21.0)
	if friendly:
		_heal(battle, target, Power.ORB_HEAL)
	elif shot.damage > 0:
		battle._receive_push_hit(shot.owner, target, shot.direction, shot.damage)
		if not shot.healed:
			shot.healed = true
			_heal(battle, shot.owner, Power.ORB_HEAL)
	else:
		battle._register_combat_feedback(target, shot.owner, 4, false)


func _heal(battle, ally, share: float) -> void:
	var new_health := mini(ally.max_health, ally.health + roundi(ally.max_health * share))
	if ally.health > 0 and new_health > ally.health:
		ally.health = new_health
		clip_pose(ally, Vector2.UP, Power.Cue.HEAL, 0.36, 24.0)


func cast_judgment(battle, fighter, transform: bool) -> void:
	judgments.append({"owner": fighter, "left": Power.DROP_TIME, "transform": transform})
	battle.queue_redraw()


func step_judgments(battle, delta: float) -> void:
	for index in range(judgments.size() - 1, -1, -1):
		var strike := judgments[index]
		strike.left -= delta
		if strike.left > 0.000001:
			continue
		judgments.remove_at(index)
		var owner = strike.owner
		realm = true
		if strike.transform:
			owner.fantasy.stance = true
			owner.fantasy.attack_left = 0.0
			owner.fantasy.held = 0.0
		battle.get_node("Arena").set_fantasy_realm(true)
		var center: Vector2 = battle.cover.bounds.get_center()
		effects.append({"kind": Power.Cue.JUDGMENT, "at": center, "heading": Vector2.UP, "left": 1.25,
			"length": 1.25, "size": 174.0, "end": Vector2.ZERO})
		for target in battle._fantasy_enemies(owner):
			battle._apply_damage(target, roundi(target.max_health * Power.ULTIMATE_DAMAGE), owner, true)
			clip_pose(target, center.direction_to(target.position), Power.Cue.IMPACT, 0.47, 49.0)
		battle._start_dorm_shake(Vector2(0.55, 1.0).normalized(), 10.0, 0.44)
		battle.hitstop_ticks = maxi(battle.hitstop_ticks, 7)


func _blink(battle, fighter) -> void:
	var bounds: Rect2 = battle.cover.bounds.grow(-Power.BODY * 0.5 - 1.0)
	var origin: Vector2 = fighter.position
	var heading: Vector2 = fighter.facing
	var x := INF if absf(heading.x) < 0.001 else ((bounds.end.x if heading.x > 0.0 else bounds.position.x) - origin.x) / heading.x
	var y := INF if absf(heading.y) < 0.001 else ((bounds.end.y if heading.y > 0.0 else bounds.position.y) - origin.y) / heading.y
	var destination := _land(battle, fighter, origin + heading * maxf(0.0, minf(x, y)))
	clip_pose(fighter, heading, Power.Cue.BLINK, 0.54, 42.0, destination)
	fighter.position = destination
	fighter.fantasy.blink_cooldown = Power.BLINK_COOLDOWN


func _land(battle, fighter, target: Vector2) -> Vector2:
	var bounds: Rect2 = battle.cover.bounds.grow(-Power.BODY * 0.5 - 1.0)
	for radius in range(0, 177, 4):
		for index in range(1 if radius == 0 else 16):
			var point := (target + Vector2.from_angle(index * TAU / 16.0) * radius).clamp(bounds.position, bounds.end)
			if not battle.cover.is_clear(point, Power.BODY * 0.5):
				continue
			if battle._fantasy_landing_clear(fighter, point):
				return point
	return fighter.position
