extends RefCounted

const Combat := preload("res://atien_combat.gd")
const MOUSE := preload("res://art/atien-mouse.png")
const SLIME := preload("res://art/atien-slime.png")
const SAPLING := preload("res://art/atien-sapling.png")
const STONE := preload("res://art/atien-stone.png")
const FIRE := preload("res://art/atien-fire.png")
const ICE := preload("res://art/atien-ice.png")
const DRAGON := preload("res://art/atien-dragon.png")
const FLAME := preload("res://art/atien-flame.png")
const FROST := preload("res://art/atien-frost.png")
const BLOOM := preload("res://art/atien-bloom.png")
const FORMS := [MOUSE, SLIME, SLIME, SLIME, SAPLING, STONE, FIRE, ICE, DRAGON]
const HEIGHTS := [13.0, 15.0, 15.0, 15.0, 41.0, 65.0, 62.0, 54.0, 57.0]
const TINT := [Color("#e8d6c1"), Color("#ff756a"), Color("#75c8ff"), Color("#90ee76"), Color("#bcf78c"),
	Color("#ebcca0"), Color("#ffa654"), Color("#9ee8ff"), Color("#ffd68d")]


static func _stamp(canvas: CanvasItem, texture: Texture2D, at: Vector2, size: Vector2, tint: Color,
		angle := 0.0, flip := false) -> void:
	canvas.draw_set_transform(at.round(), angle, Vector2(-1.0 if flip else 1.0, 1.0))
	canvas.draw_texture_rect(texture, Rect2(-size * 0.5, size), false, tint)
	canvas.draw_set_transform(Vector2.ZERO)


static func _sprite(canvas: CanvasItem, texture: Texture2D, foot: Vector2, height: float,
		tint: Color, flip: bool, stretch := Vector2.ONE, tilt := 0.0, stride := 0.0) -> void:
	var size := (Vector2(height * texture.get_width() / float(texture.get_height()), height) * stretch).round()
	canvas.draw_set_transform(foot.round(), tilt, Vector2(-1.0 if flip else 1.0, 1.0))
	if absf(stride) < 0.25:
		canvas.draw_texture_rect(texture, Rect2(Vector2(-size.x * 0.5, -size.y), size), false, tint)
	else:
		var art := Vector2(texture.get_size())
		var x := floorf(art.x * 0.5)
		var split := floorf(art.y * 0.78)
		var top := roundf(size.y * split / art.y)
		for leg in range(2):
			var left := x * leg
			var offset := stride * (1.0 if leg == 0 else -1.0)
			var width := x if leg == 0 else art.x - x
			var x_pos := snappedf(-size.x * 0.5 + left * size.x / art.x + offset, 1.0)
			var dest := Rect2(x_pos, -size.y + top - maxf(0.0, offset * 0.55), width * size.x / art.x, size.y - top)
			canvas.draw_texture_rect_region(texture, dest, Rect2(left, split, width, art.y - split), tint)
		canvas.draw_texture_rect_region(texture, Rect2(-size.x * 0.5, -size.y, size.x, top),
			Rect2(0, 0, art.x, split), tint)
	canvas.draw_set_transform(Vector2.ZERO)


static func _shadow(canvas: CanvasItem, at: Vector2, radius: float) -> void:
	canvas.draw_set_transform(at.round() + Vector2(0, 4), 0.0, Vector2(1.0, 0.31))
	canvas.draw_circle(Vector2.ZERO, radius, Color("#09121d", 0.55))
	canvas.draw_set_transform(Vector2.ZERO)


static func _ellipse(canvas: CanvasItem, at: Vector2, radius: float, depth: float, tint: Color, width := 1.0) -> void:
	canvas.draw_set_transform(at.round(), 0.0, Vector2(1.0, depth))
	canvas.draw_arc(Vector2.ZERO, radius, 0.0, TAU, 42, tint, width)
	canvas.draw_set_transform(Vector2.ZERO)


static func mount(canvas: CanvasItem, rider, at: Vector2) -> void:
	var tick: float = rider.pose_time
	_shadow(canvas, at, 28.0)
	_ellipse(canvas, at, 29.0, 0.38, Color("#f8a452", 0.48 + sin(tick * 5.0) * 0.14))
	_stamp(canvas, FLAME, at + Vector2(0, -7), Vector2(63, 20), Color("#ff9962", 0.30))
	var flip: bool = rider.facing.x < 0.0
	var step := sin(tick * 11.0) if rider.walking else 0.0
	var firing: bool = rider.atien.attack_left > 0.55
	var lift := absf(step) * 2.0
	_sprite(canvas, DRAGON, at + Vector2(0, 5 - lift), 62.0, Color.WHITE, flip,
		Vector2(1.05, 0.93) if firing else Vector2.ONE, 0.12 * signf(rider.facing.x) if firing else 0.02 * step, step * 3.0)


static func unit(canvas: CanvasItem, actor) -> void:
	var state: Combat.Unit = actor.atien_unit
	var kind: int = state.kind
	var center: Vector2 = actor.position.round()
	var tick: float = actor.pose_time
	var height: float = HEIGHTS[kind]
	var flip: bool = actor.facing.x < 0.0
	var tint := Color.WHITE
	if kind >= Combat.Kind.RED and kind <= Combat.Kind.GREEN:
		tint = TINT[kind]
	var beat := sin(tick * (14.0 if kind == Combat.Kind.MOUSE else 8.0)) if actor.walking else 0.0
	var foot := center + Vector2(0, 5)
	var stretch := Vector2.ONE
	var tilt := 0.0
	var stride := 0.0
	var action := sin(state.progress() * PI)
	var face := -1.0 if flip else 1.0
	var giant := kind >= Combat.Kind.STONE and kind <= Combat.Kind.ICE
	match kind:
		Combat.Kind.MOUSE:
			foot.y -= absf(beat) * 2.0
			stretch = Vector2(1.0 + 0.10 * absf(beat), 1.0 - 0.08 * absf(beat))
			stride = beat * 1.5
			if state.motion == Combat.Motion.LUNGE:
				foot += actor.facing * action * 9.0 - Vector2(0, action * 3.0)
				stretch = Vector2(1.0 + action * 0.23, 1.0 - action * 0.19)
		Combat.Kind.RED, Combat.Kind.BLUE, Combat.Kind.GREEN:
			var bounce := pow(absf(sin(tick * (7.0 if actor.walking else 3.0))), 1.6)
			foot.y -= bounce * (6.0 if actor.walking else 1.5)
			stretch = Vector2(1.19 - 0.25 * bounce, 0.82 + 0.34 * bounce)
			tilt = beat * 0.11
		Combat.Kind.TREE:
			var opening := smoothstep(0.0, 0.42, tick)
			var bloom := action if state.motion == Combat.Motion.HEAL else 0.0
			stretch = Vector2(0.41 + opening * 0.59 + bloom * 0.12, 0.25 + opening * 0.75 + bloom * 0.08)
			tilt = sin(tick * 2.8) * 0.045
		Combat.Kind.DRAGON:
			foot.y -= absf(beat) * 2.0
			stride = beat * 4.0
			match state.motion:
				Combat.Motion.CLAW:
					foot += actor.facing * action * 11.0 - Vector2(0, action * 6.0)
					tilt = -face * action * 0.17
				Combat.Motion.BITE:
					foot += actor.facing * action * 16.0
					stretch = Vector2(1.0 + 0.17 * action, 1.0 - 0.17 * action)
				Combat.Motion.SCRATCH:
					foot += actor.facing * action * 7.0
					tilt = face * action * 0.17
				Combat.Motion.LAND:
					stretch = Vector2(1.0 + action * 0.26, 1.0 - action * 0.21)
	if giant:
		if actor.walking:
			foot.y -= absf(beat) * 2.5
			stride = beat * (3.0 if kind == Combat.Kind.STONE else 4.0)
			tilt = beat * 0.035
		match kind:
			Combat.Kind.STONE:
				var gather := clampf(state.windup / 0.24, 0.0, 1.0)
				var punch := smoothstep(0.96, 1.16, state.attack_left)
				foot.x += actor.facing.x * (8.0 * punch - 4.0 * gather)
				stretch = Vector2(1.06 + 0.09 * gather + 0.05 * punch, 1.0 - 0.15 * gather + 0.06 * punch)
				if state.motion == Combat.Motion.PUNCH:
					tilt = face * action * 0.15
			Combat.Kind.FIRE:
				var flow := clampf(state.breath / 52.0, 0.0, 1.0)
				foot.x += actor.facing.x * flow * 3.0
				stretch = Vector2(1.0 + 0.09 * flow, 1.0 - 0.07 * flow)
				tilt += face * action * 0.065 if state.motion == Combat.Motion.BREATH else 0.0
			Combat.Kind.ICE:
				stretch = Vector2(1.05, 1.0)
	_shadow(canvas, center, height * (0.34 if giant else 0.40))
	if kind == Combat.Kind.FIRE:
		_stamp(canvas, FLAME, center + Vector2(0, 3), Vector2(48, 12), Color("#ff9347", 0.29))
	if kind == Combat.Kind.ICE:
		_stamp(canvas, FROST, center + Vector2(0, 2), Vector2(45, 16), Color("#d3faff", 0.29))
	if actor.frozen_left > 0.0:
		tint = tint.lerp(Color("#b6eaff"), 0.68)
	if actor.hit_flash > 0.0:
		tint = tint.lerp(Color("#fff0cd"), 0.65)
		var recoil := clampf(actor.hit_flash * 7.0, 0.0, 0.9)
		tilt -= face * recoil * (0.05 if kind == Combat.Kind.TREE else 0.13)
		stretch *= Vector2(1.0 + recoil * 0.08, 1.0 - recoil * 0.11)
	_sprite(canvas, FORMS[kind], foot, height, tint, flip, stretch, tilt, stride)
	if kind > Combat.Kind.GREEN and not giant:
		var at := center + Vector2(-10, -height - 2)
		canvas.draw_rect(Rect2(at, Vector2(20, 3)), Color("#101920", 0.87))
		canvas.draw_rect(Rect2(at + Vector2.ONE, Vector2(roundf(18.0 * actor.health / actor.max_health), 1)), actor.color)


static func under(canvas: CanvasItem, combat, combatants: Array, bounds: Rect2) -> void:
	for field in combat.fields:
		var radius := Combat.ICE_RADIUS if field.ice else Combat.BURN_RADIUS
		var fade := clampf(field.duration * 1.8, 0.0, 1.0)
		var color := Color("#9ce9ff") if field.ice else Color("#ff9d58")
		_ellipse(canvas, field.at, radius, 1.0, Color(color, 0.33 * fade))
		_stamp(canvas, FROST if field.ice else FLAME, field.at, Vector2(radius * 2.0, radius * 1.42),
			Color.WHITE * Color(1, 1, 1, fade * 0.44), field.duration * 0.26)
	for actor in combatants:
		if actor.atien_unit == null or actor.health <= 0:
			continue
		if actor.atien_unit.kind == Combat.Kind.TREE:
			var wind := 0.81 + sin(actor.pose_time * 3.1) * 0.12
			var at: Vector2 = actor.position
			_stamp(canvas, BLOOM, at, Vector2(94, 85), Color("#e1ffb8", wind))
			_ellipse(canvas, at, Combat.TREE_RADIUS, 1.0, Color("#b5f7a2", 0.36))
		elif actor.atien_unit.aloft > 0.0:
			_skyfire(canvas, actor, bounds)


static func _skyfire(canvas: CanvasItem, dragon, bounds: Rect2) -> void:
	var clock: float = Combat.ENTRANCE - dragon.atien_unit.aloft
	var phase := clampf(minf(clock * 3.0, dragon.atien_unit.aloft * 2.6), 0.0, 1.0)
	canvas.draw_rect(bounds, Color("#b12c1c", phase * 0.13))
	for row in range(4):
		for col in range(7):
			var index := row * 7 + col
			var uv := Vector2((col + 0.32 + 0.16 * cos(index * 7.1)) / 7.0,
				(row + 0.5 + 0.20 * sin(index * 9.2)) / 4.0)
			var at := bounds.position + bounds.size * uv
			var fire := 0.18 + pow(0.5 + sin(clock * 4.2 + index * 2.1) * 0.5, 2) * 0.26
			_stamp(canvas, FLAME, at, Vector2(65, 30), Color("#ffc695", phase * fire), -0.16, index % 2 == 0)
	var owner = dragon.summon_owner
	var flying: Vector2 = owner.position + Vector2(sin(clock * 1.48) * 140.0, cos(clock * 1.48) * 47.0)
	_shadow(canvas, flying, 39.0)
	var wingbeat := sin(clock * 8.0)
	_sprite(canvas, DRAGON, flying - Vector2(0, 49 + wingbeat * 8.0), 73.0,
		Color("#e2a982", 0.72 * phase), cos(clock * 1.48) < 0.0,
		Vector2(1.0 + wingbeat * 0.12, 1.0 - wingbeat * 0.16), 0.08 * cos(clock * 1.48))


static func over(canvas: CanvasItem, combat) -> void:
	for shot in combat.shots:
		var heading: float = shot.velocity.angle()
		for index in range(4, 0, -1):
			var at: Vector2 = shot.at - Vector2(0, 14) - shot.velocity.normalized() * index * 5.0
			_stamp(canvas, FLAME, at, Vector2(23, 10) * (1.0 - index * 0.10),
				Color("#ff9b52", 0.72 - index * 0.13), heading)
		_stamp(canvas, FLAME, shot.at - Vector2(0, 14), Vector2(28, 15), Color("#fff1b5"), heading)
	for poison in combat.poisons:
		var target = poison.target.get_ref()
		if target != null and target.health > 0 and target.liujing_domain == 0:
			var up: float = fmod(1.0 - poison.next_tick, 1.0)
			var at: Vector2 = target.position + Vector2(sin(target.pose_time * 7.0) * 8.0, -10.0 - up * 21.0)
			_stamp(canvas, SLIME, at, Vector2(6, 5), Color("#b6fa62", 0.83 - up * 0.22))
	for cue in combat.cues:
		_draw_cue(canvas, cue)


static func _draw_cue(canvas: CanvasItem, cue: Dictionary) -> void:
	var progress: float = 1.0 - cue.left / cue.length
	var fade := 1.0 - progress
	var at: Vector2 = cue.at
	var radius: float = cue.radius
	var angle: float = cue.direction.angle()
	var width := radius * (0.45 + sqrt(progress) * 0.85)
	match cue.kind:
		Combat.Cue.HEAL, Combat.Cue.SUMMON, Combat.Cue.RECALL:
			var tint: Color = TINT[cue.variant] if cue.variant >= 0 else Color("#ccf99d")
			_ellipse(canvas, at, width, 0.45, Color(tint, fade * 0.85), 1.5)
			_stamp(canvas, BLOOM, at + Vector2(0, -7 - progress * 8.0),
				Vector2(width * 2.1, width * 1.3), Color(tint, fade * 0.60))
			_sparks(canvas, at, width, fade, tint, angle)
		Combat.Cue.BREATH:
			var lift := 34.0 if cue.variant == Combat.Kind.FIRE else 11.0
			var jaw: Vector2 = at - Vector2(0, lift) + cue.direction * 5.0
			var jet: Vector2 = cue.direction * radius + Vector2(0, (lift - 11.0) * 0.50)
			var origin := jaw + jet * 0.49
			angle = jet.angle()
			_stamp(canvas, FLAME, origin, Vector2(radius * 1.10, radius * 0.40), Color("#ffd79d", fade * 0.93),
				angle)
			_stamp(canvas, FLAME, origin - cue.direction * 3.0, Vector2(radius * 0.79, radius * 0.22),
				Color("#fff1c4", fade * fade * 0.77), angle)
		Combat.Cue.SNOW:
			_dispersing_unit(canvas, at, cue.variant, angle, progress)
			_stamp(canvas, FROST, at, Vector2(width * 2.15, width * 1.37), Color("#e7fdff", fade * 0.91), progress * 0.9)
			_ellipse(canvas, at, width, 0.80, Color("#bfecff", fade))
			_sparks(canvas, at, width, fade, Color("#b8f0ff"), angle)
		Combat.Cue.CLAW, Combat.Cue.BITE, Combat.Cue.SCRATCH:
			_slash(canvas, at, radius, angle, progress, cue.kind)
		Combat.Cue.POP, Combat.Cue.BURN, Combat.Cue.LAND, Combat.Cue.STONE_HIT:
			if cue.variant >= Combat.Kind.RED and cue.variant <= Combat.Kind.GREEN:
				_dispersing_unit(canvas, at, cue.variant, angle, progress)
			var color: Color = TINT[cue.variant] if cue.variant >= 0 else Color("#ffcc8f")
			var texture := FROST if cue.variant == Combat.Kind.BLUE else (BLOOM if cue.variant == Combat.Kind.GREEN else FLAME)
			_stamp(canvas, texture, at + Vector2(0, -width * 0.19), Vector2(width * 2.1, width * 1.06),
				Color(color, fade * 0.89), angle * 0.22)
			_ellipse(canvas, at, width, 0.52, Color(color, fade * 0.88), 2.0)
			_sparks(canvas, at, width, fade, color, angle)


static func _dispersing_unit(canvas: CanvasItem, at: Vector2, kind: int, angle: float, progress: float) -> void:
	var dissolve := clampf(progress * 2.8, 0.0, 1.0)
	if dissolve < 1.0:
		_sprite(canvas, FORMS[kind], at + Vector2(0, 5.0 - 5.0 * dissolve), HEIGHTS[kind],
			Color(TINT[kind], 1.0 - dissolve), cos(angle) < 0.0,
			Vector2(1.0 + dissolve * 0.54, 1.0 - dissolve * 0.75), angle * 0.06)


static func _slash(canvas: CanvasItem, at: Vector2, radius: float, angle: float, progress: float, kind: int) -> void:
	var center := at - Vector2(0, 13)
	var hue := Color("#ffe6ac") if kind != Combat.Cue.BITE else Color("#ffad71")
	var count := 3 if kind == Combat.Cue.CLAW else 2
	for index in range(count):
		var tilt := angle + (index - 1) * 0.26
		if kind == Combat.Cue.BITE:
			tilt = angle + float(index) * PI
		var shift := Vector2.from_angle(angle + PI * 0.5) * (index - 1) * 6.0
		_stamp(canvas, FLAME, center + shift, Vector2((0.50 + progress * 0.65) * radius, radius * 0.21),
			Color(hue, 1.0 - progress), tilt)
	_sparks(canvas, center, radius * progress, 1.0 - progress, hue, angle)


static func _sparks(canvas: CanvasItem, at: Vector2, radius: float, fade: float, tint: Color, angle: float) -> void:
	for index in range(11):
		var heading := Vector2.from_angle(index * TAU / 11.0 + angle)
		var spark := at + heading * radius * (0.62 + (index % 4) * 0.11)
		spark.y -= radius * 0.27
		canvas.draw_line(spark.round(), (spark + heading * (2.0 + (index % 3))).round(), Color(tint, fade * 0.88), 1.0)
