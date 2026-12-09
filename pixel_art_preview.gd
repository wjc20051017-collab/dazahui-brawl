extends Control

const PADDING := Vector2(2, 2)
const MAX_ZOOM := 6

var texture: Texture2D
var zoom := 1
var _minimum_zoom := 1
var _fit_to_panel := false
var _center := Vector2.ZERO
var _source := Rect2()
var _destination := Rect2()


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	resized.connect(_refresh_frame)


func set_art(art: Texture2D, initial_zoom: int, minimum_zoom: int, upper_body: bool, fit_to_panel := false) -> void:
	texture = art
	zoom = initial_zoom
	_minimum_zoom = minimum_zoom
	_fit_to_panel = fit_to_panel
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR if _fit_to_panel else CanvasItem.TEXTURE_FILTER_NEAREST
	var native_size := texture.get_size()
	_center = native_size * Vector2(0.5, 0.22 if upper_body else 0.5)
	_refresh_frame()


func _gui_input(event: InputEvent) -> void:
	if not (event is InputEventMouseButton and event.pressed and texture != null):
		return
	var mouse := event as InputEventMouseButton
	if mouse.button_index not in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
		return
	accept_event()
	var step := 1 if mouse.button_index == MOUSE_BUTTON_WHEEL_UP else -1
	var next_zoom := clampi(zoom + step, _minimum_zoom, MAX_ZOOM)
	if next_zoom == zoom:
		return
	var point := (mouse.position - _destination.position).clamp(Vector2.ZERO, _destination.size)
	var pinned := _source.position + point / _draw_scale()
	zoom = next_zoom
	var crop := _crop_size()
	var destination := _draw_bounds(crop)
	_center = pinned - (mouse.position - destination.position) / _draw_scale() + crop * 0.5
	_refresh_frame()


func _crop_size() -> Vector2:
	var available := (size - PADDING * 2.0).max(Vector2.ONE)
	return (available / _draw_scale()).floor().max(Vector2.ONE).min(texture.get_size())


func _draw_bounds(crop: Vector2) -> Rect2:
	var drawn := crop * _draw_scale()
	return Rect2(((size - drawn) * 0.5).floor(), drawn)


func _draw_scale() -> float:
	if not _fit_to_panel:
		return float(zoom)
	var fit := (size - PADDING * 2.0).max(Vector2.ONE) / texture.get_size()
	return minf(fit.x, fit.y) * zoom


func _refresh_frame() -> void:
	if texture != null:
		var crop := _crop_size()
		var origin := (_center - crop * 0.5).round()
		_source = Rect2(origin.clamp(Vector2.ZERO, texture.get_size() - crop), crop)
		_destination = _draw_bounds(crop)
	queue_redraw()


func _draw() -> void:
	if texture != null:
		draw_texture_rect_region(texture, _destination, _source)
