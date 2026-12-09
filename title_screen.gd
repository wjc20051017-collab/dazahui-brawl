extends Control

const CharacterSelect := preload("res://character_select.gd")
const SELECT_SCENE := preload("res://character_select.tscn")
const Roster := preload("res://character_roster.gd")
const POSTER := preload("res://art/title-poster.png")
const LEADS := [Roster.WKING, Roster.FANTASY, Roster.RX, Roster.WILLOW]
const CAST := [Roster.WANG, Roster.JIANG, Roster.HU, Roster.CAO, Roster.WU, Roster.LX,
	Roster.REAPER, Roster.LN, Roster.CHEN, Roster.LIUJING, Roster.DORM, Roster.SONG, Roster.ATIEN]
const GOLD := Color("#cbb28a")
const FAINT_GOLD := Color("#725b51")


func _ready() -> void:
	$Local.pressed.connect(_open_selection.bind(CharacterSelect.Mode.LOCAL))
	$VersusAI.pressed.connect(_open_selection.bind(CharacterSelect.Mode.VERSUS_CPU))
	$Lan.pressed.connect(func(): get_tree().change_scene_to_file("res://lan_lobby.tscn"))
	var team := get_node("/root/TeamSession")
	$TeamDuo.pressed.connect(team.open_lobby.bind(2))
	$TeamTrio.pressed.connect(team.open_lobby.bind(3))
	$TeamLan.pressed.connect(team.open_lobby.bind(4))
	$Training.pressed.connect(_open_selection.bind(CharacterSelect.Mode.TRAINING))
	$Roster.pressed.connect(_open_selection.bind(CharacterSelect.Mode.ROSTER))
	for button in [$Local, $VersusAI, $Training, $Roster, $Lan, $TeamDuo, $TeamTrio, $TeamLan]:
		button.add_theme_stylebox_override("normal", _button_style(Color("#1a1c2b", 0.86), Color("#4a3f49", 0.88)))
		button.add_theme_stylebox_override("hover", _button_style(Color("#402634"), FAINT_GOLD))
		button.add_theme_stylebox_override("pressed", _button_style(Color("#583043"), GOLD))
		button.add_theme_stylebox_override("focus", _button_style(Color.TRANSPARENT, GOLD))
		button.add_theme_color_override("font_color", Color("#e9dcc8"))
		button.add_theme_color_override("font_focus_color", Color("#fff1d5"))
	$Local.grab_focus()


func _open_selection(mode: CharacterSelect.Mode) -> void:
	var selector := SELECT_SCENE.instantiate() as CharacterSelect
	selector.mode = mode
	get_tree().change_scene_to_node(selector)


func _draw() -> void:
	draw_texture_rect(POSTER, Rect2(0, 0, 640, 360), false, Color("#c8bfd2"))
	draw_rect(Rect2(0, 0, 225, 360), Color("#080c18", 0.88))
	for x in range(225, 275, 2):
		draw_rect(Rect2(x, 0, 2, 360), Color("#080c18", 0.88 * (1.0 - (x - 225.0) / 50.0)))
	draw_rect(Rect2(20, 17, 112, 1), Color(GOLD, 0.58))
	draw_rect(Rect2(20, 74, 188, 1), Color(GOLD, 0.28))
	draw_rect(Rect2(20, 225, 188, 1), Color(GOLD, 0.34))
	_draw_featured()
	for index in range(CAST.size()):
		var x := 245 + (index % 7) * 54
		var y := 257 + floori(index / 7.0) * 43
		var character := Roster.entry(CAST[index])
		var art: Texture2D = character.portrait
		var tile := Rect2(x, y, 51, 39)
		draw_rect(tile, Color("#251c2b"))
		_crop(art, tile, Vector2(0.50, 0.24), Color("#d4c7d0"))
		draw_rect(tile, Color(GOLD, 0.26), false, 1.0)
		draw_rect(Rect2(x, y + 38, 17, 1), Color(character.accent, 0.68))
	draw_rect(Rect2(245, 241, 380, 1), Color(GOLD, 0.45))
	draw_rect(Rect2(245, 350, 380, 1), Color(GOLD, 0.19))


func _draw_featured() -> void:
	var windows := [Rect2(245, 66, 82, 162), Rect2(331, 22, 106, 206),
		Rect2(441, 36, 101, 192), Rect2(546, 66, 78, 162)]
	var focus := [Vector2(0.50, 0.34), Vector2(0.51, 0.37), Vector2(0.50, 0.35), Vector2(0.49, 0.33)]
	for index in range(windows.size()):
		var character := Roster.entry(LEADS[index])
		var rect: Rect2 = windows[index]
		var art: Texture2D = character.armor_portrait if character.id == Roster.RX else character.portrait
		draw_rect(rect, Color("#211524", 0.62))
		_crop(art, rect, focus[index], Color.WHITE if index in [1, 2] else Color("#e0d2d3"))
		for y in range(44):
			draw_rect(Rect2(rect.position.x, rect.end.y - 44 + y, rect.size.x, 1), Color("#100e1b", y / 55.0))
		draw_rect(rect, Color(GOLD, 0.45), false, 1.0)
		draw_rect(Rect2(rect.position.x + 1, rect.position.y, rect.size.x * 0.32, 1), Color(character.accent, 0.90))


func _crop(art: Texture2D, destination: Rect2, focus: Vector2, tint: Color) -> void:
	var image_size := art.get_size()
	var factor := maxf(destination.size.x / image_size.x, destination.size.y / image_size.y)
	var source_size := destination.size / factor
	var start := (image_size * focus - source_size * 0.5).clamp(Vector2.ZERO, (image_size - source_size).max(Vector2.ZERO))
	draw_texture_rect_region(art, destination, Rect2(start, source_size), tint)


func _button_style(fill: Color, border: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(1)
	style.content_margin_left = 11
	style.content_margin_right = 11
	return style
