extends RefCounted

const WeaponPose := preload("res://weapon_pose.gd")
const Combat := preload("res://liujing_combat.gd")
const Power := preload("res://liujing_power.gd")
const BLADE := preload("res://art/liujing-virtual-blade.png")
const ARC := preload("res://art/liujing-remake-arc.png")
const GATE := preload("res://art/liujing-remake-gate.png")
const FEATHER := preload("res://art/liujing-remake-feather.png")
const IMPACT := preload("res://art/liujing-remake-impact.png")
const PILLAR := preload("res://art/liujing-remake-pillar.png")
const WAVE := preload("res://art/liujing-remake-wave.png")
const FIST := preload("res://art/liujing-remake-fist.png")
const INK := Color("#101e4f")
const OCEAN := Color("#337de8")
const AZURE := Color("#70d6ff")
const WHITE := Color("#e1f6ff")


static func _sprite(surface: CanvasItem, texture: Texture2D, at: Vector2, size: Vector2,
		tint: Color, angle := 0.0, mirror := false) -> void:
	surface.draw_set_transform(at.round(), angle, Vector2(-1.0 if mirror else 1.0, 1.0))
	surface.draw_texture_rect(texture, Rect2(-size * 0.5, size), false, tint)
	surface.draw_set_transform(Vector2.ZERO)


static func _ring(surface: CanvasItem, at: Vector2, radius: float, age: float, opacity: float, depth := 0.42) -> void:
	surface.draw_set_transform(at, 0.0, Vector2(1.0, depth))
	surface.draw_arc(Vector2.ZERO, radius, 0.0, TAU, 52, Color(INK, opacity * 0.7), 5.0)
	surface.draw_arc(Vector2(0, -0.8), radius, age, age + TAU, 52, Color(OCEAN, opacity * 0.84), 2.8)
	for side in [0.0, PI]:
		surface.draw_arc(Vector2(0, -1.7), radius, age + side, age + side + 1.20, 20, Color(AZURE, opacity), 1.6)
	surface.draw_set_transform(Vector2.ZERO)


static func _shards(surface: CanvasItem, at: Vector2, radius: float, life: float, direction: float, count: int) -> void:
	for index in range(count):
		var ray := Vector2.from_angle(direction + index * 2.39996)
		var distance := radius * (0.27 + life * (0.30 + (index % 5) * 0.14))
		var pos := (at + ray * distance * Vector2(1.0, 0.70) - Vector2(0, life * (7.0 + index % 6))).round()
		var tint := WHITE if index % 4 == 0 else (AZURE if index % 2 == 0 else OCEAN)
		var length := 3.0 + index % 4
		surface.draw_colored_polygon(PackedVector2Array([
			pos + ray * length, pos + ray.orthogonal() * 1.7, pos - ray * 1.6, pos - ray.orthogonal() * 0.9,
		]), Color(tint, (1.0 - life) * 0.8))


static func sword(surface: CanvasItem, at: Vector2, angle: float, length: float, strength: float) -> void:
	var width := roundf(length * 1.45)
	var height := maxf(8.0, roundf(width * 0.24))
	var heading := Vector2.from_angle(angle)
	var middle := at + heading * width * 0.25
	_sprite(surface, BLADE, middle + Vector2(0, 1), Vector2(width, height + 2.0), Color(OCEAN, strength * 0.35), angle)
	_sprite(surface, BLADE, middle, Vector2(width, height), Color(WHITE, 0.83 * strength), angle)


static func stance(surface: CanvasItem, fighter, offset := Vector2.ZERO) -> void:
	if not fighter.liujing.flow:
		return
	var at: Vector2 = (fighter.position + offset).round()
	var time: float = fighter.pose_time
	_ring(surface, at + Vector2(0, 8), 22.0, time * 2.0, 0.56)
	_wing(surface, at - Vector2(5, 18), time, false, fighter.facing.x)
	_wing(surface, at + Vector2(5, -18), time + 0.15, true, fighter.facing.x)
	for index in range(7):
		var phase := fposmod(time * 0.70 + index * 0.37, 1.0)
		var side := -1.0 if index % 2 == 0 else 1.0
		var drift := Vector2(side * (14.0 + phase * 36.0), -26.0 + 39.0 * phase)
		_sprite(surface, FEATHER, at + drift, Vector2(13, 6), Color(AZURE, 0.57 * sin(phase * PI)), side * phase, side > 0.0)


static func _wing(surface: CanvasItem, root: Vector2, time: float, mirror: bool, facing_x: float) -> void:
	var side := 1.0 if mirror else -1.0
	var angle := side * (0.12 + sin(time * 6.5) * 0.18)
	var scale := 0.90 + sin(time * 6.5 + 0.45) * 0.10 + side * facing_x * 0.13
	var center := root + Vector2(side * 27.0, -12.0).rotated(angle) * scale
	_sprite(surface, FEATHER, center + Vector2(0, 5), Vector2(76, 47) * scale, Color(OCEAN, 0.31), angle, mirror)
	_sprite(surface, FEATHER, center, Vector2(73, 45) * scale, Color(WHITE, 0.88), angle, mirror)


static func weapon(surface: CanvasItem, fighter, combat, body: Transform2D) -> void:
	var power: Power = fighter.liujing
	var heading: Vector2 = fighter.facing
	var traveling: bool = combat.sword_target(fighter) != null
	var carry: float = sin(fighter.pose_time * 11.0) if fighter.walking else 0.0
	if power.flow:
		var off := WeaponPose.hand(body, heading, -1)
		sword(surface, off, WeaponPose.carry_angle(heading, carry, -1), 23.0, 0.92)
		WeaponPose.fist(surface, off, Color("#b7e3fa"))
	if not traveling:
		var angle := WeaponPose.carry_angle(heading, carry)
		var extension := 0.0
		if power.attack_left > 0.0:
			var recovery := Power.WAVE_RECOVERY if power.flow else Power.BASIC_RECOVERY
			var phase := clampf(1.0 - power.attack_left / recovery, 0.0, 1.0)
			angle = WeaponPose.swing_angle(heading, phase, -1.08, 0.94)
			extension = sin(phase * PI) * 5.0
		var grip := WeaponPose.hand(body, heading, 1, extension)
		WeaponPose.forearm(surface, body, heading, grip, Color("#b3a48c"))
		sword(surface, grip, angle, 25.0 if power.flow else 19.0, 0.92)
		WeaponPose.fist(surface, grip, Color("#d3b3a3"))


static func flying_sword(surface: CanvasItem, fighter, combat) -> void:
	var target = combat.sword_target(fighter)
	if target == null or target.health <= 0 or target.liujing_domain != fighter.liujing_domain:
		return
	var age: float = fighter.liujing.sword_age
	var at: Vector2 = target.position - Vector2(0, 12)
	var path := PackedVector2Array()
	for index in range(9, -1, -1):
		path.append(at + combat.sword_offset(age - index * 0.026))
	surface.draw_polyline(path, Color(INK, 0.82), 7.0)
	surface.draw_polyline(path, Color(OCEAN, 0.51), 4.0)
	surface.draw_polyline(path, Color(AZURE, 0.70), 1.2)
	var blade := path[-1]
	var turn := blade.direction_to(at).angle()
	_sprite(surface, ARC, blade, Vector2(42, 26), Color(AZURE, 0.51), turn)
	sword(surface, blade, turn, 27.0, 1.0)
	_shards(surface, blade, 17.0, fposmod(age * 2.2, 1.0), turn, 6)


static func companion(surface: CanvasItem, fighter, frame: Rect2) -> void:
	var at: Vector2 = fighter.position.round()
	var time: float = fighter.pose_time
	var forming := smoothstep(0.0, 0.35, time)
	var pulse := 1.0 - smoothstep(0.0, 0.27, Power.COMPANION_INTERVAL - fighter.liujing_companion_next)
	var lift := sin(time * 4.8) * 1.4
	var cast: Vector2 = fighter.facing * pulse * 2.0
	_ring(surface, at + Vector2(0, 9), 9.0 + 6.0 * forming, time * 3.2, 0.51 * forming)
	_sprite(surface, GATE, at + Vector2(0, -11), Vector2(35, 44), Color(OCEAN, 0.58 * (1.0 - forming)))
	surface.draw_texture_rect_region(fighter.body_sheet,
		Rect2(at + Vector2(-16, -33 + lift) + cast, frame.size), frame, Color(WHITE, 0.30 + 0.70 * forming))
	if pulse > 0.02:
		_sprite(surface, IMPACT, at - Vector2(0, 10) + fighter.facing * 13.0, Vector2(18, 14), Color(AZURE, pulse * 0.73))


static func projectile(surface: CanvasItem, shot) -> void:
	var at: Vector2 = shot.position.round() - Vector2(0, 9)
	var aim: Vector2 = shot.direction
	var angle := aim.angle()
	var time: float = shot.elapsed
	match shot.kind:
		Combat.ShotKind.SLOW_ORB:
			_sprite(surface, WAVE, at - aim * 12.0, Vector2(34, 10), Color(OCEAN, 0.68), angle)
			var pulse := sin(time * 12.0)
			_sprite(surface, IMPACT, at, Vector2(16, 14) * (1.0 + pulse * 0.10), Color(WHITE, 0.96), time * 3.0)
			_ring(surface, at, 8.5 + pulse, time * 6.0, 0.65, 0.78)
		Combat.ShotKind.WAVE:
			_sprite(surface, WAVE, at - aim * 13.0 + Vector2(0, 3), Vector2(73, 29), Color(OCEAN, 0.46), angle)
			_sprite(surface, WAVE, at - aim * 5.0, Vector2(73, 27), Color(WHITE, 0.96), angle)
			_sprite(surface, ARC, at + aim * 8.0, Vector2(34, 43), Color(AZURE, 0.58), angle)
	_shards(surface, at - aim * 10.0, 19.0, fposmod(time * 3.0, 1.0), angle + PI, 7)


static func cue(surface: CanvasItem, data: Dictionary, offset := Vector2.ZERO) -> void:
	var at: Vector2 = data.at + offset - Vector2(0, 9)
	var age := 1.0 - clampf(data.left / data.length, 0.0, 1.0)
	var fade := 1.0 - age
	var facing: Vector2 = data.heading
	var angle := facing.angle()
	match data.kind:
		Combat.Cue.RETURN:
			var end: Vector2 = data.end + offset - Vector2(0, 9)
			var blade := at.lerp(end, smoothstep(0.0, 1.0, age)) - Vector2(0, sin(age * PI) * 26.0)
			var turn := blade.direction_to(end).angle()
			_sprite(surface, WAVE, blade - Vector2.from_angle(turn) * 19.0, Vector2(55, 14), Color(AZURE, fade * 0.8), turn)
			sword(surface, blade, turn, 22.0, fade)
		Combat.Cue.SLASH, Combat.Cue.SEVER:
			var airborne: bool = data.kind == Combat.Cue.SEVER
			var width := (81.0 if airborne else 62.0) * (0.76 + 0.45 * age)
			var sweep := angle - 0.86 + age * 1.50
			var spot := at + facing * (4.0 if airborne else 17.0)
			_sprite(surface, ARC, spot + Vector2(0, 6), Vector2(width * 1.06, width * 0.63), Color(OCEAN, fade * 0.66), sweep - 0.16)
			_sprite(surface, ARC, spot, Vector2(width, width * 0.64), Color(WHITE, fade * 0.96), sweep)
			_shards(surface, spot + facing * 8.0, width * 0.58, age, sweep, 15 if airborne else 9)
		Combat.Cue.GATE, Combat.Cue.SUMMON, Combat.Cue.DISMISS:
			var summoning: bool = data.kind == Combat.Cue.SUMMON
			var opening := smoothstep(0.0, 0.20, age)
			if data.kind == Combat.Cue.DISMISS:
				opening = 1.0 - smoothstep(0.0, 0.84, age)
			var portal := Vector2(27, 54) if summoning else Vector2(30, 56)
			var opacity := (0.16 + opening * 0.84) * fade
			_sprite(surface, GATE, at - Vector2(0, 14), portal * Vector2(0.25 + opening * 0.75, 1.0),
				Color(WHITE, opacity), sin(age * PI) * 0.12)
			_ring(surface, at + Vector2(0, 11), 10.0 + 20.0 * age, age * 2.6, opacity)
			_shards(surface, at, 37.0, age, angle, 10)
		Combat.Cue.HEAL:
			var mint := Color("#b4f6f2")
			_ring(surface, at + Vector2(0, 14), 13.0 + age * 20.0, -age * 2.4, fade)
			for side in [-1.0, 1.0]:
				var drift := Vector2(side * (16.0 + age * 5.0), -7.0 - 22.0 * age)
				_sprite(surface, FEATHER, at + drift, Vector2(25, 15), Color(mint, 0.78 * sin(age * PI)), side * 0.46, side > 0.0)
			_shards(surface, at - Vector2(0, age * 24.0), 16.0, age, angle, 6)
		Combat.Cue.IMPACT:
			var size := 26.0 + 26.0 * age
			_sprite(surface, IMPACT, at, Vector2(size, size * 0.87), Color(WHITE, fade), angle)
			_shards(surface, at, 39.0, age, angle, 12)
		Combat.Cue.FLOW:
			var size := 38.0 + age * 132.0
			_sprite(surface, GATE, at - Vector2(0, 25), Vector2(size * 0.52, size * 0.81), Color(AZURE, fade * 0.65))
			_ring(surface, at + Vector2(0, 9), size * 0.64, age * 4.0, fade)
			_ring(surface, at + Vector2(0, 12), size * 0.87, -age * 3.0, fade * 0.64)
			_shards(surface, at, size * 0.78, age, angle, 25)


static func realm_under(surface: CanvasItem, bounds: Rect2, age: float) -> void:
	var center := bounds.get_center()
	for station in [Vector2(0.20, 0.24), Vector2(0.80, 0.24), Vector2(0.16, 0.73), Vector2(0.84, 0.73)]:
		var at: Vector2 = bounds.position + bounds.size * station
		var hover := sin(age * 1.8 + at.x) * 6.0
		_ring(surface, at + Vector2(0, 15), 24.0, age * 0.65, 0.42)
		_sprite(surface, PILLAR, at - Vector2(0, 13 + hover), Vector2(40, 62), Color(WHITE, 0.65), 0.0, at.x > center.x)
	for index in range(14):
		var phase := fposmod(index * 0.317 + age * 0.13, 1.0)
		var at := bounds.position + Vector2(bounds.size.x * fposmod(index * 0.618, 1.0), bounds.size.y * phase)
		_sprite(surface, IMPACT, at, Vector2(11, 8), Color(AZURE, sin(phase * PI) * 0.31), phase * PI)


static func domain_floor(surface: CanvasItem, bounds: Rect2, age: float, team: bool) -> void:
	var stage := bounds.grow(350.0) if team else Rect2(0, 0, 640, 360)
	var center := bounds.get_center()
	surface.draw_rect(stage, Color("#0b1129"))
	var horizon := center - Vector2(0, 57)
	surface.draw_rect(Rect2(stage.position, Vector2(stage.size.x, horizon.y - stage.position.y)), Color("#121f48"))
	for layer in range(4):
		var y := horizon.y - 12.0 - layer * 9.0
		surface.draw_line(Vector2(stage.position.x, y), Vector2(stage.end.x, y), Color(OCEAN, 0.11 - layer * 0.021), 3.0)
	for index in range(-9, 10):
		surface.draw_line(horizon + Vector2(index * 13, 0), center + Vector2(index * 104.0, 420),
			Color(OCEAN, 0.30), 1.0)
	for row in range(16):
		var depth := fposmod(row / 16.0 - age * 0.11, 1.0)
		var y := horizon.y + 326.0 * depth * depth
		surface.draw_line(Vector2(stage.position.x, y), Vector2(stage.end.x, y), Color(AZURE, 0.09 + depth * 0.13), 1.0)
	for side in [-1.0, 1.0]:
		for index in range(4):
			var base := center + Vector2(side * (124.0 + index * 57.0), -25.0 + index * 14.0)
			var height := 72.0 + index * 18.0
			var hover := sin(age * 2.0 + index * 1.5 + side) * 6.0
			_ring(surface, base + Vector2(0, 6), 16.0 + index * 3.0, age * 0.7, 0.29)
			_sprite(surface, PILLAR, base - Vector2(0, height * 0.44 + hover), Vector2(height * 0.68, height),
				Color(WHITE, 0.54 + index * 0.1), side * 0.04, side > 0.0)
	for radius in [46.0, 90.0, 134.0]:
		_ring(surface, center + Vector2(0, 23), radius, age * 0.9 + radius, 0.41 if radius == 90.0 else 0.23)
	_shards(surface, center - Vector2(0, 37), 174.0, fposmod(age * 0.51, 1.0), age * 0.12, 15)
	var transit := maxf(1.0 - age / 0.22, (age - 4.80) / 0.20)
	surface.draw_rect(stage, Color(OCEAN, clampf(transit, 0.0, 1.0) * 0.33))


static func sequence(surface: CanvasItem, combo, font: Font) -> void:
	var at: Vector2 = (combo.target.position - combo.offset).round()
	var age: float = combo.elapsed
	var edge := minf(smoothstep(0.0, 0.24, age), 1.0 - smoothstep(4.62, Power.COMBO_LENGTH, age))
	var focus := at - Vector2(0, 10)
	_ring(surface, at + Vector2(0, 6), 24.0, age * 2.6, edge * 0.65)
	if age < 1.45:
		var falling := 1.0 - smoothstep(0.29, Power.BEATS[0], age)
		var fist := focus - Vector2(0, 98.0 * falling)
		var fade := edge * (1.0 - smoothstep(0.98, 1.43, age))
		_sprite(surface, GATE, fist - Vector2(0, 17), Vector2(73, 33), Color(OCEAN, fade * 0.56))
		for index in range(2, 0, -1):
			_sprite(surface, FIST, fist - Vector2(0, index * 15), Vector2(63, 58), Color(OCEAN, fade * (0.24 - index * 0.07)))
		_sprite(surface, FIST, fist, Vector2(69, 62), Color(WHITE, fade))
	elif age < 3.20:
		var track := lerpf(91.0, 9.0, smoothstep(1.58, Power.BEATS[1], age))
		var fade := edge * (1.0 - smoothstep(2.53, 3.15, age))
		for index in range(4):
			var ray := Vector2.from_angle(index * PI * 0.5 + PI / 4.0)
			var spot := focus + ray * track
			var turn := (-ray).angle()
			_sprite(surface, WAVE, spot + ray * 18.0, Vector2(60, 22), Color(AZURE, fade * 0.73), turn)
			sword(surface, spot, turn, 40.0, fade)
	else:
		var origin: Vector2 = combo.owner.position - combo.offset - Vector2(0, 16)
		var toss := smoothstep(3.26, Power.BEATS[2], age)
		var bead := origin.lerp(focus, toss) - Vector2(0, sin(toss * PI) * 39.0)
		if age < Power.BEATS[2]:
			_sprite(surface, WAVE, bead - Vector2(15, -3), Vector2(50, 22), Color(OCEAN, edge), -0.23)
			_sprite(surface, IMPACT, bead, Vector2(25, 24), Color(WHITE, edge), age * 8.0)
		else:
			var shock := clampf((age - Power.BEATS[2]) / 0.72, 0.0, 1.0)
			for index in range(3):
				_ring(surface, at, 9.0 + shock * (68.0 + index * 16.0), age + index, (1.0 - shock) * 0.81)
			_sprite(surface, IMPACT, focus, Vector2(60, 46) * (1.0 + shock * 0.87), Color(WHITE, 1.0 - shock))
			_shards(surface, focus, 96.0, shock, 3.1, 28)
	surface.draw_string(font, combo.center - combo.offset + Vector2(-108, -85), "虚拟领域  ·  %d / 3" % combo.beat,
		HORIZONTAL_ALIGNMENT_CENTER, 216, 15, Color(WHITE, edge))
