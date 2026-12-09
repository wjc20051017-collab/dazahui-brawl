extends Node

const Roster := preload("res://character_roster.gd")
const PORT := 7000
const PROTOCOL := 11
const INPUT_LEAD := 3
const FRAME_SECONDS := 1.0 / 60.0
const MAX_SUMMONS_PER_FRAME := 32

const LEFT := 1
const RIGHT := 2
const UP := 4
const DOWN := 8
const ATTACK_HELD := 16
const ATTACK_PRESSED := 32
const FIRST_SKILL := 64
const RESTART := 512
const WKING_BORROW := 1024
const WKING_BLINK := 2048
const FIRST_SKILL_HELD := 4096
const ATIEN_RIDE := 8192
const INPUT_MASK := 16383

enum State { IDLE, WAITING, JOINING, SELECTING, LOADING, PLAYING }

signal status_changed

var state := State.IDLE
var is_host := false
var remote_id := 0
var status := ""
var match_seed := 0
var tick := 0

var _deadline := 0.0
var _blue_pick := &""
var _orange_pick := &""
var _local_ready := false
var _remote_ready := false
var _send_tick := INPUT_LEAD
var _receive_tick := INPUT_LEAD
var _local_frames := {}
var _remote_frames := {}
var _edges := 0
var _summons := 0


func _ready() -> void:
	multiplayer.peer_connected.connect(_peer_connected)
	multiplayer.peer_disconnected.connect(_peer_disconnected)
	multiplayer.connected_to_server.connect(_connected)
	multiplayer.connection_failed.connect(_connection_failed)
	multiplayer.server_disconnected.connect(_server_disconnected)


func host(port: int) -> Error:
	if state != State.IDLE:
		return ERR_BUSY
	var peer := ENetMultiplayerPeer.new()
	peer.set_bind_ip("0.0.0.0")
	var result := peer.create_server(port, 1)
	if result != OK:
		_set_status("开房失败。请确认端口未被占用，或换一个端口。")
		return result
	is_host = true
	state = State.WAITING
	multiplayer.multiplayer_peer = peer
	_set_status("房间已建立，正在等待对手加入。")
	return OK


func join(address: String, port: int) -> Error:
	if state != State.IDLE:
		return ERR_BUSY
	if not is_local_ipv4(address):
		_set_status("请输入房主显示的局域网 IPv4 地址。")
		return ERR_INVALID_PARAMETER
	var peer := ENetMultiplayerPeer.new()
	var result := peer.create_client(address, port)
	if result != OK:
		_set_status("无法发起连接，请检查地址与端口。")
		return result
	state = State.JOINING
	_deadline = 10.0
	multiplayer.multiplayer_peer = peer
	_set_status("正在连接房主…")
	return OK


func discovery_player_count() -> int:
	return 1 if remote_id == 0 else 2


func addresses() -> PackedStringArray:
	var home_networks := PackedStringArray()
	var other_networks := PackedStringArray()
	var link_local := PackedStringArray()
	for address in IP.get_local_addresses():
		if is_local_ipv4(address) and not address.begins_with("127."):
			if address.begins_with("192.168."):
				home_networks.append(address)
			elif address.begins_with("169.254."):
				link_local.append(address)
			else:
				other_networks.append(address)
	home_networks.append_array(other_networks)
	home_networks.append_array(link_local)
	return home_networks


func leave(message := "") -> void:
	var return_to_lobby := state >= State.SELECTING
	state = State.IDLE
	var peer := multiplayer.multiplayer_peer
	if peer is ENetMultiplayerPeer:
		peer.close()
	multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
	is_host = false
	remote_id = 0
	_deadline = 0.0
	_blue_pick = &""
	_orange_pick = &""
	_local_frames.clear()
	_remote_frames.clear()
	_set_status(message)
	if return_to_lobby:
		_return_to_lobby.call_deferred()


func _return_to_lobby() -> void:
	if state == State.IDLE:
		get_tree().change_scene_to_file("res://lan_lobby.tscn")


func _process(delta: float) -> void:
	if _deadline > 0.0:
		_deadline -= delta
		if _deadline <= 0.0:
			leave("连接超时，请检查网络后重试。")


static func is_local_ipv4(address: String) -> bool:
	if not address.is_valid_ip_address() or address.contains(":"):
		return false
	var octets := address.split(".")
	var first := int(octets[0])
	var second := int(octets[1])
	return first == 10 or first == 127 or (first == 172 and second >= 16 and second <= 31) or (
		first == 192 and second == 168) or (first == 169 and second == 254) or (
		first == 100 and second >= 64 and second <= 127)


func _set_status(message: String) -> void:
	status = message
	status_changed.emit()


func _peer_connected(id: int) -> void:
	if not is_host or state != State.WAITING:
		return
	var transport := multiplayer.multiplayer_peer as ENetMultiplayerPeer
	if not is_local_ipv4(transport.get_peer(id).get_remote_address().trim_prefix("::ffff:")):
		transport.disconnect_peer(id)
		return
	remote_id = id
	_deadline = 10.0


func _peer_disconnected(id: int) -> void:
	if id == remote_id and state != State.IDLE:
		leave("对方已离开房间。")


func _connected() -> void:
	if state == State.JOINING:
		remote_id = 1
		_hello.rpc_id(1, PROTOCOL)


func _connection_failed() -> void:
	if state != State.IDLE:
		leave("连接失败。请确认两台电脑在同一网络，且地址和端口正确。")


func _server_disconnected() -> void:
	if state != State.IDLE:
		leave("与房主的连接已断开。")


@rpc("any_peer", "call_remote", "reliable")
func _hello(version: int) -> void:
	if not is_host or state != State.WAITING or multiplayer.get_remote_sender_id() != remote_id:
		return
	if version != PROTOCOL:
		_wrong_version.rpc_id(remote_id)
		return
	_open_selection.rpc_id(remote_id)
	_show_selection()


@rpc("authority", "call_remote", "reliable")
func _wrong_version() -> void:
	if state == State.JOINING:
		leave("联机版本不同，请两台电脑使用同一版本。")


@rpc("authority", "call_remote", "reliable")
func _open_selection() -> void:
	if state == State.JOINING:
		_show_selection()


func _show_selection() -> void:
	state = State.SELECTING
	_deadline = 0.0
	var selector: Node = load("res://character_select.tscn").instantiate()
	selector.set("mode", 3)
	get_tree().change_scene_to_node(selector)


func lock_pick(character_id: StringName) -> void:
	if state != State.SELECTING or not _known_character(character_id):
		return
	if is_host:
		_blue_pick = character_id
		_try_begin()
	else:
		_submit_pick.rpc_id(1, character_id)


@rpc("any_peer", "call_remote", "reliable")
func _submit_pick(character_id: StringName) -> void:
	if is_host and state == State.SELECTING and multiplayer.get_remote_sender_id() == remote_id and _known_character(character_id):
		_orange_pick = character_id
		_try_begin()


func _known_character(character_id: StringName) -> bool:
	return Roster.entry(character_id).id == character_id


func _try_begin() -> void:
	if _blue_pick.is_empty() or _orange_pick.is_empty():
		return
	var seed_value := randi()
	_load_match.rpc_id(remote_id, _blue_pick, _orange_pick, seed_value)
	_prepare_match(_blue_pick, _orange_pick, seed_value)


@rpc("authority", "call_remote", "reliable")
func _load_match(blue: StringName, orange: StringName, seed_value: int) -> void:
	if state == State.SELECTING and _known_character(blue) and _known_character(orange):
		_prepare_match(blue, orange, seed_value)


func _prepare_match(blue: StringName, orange: StringName, seed_value: int) -> void:
	state = State.LOADING
	_deadline = 10.0
	match_seed = seed_value
	tick = 0
	_local_ready = false
	_remote_ready = false
	_send_tick = INPUT_LEAD
	_receive_tick = INPUT_LEAD
	_edges = 0
	_summons = 0
	_local_frames.clear()
	_remote_frames.clear()
	for index in range(INPUT_LEAD):
		_local_frames[index] = Vector2i.ZERO
		_remote_frames[index] = Vector2i.ZERO
	var battle: Node = load("res://main.tscn").instantiate()
	battle.set("online_mode", true)
	battle.set("blue_character_id", blue)
	battle.set("orange_character_id", orange)
	get_tree().change_scene_to_node(battle)


func arena_ready() -> void:
	if state != State.LOADING:
		return
	_local_ready = true
	if is_host:
		_try_start_clock()
	else:
		_client_loaded.rpc_id(1)


@rpc("any_peer", "call_remote", "reliable")
func _client_loaded() -> void:
	if is_host and state == State.LOADING and multiplayer.get_remote_sender_id() == remote_id:
		_remote_ready = true
		_try_start_clock()


func _try_start_clock() -> void:
	if _local_ready and _remote_ready:
		_start_clock.rpc_id(remote_id)
		_start_clock()


@rpc("authority", "call_remote", "reliable")
func _start_clock() -> void:
	if state == State.LOADING:
		state = State.PLAYING
		_deadline = 8.0


func exchange(held: int, pressed: int, summon_presses: int) -> PackedInt32Array:
	if state != State.PLAYING:
		return PackedInt32Array()
	_edges |= pressed
	_summons += summon_presses
	# Both sides simulate only after inputs for the same tick are available.
	if _send_tick <= tick + INPUT_LEAD:
		var count := mini(_summons, MAX_SUMMONS_PER_FRAME)
		var bits := held | _edges
		_local_frames[_send_tick] = Vector2i(bits, count)
		_input_frame.rpc_id(remote_id, _send_tick, bits, count)
		_send_tick += 1
		_edges = 0
		_summons -= count
	if not _remote_frames.has(tick):
		return PackedInt32Array()
	var local: Vector2i = _local_frames[tick]
	var remote: Vector2i = _remote_frames[tick]
	_local_frames.erase(tick)
	_remote_frames.erase(tick)
	tick += 1
	return PackedInt32Array([local.x, remote.x, local.y, remote.y] if is_host else [remote.x, local.x, remote.y, local.y])


@rpc("any_peer", "call_remote", "reliable")
func _input_frame(number: int, bits: int, summon_presses: int) -> void:
	if state != State.PLAYING or multiplayer.get_remote_sender_id() != remote_id:
		return
	if number != _receive_tick or number > tick + 2 * INPUT_LEAD or bits < 0 or bits > INPUT_MASK or (
			summon_presses < 0 or summon_presses > MAX_SUMMONS_PER_FRAME):
		leave.call_deferred("联机输入不同步，房间已关闭。")
		return
	_remote_frames[number] = Vector2i(bits, summon_presses)
	_receive_tick += 1
	_deadline = 8.0
