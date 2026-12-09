extends RefCounted

const SHADOW := Color("#202940")
const EDGE := Color("#bcebf1")
const RUSH := Color("#73bfd5")
const SPACE := Color("#ad91eb")


static func katana(view: CanvasItem, grip: Vector2, angle: float, length: float) -> void:
	view.draw_set_transform(grip.round(), angle)
	view.draw_line(Vector2(-5, 0), Vector2(length, -2), SHADOW, 4.0)
	view.draw_polyline(PackedVector2Array([Vector2(1, 0), Vector2(length - 5, 0), Vector2(length, -2)]), EDGE, 2.0)
	view.draw_line(Vector2(-1, -4), Vector2(-1, 4), RUSH, 2.0)
	view.draw_set_transform(Vector2.ZERO)


static func cut(view: CanvasItem, at: Vector2, facing: Vector2, reach: float, thrust: bool, boosted: bool, alpha: float) -> void:
	var tone := SPACE if boosted else RUSH
	var side := facing.orthogonal()
	var tip := at + facing * reach
	if thrust:
		view.draw_colored_polygon(PackedVector2Array([at + side * 5, tip + side * 2, tip + facing * 7,
			tip - side * 2, at - side * 5]), Color(tone, alpha * 0.55))
		view.draw_line(at + facing * 13, tip, Color(EDGE, alpha), 2.0)
	else:
		var angle := facing.angle()
		view.draw_arc(at, reach - 4.0, angle - 0.92, angle + 0.92, 26, Color(tone, alpha * 0.56), 5.0)
		view.draw_arc(at, reach - 2.0, angle - 0.86, angle + 0.56, 25, Color(EDGE, alpha), 2.0)
		view.draw_arc(at, reach - 9.0, angle - 0.64, angle + 0.38, 20, Color(EDGE, alpha * 0.62), 1.0)


static func portal(view: CanvasItem, at: Vector2, time: float) -> void:
	view.draw_set_transform(at.round(), 0.0, Vector2(0.62, 1.05))
	view.draw_circle(Vector2.ZERO, 13.0, Color(SHADOW, 0.88))
	view.draw_arc(Vector2.ZERO, 13.0, 0.0, TAU, 30, Color(SPACE, 0.64), 2.0)
	view.draw_arc(Vector2.ZERO, 10.0, time, time + PI * 1.55, 27, EDGE, 1.0)
	view.draw_set_transform(Vector2.ZERO)


static func kick(view: CanvasItem, at: Vector2, facing: Vector2, power: float) -> void:
	var origin := at - facing * 18.0
	var side := facing.orthogonal()
	var hit := at + facing * 2.0
	view.draw_line(origin, hit, Color(SHADOW, power), 7.0)
	view.draw_line(origin, hit, Color(RUSH, power), 4.0)
	view.draw_arc(hit, 8.0 + (1.0 - power) * 17.0, facing.angle() - 1.38,
		facing.angle() + 1.38, 17, Color(EDGE, power), 2.0)
	for index in range(3):
		var point := hit + facing * float(index * 4 + 4) + side * float(index * 5 - 5)
		view.draw_rect(Rect2(point.round(), Vector2(3, 2)), Color(EDGE, power * 0.8))
