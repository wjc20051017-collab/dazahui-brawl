extends RefCounted

const BASE_HEALTH := 105
const BASE_DAMAGE := 8
const DUAL_DAMAGE := 12
const REACH := 50.0
const CONE := 0.53
const IMPACT_TICK := 8
const RECOVERY_TICKS := 29
const GROWTH_PER_HIT := 0.05
const SKILL_SECONDS := 10.0
const SKILL_COOLDOWN := 10.0
const FEAST_SCALE := 2.0
const SHIELD_FRACTION := 0.10
const RAGE_RADIUS := 44.0
const RAGE_DPS := 6
const RAGE_SPEED := 0.20
const FORM_SIZE := 3.0
const FORM_FRACTION := 0.20
const FORM_BONUS := 0.10
const LEECH := 0.05
const DROP_SECONDS := 0.52

var hits_taken := 0
var feast_left := 0.0
var feast_cooldown := 0.0
var feast_cast := false
var shield := 0
var rage_left := 0.0
var rage_cooldown := 0.0
var rage_cast := false
var rage_next := 0.0
var form := false
var drop_left := 0.0
var drop_target: WeakRef
var drop_at := Vector2.ZERO
var burst_left := 0.0
var swing_progress := 0.0
var swing_dual := false
var slash_left := 0.0
var slash_dual := false
var slash_at := Vector2.ZERO
var slash_heading := Vector2.RIGHT
var slash_reach := 0.0

static var _rage_sheets: Dictionary = {}
static var _form_sheet: Texture2D


func ready_for_form() -> bool:
	return feast_cast and rage_cast and not form


func visual_scale() -> float:
	return (1.0 + GROWTH_PER_HIT * hits_taken) * (FEAST_SCALE if feast_left > 0.0 else 1.0)


func attack_rate() -> float:
	return 1.0 + (RAGE_SPEED if rage_left > 0.0 else 0.0) + (FORM_BONUS if form else 0.0)


func attack_reach() -> float:
	return REACH * (1.0 + FORM_BONUS if form else 1.0)


func advance(delta: float) -> void:
	feast_cooldown = _tick(feast_cooldown, delta)
	rage_cooldown = _tick(rage_cooldown, delta)
	if feast_left > 0.0:
		feast_left = _tick(feast_left, delta)
		if feast_left == 0.0:
			shield = 0
			feast_cooldown = SKILL_COOLDOWN
	if rage_left > 0.0:
		rage_left = _tick(rage_left, delta)
		if rage_left == 0.0:
			rage_cooldown = SKILL_COOLDOWN


func _tick(left: float, delta: float) -> float:
	return left - delta if left > delta + 0.000001 else 0.0


static func rage_texture(source: Texture2D) -> Texture2D:
	if _rage_sheets.has(source):
		return _rage_sheets[source]
	var image := source.get_image()
	var skin := Color("#d8414a")
	for y in range(image.get_height()):
		if y % 40 < 8 or y % 40 > 18:
			continue
		for x in range(image.get_width()):
			var pixel := image.get_pixel(x, y)
			if pixel.a > 0.0 and pixel.r > 0.49 and pixel.r - pixel.g > 0.10 and pixel.g - pixel.b > 0.055:
				var red := pixel.lerp(skin, 0.64)
				red.a = pixel.a
				image.set_pixel(x, y, red)
	var result := ImageTexture.create_from_image(image)
	_rage_sheets[source] = result
	return result


static func form_texture(source: Texture2D) -> Texture2D:
	if _form_sheet != null:
		return _form_sheet
	var image := source.get_image()
	var shadow := Color("#761b3c")
	var steel := Color("#ff8d86")
	for y in range(image.get_height()):
		for x in range(image.get_width()):
			var pixel := image.get_pixel(x, y)
			if pixel.a > 0.0:
				var lit := shadow.lerp(steel, clampf(pixel.get_luminance() * 1.28, 0.0, 1.0))
				lit.a = pixel.a
				image.set_pixel(x, y, lit)
	_form_sheet = ImageTexture.create_from_image(image)
	return _form_sheet
