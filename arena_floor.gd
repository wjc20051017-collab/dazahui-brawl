extends Node2D

const Cover := preload("res://arena_cover.gd")
const MapArt := preload("res://arena_map_art.gd")
const TILES := preload("res://art/puny-arena.png")
var team_map := false
var fantasy_realm := false
var liujing_realm := false
var map_id := -1
var map_bounds := Cover.BOUNDS


func set_layout(layout: int, bounds: Rect2) -> void:
	map_id = layout
	map_bounds = bounds
	for child in get_children():
		if child is AnimatedSprite2D:
			child.visible = layout < 0
	queue_redraw()


func set_fantasy_realm(active: bool) -> void:
	fantasy_realm = active
	queue_redraw()


func set_liujing_realm(active: bool) -> void:
	liujing_realm = active
	queue_redraw()


func _draw() -> void:
	var bounds := map_bounds if map_id >= 0 else (Cover.TEAM_BOUNDS if team_map else Cover.BOUNDS)
	if fantasy_realm:
		_draw_fantasy_floor(bounds)
		if liujing_realm:
			_draw_liujing_layer(bounds)
		return
	if map_id >= 0:
		MapArt.floor(self, bounds, map_id)
		if liujing_realm:
			_draw_liujing_layer(bounds)
		return
	draw_rect(bounds.grow(360) if team_map else Rect2(0, 0, 640, 360), Color("#0b1220"))
	draw_rect(bounds.grow(8), Color("#1a2839"))
	draw_rect(bounds.grow(7), Color("#334357"), false, 2.0)
	draw_rect(bounds.grow(4), Color("#4b5b70"), false, 1.0)
	for row in range(ceili(bounds.size.y / 16.0)):
		for column in range(ceili(bounds.size.x / 16.0)):
			var tile := 1 if (column * 13 + row * 19) % 11 < 3 else 0
			var start := bounds.position + Vector2(column, row) * 16.0
			var tile_size := (bounds.end - start).min(Vector2(16, 16))
			draw_texture_rect_region(TILES, Rect2(start, tile_size), Rect2(Vector2(tile * 16, 0), tile_size))
	if team_map:
		_draw_team_lanes(bounds)
		if liujing_realm:
			_draw_liujing_layer(bounds)
		return
	for index in range(6):
		var x := 61.0 + 103.0 * index
		draw_rect(Rect2(x, 68, 25, 2), Color("#5d7188"))
		draw_rect(Rect2(x, 310, 25, 2), Color("#5d7188"))
	for pair in [[Vector2(168, 190), Color("#466f95")], [Vector2(472, 190), Color("#966951")]]:
		var anchor: Vector2 = pair[0]
		var color: Color = pair[1]
		draw_line(anchor - Vector2(30, 0), anchor + Vector2(30, 0), color, 1.0)
		for offset in [-30, 30]:
			var point := anchor + Vector2(offset, 0)
			draw_line(point - Vector2(0, 6), point + Vector2(0, 6), color, 1.0)
	if liujing_realm:
		_draw_liujing_layer(bounds)


func _draw_liujing_layer(bounds: Rect2) -> void:
	draw_rect(bounds, Color("#167de2", 0.21 if not fantasy_realm else 0.16))
	draw_rect(bounds.grow(-5), Color("#69ceff", 0.56), false, 1.4)
	for row in range(int(bounds.position.y) + 12, int(bounds.end.y), 19):
		draw_line(Vector2(bounds.position.x, row), Vector2(bounds.end.x, row), Color("#65bbfd", 0.13), 1.0)
		for column in range(int(bounds.position.x) + 9, int(bounds.end.x) - 4, 24):
			if (column * 11 + row * 7) % 21 >= 5:
				continue
			var p := Vector2(column, row)
			draw_polyline(PackedVector2Array([p + Vector2(1, 6), p, p + Vector2(9, 0)]), Color("#7bdcff", 0.32), 1.0)
			draw_rect(Rect2(p + Vector2(11, 0), Vector2(2, 2)), Color("#9ae5ff", 0.43))
	var center := bounds.get_center()
	for index in range(4):
		var angle := index * PI / 2.0 + PI / 4.0
		draw_arc(center, 30.0, angle, angle + PI * 0.35, 18, Color("#a0e9ff", 0.53), 1.2)


func _draw_team_lanes(bounds: Rect2) -> void:
	for y in [116.0, 352.0, 588.0]:
		draw_rect(Rect2(Vector2(bounds.position.x, y - 38.0), Vector2(bounds.size.x, 76)), Color("#8ba3c4", 0.10))
		for x in range(32, 1150, 24):
			draw_rect(Rect2(x, y, 12, 2), Color("#8395aa", 0.49))
	for x in [128.0, 1056.0]:
		var tint := Color("#56baff", 0.38) if x < 592.0 else Color("#ff975e", 0.38)
		for y in [112.0, 272.0, 432.0, 592.0]:
			draw_arc(Vector2(x, y), 21, 0, TAU, 24, tint, 2.0)
	var center := bounds.get_center()
	draw_circle(center, 43.0, Color("#172a42", 0.84))
	draw_arc(center, 42.0, 0.0, TAU, 40, Color("#92a9c0"), 2.0)
	draw_arc(center, 29.0, 0.0, TAU, 32, Color("#516d88"), 1.0)


func _draw_fantasy_floor(bounds: Rect2) -> void:
	draw_rect(bounds.grow(360.0), Color("#19080f"))
	draw_rect(bounds.grow(7.0), Color("#6f2732"))
	draw_rect(bounds, Color("#391120"))
	for y in range(int(bounds.position.y), int(bounds.end.y), 16):
		for x in range(int(bounds.position.x), int(bounds.end.x), 16):
			var tile := Rect2(Vector2(x, y), Vector2(16, 16)).intersection(bounds)
			draw_rect(tile, Color("#4e1829") if (x + y) % 32 == 0 else Color("#421524"))
			draw_line(tile.position, tile.position + Vector2(tile.size.x, 0), Color("#762b36"), 1)
			if (x * 7 + y * 11) % 19 < 2:
				draw_rect(Rect2(tile.position + Vector2(6, 5), Vector2(2, 2)), Color("#9a4647"))
	var center := bounds.get_center()
	draw_rect(Rect2(bounds.position.x, center.y - 34, bounds.size.x, 68), Color("#a12e3c", 0.35))
	for offset in [-32, 32]:
		draw_line(Vector2(bounds.position.x, center.y + offset), Vector2(bounds.end.x, center.y + offset), Color("#b77652"), 1)
	for size in [51.0, 83.0, 123.0]:
		draw_arc(center, size, 0.0, TAU, 64, Color("#9a4252"), 1)
	draw_rect(bounds.grow(-4), Color("#c48158"), false, 2)


static func draw_obstacle(surface: CanvasItem, item: Cover.Obstacle, fantasy := false, digital := false, layout := -1) -> void:
	var base := item.rect
	if item.hp == 0:
		_draw_debris(surface, item)
		return
	if digital:
		draw_obstacle(surface, item, fantasy, false, layout)
		var rim := Rect2(base.position - Vector2(0.0, 10.0), base.size + Vector2(0.0, 10.0))
		surface.draw_rect(rim, Color("#2562ae", 0.22))
		surface.draw_rect(rim, Color("#85dafe", 0.58), false, 1.0)
		surface.draw_line(rim.position + Vector2(4, 4), rim.position + Vector2(rim.size.x - 5, 4), Color("#b0ecff", 0.55), 1.0)
		return
	if fantasy:
		_draw_fantasy_obstacle(surface, item)
		return
	if layout >= 0:
		MapArt.obstacle(surface, item, layout, Cover.CRATE_HP)
		return
	surface.draw_rect(Rect2(base.position + Vector2(2, 5), base.size + Vector2(1, 1)), Color("#0b1421", 0.85))
	if item.breakable:
		var box := Rect2(base.position - Vector2(0, 10), base.size + Vector2(0, 10))
		surface.draw_rect(box, Color("#352721"))
		surface.draw_rect(Rect2(box.position + Vector2(2, 2), box.size - Vector2(4, 4)), Color("#8c684d"))
		surface.draw_rect(Rect2(box.position + Vector2(2, 2), Vector2(box.size.x - 4.0, 7)), Color("#c39569"))
		for index in range(1, 4):
			var x := box.position.x + index * 5.0 + 1.0
			surface.draw_line(Vector2(x, box.position.y + 4), Vector2(x, box.end.y - 3), Color("#674838"), 1.0)
		surface.draw_line(box.position + Vector2(3, 10), box.end - Vector2(4, 4), Color("#c1946e"), 3.0)
		surface.draw_rect(Rect2(box.position + Vector2(2, 8), Vector2(box.size.x - 4, 2)), Color("#d3a877"))
		if item.hp < Cover.CRATE_HP:
			var center := box.get_center().round()
			surface.draw_polyline(PackedVector2Array([center + Vector2(2, -7), center + Vector2(-2, -3),
				center + Vector2(2, 1), center + Vector2(0, 8)]), Color("#3d241f"), 2.0)
			var bar := box.position - Vector2(0, 4)
			surface.draw_rect(Rect2(bar, Vector2(box.size.x, 2)), Color("#30262a"))
			surface.draw_rect(Rect2(bar, Vector2(roundf(box.size.x * item.hp / Cover.CRATE_HP), 2)), Color("#f2b778"))
		if item.flash > 0.0:
			surface.draw_rect(box, Color("#ffd3a0", item.flash * 3.0), false, 1.0)
		return
	var column := Rect2(base.position - Vector2(0, 16), base.size + Vector2(0, 16))
	surface.draw_rect(column, Color("#212c3e"))
	surface.draw_rect(Rect2(column.position + Vector2(3, 4), column.size - Vector2(6, 5)), Color("#596a82"))
	surface.draw_rect(Rect2(column.position + Vector2(2, 2), Vector2(column.size.x - 4, 8)), Color("#8799ae"))
	surface.draw_rect(Rect2(column.position + Vector2(5, 14), Vector2(2, 19)), Color("#71839c"))
	surface.draw_rect(Rect2(column.position + Vector2(17, 13), Vector2(3, 19)), Color("#3b4a60"))
	surface.draw_rect(Rect2(base.position + Vector2(1, minf(19.0, base.size.y - 5.0)), Vector2(base.size.x - 2.0, 4)), Color("#778aa1"))
	if item.flash > 0.0:
		surface.draw_rect(column, Color("#c4d9ee", item.flash * 2.8), false, 1.0)


static func _draw_fantasy_obstacle(surface: CanvasItem, item: Cover.Obstacle) -> void:
	var base := item.rect
	var rise := 10.0 if item.breakable else 17.0
	var wall := Rect2(base.position - Vector2(0, rise), base.size + Vector2(0, rise))
	surface.draw_rect(Rect2(wall.position + Vector2(3, 5), wall.size), Color("#200810"))
	surface.draw_rect(wall, Color("#290d1d"))
	surface.draw_rect(wall.grow(-2), Color("#542035"))
	surface.draw_rect(Rect2(wall.position + Vector2(2, 2), Vector2(wall.size.x - 4.0, 5)), Color("#9b4650"))
	surface.draw_rect(Rect2(wall.position + Vector2(3, 4), wall.size - Vector2(6, 7)), Color("#bd7854"), false)
	for x in range(int(wall.position.x) + 8, int(wall.end.x) - 4, 15):
		var gem := Vector2(x, wall.get_center().y)
		surface.draw_colored_polygon(PackedVector2Array([gem + Vector2(0, -6), gem + Vector2(4, 0),
			gem + Vector2(0, 6), gem + Vector2(-4, 0)]), Color("#c14c5c"))
		surface.draw_rect(Rect2(gem - Vector2(0, 1), Vector2(2, 3)), Color("#f4ad7e"))
	if item.breakable:
		surface.draw_rect(Rect2(wall.position + Vector2(3, 5), Vector2((wall.size.x - 6) * float(item.hp) / Cover.CRATE_HP, 2)),
			Color("#eeb568"))
	if item.flash > 0.0:
		surface.draw_rect(wall, Color("#ffd7ac", item.flash * 3.0), false, 2.0)


static func _draw_debris(surface: CanvasItem, item: Cover.Obstacle) -> void:
	var center := item.rect.get_center().round()
	for index in range(7):
		var ray := Vector2.from_angle(float(index) * 2.4)
		var offset := ray * (6.0 + (index % 3) * 3.0)
		surface.draw_rect(Rect2((center + offset).round(), Vector2(3 + index % 3, 2)), Color("#715341"))
		if item.debris > 0.0:
			var progress := 1.0 - item.debris / 0.48
			var point := center + offset + ray * (progress * 26.0) - Vector2(0, sin(progress * PI) * 12.0)
			surface.draw_rect(Rect2(point.round(), Vector2(4, 3)), Color("#cc9b70", 1.0 - progress))
