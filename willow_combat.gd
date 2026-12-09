extends RefCounted

const Power := preload("res://willow_power.gd")
enum Effect { THRUST, PLANT, FLOW, BLOCK, HEAL, LAUNCH, HIT }
enum Flight { HEAL, SINGLE, SALVO }

class Projectile:
	var owner
	var target: WeakRef
	var position: Vector2
	var direction: Vector2
	var age := 0.0
	var kind: Flight

	func _init(source, recipient, start: Vector2, heading: Vector2, type: Flight) -> void:
		owner = source
		target = weakref(recipient)
		position = start
		direction = heading
		kind = type

var effects: Array[Dictionary] = []
var projectiles: Array[Projectile] = []
var sources: Array[WeakRef] = []


func reset() -> void:
	effects.clear()
	projectiles.clear()
	sources.clear()


func track(owner) -> void:
	if not owner.willow.tracked:
		owner.willow.tracked = true
		sources.append(weakref(owner))


func tick_effects(delta: float) -> void:
	for index in range(effects.size() - 1, -1, -1):
		effects[index].left -= delta
		if effects[index].left <= 0.0:
			effects.remove_at(index)
	for index in range(sources.size() - 1, -1, -1):
		if sources[index].get_ref() == null:
			sources.remove_at(index)


func tree_position(battle) -> Vector2:
	return battle.cover.bounds.position + Vector2(93, 125)


func slows(battle, fighter) -> bool:
	if sources.is_empty() or fighter.liujing_domain != 0:
		return false
	var trunk := tree_position(battle)
	if fighter.position.distance_squared_to(trunk) > Power.TREE_RADIUS * Power.TREE_RADIUS:
		return false
	for reference in sources:
		var owner = reference.get_ref()
		if owner != null and owner.health > 0 and owner.willow.tree_planted and not battle._fantasy_allied(owner, fighter):
			return true
	return false


func cast_tree(battle, fighter) -> void:
	var power: Power = fighter.willow
	if power.tree_left > 0.0:
		return
	var trunk := tree_position(battle)
	power.tree_left = Power.SKILL_INTERVAL
	power.tree_casts += 1
	track(fighter)
	if not power.tree_planted:
		power.tree_planted = true
		power.tree_age = 0.0
		_cue(Effect.PLANT, trunk, trunk, 0.85, Power.TREE_RADIUS)
	if power.tree_casts == 1:
		return
	var allies: Array = battle._fantasy_allies(fighter)
	allies.sort_custom(func(left, right) -> bool:
		var lhs: int = left.health * right.max_health
		var rhs: int = right.health * left.max_health
		if lhs != rhs:
			return lhs < rhs
		return trunk.distance_squared_to(left.position) < trunk.distance_squared_to(right.position)
	)
	for slot in range(mini(power.tree_casts, allies.size())):
		var target = allies[slot]
		var at := trunk - Vector2(0, 10)
		projectiles.append(Projectile.new(fighter, target, at, at.direction_to(target.position), Flight.HEAL))
	_cue(Effect.HEAL, trunk, trunk, 0.62, 42.0)


func activate_flow(battle, fighter) -> bool:
	var power: Power = fighter.willow
	if power.flow:
		return false
	track(fighter)
	var home := tree_position(battle)
	_cue(Effect.LAUNCH, fighter.position, home, 0.38, 36.0)
	fighter.position = _available_landing(battle, fighter, home)
	fighter.health = fighter.max_health
	fighter.stun_left = 0.0
	fighter.frozen_left = 0.0
	fighter.deep_frost_left = 0.0
	fighter.frost_left = 0.0
	fighter.wang_down_left = 0.0
	fighter.knockback_ticks = 0
	fighter.attack_tick = -1
	fighter.walking = false
	power.flow = true
	power.tree_planted = false
	power.tree_left = 0.0
	power.skill_left = 0.0
	power.marks = Power.MARK_GOAL
	power.attack_left = 0.0
	power.thrust_left = 0.0
	power.combo = null
	power.protection = Power.FLOW_PROTECTION
	_cue(Effect.FLOW, fighter.position, fighter.position, 1.10, 92.0)
	battle._start_dorm_shake(Vector2(0.73, 0.68), 4.0, 0.29)
	return true


func borrow_flow(battle, fighter, other) -> void:
	if fighter.willow == null:
		fighter.willow = Power.new()
	activate_flow(battle, fighter)
	if _opponent(battle, fighter, other):
		_launch(fighter, other)


func advance(battle, fighter, delta: float) -> void:
	var power: Power = fighter.willow
	power.tree_left = _down(power.tree_left, delta)
	power.skill_left = _down(power.skill_left, delta)
	power.protection = _down(power.protection, delta)
	power.thrust_left = _down(power.thrust_left, delta)
	power.deflect_left = _down(power.deflect_left, delta)
	power.impact_left = _down(power.impact_left, delta)
	power.tree_age += delta
	if power.combo != null:
		_step_combo(battle, fighter, delta)


func control(battle, fighter, other, move: Vector2, attack: StringName, skill: int, delta: float) -> void:
	var power: Power = fighter.willow
	fighter.pose_time += delta
	fighter.walking = false
	if fighter.health <= 0:
		return
	if power.combo != null:
		if skill == 1 and power.combo.beat >= Power.COMBO_BEATS.size() and power.skill_left == 0.0:
			cast_combo(battle, fighter, other)
		return
	power.attack_left = _down(power.attack_left, delta * battle._fantasy_attack_rate(fighter))
	if (fighter.knockback_ticks > 0 or fighter.stun_left > 0.0) and not power.invulnerable():
		power.held = 0.0
		battle._advance_knockback(fighter, other)
		return
	if not move.is_zero_approx():
		fighter.facing = move.normalized()
	if skill == 0:
		cast_tree(battle, fighter)
	if skill == 1 and cast_combo(battle, fighter, other):
		return
	var held: bool = battle._attack_held(fighter, attack)
	var pressed: bool = battle._attack_pressed(fighter, attack)
	if power.flow:
		if held:
			_hold(power, delta)
		elif power.held > 0.0 or pressed:
			if power.held < Power.HOLD_TIME and power.attack_left == 0.0 and _opponent(battle, fighter, other):
				_launch(fighter, other)
			power.held = 0.0
	elif (pressed or held) and power.attack_left == 0.0:
		thrust(battle, fighter, other)
	fighter.attack_tick = 7 if power.thrust_left > 0.0 else -1
	var before: Vector2 = fighter.position
	battle._translate(fighter, other, move * Power.WALK_SPEED * battle._movement_scale(fighter) * delta)
	fighter.walking = not before.is_equal_approx(fighter.position)


func thrust(battle, fighter, other) -> void:
	var power: Power = fighter.willow
	var start: Vector2 = fighter.position
	var heading: Vector2 = fighter.facing
	for step in range(12):
		var before: Vector2 = fighter.position
		battle._translate(fighter, other, heading * (Power.THRUST_DISTANCE / 12.0))
		if before.is_equal_approx(fighter.position):
			break
	var blade_tip: Vector2 = fighter.position + heading * Power.THRUST_REACH
	var obstruction = battle.cover.first_hit(start, blade_tip)
	if obstruction != null:
		blade_tip = start.lerp(blade_tip, obstruction.fraction)
	power.attack_left = Power.ATTACK_INTERVAL
	power.thrust_left = 0.18
	power.thrust_heading = heading
	_cue(Effect.THRUST, start, blade_tip, 0.26, 23.0)
	for enemy in battle._combat_targets(other):
		if not _opponent(battle, fighter, enemy):
			continue
		var offset: Vector2 = enemy.position - start
		if offset.dot(heading) < 0.0:
			continue
		var contact := Geometry2D.get_closest_point_to_segment(enemy.position, start, blade_tip)
		if enemy.position.distance_squared_to(contact) <= 14.0 * 14.0 and battle.cover.first_hit(start, enemy.position) == null:
			battle._receive_push_hit(fighter, enemy, heading, Power.THRUST_DAMAGE, 2)
			_cue(Effect.HIT, enemy.position, enemy.position + heading, 0.31, 23.0)
	battle.cover.strike(fighter.position, heading, Power.THRUST_REACH, 0.42, Power.THRUST_DAMAGE, fighter.half_damage)


func cast_combo(battle, fighter, enemy) -> bool:
	var power: Power = fighter.willow
	if power.skill_left > 0.0 or not _opponent(battle, fighter, enemy):
		return false
	power.combo = Power.Combo.new(fighter, enemy)
	power.skill_left = Power.SKILL_INTERVAL
	power.held = 0.0
	fighter.stun_left = 0.0
	fighter.knockback_ticks = 0
	fighter.walking = false
	_cue(Effect.LAUNCH, fighter.position, enemy.position, 0.30, 22.0)
	return true


func _step_combo(battle, fighter, delta: float) -> void:
	var power: Power = fighter.willow
	var combo := power.combo
	var enemy = combo.target.get_ref()
	if not _opponent(battle, fighter, enemy):
		power.combo = null
		return
	combo.elapsed += delta
	if combo.beat < Power.COMBO_BEATS.size() and combo.elapsed + 0.000001 >= Power.COMBO_BEATS[combo.beat]:
		var ray := Vector2.from_angle(combo.angle + float(combo.beat) * 2.39)
		var target_at: Vector2 = enemy.position
		var wanted := target_at + ray * (28.0 + float(combo.beat % 2) * 11.0)
		fighter.position = _available_landing(battle, fighter, wanted)
		fighter.facing = fighter.position.direction_to(target_at)
		power.thrust_heading = fighter.facing
		power.thrust_left = 0.15
		var start: Vector2 = fighter.position
		_cue(Effect.THRUST, start, target_at + fighter.facing * 33.0, 0.31, 30.0 if combo.beat == 4 else 22.0)
		_cue(Effect.HIT, target_at, target_at + fighter.facing, 0.33, 28.0)
		battle._apply_damage(enemy, Power.COMBO_DAMAGE, fighter)
		combo.beat += 1
		power.marks += 1
		if power.marks >= Power.MARK_GOAL:
			power.marks -= Power.MARK_GOAL
			power.skill_left = 0.0
			_cue(Effect.FLOW, fighter.position, fighter.position, 0.47, 47.0)
	if combo.elapsed + 0.000001 >= Power.COMBO_TIME:
		power.combo = null


func _available_landing(battle, fighter, wanted: Vector2) -> Vector2:
	var bounds: Rect2 = battle.cover.bounds.grow(-12.0)
	var point := wanted.clamp(bounds.position, bounds.end)
	if battle.cover.is_clear(point, 12.0) and battle._fantasy_landing_clear(fighter, point):
		return point
	for ring in [20.0, 37.0, 56.0, 78.0]:
		for index in range(12):
			point = (wanted + Vector2.from_angle(index * TAU / 12.0) * float(ring)).clamp(bounds.position, bounds.end)
			if battle.cover.is_clear(point, 12.0) and battle._fantasy_landing_clear(fighter, point):
				return point
	return fighter.position


func _hold(power: Power, delta: float) -> void:
	var before := power.held
	power.held += delta
	if power.held + 0.000001 < Power.HOLD_TIME:
		return
	if before + 0.000001 < Power.HOLD_TIME:
		power.guard_swords += 1
		power.guard_clock = 0.0
	else:
		power.guard_clock += delta
		while power.guard_clock + 0.000001 >= Power.ORBIT_STEP:
			power.guard_swords += 1
			power.guard_clock -= Power.ORBIT_STEP


func _launch(fighter, target) -> void:
	var power: Power = fighter.willow
	power.attack_left = Power.ATTACK_INTERVAL
	var base: Vector2 = fighter.position
	var count := maxi(1, power.guard_swords)
	var salvo := power.guard_swords > 0
	for index in range(count):
		var at := base + (orbit_offset(index, fighter.pose_time) if salvo else Vector2.ZERO)
		var aim: Vector2 = at.direction_to(target.position)
		var start_heading := aim.rotated(sin(index * 2.39996) * (0.69 if salvo else 0.0))
		projectiles.append(Projectile.new(fighter, target, at, start_heading, Flight.SALVO if salvo else Flight.SINGLE))
	_cue(Effect.LAUNCH, base, target.position, 0.42 if salvo else 0.25, 65.0 if salvo else 24.0)
	power.guard_swords = 0
	power.guard_clock = 0.0


func orbit_offset(index: int, time: float) -> Vector2:
	var ring := float(index >> 3)
	var angle := (index % 8) * TAU / 8.0 + ring * 1.40 + time * (2.18 if index % 2 == 0 else -1.93)
	var radius := 29.0 + 12.0 * (1.0 - exp(-ring * 0.17))
	return Vector2.from_angle(angle) * Vector2(radius, radius * 0.71)


func intercept(battle, source, start: Vector2, finish: Vector2, projectile_size: float, lateral_width := 0.0) -> bool:
	var best := INF
	var blocker = null
	var path := finish - start
	for reference in sources:
		var owner = reference.get_ref()
		if (owner == null or owner.health <= 0 or owner.willow.guard_swords <= 0 or source.liujing_domain != owner.liujing_domain
				or battle._fantasy_allied(source, owner)):
			continue
		var center: Vector2 = owner.position
		var radius := Power.GUARD_RADIUS + projectile_size
		var fraction := -1.0
		if center.distance_squared_to(start) <= radius * radius:
			fraction = 0.0
		elif not path.is_zero_approx():
			if lateral_width > 0.0:
				var aim := path.normalized()
				var offset := center - start
				var forward := offset.dot(aim)
				if absf(offset.dot(aim.orthogonal())) <= lateral_width + radius and forward >= -radius and forward <= path.length() + radius:
					fraction = clampf((forward - radius) / path.length(), 0.0, 1.0)
			else:
				fraction = Geometry2D.segment_intersects_circle(start, finish, center, radius)
		if fraction >= 0.0 and fraction < best:
			best = fraction
			blocker = owner
	if blocker == null:
		return false
	if blocker.willow.deflect_left == 0.0:
		var point := start.lerp(finish, best)
		_cue(Effect.BLOCK, blocker.position, point, 0.31, Power.GUARD_RADIUS)
		blocker.willow.deflect_left = 0.08
	return true


func step_projectiles(battle, delta: float) -> void:
	for index in range(projectiles.size() - 1, -1, -1):
		var shot := projectiles[index]
		if _step_projectile(battle, shot, delta):
			projectiles.remove_at(index)


func _step_projectile(battle, shot: Projectile, delta: float) -> bool:
	var target = shot.target.get_ref()
	var healing := shot.kind == Flight.HEAL
	if healing:
		if target == null or target.health <= 0 or not battle._fantasy_allied(shot.owner, target):
			return true
	elif not _opponent(battle, shot.owner, target):
		target = battle._opponent_of(shot.owner)
		if not _opponent(battle, shot.owner, target):
			return true
		shot.target = weakref(target)
	shot.age += delta
	var speed := 245.0 if healing else (290.0 if shot.kind == Flight.SALVO else 133.0)
	var aim: Vector2 = shot.position.direction_to(target.position)
	if not aim.is_zero_approx() and (shot.kind != Flight.SALVO or shot.age >= 0.15):
		shot.direction = aim if healing else Vector2.from_angle(rotate_toward(shot.direction.angle(), aim.angle(), delta * 9.0))
	var next := shot.position + shot.direction * speed * delta
	var arrived := next.distance_squared_to(target.position) <= 13.0 * 13.0 or shot.age >= 8.0
	var trace: Vector2 = target.position if arrived else next
	if intercept(battle, shot.owner, shot.position, trace, 4.0):
		return true
	if not arrived:
		shot.position = next
		return false
	if healing:
		var healed := roundi(target.max_health * Power.TREE_HEAL)
		target.health = mini(target.max_health, target.health + healed)
		_cue(Effect.HEAL, target.position, target.position, 0.44, 28.0)
	else:
		battle._apply_damage(target, Power.SALVO_DAMAGE if shot.kind == Flight.SALVO else Power.FLYING_DAMAGE, shot.owner)
		if shot.owner.willow.impact_left == 0.0:
			_cue(Effect.HIT, target.position, target.position + shot.direction, 0.27, 21.0)
			shot.owner.willow.impact_left = 0.05
	return true


func _opponent(battle, fighter, target) -> bool:
	return (target != null and target.health > 0 and target.liujing_domain == fighter.liujing_domain
		and not battle._fantasy_allied(fighter, target))


func _down(value: float, delta: float) -> float:
	return 0.0 if value <= delta + 0.000001 else value - delta


func _cue(kind: Effect, at: Vector2, end: Vector2, time: float, size: float) -> void:
	effects.append({"kind": kind, "at": at, "end": end, "left": time, "length": time, "size": size})
