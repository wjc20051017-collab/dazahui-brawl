extends RefCounted

const Power := preload("res://wu_power.gd")
enum Cue { CUT, HIT, FIRE, SMOKE, ELECTRIC, CRASH, ENCHANT }

class Fireball:
	var owner
	var target: WeakRef
	var position: Vector2
	var direction: Vector2
	var charge: float
	var age := 0.0

	func _init(source, enemy, seconds: float) -> void:
		owner = source
		target = weakref(enemy)
		direction = owner.facing
		position = owner.position + direction * 14.0
		charge = seconds

class Burn:
	var owner
	var target: WeakRef
	var left := Power.BURN_TIME
	var clock := 0.0

	func _init(source, enemy) -> void:
		owner = source
		target = weakref(enemy)

class Descent:
	var owner
	var target: WeakRef
	var age := 0.0
	var landed := 0

	func _init(source, enemy) -> void:
		owner = source
		target = weakref(enemy)

var effects: Array[Dictionary] = []
var fireballs: Array[Fireball] = []
var burns: Array[Burn] = []
var descents: Array[Descent] = []


func reset() -> void:
	effects.clear()
	fireballs.clear()
	burns.clear()
	descents.clear()


func dismiss_clone(fighter) -> void:
	_cue(Cue.SMOKE, fighter.position, fighter.facing, 0.40, 26.0, 0)


func tick_effects(delta: float) -> void:
	for index in range(effects.size() - 1, -1, -1):
		effects[index].left -= delta
		if effects[index].left <= 0.0:
			effects.remove_at(index)


func advance(fighter, delta: float, rate: float) -> void:
	var power: Power = fighter.wu
	power.fire_left = _down(power.fire_left, delta)
	power.enchant_left = _down(power.enchant_left, delta)
	power.enchant_cooldown = _down(power.enchant_cooldown, delta)
	power.ultimate_left = _down(power.ultimate_left, delta)
	power.combo_left = _down(power.combo_left, delta)
	power.attack_left = _down(power.attack_left, delta * rate)


func control(battle, fighter, other, move: Vector2, attack: StringName, skill: int, delta: float) -> void:
	var power: Power = fighter.wu
	fighter.pose_time += delta
	fighter.walking = false
	if fighter.health <= 0 or fighter.stun_left > 0.0 or fighter.knockback_ticks > 0:
		power.windup = 0.0
		fighter.attack_tick = -1
		battle._advance_knockback(fighter, other)
		return
	if not move.is_zero_approx():
		fighter.facing = move.normalized()
	if skill == 1:
		enchant(fighter)
	elif skill == 2:
		cast_ultimate(battle, fighter, other)
	_charge(battle, fighter, other, skill == 0, delta)
	if power.windup > 0.0:
		power.windup = _down(power.windup, delta * battle._fantasy_attack_rate(fighter))
		if power.windup == 0.0:
			_basic(battle, fighter, other)
	if power.attack_left == 0.0 and (battle._attack_held(fighter, attack) or battle._attack_pressed(fighter, attack)):
		var stage := power.combo_stage if power.combo_left > 0.0 else 0
		power.active_stage = stage
		power.combo_stage = (stage + 1) % Power.MELEE_DAMAGE.size()
		power.windup = Power.WINDUP[stage]
		power.attack_left = Power.RECOVERY[stage]
		power.combo_left = Power.COMBO_WINDOW
		power.attack_heading = fighter.facing
	fighter.attack_tick = -1 if power.attack_left == 0.0 else (2 if power.windup > 0.0 else 7)
	var previous: Vector2 = fighter.position
	battle._translate(fighter, other, move * Power.MOVE_SPEED * battle._movement_scale(fighter) * delta)
	fighter.walking = not previous.is_equal_approx(fighter.position)


func _charge(battle, fighter, other, pressed: bool, delta: float) -> void:
	var power: Power = fighter.wu
	var held: bool = battle._first_skill_held(fighter)
	if held and power.fire_left == 0.0:
		power.charging = true
		power.charge += delta
	elif power.charging or (pressed and not held and power.fire_left == 0.0):
		var enemy = _choose_enemy(battle, fighter, other)
		if enemy != null:
			fireballs.append(Fireball.new(fighter, enemy, power.charge))
			power.fire_left = Power.FIRE_COOLDOWN
			_cue(Cue.FIRE, fighter.position + fighter.facing * 13.0, fighter.facing, 0.28,
				Power.fire_radius(power.charge), 0)
		power.charging = false
		power.charge = 0.0


func enchant(fighter) -> void:
	var power: Power = fighter.wu
	if power.enchant_cooldown > 0.0:
		return
	power.enchant_left = Power.ENCHANT_TIME
	power.enchant_cooldown = Power.ENCHANT_COOLDOWN
	_cue(Cue.ENCHANT, fighter.position, fighter.facing, 0.69, 53.0, 0, true)


func _basic(battle, fighter, opponent) -> void:
	var power: Power = fighter.wu
	var stage := power.active_stage
	var heading := power.attack_heading
	var enhanced := power.enchant_left > 0.0
	if stage == 3:
		var target = _choose_enemy(battle, fighter, opponent)
		if target != null:
			var point: Vector2 = fighter.position - heading * 19.0 + heading.orthogonal() * 24.0
			var clone = battle._spawn_wu_clone(fighter, target, point, Power.Clone.ONE_SWING)
			clone.wu_clone_enchant = power.enchant_left
			_cue(Cue.SMOKE, clone.position, heading, 0.44, 31.0, 0)
		return
	var reach: float = Power.MELEE_REACH[stage]
	var damage: int = Power.MELEE_DAMAGE[stage]
	_cue(Cue.CUT, fighter.position, heading, 0.30, reach, stage, enhanced)
	for enemy in battle._combat_targets(opponent):
		if not _eligible(battle, fighter, enemy):
			continue
		var offset: Vector2 = enemy.position - fighter.position
		if (offset.length_squared() <= reach * reach and heading.dot(offset.normalized()) >= Power.MELEE_ARC[stage]
				and battle.cover.first_hit(fighter.position, enemy.position) == null):
			_hit_melee(battle, fighter, enemy, heading, damage, enhanced)
	battle.cover.strike(fighter.position, heading, reach, Power.MELEE_ARC[stage],
		damage + (Power.ENCHANT_DAMAGE if enhanced else 0), fighter.half_damage)


func _hit_melee(battle, fighter, enemy, heading: Vector2, damage: int, enhanced: bool) -> void:
	if battle._combat_invulnerable(enemy):
		return
	battle._receive_push_hit(fighter, enemy, heading, damage + (Power.ENCHANT_DAMAGE if enhanced else 0), 3)
	_cue(Cue.HIT, enemy.position, heading, 0.29, 24.0, 0, enhanced)
	if enhanced and enemy.health > 0:
		enemy.stun_left = maxf(enemy.stun_left, Power.LIGHTNING_STUN)
		_cue(Cue.ELECTRIC, enemy.position, heading, 0.44, 40.0, 0, true)
		for burn in burns:
			if burn.target.get_ref() == enemy:
				burn.owner = fighter
				burn.left = Power.BURN_TIME
				return
		burns.append(Burn.new(fighter, enemy))


func drive_clone(battle, clone, delta: float) -> void:
	var preferred = clone.wu_clone_target.get_ref()
	var enemy = _choose_enemy(battle, clone, preferred)
	clone.pose_time += delta
	clone.walking = false
	clone.wu_clone_enchant = _down(clone.wu_clone_enchant, delta)
	clone.wu_clone_recovery = _down(clone.wu_clone_recovery, delta)
	if enemy == null:
		clone.attack_tick = -1
		return
	if clone.knockback_ticks > 0 or clone.stun_left > 0.0 or clone.frozen_left > 0.0 or clone.wang_down_left > 0.0:
		clone.wu_clone_windup = 0.0
		clone.attack_tick = -1
		battle._advance_knockback(clone, enemy)
		return
	var target_pos: Vector2 = enemy.position
	var direction: Vector2 = clone.position.direction_to(target_pos)
	if not direction.is_zero_approx():
		clone.facing = direction
	var one_swing: bool = clone.wu_clone_kind == Power.Clone.ONE_SWING
	var reach := 46.0 if one_swing else 40.0
	var near: bool = clone.position.distance_squared_to(target_pos) <= reach * reach and battle.cover.first_hit(clone.position, target_pos) == null
	if clone.wu_clone_windup > 0.0:
		clone.wu_clone_windup = _down(clone.wu_clone_windup, delta)
		if clone.wu_clone_windup == 0.0 and near and not battle._combat_invulnerable(enemy):
			clone.attack_tick = 7
			var enhanced: bool = one_swing and clone.wu_clone_enchant > 0.0
			_cue(Cue.CUT, clone.position, clone.facing, 0.29, reach, 1, enhanced)
			if one_swing:
				_hit_melee(battle, clone, enemy, clone.facing, Power.MELEE_DAMAGE[3], enhanced)
				_cue(Cue.SMOKE, clone.position, clone.facing, 0.40, 26.0, 0)
				clone.health = 0
			else:
				battle._apply_damage(enemy, roundi(enemy.max_health * Power.DROP_ATTACK_SHARE), clone, true)
		return
	if near and clone.wu_clone_recovery == 0.0:
		clone.wu_clone_windup = Power.COPY_SLASH_WINDUP
		clone.wu_clone_recovery = 0.63
		clone.attack_tick = 2
	elif not near:
		var from: Vector2 = clone.position
		var pace := 190.0 if one_swing else 132.0
		var next: Vector2 = battle.cover.route(from, target_pos, 10.0, pace * delta * 1.6)
		battle._translate(clone, enemy, from.direction_to(next) * pace * battle._movement_scale(clone) * delta)
		clone.walking = not from.is_equal_approx(clone.position)
		clone.attack_tick = -1
	elif clone.wu_clone_recovery < 0.40:
		clone.attack_tick = -1


func cast_ultimate(battle, fighter, other, borrowed := false) -> bool:
	if not borrowed and fighter.wu.ultimate_left > 0.0:
		return false
	var enemy = _choose_enemy(battle, fighter, other)
	if enemy == null:
		return false
	if not borrowed:
		fighter.wu.ultimate_left = Power.ULTIMATE_COOLDOWN
	descents.append(Descent.new(fighter, enemy))
	_cue(Cue.SMOKE, fighter.position, fighter.facing, 0.49, 41.0, 0)
	return true


func step_timeline(battle, delta: float) -> void:
	for index in range(burns.size() - 1, -1, -1):
		var burn := burns[index]
		var target = burn.target.get_ref()
		if target == null or target.health <= 0:
			burns.remove_at(index)
			continue
		burn.clock += minf(delta, burn.left)
		burn.left = _down(burn.left, delta)
		while burn.clock + 0.000001 >= 1.0 and target.health > 0:
			burn.clock -= 1.0
			battle._apply_damage(target, Power.BURN_DAMAGE, burn.owner, true)
			_cue(Cue.ELECTRIC, target.position, Vector2.UP, 0.27, 29.0, 0, true)
		if burn.left == 0.0:
			burns.remove_at(index)
	for index in range(descents.size() - 1, -1, -1):
		var descent := descents[index]
		var enemy = _choose_enemy(battle, descent.owner, descent.target.get_ref())
		if enemy == null:
			continue
		descent.target = weakref(enemy)
		descent.age += delta
		if descent.age + 0.000001 < Power.DROP_BEATS[descent.landed]:
			continue
		var ring := Vector2.from_angle(descent.landed * 2.39996 + 0.43) * (24.0 + (descent.landed % 2) * 12.0)
		var at: Vector2 = enemy.position
		battle._spawn_wu_clone(descent.owner, enemy, at + ring, Power.Clone.LANDING)
		battle._apply_damage(enemy, roundi(enemy.max_health * Power.DROP_DAMAGE_SHARE), descent.owner, true)
		_cue(Cue.CRASH, at, ring.normalized(), 0.62, 88.0, descent.landed)
		battle._start_dorm_shake(ring.normalized(), 4.0 + descent.landed * 0.44, 0.18)
		descent.landed += 1
		if descent.landed == Power.DROP_BEATS.size():
			descents.remove_at(index)


func step_fireballs(battle, delta: float) -> void:
	for index in range(fireballs.size() - 1, -1, -1):
		var shot := fireballs[index]
		var enemy = _choose_enemy(battle, shot.owner, shot.target.get_ref())
		shot.age += delta
		var radius := Power.fire_radius(shot.charge)
		if enemy == null:
			var drift := shot.position + shot.direction * Power.FIRE_SPEED * delta
			if not battle.cover.bounds.has_point(drift):
				shot.direction = -shot.direction
			shot.position = drift.clamp(battle.cover.bounds.position, battle.cover.bounds.end)
			continue
		shot.target = weakref(enemy)
		var aim: Vector2 = shot.position.direction_to(enemy.position)
		if not aim.is_zero_approx():
			shot.direction = aim
		var next := shot.position + shot.direction * Power.FIRE_SPEED * delta
		var contact := Geometry2D.get_closest_point_to_segment(enemy.position, shot.position, next)
		var hit_radius: float = radius + 8.0 * battle._body_scale(enemy)
		var hit: bool = contact.distance_squared_to(enemy.position) <= hit_radius * hit_radius
		if battle._willow_intercepts(shot.owner, shot.position, contact if hit else next, radius):
			fireballs.remove_at(index)
		elif hit:
			_explode(battle, shot, enemy)
			fireballs.remove_at(index)
		else:
			shot.position = next


func _explode(battle, shot: Fireball, target) -> void:
	var center: Vector2 = target.position
	var blast := Power.blast_radius(shot.charge)
	var damage := Power.fire_damage(shot.charge)
	for enemy in battle._combat_targets(target):
		if _eligible(battle, shot.owner, enemy) and center.distance_squared_to(enemy.position) <= blast * blast:
			battle._apply_damage(enemy, damage, shot.owner)
	for cover in battle.cover.items:
		if cover.breakable and cover.hp > 0:
			var point: Vector2 = center.clamp(cover.rect.position, cover.rect.end)
			if center.distance_squared_to(point) <= blast * blast:
				battle.cover.damage(cover, damage, shot.owner.half_damage)
	_cue(Cue.FIRE, center, shot.direction, 0.62, blast, 1)
	battle._start_dorm_shake(shot.direction, minf(7.5, 2.6 + shot.charge * 0.77), 0.28)


func _eligible(battle, fighter, target) -> bool:
	return (target != null and target.health > 0 and target.liujing_domain == fighter.liujing_domain
		and not battle._fantasy_allied(fighter, target))


func _choose_enemy(battle, fighter, preferred):
	if _eligible(battle, fighter, preferred):
		return preferred
	var opponent = battle._opponent_of(fighter)
	for candidate in battle._combat_targets(opponent):
		if _eligible(battle, fighter, candidate):
			return candidate
	return null


func _down(value: float, delta: float) -> float:
	return 0.0 if value <= delta + 0.000001 else value - delta


func _cue(kind: Cue, position: Vector2, direction: Vector2, length: float, size: float, stage: int,
		enhanced := false) -> void:
	effects.append({"kind": kind, "at": position, "direction": direction, "left": length,
		"length": length, "size": size, "stage": stage, "enhanced": enhanced})
