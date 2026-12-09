extends RefCounted

const WeaponPose := preload("res://weapon_pose.gd")

const Combat := preload("res://reaper_combat.gd")
const Power := preload("res://reaper_power.gd")
const WINGS := preload("res://art/wang-fantasy-wings.png")
const BLACK := Color("#12101c")
const STEEL := Color("#a9a1b2")
const WINE := Color("#781c38")
const SCARLET := Color("#ff5874")


static func field(view: CanvasItem, caster) -> void:
	var at: Vector2 = caster.position.round()
	var time: float = caster.pose_time
	var radius := Power.FIELD_RADIUS
	view.draw_circle(at, radius, Color(BLACK, 0.36))
	view.draw_arc(at, radius, 0.0, TAU, 60, Color(STEEL, 0.26), 1.0)
	for index in range(6):
		var angle := time * (0.48 if index % 2 == 0 else -0.71) + index * TAU / 6.0
		var distance := radius - float(index % 3) * 11.0 - 4.0
		view.draw_arc(at, distance, angle, angle + PI * 0.40, 16, Color(BLACK, 0.86), 5.0)
		view.draw_arc(at, distance + 2.0, angle + 0.10, angle + PI * 0.32, 16,
			Color(WINE if index % 2 == 0 else STEEL, 0.48), 1.0)
	for index in range(16):
		var phase := fposmod(time * 0.78 + index * 0.23, 1.0)
		var ray := Vector2.from_angle(index * 2.39996 - time * 0.62)
		var point := at + ray * (radius * (0.70 + 0.26 * phase)) - Vector2(0, phase * 9.0)
		_pixel(view, point, 1 + index % 3, Color(WINE if index % 3 == 0 else STEEL, sin(phase * PI) * 0.60))


static func mantle(view: CanvasItem, fighter, offset := Vector2.ZERO) -> void:
	var power: Power = fighter.reaper
	var center: Vector2 = (fighter.position + offset).round() - Vector2(0, 10)
	var time: float = fighter.pose_time
	if power.death:
		var wave := sin(time * 5.8)
		var size := Vector2(72 + wave * 6.0, 34 - wave * 3.0).round()
		view.draw_texture_rect(WINGS, Rect2((center - Vector2(size.x * 0.5, size.y * 0.58)).round(), size),
			false, Color(0.98, 0.94, 1.0, 0.96))
		if power.protected_left > 0.0:
			view.draw_arc(center + Vector2(0, 6), 24.0, time * 2.1, time * 2.1 + PI * 1.53,
				32, Color(WINE, 0.88), 3.0)
			view.draw_arc(center + Vector2(0, 6), 24.0, -time, -time + PI * 0.92,
				20, Color(SCARLET, 0.68), 1.0)
	if power.mist_left > 0.0:
		for index in range(4):
			var ray := Vector2.from_angle(time * 5.0 + index * PI * 0.5)
			var point := center + ray * Vector2(20, 12) + Vector2(0, 8)
			_pixel(view, point, 3, Color(WINE if index % 2 == 0 else BLACK, minf(1.0, power.mist_left * 3.0)))


static func weapon(view: CanvasItem, fighter, body: Transform2D) -> void:
	var power: Power = fighter.reaper
	var arm: Vector2 = fighter.facing
	var phase := 0.0
	var angle := WeaponPose.carry_angle(arm, sin(fighter.pose_time * 11.0) if fighter.walking else 0.0)
	var extension := 0.0
	if power.attack_left > 0.0:
		arm = power.attack_heading
		phase = clampf(1.0 - power.attack_left / Power.RECOVERY[power.current_stage], 0.0, 1.0)
		match power.current_stage:
			0: angle = WeaponPose.swing_angle(arm, phase, -0.92, 0.83)
			1: angle = lerp_angle(arm.angle() - 0.08, angle, smoothstep(0.60, 1.0, phase))
			2: angle = WeaponPose.swing_angle(arm, phase, 1.34, -1.22)
		extension = sin(phase * PI) * (9.0 if power.current_stage == 1 else 4.0)
	elif power.flurry != null:
		angle = arm.angle() + (-0.64 if power.flurry.beat % 2 == 0 else 0.48)
		extension = 5.0
	var direction := Vector2.from_angle(angle)
	var side := direction.orthogonal()
	var grip := WeaponPose.hand(body, fighter.facing, 1, extension)
	WeaponPose.forearm(view, body, fighter.facing, grip, Color("#463a46"))
	var hilt := grip + direction * 3.0
	var point := hilt + direction * 29.0 - side * 3.0
	var shoulder := hilt + direction * 20.0
	var blade := PackedVector2Array([hilt + direction * 3.0 - side * 1.7, shoulder - side * 1.8,
		point, shoulder + side * 1.7, hilt + direction * 3.0 + side * 1.6])
	view.draw_colored_polygon(blade, BLACK)
	view.draw_polyline(PackedVector2Array([hilt + direction * 3.0 + side, shoulder + side, point]),
		Color(SCARLET if power.death else STEEL, 0.86), 1.0)
	view.draw_line(hilt - side * 4.0, hilt + side * 4.0, STEEL, 2.0)
	view.draw_line(hilt - direction * 8.0, hilt, BLACK, 3.0)
	WeaponPose.fist(view, grip, Color("#d2af99"))
	for index in range(2):
		var wrap := hilt - direction * (3.0 + index * 3.0)
		view.draw_line(wrap - side, wrap + side, Color(WINE if power.death else STEEL, 0.73), 1.0)


static func cue(view: CanvasItem, effect: Dictionary) -> void:
	var at: Vector2 = effect.at.round() - Vector2(0, 10)
	var age := 1.0 - clampf(effect.left / effect.length, 0.0, 1.0)
	var fade := 1.0 - age
	var side: Vector2 = effect.direction.orthogonal()
	match effect.kind:
		Combat.Cue.SMOKE:
			for index in range(14):
				var drift := Vector2.from_angle(float(index) * 2.39996)
				var tip: Vector2 = (at + drift * (2.0 + age * effect.size) + effect.direction * age * float(index % 4) * 5.0).round()
				var width := 5.0 + (index % 4) * 3.0 - age * 3.0
				view.draw_circle(tip, width, Color(BLACK, fade * 0.78), false, 1.4)
				_pixel(view, tip - drift * 4.0, 2, Color(WINE if index % 3 == 0 else STEEL, fade * 0.67))
		Combat.Cue.CUT:
			_cut(view, at, effect.direction, effect.size, effect.stage, fade, effect.dyed)
		Combat.Cue.HIT:
			for index in range(11):
				var ray := Vector2.from_angle(effect.direction.angle() + float(index) * 2.39996)
				var point: Vector2 = at + ray * (4.0 + effect.size * age * (0.8 + 0.16 * float(index % 4)))
				view.draw_line(point, point + ray * (3.0 + 6.0 * fade), Color(BLACK, fade), 3.0)
				_pixel(view, point, 2, Color(SCARLET if effect.dyed else STEEL, fade * 0.85))
		Combat.Cue.DEATH:
			var center: Vector2 = effect.at
			for index in range(3):
				var arc_radius := 14.0 + age * (67.0 + index * 12.0)
				view.draw_arc(center, arc_radius, age * 4.0 + index, age * 4.0 + index + PI * 1.7,
					32, Color(BLACK, fade * 0.96), 5.0 - index)
				view.draw_arc(center, arc_radius + 3.0, -age - index, -age - index + PI * 1.52,
					32, Color(SCARLET, fade * 0.64), 1.0)
		Combat.Cue.HEAL:
			for index in range(6):
				var point := at + side * (float(index) - 2.5) * 6.0 - Vector2(0, age * (22 + index * 3))
				_pixel(view, point, 2, Color(SCARLET, fade))


static func _cut(view: CanvasItem, at: Vector2, heading: Vector2, reach: float, stage: int, fade: float, dyed: bool) -> void:
	var edge := SCARLET if dyed else STEEL
	var core := WINE if dyed else Color("#292434")
	var side := heading.orthogonal()
	if stage == 1:
		var tip := at + heading * reach
		var vertices := PackedVector2Array([at + side * 5.0, tip - heading * 12 + side * 2.0,
			tip, tip - heading * 13 - side * 2.0, at - side * 5.0])
		view.draw_colored_polygon(vertices, Color(core, fade * 0.90))
		view.draw_line(at + heading * 5.0, tip, Color(edge, fade * 0.85), 1.6)
		view.draw_line(tip - side * 8.0, tip + side * 8.0, Color(edge, fade * fade * 0.58), 1.2)
		return
	var sweep := 1.17 if stage == 0 else 1.45
	var angle := heading.angle()
	var arc := PackedVector2Array()
	for i in range(27):
		var f := float(i) / 26.0
		var direction := Vector2.from_angle(lerpf(angle - sweep, angle + sweep, f))
		arc.append(at + direction * (reach - 5.0 - sin(f * PI) * 7.0))
	view.draw_polyline(arc, Color(BLACK, fade * 0.91), 12.0 if stage == 2 else 8.0)
	view.draw_polyline(arc, Color(core, fade * 0.89), 5.0 if stage == 2 else 3.0)
	var rim := PackedVector2Array()
	for i in range(3, arc.size() - 2):
		var p := arc[i]
		rim.append(p + at.direction_to(p) * (4.5 if stage == 2 else 2.8))
	view.draw_polyline(rim, Color(edge, fade * 0.83), 1.35)
	if stage == 2:
		view.draw_arc(at - side * 3, reach - 13.0, angle - 0.71, angle + 0.83, 25, Color(edge, fade * 0.46), 2.0)


static func _pixel(view: CanvasItem, point: Vector2, size: int, color: Color) -> void:
	view.draw_rect(Rect2(point.round() - Vector2.ONE * size * 0.5, Vector2(size, size)), color)
