extends RefCounted

const Maps := preload("res://arena_maps.gd")
const PALETTES := [
	["#16272b", "#344044", "#596669", "#c5a570", "#637173", "#8a9897"],
	["#081824", "#173548", "#30556a", "#69e5f0", "#356078", "#83c1cc"],
	["#2a2418", "#605139", "#837254", "#d0ac67", "#897760", "#d3b281"],
	["#182b23", "#314e42", "#577865", "#d6c594", "#667d64", "#b9ba91"],
	["#1a2925", "#314c42", "#567265", "#f0c587", "#675355", "#a88170"],
	["#130d29", "#2b2147", "#414074", "#f86aa4", "#52467d", "#6bd7e6"],
]


static func floor(surface: CanvasItem, bounds: Rect2, map: int) -> void:
	var palette: Array = PALETTES[map]
	var field := Color(palette[1])
	var accent := Color(palette[3])
	surface.draw_rect(bounds.grow(500.0), Color(palette[0]))
	surface.draw_rect(bounds.grow(9.0), Color(palette[2]))
	surface.draw_rect(bounds, field)
	var tile := 24 if map in [Maps.TECH, Maps.NEON] else 28
	for row in range(ceili(bounds.size.y / tile)):
		for col in range(ceili(bounds.size.x / tile)):
			var pos := bounds.position + Vector2(col, row) * tile
			var modulation := float((row * 19 + col * 13 + map * 9) % 11 - 5) * 0.008
			var rect := Rect2(pos, Vector2.ONE * tile).intersection(bounds)
			surface.draw_rect(rect, field.lightened(modulation) if modulation >= 0.0 else field.darkened(-modulation))
			if (col * 23 + row * 17) % 13 < 3:
				surface.draw_rect(Rect2(pos + Vector2(5, 7), Vector2(4 + row % 3, 2)), Color(accent, 0.23))
	match map:
		Maps.STREET: _street(surface, bounds, false)
		Maps.TECH: _tech(surface, bounds)
		Maps.ANCIENT: _ancient(surface, bounds)
		Maps.CAMPUS: _campus(surface, bounds)
		Maps.RESIDENTIAL: _residential(surface, bounds)
		Maps.NEON: _street(surface, bounds, true)
	surface.draw_rect(bounds.grow(-4), Color(accent, 0.45), false, 1.0)
	for side in range(2):
		var start := Maps.spawn(bounds, side, 1)
		var team := Color("#6bb6e7") if side == 0 else Color("#ffb784")
		surface.draw_arc(start, 23, -2.4, 2.4, 24, Color(team, 0.52), 2.0)
		surface.draw_line(start - Vector2(14, 0), start + Vector2(14, 0), Color(team, 0.36), 1.0)


static func _street(surface: CanvasItem, bounds: Rect2, neon: bool) -> void:
	var road := _zone(bounds, Rect2(0, 0.35, 1, 0.30))
	var side := _zone(bounds, Rect2(0.456 if neon else 0.30, 0, 0.19, 1))
	var asphalt := Color("#241c39") if neon else Color("#252b30")
	var curb := Color("#59cbe3") if neon else Color("#85918d")
	surface.draw_rect(road.grow(5), Color(curb, 0.64))
	surface.draw_rect(side.grow(4), Color(curb, 0.43))
	surface.draw_rect(road, asphalt)
	surface.draw_rect(side, asphalt)
	_dashes(surface, Vector2(road.position.x, road.get_center().y), Vector2(road.end.x, road.get_center().y),
		Color("#a964ba", 0.60) if neon else Color("#b2a06d", 0.70), 27, 2)
	for x in [side.position.x - 23, side.end.x + 17]:
		for index in range(6):
			var y := road.position.y + 9 + float(index) * (road.size.y - 19) / 5.0
			surface.draw_rect(Rect2(x, y, 17, 3), Color("#e0b0df", 0.56) if neon else Color("#b6c0bc", 0.63))
	for index in range(9):
		var x := bounds.position.x + (index + 0.5) * bounds.size.x / 9.0
		for y in [road.position.y - 17, road.end.y + 17]:
			surface.draw_rect(Rect2(x, y, 19, 10), Color("#101321", 0.82))
			for bar in range(4):
				surface.draw_rect(Rect2(x + 3 + bar * 4, y + 2, 1, 7), Color(curb, 0.64))
			if neon:
				surface.draw_rect(Rect2(x-10, y-14, 47, 26), Color("#f249a4", 0.12))
				surface.draw_rect(Rect2(x-6, y-11, 33, 2), Color("#fa68b8", 0.74))


static func _tech(surface: CanvasItem, bounds: Rect2) -> void:
	var center := bounds.get_center()
	var roof := _zone(bounds, Rect2(0.11, 0.15, 0.78, 0.70))
	surface.draw_rect(roof, Color("#132f41"))
	surface.draw_rect(roof, Color("#528ba1"), false, 2.0)
	for r in [0.15, 0.26, 0.40]:
		var radius: float = bounds.size.y * r
		surface.draw_arc(center, radius, PI / 8, TAU + PI / 8, 9, Color("#72d2dc", 0.52), 2.0)
	for side in [-1, 1]:
		for i in range(7):
			var x: float = center.x + side * (bounds.size.x * 0.14 + i * bounds.size.x * 0.043)
			var top := center.y - bounds.size.y * 0.30
			var end := center.y + bounds.size.y * 0.30
			_dashes(surface, Vector2(x, top), Vector2(x, end), Color("#69cad3", 0.27), 28, 1)
			surface.draw_rect(Rect2(x - 4, top - 5, 8, 3), Color("#83e8f5", 0.70))
	surface.draw_circle(center, 15.0, Color("#63e9f0", 0.13))
	surface.draw_arc(center, 14.0, 0, TAU, 32, Color("#8ef9fc", 0.62), 1)


static func _ancient(surface: CanvasItem, bounds: Rect2) -> void:
	var ruin := _zone(bounds, Rect2(0.17, 0.12, 0.66, 0.76))
	for row in range(ceili(ruin.size.y / 28)):
		for col in range(ceili(ruin.size.x / 58)):
			var stone := Rect2(ruin.position + Vector2(col * 58 - (row % 2) * 16, row * 28), Vector2(55, 25)).intersection(ruin)
			surface.draw_rect(stone, Color("#a18a61", 0.24 + (row * 2 + col) % 3 * 0.06))
			surface.draw_line(stone.position, stone.position + Vector2(stone.size.x, 0), Color("#d2b27d", 0.39), 1.0)
	var center := bounds.get_center()
	for r in [36.0, 62.0, 85.0]:
		surface.draw_arc(center, r, 0, TAU, 5, Color("#e6ca96", 0.34), 2)
	for index in range(14):
		var p := _zone(bounds, Rect2(0.04 + index * 0.069, 0.89 if index % 2 else 0.09, 0, 0)).position
		surface.draw_line(p, p + Vector2(5, -7), Color("#bd9a62", 0.74), 2.0)
		surface.draw_rect(Rect2(p + Vector2(2, 0), Vector2(6, 3)), Color("#856740", 0.58))


static func _campus(surface: CanvasItem, bounds: Rect2) -> void:
	var track := _zone(bounds, Rect2(0.16, 0.26, 0.68, 0.54))
	surface.draw_rect(track.grow(9.0), Color("#815658"))
	for offset in [3.0, 9.0, 15.0]:
		surface.draw_rect(track.grow(-offset), Color("#dbb6a0", 0.61), false, 1)
	var court := track.grow(-20.0)
	surface.draw_rect(court, Color("#375b5f"))
	surface.draw_rect(court, Color("#b9c7ab"), false, 1)
	var center := court.get_center()
	surface.draw_line(Vector2(center.x, court.position.y), Vector2(center.x, court.end.y), Color("#a5bda8"), 1)
	surface.draw_arc(center, minf(40.0, court.size.y * 0.29), 0, TAU, 32, Color("#a5bda8"), 1)
	for box in [Rect2(0.04, 0.1, 0.91, 0.11), Rect2(0.09, 0.84, 0.82, 0.10)]:
		var walk := _zone(bounds, box)
		surface.draw_rect(walk, Color("#8b8972"))
		for x in range(int(walk.position.x) + 7, int(walk.end.x), 24):
			surface.draw_line(Vector2(x, walk.position.y), Vector2(x, walk.end.y), Color("#676858"), 1)


static func _residential(surface: CanvasItem, bounds: Rect2) -> void:
	var road := _zone(bounds, Rect2(0.0, 0.40, 1.0, 0.23))
	surface.draw_rect(road.grow(7.0), Color("#91998a"))
	surface.draw_rect(road, Color("#384349"))
	_dashes(surface, Vector2(road.position.x, road.get_center().y), Vector2(road.end.x, road.get_center().y), Color("#acb3a0", 0.55), 38, 1)
	for x in [0.17, 0.36, 0.68, 0.87]:
		for y in [0.08, 0.72]:
			var lawn := _zone(bounds, Rect2(x - 0.04, y, 0.11, 0.20))
			surface.draw_rect(lawn, Color("#39976f", 0.19))
			var fence_y := lawn.end.y
			_dashes(surface, Vector2(lawn.position.x, fence_y), Vector2(lawn.end.x, fence_y), Color("#c2a783", 0.65), 9, 3)
			var step := Vector2(lawn.get_center().x, lawn.position.y)
			for index in range(5):
				surface.draw_rect(Rect2(step + Vector2(-5, index * 6), Vector2(10, 3)), Color("#9d9787", 0.64))


static func obstacle(surface: CanvasItem, item, map: int, hit_points: int) -> void:
	var p: Array = PALETTES[map]
	var footprint: Rect2 = item.rect
	var trim := Color(p[3])
	var dark := Color(p[0])
	var face := Color(p[4])
	var highlight := Color(p[5])
	var rise := 9.0 if item.breakable else (6.0 if item.style == Maps.Prop.VEHICLE else 14.0)
	var body := Rect2(footprint.position - Vector2(0, rise), footprint.size + Vector2(0, rise))
	surface.draw_rect(Rect2(footprint.position + Vector2(3, 5), footprint.size), Color(dark, 0.76))
	surface.draw_rect(body, dark)
	surface.draw_rect(body.grow(-2), face)
	var roof := Rect2(body.position + Vector2(3, 3), Vector2(body.size.x - 6.0, maxf(4.0, body.size.y * 0.37)))
	surface.draw_rect(roof, highlight)
	surface.draw_rect(Rect2(body.position + Vector2(2, body.size.y - 7), Vector2(body.size.x - 4, 4)), Color(dark, 0.57))
	match item.style:
		Maps.Prop.VEHICLE:
			var glass := Rect2(body.position + body.size * Vector2(0.23, 0.14), body.size * Vector2(0.50, 0.52))
			surface.draw_rect(glass, dark)
			surface.draw_line(glass.position + Vector2(3, 2), Vector2(glass.end.x - 2, glass.position.y + 2), highlight, 1)
			for y in [body.position.y + 3, body.end.y - 6]:
				surface.draw_rect(Rect2(body.end.x - 7, y, 5, 3), trim)
				surface.draw_rect(Rect2(body.position.x + 1, y, 4, 3), face.lightened(0.30))
		Maps.Prop.PLANTER:
			for x in range(int(body.position.x) + 7, int(body.end.x) - 3, 8):
				var y := body.position.y + 7 + x % 4
				surface.draw_circle(Vector2(x, y), 6, Color("#346448"))
				surface.draw_rect(Rect2(x - 2, y - 4, 4, 3), Color("#81af70"))
		Maps.Prop.MACHINE, Maps.Prop.CRATE:
			surface.draw_rect(body.grow(-4), Color(dark, 0.65), false, 1)
			surface.draw_line(body.position + Vector2(4, rise + 4), body.end - Vector2(5, 4), highlight, 1.0)
			surface.draw_rect(Rect2(body.position + Vector2(4, 5), Vector2(maxf(3.0, body.size.x * 0.31), 3.0)), trim)
		_:
			_wall_detail(surface, body, roof, map, dark, highlight, trim)
	if item.hp < hit_points and item.breakable:
		var bar := Rect2(body.position - Vector2(0, 4), Vector2(body.size.x, 2))
		surface.draw_rect(bar, dark)
		bar.size.x *= float(item.hp) / hit_points
		surface.draw_rect(bar, trim)
	if item.flash > 0.0:
		surface.draw_rect(body, Color(trim, item.flash * 5.0), false, 1.0)


static func _wall_detail(surface: CanvasItem, body: Rect2, roof: Rect2, map: int, dark: Color, pale: Color, trim: Color) -> void:
	var left := int(body.position.x) + 6
	var right := int(body.end.x) - 5
	if map == Maps.RESIDENTIAL:
		for y in range(int(roof.position.y) + 3, int(roof.end.y), 5):
			surface.draw_line(Vector2(left, y), Vector2(right, y), dark.lightened(0.17), 1.0)
			for x in range(left + y % 6, right, 8):
				surface.draw_line(Vector2(x, y), Vector2(x, y + 3), Color(dark, 0.34), 1.0)
		var door := Vector2(body.get_center().x - 4, body.end.y - 13)
		surface.draw_rect(Rect2(door, Vector2(9, 11)), dark)
	elif map == Maps.ANCIENT:
		for x in range(left, right, 12):
			var crenel := Vector2(x, body.position.y + 3 + x % 3)
			surface.draw_rect(Rect2(crenel - Vector2(1, 5), Vector2(7, 6)), pale.darkened(0.15))
			surface.draw_line(crenel + Vector2(1, 5), crenel + Vector2(1, 10), dark, 1)
		if body.size.x < 37.0 and body.size.y > 31.0:
			var start := body.get_center() - Vector2(6, 8)
			surface.draw_colored_polygon(PackedVector2Array([start, start + Vector2(11, 0), start + Vector2(10, 17),
				start + Vector2(5, 14), start + Vector2(0, 18)]), Color("#854544", 0.92))
			surface.draw_line(start + Vector2(5, 2), start + Vector2(5, 10), trim, 1.0)
	elif map == Maps.STREET and body.size.x >= 60.0:
		for x in range(left, right, 8):
			var storefront := Rect2(x, body.end.y - 14, 7, 4)
			surface.draw_rect(storefront, Color("#aa7770") if x % 3 else Color("#d5c09a"))
	elif map == Maps.NEON:
		var sign := Rect2(roof.position + Vector2(3, 1), Vector2(minf(roof.size.x * 0.63, 54.0), 5))
		surface.draw_rect(sign.grow(3), Color(trim, 0.21))
		surface.draw_rect(sign, dark)
		_dashes(surface, sign.position + Vector2(3, 2), Vector2(sign.end.x - 2, sign.position.y + 2), trim, 6, 1)
	var step := 11 if map == Maps.ANCIENT else 15
	for x in range(left, right, step):
		var at := Vector2(x, roof.end.y + 4)
		surface.draw_rect(Rect2(at, Vector2(7, 4)), Color(dark, 0.87))
		if map in [Maps.TECH, Maps.NEON, Maps.CAMPUS, Maps.RESIDENTIAL]:
			surface.draw_rect(Rect2(at + Vector2(1, 1), Vector2(5, 1)), trim)
		elif map == Maps.ANCIENT:
			surface.draw_line(at, at + Vector2(0, 7), pale.darkened(0.34), 1)
	if map in [Maps.TECH, Maps.NEON]:
		surface.draw_line(body.position + Vector2(4, 2), Vector2(body.end.x - 4, body.position.y + 2), trim, 2.0)


static func _zone(bounds: Rect2, uv: Rect2) -> Rect2:
	return Rect2((bounds.position + bounds.size * uv.position).round(), (bounds.size * uv.size).round())


static func _dashes(surface: CanvasItem, from: Vector2, to: Vector2, tint: Color, spacing: int, width: int) -> void:
	var direction := from.direction_to(to)
	var length := from.distance_to(to)
	for amount in range(0, floori(length), spacing):
		surface.draw_line(from + direction * amount, from + direction * minf(length, amount + spacing * 0.55), tint, width)
