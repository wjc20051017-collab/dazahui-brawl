extends Control

enum Mode { ROSTER, LOCAL, TRAINING, ONLINE, VERSUS_CPU, TEAM_ONLINE }

const CharacterRoster := preload("res://character_roster.gd")
const CharacterGuide := preload("res://character_guide.gd")
const PixelArtPreview := preload("res://pixel_art_preview.gd")
const CpuPilot := preload("res://cpu_pilot.gd")
const Lan := preload("res://lan_session.gd")
const Team := preload("res://team_session.gd")
const TITLE_SCENE := "res://title_screen.tscn"
const LOCAL_SCENE := "res://main.tscn"
const TRAINING_SCENE := "res://training.tscn"
const BLUE_KEYS := ["J", "U", "I", "O"]
const ORANGE_KEYS := ["小键盘 0", "小键盘 1", "小键盘 2", "小键盘 3"]
const ROW_HEIGHT := 48

var mode := Mode.ROSTER
var _orange_step := false
var _blue_pick := CharacterRoster.LN
var _orange_pick := CharacterRoster.LX
var _active_index := 0
var _alternate_preview := false
var _willow_preview := 0
var _preview_orange_keys := false
var _online_locked := false
var _cards: Array[Button] = []
var _catalog: Array = []
var _skill_rows: Array[Panel] = []

@onready var _heading: Label = $Heading
@onready var lan_session := get_node("/root/LanSession") as Lan
@onready var team_session := get_node_or_null("/root/TeamSession") as Team
@onready var _locked_pick: Label = $LockedPick
@onready var _cards_row: HBoxContainer = $CardList/Cards
@onready var _preview: PixelArtPreview = $Preview
@onready var _body_preview: PixelArtPreview = $BodyPreview
@onready var _preview_name: Label = $PreviewName
@onready var _preview_name_font := _preview_name.get_theme_font_size("font_size")
@onready var _confirm_button: Button = $Confirm
@onready var _form_button: Button = $Form
@onready var _key_side_button: Button = $KeySide
@onready var _cpu_difficulty: OptionButton = $CpuDifficulty


func _ready() -> void:
	_catalog = CharacterRoster.playable(mode != Mode.ONLINE and mode != Mode.TEAM_ONLINE)
	$Back.pressed.connect(_back)
	_confirm_button.pressed.connect(_confirm)
	_form_button.pressed.connect(_toggle_form)
	_key_side_button.pressed.connect(_toggle_key_side)
	for difficulty in CpuPilot.LEVELS:
		_cpu_difficulty.add_item("难度 · " + difficulty.name)
	_cpu_difficulty.select(0)
	for index in range(4):
		_add_skill_row(index)
	for index in range(_catalog.size()):
		_add_card(index)
	for index in range(_cards.size()):
		var previous := posmod(index - 1, _cards.size())
		var next := (index + 1) % _cards.size()
		_cards[index].focus_neighbor_left = _cards[index].get_path_to(_cards[previous])
		_cards[index].focus_neighbor_right = _cards[index].get_path_to(_cards[next])
	_show_step(_blue_pick)
	if mode == Mode.TEAM_ONLINE:
		team_session.status_changed.connect(_show_team_picks)
		team_session.pick_denied.connect(_retry_team_pick)
		_show_team_picks()


func _add_card(index: int) -> void:
	var character: Dictionary = _catalog[index]
	const WIDTH := 48.0
	var card := Button.new()
	card.name = character.id
	card.custom_minimum_size = Vector2(WIDTH, 60)
	card.toggle_mode = true
	card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	card.tooltip_text = character.name
	card.accessibility_name = character.name
	var base_style := theme.get_stylebox(&"normal", &"Button") as StyleBoxFlat
	var hover_style := base_style.duplicate() as StyleBoxFlat
	hover_style.bg_color = Color("#182839")
	hover_style.border_color = Color("#53718a")
	var selected_style := base_style.duplicate() as StyleBoxFlat
	selected_style.bg_color = character.accent.darkened(0.76)
	selected_style.border_color = character.accent
	card.add_theme_stylebox_override("hover", hover_style)
	card.add_theme_stylebox_override("pressed", selected_style)
	card.add_theme_stylebox_override("hover_pressed", selected_style)
	card.pressed.connect(_select.bind(index))
	card.focus_entered.connect(_select.bind(index))
	_cards_row.add_child(card)
	_cards.append(card)

	var sprite := TextureRect.new()
	sprite.texture = CharacterRoster.icon(character)
	sprite.position = Vector2(10, 2)
	sprite.size = Vector2(28, 37)
	sprite.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	sprite.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	sprite.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(sprite)

	var label := Label.new()
	label.text = character.get("short_name", character.name)
	label.position = Vector2(3, 38)
	label.size = Vector2(WIDTH - 6, 20)
	label.add_theme_font_size_override("font_size", 11)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_color_override("font_color", character.accent)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(label)


func _add_skill_row(index: int) -> void:
	var row := Panel.new()
	row.name = "Move%d" % index
	row.position = Vector2(0, index * ROW_HEIGHT)
	row.size = Vector2(348, ROW_HEIGHT)
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#142133") if index % 2 == 0 else Color("#111d2e")
	style.border_width_bottom = 1
	style.border_color = Color("#2b4058")
	row.add_theme_stylebox_override("panel", style)
	$SkillRows.add_child(row)
	_skill_rows.append(row)
	_skill_label(row, "Key", Rect2(9, 1, 60, 17), 11)
	_skill_label(row, "MoveName", Rect2(78, 0, 145, 18), 13)
	var value := _skill_label(row, "Value", Rect2(235, 1, 102, 17), 11)
	value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	var description := _skill_label(row, "Description", Rect2(9, 17, 328, 31), 11)
	description.add_theme_color_override("font_color", Color("#c6d1e0"))
	description.add_theme_constant_override("line_spacing", 0)
	description.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART


func _skill_label(row: Panel, node_name: String, area: Rect2, font_size: int) -> Label:
	var label := Label.new()
	label.name = node_name
	label.position = area.position
	label.size = area.size
	label.add_theme_font_size_override("font_size", font_size)
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(label)
	return label


func _show_step(preferred_id: StringName) -> void:
	_confirm_button.visible = mode != Mode.ROSTER
	_key_side_button.visible = mode == Mode.ROSTER
	_cpu_difficulty.visible = mode == Mode.VERSUS_CPU
	_locked_pick.visible = mode == Mode.LOCAL and _orange_step
	match mode:
		Mode.ROSTER:
			_heading.text = "角色"
		Mode.TRAINING:
			_heading.text = "训练营选角"
			_confirm_button.text = "进入训练"
		Mode.VERSUS_CPU:
			_heading.text = "随机人机"
			_confirm_button.text = "开始对战"
		Mode.TEAM_ONLINE:
			_heading.text = "%s · %s %d 号" % [team_session.mode_name(), "蓝队" if team_session.slot < team_session.team_size else "橙队", team_session.slot % team_session.team_size + 1]
			_locked_pick.visible = true
		Mode.LOCAL:
			_heading.text = "橙方选角" if _orange_step else "蓝方选角"
			_confirm_button.text = "开始对战" if _orange_step else "确认蓝方"
			_locked_pick.text = "蓝方已选  %s" % CharacterRoster.entry(_blue_pick).name
		Mode.ONLINE:
			_heading.text = "联机 · 蓝方" if lan_session.is_host else "联机 · 橙方"
			_confirm_button.text = "确认选角"
	var index := 0
	for candidate in range(_catalog.size()):
		if _catalog[candidate].id == preferred_id:
			index = candidate
			break
	_select(index)
	_cards[index].grab_focus()


func _select(index: int) -> void:
	var changed := _active_index != index
	if changed:
		_alternate_preview = false
		_willow_preview = 0
	_active_index = index
	var character: Dictionary = _catalog[index]
	for slot in range(_cards.size()):
		_cards[slot].set_pressed_no_signal(slot == _active_index)
	if changed or _preview.texture == null:
		_refresh_preview()
	_preview_name.text = character.name
	var desired_size := 16 if character.has("short_name") else _preview_name_font
	var text_width := _preview_name.get_theme_font("font").get_string_size(character.name, HORIZONTAL_ALIGNMENT_LEFT, -1, desired_size).x
	var available: float = $Health.position.x - _preview_name.position.x - 7.0
	_preview_name.add_theme_font_size_override("font_size", maxi(11, floori(desired_size * minf(1.0, available / maxf(1.0, text_width)))))
	_preview_name.add_theme_color_override("font_color", character.accent)
	$Role.text = CharacterGuide.role(character.id)
	$Health.text = "生命 %d" % character.max_health
	_refresh_guide(character)
	if mode == Mode.TEAM_ONLINE:
		_show_team_picks()
	if mode == Mode.LOCAL and _orange_step:
		_orange_pick = character.id
	queue_redraw()


func _toggle_form() -> void:
	if _catalog[_active_index].id == CharacterRoster.WILLOW:
		_willow_preview = (_willow_preview + 1) % 3
	else:
		_alternate_preview = not _alternate_preview
	_refresh_preview()
	queue_redraw()


func _toggle_key_side() -> void:
	_preview_orange_keys = not _preview_orange_keys
	_refresh_guide(_catalog[_active_index])
	queue_redraw()


func _refresh_guide(character: Dictionary) -> void:
	var orange := (mode == Mode.LOCAL and _orange_step) or (mode == Mode.ROSTER and _preview_orange_keys)
	var keys := ORANGE_KEYS if orange else BLUE_KEYS
	var key_color := Color("#ffc087") if orange else Color("#8cd1ff")
	_key_side_button.text = "橙方键位 ▾" if orange else "蓝方键位 ▾"
	$Movement.text = "方向键移动" if orange else "W A S D 移动"
	$Movement.add_theme_color_override("font_color", key_color)
	var skills := CharacterGuide.skills(character.id)
	for index in range(_skill_rows.size()):
		var row := _skill_rows[index]
		row.visible = index < skills.size()
		if not row.visible:
			continue
		var skill: Array = skills[index]
		row.get_node("Key").text = keys[index]
		row.get_node("Key").add_theme_color_override("font_color", key_color)
		row.get_node("MoveName").text = skill[0]
		row.get_node("Value").text = skill[1]
		row.get_node("Value").add_theme_color_override("font_color", character.accent.lightened(0.2))
		row.get_node("Description").text = skill[2]
		row.tooltip_text = skill[3] if skill.size() > 3 else ""


func _refresh_preview() -> void:
	var character: Dictionary = _catalog[_active_index]
	var has_throne := character.has("throne_portrait")
	var has_battle := character.has("battle_portrait")
	var has_boast := character.has("boast_portrait")
	var has_hood := character.has("hood_portrait")
	var has_side := character.has("side_portrait")
	var has_companion := character.has("companion_portrait")
	var willow: bool = character.id == CharacterRoster.WILLOW
	var alternate_key := "armor_portrait"
	_form_button.visible = willow or has_throne or has_battle or has_boast or has_hood or has_side or has_companion or character.has("armor_portrait")
	if willow:
		_form_button.text = ["查看细剑", "查看柳树", "返回全幅"][_willow_preview]
	elif has_companion:
		alternate_key = "companion_portrait"
		_form_button.text = "召唤 · 女柳惊" if not _alternate_preview else "切回柳惊"
	elif has_battle:
		alternate_key = "battle_portrait"
		_form_button.text = "切回王座坐姿" if _alternate_preview else "查看战斗姿态"
	elif has_throne:
		alternate_key = "throne_portrait"
		_form_button.text = "立绘：三人王座" if _alternate_preview else "立绘：单人常服"
	elif has_boast:
		alternate_key = "boast_portrait"
		_form_button.text = "立绘：扛斧指天" if _alternate_preview else "立绘：常服"
	elif has_hood:
		alternate_key = "hood_portrait"
		_form_button.text = "外观：戴帽" if _alternate_preview else "外观：露头"
	elif has_side:
		alternate_key = "side_portrait"
		_form_button.text = "立绘：侧身" if _alternate_preview else "立绘：正面"
	elif character.id == CharacterRoster.RX:
		_form_button.text = "切回赛车服" if _alternate_preview else "查看装甲"
	else:
		_form_button.text = "外观：黑铠甲" if _alternate_preview else "外观：卫衣工装裤"
	var portrait_key := alternate_key if _alternate_preview else "portrait"
	if willow:
		portrait_key = ["portrait", "sword_detail", "tree_detail"][_willow_preview]
	var fantasy: bool = character.id == CharacterRoster.FANTASY
	var detailed: bool = character.has("moves") or character.id in [CharacterRoster.REAPER, CharacterRoster.WU, CharacterRoster.RX, CharacterRoster.ATIEN]
	var group_portrait := has_throne and _alternate_preview and not fantasy
	_preview.offset_right = 244.0 if group_portrait else 160.0
	var portrait_zoom := 3
	if group_portrait or fantasy or has_companion or detailed or willow:
		portrait_zoom = 1
	elif has_boast and _alternate_preview:
		portrait_zoom = 2
	_preview.set_art(character.get(portrait_key, CharacterRoster.icon(character)), portrait_zoom, 1,
		not group_portrait and not fantasy and not has_companion and not detailed and not willow, detailed or willow)
	_body_preview.visible = not group_portrait
	$BodyCaption.visible = not group_portrait
	var body := CharacterRoster.icon(character)
	if _alternate_preview and character.has("armor_body"):
		body.atlas = character.armor_body
	elif _alternate_preview and has_hood:
		body.atlas = character.hood_body
	_body_preview.set_art(body, 3, 2, true)


func _input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		_back()
	elif (mode != Mode.ROSTER and event.is_action_pressed(&"ui_accept")
			and _cards.has(get_viewport().gui_get_focus_owner())):
		get_viewport().set_input_as_handled()
		_confirm()


func _back() -> void:
	if mode == Mode.TEAM_ONLINE:
		team_session.leave("已退出组队选角。")
	elif mode == Mode.ONLINE:
		lan_session.leave("已退出联机选角。")
	elif mode == Mode.LOCAL and _orange_step:
		_orange_step = false
		_show_step(_blue_pick)
	else:
		get_tree().change_scene_to_file(TITLE_SCENE)


func _confirm() -> void:
	if mode == Mode.ROSTER:
		return
	var selected_id: StringName = _catalog[_active_index].id
	if mode == Mode.TEAM_ONLINE:
		if not _confirm_button.disabled:
			_online_locked = true
			_show_team_picks()
			team_session.choose(selected_id)
		return
	if mode == Mode.ONLINE:
		if not _online_locked:
			_online_locked = true
			_confirm_button.disabled = true
			_confirm_button.text = "等待对手"
			for card in _cards:
				card.disabled = true
			lan_session.lock_pick(selected_id)
		return
	if mode == Mode.LOCAL and not _orange_step:
		_blue_pick = selected_id
		_orange_step = true
		_show_step(_orange_pick)
		return
	if mode == Mode.TRAINING or mode == Mode.VERSUS_CPU:
		_blue_pick = selected_id

	var path := TRAINING_SCENE if mode == Mode.TRAINING else LOCAL_SCENE
	var packed := load(path) as PackedScene
	var battle := packed.instantiate()
	battle.set(&"blue_character_id", _blue_pick)
	battle.set(&"orange_character_id", _orange_pick)
	battle.set(&"versus_cpu", mode == Mode.VERSUS_CPU)
	battle.set(&"cpu_difficulty", _cpu_difficulty.selected)
	get_tree().change_scene_to_node(battle)


func _retry_team_pick() -> void:
	_online_locked = false
	_show_team_picks()


func _show_team_picks() -> void:
	if team_session.picks.size() != team_session.player_count:
		return
	_locked_pick.text = team_session.status
	var locked := not team_session.picks[team_session.slot].is_empty()
	for index in range(_cards.size()):
		_cards[index].disabled = locked or team_session.picks.has(str(_catalog[index].id))
	var taken := _cards[_active_index].disabled
	_confirm_button.disabled = _online_locked or taken
	_confirm_button.text = "等待其他玩家" if locked else ("锁定中…" if _online_locked else ("角色已占用" if taken else "锁定角色"))


func _draw() -> void:
	draw_rect(Rect2(0, 0, 640, 360), Color("#0b1220"))
	var character: Dictionary = _catalog[_active_index]
	var accent: Color = character.accent
	draw_line(Vector2(18, 47), Vector2(622, 47), Color("#354963"))
	draw_rect(Rect2(18, 46, 54, 2), accent)
	draw_rect(Rect2(18, 53, 230, 220), Color("#111e2e"))
	draw_rect(Rect2(18, 53, 230, 220), Color("#354963"), false)
	var art_center := Vector2(134, 145) if not $BodyPreview.visible else Vector2(92, 145)
	draw_circle(art_center, 68.0, Color(accent, 0.07))
	draw_arc(art_center, 65.0, 0.0, TAU, 64, Color(accent, 0.25), 1.0)
	draw_line(Vector2(27, 238), Vector2(240, 238), Color("#354963"))
	if $BodyPreview.visible:
		draw_rect(Rect2(162, 127, 81, 109), Color("#0c1726"))
		draw_rect(Rect2(162, 127, 81, 109), Color("#31465e"), false)
	var guide_bounds := Rect2(259, 53, 363, 220)
	draw_rect(guide_bounds, Color("#0e1929"))
	draw_rect(guide_bounds, Color("#354963"), false)
