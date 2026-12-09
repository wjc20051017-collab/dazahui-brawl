extends RefCounted

const Power := preload("res://reaper_power.gd")
const SPEED := 145.0
enum Cue { SMOKE, CUT, HIT, DEATH, HEAL }

var effects: Array[Dictionary] = []
var death_casters: Array[WeakRef] = []


func reset() -> void:
	effects.clear()
	death_casters.clear()


func tick_effects(delta: float) -> void:
	for index in range(effects.size() - 1, -1, -1):
		effects[index].left -= delta
		if effects[index].left <= 0.0:
			effects.remove_at(index)
	for index in range(death_casters.size() - 1, -1, -1):
		if death_casters[index].get_ref() == null:
			death_casters.remove_at(index)


func slows(battle, fighter) -> bool:
	for reference in death_casters:
		var caster = reference.get_ref()
		if (caster != null and caster.health > 0 and caster.liujing_domain == fighter.liujing_domain
				and not battle._fantasy_allied(caster, fighter)
				and fighter.position.distance_squared_to(caster.position) <= Power.FIELD_RADIUS * Power.FIELD_RADIUS):
			return true
	return false


func advance(battle, fighter, delta: float) -> void:
	var power: Power = fighter.reaper
	power.mist_cooldown = _down(power.mist_cooldown, delta)
	power.flurry_cooldown = _down(power.flurry_cooldown, delta)
	power.mist_left = _down(power.mist_left, delta)
	power.flash_left = _down(power.flash_left, delta)
	if power.protected_left > 0.0:
		power.protected_left = _down(power.protected_left, delta)
		var beats := floori(Power.DEATH_TIME - power.protected_left + 0.000001)
		while power.heal_beats < beats:
			power.heal_beats += 1
			var cumulative := roundi(fighter.max_health * Power.DEATH_HEAL * power.heal_beats)
			var previous := roundi(fighter.max_health * Power.DEATH_HEAL * (power.heal_beats - 1))
			fighter.health = mini(fighter.max_health, fighter.health + cumulative - previous)
			_cue(Cue.HEAL, fighter.position, Vector2.UP, 0.39, 24.0, true)
	if power.flurry != null:
		_step_flurry(battle, fighter, delta)


func control(battle, fighter, enemy, move: Vector2, attack: StringName, skill: int, delta: float) -> void:
	var power: Power = fighter.reaper
	fighter.pose_time += delta
	fighter.walking = false
	if fighter.health <= 0 or power.flurry != null:
		return
	var attack_step: float = delta * battle._fantasy_attack_rate(fighter)
	power.attack_left = _down(power.attack_left, attack_step)
	power.chain_left = _down(power.chain_left, attack_step)
	if fighter.stun_left > 0.0 or fighter.knockback_ticks > 0:
		power.attack_windup = 0.0
		fighter.attack_tick = -1
		battle._advance_knockback(fighter, enemy)
		return
	if not move.is_zero_approx():
		fighter.facing = move.normalized()
	match skill:
		0:
			cast_mist(battle, fighter, enemy)
		1:
			if cast_flurry(battle, fighter, enemy):
				return
		2:
			activate_death(fighter)

	if power.attack_windup > 0.0:
		power.attack_windup = _down(power.attack_windup, attack_step)
		if power.attack_windup == 0.0:
			_resolve_slash(battle, fighter, enemy)
	if power.attack_left == 0.0 and (battle._attack_pressed(fighter, attack) or battle._attack_held(fighter, attack)):
		var stage: int = 0 if power.chain_left == 0.0 else power.next_stage
		power.current_stage = stage
		power.next_stage = (stage + 1) % Power.DAMAGE.size()
		power.attack_left = Power.RECOVERY[stage]
		power.attack_windup = Power.WINDUP[stage]
		power.attack_heading = fighter.facing
		power.chain_left = Power.CHAIN_WINDOW
	fighter.attack_tick = -1 if power.attack_left == 0.0 else (2 if power.attack_windup > 0.0 else 7)
	var previous: Vector2 = fighter.position
	battle._translate(fighter, enemy, move * SPEED * battle._movement_scale(fighter) * delta)
	fighter.walking = not previous.is_equal_approx(fighter.position)


func _resolve_slash(battle, fighter, enemy) -> void:
	var power: Power = fighter.reaper
	var stage := power.current_stage
	var heading := power.attack_heading
	var reach: float = Power.REACH[stage] * (Power.MIST_RANGE if power.mist_left > 0.0 else 1.0)
	var damage := roundi(Power.DAMAGE[stage] * power.damage_scale())
	_cue(Cue.CUT, fighter.position, heading, 0.26 if stage < 2 else 0.36, reach, power.death, stage)
	for target in battle._combat_targets(enemy):
		if battle._fantasy_allied(fighter, target):
			continue
		var offset: Vector2 = target.position - fighter.position
		if offset.length_squared() > reach * reach or heading.dot(offset.normalized()) < Power.ARC_DOT[stage]:
			continue
		if battle.cover.first_hit(fighter.position, target.position) == null:
			battle._receive_push_hit(fighter, target, heading, damage, 2 + stage * 2)
			_cue(Cue.HIT, target.position, heading, 0.31, 18.0 + 5.0 * stage, power.death, stage)
	battle.cover.strike(fighter.position, heading, reach, Power.ARC_DOT[stage], damage, fighter.half_damage)


func cast_mist(battle, fighter, enemy) -> bool:
	var power: Power = fighter.reaper
	if power.mist_cooldown > 0.0 or not _eligible(battle, fighter, enemy):
		return false
	var landing := _landing(battle, fighter, enemy, -_facing(enemy))
	if not landing.is_finite():
		return false
	_teleport(fighter, landing, enemy.position)
	power.mist_cooldown = Power.SKILL_COOLDOWN
	power.mist_left = Power.MIST_TIME
	return true


func cast_flurry(battle, fighter, enemy) -> bool:
	var power: Power = fighter.reaper
	if power.flurry_cooldown > 0.0 or not _eligible(battle, fighter, enemy):
		return false
	var landing := _landing(battle, fighter, enemy, _facing(enemy))
	if not landing.is_finite():
		return false
	power.flurry = Power.Flurry.new(fighter, enemy)
	power.flurry_cooldown = Power.SKILL_COOLDOWN
	power.attack_windup = 0.0
	fighter.attack_tick = -1
	_teleport(fighter, landing, enemy.position)
	return true


func _step_flurry(battle, fighter, delta: float) -> void:
	var power: Power = fighter.reaper
	var chain := power.flurry
	var enemy = chain.target.get_ref()
	if not _eligible(battle, fighter, enemy):
		end_flurry(fighter)
		return
	chain.elapsed += delta * battle._fantasy_attack_rate(fighter)
	while chain.beat < Power.FLURRY_BEATS.size() and chain.elapsed + 0.000001 >= Power.FLURRY_BEATS[chain.beat]:
		var heading: Vector2 = fighter.position.direction_to(enemy.position)
		fighter.facing = heading if not heading.is_zero_approx() else -_facing(enemy)
		chain.damage_exact += enemy.max_health * Power.FLURRY_SHARE * power.damage_scale()
		var target_damage := roundi(chain.damage_exact)
		battle._apply_damage(enemy, target_damage - chain.damage_committed, fighter, true)
		chain.damage_committed = target_damage
		_cue(Cue.CUT, enemy.position - fighter.facing * 21.0, fighter.facing, 0.29,
			44.0 * (Power.MIST_RANGE if power.mist_left > 0.0 else 1.0), power.death, chain.beat)
		_cue(Cue.HIT, enemy.position, fighter.facing, 0.31, 19.0 + chain.beat * 6.0, power.death, chain.beat)
		fighter.attack_tick = 7
		chain.beat += 1
		if enemy.health <= 0:
			break
	if chain.elapsed + 0.000001 >= Power.FLURRY_TIME or enemy.health <= 0:
		end_flurry(fighter)


func end_flurry(fighter, show_fx := true) -> void:
	var chain: Power.Flurry = fighter.reaper.flurry
	if chain == null:
		return
	if show_fx:
		_teleport(fighter, chain.home, chain.home + chain.heading)
	else:
		fighter.position = chain.home
		fighter.facing = chain.heading
	fighter.attack_tick = -1
	fighter.reaper.flurry = null


func activate_death(fighter, borrowed := false) -> void:
	if fighter.reaper == null:
		fighter.reaper = Power.new()
	var power: Power = fighter.reaper
	if power.death and not borrowed:
		return
	if not power.death:
		death_casters.append(weakref(fighter))
	power.death = true
	power.protected_left = Power.DEATH_TIME
	power.heal_beats = 0
	fighter.knockback_ticks = 0
	fighter.stun_left = 0.0
	_cue(Cue.DEATH, fighter.position, fighter.facing, 0.78, Power.FIELD_RADIUS, true)


func _eligible(battle, fighter, enemy) -> bool:
	return (enemy != null and fighter.health > 0 and enemy.health > 0 and enemy.liujing_domain == fighter.liujing_domain
		and not battle._fantasy_allied(fighter, enemy))


func _facing(enemy) -> Vector2:
	return Vector2.RIGHT if enemy.facing.is_zero_approx() else enemy.facing


func _landing(battle, fighter, enemy, side: Vector2) -> Vector2:
	var radius: float = 12.0 * battle._body_scale(fighter)
	var bounds: Rect2 = battle.cover.bounds.grow(-radius)
	var spacing: float = battle._body_spacing(fighter, enemy) + 4.0
	for extra in [0.0, 12.0, 28.0, 49.0]:
		for angle in [0.0, 0.30, -0.30, 0.64, -0.64]:
			var point: Vector2 = (enemy.position + side.rotated(angle) * (spacing + extra)).clamp(bounds.position, bounds.end)
			var offset: Vector2 = point - enemy.position
			if offset.dot(side) < spacing * 0.66 or offset.length_squared() < spacing * spacing * 0.90:
				continue
			if battle.cover.is_clear(point, radius) and battle._fantasy_landing_clear(fighter, point):
				return point
	for angle in [1.15, -1.15, 1.57, -1.57, 2.10, -2.10, PI]:
		var point: Vector2 = (enemy.position + side.rotated(angle) * (spacing + 12.0)).clamp(bounds.position, bounds.end)
		if point.distance_squared_to(enemy.position) >= spacing * spacing and battle.cover.is_clear(point, radius) and battle._fantasy_landing_clear(fighter, point):
			return point
	return Vector2.INF


func _teleport(fighter, landing: Vector2, face_at: Vector2) -> void:
	var from: Vector2 = fighter.position
	var heading := from.direction_to(landing)
	fighter.position = landing
	fighter.facing = landing.direction_to(face_at)
	fighter.walking = false
	fighter.reaper.flash_left = 0.18
	for side in [from, landing]:
		_cue(Cue.SMOKE, side, heading, 0.42, 33.0, fighter.reaper.death)


func _cue(kind: Cue, at: Vector2, direction: Vector2, time: float, size: float, dyed: bool, stage := 0) -> void:
	effects.append({"kind": kind, "at": at, "direction": direction, "left": time, "length": time,
		"size": size, "dyed": dyed, "stage": stage})


func _down(value: float, delta: float) -> float:
	return 0.0 if value <= delta + 0.000001 else value - delta
