extends Node

const PORT := 17778
const ADDRESS := "127.0.0.1"
const MAX_CLIENTS := 8
const REQUEST_LIMIT := 2048
const DIRECTIONS := {
	"left": Vector2.LEFT, "right": Vector2.RIGHT,
	"up": Vector2.UP, "down": Vector2.DOWN, "stop": Vector2.ZERO,
}
const SKILLS := ["一技能", "二技能", "大招"]


class Client:
	var stream: StreamPeerTCP
	var received := PackedByteArray()
	var reply := PackedByteArray()
	var deadline: int

	func _init(connection: StreamPeerTCP) -> void:
		stream = connection
		deadline = Time.get_ticks_msec() + 1500


var _server := TCPServer.new()
var _clients: Array[Client] = []
var _state: Callable
var _pending := {}


func _ready() -> void:
	set_process(false)


func start(state: Callable) -> bool:
	var error := _server.listen(PORT, ADDRESS)
	if error != OK:
		push_warning("LX local control could not bind %s:%d (error %d)." % [ADDRESS, PORT, error])
		return false
	_state = state
	set_process(true)
	return true


func stop() -> void:
	set_process(false)
	_server.stop()
	for client in _clients:
		client.stream.disconnect_from_host()
	_clients.clear()
	_pending.clear()
	_state = Callable()


func take_action() -> Dictionary:
	var action := _pending
	_pending = {}
	return action


func _process(_delta: float) -> void:
	if not _state.is_valid():
		stop()
		return
	while _clients.size() < MAX_CLIENTS and _server.is_connection_available():
		var connection := _server.take_connection()
		if connection == null:
			break
		_clients.append(Client.new(connection))
	var now := Time.get_ticks_msec()
	for index in range(_clients.size() - 1, -1, -1):
		var client := _clients[index]
		if now >= client.deadline or not _poll_client(client):
			client.stream.disconnect_from_host()
			_clients.remove_at(index)


func _poll_client(client: Client) -> bool:
	var stream := client.stream
	if stream.poll() != OK or stream.get_status() != StreamPeerTCP.STATUS_CONNECTED:
		return false
	if client.reply.is_empty() and stream.get_available_bytes() > 0:
		var result := stream.get_partial_data(mini(stream.get_available_bytes(), REQUEST_LIMIT + 1 - client.received.size()))
		if result[0] != OK:
			return false
		client.received.append_array(result[1])
		var line_end := client.received.find(10)
		if line_end >= 0 and line_end <= REQUEST_LIMIT:
			var request: Variant = JSON.parse_string(client.received.slice(0, line_end).get_string_from_utf8())
			client.reply = (JSON.stringify(_handle_request(request)) + "\n").to_utf8_buffer()
		elif client.received.size() > REQUEST_LIMIT:
			client.reply = (JSON.stringify(_error("request_too_large")) + "\n").to_utf8_buffer()
	if client.reply.is_empty():
		return true
	var written := stream.put_partial_data(client.reply)
	if written[0] != OK:
		return false
	client.reply = client.reply.slice(written[1])
	return not client.reply.is_empty()


func _handle_request(request: Variant) -> Dictionary:
	if not request is Dictionary:
		return _error("invalid_json")
	match request.get("op"):
		"get_state":
			return {"ok": true, "state": _state.call()}
		"act":
			var unit: Variant = request.get("unit")
			var move: Variant = request.get("move", "stop")
			var attack: Variant = request.get("attack", false)
			var skill: Variant = request.get("skill")
			if not unit is String or unit != "LX":
				return _error("invalid_unit")
			if not move is String or not DIRECTIONS.has(move) or not attack is bool:
				return _error("invalid_action")
			if skill != null and (not skill is String or not SKILLS.has(skill)):
				return _error("invalid_skill")
			if not _pending.is_empty():
				return _error("action_pending")
			_pending = {"move": DIRECTIONS[move], "attack": attack, "skill": SKILLS.find(skill)}
			return {"ok": true, "queued": true}
		_:
			return _error("invalid_operation")


func _error(code: String) -> Dictionary:
	return {"ok": false, "error": code}
