extends RefCounted

const HEALTH := 100
const MOVE_SPEED := 160.0
const SPRINT_MULTIPLIER := 1.5
const ARMOR_MULTIPLIER := 1.3
const TAP_THRESHOLD := 0.24
const FLAG_RECOVERY := 0.59
const LASER_RECOVERY := 0.43
const WAVE_DAMAGE := 9
const WAVE_SPEED := 670.0
const WAVE_RANGE := 245.0
const WAVE_TRACK_TIME := 2.25
const SPRINT_DAMAGE := 12
const SPRINT_PUSH_DISTANCE := 24.0
const SPRINT_PUSH_TICKS := 8
const CAR_DAMAGE := 16
const CROSS_CAR_DAMAGE := 4
const CROSS_CAR_COUNT := 8
const FOLLOWUP_CAR_COUNT := 4
const CROSS_CAR_LEAD := 0.18
const FOLLOWUP_CAR_LEAD := 0.53
const CAR_SPEED := 940.0
const CAR_COOLDOWN := 10.0
const TROPHY_COOLDOWN := 10.0
const TROPHY_WINDOW := 1.4
const CROSS_PIN := 5.0
const FLAG_PIN := 3.0
const FLAG_COMBO_DAMAGE := [3, 4, 5]
const FLAG_COMBO_START := 0.17
const FLAG_COMBO_INTERVAL := 0.32
const LAND_TIME := 0.96
const LAND_DAMAGE := 0.20
const LASER_DAMAGE := 8
const BEAM_TICK := 0.24

var armored := false
var spent := false
var air_left := 0.0
var held := false
var held_for := 0.0
var sprinting := false
var sprint_hits: Dictionary = {}
var attack_left := 0.0
var car_left := 0.0
var trophy_left := 0.0


static func beam_width(charge: float) -> float:
	return 7.0 if charge == 0.0 else 19.0 + sqrt(charge) * 12.0 + charge * 0.8


static func beam_time(charge: float) -> float:
	return 0.16 if charge == 0.0 else 0.48 + charge * 0.29


static func beam_damage(charge: float) -> int:
	return LASER_DAMAGE if charge == 0.0 else 4 + floori(sqrt(charge) * 2.2)
