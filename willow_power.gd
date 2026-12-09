extends RefCounted

const HEALTH := 100
const WALK_SPEED := 145.0
const THRUST_DAMAGE := 5
const THRUST_DISTANCE := 48.0
const THRUST_REACH := 29.0
const ATTACK_INTERVAL := 0.27
const SKILL_INTERVAL := 5.0
const TREE_RADIUS := 144.0
const TREE_MOVEMENT := 0.80
const TREE_HEAL := 0.20
const COMBO_DAMAGE := 3
const COMBO_BEATS := [0.10, 0.25, 0.41, 0.57, 0.74]
const COMBO_TIME := 0.91
const MARK_GOAL := 10
const FLOW_PROTECTION := 2.0
const HOLD_TIME := 0.22
const ORBIT_STEP := 0.36
const GUARD_RADIUS := 34.0
const FLYING_DAMAGE := 5
const SALVO_DAMAGE := 3

class Combo:
	var target: WeakRef
	var elapsed := 0.0
	var beat := 0
	var angle: float

	func _init(owner, enemy) -> void:
		target = weakref(enemy)
		angle = enemy.position.angle_to_point(owner.position)

var tree_casts := 0
var tree_planted := false
var tree_age := 0.0
var tree_left := 0.0
var skill_left := 0.0
var attack_left := 0.0
var thrust_left := 0.0
var thrust_heading := Vector2.RIGHT
var marks := 0
var combo: Combo
var flow := false
var protection := 0.0
var held := 0.0
var guard_clock := 0.0
var guard_swords := 0
var deflect_left := 0.0
var impact_left := 0.0
var tracked := false


func invulnerable() -> bool:
	return protection > 0.0 or combo != null
