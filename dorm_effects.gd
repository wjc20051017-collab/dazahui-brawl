extends RefCounted

const Grip := preload("res://weapon_pose.gd")
const Dorm := preload("res://dorm_leader.gd")
const SLASH_SECONDS := 0.28
const RED_CUT_DELAY := 0.055
const CONTACT_SECONDS := 0.22
const QUAKE_SECONDS := 0.78

const STEEL := Color("#a8c7e5")
const SILVER := Color("#f4f9ff")
const RED := Color("#f34c59")
const EMBER := Color("#ffbb87")


class Contact:
	var at: Vector2
	var heading: Vector2
	var dual: bool
	var left := CONTACT_SECONDS

	func _init(point: Vector2, direction: Vector2, is_dual: bool) -> void:
		at = point
		heading = direction
		dual = is_dual


static func swing_pose(facing: Vector2, windup: float, elapsed: float, dual: bool) -> Transform2D:
	var handedness := -1.0 if facing.x < 0.0 else 1.0
	if elapsed < 0.0:
		var crouch := windup * windup
		return Transform2D(-0.18 * handedness * crouch, -facing * crouch * 4.0 + Vector2(0, crouch * 2.0))
	var snap := 1.0 - smoothstep(0.05, 0.25, elapsed)
	if dual:
		var counter := smoothstep(0.045, 0.11, elapsed)
		var twist := lerpf(0.24, -0.20, counter) * snap * handedness
		var side := facing.orthogonal() * lerpf(2.5, -3.5, counter)
		return Transform2D(twist, (facing * 5.0 + side) * snap)
	return Transform2D(0.25 * handedness * snap, (facing * 7.0 + Vector2(0, 2)) * snap)


static func weapon(surface: CanvasItem, fighter, body: Transform2D) -> void:
	var dorm: Dorm = fighter.dorm
	var facing: Vector2 = fighter.facing
	var dual := dorm.feast_left > 0.0
	var phase := -1.0
	if fighter.attack_tick >= 0:
		var winding: bool = fighter.attack_tick < Dorm.IMPACT_TICK
		dual = dorm.swing_dual if winding else dorm.slash_dual
		phase = 0.34 * clampf(dorm.swing_progress / Dorm.IMPACT_TICK, 0.0, 1.0) if winding else (
			0.34 + 0.66 * clampf(1.0 - dorm.slash_left / SLASH_SECONDS, 0.0, 1.0))
	var first := Grip.carry_angle(facing)
	var second := Grip.carry_angle(facing, 0.0, -1)
	var reach := 0.0
	var other_reach := 0.0
	if phase >= 0.0:
		first = Grip.swing_angle(facing, phase, -1.44, 1.13)
		reach = sin(phase * PI) * (6.0 if dual else 8.0)
		if dual:
			var delay := clampf((phase - 0.16) / 0.84, 0.0, 1.0)
			second = Grip.swing_angle(facing, delay, -1.28, 0.98, -1)
			other_reach = sin(delay * PI) * 7.0
	var scale := body.x.length()
	var primary_hand := Grip.hand(body, facing, 1, reach)
	Grip.forearm(surface, body, facing, primary_hand, Color("#d6c1a1"))
	_held_blade(surface, primary_hand, first, scale, false)
	if dual:
		var secondary_hand := Grip.hand(body, facing, -1, other_reach)
		Grip.forearm(surface, body, facing, secondary_hand, Color("#d6c1a1"), -1)
		_held_blade(surface, secondary_hand, second, scale, true)


static func _held_blade(surface: CanvasItem, hand: Vector2, angle: float, scale: float, red_blade: bool) -> void:
	surface.draw_set_transform(hand, angle, Vector2.ONE * scale)
	var tip := 34.0 if red_blade else 38.0
	var edge := EMBER if red_blade else SILVER
	var core := RED if red_blade else STEEL
	surface.draw_line(Vector2(-8, 0), Vector2(6, 0), Color("#3f3337"), 4)
	surface.draw_line(Vector2(-7, 0), Vector2(2, 0), Color("#a68155"), 2)
	surface.draw_colored_polygon(PackedVector2Array([Vector2(4, -3), Vector2(12, -5.5),
		Vector2(tip - 4, -5.5), Vector2(tip, 0), Vector2(tip - 4, 4.5), Vector2(7, 3.5)]), core)
	surface.draw_polyline(PackedVector2Array([Vector2(7, -3), Vector2(12, -5.5), Vector2(tip - 4, -5.5),
		Vector2(tip, 0), Vector2(tip - 4, 4.5)]), edge, 1.4)
	surface.draw_line(Vector2(6, -6), Vector2(6, 6), Color("#dab386"), 2)
	surface.draw_line(Vector2(14, 0), Vector2(tip - 5, 0), Color("#2d2534", 0.66), 1)
	surface.draw_set_transform(Vector2.ZERO)
	Grip.fist(surface, hand, Color("#e6b79b"), maxf(3.0, 3.0 * scale))


static func blade_light(surface: CanvasItem, at: Vector2, heading: Vector2, reach: float,
		elapsed: float, dual: bool) -> void:
	var angle := heading.angle()
	if not dual:
		_ribbon(surface, at - Vector2(0, 9), angle, reach * 1.03, -1.33, 0.96,
			elapsed / SLASH_SECONDS, 15.0, STEEL, SILVER)
		return
	var side := heading.orthogonal()
	_ribbon(surface, at - Vector2(0, 13) + side * 7.0, angle, reach * 0.86, -1.12, 0.87,
		elapsed / 0.23, 9.0, STEEL, SILVER)
	if elapsed >= RED_CUT_DELAY:
		_ribbon(surface, at - Vector2(0, 6) - side * 7.0, angle, reach, 1.08, -0.89,
			(elapsed - RED_CUT_DELAY) / (SLASH_SECONDS - RED_CUT_DELAY), 11.0, RED, EMBER)


static func _ribbon(surface: CanvasItem, center: Vector2, facing_angle: float, reach: float,
		start: float, finish: float, fraction: float, width: float, tint: Color, edge: Color) -> void:
	if fraction >= 1.0 or reach <= 0.0:
		return
	var sweep := maxf(0.28, smoothstep(0.0, 0.60, fraction))
	var fade := 1.0 - smoothstep(0.32, 1.0, fraction)
	var tail := lerpf(start, finish, smoothstep(0.28, 1.0, fraction) * 0.78)
	var head := lerpf(start, finish, sweep)
	var outer := PackedVector2Array()
	var inner := PackedVector2Array()
	for index in range(17):
		var u := float(index) / 16.0
		var unit := Vector2.from_angle(facing_angle + lerpf(tail, head, u))
		var belly := sin(PI * u)
		outer.append(center + unit * (reach + belly * 3.5))
		if index > 0 and index < 16:
			inner.append(center + unit * (reach - belly * width * (0.75 + 0.25 * fade)))
	var polygon := outer.duplicate()
	inner.reverse()
	polygon.append_array(inner)
	surface.draw_colored_polygon(polygon, Color(tint, fade * 0.82))
	surface.draw_polyline(outer, Color(edge, fade), 2.5 if width > 12.0 else 1.7)
	for index in range(2, 16, 4):
		var turn := Vector2.from_angle(facing_angle + lerpf(tail, head, float(index) / 16.0))
		var speck := (center + turn * (reach + 4.0 + fraction * 12.0)).round()
		surface.draw_rect(Rect2(speck, Vector2(2, 2)), Color(edge, fade * 0.85))


static func hit_sparks(surface: CanvasItem, contact: Contact) -> void:
	var t := 1.0 - contact.left / CONTACT_SECONDS
	var fade := 1.0 - t
	var at := contact.at - Vector2(0, 9)
	var tint := EMBER if contact.dual else SILVER
	if t < 0.48:
		var tip := contact.heading * lerpf(13.0, 4.0, t)
		var side := tip.orthogonal() * 0.46
		surface.draw_colored_polygon(PackedVector2Array([at + tip, at + side,
			at - tip, at - side]), Color(tint, fade))
	for index in range(9):
		var direction := contact.heading.rotated((float(index) - 4.0) * 0.31)
		var distance := (9.0 + float(index % 3) * 3.0) + t * (17.0 + float(index % 4) * 6.0)
		var end := at + direction * distance
		surface.draw_line(end - direction * (5.0 + float(index % 2) * 3.0), end,
			Color(tint if index % 2 == 0 else RED if contact.dual else STEEL, fade), 2.0)


static func quake(surface: CanvasItem, at: Vector2, fraction: float) -> void:
	var t := clampf(fraction, 0.0, 1.0)
	var fade := 1.0 - t
	var flash := 1.0 - smoothstep(0.01, 0.16, t)
	if flash > 0.0:
		surface.draw_circle(at, lerpf(25.0, 56.0, t * 3.8), Color("#ffbc83", flash * 0.28))
		surface.draw_circle(at, lerpf(11.0, 22.0, t * 3.8), Color("#fff0bd", flash * 0.74))
	for index in range(8):
		var ray := Vector2.from_angle(TAU * (float(index) + 0.07 * (index % 3)) / 8.0)
		var side := ray.orthogonal()
		var length := 31.0 + float(index * 11 % 29)
		var opened := lerpf(0.45, 1.0, smoothstep(0.0, 0.24, t))
		var a := at + ray * 5.0
		var b := at + ray * length * 0.34 * opened + side * (4.0 if index % 2 == 0 else -4.0)
		var c := at + ray * length * 0.68 * opened - side * 3.0
		var d := at + ray * length * opened
		var vein := PackedVector2Array([a.round(), b.round(), c.round(), d.round()])
		surface.draw_polyline(vein, Color("#1e111e", fade * 0.95), 4.0)
		surface.draw_polyline(vein, Color("#fa695a", fade * 0.88), 1.3)
		surface.draw_line(c, c.lerp(d, 0.64) + side * 12.0, Color("#b9444c", fade * 0.83), 1.0)
	var leading := lerpf(14.0, 104.0, 1.0 - pow(fade, 1.7))
	surface.draw_arc(at, leading, 0.0, TAU, 64, Color("#f4525c", fade * 0.64), 5.0)
	surface.draw_arc(at, leading - 2.0, 0.0, TAU, 48, Color("#ffdca7", fade * 0.88), 1.7)
	if t > 0.12:
		surface.draw_arc(at, maxf(10.0, leading - 24.0), 0.0, TAU, 48, Color("#e45b64", fade * 0.48), 2.0)
	for index in range(16):
		var heading := Vector2.from_angle(float(index) * TAU / 16.0 + 0.13 * (index % 3))
		var distance := (11.0 + t * (50.0 + float(index * 13 % 31)))
		var floor_point := at + heading * distance
		var lift := sin(PI * minf(1.0, t * (1.3 + 0.1 * (index % 3)))) * (15.0 + float(index % 4) * 5.0)
		var chip := (floor_point - Vector2(0, lift)).round()
		var size := float(2 + index % 3)
		surface.draw_rect(Rect2(floor_point.round(), Vector2(size + 1.0, 2)), Color("#211522", fade * 0.64))
		surface.draw_rect(Rect2(chip, Vector2(size, size)), Color("#714654", fade))
		surface.draw_rect(Rect2(chip, Vector2(size, 1)), Color("#ffd5aa", fade))
