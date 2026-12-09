extends RefCounted

const HEALTH := 100
const MOVE_SPEED := 144.0
const MELEE_DAMAGE := [6, 6, 8, 7]
const MELEE_REACH := [46.0, 48.0, 61.0]
const MELEE_ARC := [0.34, 0.26, 0.83]
const WINDUP := [0.10, 0.11, 0.14, 0.13]
const RECOVERY := [0.34, 0.36, 0.41, 0.53]
const COMBO_WINDOW := 0.92
const COPY_HEALTH := 14
const COPY_SLASH_WINDUP := 0.18
const FIRE_COOLDOWN := 7.0
const FIRE_SPEED := 106.0
const ENCHANT_TIME := 5.0
const ENCHANT_COOLDOWN := 10.0
const ENCHANT_DAMAGE := 2
const LIGHTNING_STUN := 0.5
const BURN_TIME := 7.0
const BURN_DAMAGE := 1
const ULTIMATE_COOLDOWN := 15.0
const DROP_BEATS := [0.38, 0.69, 1.00, 1.31, 1.62]
const DROP_DAMAGE_SHARE := 0.06
const DROP_HEALTH_SHARE := 0.30
const DROP_ATTACK_SHARE := 0.01

enum Clone { NONE, ONE_SWING, LANDING }

var combo_stage := 0
var active_stage := 0
var combo_left := 0.0
var attack_left := 0.0
var windup := 0.0
var attack_heading := Vector2.RIGHT
var charge := 0.0
var charging := false
var fire_left := 0.0
var enchant_left := 0.0
var enchant_cooldown := 0.0
var ultimate_left := 0.0


static func fire_radius(seconds: float) -> float:
	return 9.0 + sqrt(seconds) * 7.3 + seconds * 0.38


static func blast_radius(seconds: float) -> float:
	return 34.0 + sqrt(seconds) * 12.0 + seconds * 1.0


static func fire_damage(seconds: float) -> int:
	return 11 + roundi(seconds * 4.2)
