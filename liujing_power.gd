extends RefCounted

const HEALTH := 100
const SLASH_DAMAGE := 7
const FLIGHT_DAMAGE := 9
const FLOW_DAMAGE := 6
const HOLD_TIME := 0.22
const FLIGHT_INTERVAL := 1.0
const SUMMON_COOLDOWN := 10.0
const COMPANION_HEALTH := 10
const MAX_COMPANIONS := 10
const COMPANION_HEAL := 0.15
const COMPANION_INTERVAL := 3.0
const COMPANION_DAMAGE := 0.02
const COMPANION_SLOW := 0.50
const SLOW_TIME := 2.0
const COMBO_COOLDOWN := 10.0
const COMBO_LENGTH := 5.0
const BEATS := [0.96, 2.46, 4.12]
const COMBO_DAMAGE := [0.04, 0.09, 0.15]
const FLOW_SPEED := 1.50
const FLOW_HEAL := 0.03
const BASIC_RECOVERY := 0.40
const WAVE_RECOVERY := 0.64

var summon_left := 0.0
var combo_left := 0.0
var attack_left := 0.0
var held_left := 0.0
var sword_target: WeakRef
var sword_age := 0.0
var sword_next := 0.0
var channeling := false
var flow := false
var used_ultimate := false
