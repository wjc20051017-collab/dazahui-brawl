extends RefCounted

const WeaponPose := preload("res://weapon_pose.gd")
const Power := preload("res://fantasy_power.gd")
const MAGE := preload("res://art/fantasy-mage.png")
const PRIEST := preload("res://art/fantasy-priest.png")
const ROYAL_BLADE := preload("res://art/fantasy-royal-blade.png")
const ROYAL_SEAL := preload("res://art/fantasy-royal-seal.png")
const ROYAL_SLASH := preload("res://art/fantasy-royal-slash.png")
const ROYAL_ORB := preload("res://art/fantasy-royal-orb.png")
const WINE := Color("#661426")
const RED := Color("#f03f55")
const PEARL := Color("#ffe5d8")
const GOLD := Color("#ffd687")
const VIOLET := Color("#c2a7ff")
const SHADOW := Color("#220c23")


static func seal(surface: CanvasItem, at: Vector2, radius: float, color: Color, age: float, alpha: float) -> void:
	var pulse := 1.0 + 0.035 * sin(age * 4.0)
	var tint := color.lerp(Color.WHITE, 0.64)
	_layer(surface, ROYAL_SEAL, at, Vector2(radius * 2.10, radius * 1.46) * pulse,
		Color(tint, alpha * 0.39), sin(age * 0.63) * 0.16)
	surface.draw_arc(at, radius, 0.0, TAU, 64, Color(color, alpha * 0.80), 2.0)
	surface.draw_arc(at, radius * 0.90, -age, TAU - age, 48, Color(color, alpha * 0.51), 1.0)
	for index in range(12):
		var direction := Vector2.from_angle(index * TAU / 12.0 + age * 0.25)
		var point := (at + direction * (radius - 7.0)).round()
		var side := direction.orthogonal()
		surface.draw_polyline(PackedVector2Array([point + side * 3.0, point + direction * 5.0, point - side * 3.0]),
			Color(color, alpha * 0.75), 1.0)


static func ward(surface: CanvasItem, at: Vector2, age: float) -> void:
	var center := at - Vector2(0, 9)
	var shadow := center + Vector2(-30, -31 + sin(age * 3.5) * 4)
	_spirit(surface, MAGE, shadow, VIOLET, age, 0.94)
	for index in range(3):
		var ray := Vector2.from_angle(-age * 1.2 + index * TAU / 3.0)
		diamond(surface, shadow + ray * 23.0, 1.8, Color(PEARL, 0.88))
	surface.draw_circle(center, 21, Color(VIOLET, 0.11))
	surface.draw_arc(center, 22, age, age + PI * 1.45, 28, Color(VIOLET, 0.62), 2.0)
	surface.draw_arc(center, 19, PI - age, PI * 1.63 - age, 20, Color(PEARL, 0.77), 1.0)
	for i in range(4):
		var ray := Vector2.from_angle(age * 1.2 + i * PI / 2.0)
		diamond(surface, center + ray * 22.0, 2.7, Color(VIOLET, 0.81))


static func grace(surface: CanvasItem, at: Vector2, age: float, left: float, facing: Vector2) -> void:
	var radius := Power.FIELD_RADIUS
	var opacity := minf(left * 2.0, 1.0)
	surface.draw_circle(at, radius, Color("#f0a147", opacity * 0.12))
	_layer(surface, ROYAL_SEAL, at, Vector2(radius * 1.9, radius * 1.40), Color(GOLD, opacity * 0.17), age * 0.19)
	seal(surface, at, radius, GOLD, age, opacity * 0.82)
	seal(surface, at, radius * 0.68, GOLD, -age * 1.2, opacity * 0.26)
	for index in range(16):
		var ray := Vector2.from_angle(index * 2.39996 + age * 0.22)
		var rise := fposmod(age * 1.35 + float(index) * 0.19, 1.0)
		var mote := at + ray * (40.0 + index * 7.3) - Vector2(0.0, rise * 33.0)
		diamond(surface, mote, 1.0 + float(index % 3), Color(GOLD, sin(rise * PI) * opacity * 0.65))
	var center := at - Vector2(0, 10)
	_spirit(surface, PRIEST, center - facing * 35.0 + Vector2(0, -27 + sin(age * 3.0) * 4), GOLD, age, opacity)
	for side in [-1, 1]:
		var wing := float(side)
		var flap := sin(age * 9.0 + wing * 0.18) * 7.0
		for feather in range(6):
			var index := float(feather)
			var base := center + Vector2(wing * (3 + index * 2), index * 1.2)
			var tip := center + Vector2(wing * (29 - index * 2.3), -20 + index * 6.1 + flap)
			var tint := Color(GOLD.lerp(PEARL, float(feather % 3) * 0.27), opacity * (0.9 - index * 0.09))
			surface.draw_colored_polygon(PackedVector2Array([base, tip, base + Vector2(0, 5)]), tint)
			surface.draw_line(tip, base + Vector2(-wing * 4, 5), tint, 1.0)


static func judgment(surface: CanvasItem, center: Vector2, left: float) -> void:
	var descent := 1.0 - clampf(left / Power.DROP_TIME, 0.0, 1.0)
	var speed := pow(descent, 3.0)
	var blade := center - Vector2(0, (1.0 - speed) * 290.0)
	if left > 0.0:
		seal(surface, center, lerpf(158.0, 34.0, descent), RED, -descent * 8.0, 0.80)
		surface.draw_colored_polygon(PackedVector2Array([center + Vector2(-25, 0), center + Vector2(25, 0),
			blade + Vector2(52, -163), blade + Vector2(-52, -163)]), Color(RED, descent * 0.20))
		for index in range(10):
			var offset := Vector2(float(index * 15 - 68), -float((index * 17) % 80))
			surface.draw_line(blade + offset, blade + offset + Vector2(0, -35 - descent * 42),
				Color(GOLD if index % 3 == 0 else RED, 0.48), 2.0)
	else:
		seal(surface, center, 43.0, RED, 0.0, 0.58)
	_judgment_blade(surface, blade, 0.76 if left > 0.0 else 0.38, descent if left > 0.0 else 0.0)


static func _judgment_blade(surface: CanvasItem, blade: Vector2, alpha: float, fall: float) -> void:
	var size := _height(ROYAL_BLADE, 171.0)
	var core := blade - Vector2(0, size.y * 0.46)
	for index in range(3, 0, -1):
		var ghost := core - Vector2(3.0 * index, 5.0 * index + fall * 16.0 * index)
		_layer(surface, ROYAL_BLADE, ghost, size * (1.0 + index * 0.04), Color(RED, alpha * fall * 0.29 / index))
	_layer(surface, ROYAL_BLADE, core, size, Color(1, 0.97, 0.92, alpha))
	var crest := core - Vector2(0, size.y * 0.22)
	_layer(surface, ROYAL_ORB, crest, Vector2(20, 20), Color(GOLD, alpha * 0.62), fall * 4.0)


static func _spirit(surface: CanvasItem, art: Texture2D, center: Vector2, tint: Color, age: float, alpha: float) -> void:
	var size := _height(art, 73.0)
	var ground := center + Vector2(0, size.y * 0.45)
	_layer(surface, ROYAL_SEAL, ground, Vector2(76, 29), Color(tint.lerp(Color.WHITE, 0.45), alpha * 0.49), sin(age) * 0.08)
	for index in range(3, 0, -1):
		var offset := Vector2(sin(age * 2.6 + index) * (4 + index), float(index) * 4.0)
		_layer(surface, art, center + offset, size * (1.0 + index * 0.04), Color(tint, alpha * 0.28 / index))
	_layer(surface, art, center, size, Color(1.0, 0.97, 1.0, alpha * 0.86))
	for index in range(9):
		var orbit := fposmod(age * 1.7 + index * 0.17, 1.0)
		var wave := sin(orbit * TAU + index)
		var point := ground + Vector2(wave * (21.0 + (index % 3) * 4.0), -orbit * 68.0)
		diamond(surface, point, 1.0 + float(index % 3) * 0.46, Color(tint.lerp(PEARL, 0.50), alpha * sin(orbit * PI) * 0.86))


static func _height(art: Texture2D, height: float) -> Vector2:
	return Vector2(height * art.get_width() / art.get_height(), height)


static func weapon(surface: CanvasItem, fighter, body: Transform2D) -> void:
	var power: Power = fighter.fantasy
	var facing: Vector2 = fighter.facing
	var angle := WeaponPose.carry_angle(facing, sin(fighter.pose_time * 11.0) if fighter.walking else 0.0)
	var reach := 0.0
	if power.attack_left > 0.0:
		var phase := clampf(1.0 - power.attack_left / (0.28 if power.stance else 0.24), 0.0, 1.0)
		var style := posmod(power.combo - 1, 3)
		if style == Power.Cue.THRUST:
			angle = lerp_angle(facing.angle(), angle, smoothstep(0.64, 1.0, phase))
			reach = sin(phase * PI) * 8.0
		else:
			var turn := 1.0 if style == Power.Cue.SLASH else -1.0
			angle = WeaponPose.swing_angle(facing, phase, -1.08 * turn, 1.06 * turn)
			reach = sin(phase * PI) * 4.0
	var hand := WeaponPose.hand(body, facing, 1, reach)
	WeaponPose.forearm(surface, body, facing, hand, Color("#713d45"))
	var size := _height(ROYAL_BLADE, 42.0 if power.stance else 31.0)
	surface.draw_set_transform(hand, angle - PI * 0.5)
	surface.draw_texture_rect(ROYAL_BLADE, Rect2(-size * Vector2(0.5, 0.135), size), false)
	surface.draw_set_transform(Vector2.ZERO)
	WeaponPose.fist(surface, hand, Color("#dfac91"))


static func _layer(surface: CanvasItem, art: Texture2D, at: Vector2, size: Vector2, tint: Color, angle := 0.0) -> void:
	surface.draw_set_transform(at.round(), angle)
	surface.draw_texture_rect(art, Rect2(-size * 0.5, size), false, tint)
	surface.draw_set_transform(Vector2.ZERO)


static func diamond(surface: CanvasItem, at: Vector2, size: float, color: Color) -> void:
	var point := at.round()
	surface.draw_colored_polygon(PackedVector2Array([point + Vector2(0, -size), point + Vector2(size, 0),
		point + Vector2(0, size), point + Vector2(-size, 0)]), color)


static func shot(surface: CanvasItem, data) -> void:
	var at: Vector2 = data.position.round() - Vector2(0, 9)
	var heading: Vector2 = data.direction
	var side := heading.orthogonal()
	var width := Power.wave_half_width(data.charge) if data.wave else 6.0
	var tail := at - heading * (42.0 if data.wave else 28.0)
	surface.draw_colored_polygon(PackedVector2Array([tail, at + side * width, at + heading * 11.0, at - side * width]),
		Color(WINE, 0.78))
	if data.wave:
		var size := Vector2(Power.WAVE_DEPTH * 1.2 + 44.0 + sqrt(data.charge) * 6.0, width * 2.12)
		_layer(surface, ROYAL_SLASH, at - heading * 24.0, size * Vector2(1.1, 0.93), Color(RED, 0.33), heading.angle())
		_layer(surface, ROYAL_SLASH, at - heading * 9.0, size, Color(1, 0.93, 0.89, 0.94), heading.angle())
	else:
		surface.draw_circle(at, 9.0, Color(RED, 0.30))
		var hue := Color("#fff0a8") if data.ally_target != null else Color("#fa7372")
		_layer(surface, ROYAL_ORB, at - heading * 8.0, Vector2(20, 20), Color(hue, 0.39), -data.age * 7.0)
		_layer(surface, ROYAL_ORB, at, Vector2(26, 26), hue, data.age * 5.0)
		if data.ally_target != null:
			surface.draw_arc(at, 10.0, data.age * 8.0, data.age * 8.0 + PI * 1.35, 18, GOLD, 1.3)
	for index in range(6):
		var p := at.lerp(tail, fposmod(index * 0.17 + data.age * 4.0, 1.0))
		diamond(surface, p + side * float((index % 3 - 1) * 5), 1.4, Color(GOLD, 0.79))


static func cue(surface: CanvasItem, data: Dictionary) -> void:
	var at: Vector2 = data.at
	var heading: Vector2 = data.heading
	var alpha := clampf(data.left / data.length, 0, 1)
	var step := 1.0 - alpha
	match int(data.kind):
		Power.Cue.SLASH, Power.Cue.THRUST, Power.Cue.CROSS:
			_slash(surface, at - Vector2(0, 9), heading, data.kind, data.size, step, alpha)
		Power.Cue.BLINK:
			surface.draw_line(at, data.end, Color(WINE, alpha * 0.42), 12.0)
			surface.draw_line(at, data.end, Color(GOLD, alpha * 0.72), 2.0)
			seal(surface, data.end, lerpf(14.0, 41.0, step), RED, step * 5.0, alpha)
			seal(surface, at, lerpf(14.0, 38.0, step), RED, -step * 5.0, alpha)
		Power.Cue.WARD, Power.Cue.GRACE, Power.Cue.HEAL, Power.Cue.JUDGMENT, Power.Cue.IMPACT:
			var tint := RED
			if data.kind in [Power.Cue.HEAL, Power.Cue.GRACE]:
				tint = GOLD
			elif data.kind == Power.Cue.WARD:
				tint = VIOLET
			seal(surface, at, lerpf(8.0, data.size, step), tint, step * 4.0, alpha)
			for index in range(14):
				var ray := Vector2.from_angle(index * 2.39996)
				var point: Vector2 = at + ray * (6.0 + data.size * step * (0.7 + (index % 3) * 0.25))
				surface.draw_line(point.round(), (point + ray * float(3 + index % 5)).round(),
					Color(tint.lerp(PEARL, 0.35), alpha), 2.0)


static func _slash(surface: CanvasItem, at: Vector2, heading: Vector2, kind: int, reach: float, age: float, alpha: float) -> void:
	var angle := heading.angle()
	var width := reach * (0.54 if kind == Power.Cue.THRUST else 0.94)
	_layer(surface, ROYAL_SLASH, at + heading * reach * 0.49, Vector2(reach * 1.32, width),
		Color(PEARL, alpha * 0.81), angle + (0.0 if kind == Power.Cue.THRUST else lerpf(-0.45, 0.31, age)))
	if kind == Power.Cue.THRUST:
		var point := at + heading * reach * (0.6 + age * 0.4)
		surface.draw_line(at, point, Color(RED, alpha), 7.0)
		surface.draw_line(at, point, Color(PEARL, alpha), 2.0)
		diamond(surface, point, 4.0 * alpha, Color(GOLD, alpha))
	else:
		var sweep := lerpf(-1.15, 0.05, age)
		surface.draw_arc(at, reach, angle + sweep, angle + sweep + 1.28, 24, Color(RED, alpha), 5.0)
		surface.draw_arc(at, reach + 2.0, angle + sweep + 0.15, angle + sweep + 1.21, 24, Color(PEARL, alpha), 1.5)
		if kind == Power.Cue.CROSS:
			var mark := at + heading * (reach - 4.0)
			var side := heading.orthogonal() * 15.0
			surface.draw_line(mark - side, mark + side, Color(GOLD, alpha * 0.85), 2.5)
