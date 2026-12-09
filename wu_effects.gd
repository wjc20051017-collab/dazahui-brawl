extends RefCounted

const WeaponPose := preload("res://weapon_pose.gd")

const Combat := preload("res://wu_combat.gd")
const Power := preload("res://wu_power.gd")
const SWORD := preload("res://art/wu-sword.png")
const FIREBALL := preload("res://art/wu-fireball.png")
const STORM := preload("res://art/wu-blackfire-lightning.png")
const IMPACT := preload("res://art/wu-landing-impact.png")
const ASH := Color("#1e1932")
const PINK := Color("#fca6c0")
const PEACH := Color("#fff2ca")
const MOLTEN := Color("#ff8a43")
const RED := Color("#d7374d")
const VIOLET := Color("#bdadff")
const ICE := Color("#e6f1ff")


static func weapon(view: CanvasItem, fighter, body: Transform2D) -> void:
	var direction: Vector2 = fighter.facing
	var phase := 0.0
	var stage := 1
	var enhanced: bool = fighter.wu_clone_enchant > 0.0
	var active: bool = fighter.wu_clone_recovery > 0.4
	if fighter.wu != null:
		var power: Power = fighter.wu
		stage = power.active_stage
		active = power.attack_left > 0.0
		direction = power.attack_heading if active else fighter.facing
		phase = 1.0 - power.attack_left / Power.RECOVERY[stage]
		enhanced = power.enchant_left > 0.0
	else:
		phase = clampf(1.0 - (fighter.wu_clone_recovery - 0.41) / 0.22, 0.0, 1.0)
	var angle := WeaponPose.carry_angle(fighter.facing, sin(fighter.pose_time * 11.0) if fighter.walking else 0.0)
	var reach := 0.0
	if active:
		phase = clampf(phase, 0.0, 1.0)
		match stage:
			0: angle = WeaponPose.swing_angle(direction, phase, -1.18, 0.88)
			1: angle = WeaponPose.swing_angle(direction, phase, 0.97, -1.12)
			2:
				angle = lerp_angle(direction.angle(), angle, smoothstep(0.60, 1.0, phase))
				reach = sin(PI * phase) * 11.0
			3: angle = WeaponPose.swing_angle(direction, phase, -0.76, 0.15)
		if stage != 2:
			reach = sin(PI * phase) * 4.0
	var grip := WeaponPose.hand(body, fighter.facing, 1, reach)
	WeaponPose.forearm(view, body, fighter.facing, grip, Color("#d58fa8"))
	_sprite(view, SWORD, grip, angle, 39.0, 0.20, Color.WHITE)
	WeaponPose.fist(view, grip, Color("#e8b38f"))
	if enhanced:
		_sprite(view, STORM, grip + Vector2.from_angle(angle) * 12.0, angle - PI * 0.5, 22, 0.5,
			Color(0.91, 0.80, 1, 0.70 + 0.18 * sin(fighter.pose_time * 10.0)))


static func charging(view: CanvasItem, fighter, font: Font) -> void:
	var power: Power = fighter.wu
	var age: float = fighter.pose_time
	var size := 10.0 + 5.0 * sqrt(power.charge)
	var center: Vector2 = (fighter.position - Vector2(0, 7) + fighter.facing * 14.0).round()
	view.draw_circle(center, size * 0.86, Color(RED, 0.27))
	view.draw_circle(center, size * 0.57, Color(MOLTEN, 0.42))
	_sprite(view, FIREBALL, center, fighter.facing.angle(), size * 2.7, 0.75, Color(1, 1, 1, 0.7))
	for index in range(6):
		var pct := fposmod(age * 1.8 + index * 0.24, 1.0)
		var ray := Vector2.from_angle(age * 3.0 + index * 2.39996)
		_spark(view, center + ray * lerpf(size * 1.8, size * 0.45, pct), ray, Color(PEACH, sin(pct * PI) * 0.81), 3.0)
	var label_at: Vector2 = fighter.position - Vector2(38, 35)
	view.draw_string(font, label_at, "蓄火 %.1f 秒" % power.charge, HORIZONTAL_ALIGNMENT_CENTER, 76.0, 10, PEACH)


static func fireball(view: CanvasItem, shot) -> void:
	var direction: Vector2 = shot.direction
	var center: Vector2 = shot.position.round() - Vector2(0, 8)
	var radius := Power.fire_radius(shot.charge)
	var pulse := 1.0 + sin(shot.age * 14.0) * 0.065
	view.draw_circle(center, radius * 1.50, Color(RED, 0.16))
	view.draw_circle(center, radius * 1.16, Color(MOLTEN, 0.18))
	_sprite(view, FIREBALL, center, direction.angle(), radius * 4.4 * pulse, 0.74, Color.WHITE)
	for index in range(9):
		var pct := fposmod(shot.age * 2.8 + index * 0.17, 1.0)
		var p := center - direction * (radius + pct * radius * 2.8)
		p += direction.orthogonal() * sin(index * 2.39996) * radius * (0.30 + pct * 0.36)
		_spark(view, p, direction, Color(PEACH if index % 3 == 0 else MOLTEN, (1.0 - pct) * 0.78), 2.0 + float(index % 3))


static func burning(view: CanvasItem, fighter, clock: float) -> void:
	var center: Vector2 = fighter.position.round() - Vector2(0, 7)
	var turn := 0.12 * sin(clock * 7.0)
	_sprite(view, STORM, center, turn, 44.0 + sin(clock * 10.0) * 3.0, 0.5, Color(0.65, 0.54, 0.82, 0.71))
	view.draw_arc(center + Vector2(0, 9), 15, clock * 2.5, clock * 2.5 + PI * 1.36, 24, Color(VIOLET, 0.52), 1.1)


static func falling(view: CanvasItem, descent, frame_sheet: Texture2D, frame: Rect2) -> void:
	var enemy = descent.target.get_ref()
	if enemy == null or enemy.health <= 0:
		return
	var time_until: float = Power.DROP_BEATS[descent.landed] - descent.age
	var pct := 1.0 - clampf(time_until / 0.30, 0.0, 1.0)
	var at: Vector2 = enemy.position.round()
	var angle: float = descent.landed * 2.39996
	var drift := Vector2.from_angle(angle) * 38.0 * (1.0 - pct)
	var height := (1.0 - pow(pct, 2.3)) * 148.0
	var position := at + drift - Vector2(0, height)
	var mark := 20.0 + 9.0 * pct
	view.draw_circle(at, mark, Color(RED, pct * 0.16))
	view.draw_arc(at, mark, angle + pct * 3.0, angle + pct * 3.0 + TAU, 36, Color(PINK, pct * 0.79), 1.25)
	view.draw_line(position, at, Color(PINK, pct * 0.24), 5.0)
	for index in range(7):
		var ray := Vector2.from_angle(index * 2.39996)
		var point := position + ray * 11.0 - Vector2(0, pct * (11.0 + index * 5.0))
		view.draw_line(point, point - Vector2(0, 11.0 + index * 2.0), Color(PEACH, pct * 0.43), 1.0)
	var size := Vector2(42.0 - pct * 2.0, 49.0 + pct * 7.0)
	for ghost in range(3, 0, -1):
		var from := position - Vector2(0, pct * ghost * 11.0)
		view.draw_texture_rect_region(frame_sheet, Rect2(from - Vector2(size.x * 0.5, size.y - 9.0), size), frame,
			Color(1.0, 0.62, 0.78, pct * (0.21 - ghost * 0.04)))
	view.draw_texture_rect_region(frame_sheet, Rect2(position - Vector2(size.x * 0.5, size.y - 9.0), size), frame,
		Color(1.0, 0.89, 0.96, 0.31 + pct * 0.69))


static func cue(view: CanvasItem, data: Dictionary) -> void:
	var at: Vector2 = data.at.round() - Vector2(0, 9)
	var direction: Vector2 = data.direction
	var size: float = data.size
	var pct := 1.0 - clampf(data.left / data.length, 0.0, 1.0)
	var fade := 1.0 - pct
	match data.kind:
		Combat.Cue.CUT:
			_cut(view, at, direction, size, data.stage, fade, data.enhanced)
		Combat.Cue.HIT:
			_particles(view, at, direction.angle(), size, pct, VIOLET if data.enhanced else PEACH, 15)
		Combat.Cue.FIRE:
			if data.stage == 0:
				_sprite(view, FIREBALL, at, direction.angle(), size * (2.7 + pct), 0.72, Color(1, 1, 1, fade))
			else:
				var radius := size * (0.36 + pct * 0.64)
				view.draw_circle(at, radius, Color(RED, fade * 0.24))
				view.draw_arc(at, radius * 0.94, pct, pct + TAU, 48, Color(MOLTEN, fade * 0.63), 4.2)
				_sprite(view, IMPACT, at, 0.0, radius * 2.4, 0.5, Color(1.0, 0.71, 0.42, fade * 0.93))
				_particles(view, at, direction.angle(), radius, pct, MOLTEN, 22)
		Combat.Cue.SMOKE:
			var width := size * (0.65 + pct * 0.91)
			_sprite(view, IMPACT, at, 0.0, width * 1.72, 0.5, Color(0.89, 0.76, 1.0, fade * 0.71))
			for index in range(7):
				var ray := Vector2.from_angle(index * TAU / 7.0)
				var center := at + ray * width * pct * 0.45 - Vector2(0, pct * 14.0)
				view.draw_circle(center, 3.0 + index % 4, Color(ASH, fade * 0.42))
				var angle := index * 2.39996 + pct * 2.6
				view.draw_arc(center, 5.0 + index % 3, angle, angle + PI, 11, Color(VIOLET, fade * 0.74), 1.0)
		Combat.Cue.ELECTRIC, Combat.Cue.ENCHANT:
			_sprite(view, STORM, at, direction.angle() * 0.23, size * (0.74 + pct * 0.48), 0.5, Color(0.91, 0.80, 1.0, fade))
			_particles(view, at, direction.angle(), size * 0.75, pct, VIOLET, 13)
		Combat.Cue.CRASH:
			var width := size * (0.51 + pct * 0.74)
			var flat := at + Vector2(0, 9)
			view.draw_circle(flat, 17.0 + pct * 30.0, Color(ASH, fade * 0.33))
			_sprite(view, IMPACT, flat, 0.0, width, 0.5, Color(1.0, 0.95, 0.88, fade))
			_sprite(view, IMPACT, flat + Vector2(0, -11.0 * fade), 0.0, width * 0.79, 0.5, Color(1.0, 0.77, 0.84, fade * 0.56))
			_particles(view, flat, direction.angle(), width * 0.47, pct, PINK, 23)


static func _cut(view: CanvasItem, at: Vector2, direction: Vector2, reach: float, stage: int,
		fade: float, enhanced: bool) -> void:
	var edge := VIOLET if enhanced else ICE
	var middle := Color("#6565af") if enhanced else Color("#7a83ba")
	var angle := direction.angle()
	var side := direction.orthogonal()
	if stage == 2:
		var tip := at + direction * reach
		var arrow := PackedVector2Array([at + side * 7.0, tip - direction * 11.0 + side * 2.0,
			tip, tip - direction * 11.0 - side * 2.0, at - side * 7.0])
		view.draw_colored_polygon(arrow, Color(middle, 0.76 * fade))
		view.draw_line(at + direction * 13, tip, Color(edge, fade), 2.2)
		_spark(view, tip, direction, Color(edge, fade), 6.0)
	else:
		var sweep := 1.36 if stage == 1 else 1.14
		var twist := 0.32 if stage == 1 else -0.25
		var outer := PackedVector2Array()
		var inner := PackedVector2Array()
		for index in range(29):
			var t := index / 28.0
			var ray := Vector2.from_angle(angle + twist + lerpf(-sweep, sweep, t))
			outer.append(at + ray * (reach - 3.0 + sin(t * PI) * 6.0))
			inner.append(at + ray * (reach - 11.0 + sin(t * PI) * 3.0))
		view.draw_polyline(inner, Color(ASH, fade * 0.82), 9.0)
		view.draw_polyline(outer, Color(middle, fade * 0.92), 5.0)
		view.draw_polyline(outer, Color(edge, fade * 0.90), 1.4)
	if enhanced:
		_sprite(view, STORM, at + direction * reach * 0.72, angle - PI * 0.5, reach * 0.90, 0.55,
			Color(0.83, 0.73, 1.0, fade * 0.83))


static func _sprite(view: CanvasItem, texture: Texture2D, anchor: Vector2, angle: float, width: float,
		pivot: float, tint: Color) -> void:
	var direction := Vector2.from_angle(angle)
	var side := direction.orthogonal()
	var height := width * texture.get_height() / texture.get_width()
	var start := anchor - direction * width * pivot - side * height * 0.5
	var points := PackedVector2Array([start, start + direction * width,
		start + direction * width + side * height, start + side * height])
	view.draw_polygon(points, PackedColorArray([tint]),
		PackedVector2Array([Vector2.ZERO, Vector2.RIGHT, Vector2.ONE, Vector2.DOWN]), texture)


static func _particles(view: CanvasItem, at: Vector2, angle: float, size: float, pct: float, hue: Color, count: int) -> void:
	for index in range(count):
		var ray := Vector2.from_angle(angle + index * 2.39996)
		var point := at + ray * (3.0 + size * pct * (0.44 + (index % 6) * 0.14))
		_spark(view, point, ray, Color(hue if index % 4 != 0 else PEACH, (1.0 - pct) * 0.92),
			2.0 + index % 4 + (1.0 - pct) * 2.0)


static func _spark(view: CanvasItem, point: Vector2, direction: Vector2, tint: Color, length: float) -> void:
	view.draw_line(point.round(), point.round() - direction * length, tint, 1.0)
	view.draw_rect(Rect2(point.round(), Vector2(2.0, 2.0)), tint)
