extends RefCounted

class Kit:
	var moves: Array
	var tint: Color
	var cooldowns := PackedFloat32Array([0.0, 0.0, 0.0, 0.0])
	var pending: Array = []
	var elapsed := 0.0
	var pose_left := 0.0
	var shield := 0
	var shield_left := 0.0

	func _init(entry: Dictionary) -> void:
		moves = entry.moves
		tint = entry.accent

	func absorb(amount: int) -> int:
		var spent := mini(shield, amount)
		shield -= spent
		return amount - spent

	func range_for_basic() -> float:
		var action: Dictionary = moves[0].actions[0]
		return float(action.get("reach", action.get("radius", 60.0)))


class Shot:
	var source
	var target
	var at: Vector2
	var heading: Vector2
	var travel: float
	var config: Dictionary

	func _init(fighter, selected, action: Dictionary, direction: Vector2) -> void:
		source = fighter
		target = selected if action.homing else null
		heading = direction
		at = fighter.position + heading * 10.0
		travel = action.reach
		config = action


var shots: Array[Shot] = []
var effects: Array[Dictionary] = []


func reset() -> void:
	shots.clear()
	effects.clear()


func advance(fighter, delta: float) -> void:
	fighter.workshop_slow_left = maxf(0.0, fighter.workshop_slow_left - delta)
	var kit: Kit = fighter.workshop
	if kit == null:
		return
	for index in range(kit.cooldowns.size()):
		kit.cooldowns[index] = maxf(0.0, kit.cooldowns[index] - delta)
	kit.pose_left = maxf(0.0, kit.pose_left - delta)
	kit.shield_left = maxf(0.0, kit.shield_left - delta)
	if kit.shield_left == 0.0:
		kit.shield = 0


func control(battle, fighter, opponent, direction: Vector2, attack: StringName, skill: int, delta: float) -> void:
	var kit: Kit = fighter.workshop
	fighter.walking = false
	fighter.pose_time += delta
	if fighter.health <= 0 or fighter.stun_left > 0.0 or fighter.knockback_ticks > 0 or fighter.frozen_left > 0.0:
		kit.pending.clear()
		fighter.attack_tick = -1
		battle._advance_knockback(fighter, opponent)
		return
	if not direction.is_zero_approx():
		fighter.facing = direction.normalized()
		fighter.flip_x = fighter.facing.x < 0
	var slot: int = skill + 1 if skill >= 0 else (0 if battle._attack_pressed(fighter, attack) else -1)
	if slot >= 0 and kit.cooldowns[slot] == 0.0 and kit.pending.is_empty():
		var move: Dictionary = kit.moves[slot]
		kit.pending.assign(move.actions)
		kit.elapsed = 0.0
		kit.cooldowns[slot] = move.cooldown
		kit.pose_left = 0.23
	if not kit.pending.is_empty():
		kit.elapsed += delta
		while not kit.pending.is_empty() and kit.pending[0].at <= kit.elapsed + 0.00001:
			_act(battle, fighter, opponent, kit.pending.pop_front())
			kit.pose_left = 0.23
	fighter.attack_tick = (2 if not kit.pending.is_empty() else (7 if kit.pose_left > 0.0 else -1))
	var before: Vector2 = fighter.position
	battle._translate(fighter, opponent, direction * battle.SPEED * battle._movement_scale(fighter) * delta)
	fighter.walking = before != fighter.position


func _enemies(battle, fighter) -> Array:
	return battle._combat_targets(battle._opponent_of(fighter)).filter(
		func(enemy): return not battle._fantasy_allied(fighter, enemy) and not battle._combat_invulnerable(enemy))


func _nearest(battle, fighter, reach: float):
	var selected = null
	var nearest := reach * reach
	for target in _enemies(battle, fighter):
		var distance: float = fighter.position.distance_squared_to(target.position)
		if distance <= nearest and battle.cover.first_hit(fighter.position, target.position, 2.0) == null:
			selected = target
			nearest = distance
	return selected


func _act(battle, fighter, opponent, action: Dictionary) -> void:
	var at: Vector2 = fighter.position
	var heading: Vector2 = fighter.facing
	var tint: Color = fighter.workshop.tint
	match action.kind:
		"projectile":
			var selected = _nearest(battle, fighter, action.reach) if action.homing else null
			if selected != null:
				heading = at.direction_to(selected.position)
				fighter.facing = heading
			shots.append(Shot.new(fighter, selected, action, heading))
			_cue(at + heading * 14.0, 17.0, tint, 0.24)
		"slash":
			for enemy in _enemies(battle, fighter):
				var offset: Vector2 = enemy.position - at
				if (offset.length_squared() <= action.reach * action.reach
						and offset.normalized().dot(heading) >= 0.15 and battle.cover.first_hit(at, enemy.position) == null):
					_hit(battle, fighter, enemy, action)
			_cue(at + heading * action.reach * 0.45, action.reach * 0.58, tint, 0.28)
		"dash":
			var hit: Array = []
			var sections := ceili(float(action.reach) / 8.0)
			var stride := float(action.reach) / sections
			for index in range(sections):
				var before: Vector2 = fighter.position
				battle._translate(fighter, opponent, heading * stride)
				for enemy in _enemies(battle, fighter):
					var offset: Vector2 = enemy.position - fighter.position
					var contact_reach: float = battle._body_spacing(fighter, enemy) + stride
					if (maxf(absf(offset.x), absf(offset.y)) <= contact_reach
							and offset.dot(heading) >= 0.0 and not hit.has(enemy)
							and battle.cover.first_hit(fighter.position, enemy.position) == null):
						hit.append(enemy)
						_hit(battle, fighter, enemy, action)
				if before.is_equal_approx(fighter.position):
					break
			effects.append({"at": fighter.position, "from": at, "radius": 17.0, "tint": tint, "left": 0.36, "length": 0.36})
		"burst":
			for enemy in _enemies(battle, fighter):
				if at.distance_squared_to(enemy.position) <= action.radius * action.radius and battle.cover.first_hit(at, enemy.position) == null:
					_hit(battle, fighter, enemy, action)
			_cue(at, action.radius, tint, 0.51)
		"shield":
			fighter.workshop.shield = maxi(fighter.workshop.shield, action.amount)
			fighter.workshop.shield_left = maxf(fighter.workshop.shield_left, action.duration)
			_cue(at, 30.0, tint, 0.39)
		"heal":
			fighter.health = mini(fighter.health + int(action.amount), fighter.max_health)
			_cue(at, 24.0, Color("#a7fa9a"), 0.39)


func _hit(battle, source, target, action: Dictionary) -> void:
	battle._apply_damage(target, action.damage, source)
	var slow: float = action.get("slow", 0.0)
	if slow > 0.0 and (target.workshop_slow_left == 0.0 or 1.0 - slow <= target.workshop_slow_scale):
		target.workshop_slow_scale = 1.0 - slow
		target.workshop_slow_left = action.slow_duration
	_cue(target.position, 15.0, source.workshop.tint, 0.22)


func step(battle, delta: float) -> void:
	for index in range(effects.size() - 1, -1, -1):
		effects[index].left -= delta
		if effects[index].left <= 0.0:
			effects.remove_at(index)
	for index in range(shots.size() - 1, -1, -1):
		if _move_shot(battle, shots[index], delta):
			shots.remove_at(index)


func _move_shot(battle, shot: Shot, delta: float) -> bool:
	if shot.source.health <= 0 or shot.source.liujing_domain != 0:
		return true
	if (shot.target != null and shot.target.health > 0 and shot.target.liujing_domain == shot.source.liujing_domain
			and not battle._combat_invulnerable(shot.target)):
		var next: Vector2 = shot.at.direction_to(shot.target.position)
		if not next.is_zero_approx():
			shot.heading = next
	var distance := minf(shot.travel, float(shot.config.speed) * delta)
	var end := shot.at + shot.heading * distance
	var wall = battle.cover.first_hit(shot.at, end, 3.0)
	if wall != null:
		_cue(shot.at, 14.0, shot.source.workshop.tint, 0.23)
		return true
	for enemy in _enemies(battle, shot.source):
		var crossing := Geometry2D.get_closest_point_to_segment(enemy.position, shot.at, end)
		if enemy.position.distance_squared_to(crossing) <= 12.0 * 12.0:
			_hit(battle, shot.source, enemy, shot.config)
			return true
	shot.at = end
	shot.travel -= distance
	return shot.travel <= 0.00001


func _cue(at: Vector2, radius: float, tint: Color, length: float) -> void:
	effects.append({"at": at, "radius": radius, "tint": tint, "left": length, "length": length})


func draw_fighter(surface: CanvasItem, fighter) -> void:
	var kit: Kit = fighter.workshop
	if kit.shield > 0:
		surface.draw_arc(fighter.position - Vector2(0, 8), 24.0, 0.1, TAU - 0.1, 32, Color(kit.tint, 0.62), 2.0)
	if not kit.pending.is_empty() and kit.pending[0].kind == "burst":
		var radius: float = kit.pending[0].radius
		surface.draw_arc(fighter.position, radius, 0.0, TAU, 54, Color(kit.tint, 0.44), 1.3)


func draw_effects(surface: CanvasItem) -> void:
	for shot in shots:
		var at := shot.at - Vector2(0, 9)
		var tint: Color = shot.source.workshop.tint
		surface.draw_line(at - shot.heading * 16.0, at + shot.heading * 5.0, Color(tint, 0.42), 6.0)
		surface.draw_line(at - shot.heading * 7.0, at + shot.heading * 9.0, tint, 2.0)
		surface.draw_circle(at, 3.0, Color.WHITE)
	for effect in effects:
		var alpha: float = effect.left / effect.length
		var tint: Color = effect.tint
		var at: Vector2 = effect.at
		if effect.has("from"):
			surface.draw_line(effect.from - Vector2(0, 8), at - Vector2(0, 8), Color(tint, alpha * 0.58), 8.0)
		var radius: float = effect.radius * (0.38 + (1.0 - alpha) * 0.62)
		surface.draw_arc(at, radius, 0.0, TAU, 36, Color(tint, alpha * 0.74), 2.0)
		for index in range(6):
			var ray := Vector2.from_angle(float(index) * TAU / 6.0)
			var point := at + ray * radius
			surface.draw_line(point, point + ray * 5.0, Color(tint, alpha * 0.85), 1.0)
