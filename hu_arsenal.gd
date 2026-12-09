extends RefCounted

enum Weapon { SWORD, SABER, BOW, DAGGER }

const NAMES := ["剑", "刀", "弓", "匕首"]
const DAMAGE := [7, 11, 6, 4]
const REACH := [45.0, 58.0, 195.0, 34.0]
const WINDUP := [7, 11, 8, 4]
const RECOVERY := [25, 39, 34, 16]
const CONES := [0.64, 0.49, 1.0, 0.80]
const MOVE := [0.82, 0.53, 0.92, 1.0]
const SWAP_COOLDOWN := 3.0
const FOCUS_SECONDS := 10.0
const FOCUS_COOLDOWN := 15.0
const FOCUSED_SABER_DAMAGE := 14
const FOCUSED_SABER_RANGE := 73.0
const BOLT_DAMAGE := 3
const BOLT_STUN := 4.0
const BORROW_COUNT := 2

var weapon := Weapon.SWORD
var swap_left := 0.0
var focus_left := 0.0
var cooldown_left := 0.0
var copies := BORROW_COUNT
var swing_left := 0.0
var borrow_flash := 0.0
var spin_debts: Array[float] = []


func advance(delta: float) -> void:
	swap_left = _tick(swap_left, delta)
	cooldown_left = _tick(cooldown_left, delta)
	swing_left = _tick(swing_left, delta)
	borrow_flash = _tick(borrow_flash, delta)
	if focus_left > 0.0:
		focus_left = _tick(focus_left, delta)
		if focus_left == 0.0:
			cooldown_left = FOCUS_COOLDOWN


func swap() -> void:
	weapon = (weapon + 1) % NAMES.size()
	swap_left = SWAP_COOLDOWN


func attack_damage() -> int:
	if focus_left > 0.0:
		if weapon == Weapon.SWORD:
			return DAMAGE[weapon] * 2
		if weapon == Weapon.SABER:
			return FOCUSED_SABER_DAMAGE
	return DAMAGE[weapon]


func reach() -> float:
	return FOCUSED_SABER_RANGE if weapon == Weapon.SABER and focus_left > 0.0 else REACH[weapon]


func hit_tick() -> int:
	var tick: int = WINDUP[weapon]
	if focus_left > 0.0 and weapon in [Weapon.SWORD, Weapon.DAGGER]:
		return ceili(tick * 0.5)
	return tick


func end_tick() -> int:
	var tick: int = RECOVERY[weapon]
	if focus_left > 0.0:
		if weapon in [Weapon.SWORD, Weapon.DAGGER]:
			return ceili(tick * 0.5)
		if weapon == Weapon.SABER:
			return tick + 7
	return tick


func _tick(left: float, delta: float) -> float:
	return 0.0 if left <= delta + 0.000001 else left - delta
