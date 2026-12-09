extends Control

const Lan := preload("res://lan_session.gd")
const Team := preload("res://team_session.gd")
const Discovery := preload("res://lan_discovery.gd")
const ADDRESS_HINT := "把本机地址和端口告诉对手"

var team_mode := false
var _discovery := Discovery.new()
var _manual_join := false
@onready var lan_session = get_node("/root/TeamSession" if team_mode else "/root/LanSession")
@onready var address: LineEdit = $JoinAddress
@onready var port: SpinBox = $Port
@onready var host_button: Button = $Host
@onready var join_button: Button = $Join
@onready var back_button: Button = $Back
@onready var local_addresses: OptionButton = $LocalAddresses
@onready var copy_button: Button = $CopyAddress
@onready var address_hint: Label = $AddressLabel
@onready var nearby_rooms: ItemList = $NearbyRooms
@onready var nearby_empty: Label = $NearbyEmpty
@onready var nearby_join: Button = $NearbyJoin
@onready var manual_toggle: Button = $ManualToggle


func _ready() -> void:
	port.value = lan_session.default_port() if team_mode else Lan.PORT
	if team_mode:
		$Title.text = "局域网 %s 大混战" % lan_session.mode_name()
	_show_addresses(lan_session.addresses())
	local_addresses.item_selected.connect(func(_index: int): address_hint.text = ADDRESS_HINT)
	copy_button.pressed.connect(_copy_address)
	host_button.pressed.connect(_host)
	join_button.pressed.connect(_join)
	address.text_submitted.connect(func(_value: String): _join())
	nearby_rooms.item_clicked.connect(func(index: int, _position: Vector2, mouse_button: int):
		if mouse_button == MOUSE_BUTTON_LEFT:
			_join_nearby.call_deferred(index)
	)
	nearby_rooms.item_activated.connect(func(index: int): _join_nearby.call_deferred(index))
	nearby_join.pressed.connect(func():
		var selection := nearby_rooms.get_selected_items()
		if not selection.is_empty():
			_join_nearby(selection[0])
	)
	manual_toggle.pressed.connect(_toggle_manual)
	back_button.pressed.connect(_back)
	lan_session.status_changed.connect(_show_status)
	_show_status()
	host_button.grab_focus()


func _process(_delta: float) -> void:
	var occupancy: int = lan_session.discovery_player_count() if _discovery.role == Discovery.Role.HOST else 0
	if _discovery.poll(occupancy):
		_show_nearby_rooms()


func _exit_tree() -> void:
	_discovery.close()


func _show_addresses(available: PackedStringArray) -> void:
	local_addresses.clear()
	for ip in available:
		local_addresses.add_item(ip)
	local_addresses.disabled = available.is_empty()
	copy_button.disabled = available.is_empty() or not DisplayServer.has_feature(DisplayServer.FEATURE_CLIPBOARD)
	if available.is_empty():
		local_addresses.add_item("未检测到局域网 IP")
	local_addresses.select(0)


func _copy_address() -> void:
	if copy_button.disabled:
		return
	var ip := local_addresses.get_item_text(local_addresses.selected)
	DisplayServer.clipboard_set(ip)
	address_hint.text = "已复制 IP  %s" % ip if DisplayServer.clipboard_get() == ip else "复制失败，请重试"


func _host() -> void:
	lan_session.host(int(port.value))


func _join() -> void:
	lan_session.join(address.text.strip_edges(), int(port.value))


func _join_nearby(index: int) -> void:
	if _manual_join or lan_session.state != Lan.State.IDLE or index < 0 or index >= nearby_rooms.item_count:
		return
	var room: Dictionary = _discovery.rooms.get(nearby_rooms.get_item_metadata(index), {})
	if not room.is_empty():
		lan_session.join(room.address, room.port)


func _toggle_manual() -> void:
	_manual_join = not _manual_join
	_show_join_view()
	if _manual_join:
		address.grab_focus()
	elif nearby_rooms.item_count > 0:
		nearby_rooms.grab_focus()


func _show_join_view() -> void:
	$JoinTitle.text = "输入 IP" if _manual_join else "附近房间"
	address.visible = _manual_join
	join_button.visible = _manual_join
	nearby_rooms.visible = not _manual_join
	nearby_join.visible = not _manual_join
	manual_toggle.text = "附近房间" if _manual_join else "输入 IP"
	nearby_empty.visible = not _manual_join and nearby_rooms.item_count == 0


func _show_nearby_rooms() -> void:
	var selection := nearby_rooms.get_selected_items()
	var selected_key: Variant = nearby_rooms.get_item_metadata(selection[0]) if not selection.is_empty() else null
	nearby_rooms.clear()
	var keys := _discovery.rooms.keys()
	keys.sort()
	for key in keys:
		var room: Dictionary = _discovery.rooms[key]
		var index := nearby_rooms.add_item("房间 %04d    %d / %d 人" % [room.number, room.count, room.capacity])
		nearby_rooms.set_item_metadata(index, key)
		nearby_rooms.set_item_tooltip(index, "%s:%d" % [room.address, room.port])
		if key == selected_key:
			nearby_rooms.select(index)
	if nearby_rooms.item_count > 0 and nearby_rooms.get_selected_items().is_empty():
		nearby_rooms.select(0)
	nearby_join.disabled = nearby_rooms.item_count == 0 or lan_session.state != Lan.State.IDLE
	if lan_session.state != Lan.State.IDLE:
		nearby_empty.text = "开房后可在其他设备上查看" if lan_session.is_host else "正在连接房间…"
	else:
		nearby_empty.text = "正在搜索同一网络的房间…" if _discovery.is_available() else "自动搜索不可用，可输入 IP"
	_show_join_view()


func _show_status() -> void:
	var waiting: bool = lan_session.state != Lan.State.IDLE
	host_button.disabled = waiting
	join_button.disabled = waiting
	port.editable = not waiting
	address.editable = not waiting
	back_button.text = "取消连接" if waiting else "返回主界面"
	var instructions := "%d 名玩家使用同一版本。满员后分为蓝、橙两队，角色全场唯一。" % lan_session.player_count if team_mode else "双方需要使用同一版本，并连接到同一个局域网。"
	var team_size: int = lan_session.team_size if team_mode else 1
	var status: String = lan_session.status if not lan_session.status.is_empty() else instructions
	if waiting and lan_session.is_host and lan_session.state == Lan.State.WAITING:
		_discovery.set_role(Discovery.Role.HOST, team_size, int(port.value))
		status = ("房间 %04d · " % _discovery.room_number + status) if _discovery.is_available() else status + "\n附近搜索不可用，可分享 IP。"
	else:
		_discovery.set_role(Discovery.Role.OFF if waiting else Discovery.Role.BROWSER, team_size, 0)
	$Status.text = status
	_show_nearby_rooms()


func _back() -> void:
	if lan_session.state != Lan.State.IDLE:
		lan_session.leave()
	else:
		get_tree().change_scene_to_file("res://title_screen.tscn")


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		_back()


func _draw() -> void:
	draw_rect(Rect2(0, 0, 640, 360), Color("#0b1220"))
	draw_line(Vector2(38, 91), Vector2(602, 91), Color("#405572"))
	draw_rect(Rect2(38, 90, 64, 2), Color("#56baff"))
	for left in [38.0, 329.0]:
		var card := Rect2(left, 107, 273, 150)
		draw_rect(card, Color("#111d2e"))
		draw_rect(card, Color("#3d526b"), false)
