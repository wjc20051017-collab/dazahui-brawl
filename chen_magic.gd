extends RefCounted

const FIRE_DAMAGE := 4
const BOOSTED_FIRE_DAMAGE := 6
const GIANT_FIRE_DAMAGE := 11
const STACKED_FIRE_DAMAGE := 13
const ICE_DAMAGE := 2
const PILLAR_DAMAGE := 3
const BURST_DAMAGE := 9
const FIRE_HITS_FOR_BURST := 5
const ICE_SLOW := 0.05
const BOOSTED_ICE_SLOW := 0.08
const ICE_SLOW_SECONDS := 2.0
const FREEZE_SECONDS := 2.0
const BOOST_SECONDS := 10.0
const BOOST_COOLDOWN := 15.0
const FLIGHT_SECONDS := 5.0
const FLIGHT_COOLDOWN := 15.0
const FLIGHT_SPEED := 0.10
const GIANT_SECONDS := 15.0
const GIANT_COOLDOWN := 25.0
const GIANT_SCALE := 3.0
const FALL_CHANCE := 0.50
const FALL_SECONDS := 5.0
const HOLD_SECONDS := 0.24
const FIRE_RECOVERY := 0.27
const ICE_INTERVAL := 0.44

var boost_left := 0.0
var boost_cooldown := 0.0
var flight_left := 0.0
var flight_cooldown := 0.0
var giant_left := 0.0
var giant_cooldown := 0.0
var fall_left := 0.0
var hooded := false
var held_for := 0.0
var ice_mode := false
var attack_left := 0.0
var fire_hits := 0


func fire_damage() -> int:
	if giant_left > 0.0:
		return STACKED_FIRE_DAMAGE if boost_left > 0.0 else GIANT_FIRE_DAMAGE
	return BOOSTED_FIRE_DAMAGE if boost_left > 0.0 else FIRE_DAMAGE


func advance(delta: float) -> void:
	boost_cooldown = _countdown(boost_cooldown, delta)
	flight_cooldown = _countdown(flight_cooldown, delta)
	giant_cooldown = _countdown(giant_cooldown, delta)
	flight_left = _countdown(flight_left, delta)
	fall_left = _countdown(fall_left, delta)
	attack_left = _countdown(attack_left, delta)
	if boost_left > 0.0:
		boost_left = _countdown(boost_left, delta)
		if boost_left == 0.0:
			boost_cooldown = BOOST_COOLDOWN
	if giant_left > 0.0:
		giant_left = _countdown(giant_left, delta)
		if giant_left == 0.0:
			giant_cooldown = GIANT_COOLDOWN


func _countdown(left: float, delta: float) -> float:
	return 0.0 if left <= delta + 0.000001 else left - delta
