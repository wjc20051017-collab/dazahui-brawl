extends RefCounted

const SHADOW := Color("#131724")
const STEEL := Color("#5c6573")
const POLISHED := Color("#aeb8c1")
const EDGE := Color("#e1e6e9")
const GLINT := Color("#f5f6f4")


static func axe(surface: CanvasItem, at: Vector2, angle: float, growth: float, flying := false) -> void:
	var size := 1.0 + growth * 0.023
	var length := 18.0 + growth * 0.60
	var grip := at.round()
	if flying:
		grip -= Vector2.from_angle(angle) * length
	surface.draw_set_transform(grip, angle)
	surface.draw_line(Vector2(-6, 0), Vector2(length, 0), SHADOW, 5.0)
	surface.draw_line(Vector2(-5, 0), Vector2(length, 0), POLISHED, 3.0)
	surface.draw_line(Vector2(2, -1), Vector2(length, -1), GLINT, 1.0)
	surface.draw_line(Vector2(-6, 0), Vector2(1, 0), STEEL, 3.0)
	for index in range(3):
		var wrap := -4.0 + index * 2.0
		surface.draw_line(Vector2(wrap, -2), Vector2(wrap + 1.0, 2), POLISHED, 1.0)
	surface.draw_arc(Vector2(-2, 0), 6.0, 0.15, PI - 0.1, 10, POLISHED, 1.0)
	surface.draw_set_transform(grip + Vector2.from_angle(angle) * length, angle, Vector2.ONE * size)
	var blade := PackedVector2Array([
		Vector2(20, -8), Vector2(22, 1), Vector2(20, 9), Vector2(15, 16), Vector2(7, 21),
		Vector2(-3, 22), Vector2(-11, 20), Vector2(-17, 14), Vector2(-10, 16),
		Vector2(-2, 17), Vector2(6, 15), Vector2(13, 10), Vector2(17, 3)])
	surface.draw_colored_polygon(blade, STEEL)
	surface.draw_polyline(PackedVector2Array([blade[0], blade[1], blade[2], blade[3], blade[4], blade[5], blade[6], blade[7]]), GLINT, 2.0)
	surface.draw_polyline(PackedVector2Array([blade[7], blade[8], blade[9], blade[10], blade[11], blade[12], blade[0]]), POLISHED, 1.0)
	var spurs := PackedVector2Array([Vector2(1, 0), Vector2(-8, -7), Vector2(-9, -17),
		Vector2(-3, -13), Vector2(2, -5), Vector2(10, -10), Vector2(19, -11), Vector2(14, -5), Vector2(7, -2)])
	surface.draw_colored_polygon(spurs, STEEL)
	surface.draw_polyline(PackedVector2Array([spurs[1], spurs[2], spurs[3], spurs[4], spurs[5], spurs[6], spurs[7]]), EDGE, 1.0)
	for spoke_end in [Vector2(-8, 17), Vector2(5, 18), Vector2(16, 9)]:
		var bend: Vector2 = spoke_end * 0.57 + Vector2(-2, 0)
		surface.draw_polyline(PackedVector2Array([Vector2.ZERO, bend, spoke_end]), SHADOW, 4.0)
		surface.draw_polyline(PackedVector2Array([Vector2.ZERO, bend, spoke_end]), POLISHED, 2.0)
	surface.draw_circle(Vector2.ZERO, 5.5, SHADOW)
	surface.draw_circle(Vector2.ZERO, 4.5, POLISHED)
	surface.draw_circle(Vector2.ZERO, 2.5, STEEL)
	surface.draw_line(Vector2(-2, -1), Vector2(0, -3), GLINT, 1.0)
	surface.draw_set_transform(Vector2.ZERO)


static func sweep(surface: CanvasItem, at: Vector2, radius: float, angle: float, spin: bool, opacity: float) -> void:
	var width := 2.3 if spin else 2.0
	var span := PI * 1.3 if spin else 2.10
	surface.draw_arc(at, radius, angle - span * 0.5, angle + span * 0.5, 24, Color(STEEL, opacity * 0.72), width + 4.0)
	surface.draw_arc(at, radius + 2.0, angle - span * 0.46, angle + span * 0.46, 26, Color(EDGE, opacity), width)
	surface.draw_arc(at, radius - 3.0, angle - span * 0.28, angle + span * 0.36, 21, Color(POLISHED, opacity * 0.75), 1.0)
	for index in range(6):
		var ray := Vector2.from_angle(angle - span * 0.5 + (index + 0.5) * span / 6.0)
		var tip := (at + ray * (radius + 3.0 + index % 3 * 2.0)).round()
		surface.draw_line(tip, (tip + ray * (4.0 + index % 3)).round(), Color(GLINT, opacity * 0.67), 1.0)


static func chop(surface: CanvasItem, at: Vector2, forward: Vector2, reach: float, opacity: float) -> void:
	var side := forward.orthogonal()
	var start := (at + forward * 11.0 - Vector2(0, 16)).round()
	var end := (at + forward * (reach + 1.0)).round()
	surface.draw_colored_polygon(PackedVector2Array([start - side * 5.0, end - side * 12.0,
		end + forward * 8.0, end + side * 11.0, start + side * 3.0]), Color(STEEL, opacity * 0.58))
	surface.draw_line(start, end, Color(EDGE, opacity), 4.0)
	surface.draw_line(start - Vector2(0, 4), end + forward * 2.0, Color(GLINT, opacity * 0.85), 2.0)
	var spread := lerpf(24.0, 9.0, opacity)
	surface.draw_arc(end, spread, forward.angle() - 1.32, forward.angle() + 1.32, 20, Color(POLISHED, opacity * 0.76), 2.0)
	for index in range(8):
		var ray := forward.rotated((float(index) - 3.5) * 0.36)
		var spark := (end + ray * (spread + index % 3 * 3.0)).round()
		surface.draw_line(spark, (spark + ray * 5.0).round(), Color(EDGE, opacity * 0.88), 1.0)
