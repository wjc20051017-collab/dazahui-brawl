extends RefCounted

enum Cue { SLASH, THRUST, CROSS, IMPACT, WARD, GRACE, HEAL, BLINK, JUDGMENT }

const WARD_SECONDS := 10.0
const GRACE_SECONDS := 10.0
const TEAM_SPEED := 1.2
const SHIELD_SHARE := 0.2
const ORB_HEAL := 0.05
const GRACE_HEAL := 0.10
const ULTIMATE_DAMAGE := 0.20
const BLINK_COOLDOWN := 5.0
const BODY := 24.0
const FIELD_RADIUS := BODY * 7.5
const ORB_DAMAGE := 0
const BLADE_DAMAGE := 8
const CHARGE_THRESHOLD := 0.24
const WAVE_DEPTH := 12.0
const DROP_TIME := 0.85
const MOVE_SPEED := 145.0

var ward_cooldown := 0.0
var grace_left := 0.0
var grace_tick := 0.0
var blink_cooldown := 0.0
var attack_left := 0.0
var held := 0.0
var released_charge := 0.0
var combo := 0
var stance := false
var spent := false


static func wave_half_width(seconds: float) -> float:
	return 17.0 + 8.0 * sqrt(seconds) + seconds * 0.8
