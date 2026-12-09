extends RefCounted

enum Phase { READY, ANCHORED, WINDUP, COOLDOWN }

const ANCHOR_SECONDS := 2.0
const WINDUP_SECONDS := 0.18
const COOLDOWN_SECONDS := 5.0
const ECHO_SECONDS := 0.24

var phase := Phase.READY
var remaining := 0.0
var anchor := Vector2.ZERO
var echo_left := 0.0
var departure := Vector2.ZERO
var returned := false


func press(position: Vector2) -> void:
	match phase:
		Phase.READY:
			anchor = position
			phase = Phase.ANCHORED
			remaining = ANCHOR_SECONDS
		Phase.ANCHORED:
			phase = Phase.WINDUP
			remaining = WINDUP_SECONDS


func advance(delta: float) -> void:
	remaining = maxf(remaining - delta, 0.0)
	if not is_zero_approx(remaining):
		return
	match phase:
		Phase.ANCHORED:
			_start_cooldown()
		Phase.COOLDOWN:
			phase = Phase.READY


func return_due() -> bool:
	return phase == Phase.WINDUP and is_zero_approx(remaining)


func complete(position: Vector2, landed: bool) -> void:
	departure = position
	returned = landed
	echo_left = ECHO_SECONDS
	_start_cooldown()


func _start_cooldown() -> void:
	phase = Phase.COOLDOWN
	remaining = COOLDOWN_SECONDS
