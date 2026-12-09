extends RefCounted

const Power := preload("res://liujing_power.gd")
const SPEED := 145.0

enum ShotKind { SLOW_ORB, WAVE }
enum Cue { SLASH, SUMMON, RETURN, IMPACT, FLOW, DISMISS, SEVER, GATE, HEAL }

class Projectile:
	var owner
	var target
	var position: Vector2
	var direction: Vector2
	var elapsed := 0.0
	var kind: ShotKind

	func _init(source, victim, origin: Vector2, type: ShotKind) -> void:
		owner = source
		target = victim
		position = origin
		direction = origin.direction_to(victim.position)
		kind = type

class Sequence:
	var owner
	var target
	var elapsed := 0.0
	var beat := 0
	var total := 0
	var center: Vector2
	var offset: Vector2
	var owner_home: Vector2
	var target_home: Vector2
	var owner_heading: Vector2
	var target_heading: Vector2

	func _init(source, victim, home_center: Vector2, domain: int) -> void:
		owner = source
		target = victim
		owner_home = owner.position
		target_home = target.position
		owner_heading = owner.facing
		target_heading = target.facing
		offset = Vector2(0, 2048.0 * domain)
		center = home_center + offset
		owner.position = center + Vector2(-64, 17)
		target.position = center + Vector2(64, 17)
		owner.facing = Vector2.RIGHT
		target.facing = Vector2.LEFT
		for fighter in [owner, target]:
			fighter.liujing_domain = domain
			fighter.walking = false

	func restore() -> void:
		owner.position = owner_home
		target.position = target_home
		owner.facing = owner_heading
		target.facing = target_heading
		owner.liujing_domain = 0
		target.liujing_domain = 0

var realm := false
var realm_age := 0.0
var shots: Array[Projectile] = []
var combos: Array[Sequence] = []
var cues: Array[Dictionary] = []
var next_domain := 1


func reset() -> void:
	realm = false
	realm_age = 0.0
	shots.clear()
	combos.clear()
	cues.clear()
	next_domain = 1


func advance(fighter, delta: float, bonus: float) -> void:
	var power: Power = fighter.liujing
	power.summon_left = _down(power.summon_left, delta)
	power.combo_left = _down(power.combo_left, delta)
	power.attack_left = _down(power.attack_left, delta * bonus * (Power.FLOW_SPEED if power.flow else 1.0))


func _down(value: float, delta: float) -> float:
	return 0.0 if value <= delta + 0.000001 else value - delta


func control(battle, fighter, other, move: Vector2, attack: StringName, skill: int, delta: float) -> void:
	var power: Power = fighter.liujing
	fighter.pose_time += delta
	fighter.walking = false
	if fighter.health <= 0 or fighter.stun_left > 0.0 or fighter.knockback_ticks > 0:
		power.held_left = 0.0
		_return_sword(fighter)
		battle._advance_knockback(fighter, other)
		return
	if fighter.liujing_domain != 0:
		return
	if not move.is_zero_approx():
		fighter.facing = move.normalized()
	match skill:
		0:
			summon(battle, fighter)
		1:
			if power.combo_left == 0.0:
				cast_combo(battle, fighter, other)
				if fighter.liujing_domain != 0:
					return
		2:
			if not power.used_ultimate:
				enter_flow(battle, fighter)
	var held: bool = battle._attack_held(fighter, attack)
	var pressed: bool = battle._attack_pressed(fighter, attack)
	if held:
		power.held_left += delta
		if power.held_left >= Power.HOLD_TIME:
			_step_flying_sword(battle, fighter, other, delta)
	elif power.held_left > 0.0 or pressed:
		if power.held_left >= Power.HOLD_TIME:
			_return_sword(fighter)
		elif power.attack_left == 0.0:
			if power.flow:
				_cast_wave(battle, fighter, other)
			else:
				slash(battle, fighter, other)
		power.held_left = 0.0
	fighter.attack_tick = (2 if power.attack_left > Power.BASIC_RECOVERY * 0.73 else 7) if power.attack_left > 0.0 else -1
	var previous: Vector2 = fighter.position
	battle._translate(fighter, other, move * SPEED * battle._movement_scale(fighter) * (Power.FLOW_SPEED if power.flow else 1.0) * delta)
	fighter.walking = not previous.is_equal_approx(fighter.position)


func slash(battle, fighter, other) -> void:
	fighter.liujing.attack_left = Power.BASIC_RECOVERY
	_cue(Cue.SLASH, fighter.position, fighter.facing, 0.27)
	for target in battle._combat_targets(other):
		var offset: Vector2 = target.position - fighter.position
		if offset.length_squared() <= 53.0 * 53.0 and offset.normalized().dot(fighter.facing) >= 0.20 and battle.cover.first_hit(fighter.position, target.position) == null:
			battle._receive_push_hit(fighter, target, fighter.facing, Power.SLASH_DAMAGE)
			_cue(Cue.IMPACT, target.position, fighter.facing, 0.32)
	battle.cover.strike(fighter.position, fighter.facing, 52.0, 0.2, Power.SLASH_DAMAGE, fighter.half_damage)


func sword_target(fighter):
	return fighter.liujing.sword_target.get_ref() if fighter.liujing.sword_target != null else null


func sword_offset(age: float) -> Vector2:
	var turn := age * 6.4
	return Vector2(cos(turn) * 23.0, sin(turn) * 12.0 - 5.0)


func _step_flying_sword(battle, fighter, other, delta: float) -> void:
	var power: Power = fighter.liujing
	var target = sword_target(fighter)
	if target == null or target.health <= 0 or target.liujing_domain != fighter.liujing_domain:
		var targets: Array = battle._combat_targets(other)
		target = null
		for candidate in targets:
			if candidate.liujing_domain == fighter.liujing_domain and not battle._fantasy_allied(fighter, candidate):
				target = candidate
				break
		if target == null:
			power.sword_target = null
			return
		power.sword_target = weakref(target)
		power.sword_age = 0.0
		power.sword_next = 0.18
		_cue(Cue.GATE, fighter.position, fighter.facing, 0.30)
		_cue(Cue.GATE, target.position, fighter.facing, 0.42)
	power.sword_age += delta
	power.sword_next -= delta
	if power.sword_next > 0.000001:
		return
	power.sword_next += Power.FLIGHT_INTERVAL
	var heading := -sword_offset(power.sword_age).normalized()
	battle._apply_damage(target, Power.FLIGHT_DAMAGE, fighter)
	_cue(Cue.SEVER, target.position, heading, 0.41)


func _return_sword(fighter) -> void:
	var target = sword_target(fighter)
	if target == null:
		return
	if target.liujing_domain == fighter.liujing_domain:
		var origin: Vector2 = target.position + sword_offset(fighter.liujing.sword_age)
		_cue(Cue.RETURN, origin, fighter.facing, 0.24, fighter.position)
	fighter.liujing.sword_target = null


func summon(battle, fighter) -> void:
	var power: Power = fighter.liujing
	if power.summon_left > 0.0:
		return
	var count := 0
	for unit in battle.royal_allies:
		if unit.liujing_companion and unit.health > 0:
			count += 1
	if count >= Power.MAX_COMPANIONS:
		return
	var ally = battle._spawn_liujing_companion(fighter)
	if ally == null:
		return
	power.summon_left = Power.SUMMON_COOLDOWN
	var before: int = fighter.health
	_heal(fighter, Power.COMPANION_HEAL)
	_cue(Cue.SUMMON, ally.position, fighter.facing, 0.82)
	if fighter.health > before:
		_cue(Cue.HEAL, fighter.position, Vector2.UP, 0.62)


func dismiss(ally) -> void:
	_cue(Cue.DISMISS, ally.position, Vector2.UP, 0.44)


func advance_companion(battle, ally, delta: float) -> void:
	ally.pose_time += delta
	ally.liujing_companion_next -= delta
	if ally.liujing_companion_next > 0.000001:
		return
	ally.liujing_companion_next += Power.COMPANION_INTERVAL
	var other = _pick(battle, battle._opponent_of(ally))
	if other == null:
		return
	ally.facing = ally.position.direction_to(other.position)
	shots.append(Projectile.new(ally, other, ally.position + ally.facing * 9.0, ShotKind.SLOW_ORB))
	_cue(Cue.IMPACT, ally.position, ally.facing, 0.20)


func _pick(battle, preferred):
	var targets: Array = battle._combat_targets(preferred)
	if targets.is_empty():
		return null
	return targets[battle.battle_rng.randi_range(0, targets.size() - 1)]


func cast_combo(battle, fighter, target) -> void:
	if (fighter.liujing.combo_left > 0.0 or target.health <= 0 or target.liujing_domain != 0
			or battle._fantasy_allied(fighter, target) or (target.willow != null and target.willow.invulnerable())):
		return
	if target.reaper != null:
		battle.reaper_combat.end_flurry(target, false)
	_return_sword(fighter)
	fighter.liujing.held_left = 0.0
	var combo := Sequence.new(fighter, target, battle.cover.bounds.get_center(), next_domain)
	next_domain += 1
	combos.append(combo)
	fighter.liujing.combo_left = Power.COMBO_COOLDOWN
	_cue(Cue.GATE, combo.owner_home, Vector2.UP, 0.36)
	_cue(Cue.GATE, combo.target_home, Vector2.UP, 0.36)
	battle.queue_redraw()


func domain_for(fighter) -> Sequence:
	for combo in combos:
		if fighter == combo.owner or fighter == combo.target:
			return combo
	return null


func restore_domains() -> void:
	for combo in combos:
		combo.restore()
	combos.clear()


func _step_combos(battle, delta: float) -> void:
	for index in range(combos.size() - 1, -1, -1):
		var combo := combos[index]
		var target = combo.target
		combo.elapsed += delta
		if combo.beat < Power.BEATS.size() and combo.elapsed + 0.000001 >= Power.BEATS[combo.beat]:
			var total := roundi(target.max_health * Power.COMBO_DAMAGE[combo.beat])
			if target.health > 0:
				battle._apply_damage(target, total - combo.total, combo.owner, true)
				if combo.beat == 0:
					target.stun_left = maxf(target.stun_left, 1.05)
				_cue(Cue.IMPACT, target.position, Vector2.DOWN, 0.43)
				if combo.beat == 2:
					battle._start_dorm_shake(Vector2(0.8, 0.6), 5.0, 0.26)
			combo.total = total
			combo.beat += 1
		if combo.elapsed + 0.000001 >= Power.COMBO_LENGTH or combo.owner.health <= 0:
			combo.restore()
			_cue(Cue.GATE, combo.owner_home, Vector2.UP, 0.39)
			_cue(Cue.GATE, combo.target_home, Vector2.UP, 0.39)
			combos.remove_at(index)


func enter_flow(battle, fighter) -> void:
	var power: Power = fighter.liujing
	if power.used_ultimate:
		return
	power.used_ultimate = true
	power.flow = true
	power.held_left = 0.0
	power.attack_left = 0.0
	_return_sword(fighter)
	_set_realm(battle, fighter)


func borrow_flow(battle, fighter, target) -> void:
	_set_realm(battle, fighter)
	if target.health > 0:
		shots.append(Projectile.new(fighter, target, fighter.position + fighter.facing * 12.0, ShotKind.WAVE))


func _set_realm(battle, fighter) -> void:
	realm = true
	realm_age = 0.0
	battle.get_node("Arena").set_liujing_realm(true)
	_cue(Cue.FLOW, fighter.position, fighter.facing, 1.20)
	battle._start_dorm_shake(Vector2(0.6, 0.8), 4.0, 0.24)


func _cast_wave(battle, fighter, other) -> void:
	var targets: Array = battle._combat_targets(other)
	if targets.is_empty():
		return
	fighter.liujing.attack_left = Power.WAVE_RECOVERY
	shots.append(Projectile.new(fighter, targets[0], fighter.position + fighter.facing * 12.0, ShotKind.WAVE))
	_cue(Cue.SLASH, fighter.position, fighter.facing, 0.23)


func tick_timeline(battle, delta: float) -> void:
	if realm:
		realm_age += delta
	for index in range(cues.size() - 1, -1, -1):
		cues[index].left -= delta
		if cues[index].left <= 0.0:
			cues.remove_at(index)
	_step_combos(battle, delta)


func step_shots(battle, delta: float) -> void:
	for index in range(shots.size() - 1, -1, -1):
		var shot := shots[index]
		if _step_projectile(battle, shot, delta):
			shots.remove_at(index)


func _step_projectile(battle, shot: Projectile, delta: float) -> bool:
	var guaranteed := shot.kind == ShotKind.WAVE
	if shot.target.liujing_domain != 0:
		return true
	if shot.target.health <= 0:
		if not guaranteed:
			return true
		var candidates: Array = battle._combat_targets(battle._opponent_of(shot.owner))
		if candidates.is_empty():
			return true
		shot.target = candidates[0]
	shot.elapsed += delta
	var offset: Vector2 = shot.target.position - shot.position
	var speed := 365.0 if guaranteed else 101.0
	if not offset.is_zero_approx():
		var aim := offset.angle()
		shot.direction = offset.normalized() if guaranteed else Vector2.from_angle(rotate_toward(shot.direction.angle(), aim, delta))
	var next := shot.position + shot.direction * speed * delta
	var wall = battle.cover.first_hit(shot.position, next, 3.0) if not guaranteed else null
	var near := Geometry2D.get_closest_point_to_segment(shot.target.position, shot.position, next)
	var arrived := near.distance_squared_to(shot.target.position) <= 12.0 * 12.0 or (guaranteed and shot.elapsed >= 3.5)
	var trace: Vector2 = shot.target.position if arrived and wall == null else next
	if battle._willow_intercepts(shot.owner, shot.position, trace, 10.0 if guaranteed else 4.0, wall.fraction if wall != null else 1.0):
		return true
	if wall != null:
		_cue(Cue.IMPACT, shot.position, shot.direction, 0.23)
		return true
	if arrived:
		_hit_projectile(battle, shot)
		return true
	shot.position = next
	return not guaranteed and (shot.elapsed >= 5.0 or not battle.cover.bounds.grow(15).has_point(next))


func _hit_projectile(battle, shot: Projectile) -> void:
	var target = shot.target
	match shot.kind:
		ShotKind.SLOW_ORB:
			battle._apply_damage(target, roundi(target.max_health * Power.COMPANION_DAMAGE), shot.owner)
			target.liujing_slow_left = Power.SLOW_TIME
		ShotKind.WAVE:
			battle._receive_push_hit(shot.owner, target, shot.direction, Power.FLOW_DAMAGE)
			_heal(shot.owner, Power.FLOW_HEAL)
	_cue(Cue.IMPACT, target.position, shot.direction, 0.33)


func _heal(fighter, fraction: float) -> void:
	if fighter.health > 0:
		fighter.health = mini(fighter.max_health, fighter.health + roundi(fighter.max_health * fraction))


func _cue(kind: Cue, at: Vector2, heading: Vector2, length: float, destination := Vector2.ZERO) -> void:
	cues.append({"kind": kind, "at": at, "heading": heading, "left": length, "length": length, "end": destination})
