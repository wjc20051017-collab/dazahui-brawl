extends RefCounted

const Roster := preload("res://character_roster.gd")
const LEVELS := [
	{"name": "入门", "opening": 0.85, "tell": 0.48, "pause": 1.65, "speed": 0.64, "skill": 8.0},
	{"name": "普通", "opening": 0.70, "tell": 0.35, "pause": 1.22, "speed": 0.78, "skill": 5.5},
	{"name": "进阶", "opening": 0.58, "tell": 0.24, "pause": 0.88, "speed": 0.91, "skill": 3.4},
	{"name": "高手", "opening": 0.48, "tell": 0.17, "pause": 0.60, "speed": 1.00, "skill": 2.2},
]

var level := 0
var age := 0.0
var pause := 0.0
var windup := 0.0
var skill_wait := 0.0
var pressed := false
var held := false
var hold_left := 0.0
var first_skill_left := 0.0
var aim := Vector2.LEFT
var dodge := Vector2.ZERO
var dodge_left := 0.0
var dodge_wait := 0.0
var sidestep_sign := 1.0


static func opponent(rng: RandomNumberGenerator, player: StringName, previous: StringName) -> StringName:
	var candidates: Array[StringName] = []
	for entry in Roster.playable():
		if entry.id != Roster.WKING and entry.id != player and entry.id != previous:
			candidates.append(entry.id)
	return candidates[rng.randi_range(0, candidates.size() - 1)]


func reset(difficulty: int, rng: RandomNumberGenerator) -> void:
	level = clampi(difficulty, 0, LEVELS.size() - 1)
	age = 0.0
	pause = LEVELS[level].opening
	skill_wait = float(LEVELS[level].skill) * 0.80
	windup = 0.0
	pressed = false
	held = false
	hold_left = 0.0
	first_skill_left = 0.0
	dodge_left = 0.0
	dodge_wait = 0.0
	sidestep_sign = 1.0 if rng.randi_range(0, 1) == 0 else -1.0


func drive(battle, delta: float) -> void:
	var fighter = battle.p2
	var target = battle.p1
	var profile: Dictionary = LEVELS[level]
	age += delta
	pressed = false
	held = hold_left > 0.0
	hold_left = _down(hold_left, delta)
	first_skill_left = _down(first_skill_left, delta)
	pause = _down(pause, delta)
	skill_wait = _down(skill_wait, delta)
	dodge_left = _down(dodge_left, delta)
	dodge_wait = _down(dodge_wait, delta)
	if fighter.health <= 0 or target.health <= 0:
		return

	var move := Vector2.ZERO
	var skill := -1
	var gap: Vector2 = target.position - fighter.position
	var distance := gap.length()
	var direction := gap.normalized()
	var reach: float = battle._autonomous_reach(fighter)
	if level == 0 and fighter.uses_lantern:
		reach = 126.0
	var direct: bool = battle.cover.first_hit(fighter.position, target.position) == null
	var impaired: bool = (fighter.knockback_ticks > 0 or fighter.stun_left > 0.0 or fighter.frozen_left > 0.0
		or fighter.wang_down_left > 0.0 or fighter.liujing_domain != 0 or battle.rx_combat.pinned(fighter))
	if impaired:
		if windup > 0.0 or held:
			pause = maxf(pause, float(profile.tell))
		windup = 0.0
		held = false
		hold_left = 0.0
		first_skill_left = 0.0
		dodge_left = 0.0
	elif windup > 0.0:
		windup = _down(windup, delta)
		if level >= 2 and direct and not direction.is_zero_approx():
			aim = direction
		if windup == 0.0:
			_face(fighter, aim)
			pressed = true
			held = true
			hold_left = _hold_duration(battle.battle_rng, fighter, distance)
			pause = float(profile.pause) * battle.battle_rng.randf_range(0.93, 1.08) + hold_left
	elif not held and age >= float(profile.opening):
		if level >= 2 and dodge_wait == 0.0 and fighter.attack_tick < 0:
			var threat := _visible_threat(battle, fighter, target)
			if not threat.is_zero_approx():
				dodge = _sidestep(battle, fighter, threat.orthogonal() * sidestep_sign)
				dodge_left = 0.26 if level == 3 else 0.19
				dodge_wait = 1.10 if level == 3 else 1.75
				sidestep_sign *= -1.0
		if dodge_left > 0.0:
			move = dodge
		elif pause == 0.0 and fighter.attack_tick < 0 and skill_wait == 0.0 and distance <= 240.0:
			skill = _choose_skill(battle, fighter, target, distance)
			skill_wait = float(profile.skill) if skill >= 0 else 0.70
			if skill >= 0:
				_face(fighter, direction)
				pause = 0.54 if level < 2 else 0.35
				if skill == 0 and fighter.wu != null and level >= 2:
					first_skill_left = 0.49 if level == 2 else 0.76
		if skill < 0 and dodge_left == 0.0:
			if pause == 0.0 and first_skill_left == 0.0 and fighter.attack_tick < 0 and direct and distance <= reach:
				aim = direction if not direction.is_zero_approx() else fighter.facing
				_face(fighter, aim)
				windup = float(profile.tell)
			elif not direct or distance > reach:
				move = _route(battle, fighter, target.position, delta, float(profile.speed))
			elif level >= 2 and fighter.attack_tick < 0 and first_skill_left == 0.0:
				var lateral := direction.orthogonal() * sidestep_sign
				var adjust := -0.58 if reach > 100.0 and distance < reach * 0.54 else 0.23
				move = _sidestep(battle, fighter, (lateral + direction * adjust).normalized()) * 0.78
	battle._advance_fighter(fighter, target, move * float(profile.speed), &"p2_attack", skill, delta)


func _choose_skill(battle, fighter, target, distance: float) -> int:
	if level == 0:
		if fighter.uses_lantern:
			return 0 if fighter.lantern.can_cast(0) else -1
		if fighter.atien != null:
			return 0 if fighter.atien.forest_left <= 0.0 else -1
		if fighter.liujing != null:
			return 0 if fighter.liujing.summon_left <= 0.0 and fighter.health < fighter.max_health else -1
		if fighter.wu != null:
			return 1 if fighter.wu.enchant_cooldown <= 0.0 else -1
	var slot := -1
	if fighter.liujing != null:
		if level >= 2 and not fighter.liujing.used_ultimate and age >= 11.0:
			return 2
		if level >= 2 and fighter.liujing.combo_left <= 0.0 and distance < 105.0:
			return 1
		return 0 if fighter.liujing.summon_left <= 0.0 and (level >= 2 or fighter.health < fighter.max_health) else -1
	if fighter.wu != null:
		if level >= 2 and fighter.wu.ultimate_left <= 0.0 and distance < 145.0:
			return 2
		return 0 if fighter.wu.fire_left <= 0.0 else (1 if fighter.wu.enchant_cooldown <= 0.0 else -1)
	if level < 2 and fighter.atien != null:
		if level == 1 and fighter.atien.giant_left <= 0.0 and distance < 160.0:
			return 1
		return 0 if fighter.atien.forest_left <= 0.0 else -1
	slot = battle._autonomous_skill(fighter, target, distance, age)
	return -1 if slot >= level + 1 and level < 2 else slot


func _hold_duration(rng: RandomNumberGenerator, fighter, distance: float) -> float:
	if level < 2 or rng.randf() > (0.39 if level == 2 else 0.60):
		return 0.0
	if fighter.atien != null:
		return 1.14 if level == 3 else 0.72
	if fighter.liujing != null:
		return 1.14 if level == 3 else 0.83
	if fighter.chen != null and distance < 88.0:
		return 0.57
	if fighter.is_jiang or fighter.rx != null or (fighter.fantasy != null and fighter.fantasy.stance):
		return 0.70
	return 0.0


func _visible_threat(battle, fighter, player) -> Vector2:
	var distance: float = fighter.position.distance_to(player.position)
	if player.attack_tick >= 0 and player.attack_tick < battle.WINDUP_TICKS and distance < 72.0:
		var line: Vector2 = player.position.direction_to(fighter.position)
		if line.dot(player.facing) > 0.73:
			return line
	for projectiles in [battle.light_waves, battle.wking_shots, battle.chen_spells]:
		for shot in projectiles:
			if battle._team_leader(shot.owner) != player:
				continue
			var offset: Vector2 = fighter.position - shot.position
			var length: float = offset.dot(shot.direction)
			if length > 0.0 and length < 80.0 and absf(offset.cross(shot.direction)) < 20.0:
				if battle.cover.first_hit(shot.position, fighter.position) == null:
					return shot.direction
	return Vector2.ZERO


func _route(battle, fighter, goal: Vector2, delta: float, speed: float) -> Vector2:
	var radius: float = battle.FIGHTER_SIZE * battle._body_scale(fighter) * 0.5
	var waypoint: Vector2 = battle.cover.route(fighter.position, goal, radius, battle.SPEED * delta * speed * 1.6)
	return fighter.position.direction_to(waypoint)


func _sidestep(battle, fighter, direction: Vector2) -> Vector2:
	var radius: float = battle.FIGHTER_SIZE * battle._body_scale(fighter) * 0.5
	for side in [direction, -direction]:
		if battle.cover.is_clear(fighter.position + side * 21.0, radius):
			return side
	return Vector2.ZERO


func _face(fighter, direction: Vector2) -> void:
	if not direction.is_zero_approx():
		fighter.facing = direction
		if absf(direction.x) > 0.1:
			fighter.flip_x = direction.x < 0.0


func _down(value: float, delta: float) -> float:
	return maxf(0.0, value - delta)
