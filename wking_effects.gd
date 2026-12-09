extends RefCounted

const DARK := Color("#220813")
const WINE := Color("#67192d")
const RED := Color("#a43448")
const EDGE := Color("#e47380")
const PAPER := Color("#ffd7cb")


static func ring(surface: CanvasItem, center: Vector2, radius: float, angle: float, opacity: float) -> void:
	surface.draw_circle(center, radius, Color(WINE, opacity * 0.22))
	surface.draw_arc(center, radius, 0.0, TAU, 64, Color(RED, opacity * 0.75), 1.0)
	surface.draw_arc(center, radius - 5.0, angle, angle + PI * 1.35, 48, Color(EDGE, opacity * 0.88), 2.0)
	for index in range(12):
		var spoke := Vector2.from_angle(angle * 0.25 + index * TAU / 12.0)
		var point := (center + spoke * (radius - 3.0)).round()
		surface.draw_line(point, (point - spoke * 4.0).round(), Color(EDGE, opacity * 0.72), 1.0)


static func seal(surface: CanvasItem, at: Vector2, radius: float, time: float, strength: float) -> void:
	var alpha := clampf(strength, 0.0, 1.0)
	ring(surface, at, radius, time, alpha)
	surface.draw_arc(at, radius * 0.69, -time, -time + PI * 1.55, 36, Color(RED, alpha * 0.65), 1.0)
	for index in range(8):
		var ray := Vector2.from_angle(time * 0.32 + index * TAU / 8.0)
		var point := at + ray * (radius - 3.0)
		surface.draw_line(point.round(), (point - ray * 7.0 + ray.orthogonal() * 3.0).round(), Color(EDGE, alpha * 0.82), 1.0)
		if index % 2 == 0:
			surface.draw_rect(Rect2((at + ray * (radius + 4.0)).round(), Vector2(2, 2)), Color(PAPER, alpha * 0.75))


static func burst(surface: CanvasItem, at: Vector2, fraction: float, radius: float) -> void:
	var remaining := clampf(fraction, 0.0, 1.0)
	var progress := 1.0 - remaining
	seal(surface, at, lerpf(10.0, radius, progress), progress * 4.0, remaining)
	for index in range(15):
		var ray := Vector2.from_angle(index * 2.39996)
		var point := at + ray * (9.0 + progress * radius * (0.7 + float(index % 4) * 0.15))
		surface.draw_line(point.round(), (point + ray * float(3 + index % 6)).round(),
			Color(PAPER if index % 4 == 0 else RED, remaining), 2.0 if index % 3 == 0 else 1.0)


static func blink(surface: CanvasItem, origin: Vector2, arrival: Vector2, fraction: float) -> void:
	burst(surface, origin, fraction * 0.8, 31.0)
	burst(surface, arrival, fraction, 36.0)
	var side := origin.direction_to(arrival).orthogonal()
	for index in range(4):
		var offset := side * float(index * 4 - 6)
		surface.draw_line(origin + offset, arrival + offset, Color(RED if index % 2 == 0 else EDGE, fraction * 0.70),
			3.0 if index == 1 else 1.0)


static func borrow(surface: CanvasItem, at: Vector2, target: Vector2, fraction: float, title: String, font: Font) -> void:
	burst(surface, at, fraction, 54.0)
	seal(surface, target, lerpf(44.0, 20.0, fraction), -fraction * 5.0, fraction * 0.75)
	var thread := at.lerp(target, clampf((1.0 - fraction) * 2.5, 0.0, 1.0))
	surface.draw_line(at, thread, Color(RED, fraction * 0.52), 2.0)
	surface.draw_string(font, at + Vector2(-85, -33), title,
		HORIZONTAL_ALIGNMENT_CENTER, 170, 13, Color(PAPER, minf(1.0, fraction * 2.0)))


static func projectile(surface: CanvasItem, at: Vector2, direction: Vector2, kind: int, trail: Array) -> void:
	for index in range(trail.size() - 1, -1, -1):
		var point: Vector2 = trail[index] - Vector2(0, 9)
		var opacity := 0.57 * (1.0 - float(index) / trail.size())
		surface.draw_circle(point.round(), 2.0 + opacity * 5.0, Color(RED, opacity))
		var ember := (point + direction.orthogonal() * float((index % 3 - 1) * (3 + index))).round()
		surface.draw_rect(Rect2(ember, Vector2(2, 2)), Color(EDGE, opacity))
	at = (at - Vector2(0, 9)).round()
	if kind == 0:
		surface.draw_circle(at, 12.0, Color(WINE, 0.44))
		surface.draw_arc(at, 10.0, direction.angle() - 1.2, direction.angle() + 1.2, 15, Color(EDGE, 0.85), 2.0)
		surface.draw_circle(at, 6.0, RED)
		surface.draw_circle(at, 3.0, EDGE)
		surface.draw_rect(Rect2(at - Vector2(2, 2), Vector2(3, 3)), PAPER)
		return
	surface.draw_set_transform(at, direction.angle())
	if kind == 1:
		surface.draw_colored_polygon(PackedVector2Array([Vector2(-19, -5), Vector2(10, -5), Vector2(20, 0),
			Vector2(10, 5), Vector2(-19, 5)]), DARK)
		surface.draw_rect(Rect2(-17, -4, 27, 8), RED)
		surface.draw_rect(Rect2(-16, -3, 25, 2), EDGE)
		surface.draw_rect(Rect2(-18, -4, 8, 8), WINE)
		surface.draw_line(Vector2(-10, -4), Vector2(-10, 4), PAPER, 2.0)
		surface.draw_colored_polygon(PackedVector2Array([Vector2(10, -4), Vector2(17, 0), Vector2(10, 4)]), PAPER)
		surface.draw_line(Vector2(16, 0), Vector2(21, 0), DARK, 2.0)
	else:
		eraser(surface, 1.15)
	surface.draw_set_transform(Vector2.ZERO)


static func eraser(surface: CanvasItem, scale_factor: float) -> void:
	var shape := PackedVector2Array([Vector2(-20, -10), Vector2(13, -10), Vector2(21, -5),
		Vector2(21, 7), Vector2(14, 12), Vector2(-20, 12), Vector2(-23, 7), Vector2(-23, -6)])
	for index in range(shape.size()):
		shape[index] *= scale_factor
	surface.draw_colored_polygon(shape, DARK)
	surface.draw_rect(Rect2(Vector2(-19, -8) * scale_factor, Vector2(33, 17) * scale_factor), RED)
	surface.draw_rect(Rect2(Vector2(-19, -7) * scale_factor, Vector2(28, 3) * scale_factor), EDGE)
	surface.draw_rect(Rect2(Vector2(-7, -8) * scale_factor, Vector2(15, 17) * scale_factor), WINE)
	surface.draw_line(Vector2(8, -8) * scale_factor, Vector2(8, 9) * scale_factor, PAPER, 2.0 * scale_factor)
	surface.draw_line(Vector2(14, -8) * scale_factor, Vector2(19, -4) * scale_factor, EDGE, 2.0 * scale_factor)


static func erase(surface: CanvasItem, target: Vector2, elapsed: float, font: Font) -> void:
	var fade := smoothstep(0.0, 0.15, elapsed) * (1.0 - smoothstep(1.15, 1.42, elapsed))
	var slide := smoothstep(0.12, 1.06, elapsed)
	var cut_x := lerpf(661.0, target.x - 27.0, slide)
	surface.draw_rect(Rect2(0, 0, 640, 360), Color(DARK, fade * 0.66))
	surface.draw_rect(Rect2(0, 0, 640, 19 + 14 * fade), Color(DARK, fade))
	surface.draw_rect(Rect2(0, 341 - 14 * fade, 640, 33), Color(DARK, fade))
	surface.draw_line(Vector2(0, 32), Vector2(640, 32), Color(RED, fade * 0.65))
	surface.draw_line(Vector2(0, 328), Vector2(640, 328), Color(RED, fade * 0.65))
	for row in range(45):
		var y := float(row * 8)
		var jag := sin(float(row) * 4.783 + elapsed * 17.0) * 13.0
		var edge_x := clampf(cut_x + jag, 0.0, 640.0)
		surface.draw_rect(Rect2(edge_x, y, 640.0 - edge_x, 8), Color(DARK, fade * 0.86))
		surface.draw_rect(Rect2(edge_x, y, 3.0 + absf(jag) * 0.13, 6), Color(RED, fade * 0.80))
		if (row * 7) % 11 < 7:
			var grit := (Vector2(edge_x + float((row * 23) % 71), y + jag * 0.3)).round()
			surface.draw_rect(Rect2(grit, Vector2(4 + row % 4, 2)), Color(EDGE, fade * 0.68))
	var focus := (target - Vector2(0, 12)).round()
	seal(surface, focus, lerpf(66.0, 22.0, slide), -elapsed * 3.2, fade)
	surface.draw_arc(focus, lerpf(46.0, 16.0, slide), elapsed * 4.0, elapsed * 4.0 + TAU * 0.67, 32, Color(PAPER, fade * 0.7), 1.0)
	var head := Vector2(cut_x + 13, focus.y + sin(slide * PI * 2.5) * 9.0).round()
	for index in range(12):
		var side := float(index - 6)
		var start := head + Vector2(21.0 + float((index * 11) % 23), side * 7.0)
		surface.draw_line(start, start + Vector2(32.0 + absf(side) * 12.0, side * 1.9), Color(RED, fade * 0.77), 2.0)
	surface.draw_set_transform(head, -0.16)
	eraser(surface, 1.56)
	surface.draw_set_transform(Vector2.ZERO)
	var impact := smoothstep(0.93, 1.06, elapsed) * (1.0 - smoothstep(1.06, 1.35, elapsed))
	if impact > 0.0:
		burst(surface, focus, impact, 72.0)
		surface.draw_arc(focus, 20.0 + (elapsed - 0.93) * 137.0, 0.0, TAU, 56, Color(EDGE, impact), 2.0)
		for index in range(23):
			var ray := Vector2.from_angle(index * 2.39996)
			var start := focus + ray * (12.0 + (elapsed - 0.93) * float(78 + (index * 7) % 55))
			var end := start + ray * float(2 + index % 9)
			surface.draw_line(start.round(), end.round(), Color(PAPER, impact), 2.0)
	surface.draw_string(font, Vector2(32, 86), "擦　除", HORIZONTAL_ALIGNMENT_LEFT, -1, 29, Color(PAPER, fade))
