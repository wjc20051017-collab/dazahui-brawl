extends RefCounted

const COAL := Color("#7d2d38")
const EMBER := Color("#ff8246")
const FIRE_CORE := Color("#ffe3a1")
const ICE_SHADE := Color("#396fba")
const ICE_EDGE := Color("#9be4ff")
const ICE_CORE := Color("#eff9ff")


static func projectile(surface: CanvasItem, center: Vector2, direction: Vector2, radius: float, fire: bool, giant: bool) -> void:
	var at := center.round()
	if fire:
		var tail := direction * radius * 2.5
		surface.draw_line(at - tail, at, Color(COAL, 0.9), radius)
		surface.draw_circle(at, radius + 2.0, Color(COAL, 0.68))
		surface.draw_circle(at, radius, EMBER)
		surface.draw_circle(at + direction * radius * 0.25, radius * 0.47, FIRE_CORE)
		for index in range(3):
			var spark := at - direction * (radius + index * 5.0) + direction.orthogonal() * (index - 1) * 4.0
			surface.draw_rect(Rect2(spark.round(), Vector2(2, 2)), EMBER)
		return
	var side := direction.orthogonal()
	var nose := at + direction * radius
	var tail := at - direction * radius * (1.5 if giant else 1.0)
	var cut := PackedVector2Array([nose, at + side * radius * 0.67, tail + side * radius * 0.37,
		tail - side * radius * 0.37, at - side * radius * 0.67])
	surface.draw_colored_polygon(cut, ICE_SHADE)
	surface.draw_line(tail, nose, ICE_EDGE, 3.0 if giant else 2.0)
	surface.draw_line(at + side * radius * 0.58, nose, ICE_CORE, 1.0)


static func burst(surface: CanvasItem, center: Vector2, strength: float) -> void:
	var spread := lerpf(41.0, 9.0, strength)
	surface.draw_circle(center, spread * 0.7, Color(COAL, strength * 0.55))
	surface.draw_arc(center, spread, 0.0, TAU, 34, Color(EMBER, strength), 2.0)
	surface.draw_arc(center, spread * 0.74, 0.0, TAU, 28, Color(FIRE_CORE, strength * 0.83), 1.0)
	for index in range(10):
		var ray := Vector2.from_angle(index * TAU / 10.0)
		var end := center + ray * (spread + 5.0 + (index % 3) * 4.0)
		surface.draw_line((center + ray * spread * 0.75).round(), end.round(), Color(EMBER, strength), 2.0)


static func frozen(surface: CanvasItem, center: Vector2, scale_factor: float, alpha: float) -> void:
	var offsets := PackedVector2Array([Vector2(-9, 8), Vector2(-14, -11), Vector2(-8, -30),
		Vector2(5, -33), Vector2(14, -18), Vector2(12, 6), Vector2(3, 11)])
	for index in range(offsets.size()):
		offsets[index] = (center + offsets[index] * scale_factor).round()
	surface.draw_colored_polygon(offsets, Color(ICE_SHADE, alpha * 0.30))
	offsets.append(offsets[0])
	surface.draw_polyline(offsets, Color(ICE_EDGE, alpha * 0.92), 2.0)
	surface.draw_line(offsets[2], offsets[6], Color(ICE_CORE, alpha * 0.67), 1.0)
