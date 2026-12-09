extends Node2D

const FRAME := preload("res://art/meter-frame.png")
const FILL := preload("res://art/meter-fill.png")
const TRAIL_DELAY := 0.16
const TRAIL_SPEED := 86.0
const WIDTH := 248

var actual_bar: TextureProgressBar
var trail_bar: TextureProgressBar
var _team_label: String
var _tint: Color
var _portrait: Texture2D
var _portrait_region := Rect2(0, 0, 16, 28)
var _font: Font
var _right_side: bool
var _frame_x: int
var _hold_left := 0.0
var points_mode := false
var _point_value := ""


func setup(team_label: String, tint: Color, portrait: Texture2D, font: Font,
		right_side: bool, portrait_region := Rect2(0, 0, 16, 28)) -> void:
	_team_label = team_label
	_tint = tint
	_portrait = portrait
	_portrait_region = portrait_region
	_font = font
	_right_side = right_side
	_frame_x = 6 if right_side else 40
	trail_bar = _make_bar("DamageTrail", Color("#ffc78d"))
	actual_bar = _make_bar("HealthFill", tint.lerp(Color.WHITE, 0.16))
	queue_redraw()


func reset(health: int, maximum: int) -> void:
	var value := _percent(health, maximum)
	actual_bar.value = value
	trail_bar.value = value
	_hold_left = 0.0
	_point_value = "%d/%d" % [health, maximum]
	queue_redraw()


func set_team_label(team_label: String) -> void:
	_team_label = team_label
	queue_redraw()


func set_portrait(portrait: Texture2D, region := Rect2()) -> void:
	_portrait = portrait
	if region.has_area():
		_portrait_region = region
	queue_redraw()


func sync(health: int, maximum: int, delta: float) -> void:
	var value := _percent(health, maximum)
	if points_mode:
		var point_value := "%d/%d" % [health, maximum]
		if point_value != _point_value:
			_point_value = point_value
			queue_redraw()
	if not is_equal_approx(value, actual_bar.value):
		if value < actual_bar.value:
			_hold_left = TRAIL_DELAY
		else:
			trail_bar.value = value
			_hold_left = 0.0
		actual_bar.value = value
		queue_redraw()
	if _hold_left > 0.0:
		_hold_left = maxf(_hold_left - delta, 0.0)
	elif trail_bar.value > value:
		trail_bar.value = move_toward(trail_bar.value, value, TRAIL_SPEED * delta)


func _make_bar(node_name: String, tint: Color) -> TextureProgressBar:
	var bar := TextureProgressBar.new()
	bar.name = node_name
	bar.texture_progress = FILL
	bar.position = Vector2(_frame_x + 4, 23)
	bar.max_value = 100.0
	bar.step = 0.0
	bar.value = 100.0
	bar.fill_mode = (TextureProgressBar.FILL_LEFT_TO_RIGHT if _right_side
		else TextureProgressBar.FILL_RIGHT_TO_LEFT)
	bar.tint_progress = tint
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bar)
	return bar


func _percent(health: int, maximum: int) -> float:
	return clampf(100.0 * health / maxi(maximum, 1), 0.0, 100.0)


func _draw() -> void:
	if actual_bar == null:
		return
	var deck := Rect2(0, 0, WIDTH, 46)
	draw_rect(deck, Color("#111b2c"))
	draw_rect(deck, Color("#3d526b"), false)
	var portrait_x := WIDTH - 34 if _right_side else 4
	var portrait_frame := Rect2(portrait_x, 5, 30, 36)
	draw_rect(portrait_frame, _tint.darkened(0.82))
	draw_rect(portrait_frame, _tint.darkened(0.42), false)
	var source_aspect := _portrait_region.size.x / _portrait_region.size.y
	var icon_size := Vector2(35.0 * source_aspect, 35.0)
	draw_texture_rect_region(_portrait, Rect2(Vector2(portrait_x + 15, 5) -
		Vector2(icon_size.x * 0.5, 0), icon_size), _portrait_region)
	draw_texture(FRAME, Vector2(_frame_x, 17))
	var label_alignment := HORIZONTAL_ALIGNMENT_RIGHT if _right_side else HORIZONTAL_ALIGNMENT_LEFT
	var value_alignment := HORIZONTAL_ALIGNMENT_LEFT if _right_side else HORIZONTAL_ALIGNMENT_RIGHT
	draw_string(_font, Vector2(_frame_x + 5, 15), _team_label, label_alignment, 192, 13, _tint)
	var value := _point_value if points_mode else "%d%%" % roundi(actual_bar.value)
	draw_string(_font, Vector2(_frame_x + 5, 15), value,
		value_alignment, 192, 13, Color("#f3f7fd"))
