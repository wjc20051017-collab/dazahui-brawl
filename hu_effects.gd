extends RefCounted

const Arsenal := preload("res://hu_arsenal.gd")
const OUTLINE := Color("#1b2535")
const STEEL := Color("#bedbe3")
const BRIGHT := Color("#ecfff8")
const BRASS := Color("#e1b67d")
const FOCUS := Color("#81e4d0")


static func weapon(surface: CanvasItem, grip: Vector2, angle: float, kind: int, focused: bool,
		secondary: Vector2, secondary_angle: float) -> void:
	surface.draw_set_transform(grip.round(), angle)
	var metal := FOCUS if focused else STEEL
	match kind:
		Arsenal.Weapon.SWORD:
			_sword(surface, Vector2.ZERO, metal)
			if focused:
				surface.draw_set_transform(secondary.round(), secondary_angle)
				_sword(surface, Vector2.ZERO, BRIGHT)
		Arsenal.Weapon.SABER:
			var length := 31.0 if focused else 24.0
			var blade := PackedVector2Array([Vector2(-1, -2), Vector2(length - 7, -5), Vector2(length, -9),
				Vector2(length - 1, -1), Vector2(length - 7, 4), Vector2(2, 3)])
			surface.draw_colored_polygon(blade, OUTLINE)
			surface.draw_polyline(PackedVector2Array([blade[0], blade[1], blade[2], blade[3], blade[4]]), metal, 2.0)
			surface.draw_line(Vector2(-6, 1), Vector2(2, 1), BRASS, 3.0)
		Arsenal.Weapon.BOW:
			if focused:
				surface.draw_line(Vector2(-7, 0), Vector2(16, 0), OUTLINE, 5.0)
				surface.draw_line(Vector2(-7, 0), Vector2(16, 0), metal, 2.0)
			surface.draw_arc(Vector2(-10, 0), 11.0, -1.12, 1.12, 13, BRASS, 3.0)
			surface.draw_line(Vector2(-5, -10), Vector2(-5, 10), BRIGHT, 1.0)
		Arsenal.Weapon.DAGGER:
			surface.draw_colored_polygon(PackedVector2Array([Vector2(-1, -2), Vector2(6, -4),
				Vector2(13, 0), Vector2(6, 3), Vector2(-1, 2)]), metal)
			surface.draw_line(Vector2(-5, 0), Vector2(3, 0), BRASS, 2.0)
	surface.draw_set_transform(Vector2.ZERO)


static func _sword(surface: CanvasItem, at: Vector2, metal: Color) -> void:
	surface.draw_line(at + Vector2(-6, 0), at + Vector2(23, 0), OUTLINE, 5.0)
	surface.draw_line(at + Vector2(2, 0), at + Vector2(23, 0), metal, 3.0)
	surface.draw_line(at + Vector2(1, -5), at + Vector2(1, 5), BRASS, 2.0)


static func cut(surface: CanvasItem, center: Vector2, angle: float, reach: float, kind: int, focused: bool, alpha: float) -> void:
	var tone := FOCUS if focused else STEEL
	var span := 1.18 if kind == Arsenal.Weapon.SABER else (0.45 if kind == Arsenal.Weapon.DAGGER else 0.78)
	var width := 4.0 if kind == Arsenal.Weapon.SABER else 2.0
	surface.draw_arc(center, reach - 3.0, angle - span, angle + span, 24, Color(tone, alpha * 0.52), width + 3.0)
	surface.draw_arc(center, reach, angle - span, angle + span * 0.76, 22, Color(BRIGHT, alpha), width)
	if focused and kind == Arsenal.Weapon.SWORD:
		surface.draw_arc(center + Vector2(0, 3), reach - 7.0, angle - span * 0.8, angle + span, 19, Color(FOCUS, alpha), 2.0)


static func arrow(surface: CanvasItem, at: Vector2, direction: Vector2, bolt: bool) -> void:
	surface.draw_set_transform(at.round(), direction.angle())
	var size := 1.45 if bolt else 1.0
	var tint := FOCUS if bolt else STEEL
	surface.draw_line(Vector2(-12, 0) * size, Vector2(8, 0) * size, OUTLINE, 5.0)
	surface.draw_line(Vector2(-11, 0) * size, Vector2(5, 0) * size, tint, 2.0)
	surface.draw_colored_polygon(PackedVector2Array([Vector2(3, -4) * size,
		Vector2(11, 0) * size, Vector2(3, 4) * size]), BRIGHT)
	surface.draw_set_transform(Vector2.ZERO)
