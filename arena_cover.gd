extends RefCounted

const Maps := preload("res://arena_maps.gd")
const BOUNDS := Rect2(14, 62, 612, 256)
const TEAM_BOUNDS := Rect2(16, 16, 1152, 672)
const TEAM_LAYOUT := [
	[Rect2(280, 182, 135, 26), false], [Rect2(280, 496, 135, 26), false],
	[Rect2(769, 182, 135, 26), false], [Rect2(769, 496, 135, 26), false],
	[Rect2(502, 280, 34, 144), false], [Rect2(648, 280, 34, 144), false],
	[Rect2(575, 120, 34, 65), false], [Rect2(575, 519, 34, 65), false],
	[Rect2(195, 306, 25, 21), true], [Rect2(195, 377, 25, 21), true],
	[Rect2(964, 306, 25, 21), true], [Rect2(964, 377, 25, 21), true],
	[Rect2(337, 315, 32, 23), true], [Rect2(337, 366, 32, 23), true],
	[Rect2(815, 315, 32, 23), true], [Rect2(815, 366, 32, 23), true],
	[Rect2(455, 87, 26, 23), true], [Rect2(703, 87, 26, 23), true],
	[Rect2(455, 594, 26, 23), true], [Rect2(703, 594, 26, 23), true],
	[Rect2(580, 284, 24, 23), true], [Rect2(580, 397, 24, 23), true],
]
const CRATE_HP := 16
const LAYOUT := [
	[Rect2(286, 104, 24, 24), false],
	[Rect2(330, 252, 24, 24), false],
	[Rect2(148, 121, 22, 19), true],
	[Rect2(207, 243, 22, 19), true],
	[Rect2(411, 118, 22, 19), true],
	[Rect2(470, 240, 22, 19), true],
]


class Obstacle:
	var rect: Rect2
	var breakable: bool
	var style: int
	var hp: int
	var flash := 0.0
	var debris := 0.0
	var half_damage_remainder := 0

	func _init(bounds: Rect2, can_break: bool, prop := Maps.Prop.SOLID) -> void:
		rect = bounds
		breakable = can_break
		style = prop
		hp = CRATE_HP if can_break else 1


class Contact:
	var obstacle: Obstacle
	var fraction: float

	func _init(item: Obstacle, travel: float) -> void:
		obstacle = item
		fraction = travel


var items: Array[Obstacle] = []
var bounds := BOUNDS
var map_id := -1


func reset(team_map := false, layout := -1) -> void:
	items.clear()
	map_id = layout
	bounds = TEAM_BOUNDS if team_map else (Maps.DUEL_BOUNDS if layout >= 0 else BOUNDS)
	if map_id >= 0:
		for definition in Maps.LAYOUTS[map_id]:
			var style: int = definition[1]
			var breakable := style in [Maps.Prop.CRATE, Maps.Prop.MACHINE]
			items.append(Obstacle.new(Maps.footprint(bounds, definition[0]), breakable, style))
	else:
		for definition in (TEAM_LAYOUT if team_map else LAYOUT):
			items.append(Obstacle.new(definition[0], definition[1]))
	items.sort_custom(func(a: Obstacle, b: Obstacle): return a.rect.end.y < b.rect.end.y)


func advance(delta: float) -> void:
	for item in items:
		item.flash = maxf(0.0, item.flash - delta)
		item.debris = maxf(0.0, item.debris - delta)


func damage(item: Obstacle, amount: int, half_damage := false) -> void:
	item.flash = 0.14
	if item.breakable and item.hp > 0:
		if half_damage:
			var total := amount + item.half_damage_remainder
			amount = total >> 1
			item.half_damage_remainder = total & 1
		item.hp = maxi(0, item.hp - amount)
		if item.hp == 0:
			item.debris = 0.48


func first_hit(start: Vector2, finish: Vector2, radius := 0.0) -> Contact:
	var nearest: Contact
	for item in items:
		if item.hp == 0:
			continue
		var fraction := _entry(start, finish, item.rect.grow(radius))
		if fraction >= 0.0 and (nearest == null or fraction < nearest.fraction):
			nearest = Contact.new(item, fraction)
	return nearest


func is_clear(at: Vector2, radius: float) -> bool:
	return first_hit(at, at, radius) == null


func move_body(start: Vector2, wanted: Vector2, radius: float) -> Vector2:
	var limits := bounds.grow(-radius)
	var finish := wanted.clamp(limits.position, limits.end)
	var horizontal := _step(start, Vector2(finish.x, start.y), radius)
	return _step(horizontal, Vector2(horizontal.x, finish.y), radius)


func _step(start: Vector2, finish: Vector2, radius: float) -> Vector2:
	if start.is_equal_approx(finish):
		return start
	var earliest := 1.0
	for item in items:
		if item.hp == 0:
			continue
		var box := item.rect.grow(radius)
		if box.has_point(start) and finish.distance_squared_to(box.get_center()) > start.distance_squared_to(box.get_center()):
			continue
		var fraction := _entry(start, finish, box)
		if fraction >= 0.0:
			earliest = minf(earliest, fraction)
	if earliest >= 1.0:
		return finish
	return start.lerp(finish, maxf(0.0, earliest - 0.06 / start.distance_to(finish)))


func route(start: Vector2, goal: Vector2, radius: float, waypoint_tolerance := 1.0) -> Vector2:
	var collision := first_hit(start, goal, radius)
	if collision == null:
		return goal
	var box := collision.obstacle.rect.grow(radius + 3.0)
	var best := INF
	var waypoint := goal
	for corner in [box.position, Vector2(box.end.x, box.position.y), box.end, Vector2(box.position.x, box.end.y)]:
		if (not bounds.has_point(corner) or start.distance_squared_to(corner) < waypoint_tolerance * waypoint_tolerance
				or first_hit(start, corner, radius) != null):
			continue
		var score := start.distance_to(corner) + goal.distance_to(corner)
		if score < best:
			best = score
			waypoint = corner
	return waypoint


func strike(start: Vector2, direction: Vector2, reach: float, cone: float, amount: int, half_damage := false) -> void:
	for item in items:
		if item.hp == 0:
			continue
		var center := item.rect.get_center()
		var nearest := start.clamp(item.rect.position, item.rect.end)
		var offset := center - start
		if (nearest.distance_squared_to(start) > reach * reach
				or (cone >= 0.0 and offset.normalized().dot(direction) < cone)):
			continue
		var contact := first_hit(start, center)
		if contact != null and contact.obstacle == item:
			damage(item, amount, half_damage)


func _entry(start: Vector2, stop: Vector2, box: Rect2) -> float:
	var direction := stop - start
	var begin := 0.0
	var end := 1.0
	for axis in range(2):
		if is_zero_approx(direction[axis]):
			if start[axis] < box.position[axis] or start[axis] > box.end[axis]:
				return -1.0
		else:
			var first := (box.position[axis] - start[axis]) / direction[axis]
			var last := (box.end[axis] - start[axis]) / direction[axis]
			begin = maxf(begin, minf(first, last))
			end = minf(end, maxf(first, last))
			if begin > end:
				return -1.0
	return begin
