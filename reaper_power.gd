extends RefCounted

const HEALTH := 100
const DAMAGE := [6, 7, 9]
const REACH := [47.0, 60.0, 58.0]
const ARC_DOT := [0.36, 0.88, 0.15]
const WINDUP := [0.10, 0.12, 0.17]
const RECOVERY := [0.37, 0.39, 0.50]
const CHAIN_WINDOW := 0.92
const MIST_TIME := 1.0
const MIST_RANGE := 1.5
const MIST_DAMAGE := 2.0
const SKILL_COOLDOWN := 10.0
const FLURRY_BEATS := [0.10, 0.27, 0.46]
const FLURRY_TIME := 0.62
const FLURRY_SHARE := 0.05
const DEATH_TIME := 5.0
const DEATH_HEAL := 0.08
const DEATH_BONUS := 1.15
const FIELD_RADIUS := 96.0
const FIELD_PACE := 0.50

class Flurry:
	var target: WeakRef
	var home: Vector2
	var heading: Vector2
	var elapsed := 0.0
	var beat := 0
	var damage_exact := 0.0
	var damage_committed := 0

	func _init(fighter, enemy) -> void:
		target = weakref(enemy)
		home = fighter.position
		heading = fighter.facing

var mist_cooldown := 0.0
var flurry_cooldown := 0.0
var mist_left := 0.0
var flash_left := 0.0
var flurry: Flurry
var death := false
var protected_left := 0.0
var heal_beats := 0
var attack_left := 0.0
var attack_windup := 0.0
var chain_left := 0.0
var next_stage := 0
var current_stage := 0
var attack_heading := Vector2.RIGHT


func damage_scale() -> float:
	return (DEATH_BONUS if death else 1.0) * (MIST_DAMAGE if mist_left > 0.0 else 1.0)
