extends RefCounted

const HOLD := 0.32
const FOREST_WAIT := 15.0
const GIANT_WAIT := 10.0
const DRAGON_WAIT := 20.0
const ENTRANCE := 15.0
const TREE_RADIUS := 46.0
const ICE_RADIUS := 62.0
const BURN_RADIUS := 43.0

enum Kind { MOUSE, RED, BLUE, GREEN, TREE, STONE, FIRE, ICE, DRAGON }
enum Cue { SUMMON, HEAL, POP, STONE_HIT, BREATH, SNOW, CLAW, BITE, SCRATCH, LAND, BURN, RECALL }
enum Motion { REST, LUNGE, PUNCH, BREATH, CLAW, BITE, SCRATCH, HEAL, LAND }

class Power:
	var press_time := -1.0
	var attack_left := 0.0
	var forest_left := 0.0
	var giant_left := 0.0
	var dragon_left := 0.0
	var next_slime := 0
	var dragon: WeakRef
	var mounted := false
	var rider_max := 0
	var dragon_share := 0.0
	func active_dragon():
		return dragon.get_ref() if dragon != null else null

class Unit:
	var kind: Kind
	var windup := 0.0
	var attack_left := 0.0
	var breath := 0.0
	var phase := 0
	var aloft := 0.0
	var returning := 0.0
	var hidden := false
	var motion := Motion.REST
	var motion_left := 0.0
	var motion_length := 1.0
	func _init(species: Kind) -> void:
		kind = species
	func animate(action: Motion, seconds: float) -> void:
		motion = action
		motion_left = seconds
		motion_length = seconds
	func progress() -> float:
		return 1.0 - motion_left / motion_length

class Field:
	var source
	var at: Vector2
	var duration: float
	var next_tick := 1.0
	var ice: bool
	func _init(owner, position: Vector2, seconds: float, snow: bool) -> void:
		source = owner
		at = position
		duration = seconds
		ice = snow

class Poison:
	var source
	var target: WeakRef
	var remaining := 5
	var next_tick := 1.0
	func _init(owner, victim) -> void:
		source = owner
		target = weakref(victim)

class Shot:
	var source
	var target: WeakRef
	var at: Vector2
	var velocity: Vector2
	var life := 5.0
	func _init(owner, victim) -> void:
		source = owner
		target = weakref(victim)
		velocity = owner.position.direction_to(victim.position) * 126.0
		at = owner.position + velocity.normalized() * 17.0

var fields: Array[Field] = []
var poisons: Array[Poison] = []
var shots: Array[Shot] = []
var cues: Array[Dictionary] = []


func reset() -> void:
	fields.clear()
	poisons.clear()
	shots.clear()
	cues.clear()


func clear_poison(fighter) -> void:
	poisons = poisons.filter(func(poison: Poison) -> bool: return poison.target.get_ref() != fighter)


func advance(fighter, delta: float) -> void:
	fighter.atien_slow = maxf(0.0, fighter.atien_slow - delta)
	var power: Power = fighter.atien
	if power == null:
		return
	fighter.pose_time += delta
	power.attack_left = maxf(0.0, power.attack_left - delta)
	power.forest_left = maxf(0.0, power.forest_left - delta)
	power.giant_left = maxf(0.0, power.giant_left - delta)
	power.dragon_left = maxf(0.0, power.dragon_left - delta)


func control(battle, fighter, other, direction: Vector2, action: StringName, skill: int, delta: float) -> void:
	if fighter.health <= 0:
		return
	var power: Power = fighter.atien
	if fighter.stun_left > 0.0 or fighter.knockback_ticks > 0:
		power.press_time = -1.0
		fighter.walking = false
		battle._advance_knockback(fighter, other)
		return
	if battle._atien_ride_pressed(fighter):
		toggle_mount(battle, fighter)
	match skill:
		0:
			if power.forest_left <= 0.0:
				forest(battle, fighter)
		1:
			if power.giant_left <= 0.0:
				power.giant_left = GIANT_WAIT
				summon(battle, fighter, battle.battle_rng.randi_range(Kind.STONE, Kind.ICE))
		2: cast_dragon(battle, fighter)
	if not direction.is_zero_approx():
		fighter.facing = direction.normalized()
		fighter.flip_x = fighter.facing.x < 0.0
	var held: bool = battle._attack_held(fighter, action)
	var tapped: bool = battle._attack_pressed(fighter, action)
	if power.mounted:
		if (held or tapped) and power.attack_left <= 0.0:
			var target = nearest(battle, fighter)
			if target != null:
				power.attack_left = 0.74
				shots.append(Shot.new(fighter, target))
				effect(Cue.BREATH, fighter.position, fighter.position.direction_to(target.position), 25.0, 0.32)
	elif power.press_time < 0.0 and (held or tapped):
		power.press_time = 0.0
		if not held:
			_release(battle, fighter)
	elif power.press_time >= 0.0:
		if held:
			power.press_time += delta
			if power.press_time >= HOLD and power.attack_left <= 0.0:
				summon(battle, fighter, Kind.RED + power.next_slime)
				power.next_slime = (power.next_slime + 1) % 3
				power.attack_left = 0.66
		else:
			_release(battle, fighter)
	var previous: Vector2 = fighter.position
	var speed: float = 180.0 if power.mounted else battle.SPEED
	battle._translate(fighter, other, direction * speed * battle._movement_scale(fighter) * delta)
	fighter.walking = previous != fighter.position


func _release(battle, fighter) -> void:
	var power: Power = fighter.atien
	if power.press_time < HOLD and power.attack_left <= 0.0:
		summon(battle, fighter, Kind.MOUSE)
		power.attack_left = 0.52
	power.press_time = -1.0


func forest(battle, fighter) -> void:
	fighter.atien.forest_left = FOREST_WAIT
	var bounds: Rect2 = battle.cover.bounds.grow(-20.0)
	var planting: Array[Vector2] = []
	for index in range(160):
		var point := Vector2(
			battle.battle_rng.randf_range(bounds.position.x, bounds.end.x),
			battle.battle_rng.randf_range(bounds.position.y, bounds.end.y)).round()
		if battle.cover.is_clear(point, 10.0) and not planting.any(func(at: Vector2) -> bool: return point.distance_to(at) < 60.0):
			planting.append(point)
			if planting.size() == 4:
				break
	for point in planting:
		summon(battle, fighter, Kind.TREE, point)


func summon(battle, fighter, kind: Kind, at := Vector2.INF):
	var unit := Unit.new(kind)
	var hp := 1
	match kind:
		Kind.TREE: hp = maxi(1, roundi(_base_health(fighter) * 0.10))
		Kind.STONE: hp = 44
		Kind.FIRE: hp = 23
		Kind.ICE: hp = 18
		Kind.DRAGON: hp = _base_health(fighter)
	if kind == Kind.DRAGON:
		unit.aloft = ENTRANCE
		unit.attack_left = 1.0
	if kind == Kind.TREE:
		unit.attack_left = 1.0
	if at == Vector2.INF:
		at = _near_owner(battle, fighter)
	var actor = battle._spawn_atien_unit(fighter, unit, at, hp)
	if unit.aloft == 0.0:
		effect(Cue.SUMMON, at, fighter.facing, 15.0 if kind < Kind.TREE else 30.0, 0.54, kind)
	return actor


func _base_health(fighter) -> int:
	return fighter.atien.rider_max if fighter.atien != null and fighter.atien.mounted else fighter.max_health


func _near_owner(battle, fighter) -> Vector2:
	var from: Vector2 = fighter.position
	var preferred: Vector2 = -fighter.facing if not fighter.facing.is_zero_approx() else Vector2.LEFT
	for index in range(8):
		var candidate: Vector2 = (from + preferred.rotated(index * TAU / 8.0) * 31.0).round()
		if battle.cover.is_clear(candidate, 11.0):
			return candidate
	return from


func cast_dragon(battle, fighter) -> bool:
	var power: Power = fighter.atien
	if power == null or power.dragon_left > 0.0:
		return false
	var dragon = power.active_dragon()
	if dragon == null:
		dragon = summon(battle, fighter, Kind.DRAGON)
		power.dragon = weakref(dragon)
	elif dragon.atien_unit.aloft == 0.0 and not power.mounted:
		dragon.position = _near_owner(battle, fighter)
		dragon.atien_unit.returning = 2.0
		effect(Cue.RECALL, dragon.position, fighter.facing, 38.0, 0.65)
	return true


func toggle_mount(battle, fighter) -> bool:
	var power: Power = fighter.atien
	var dragon = power.active_dragon()
	if dragon == null or dragon.health <= 0 or dragon.atien_unit.aloft > 0.0:
		return false
	if power.mounted:
		dragon.position = _near_owner(battle, fighter)
		var pool: int = fighter.health
		var minimum: int = maxi(1, pool - power.rider_max)
		var ceiling: int = mini(dragon.max_health, pool - 1)
		dragon.health = clampi(roundi(pool * power.dragon_share), minimum, ceiling) if ceiling >= minimum else 0
		fighter.health = pool - dragon.health
		fighter.max_health = power.rider_max
		dragon.atien_unit.hidden = false
		dragon.atien_unit.returning = 0.5
		power.mounted = false
		if dragon.health <= 0:
			defeated(dragon)
	elif fighter.position.distance_squared_to(dragon.position) <= 45.0 * 45.0:
		power.rider_max = fighter.max_health
		fighter.max_health += dragon.max_health
		fighter.health += dragon.health
		power.dragon_share = float(dragon.health) / fighter.health
		power.mounted = true
		dragon.atien_unit.hidden = true
	else:
		return false
	power.press_time = -1.0
	effect(Cue.RECALL, fighter.position, fighter.facing, 39.0, 0.56)
	return true


func defeated(fighter) -> void:
	if fighter.atien != null and fighter.atien.mounted:
		var mounted_dragon = fighter.atien.active_dragon()
		fighter.max_health = fighter.atien.rider_max
		fighter.atien.mounted = false
		if mounted_dragon != null:
			mounted_dragon.health = 0
			defeated(mounted_dragon)
	var unit: Unit = fighter.atien_unit
	if unit == null or unit.kind != Kind.DRAGON:
		return
	var owner = fighter.summon_owner
	if owner.atien != null and owner.atien.active_dragon() == fighter:
		owner.atien.dragon = null
		owner.atien.dragon_left = DRAGON_WAIT
	effect(Cue.POP, fighter.position, fighter.facing, 54.0, 0.8, Kind.DRAGON)


func obscured(fighter) -> bool:
	var unit: Unit = fighter.atien_unit
	return unit != null and (unit.hidden or unit.aloft > 0.0)


func enemies(battle, fighter) -> Array:
	if fighter.liujing_domain != 0:
		return []
	return battle._combat_targets(battle._opponent_of(fighter)).filter(
		func(target): return not battle._fantasy_allied(fighter, target) and not battle._combat_invulnerable(target))


func nearest(battle, fighter):
	var best = null
	var squared := INF
	for target in enemies(battle, fighter):
		var distance: float = fighter.position.distance_squared_to(target.position)
		if distance < squared:
			best = target
			squared = distance
	return best


func slow_scale(battle, fighter) -> float:
	for field in fields:
		if (field.ice and not battle._fantasy_allied(field.source, fighter) and fighter.liujing_domain == 0
				and field.at.distance_squared_to(fighter.position) <= ICE_RADIUS * ICE_RADIUS):
			return 0.40
	return 0.70 if fighter.atien_slow > 0.0 else 1.0


func drive(battle, actor, delta: float) -> void:
	var unit: Unit = actor.atien_unit
	actor.pose_time += delta
	actor.walking = false
	unit.motion_left = maxf(0.0, unit.motion_left - delta)
	if unit.motion_left == 0.0:
		unit.motion = Motion.REST
	var owner = actor.summon_owner
	if unit.hidden:
		actor.position = owner.position
		return
	if unit.aloft > 0.0:
		_entrance(battle, actor, delta)
		return
	if unit.returning > 0.0:
		unit.returning -= delta
		return
	unit.attack_left -= delta
	if unit.kind == Kind.TREE:
		if unit.attack_left <= 0.0:
			unit.attack_left += 1.0
			_heal(battle, actor)
		return
	if actor.stun_left > 0.0 or actor.frozen_left > 0.0 or actor.wang_down_left > 0.0 or actor.knockback_ticks > 0:
		battle._advance_knockback(actor, battle._opponent_of(actor))
		unit.breath = 0.0
		return
	var target = nearest(battle, actor)
	if target == null:
		unit.breath = 0.0
		return
	var distance: float = actor.position.distance_to(target.position)
	var reach := 17.0
	var speed := 69.0
	match unit.kind:
		Kind.MOUSE: reach = 21.0
		Kind.STONE:
			reach = 36.0
			speed = 69.0
		Kind.FIRE:
			reach = 55.0 + unit.breath
			speed = 82.0
		Kind.ICE:
			reach = 24.0
			speed = 100.0
		Kind.DRAGON:
			reach = 53.0
			speed = 148.0
	var direct: bool = battle.cover.first_hit(actor.position, target.position) == null
	if distance > reach or not direct:
		unit.breath = 0.0
		unit.windup = 0.0
		var step: float = speed * battle._movement_scale(actor) * delta
		var radius := 6.0 if unit.kind <= Kind.GREEN else 10.0
		var waypoint: Vector2 = battle.cover.route(actor.position, target.position, radius, step * 1.8)
		var movement: Vector2 = actor.position.direction_to(waypoint)
		var previous: Vector2 = actor.position
		actor.position = battle.cover.move_body(previous, previous + movement * step, radius)
		actor.walking = actor.position != previous
		if movement.length_squared() > 0.0:
			actor.facing = movement
		return
	actor.facing = actor.position.direction_to(target.position)
	if unit.kind == Kind.FIRE:
		unit.breath = minf(52.0, unit.breath + 29.0 * delta)
	if unit.attack_left > 0.0:
		return
	match unit.kind:
		Kind.MOUSE:
			unit.attack_left = 0.86
			unit.animate(Motion.LUNGE, 0.23)
			battle._apply_damage(target, 2, actor)
			effect(Cue.SCRATCH, target.position, actor.facing, 10.0, 0.26, unit.kind)
		Kind.RED, Kind.BLUE, Kind.GREEN:
			_slime_hit(battle, actor, target)
		Kind.STONE:
			unit.windup += delta
			if unit.windup >= 0.24:
				unit.windup = 0.0
				unit.attack_left = 1.16
				unit.animate(Motion.PUNCH, 0.34)
				battle._receive_push_hit(actor, target, actor.facing, 11, 3)
				effect(Cue.STONE_HIT, target.position, actor.facing, 32.0, 0.47)
		Kind.FIRE:
			unit.attack_left = 0.36
			unit.animate(Motion.BREATH, 0.36)
			for enemy in enemies(battle, actor):
				var rel: Vector2 = enemy.position - actor.position
				var along: float = rel.dot(actor.facing)
				if along > 0.0 and along <= reach + 3.0 and absf(rel.cross(actor.facing)) < 9.0 + along * 0.21 \
						and battle.cover.first_hit(actor.position, enemy.position) == null:
					battle._apply_damage(enemy, 2, actor)
			effect(Cue.BREATH, actor.position, actor.facing, reach, 0.41, Kind.FIRE)
		Kind.ICE:
			for enemy in enemies(battle, actor):
				if actor.position.distance_squared_to(enemy.position) <= 46.0 * 46.0:
					battle._apply_damage(enemy, maxi(1, roundi(enemy.max_health * 0.10)), actor)
					enemy.frozen_left = maxf(enemy.frozen_left, 2.0)
			fields.append(Field.new(owner, actor.position, 10.0, true))
			actor.health = 0
			effect(Cue.SNOW, actor.position, actor.facing, ICE_RADIUS, 0.78, Kind.ICE)
		Kind.DRAGON:
			unit.attack_left = [0.68, 0.92, 0.74][unit.phase]
			unit.animate([Motion.CLAW, Motion.BITE, Motion.SCRATCH][unit.phase], 0.39)
			battle._receive_push_hit(actor, target, actor.facing, [5, 7, 4][unit.phase], [2, 4, 1][unit.phase])
			effect([Cue.CLAW, Cue.BITE, Cue.SCRATCH][unit.phase], target.position, actor.facing, 37.0, 0.47, Kind.DRAGON)
			unit.phase = (unit.phase + 1) % 3


func _heal(battle, tree) -> void:
	var healed := false
	for ally in battle._fantasy_allies(tree):
		if ally == tree or obscured(ally) or ally.health >= ally.max_health:
			continue
		if tree.position.distance_squared_to(ally.position) <= TREE_RADIUS * TREE_RADIUS:
			ally.atien_heal_fraction += ally.max_health * 0.05
			var amount: int = floori(ally.atien_heal_fraction + 0.000001)
			ally.atien_heal_fraction -= amount
			if amount > 0:
				ally.health = mini(ally.max_health, ally.health + amount)
				healed = true
	if healed:
		tree.atien_unit.animate(Motion.HEAL, 0.8)
		effect(Cue.HEAL, tree.position, Vector2.RIGHT, TREE_RADIUS, 0.8)


func _slime_hit(battle, actor, target) -> void:
	var kind: Kind = actor.atien_unit.kind
	if kind == Kind.RED:
		for enemy in enemies(battle, actor):
			if actor.position.distance_squared_to(enemy.position) <= 31.0 * 31.0:
				battle._apply_damage(enemy, 5, actor)
	else:
		battle._apply_damage(target, 2, actor)
		if kind == Kind.BLUE:
			target.atien_slow = maxf(target.atien_slow, 2.5)
		elif target.health > 0:
			poisons.append(Poison.new(actor, target))
	actor.health = 0
	effect(Cue.POP, actor.position, actor.facing, 29.0, 0.5, kind)


func _entrance(battle, dragon, delta: float) -> void:
	var unit: Unit = dragon.atien_unit
	unit.aloft = maxf(0.0, unit.aloft - delta)
	unit.attack_left -= delta
	if unit.attack_left <= 0.000001:
		unit.attack_left += 1.0
		for target in enemies(battle, dragon):
			battle._apply_damage(target, 2, dragon)
	if unit.aloft <= 0.000001:
		unit.aloft = 0.0
		dragon.position = _near_owner(battle, dragon.summon_owner)
		unit.returning = 1.3
		unit.attack_left = 0.35
		unit.animate(Motion.LAND, 0.66)
		effect(Cue.LAND, dragon.position, dragon.facing, 68.0, 0.95)


func step(battle, delta: float) -> void:
	for index in range(cues.size() - 1, -1, -1):
		cues[index].left -= delta
		if cues[index].left <= 0.0:
			cues.remove_at(index)
	for index in range(poisons.size() - 1, -1, -1):
		var poison := poisons[index]
		var target = poison.target.get_ref()
		if target == null or target.health <= 0:
			poisons.remove_at(index)
			continue
		poison.next_tick -= delta
		if poison.next_tick <= 0.000001:
			poison.next_tick += 1.0
			poison.remaining -= 1
			battle._apply_damage(target, 1, poison.source)
			if poison.remaining == 0:
				poisons.remove_at(index)
	for index in range(shots.size() - 1, -1, -1):
		if _step_shot(battle, shots[index], delta):
			shots.remove_at(index)
	for index in range(fields.size() - 1, -1, -1):
		var field := fields[index]
		field.duration -= delta
		field.next_tick -= delta
		if not field.ice and field.next_tick <= 0.000001:
			field.next_tick += 1.0
			for target in enemies(battle, field.source):
				if field.at.distance_squared_to(target.position) <= BURN_RADIUS * BURN_RADIUS:
					battle._apply_damage(target, 1, field.source)
		if field.duration <= 0.000001:
			fields.remove_at(index)


func _step_shot(battle, shot: Shot, delta: float) -> bool:
	shot.life -= delta
	var target = shot.target.get_ref()
	if target == null or target.health <= 0 or battle._combat_invulnerable(target) or target.liujing_domain != 0:
		target = nearest(battle, shot.source)
		if target != null:
			shot.target = weakref(target)
	if target != null:
		shot.velocity = shot.at.direction_to(target.position) * 126.0
	var previous := shot.at
	shot.at += shot.velocity * delta
	var struck: bool = target != null and shot.at.distance_squared_to(target.position) <= 13.0 * 13.0
	var wall = battle.cover.first_hit(previous, shot.at)
	if not struck and shot.life > 0.0 and wall == null:
		return false
	if wall != null:
		shot.at = previous
	for enemy in enemies(battle, shot.source):
		if shot.at.distance_squared_to(enemy.position) <= BURN_RADIUS * BURN_RADIUS:
			battle._apply_damage(enemy, 5, shot.source)
	fields.append(Field.new(shot.source, shot.at, 3.0, false))
	effect(Cue.BURN, shot.at, shot.velocity.normalized(), BURN_RADIUS, 0.67)
	return true


func effect(kind: Cue, at: Vector2, direction: Vector2, radius: float, length: float, variant := -1) -> void:
	cues.append({"kind": kind, "at": at, "direction": direction, "radius": radius, "left": length,
		"length": length, "variant": variant})
