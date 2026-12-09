extends RefCounted

# Socket offsets are relative to the sprite's standing origin, in atlas pixels.
const GRIPS := [Vector2(5, -1), Vector2(7, 0), Vector2(7, 0), Vector2(-7, 0),
	Vector2(-5, -1), Vector2(-6, -1), Vector2(7, -2), Vector2(6, -1)]


static func body_pose(center: Vector2, facing: Vector2, column: int, scale: Vector2,
		angle := 0.0, baseline := 13.0, hit_shift := Vector2.ZERO) -> Transform2D:
	var step := Vector2.ZERO
	if column in [1, 3, 5]:
		step.y = -1.0
	elif column == 7:
		step = facing.round()
	var body := Transform2D(angle, center)
	var alignment := Vector2(0, baseline - 13.0 * scale.y) + hit_shift + step * scale
	return body * Transform2D(0.0, scale, 0.0, alignment)


static func hand(body: Transform2D, facing: Vector2, side := 1, extension := 0.0, lift := 0.0) -> Vector2:
	var row := posmod(roundi(facing.angle() * 8.0 / TAU), 8)
	var socket: Vector2 = GRIPS[row]
	socket.x *= side
	var reach := facing * extension
	reach.y = clampf(reach.y, -4.5, 4.5)
	return (body * (socket + reach - Vector2(0, lift))).round()


static func carry_angle(facing: Vector2, gait := 0.0, side := 1) -> float:
	var hand_side := signf(hand(Transform2D.IDENTITY, facing, side).x)
	return atan2(0.53 + gait * 0.10, hand_side)


static func swing_angle(facing: Vector2, phase: float, start: float, end: float, side := 1) -> float:
	var east := signf(hand(Transform2D.IDENTITY, facing, side).x)
	var turn := lerpf(start, end, smoothstep(0.0, 0.72, phase))
	var active := facing.angle() + east * turn
	return lerp_angle(active, carry_angle(facing, 0.0, side), smoothstep(0.68, 1.0, phase))


static func forearm(surface: CanvasItem, body: Transform2D, facing: Vector2,
		grip: Vector2, tint: Color, side := 1) -> void:
	var wrist := hand(body, facing, side)
	if wrist.distance_squared_to(grip) > 4.0:
		surface.draw_line(wrist, grip, Color("#191722"), 4.0 * body.x.length())
		surface.draw_line(wrist, grip, tint, 2.5 * body.x.length())


static func fist(surface: CanvasItem, grip: Vector2, tint: Color, size := 3.0) -> void:
	surface.draw_rect(Rect2((grip - Vector2.ONE).round(), Vector2(size, size - 1.0)), tint)
