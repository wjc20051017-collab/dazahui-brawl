extends RefCounted

const LIGHT_RADIUS := 74.0
const FLASH_RADIUS := 55.0
const LIGHT_SECONDS := 6.0
const DASH_DISTANCE := 48.0
const STUN_SECONDS := 0.75
const FLASH_SECONDS := 0.45
const HEAL_PER_SECOND := 1.5
const DAMAGE_SCALE := 0.80
const COOLDOWNS := [12.0, 7.0, 15.0]

var position := Vector2.ZERO
var light_left := 0.0
var flash_left := 0.0
var flash_position := Vector2.ZERO
var cooldowns := [0.0, 0.0, 0.0]


func advance(delta: float) -> void:
	light_left = maxf(light_left - delta, 0.0)
	flash_left = maxf(flash_left - delta, 0.0)
	for index in range(cooldowns.size()):
		cooldowns[index] = maxf(cooldowns[index] - delta, 0.0)


func covers(point: Vector2) -> bool:
	return light_left > 0.0 and position.distance_squared_to(point) <= LIGHT_RADIUS * LIGHT_RADIUS


func can_cast(skill: int) -> bool:
	return is_zero_approx(cooldowns[skill]) and (skill != 2 or light_left > 0.0)


func light(at: Vector2) -> void:
	position = at
	light_left = LIGHT_SECONDS
	cooldowns[0] = COOLDOWNS[0]


func carry(to: Vector2) -> void:
	if light_left > 0.0:
		position = to
	cooldowns[1] = COOLDOWNS[1]


func extinguish() -> void:
	flash_position = position
	flash_left = FLASH_SECONDS
	light_left = 0.0
	cooldowns[2] = COOLDOWNS[2]
