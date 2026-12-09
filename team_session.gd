extends Node

const Lan := preload("res://lan_session.gd")
const Roster := preload("res://character_roster.gd")
const PORT := 7001
const VERSION := Lan.PROTOCOL
const LEAD := 5

signal status_changed
signal pick_denied

var state := Lan.State.IDLE
var is_host := false
var status := ""
var slot := 0
var picks := PackedStringArray()
var match_seed := 0
var tick := 0
var team_size := 4
var player_count: int:
	get:
		return team_size * 2
var _members: Array[int] = []
var _loaded := {}
var _input := {}
var _committed := {}
var _sent := LEAD
var _next_commit := LEAD
var _last_input := {}
var _edges := 0
var _summons := 0
var _deadline := 0.0


func _ready() -> void:
	multiplayer.connected_to_server.connect(_say_hello)
	multiplayer.connection_failed.connect(_connection_failed)
	multiplayer.server_disconnected.connect(_server_disconnected)
	multiplayer.peer_disconnected.connect(_peer_left)


func discovery_player_count() -> int:
	return _members.size()


func addresses() -> PackedStringArray:
	return get_node("/root/LanSession").addresses()


func host(port: int) -> Error:
	if state != Lan.State.IDLE:
		return ERR_BUSY
	var transport := ENetMultiplayerPeer.new()
	transport.set_bind_ip("0.0.0.0")
	var result := transport.create_server(port, player_count - 1)
	if result != OK:
		_report("开房失败，请检查端口或换一个端口。")
		return result
	is_host = true
	state = Lan.State.WAITING
	slot = 0
	_members.assign([1])
	multiplayer.multiplayer_peer = transport
	_update_room()
	return OK


func join(address: String, port: int) -> Error:
	if state != Lan.State.IDLE:
		return ERR_BUSY
	if not Lan.is_local_ipv4(address):
		_report("请输入房主显示的局域网 IPv4 地址。")
		return ERR_INVALID_PARAMETER
	var transport := ENetMultiplayerPeer.new()
	var result := transport.create_client(address, port)
	if result != OK:
		_report("无法发起连接，请检查地址和端口。")
		return result
	state = Lan.State.JOINING
	_deadline = 12.0
	multiplayer.multiplayer_peer = transport
	_report("正在连接 房间…")
	return OK


func leave(message := "") -> void:
	var in_match := state >= Lan.State.SELECTING
	var active := state != Lan.State.IDLE
	state = Lan.State.IDLE
	if active:
		var transport := multiplayer.multiplayer_peer as ENetMultiplayerPeer
		if transport != null:
			transport.close()
		multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
	is_host = false
	_members.clear()
	_loaded.clear()
	_input.clear()
	_committed.clear()
	_last_input.clear()
	picks.clear()
	_deadline = 0.0
	_report(message)
	if in_match:
		open_lobby.call_deferred()


func open_lobby(size := 0) -> void:
	if state == Lan.State.IDLE and size in [2, 3, 4]:
		team_size = size
	var lobby: Node = load("res://lan_lobby.tscn").instantiate()
	lobby.set("team_mode", true)
	get_tree().change_scene_to_node(lobby)


func mode_name() -> String:
	return "%dv%d" % [team_size, team_size]


func default_port() -> int:
	return PORT if team_size == 4 else PORT + team_size - 1


func _process(delta: float) -> void:
	if _deadline <= 0.0:
		return
	_deadline -= delta
	if _deadline <= 0.0:
		leave("联机同步超时，房间已关闭。")


func _report(message: String) -> void:
	status = message
	status_changed.emit()


func _say_hello() -> void:
	if state == Lan.State.JOINING:
		_hello.rpc_id(1, VERSION, team_size)


func _connection_failed() -> void:
	if state == Lan.State.JOINING:
		leave("连接失败，请确认房主的 IP、端口和游戏版本。")


func _server_disconnected() -> void:
	if not is_host and state != Lan.State.IDLE:
		leave("与 房主的连接已断开。")


func _peer_left(id: int) -> void:
	if not is_host or not _members.has(id):
		return
	if state == Lan.State.WAITING:
		_members.erase(id)
		_update_room()
	elif state >= Lan.State.SELECTING:
		leave("有玩家离开，房间已关闭。")


@rpc("any_peer", "call_remote", "reliable")
func _hello(version: int, requested_size: int) -> void:
	if not is_host or state != Lan.State.WAITING:
		return
	var sender := multiplayer.get_remote_sender_id()
	var transport := multiplayer.multiplayer_peer as ENetMultiplayerPeer
	var connection := transport.get_peer(sender)
	if connection == null:
		return
	if version != VERSION or requested_size != team_size or not Lan.is_local_ipv4(connection.get_remote_address().trim_prefix("::ffff:")):
		transport.disconnect_peer(sender)
		return
	if _members.has(sender) or _members.size() >= player_count:
		return
	_members.append(sender)
	_update_room()
	if _members.size() == player_count:
		_start_selection()


func _update_room() -> void:
	_waiting_count(_members.size())
	for peer in _members:
		if peer != 1:
			_waiting_count.rpc_id(peer, _members.size())


@rpc("authority", "call_remote", "reliable")
func _waiting_count(count: int) -> void:
	if state != Lan.State.WAITING and state != Lan.State.JOINING:
		return
	state = Lan.State.WAITING
	_deadline = 0.0
	_report("已到齐 %d / %d 人。满员后自动选角。" % [count, player_count])


func _start_selection() -> void:
	var ordered: Array[int] = []
	ordered.resize(player_count)
	for index in range(player_count):
		var seat := (index >> 1) + (index % 2) * team_size
		ordered[seat] = _members[index]
	_members = ordered
	for index in range(1, player_count):
		_open_selection.rpc_id(_members[index], index)
	_open_selection(0)


@rpc("authority", "call_remote", "reliable")
func _open_selection(position: int) -> void:
	if state != Lan.State.WAITING or position < 0 or position >= player_count:
		return
	slot = position
	picks.resize(player_count)
	state = Lan.State.SELECTING
	var selector: Node = load("res://character_select.tscn").instantiate()
	selector.set("mode", 5)
	get_tree().change_scene_to_node(selector)
	_report("双方共用角色池。")


func choose(character: StringName) -> void:
	if state != Lan.State.SELECTING:
		return
	if is_host:
		_claim(0, character)
	else:
		_request_pick.rpc_id(1, character)


@rpc("any_peer", "call_remote", "reliable")
func _request_pick(character: StringName) -> void:
	if is_host and state == Lan.State.SELECTING:
		var index := _members.find(multiplayer.get_remote_sender_id())
		if index >= 0:
			_claim(index, character)


func _claim(index: int, character: StringName) -> void:
	if not picks[index].is_empty():
		return
	if Roster.entry(character).id != character or picks.has(str(character)):
		if index == 0:
			_pick_rejected()
		else:
			_pick_rejected.rpc_id(_members[index])
		return
	picks[index] = str(character)
	_picks_changed.rpc(picks)
	_picks_changed(picks)
	if not picks.has(""):
		var seed_value := randi()
		_load_battle.rpc(picks, seed_value)
		_load_battle(picks, seed_value)


@rpc("authority", "call_remote", "reliable")
func _picks_changed(choices: PackedStringArray) -> void:
	if state == Lan.State.SELECTING:
		picks = choices
		_report("已锁定 %d / %d" % [_pick_count(), player_count])


@rpc("authority", "call_remote", "reliable")
func _pick_rejected() -> void:
	if state == Lan.State.SELECTING:
		_report("该角色已被锁定，请另选。")
		pick_denied.emit()


func _pick_count() -> int:
	var count := 0
	for character in picks:
		if not character.is_empty():
			count += 1
	return count


@rpc("authority", "call_remote", "reliable")
func _load_battle(choices: PackedStringArray, seed_value: int) -> void:
	if state != Lan.State.SELECTING or choices.size() != player_count:
		return
	picks = choices
	match_seed = seed_value
	state = Lan.State.LOADING
	_deadline = 20.0
	tick = 0
	_sent = LEAD
	_next_commit = LEAD
	_edges = 0
	_summons = 0
	var empty_frame := PackedInt32Array()
	empty_frame.resize(player_count * 2)
	for index in range(LEAD):
		_committed[index] = empty_frame
	var battle: Node = load("res://main.tscn").instantiate()
	battle.set("team_online", true)
	get_tree().change_scene_to_node(battle)


func arena_ready() -> void:
	if is_host:
		_mark_loaded(1)
	else:
		_client_loaded.rpc_id(1)


@rpc("any_peer", "call_remote", "reliable")
func _client_loaded() -> void:
	_mark_loaded(multiplayer.get_remote_sender_id())


func _mark_loaded(peer: int) -> void:
	if not is_host or state != Lan.State.LOADING or not _members.has(peer):
		return
	_loaded[peer] = true
	if _loaded.size() == player_count:
		_begin.rpc()
		_begin()


@rpc("authority", "call_remote", "reliable")
func _begin() -> void:
	if state == Lan.State.LOADING:
		state = Lan.State.PLAYING
		_deadline = 12.0


func exchange(held: int, pressed: int, summons: int) -> PackedInt32Array:
	if state != Lan.State.PLAYING:
		return PackedInt32Array()
	_edges |= pressed
	_summons += summons
	if _sent <= tick + LEAD:
		var bits := held | _edges
		var count := mini(Lan.MAX_SUMMONS_PER_FRAME, _summons)
		if is_host:
			_store_frame(0, _sent, bits, count)
		else:
			_submit_frame.rpc_id(1, _sent, bits, count)
		_sent += 1
		_edges = 0
		_summons -= count
	if not _committed.has(tick):
		return PackedInt32Array()
	var frame: PackedInt32Array = _committed[tick]
	_committed.erase(tick)
	tick += 1
	_deadline = 12.0
	return frame


@rpc("any_peer", "call_remote", "reliable")
func _submit_frame(number: int, bits: int, summons: int) -> void:
	if is_host and state == Lan.State.PLAYING:
		var index := _members.find(multiplayer.get_remote_sender_id())
		if index > 0:
			_store_frame(index, number, bits, summons)


func _store_frame(index: int, number: int, bits: int, summons: int) -> void:
	var previous: int = _last_input.get(index, LEAD - 1)
	if (number != previous + 1 or number > tick + LEAD * 3 or bits < 0 or bits > Lan.INPUT_MASK
			or summons < 0 or summons > Lan.MAX_SUMMONS_PER_FRAME):
		leave.call_deferred("联机输入同步失败，房间已关闭。")
		return
	_last_input[index] = number
	if not _input.has(number):
		_input[number] = {}
	var frame: Dictionary = _input[number]
	frame[index] = Vector2i(bits, summons)
	if frame.size() == player_count:
		var ordered := PackedInt32Array()
		ordered.resize(player_count * 2)
		for seat in range(player_count):
			ordered[seat] = frame[seat].x
			ordered[player_count + seat] = frame[seat].y
		_input.erase(number)
		_commit.rpc(number, ordered)
		_commit(number, ordered)


@rpc("authority", "call_remote", "reliable")
func _commit(number: int, frame: PackedInt32Array) -> void:
	if state != Lan.State.PLAYING:
		return
	if number != _next_commit or number > tick + LEAD * 3 or frame.size() != player_count * 2:
		leave.call_deferred("联机帧序号异常，房间已关闭。")
		return
	_committed[number] = frame
	_next_commit += 1
