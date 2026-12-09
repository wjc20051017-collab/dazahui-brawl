extends RefCounted

const DAMAGE := 8
const ATTACK_TICKS := 18
const HIT_TICK := 5
const REACH := 44.0
const RUSH_SECONDS := 5.0
const RUSH_COOLDOWN := 5.0
const RUSH_SPEED := 0.30
const RUSH_REACH := 0.50
const RUSH_DAMAGE := 0.30
const KICK_DAMAGE := 7
const KICK_COOLDOWN := 10.0
const KICK_SLOW := 0.20
const KICK_SLOW_SECONDS := 4.0
const KICK_WINDUP := 0.22
const CLONE_COUNT := 10
const CLONE_COOLDOWN := 25.0
const CLONE_DAMAGE := 0.02
const CLONE_SPREAD := 0.58
const CLONE_LIFETIME := 4.25
const CLONE_KICK_INTERVAL := 0.8
const CLONE_CONTROL_CHANCE := 0.05
const CLONE_CONTROL_SECONDS := 2.0
const CLONE_DOWN_SECONDS := 5.0

var rush_left := 0.0
var rush_cooldown := 0.0
var empowered := false
var clean_rush := false
var kick_cooldown := 0.0
var kick_pending := 0.0
var ghost_cooldown := 0.0
var ghosts_active := false
var thrust := true
var slash_left := 0.0
var slash_boosted := false


func rush() -> void:
	rush_left = RUSH_SECONDS
	empowered = true
	clean_rush = true


func resolve_empowerment(hit: bool) -> void:
	empowered = false
	if not hit or not clean_rush:
		rush_cooldown = RUSH_COOLDOWN


func advance(delta: float) -> void:
	rush_cooldown = _countdown(rush_cooldown, delta)
	kick_cooldown = _countdown(kick_cooldown, delta)
	ghost_cooldown = _countdown(ghost_cooldown, delta)
	slash_left = _countdown(slash_left, delta)
	rush_left = _countdown(rush_left, delta)
	if rush_left == 0.0 and empowered:
		resolve_empowerment(false)


func _countdown(left: float, delta: float) -> float:
	return 0.0 if left <= delta + 0.000001 else left - delta
