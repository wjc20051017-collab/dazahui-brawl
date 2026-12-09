extends RefCounted

const Power := preload("res://rx_power.gd")
const Roster := preload("res://character_roster.gd")
enum Cue { FLAG, PLANT, CRASH, BLINK, LIFT, LAND, FLAG_IMPACT }
enum Finish { WAITING, CONVERGENCE, FLAG_COMBO }

class Shot:
	var owner
	var target: WeakRef
	var position: Vector2
	var heading: Vector2
	var lead: float
	var age := 0.0
	var damage: int
	var wave: bool
	var track_time := 0.0
	var contacted_cover: Dictionary = {}

	func _init(source, start: Vector2, direction: Vector2, enemy = null, wait := 0.0, sonic := false) -> void:
		owner = source
		position = start
		heading = direction
		target = weakref(enemy) if enemy != null else null
		lead = wait
		wave = sonic

class Pin:
	var owner
	var target: WeakRef
	var left := Power.TROPHY_WINDOW
	var next_cut := 0.0
	var cuts := 0
	var finish := Finish.WAITING
	var flag_heading := Vector2.RIGHT

	func _init(source, enemy) -> void:
		owner = source
		target = weakref(enemy)

class Beam:
	var owner
	var target: WeakRef
	var start: Vector2
	var heading: Vector2
	var length: float
	var charge: float
	var age := 0.0
	var next_tick := 0.0

	func _init(source, seconds: float) -> void:
		owner = source
		heading = owner.facing
		start = owner.position + heading * 12.0
		charge = seconds

var shots: Array[Shot] = []
var trophies: Array[Pin] = []
var beams: Array[Beam] = []
var effects: Array[Dictionary] = []


func reset() -> void:
	shots.clear()
	trophies.clear()
	beams.clear()
	effects.clear()


func pinned(fighter) -> bool:
	for pin in trophies:
		if pin.left > 0.0 and pin.owner.health > 0 and pin.target.get_ref() == fighter and pin.owner.liujing_domain == fighter.liujing_domain:
			return true
	return false


func advance(battle, fighter, opponent, delta: float) -> void:
	var power: Power = fighter.rx
	power.car_left = maxf(0.0, power.car_left - delta)
	power.trophy_left = maxf(0.0, power.trophy_left - delta)
	power.attack_left = maxf(0.0, power.attack_left - delta * battle._fantasy_attack_rate(fighter))
	if power.air_left <= 0.0:
		return
	power.air_left = maxf(0.0, power.air_left - delta)
	if power.air_left == 0.0:
		power.armored = true
		fighter.body_sheet = Roster.entry(Roster.RX).armor_body
		_land(battle, fighter, opponent)


func control(battle, fighter, opponent, move: Vector2, action: StringName, skill: int, delta: float) -> void:
	var power: Power = fighter.rx
	fighter.pose_time += delta
	fighter.walking = false
	if power.air_left > 0.0:
		return
	if fighter.health <= 0 or fighter.stun_left > 0.0 or fighter.knockback_ticks > 0:
		_cancel(fighter)
		battle._advance_knockback(fighter, opponent)
		return
	for combo in trophies:
		if combo.owner == fighter and combo.finish == Finish.FLAG_COMBO and combo.cuts < Power.FLAG_COMBO_DAMAGE.size():
			fighter.attack_tick = 7 if combo.next_cut > Power.FLAG_COMBO_INTERVAL * 0.48 else 2
			return
	if not move.is_zero_approx():
		fighter.facing = move.normalized()
	if skill == 2 and not power.spent:
		power.spent = true
		power.air_left = Power.LAND_TIME
		_cancel(fighter)
		_cue(Cue.LIFT, fighter.position, fighter.facing, Power.LAND_TIME, 67.0)
		return
	var pressed: bool = battle._attack_pressed(fighter, action)
	var held: bool = battle._attack_held(fighter, action)
	if skill == 1:
		_open_trophy(battle, fighter, opponent)
	var pin := _waiting_pin(fighter)
	if skill == 0:
		if power.car_left == 0.0:
			_cast_car(battle, fighter, opponent, pin)
	elif pin != null and pressed:
		_flag_combo(battle, fighter, pin)
		return
	_primary(battle, fighter, opponent, pressed, held, delta)
	var scale := Power.ARMOR_MULTIPLIER if power.armored else (Power.SPRINT_MULTIPLIER if power.sprinting else 1.0)
	var heading: Vector2 = fighter.facing
	var motion := heading if power.sprinting and move.is_zero_approx() else move
	var travel: Vector2 = motion * Power.MOVE_SPEED * scale * battle._movement_scale(fighter) * delta
	var before: Vector2 = fighter.position
	battle._translate(fighter, opponent, travel)
	fighter.walking = not before.is_equal_approx(fighter.position)
	if power.sprinting:
		_sprint_contact(battle, fighter, opponent, before, travel)


func _primary(battle, fighter, opponent, pressed: bool, held: bool, delta: float) -> void:
	var power: Power = fighter.rx
	if power.attack_left > 0.0:
		fighter.attack_tick = 7 if power.attack_left > 0.19 else -1
		return
	if held and (pressed or power.held):
		power.held = true
		power.held_for += delta
		power.sprinting = not power.armored and power.held_for >= Power.TAP_THRESHOLD
		fighter.attack_tick = 2 if not power.sprinting else -1
	elif power.held or pressed:
		if power.armored:
			var charge := power.held_for if power.held_for >= Power.TAP_THRESHOLD else 0.0
			var beam := Beam.new(fighter, charge)
			_aim_beam(battle, beam)
			fighter.facing = beam.heading
			beams.append(beam)
			power.attack_left = Power.LASER_RECOVERY
		elif not power.sprinting:
			_wave(battle, fighter, opponent)
		else:
			power.attack_left = 0.22
		_cancel(fighter)
	else:
		fighter.attack_tick = -1


func _cancel(fighter) -> void:
	var power: Power = fighter.rx
	power.held = false
	power.held_for = 0.0
	power.sprinting = false
	power.sprint_hits.clear()
	fighter.attack_tick = -1


func _wave(battle, fighter, opponent) -> void:
	var enemy = _closest(battle, fighter, opponent)
	var heading: Vector2 = fighter.facing
	if enemy != null and not fighter.position.is_equal_approx(enemy.position):
		heading = fighter.position.direction_to(enemy.position)
		fighter.facing = heading
	var start: Vector2 = fighter.position + heading * 11.0
	var shot := Shot.new(fighter, start, heading, enemy, 0.0, true)
	shot.damage = Power.WAVE_DAMAGE
	shots.append(shot)
	fighter.rx.attack_left = Power.FLAG_RECOVERY
	_cue(Cue.FLAG, fighter.position, heading, 0.38, 43.0)


func _sprint_contact(battle, fighter, opponent, before: Vector2, travel: Vector2) -> void:
	var power: Power = fighter.rx
	for enemy in _targets(battle, fighter, opponent):
		var radius: float = battle._body_spacing(fighter, enemy) + 3.0
		if power.sprint_hits.has(enemy):
			var contact: Vector2 = power.sprint_hits[enemy]
			var separated: bool = before.distance_to(enemy.position) > radius
			var pushed: bool = contact.distance_to(enemy.position) >= Power.SPRINT_PUSH_DISTANCE - 1.0
			if enemy.knockback_ticks > 0 or (not separated and not pushed):
				continue
			power.sprint_hits.erase(enemy)
		if (_segment_distance(enemy.position, before, before + travel) <= radius
				and battle.cover.first_hit(before, enemy.position) == null):
			power.sprint_hits[enemy] = enemy.position
			var heading := before.direction_to(enemy.position)
			if heading.is_zero_approx():
				heading = fighter.facing
			battle._receive_push_hit(fighter, enemy, heading, Power.SPRINT_DAMAGE, Power.SPRINT_PUSH_TICKS)
			if enemy.knockback_ticks > 0:
				enemy.knockback = heading * (Power.SPRINT_PUSH_DISTANCE / Power.SPRINT_PUSH_TICKS)
			_cue(Cue.CRASH, enemy.position, fighter.facing, 0.29, 54.0)


func _waiting_pin(fighter) -> Pin:
	for pin in trophies:
		if pin.owner == fighter and pin.finish == Finish.WAITING and pin.left > 0.0 and pin.target.get_ref() != null:
			var target = pin.target.get_ref()
			if target.health > 0 and target.liujing_domain == fighter.liujing_domain:
				return pin
	return null


func _open_trophy(battle, fighter, opponent) -> void:
	if fighter.rx.trophy_left > 0.0:
		return
	var enemy = _closest(battle, fighter, opponent)
	if enemy == null:
		return
	fighter.rx.trophy_left = Power.TROPHY_COOLDOWN
	trophies.append(Pin.new(fighter, enemy))
	_cue(Cue.CRASH, enemy.position, fighter.facing, 0.40, 58.0)


func _cast_car(battle, fighter, opponent, pin: Pin) -> void:
	var enemy = pin.target.get_ref() if pin != null else _closest(battle, fighter, opponent)
	if enemy == null:
		return
	fighter.rx.car_left = Power.CAR_COOLDOWN
	_cue(Cue.PLANT, fighter.position, fighter.facing, 0.64, 42.0)
	if pin != null:
		pin.finish = Finish.CONVERGENCE
		pin.left = Power.CROSS_PIN
		_cross_cars(fighter, enemy, Power.CROSS_CAR_COUNT, 0.0, 122.0, Power.CROSS_CAR_LEAD)
		_cross_cars(fighter, enemy, Power.FOLLOWUP_CAR_COUNT, TAU / 8.0, 152.0, Power.FOLLOWUP_CAR_LEAD)
	else:
		var start: Vector2 = fighter.position - fighter.facing * 30.0
		var heading := start.direction_to(enemy.position)
		var shot := Shot.new(fighter, start, heading, enemy, 0.12)
		shot.damage = Power.CAR_DAMAGE
		shots.append(shot)


func _cross_cars(fighter, enemy, count: int, angle: float, distance: float, delay: float) -> void:
	for index in range(count):
		var heading := Vector2.from_angle(angle + TAU * float(index) / count)
		var shot := Shot.new(fighter, enemy.position - heading * distance, heading, enemy, delay)
		shot.damage = Power.CROSS_CAR_DAMAGE
		shots.append(shot)


func _flag_combo(battle, fighter, pin: Pin) -> void:
	var enemy = pin.target.get_ref()
	var bounds: Rect2 = battle.cover.bounds.grow(-13.0)
	var origin: Vector2 = fighter.position
	var actors: Array = battle._main_and_summoned()
	var toward: Vector2 = enemy.position.direction_to(origin)
	if toward.is_zero_approx():
		toward = -fighter.facing
	var spacing: float = battle._body_spacing(fighter, enemy)
	for distance in [spacing + 2.0, spacing * 1.42 + 2.0]:
		for index in range(8):
			var offset: Vector2 = toward.rotated(float(index) * TAU / 8.0) * distance
			var option: Vector2 = (enemy.position + offset).clamp(bounds.position, bounds.end)
			var occupied := actors.any(func(actor) -> bool:
				return (actor != fighter and actor.health > 0 and actor.liujing_domain == fighter.liujing_domain
					and battle._body_blocks_move(fighter, actor, option)))
			if not occupied and battle.cover.is_clear(option, 12.0):
				fighter.position = option
				break
		if fighter.position != origin:
			break
	fighter.facing = fighter.position.direction_to(enemy.position)
	_cancel(fighter)
	pin.finish = Finish.FLAG_COMBO
	pin.left = Power.FLAG_PIN
	pin.flag_heading = fighter.facing
	pin.next_cut = Power.FLAG_COMBO_START
	fighter.rx.attack_left = Power.FLAG_COMBO_START + Power.FLAG_COMBO_INTERVAL * Power.FLAG_COMBO_DAMAGE.size()
	_cue(Cue.BLINK, origin, fighter.facing, 0.32, 42.0)
	_cue(Cue.BLINK, fighter.position, fighter.facing, 0.38, 42.0)


func _land(battle, fighter, opponent) -> void:
	_cue(Cue.LAND, fighter.position, fighter.facing, 0.8, 149.0)
	for enemy in _targets(battle, fighter, opponent):
		var damage := roundi(enemy.max_health * Power.LAND_DAMAGE)
		battle._apply_damage(enemy, damage, fighter, true)
		_cue(Cue.CRASH, enemy.position, fighter.position.direction_to(enemy.position), 0.43, 60.0)


func borrow(battle, fighter, opponent) -> bool:
	_land(battle, fighter, opponent)
	return true


func step(battle, delta: float) -> void:
	for index in range(effects.size() - 1, -1, -1):
		effects[index].left -= delta
		if effects[index].left <= 0.0:
			effects.remove_at(index)
	for index in range(trophies.size() - 1, -1, -1):
		var pin := trophies[index]
		pin.left -= delta
		var target = pin.target.get_ref()
		if target == null or target.health <= 0 or pin.owner.health <= 0 or pin.left <= 0.0 or target.liujing_domain != pin.owner.liujing_domain:
			trophies.remove_at(index)
			continue
		target.walking = false
		target.knockback_ticks = 0
		target.stun_left = maxf(target.stun_left, delta)
		if pin.finish == Finish.FLAG_COMBO and pin.cuts < Power.FLAG_COMBO_DAMAGE.size():
			pin.next_cut -= delta
			if pin.next_cut <= 0.0:
				var heading := pin.flag_heading.rotated(TAU * pin.cuts / 3.0)
				_cue(Cue.FLAG_IMPACT, target.position, heading, 0.34, 52.0 + pin.cuts * 12.0)
				battle._apply_damage(target, Power.FLAG_COMBO_DAMAGE[pin.cuts], pin.owner)
				pin.cuts += 1
				pin.next_cut = Power.FLAG_COMBO_INTERVAL
	for index in range(shots.size() - 1, -1, -1):
		var shot := shots[index]
		shot.age += delta
		if shot.age < shot.lead:
			continue
		var resolved := _move_wave(battle, shot, delta) if shot.wave else _move_car(battle, shot, delta)
		if resolved:
			shots.remove_at(index)
	for index in range(beams.size() - 1, -1, -1):
		var beam := beams[index]
		beam.age += delta
		if beam.age > Power.beam_time(beam.charge):
			beams.remove_at(index)
			continue
		var locked = _aim_beam(battle, beam)
		if beam.age >= beam.next_tick:
			beam.next_tick += Power.BEAM_TICK
			_tick_beam(battle, beam, locked)


func _move_car(battle, shot: Shot, delta: float) -> bool:
	var enemy = shot.target.get_ref()
	if enemy == null or enemy.health <= 0 or shot.age > 3.0 or shot.owner.liujing_domain != enemy.liujing_domain:
		return true
	var goal: Vector2 = enemy.position
	if not shot.position.is_equal_approx(goal):
		shot.heading = shot.position.direction_to(goal)
	shot.position = shot.position.move_toward(goal, Power.CAR_SPEED * delta)
	if not shot.position.is_equal_approx(goal):
		return false
	battle._apply_damage(enemy, shot.damage, shot.owner)
	_cue(Cue.CRASH, goal, shot.heading, 0.31, 63.0 if shot.damage == Power.CAR_DAMAGE else 41.0)
	return true


func _move_wave(battle, shot: Shot, delta: float) -> bool:
	var enemy = _locked_enemy(battle, shot.owner, shot.target)
	var travel := Power.WAVE_SPEED * delta
	var finish := shot.position + shot.heading * travel
	if enemy != null:
		if shot.target == null or shot.target.get_ref() != enemy:
			shot.target = weakref(enemy)
		var goal: Vector2 = enemy.position
		if not shot.position.is_equal_approx(goal):
			shot.heading = shot.position.direction_to(goal)
		shot.track_time += delta
		var time_left := maxf(delta, Power.WAVE_TRACK_TIME - shot.track_time)
		travel = maxf(travel, shot.position.distance_to(goal) * delta / time_left)
		finish = shot.position.move_toward(goal, travel)
	elif shot.target != null:
		return false
	var contact = battle.cover.first_hit(shot.position, finish, 4.0)
	if contact != null and not shot.contacted_cover.has(contact.obstacle):
		shot.contacted_cover[contact.obstacle] = true
		battle.cover.damage(contact.obstacle, shot.damage, shot.owner.half_damage)
	shot.position = finish
	if enemy == null:
		return shot.age * Power.WAVE_SPEED > Power.WAVE_RANGE or not battle.cover.bounds.has_point(finish)
	if not finish.is_equal_approx(enemy.position):
		return false
	battle._receive_push_hit(shot.owner, enemy, shot.heading, shot.damage, 4)
	_cue(Cue.CRASH, enemy.position, shot.heading, 0.30, 40.0)
	return true


func _aim_beam(battle, beam: Beam):
	var enemy = _locked_enemy(battle, beam.owner, beam.target)
	var origin: Vector2 = beam.owner.position
	if enemy != null:
		if beam.target == null or beam.target.get_ref() != enemy:
			beam.target = weakref(enemy)
		var heading := origin.direction_to(enemy.position)
		if not heading.is_zero_approx():
			beam.heading = heading
	beam.start = origin + beam.heading * 12.0
	beam.length = _beam_span(battle.cover.bounds, beam.start, beam.heading)
	return enemy


func _tick_beam(battle, beam: Beam, locked) -> void:
	var opponent = battle._opponent_of(beam.owner)
	var half_width := Power.beam_width(beam.charge) * 0.50
	for enemy in _targets(battle, beam.owner, opponent):
		var offset: Vector2 = enemy.position - beam.start
		var forward := offset.dot(beam.heading)
		if enemy == locked or (forward >= -5.0 and forward <= beam.length and absf(offset.cross(beam.heading)) <= half_width + 8.0):
			battle._apply_damage(enemy, Power.beam_damage(beam.charge), beam.owner)
			_cue(Cue.CRASH, enemy.position, beam.heading, 0.21, 38.0 if beam.charge > 0.0 else 23.0)


func _beam_span(bounds: Rect2, start: Vector2, heading: Vector2) -> float:
	var edge := Vector2(bounds.end.x if heading.x > 0.0 else bounds.position.x,
		bounds.end.y if heading.y > 0.0 else bounds.position.y)
	var x := (edge.x - start.x) / heading.x if absf(heading.x) > 0.0001 else INF
	var y := (edge.y - start.y) / heading.y if absf(heading.y) > 0.0001 else INF
	return maxf(1.0, minf(x, y))


func _closest(battle, fighter, opponent):
	var picked = null
	var nearest := INF
	for enemy in _targets(battle, fighter, opponent):
		var distance: float = fighter.position.distance_squared_to(enemy.position)
		if distance < nearest:
			picked = enemy
			nearest = distance
	return picked


func _locked_enemy(battle, owner, target: WeakRef):
	var enemy = target.get_ref() if target != null else null
	if (enemy != null and enemy.health > 0 and enemy.liujing_domain == owner.liujing_domain
			and not battle._is_practice_ally(owner, enemy) and not battle._combat_invulnerable(enemy)):
		return enemy
	return _closest(battle, owner, battle._opponent_of(owner))


func _targets(battle, fighter, opponent) -> Array:
	if opponent == null:
		return []
	return battle._combat_targets(opponent).filter(func(enemy) -> bool:
		return (enemy.health > 0 and enemy.liujing_domain == fighter.liujing_domain and not battle._is_practice_ally(fighter, enemy)
			and not battle._combat_invulnerable(enemy)))


func _segment_distance(point: Vector2, start: Vector2, finish: Vector2) -> float:
	return point.distance_to(Geometry2D.get_closest_point_to_segment(point, start, finish))


func _cue(kind: Cue, point: Vector2, heading: Vector2, duration: float, span: float) -> void:
	effects.append({"kind": kind, "point": point, "heading": heading, "time": duration, "left": duration, "span": span})
