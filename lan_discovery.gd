extends RefCounted

const Lan := preload("res://lan_session.gd")
const Team := preload("res://team_session.gd")
const DUEL_PORT := 41480
const TEAM_PORT := 41481
const PROBE_INTERVAL_MS := 850
const ROOM_TIMEOUT_MS := 3300
const MAX_PACKET_BYTES := 80
const MAX_ROOMS := 24
const MAGIC := "CDB1"

enum Role { OFF, BROWSER, HOST }

var role := Role.OFF
var rooms: Dictionary = {}
var room_number := 0
var _socket := PacketPeerUDP.new()
var _interface_sockets: Array[PacketPeerUDP] = []
var _room_id := 0
var _discovery_port := DUEL_PORT
var _game_port := 0
var _capacity := 2
var _protocol := Lan.PROTOCOL
var _next_probe := 0


func set_role(next: Role, team_size: int, game_port: int) -> void:
	if role == next:
		return
	close()
	role = next
	_discovery_port = DUEL_PORT if team_size == 1 else (TEAM_PORT if team_size == 4 else TEAM_PORT + team_size - 1)
	_capacity = team_size * 2
	_protocol = Lan.PROTOCOL
	match role:
		Role.BROWSER:
			if _socket.bind(0, "0.0.0.0") == OK:
				_socket.set_broadcast_enabled(true)
				_open_interfaces()
		Role.HOST:
			_game_port = game_port
			if _socket.bind(_discovery_port, "0.0.0.0") == OK:
				_room_id = randi() + 1
				room_number = 1000 + _room_id % 9000


func close() -> void:
	_socket.close()
	for peer in _interface_sockets:
		peer.close()
	_interface_sockets.clear()
	role = Role.OFF
	rooms.clear()
	room_number = 0
	_room_id = 0
	_next_probe = 0


func is_available() -> bool:
	return _socket.is_bound()


func poll(occupancy: int) -> bool:
	if not is_available():
		return false
	var now := Time.get_ticks_msec()
	if role == Role.BROWSER and now >= _next_probe:
		_next_probe = now + PROBE_INTERVAL_MS
		var query := ("%s|Q|%d" % [MAGIC, _protocol]).to_ascii_buffer()
		_probe(_socket, query)
		for peer in _interface_sockets:
			_probe(peer, query)
	var changed := _read_packets(_socket, occupancy, now)
	for peer in _interface_sockets:
		if _read_packets(peer, occupancy, now):
			changed = true
	for key in rooms.keys():
		if now - int(rooms[key].seen_at) > ROOM_TIMEOUT_MS:
			rooms.erase(key)
			changed = true
	return changed


func _open_interfaces() -> void:
	for address in IP.get_local_addresses():
		if not Lan.is_local_ipv4(address) or address.begins_with("127."):
			continue
		var peer := PacketPeerUDP.new()
		if peer.bind(0, address) == OK:
			peer.set_broadcast_enabled(true)
			_interface_sockets.append(peer)


func _probe(peer: PacketPeerUDP, query: PackedByteArray) -> void:
	if peer.set_dest_address("255.255.255.255", _discovery_port) == OK:
		peer.put_packet(query)


func _read_packets(peer: PacketPeerUDP, occupancy: int, now: int) -> bool:
	var changed := false
	for count in range(mini(peer.get_available_packet_count(), 32)):
		var packet := peer.get_packet()
		if packet.size() > MAX_PACKET_BYTES:
			continue
		var sender := peer.get_packet_ip()
		if not Lan.is_local_ipv4(sender):
			continue
		var fields := packet.get_string_from_ascii().split("|")
		var sender_port := peer.get_packet_port()
		if role == Role.HOST:
			_reply(fields, sender, sender_port, occupancy)
		elif sender_port == _discovery_port and _remember(fields, sender, now):
			changed = true
	return changed


func _reply(fields: PackedStringArray, sender: String, sender_port: int, occupancy: int) -> void:
	if (fields.size() != 3 or fields[0] != MAGIC or fields[1] != "Q" or fields[2] != str(_protocol)
			or occupancy < 1 or occupancy >= _capacity):
		return
	if _socket.set_dest_address(sender, sender_port) == OK:
		_socket.put_packet(("%s|A|%d|%d|%d|%d" % [MAGIC, _protocol, _game_port, _room_id, occupancy]).to_ascii_buffer())


func _remember(fields: PackedStringArray, sender: String, now: int) -> bool:
	if (fields.size() != 6 or fields[0] != MAGIC or fields[1] != "A" or fields[2] != str(_protocol)
			or not fields[3].is_valid_int() or not fields[4].is_valid_int() or not fields[5].is_valid_int()):
		return false
	var port := int(fields[3])
	var room_id := int(fields[4])
	var count := int(fields[5])
	if port < 1024 or port > 65535 or room_id < 1 or room_id > 0x100000000 or count < 1 or count >= _capacity:
		return false
	var key := "%d:%d" % [room_id, port]
	if not rooms.has(key) and rooms.size() >= MAX_ROOMS:
		return false
	var previous: Dictionary = rooms.get(key, {})
	if not previous.is_empty() and sender != previous.address and now - int(previous.seen_at) < PROBE_INTERVAL_MS * 2:
		return false
	rooms[key] = {"address": sender, "port": port, "number": 1000 + room_id % 9000,
		"count": count, "capacity": _capacity, "seen_at": now}
	return previous.get("count") != count or previous.get("address") != sender
