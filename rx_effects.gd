extends RefCounted

const WeaponPose := preload("res://weapon_pose.gd")
const Power := preload("res://rx_power.gd")
const Combat := preload("res://rx_combat.gd")
const FLAG := preload("res://art/rx-flag.png")
const CAR := preload("res://art/rx-car.png")
const WAVE := preload("res://art/rx-wave.png")
const TROPHY := preload("res://art/rx-trophy.png")
const LASER := preload("res://art/rx-laser.png")
const RED := Color("#ff243e")
const HOT := Color("#ff654c")
const WHITE := Color("#fff0db")
const ECHO_ORDER := [0, 4, 2, 6, 1, 5, 3, 7]
const ECHO_TIMES := [0.00, 0.05, 0.16, 0.25, 0.36, 0.49, 0.58, 0.65]
const ECHO_TIME := 0.38


static func under(canvas: Node2D, fighter) -> void:
	var power: Power = fighter.rx
	var at: Vector2 = fighter.position
	var heading: Vector2 = fighter.facing
	var time: float = fighter.pose_time
	if power.sprinting:
		_car(canvas, at - heading * 11.0 + Vector2(0, -10), heading, 77.0, 0.29)
		for index in range(3):
			_car(canvas, at - heading * (25.0 + index * 10.0) + Vector2(0, -8), heading, 72.0 - index * 7.0, 0.12 - index * 0.025)
		canvas.draw_line(at - heading * 43.0, at - heading * 10.0, Color(RED, 0.46), 2.0)
	if power.armored:
		_stamp(canvas, WAVE, at + Vector2(0.0, 8.0), Vector2(40, 15), 0.23 + sin(time * 7.0) * 0.05)
		if fighter.walking:
			for index in range(3):
				var offset := heading * (-21.0 - 8.0 * index)
				_stamp(canvas, WAVE, (at + offset).round(), Vector2(23 - 4 * index, 11 - 2 * index), 0.24 - index * 0.05)


static func equipment(canvas: Node2D, fighter, body: Transform2D) -> void:
	var power: Power = fighter.rx
	var at: Vector2 = body.origin - Vector2(0, 9)
	var heading: Vector2 = fighter.facing
	if not power.armored:
		var mirror := signf(WeaponPose.hand(Transform2D.IDENTITY, heading).x)
		var angle := -0.13 * mirror
		var waving := power.attack_left > 0.30
		if power.sprinting:
			angle = -1.15 * mirror
		if waving:
			var phase := clampf(1.0 - power.attack_left / Power.FLAG_RECOVERY, 0.0, 1.0)
			angle += mirror * lerpf(-0.85, 0.80, smoothstep(0.0, 0.48, phase))
		var size := Vector2(43, 45) if waving else Vector2(32, 38)
		var grip := WeaponPose.hand(body, heading, 1, -3.0 if power.sprinting else (3.0 if waving else 0.0))
		canvas.draw_set_transform(grip, angle, Vector2(mirror, 1.0))
		canvas.draw_texture_rect(FLAG, Rect2(-size * Vector2(0.11, 0.77), size), false, Color(1, 1, 1, 0.97))
		canvas.draw_set_transform(Vector2.ZERO)
		WeaponPose.fist(canvas, grip, Color("#dba88d"))
		return
	var time: float = fighter.pose_time
	var power_glow := 0.46 + 0.22 * sin(time * 9.0)
	for side in [-1.0, 1.0]:
		var jet := at + Vector2(side * 10.0, -5.0)
		canvas.draw_line(jet, jet - heading * (7.0 if fighter.walking else 2.0) + Vector2(0, 4), Color(RED, power_glow), 2.0)
		canvas.draw_rect(Rect2(jet.round(), Vector2(2, 2)), Color(WHITE, 0.85))
	if power.held_for >= Power.TAP_THRESHOLD:
		var muzzle := at + heading * 16.0
		var radius := 6.0 + minf(27, sqrt(power.held_for) * 6.0)
		_stamp(canvas, WAVE, muzzle, Vector2(radius * 2.9, radius * 1.35), 0.78, time * 2.8)
		_stamp(canvas, WAVE, muzzle, Vector2(radius * 2.2, radius * 2.2), 0.66, -time * 3.1)
		canvas.draw_circle(muzzle.round(), 2.7 + radius * 0.13, Color(HOT, 0.94))
		canvas.draw_circle(muzzle.round(), 1.7, WHITE)


static func scene(canvas: Node2D, combat: Combat, armor: Texture2D, frame: Rect2) -> void:
	for shot in combat.shots:
		if shot.wave:
			var yaw := shot.heading.angle()
			_stamp(canvas, WAVE, shot.position - shot.heading * 7.0, Vector2(48, 26), 0.43, yaw + PI / 2.0)
			_stamp(canvas, WAVE, shot.position, Vector2(43, 22), 0.93, yaw + PI / 2.0)
			_lock_mark(canvas, shot.target, 0.62, shot.age)
		else:
			_draw_car_shot(canvas, shot)
	for pin in combat.trophies:
		var enemy = pin.target.get_ref()
		if enemy == null or enemy.health <= 0:
			continue
		var ground: Vector2 = enemy.position + Vector2(0, 9)
		var pulse := 0.65 + sin(pin.left * 12.0) * 0.14
		_stamp(canvas, WAVE, ground, Vector2(63, 23), pulse)
		_stamp(canvas, WAVE, ground - Vector2(0, 6), Vector2(43, 19), pulse * 0.66)
		var drop := 38.0 * pow(clampf((pin.left - Power.TROPHY_WINDOW + 0.30) / 0.30, 0.0, 1.0), 3.0) if pin.finish == Combat.Finish.WAITING else 0.0
		var visual_size := Vector2(50, 54)
		var cutting := pin.finish == Combat.Finish.FLAG_COMBO and Power.FLAG_PIN - pin.left < 1.10
		_stamp(canvas, TROPHY, ground - Vector2(0, 29.0 + drop), visual_size, 0.51 if cutting else 0.94)
		canvas.draw_rect(Rect2(ground + Vector2(-14, 2), Vector2(minf(pin.left / 5, 1) * 28, 1)), Color(WHITE, 0.82))
		if cutting:
			_flag_echoes(canvas, pin, enemy.position)
	for beam in combat.beams:
		_draw_beam(canvas, beam)
	for effect in combat.effects:
		_draw_cue(canvas, effect, armor, frame)


static func _draw_car_shot(canvas: Node2D, shot: Combat.Shot) -> void:
	if shot.lead == Power.FOLLOWUP_CAR_LEAD and shot.age < shot.lead - 0.10:
		return
	var at := shot.position + Vector2(0, -10)
	var traction := clampf((shot.age - shot.lead) / 0.07, 0.0, 1.0)
	for index in range(3, 0, -1):
		_car(canvas, at - shot.heading * 12.0 * index * traction, shot.heading, 69.0 - index * 5.0, 0.26 / index)
	_car(canvas, at, shot.heading, 75.0, lerpf(0.29, 0.88, traction))
	if shot.age > shot.lead:
		var bumper := (at + shot.heading * 17.0).round()
		canvas.draw_line(bumper - shot.heading * 22.0, bumper, Color(RED, 0.53), 2.0)
		canvas.draw_rect(Rect2(bumper, Vector2(2, 2)), Color(WHITE, 0.91))


static func _draw_beam(canvas: Node2D, beam: Combat.Beam) -> void:
	var duration := Power.beam_time(beam.charge)
	var tail := clampf((duration - beam.age) / 0.13, 0.0, 1.0)
	var width := Power.beam_width(beam.charge)
	var pulse := 0.9 + sin(beam.age * 46.0) * 0.10
	var start := beam.start - Vector2(0, 6)
	canvas.draw_set_transform(start.round(), beam.heading.angle())
	canvas.draw_texture_rect(LASER, Rect2(0, -width * 1.08, beam.length, width * 2.16), false, Color(RED, tail * 0.39))
	canvas.draw_texture_rect(LASER, Rect2(0, -width * 0.64 * pulse, beam.length, width * 1.28 * pulse), false, Color(1, 1, 1, tail * 0.91))
	canvas.draw_set_transform(Vector2.ZERO)
	var gate := Vector2(minf(88, width * 1.62 + 12), minf(39, width * 0.66 + 5))
	_stamp(canvas, WAVE, start, gate, tail * 0.75, beam.heading.angle() + PI / 2)
	for index in range(6):
		var shift := fmod(beam.age * 5.0 + index * 0.23, 1.0)
		var spark := start + beam.heading * beam.length * shift + beam.heading.orthogonal() * sin(shift * TAU * 3.0) * width * 0.33
		canvas.draw_rect(Rect2(spark.round(), Vector2(4, 1)), Color(WHITE, tail * 0.53))
	_lock_mark(canvas, beam.target, tail * 0.86, beam.age)


static func _lock_mark(canvas: Node2D, locked: WeakRef, alpha: float, age: float) -> void:
	var target = locked.get_ref() if locked != null else null
	if target == null or target.health <= 0:
		return
	var at: Vector2 = target.position - Vector2(0, 7)
	var radius := 12.0 + sin(age * 11.0) * 2.0
	for index in range(4):
		var diagonal := Vector2.from_angle((float(index) + 0.5) * PI / 2.0)
		var corner := (at + diagonal * radius).round()
		canvas.draw_line(corner, corner - Vector2(signf(diagonal.x) * 4.0, 0), Color(HOT, alpha), 1)
		canvas.draw_line(corner, corner - Vector2(0, signf(diagonal.y) * 4.0), Color(WHITE, alpha), 1)


static func _flag_echoes(canvas: Node2D, pin: Combat.Pin, center: Vector2) -> void:
	var elapsed := Power.FLAG_PIN - pin.left
	var sheet: Texture2D = pin.owner.body_sheet
	var size: Vector2 = pin.owner.frame_size
	for index in range(ECHO_ORDER.size()):
		var progress: float = (elapsed - ECHO_TIMES[index]) / ECHO_TIME
		if progress <= 0.0 or progress >= 1.0:
			continue
		var heading := pin.flag_heading.rotated(float(ECHO_ORDER[index]) * TAU / 8.0)
		var attack := smoothstep(0.10, 0.73, progress)
		var alpha := smoothstep(0.0, 0.17, progress) * (1.0 - smoothstep(0.63, 1.0, progress))
		var reach := lerpf(81.0 + index % 2 * 12.0, 13.0, attack)
		var feet := (center - heading * reach + Vector2(0, 7)).round()
		var row := posmod(roundi(heading.angle() * 8.0 / TAU), 8)
		var column := 6 if progress < 0.43 else 7
		var region := Rect2(Vector2(column, row) * size, size)
		var bounds := Rect2(feet - size * Vector2(0.5, 0.80), size)
		for layer in range(3, 0, -1):
			var ghost := Rect2(bounds.position - heading * (layer * 8.0), bounds.size)
			canvas.draw_texture_rect_region(sheet, ghost, region, Color(RED, alpha * 0.29 / layer))
		canvas.draw_texture_rect_region(sheet, bounds, region, Color("#ffc1ae", alpha * 0.78))
		var angle := heading.angle()
		var grip := feet + heading * 9.0 - Vector2(0, 12.0)
		_stamp(canvas, FLAG, grip, Vector2(29, 31), alpha * 0.87, angle + lerpf(-1.12, 1.04, attack))
		var slant := heading.orthogonal() * (4.0 + 5.0 * sin(progress * PI))
		canvas.draw_line(feet - heading * 33.0 + slant, feet + heading * 12.0, Color(RED, alpha * 0.65), 2)
		canvas.draw_line(feet - heading * 16.0 - slant, feet + heading * 17.0, Color(WHITE, alpha * 0.52), 1)


static func _draw_cue(canvas: Node2D, effect: Dictionary, armor: Texture2D, frame: Rect2) -> void:
	var at: Vector2 = effect.point
	var heading: Vector2 = effect.heading
	var size: float = effect.span
	var fade: float = effect.left / effect.time
	var progress := 1.0 - fade
	match effect.kind:
		Combat.Cue.FLAG:
			_stamp(canvas, WAVE, at + heading * (8.0 + progress * 16.0), Vector2(size, size * 0.58), fade * 0.79, heading.angle())
		Combat.Cue.PLANT:
			_stamp(canvas, WAVE, at + Vector2(0, 11), Vector2(size * (1 + progress), size * 0.46), fade * 0.74)
			_stamp(canvas, FLAG, at + Vector2(8, -18 - 13 * clampf(1.0 - progress * 5.0, 0, 1)), Vector2(43, 53), minf(1.0, fade * 1.8), -0.36)
		Combat.Cue.FLAG_IMPACT:
			var center := at - Vector2(0, 7)
			var spread := size * (0.72 + progress * 0.72)
			_stamp(canvas, WAVE, center + Vector2(0, 7), Vector2(spread, spread * 0.51), fade * 0.78)
			for turn in [-0.55, 0.65]:
				var cut := heading.rotated(turn)
				var stroke := cut * (spread * 0.51)
				canvas.draw_line(center - stroke, center + stroke, Color(RED, fade * 0.84), 6.0 * fade + 1.0)
				canvas.draw_line(center - stroke * 0.82, center + stroke * 0.91, Color(WHITE, fade), 1.6)
				_stamp(canvas, WAVE, center + cut * (14.0 * progress), Vector2(spread * 0.77, spread * 0.29), fade * 0.70, cut.angle())
			for spark in range(12):
				var ray := heading.rotated(float(spark) * TAU / 12.0)
				var point := (center + ray * spread * (0.19 + progress * 0.39)).round()
				canvas.draw_line(point - ray * (4.0 + 7.0 * fade), point, Color(HOT if spark % 3 else WHITE, fade), 1)
		Combat.Cue.CRASH, Combat.Cue.BLINK, Combat.Cue.LAND:
			var spread := size * (0.48 + progress * 0.92)
			_stamp(canvas, WAVE, at + Vector2(0, 6), Vector2(spread, spread * 0.61), fade * 0.91)
			_stamp(canvas, WAVE, at - Vector2(0, 5), Vector2(spread * 0.71, spread * 0.43), fade * 0.76, -0.26)
			var angles := 19 if effect.kind == Combat.Cue.LAND else 8
			for index in range(angles):
				var direction := Vector2.from_angle(heading.angle() + float(index) * TAU / angles)
				var particle := (at + direction * spread * 0.47 - Vector2(0, sin(progress * PI) * (5 + index % 5))).round()
				canvas.draw_line(particle - direction * (5.0 * fade), particle, Color(RED if index % 3 else WHITE, fade), 1.0)
		Combat.Cue.LIFT:
			var ring := size * (0.8 + progress * 0.56)
			_stamp(canvas, WAVE, at + Vector2(0, 8), Vector2(ring, ring * 0.53), 0.39 + progress * 0.49)
			_stamp(canvas, WAVE, at + Vector2(0, 3), Vector2(ring * 0.62, ring * 0.35), 0.5)
			if progress > 0.36:
				var height := pow(1.0 - (progress - 0.36) / 0.64, 2.0) * 173.0
				var airborne := at - Vector2(0, height + 11.0)
				for index in range(4, 0, -1):
					var trail := airborne - Vector2(0, index * (10.0 + height * 0.06))
					canvas.draw_texture_rect_region(armor, Rect2(trail - Vector2(17, 25), Vector2(34, 42)), frame, Color(RED, 0.28 / index))
				canvas.draw_texture_rect_region(armor, Rect2(airborne - Vector2(18, 25), Vector2(36, 45)), frame, Color.WHITE)


static func _car(canvas: Node2D, at: Vector2, heading: Vector2, width: float, alpha: float) -> void:
	var facing_right := heading.x >= 0.0
	var angle := atan2(heading.y, absf(heading.x)) * (0.50 if facing_right else -0.50)
	var scale := Vector2.ONE if facing_right else Vector2(-1.0, 1.0)
	canvas.draw_set_transform(at.round(), angle, scale)
	canvas.draw_texture_rect(CAR, Rect2(-width * 0.55, -width * 0.24, width, width * 0.48), false, Color(1, 1, 1, alpha))
	canvas.draw_set_transform(Vector2.ZERO)


static func _stamp(canvas: Node2D, texture: Texture2D, at: Vector2, size: Vector2, alpha: float, angle := 0.0) -> void:
	canvas.draw_set_transform(at.round(), angle)
	canvas.draw_texture_rect(texture, Rect2(-size * 0.5, size), false, Color(1, 1, 1, alpha))
	canvas.draw_set_transform(Vector2.ZERO)
