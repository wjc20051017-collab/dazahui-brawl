extends RefCounted

const WeaponPose := preload("res://weapon_pose.gd")

const Combat := preload("res://willow_combat.gd")
const Power := preload("res://willow_power.gd")
const BLADE := preload("res://art/willow-jade-blade.png")
const TREE := preload("res://art/willow-tree.png")
const WIND := preload("res://art/willow-thrust-wind.png")
const INK := Color("#123b37")
const JADE := Color("#59c29a")
const MINT := Color("#abffe3")
const GOLD := Color("#e8d69e")
const PALE := Color("#e9fff0")


static func field(view: CanvasItem, at: Vector2, time: float) -> void:
	var growth := smoothstep(0.0, 0.64, time)
	var radius := Power.TREE_RADIUS * growth
	if radius < 2.0:
		return
	for band in range(4):
		view.draw_circle(at, radius * (1.0 - band * 0.15), Color(INK.lerp(JADE, band * 0.18), 0.10))
	_ring(view, at, radius, time * 0.28, growth * 0.60)
	for leaf in range(16):
		var ray := Vector2.from_angle(leaf * 2.39996 + 0.28 * time)
		var p := fposmod(time * 0.40 + leaf * 0.173, 1.0)
		var point := at + ray * radius * (0.62 + p * 0.33) - Vector2(0, p * 10.0)
		_leaf(view, point, ray.angle() + 0.82, 2.0 + leaf % 3, sin(p * PI) * growth * 0.48)


static func canopy(view: CanvasItem, at: Vector2, time: float) -> void:
	var growth := smoothstep(0.0, 0.52, time)
	if growth <= 0.0:
		return
	var height := 137.0 * growth
	var width := TREE.get_width() * height / TREE.get_height()
	var sway := sin(time * 1.83) * (1.9 * growth)
	var origin := at - Vector2(width * 0.5 - sway, height - 6.0)
	var shadow := _ellipse(at, Vector2(width * 0.42, 15.0 * growth))
	shadow.remove_at(shadow.size() - 1)
	view.draw_colored_polygon(shadow, Color(INK, 0.57 * growth))
	view.draw_texture_rect(TREE, Rect2(origin.round(), Vector2(width, height).round()), false, Color(1, 1, 1, growth))
	for index in range(13):
		var life := fposmod(time * 0.47 + index * 0.197, 1.0)
		var offset := sin(index * 2.39) * width * 0.43 + cos(life * TAU + index) * 7.0
		var position := at + Vector2(offset, -height * (0.79 - 0.86 * life))
		_leaf(view, position, PI * (1.0 + life * 1.8), 2.2 + index % 3, sin(life * PI) * growth * 0.90)


static func stance(view: CanvasItem, fighter, combat, offset := Vector2.ZERO) -> void:
	var power: Power = fighter.willow
	var root: Vector2 = (fighter.position + offset).round()
	var body := root - Vector2(0, 10)
	var age: float = fighter.pose_time
	if power.flow:
		view.draw_circle(body, 21, Color(JADE, 0.20 + 0.06 * sin(age * 6.0)))
		view.draw_polyline(_ellipse(root + Vector2(0, 6), Vector2(19, 8)), Color(MINT, 0.65), 1.2)
		for index in range(7):
			var p := fposmod(age * 1.25 + index * 0.27, 1.0)
			_leaf(view, body + Vector2(sin(index * 2.4 + p) * 19.0, 12.0 - p * 36.0),
				age + index, 2.0 + index % 2, sin(p * PI) * 0.72)
	if power.guard_swords > 0:
		view.draw_arc(root, Power.GUARD_RADIUS, age * 1.9, age * 1.9 + TAU, 44, Color(JADE, 0.46), 1.3)
		for index in range(power.guard_swords):
			var p: Vector2 = combat.orbit_offset(index, age)
			var at := body + p
			var heading := p.orthogonal().angle() + (0.24 if index % 2 == 0 else -0.47)
			var previous: Vector2 = body + combat.orbit_offset(index, age - 0.17)
			view.draw_line(previous, at, Color(JADE, 0.57 if p.y > 0.0 else 0.34), 2.1)
			_sprite(view, BLADE, at, heading, 43.0, 0.26, Color(0.93, 1.0, 0.99, 0.98 if p.y > 0.0 else 0.72))
			var tip := at + Vector2.from_angle(heading) * 30.0
			_leaf(view, tip, heading, 1.8, 0.72)


static func weapon(view: CanvasItem, fighter, body: Transform2D) -> void:
	var power: Power = fighter.willow
	if power.flow:
		return
	var active := power.thrust_left > 0.0
	var direction: Vector2 = power.thrust_heading if active else fighter.facing
	var recover := smoothstep(0.0, 0.16, power.thrust_left)
	var carry := WeaponPose.carry_angle(fighter.facing, sin(fighter.pose_time * 11.0) if fighter.walking else 0.0)
	var angle := lerp_angle(carry, direction.angle(), recover) if active else carry
	var at := WeaponPose.hand(body, fighter.facing, 1, recover * 8.0)
	WeaponPose.forearm(view, body, fighter.facing, at, Color("#b6a992"))
	_sprite(view, BLADE, at, angle, 49.0, 0.19, Color.WHITE)
	WeaponPose.fist(view, at, Color("#e5b79b"))


static func projectile(view: CanvasItem, shot) -> void:
	var at: Vector2 = shot.position.round() - Vector2(0, 8)
	var heading: Vector2 = shot.direction
	if shot.kind == Combat.Flight.HEAL:
		view.draw_circle(at, 9.5, Color(JADE, 0.37))
		view.draw_circle(at, 4.5, MINT)
		view.draw_arc(at, 8.0, shot.age * 6.7, shot.age * 6.7 + PI * 1.38, 24, Color(GOLD, 0.72), 1.2)
		_leaf(view, at, heading.angle(), 2.4, 0.94)
	else:
		var salvo: bool = shot.kind == Combat.Flight.SALVO
		var width := 53.0 if salvo else 69.0
		_sprite(view, WIND, at - heading * 13.0, heading.angle(), width, 0.40, Color(0.68, 1.0, 0.90, 0.57))
		_sprite(view, BLADE, at, heading.angle(), width * 0.77, 0.60, Color(0.87, 1.0, 0.92, 0.95))
	for index in range(5):
		var p := fposmod(shot.age * 4.0 + index * 0.19, 1.0)
		var leaf_at := at - heading * (9.0 + p * 28.0) + heading.orthogonal() * sin(index * 2.39) * p * 7.0
		_leaf(view, leaf_at, heading.angle() + p, 2.0, (1.0 - p) * 0.69)


static func cue(view: CanvasItem, data: Dictionary) -> void:
	var at: Vector2 = data.at - Vector2(0, 9)
	var end: Vector2 = data.end - Vector2(0, 9)
	var progress := 1.0 - clampf(data.left / data.length, 0.0, 1.0)
	var fade := 1.0 - progress
	var heading := at.direction_to(end)
	var size: float = data.size
	match data.kind:
		Combat.Effect.THRUST:
			var width := maxf(48.0, at.distance_to(end) + 25.0)
			var tip := end + heading * (4.0 + progress * 8.0)
			var anchor := tip - heading * width * 0.34
			_sprite(view, WIND, anchor + Vector2(0, 4), heading.angle(), width * 1.12, 0.65, Color(0.42, 0.80, 0.67, fade * 0.52))
			_sprite(view, WIND, anchor, heading.angle(), width, 0.65, Color(0.83, 1.0, 0.94, fade))
			var glint := tip + heading.orthogonal() * sin(progress * PI) * 4.0
			view.draw_line(glint - heading * 5.0, glint + heading * 7.0, Color(PALE, fade * 0.88), 1.4)
			_particles(view, tip, heading.angle(), size, progress, 11)
		Combat.Effect.BLOCK:
			var angle := heading.angle()
			view.draw_arc(at + Vector2(0, 9), size, angle - 0.71, angle + 0.71, 26, Color(JADE, fade * 0.83), 5.0)
			view.draw_arc(at + Vector2(0, 9), size + 1.0, angle - 0.63, angle + 0.63, 26, Color(PALE, fade * 0.94), 1.7)
			_particles(view, end, angle, 24.0, progress, 15)
		Combat.Effect.LAUNCH:
			_ring(view, at + Vector2(0, 9), 13.0 + size * 0.58 * progress, progress * 2.50, fade * 0.81)
			if not heading.is_zero_approx():
				var width := minf(at.distance_to(end) + 12.0, size * 2.6)
				_sprite(view, WIND, at + heading * width * 0.28, heading.angle(), width, 0.50, Color(0.72, 1, 0.87, fade * 0.84))
			_particles(view, at, heading.angle(), size, progress, 14)
		Combat.Effect.PLANT, Combat.Effect.FLOW:
			for index in range(3):
				var radius := 10.0 + (size + index * 9.0) * progress
				_ring(view, at + Vector2(0, 9 - index * 6), radius, progress * 3.0 + index, fade * (1.0 - index * 0.24))
			_particles(view, at, 0.0, size, progress, 27)
		Combat.Effect.HEAL:
			for index in range(8):
				var direction := Vector2.from_angle(index * TAU / 8.0 + progress * 1.25)
				var point := at + direction * (7.0 + progress * size * 0.64) - Vector2(0, progress * 24.0)
				_leaf(view, point, direction.angle(), 3.5, fade)
			view.draw_circle(at, 7.0 + progress * 7.0, Color(MINT, fade * 0.23), false, 2.0)
		Combat.Effect.HIT:
			_particles(view, at, heading.angle(), size, progress, 19)


static func _sprite(view: CanvasItem, texture: Texture2D, anchor: Vector2, angle: float, width: float,
		pivot: float, tint: Color) -> void:
	var forward := Vector2.from_angle(angle)
	var side := forward.orthogonal()
	var height := width * texture.get_height() / texture.get_width()
	var top_left := anchor - forward * width * pivot - side * height * 0.5
	var points := PackedVector2Array([top_left, top_left + forward * width, top_left + forward * width + side * height,
		top_left + side * height])
	var uv := PackedVector2Array([Vector2.ZERO, Vector2.RIGHT, Vector2.ONE, Vector2.DOWN])
	view.draw_polygon(points, PackedColorArray([tint]), uv, texture)


static func _ellipse(at: Vector2, radii: Vector2) -> PackedVector2Array:
	var path := PackedVector2Array()
	for index in range(33):
		path.append(at + Vector2.from_angle(index * TAU / 32.0) * radii)
	return path


static func _ring(view: CanvasItem, at: Vector2, radius: float, age: float, opacity: float) -> void:
	for index in range(4):
		var angle := age + index * TAU / 4.0
		view.draw_arc(at, radius, angle, angle + 1.04, 24, Color(INK, opacity * 0.76), 3.0)
		view.draw_arc(at, radius, angle + 0.18, angle + 1.10, 24, Color(JADE, opacity), 1.35)
		var mark := at + Vector2.from_angle(angle) * radius
		_leaf(view, mark, angle + PI / 2.0, 3.0, opacity)


static func _particles(view: CanvasItem, at: Vector2, angle: float, spread: float, progress: float, count: int) -> void:
	var fade := 1.0 - progress
	for index in range(count):
		var ray := Vector2.from_angle(angle + index * 2.39996)
		var point := at + ray * (4.0 + spread * progress * (0.35 + index % 6 * 0.16))
		_leaf(view, point, ray.angle() + progress * 1.3, 1.6 + index % 3, fade * 0.87)
		if index % 4 == 0:
			view.draw_line(point - ray * (2.0 + fade * 8.0), point, Color(PALE, fade * 0.66), 1.0)


static func _leaf(view: CanvasItem, at: Vector2, angle: float, size: float, opacity: float) -> void:
	var forward := Vector2.from_angle(angle)
	var side := forward.orthogonal()
	var points := PackedVector2Array([at - forward * size, at + side * size * 0.43, at + forward * size, at - side * size * 0.43])
	view.draw_colored_polygon(points, Color(JADE, opacity))
	view.draw_line(at, at + forward * size, Color(GOLD, opacity * 0.86), 1.0)
