extends RefCounted

const CLONE_COOLDOWN := 10.0
const THROW_COOLDOWN := 8.0
const ULTIMATE_COOLDOWN := 15.0
const SPIN_SECONDS := 5.0
const PENALTY_SECONDS := 5.0
const SWING_IMPACT_TICK := 10
const CHOP_IMPACT_TICK := 21
const SWING_END_TICK := 33
const SWEEP_DAMAGE := 5
const CHOP_DAMAGE := 7
const CHOP_EXTRA_REACH := 8.0
const SPIN_DAMAGE := 7
const THROW_DAMAGE := 15
const REACH := 43.0
const GROWTH := 1.45
const THROW_SPEED := 206.0

enum Aftermath { NONE, FALL, VOMIT, CRAWL }

var swings := 0
var clone_left := 0.0
var throw_left := 0.0
var ultimate_left := 0.0
var spin_left := 0.0
var spin_hit_left := 0.0
var drift_left := 0.0
var drift := Vector2.RIGHT
var rotation := 0.0
var aftermath := Aftermath.NONE
var aftermath_left := 0.0
var swing_flash := 0.0


func reach() -> float:
	return REACH + GROWTH * swings


func thrown_damage() -> int:
	return THROW_DAMAGE + floori(swings / 3.0)


func begin_spin(direction: Vector2) -> void:
	ultimate_left = ULTIMATE_COOLDOWN
	spin_left = SPIN_SECONDS
	spin_hit_left = 0.0
	drift_left = 0.0
	drift = direction
	rotation = direction.angle()


func advance(delta: float) -> bool:
	clone_left = _countdown(clone_left, delta)
	throw_left = _countdown(throw_left, delta)
	spin_left = _countdown(spin_left, delta)
	spin_hit_left = _countdown(spin_hit_left, delta)
	swing_flash = _countdown(swing_flash, delta)
	aftermath_left = _countdown(aftermath_left, delta)
	if aftermath_left == 0.0:
		aftermath = Aftermath.NONE
	if ultimate_left == 0.0:
		return false
	ultimate_left = _countdown(ultimate_left, delta)
	return ultimate_left == 0.0


func _countdown(left: float, delta: float) -> float:
	return 0.0 if left <= delta + 0.000001 else left - delta
