extends RefCounted

const SLASH_DAMAGE := [5, 6]
const SLASH_REACH := [43.0, 49.0]
const IMPACT_TICKS := [6, 8]
const END_TICKS := [19, 24]
const COMBO_SECONDS := 0.55
const ECHO_SECONDS := 10.0
const ECHO_COOLDOWN := 17.0
const ECHO_DAMAGE_SCALE := 1.5
const ECHO_REACH_SCALE := 1.35
const ECHO_HEAL := 0.50
const WAVE_DAMAGE := 4
const GUN_SECONDS := 3.0
const GUN_COOLDOWN := 12.0
const GUN_INTERVAL := 0.13
const BULLET_DAMAGE := 1
const VAULT_DISTANCE := 66.0
const ULT_COOLDOWN := 30.0
const CLONE_COUNT := 15
const CLONE_BATCH_SECONDS := 2.0
const CLONE_LIFETIME := 20.0
const CLONE_HEALTH := 0.15
const CLONE_DAMAGE := 1
const CLONE_SPEED := 57.0
const CLONE_ATTACK_INTERVAL := 2.4
const ORBIT_SECONDS := 8.0
const ORBIT_RADIUS := 39.0
const ORBIT_SPEED := 1.05
const ORBIT_DAMAGE := 7
const ORBIT_HEAL := 0.03
const CORE := Color("#ffead3")
const EDGE := Color("#f2688a")
const DARK := Color("#812b55")

var stage := 0
var combo_left := 0.0
var anchor := Vector2.ZERO
var anchor_facing := Vector2.RIGHT
var echo_left := 0.0
var echo_cooldown := 0.0
var echo_loss := 0
var return_left := 0.0
var return_from := Vector2.ZERO
var swing_left := 0.0
var swing_reach := 0.0
var gun_left := 0.0
var gun_cooldown := 0.0
var gun_next := 0.0
var muzzle_left := 0.0
var aim := Vector2.RIGHT
var vault_left := 0.0
var vault_from := Vector2.ZERO
var vault_cooldown := 0.0
var ult_cooldown := 0.0
var clones_remaining := 0
var next_batch := 0.0
var orbit_left := 0.0
var orbit_angle := 0.0
var orbit_contacts: Array[int] = [0, 0, 0]


func advance(delta: float) -> void:
	combo_left = maxf(0.0, combo_left - delta)
	echo_left = maxf(0.0, echo_left - delta)
	echo_cooldown = maxf(0.0, echo_cooldown - delta)
	return_left = maxf(0.0, return_left - delta)
	swing_left = maxf(0.0, swing_left - delta)
	gun_left = maxf(0.0, gun_left - delta)
	gun_cooldown = maxf(0.0, gun_cooldown - delta)
	muzzle_left = maxf(0.0, muzzle_left - delta)
	vault_left = maxf(0.0, vault_left - delta)
	vault_cooldown = maxf(0.0, vault_cooldown - delta)
	ult_cooldown = maxf(0.0, ult_cooldown - delta)


func orbit_at(index: int) -> Vector2:
	return Vector2.from_angle(orbit_angle + TAU * float(index) / 3.0) * ORBIT_RADIUS


class Shot:
	var owner
	var target
	var position: Vector2
	var direction: Vector2
	var wave: bool
	var damage: int
	var remaining: float

	func _init(source, aim_target, heading: Vector2, is_wave: bool, points: int) -> void:
		owner = source
		target = aim_target
		position = source.position
		direction = heading
		wave = is_wave
		damage = points
		remaining = 275.0 if wave else 390.0
