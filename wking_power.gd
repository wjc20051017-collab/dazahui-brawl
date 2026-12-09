extends RefCounted

# WKING keeps his own authored values, outside the roster balance pass.
const ORB_DAMAGE := 2
const ORB_INTERVAL := 0.46
const LAMP_DURATION := 10.0
const LAMP_COOLDOWN := 12.0
const LAMP_RADIUS := 74.0
const FLASH_RADIUS := 55.0
const CALL_COOLDOWN := 5.0
const CALL_INTERVAL := 0.25
const PENCIL_DAMAGE := 8
const PENCIL_INTERVAL := 0.72
const ORB_KNOCKBACK_TICKS := 13
const PENCIL_KNOCKBACK_TICKS := 15
const BLINK_VFX_SECONDS := 0.48
const BORROW_VFX_SECONDS := 0.9
const ERASER_INTERVAL := 0.85
const ERASE_DURATION := 1.42
const ERASE_HIT_TIME := 1.06

var spent := false
var phase_two := false
var attack_left := 0.0
var eraser_left := 0.0
var pencil_marks := 0
var lamp_left := 0.0
var lamp_cooldown := 0.0
var lamp_at := Vector2.ZERO
var flash_left := 0.0
var heal_fraction := 0.0
var call_cooldown := 0.0
var call_tier := 0
var summon_tier := 0
var call_remaining := 0
var call_next := 0.0
var call_pulse := 0.0
var mark_left := 0.0
var phase_lamp_next := 0.0
var phase_ink_next := 0.0
var phase_marks := 0
var phase_sealed := false
var revive_left := 0.0
var blink_left := 0.0
var blink_from := Vector2.ZERO
var blink_to := Vector2.ZERO
var borrow_left := 0.0
var borrow_name := ""
var borrow_target := Vector2.ZERO


func advance(delta: float) -> void:
	attack_left = maxf(0.0, attack_left - delta)
	eraser_left = maxf(0.0, eraser_left - delta)
	lamp_cooldown = maxf(0.0, lamp_cooldown - delta)
	call_cooldown = maxf(0.0, call_cooldown - delta)
	flash_left = maxf(0.0, flash_left - delta)
	call_pulse = maxf(0.0, call_pulse - delta)
	revive_left = maxf(0.0, revive_left - delta)
	blink_left = maxf(0.0, blink_left - delta)
	borrow_left = maxf(0.0, borrow_left - delta)


func borrow_lamp(at: Vector2) -> void:
	lamp_at = at
	lamp_left = LAMP_DURATION
	lamp_cooldown = LAMP_COOLDOWN


func call_spirit() -> void:
	call_tier = call_tier % 3 + 1
	summon_tier = call_tier
	call_remaining = 5 * call_tier
	call_next = 0.0
	call_cooldown = CALL_COOLDOWN
