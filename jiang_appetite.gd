extends RefCounted

const FEAST_SECONDS := 8.0
const FEAST_COOLDOWN := 12.0
const FEAST_HEAL := 0.12
const FOOD_COOLDOWN := 14.0
const HOLD_SECONDS := 0.22
const BUMP_DAMAGE := 8
const ROLL_SPEED := 0.10
const ROLL_HIT_FRACTION := 0.04
const FED_ROLL_SPEED := 0.15
const FED_ROLL_DAMAGE := 2
const ARMOR_DAMAGE_SCALE := 0.90
const ARMOR_HEAL := 0.23
const ARMOR_HIT := 0.08
const METEOR_HIT := 0.07
const METEOR_COOLDOWN := 0.70

var feast_left := 0.0
var cooldown_left := 0.0
var food_cooldown := 0.0
var rolling_feast := false
var armored := false
var held_for := 0.0
var rolling := false
var roll_contact := false
var armor_damage_fraction := 0.0
var strike_style := 0
var combo_left := 0.0
var strike_buffer := 0.0
var meteor_contact := false
var meteor_cooldown := 0.0
var roll_angle := 0.0


func eat() -> void:
	feast_left = FEAST_SECONDS
	rolling_feast = rolling


func body_scale() -> float:
	if feast_left <= 0.0:
		return 1.0
	return 1.40 if rolling and rolling_feast else 1.20


func advance(delta: float, max_health: int) -> int:
	combo_left = _countdown(combo_left, delta)
	strike_buffer = _countdown(strike_buffer, delta)
	meteor_cooldown = _countdown(meteor_cooldown, delta)
	food_cooldown = _countdown(food_cooldown, delta)
	if feast_left > 0.0:
		feast_left = _countdown(feast_left, delta)
		if feast_left == 0.0:
			cooldown_left = FEAST_COOLDOWN
			rolling_feast = false
			return roundi(max_health * FEAST_HEAL)
	else:
		cooldown_left = _countdown(cooldown_left, delta)
	return 0


func reduce_damage(amount: int) -> int:
	armor_damage_fraction += amount * (1.0 - ARMOR_DAMAGE_SCALE)
	var blocked := floori(armor_damage_fraction + 0.00001)
	armor_damage_fraction = maxf(armor_damage_fraction - blocked, 0.0)
	return amount - blocked


func _countdown(remaining: float, delta: float) -> float:
	return 0.0 if remaining <= delta + 0.000001 else remaining - delta
