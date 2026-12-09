extends Node2D

const ArenaCover := preload("res://arena_cover.gd")
const ArenaMaps := preload("res://arena_maps.gd")
const Lan := preload("res://lan_session.gd")
const Team := preload("res://team_session.gd")
const TeamHud := preload("res://team_hud.gd")
const LocalAI := preload("res://ai_server.gd")
const ArenaFloor := preload("res://arena_floor.gd")
const ARENA := ArenaCover.BOUNDS
const FIGHTER_SIZE := 24
const SPEED := 145.0
const ROUND_SECONDS := 120.0
const ATTACK_RANGE := 52.0
const ATTACK_DAMAGE := 20
const ATTACK_HALF_ANGLE := PI * 55.0 / 180.0
const WINDUP_TICKS := 6
const ACTIVE_TICKS := 3
const RECOVERY_TICKS := 10
const HITSTOP_TICKS := 3
const KNOCKBACK_TICKS := 4
const KNOCKBACK_PER_TICK := 3.0
const HIT_FLASH_SECONDS := 0.12
const SLASH_SECONDS := 0.18
const SPARK_SECONDS := 0.20
const INK_SPEED := 230.0
const LN_SKILL_RANGE := 220.0
const INK_DAMAGE := 2
const INK_HIT_RADIUS := 14.0
const INK_STAMP_SECONDS := 0.20
const INK_ACCENT := Color("#efb681")
const INK_OUTLINE := Color("#702f50")
const INK_ALLY := Color("#81ead0")
const LN_TEMPO_SECONDS := 2.5
const LN_TEMPO_CHANGE := 0.20
const LN_FOLD_FRACTION := 0.25
const LN_SKILL_COSTS := [3, 5, 7]
const LN_LOCK_RANGE := 240.0
const LN_ATTACK_END_TICK := 29
const LX_ATTACK_DAMAGE := 6
const LX_ATTACK_END_TICK := 35
const LX_WAVE_RANGE := 175.0
const LX_WAVE_SPEED := 290.0
const LX_WAVE_HIT_RADIUS := 14.0
const LX_WAVE_COVER_RADIUS := 9.0
const CpuPilot := preload("res://cpu_pilot.gd")
const LX_LANTERN := Color("#ffd487")
const LX_WAVE_SHAPE := [
	Vector2(-8, -20), Vector2(0, -18), Vector2(7, -12), Vector2(11, -5),
	Vector2(12, 0), Vector2(11, 5), Vector2(7, 12), Vector2(0, 18), Vector2(-8, 20),
	Vector2(-4, 14), Vector2(0, 8), Vector2(2, 0), Vector2(0, -8), Vector2(-4, -14),
]
const LX_WAVE_CONTACTS := [Vector2(7, 0), Vector2(1, -13), Vector2(1, 13)]
const BLUE_SKILLS: Array[StringName] = [&"p1_skill_1", &"p1_skill_2", &"p1_skill_3"]
const BLUE_MOVEMENT: Array[StringName] = [&"p1_left", &"p1_right", &"p1_up", &"p1_down"]
const ORANGE_SKILLS: Array[StringName] = [&"p2_skill_1", &"p2_skill_2", &"p2_skill_3"]
const DUMMY_REPAIR_SECONDS := 0.8
const TITLE_SCENE := "res://title_screen.tscn"
const CharacterRoster := preload("res://character_roster.gd")
const TRAINING_DUMMY := preload("res://art/training-dummy.png")
const BLUE_SLASH := preload("res://art/slash.png")
const ORANGE_SLASH := preload("res://art/slash-orange.png")
const HIT_SPARK := preload("res://art/hit.png")
const HealthMeter := preload("res://health_meter.gd")
const RiftRecall := preload("res://rift_recall.gd")
const LanternWard := preload("res://lantern_ward.gd")
const JiangAppetite := preload("res://jiang_appetite.gd")
const WkingPower := preload("res://wking_power.gd")
const WkingEffects := preload("res://wking_effects.gd")
const CombatFeedback := preload("res://combat_feedback.gd")
const FantasyPower := preload("res://fantasy_power.gd")
const FantasyCombat := preload("res://fantasy_combat.gd")
const FantasyEffects := preload("res://fantasy_effects.gd")
const LiujingPower := preload("res://liujing_power.gd")
const LiujingCombat := preload("res://liujing_combat.gd")
const LiujingEffects := preload("res://liujing_effects.gd")
const ReaperPower := preload("res://reaper_power.gd")
const ReaperCombat := preload("res://reaper_combat.gd")
const ReaperEffects := preload("res://reaper_effects.gd")
const WillowPower := preload("res://willow_power.gd")
const WillowCombat := preload("res://willow_combat.gd")
const WillowEffects := preload("res://willow_effects.gd")
const WuPower := preload("res://wu_power.gd")
const WuCombat := preload("res://wu_combat.gd")
const WuEffects := preload("res://wu_effects.gd")
const RxPower := preload("res://rx_power.gd")
const RxCombat := preload("res://rx_combat.gd")
const AtienCombat := preload("res://atien_combat.gd")
const AtienEffects := preload("res://atien_effects.gd")
const WorkshopCombat := preload("res://workshop/workshop_combat.gd")
const RxEffects := preload("res://rx_effects.gd")
const WeaponPose := preload("res://weapon_pose.gd")
const LIUJING_COMPANION := preload("res://art/liujing-companion-chibi.png")
const SongAxe := preload("res://song_axe.gd")
const SongEffects := preload("res://song_effects.gd")
const WangBlade := preload("res://wang_blade.gd")
const WangEffects := preload("res://wang_effects.gd")
const ChenMagic := preload("res://chen_magic.gd")
const ChenEffects := preload("res://chen_effects.gd")
const HuArsenal := preload("res://hu_arsenal.gd")
const HuEffects := preload("res://hu_effects.gd")
const Cao := preload("res://cao_combat.gd")
const DormLeader := preload("res://dorm_leader.gd")
const DormEffects := preload("res://dorm_effects.gd")
const DORM_ARMOR := preload("res://art/jiang-armor-sprites.png")
const HU_TRAINING_TARGETS := [CharacterRoster.LN, CharacterRoster.LX, CharacterRoster.JIANG,
	CharacterRoster.SONG, CharacterRoster.WANG, CharacterRoster.CHEN, CharacterRoster.WKING, CharacterRoster.CAO,
	CharacterRoster.DORM, CharacterRoster.REAPER, CharacterRoster.WILLOW, CharacterRoster.WU, CharacterRoster.RX,
	CharacterRoster.ATIEN]
const WKING_LX := preload("res://art/lx-sprites.png")
const WKING_LN := preload("res://art/ln-sprites.png")
const JIANG_CURL := preload("res://art/jiang-curl.png")
const ARMOR_STRIKE_IMPACT_TICKS := [5, 8]
const ARMOR_STRIKE_END_TICKS := [17, 23]
const METEOR_SPEED_BONUS := 0.18
const JIANG_IMPACT_SECONDS := 0.24
const JIANG_IMPACT_COLOR := Color("#ffc17e")
const METEOR_SPIKES := 8
const FOOD_SECONDS := 12.0
const FOOD_PICKUP_RADIUS := 17.0
const FOOD_COLORS := [Color("#f09860"), Color("#f3d17e"), Color("#8fcb78")]
const INK := Color("#e8edf9")
const MUTED := Color("#a6b4ca")
const BLUE := Color("#56baff")
const ORANGE := Color("#ff975e")
const DUMMY_TINT := Color("#e5bb7f")

enum InkEffect { STAMP, TEMPO, SEAL, FOLD }
enum JiangHit { BUMP, ROLL, JAB, HOOK, METEOR }
enum WkingWeapon { ORB, PENCIL, ERASER }


class Fighter:
	var team_slot := -1
	var position: Vector2
	var color: Color
	var facing: Vector2
	var body_sheet: Texture2D
	var frame_size := Vector2(16, 28)
	var directional := false
	var uses_ink := false
	var uses_lantern := false
	var is_jiang := false
	var appetite: JiangAppetite
	var wking: WkingPower
	var fantasy: FantasyPower
	var liujing: LiujingPower
	var reaper: ReaperPower
	var willow: WillowPower
	var wu: WuPower
	var rx: RxPower
	var atien: AtienCombat.Power
	var atien_unit: AtienCombat.Unit
	var atien_slow := 0.0
	var atien_heal_fraction := 0.0
	var workshop: WorkshopCombat.Kit
	var workshop_slow_left := 0.0
	var workshop_slow_scale := 1.0
	var wu_clone_kind := WuPower.Clone.NONE
	var wu_clone_target: WeakRef
	var wu_clone_windup := 0.0
	var wu_clone_recovery := 0.0
	var wu_clone_enchant := 0.0
	var liujing_companion := false
	var liujing_companion_next := 0.0
	var liujing_slow_left := 0.0
	var liujing_domain := 0
	var fantasy_boost := 0.0
	var fantasy_shield := 0
	var fantasy_attack_fraction := 0.0
	var song: SongAxe
	var wang: WangBlade
	var chen: ChenMagic
	var hu: HuArsenal
	var dorm: DormLeader
	var summon_owner: Fighter
	var summon_age := -1.0
	var summon_skill_left := 0.0
	var summon_skill_slot := 0
	var summon_attack := false
	var summon_hold := false
	var half_damage := false
	var half_damage_remainder := 0
	var cao: Cao
	var cao_owner: Fighter
	var cao_clone_left := 0.0
	var cao_clone_recovery := 0.0
	var cao_retreat := 0.0
	var character_id: StringName
	var frost_left := 0.0
	var deep_frost_left := 0.0
	var frozen_left := 0.0
	var wang_owner: Fighter
	var wang_age := 0.0
	var wang_kick_left := 0.0
	var wang_has_kicked := false
	var wang_down_left := 0.0
	var wang_kick_flash := 0.0
	var cover_hit_left := 0.0
	var song_owner: Fighter
	var song_slot := -1
	var erased := false
	var wking_flash_left := 0.0
	var feedback_left := 0.0
	var feedback_strength := 0.0
	var feedback_heading := Vector2.RIGHT
	var feedback_tint := Color.WHITE
	var feedback_ranged := false
	var transform_left := 0.0
	var food_position := Vector2.ZERO
	var food_left := 0.0
	var food_kind := 0
	var meal_left := 0.0
	var meal_kind := 0
	var impact_left := 0.0
	var impact_at := Vector2.ZERO
	var impact_direction := Vector2.RIGHT
	var impact_strength := 0
	var slash_sheet: Texture2D
	var flip_x: bool
	var max_health := 100
	var health := max_health
	var attack_tick := -1
	var swing_connected := false
	var knockback := Vector2.ZERO
	var knockback_ticks := 0
	var hit_flash := 0.0
	var pose_time := 0.0
	var walking := false
	var slash_time := 0.0
	var spark_time := 0.0
	var spark_direction := Vector2.RIGHT
	var recall := RiftRecall.new()
	var lantern := LanternWard.new()
	var lantern_heal := 0.0
	var stun_left := 0.0
	var ink_marks := 0
	var ink_seal := false
	var tempo_left := 0.0
	var tempo_scale := 1.0
	var ink_allied := false
	var ink_effect := InkEffect.STAMP
	var ink_effect_duration := INK_STAMP_SECONDS
	var ink_stamp_left := 0.0

	func _init(spawn: Vector2, tint: Color, direction: Vector2,
			body: Texture2D, slash: Texture2D) -> void:
		position = spawn
		color = tint
		facing = direction
		flip_x = direction.x < 0.0
		body_sheet = body
		slash_sheet = slash


class InkShot:
	var owner: Fighter
	var target: Fighter
	var position: Vector2
	var aim: Vector2

	func _init(source: Fighter, locked_target: Fighter, fallback := Vector2.ZERO) -> void:
		owner = source
		target = locked_target
		aim = fallback
		if target == null:
			position = source.position
			return
		position = source.position + source.facing * 12.0


class LightWave:
	var owner: Fighter
	var position: Vector2
	var direction: Vector2
	var remaining := LX_WAVE_RANGE - 12.0

	func _init(source: Fighter) -> void:
		owner = source
		direction = source.facing
		position = source.position + direction * 12.0


class WkingShot:
	var owner: Fighter
	var target: Fighter
	var kind: WkingWeapon
	var position: Vector2
	var direction: Vector2
	var life := 2.8
	var trail: Array[Vector2] = []
	var trail_clock := 0.0

	func _init(source: Fighter, opponent: Fighter, weapon: WkingWeapon) -> void:
		owner = source
		target = opponent
		kind = weapon
		direction = source.facing
		position = source.position + direction * 11.0


class FlyingAxe:
	var owner: Fighter
	var target: Fighter
	var position: Vector2
	var direction: Vector2
	var reach: float
	var damage: int
	var rotation: float

	func _init(fighter: Fighter, opponent: Fighter) -> void:
		owner = fighter
		target = opponent
		position = fighter.position + fighter.facing * 9.0
		direction = fighter.facing
		reach = fighter.song.reach()
		damage = maxi(1, roundi(fighter.song.thrown_damage() / (3.0 if fighter.song_owner != null else 1.0)))
		rotation = direction.angle()


class ChenSpell:
	var owner: Fighter
	var opponent: Fighter
	var position: Vector2
	var direction: Vector2
	var fire: bool
	var giant: bool
	var boost: bool
	var damage: int
	var life := 1.35
	var radius: float

	func _init(source: Fighter, target: Fighter, is_fire: bool) -> void:
		owner = source
		opponent = target
		direction = source.facing
		giant = source.chen.giant_left > 0.0
		boost = source.chen.boost_left > 0.0
		position = source.position + direction * (24.0 if giant else 10.0)
		fire = is_fire
		damage = source.chen.fire_damage() if fire else (ChenMagic.PILLAR_DAMAGE if giant else ChenMagic.ICE_DAMAGE)
		radius = 13.0 if giant else (7.0 if fire and boost else 5.0)


class HuArrow:
	var owner: Fighter
	var opponent: Fighter
	var position: Vector2
	var direction: Vector2
	var remaining: float = HuArsenal.REACH[HuArsenal.Weapon.BOW] - 10.0
	var bolt: bool

	func _init(source: Fighter, target: Fighter, is_bolt: bool) -> void:
		owner = source
		opponent = target
		direction = source.facing
		position = source.position + direction * 10.0
		bolt = is_bolt
		if source.dorm != null and source.dorm.form:
			remaining = HuArsenal.REACH[HuArsenal.Weapon.BOW] * (1.0 + DormLeader.FORM_BONUS) - 10.0


@export var training_mode := false
@export var online_mode := false
@export var team_online := false
@export var versus_cpu := false
@export_range(0, 3) var cpu_difficulty := 0
@export var blue_character_id: StringName = CharacterRoster.LN
@export var orange_character_id: StringName = CharacterRoster.LX

var p1: Fighter
var p2: Fighter
@onready var lan_session := get_node("/root/LanSession") as Lan
@onready var team_session := get_node_or_null("/root/TeamSession") as Team
var team_players: Array[Fighter] = []
var team_camera: Camera2D
var team_hud: TeamHud
var duel_camera: Camera2D
var duel_layer: CanvasLayer
var duel_hud: Node2D
var local_ai: LocalAI
var local_ai_attack := -1
var cpu := CpuPilot.new()
var previous_cpu_character: StringName
var battle_rng := RandomNumberGenerator.new()
var map_rng := RandomNumberGenerator.new()
var online_input := PackedInt32Array([0, 0, 0, 0])
var online_summon_presses := 0
var online_wait_seconds := 0.0
var online_round := 0
var rematch_ready := [false, false]
var time_left := ROUND_SECONDS
var hitstop_ticks := 0
var round_over := false
var outcome := ""
var hud_font := SystemFont.new()
var blue_meter: HealthMeter
var orange_meter: HealthMeter
var dummy_repair_left := 0.0
var ink_shots: Array[InkShot] = []
var light_waves: Array[LightWave] = []
var training_ally := false
var jiang_hits: Array[Dictionary] = []
var dorm_swings: Array[Dictionary] = []
var dorm_contacts: Array[DormEffects.Contact] = []
var dorm_shake_left := 0.0
var dorm_shake_duration := 0.0
var dorm_shake_strength := 0.0
var dorm_shake_heading := Vector2.RIGHT
var dorm_shake_offset := Vector2.ZERO
var return_button: Button
var wking_shots: Array[WkingShot] = []
var song_clones: Array[Fighter] = []
var wang_clones: Array[Fighter] = []
var wang_swings: Array[Dictionary] = []
var cover := ArenaCover.new()
var chen_spells: Array[ChenSpell] = []
var chen_bursts: Array[Dictionary] = []
var hu_arrows: Array[HuArrow] = []
var hu_swings: Array[Dictionary] = []
var hu_training_target := 0
var cao_shots: Array[Cao.Shot] = []
var cao_clones: Array[Fighter] = []
var cao_swings: Array[Dictionary] = []
var royal_allies: Array[Fighter] = []
var royal_candidates: Array[StringName] = []
var royal_summon_presses := 0
var flying_axes: Array[FlyingAxe] = []
var song_hits: Array[Dictionary] = []
var erase_target: Fighter
var erase_elapsed := 0.0
var erase_overlay := Node2D.new()
var light_contact_audio: AudioStreamPlayer
var heavy_contact_audio: AudioStreamPlayer
var fantasy_combat := FantasyCombat.new()
var liujing_combat := LiujingCombat.new()
var reaper_combat := ReaperCombat.new()
var willow_combat := WillowCombat.new()
var wu_combat := WuCombat.new()
var rx_combat := RxCombat.new()
var atien_combat := AtienCombat.new()
var workshop_combat := WorkshopCombat.new()


func _ready() -> void:
	battle_rng.randomize()
	map_rng.randomize()
	light_contact_audio = _make_contact_audio(false)
	heavy_contact_audio = _make_contact_audio(true)
	hud_font.font_names = PackedStringArray(["Microsoft YaHei UI", "Microsoft YaHei", "SimHei"])
	_bind_key(&"p1_left", KEY_A)
	_bind_key(&"p1_right", KEY_D)
	_bind_key(&"p1_up", KEY_W)
	_bind_key(&"p1_down", KEY_S)
	_bind_key(&"p1_attack", KEY_J)
	_bind_key(BLUE_SKILLS[0], KEY_U)
	_bind_key(BLUE_SKILLS[1], KEY_I)
	_bind_key(BLUE_SKILLS[2], KEY_O)
	_bind_key(&"p2_left", KEY_LEFT)
	_bind_key(&"p2_right", KEY_RIGHT)
	_bind_key(&"p2_up", KEY_UP)
	_bind_key(&"p2_down", KEY_DOWN)
	_bind_key(&"p2_attack", KEY_KP_0)
	_bind_key(&"atien_ride", KEY_F)
	_bind_key(&"atien_ride_orange", KEY_KP_4)
	_bind_key(ORANGE_SKILLS[0], KEY_KP_1)
	_bind_key(ORANGE_SKILLS[1], KEY_KP_2)
	_bind_key(ORANGE_SKILLS[2], KEY_KP_3)
	_bind_key(&"training_target", KEY_T)
	_bind_key(&"wking_summon", KEY_Y)
	_bind_key(&"wking_borrow", KEY_P)
	_bind_key(&"wking_blink", KEY_K)
	for character in CharacterRoster.CHARACTERS:
		if character.id != CharacterRoster.WKING:
			royal_candidates.append(character.id)
	_bind_key(&"round_restart", KEY_R)
	if not team_online:
		_setup_duel_view()
	var blue_entry := CharacterRoster.entry(blue_character_id)
	var blue_name: String = blue_entry.short_name if blue_character_id in [CharacterRoster.FANTASY, CharacterRoster.REAPER] else blue_entry.name
	blue_meter = _add_meter("BlueMeter", "蓝方  " + blue_name, BLUE,
		blue_entry.body, Vector2(18, 8), false, CharacterRoster.icon_region(blue_entry))
	blue_meter.points_mode = blue_character_id in [CharacterRoster.DORM, CharacterRoster.FANTASY, CharacterRoster.LIUJING,
		CharacterRoster.REAPER, CharacterRoster.WILLOW, CharacterRoster.WU, CharacterRoster.RX, CharacterRoster.ATIEN]
	if team_online:
		_setup_team_view()
	elif training_mode:
		orange_meter = _add_meter("OrangeMeter", "假人", DUMMY_TINT, TRAINING_DUMMY, Vector2(374, 8), true)
	else:
		var orange_entry := CharacterRoster.entry(orange_character_id)
		var orange_label := "人机  " if versus_cpu else "橙方  "
		var orange_name: String = orange_entry.short_name if orange_character_id in [CharacterRoster.FANTASY, CharacterRoster.REAPER] else orange_entry.name
		orange_meter = _add_meter("OrangeMeter", orange_label + orange_name,
			ORANGE, orange_entry.body, Vector2(374, 8), true, CharacterRoster.icon_region(orange_entry))
	if not team_online:
		orange_meter.points_mode = not training_mode and orange_character_id in [CharacterRoster.DORM, CharacterRoster.FANTASY,
			CharacterRoster.LIUJING, CharacterRoster.REAPER, CharacterRoster.WILLOW, CharacterRoster.WU, CharacterRoster.RX,
			CharacterRoster.ATIEN]
		_add_menu_button()
	erase_overlay.z_index = 20
	erase_overlay.draw.connect(_draw_erase_overlay)
	var erase_layer := CanvasLayer.new()
	erase_layer.layer = 2
	add_child(erase_layer)
	erase_layer.add_child(erase_overlay)
	_start_round()
	if team_online:
		team_session.arena_ready()
	elif online_mode:
		lan_session.arena_ready()
	elif training_mode and p1.uses_lantern:
		var server := get_node_or_null("/root/AIServer") as LocalAI
		if server != null and server.start(_local_ai_state):
			local_ai = server


func _exit_tree() -> void:
	if is_instance_valid(light_contact_audio):
		light_contact_audio.stop()
	if is_instance_valid(heavy_contact_audio):
		heavy_contact_audio.stop()
	if is_instance_valid(local_ai):
		local_ai.stop()


func _make_contact_audio(heavy: bool) -> AudioStreamPlayer:
	var player := AudioStreamPlayer.new()
	player.stream = CombatFeedback.sound(heavy)
	player.volume_db = -16.0 if heavy else -21.0
	player.max_polyphony = 3
	add_child(player)
	return player


func _local_ai_state() -> Dictionary:
	return {
		"mode": "training",
		"physics_frame": Engine.get_physics_frames(),
		"round_time_remaining": null,
		"units": [_local_ai_unit(p1, "LX"), _local_ai_unit(p2, "dummy")],
		"dummy_is_ally": training_ally,
		"lantern": {
			"position": [p1.lantern.position.x, p1.lantern.position.y],
			"light_remaining": p1.lantern.light_left,
			"flash_remaining": p1.lantern.flash_left,
		},
	}


func _local_ai_unit(fighter: Fighter, id: String) -> Dictionary:
	var cooldowns := {}
	if fighter.uses_lantern:
		for skill in range(LocalAI.SKILLS.size()):
			cooldowns[LocalAI.SKILLS[skill]] = fighter.lantern.cooldowns[skill]
	return {
		"id": id,
		"position": [fighter.position.x, fighter.position.y],
		"facing": [fighter.facing.x, fighter.facing.y],
		"health": fighter.health,
		"max_health": fighter.max_health,
		"cooldowns": cooldowns,
		"attack_active": fighter.attack_tick >= 0,
		"buffs": {"lantern_protection": _protected_by_lantern(fighter)},
		"stun_remaining": fighter.stun_left,
		"knockback_ticks": fighter.knockback_ticks,
	}


func _add_menu_button() -> void:
	var button := Button.new()
	button.name = "ReturnToMenu"
	button.text = "联机大厅  Esc" if online_mode else "主界面  Esc"
	button.position = Vector2(270, 327)
	button.size = Vector2(100, 24)
	button.z_index = 1
	button.focus_mode = Control.FOCUS_NONE
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.add_theme_font_override("font", hud_font)
	button.add_theme_font_size_override("font_size", 12)
	button.add_theme_color_override("font_color", MUTED)
	button.pressed.connect(_return_to_menu)
	duel_layer.add_child(button)
	return_button = button


func _setup_duel_view() -> void:
	duel_layer = CanvasLayer.new()
	add_child(duel_layer)
	duel_hud = Node2D.new()
	duel_hud.draw.connect(_draw_duel_hud)
	duel_layer.add_child(duel_hud)
	if not training_mode:
		duel_camera = Camera2D.new()
		add_child(duel_camera)


func _setup_team_view() -> void:
	blue_meter.hide()
	$Arena.team_map = true
	var limits := ArenaCover.TEAM_BOUNDS.grow(12)
	team_camera = Camera2D.new()
	team_camera.limit_left = int(limits.position.x)
	team_camera.limit_top = int(limits.position.y)
	team_camera.limit_right = int(limits.end.x)
	team_camera.limit_bottom = int(limits.end.y)
	add_child(team_camera)
	var layer := CanvasLayer.new()
	add_child(layer)
	team_hud = TeamHud.new()
	team_hud.battle = self
	team_hud.hud_font = hud_font
	layer.add_child(team_hud)
	var button := Button.new()
	button.text = "退出  Esc"
	button.position = Vector2(528, 338)
	button.size = Vector2(94, 20)
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_override("font", hud_font)
	button.add_theme_font_size_override("font_size", 11)
	button.pressed.connect(_return_to_menu)
	layer.add_child(button)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"wking_summon") and not round_over:
		if team_online or online_mode:
			var fighter := team_players[team_session.slot] if team_online else (p1 if lan_session.is_host else p2)
			if fighter.wking != null:
				online_summon_presses += 1
				get_viewport().set_input_as_handled()
		elif p1.wking != null or p2.wking != null:
			royal_summon_presses += 1
			get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed(&"ui_cancel") and not event.is_echo():
		get_viewport().set_input_as_handled()
		_return_to_menu()


func _return_to_menu() -> void:
	if team_online:
		team_session.leave("已退出组队对战。")
	elif online_mode:
		lan_session.leave("已退出联机对战。")
	else:
		get_tree().change_scene_to_file(TITLE_SCENE)


func _add_meter(node_name: String, team_label: String, tint: Color, portrait: Texture2D,
		placement: Vector2, right_side: bool, portrait_region := Rect2(0, 0, 16, 28)) -> HealthMeter:
	var meter := HealthMeter.new()
	meter.name = node_name
	meter.position = placement
	meter.z_index = 1
	meter.setup(team_label, tint, portrait, hud_font, right_side, portrait_region)
	var layer: Node = duel_layer if duel_layer != null else self
	layer.add_child(meter)
	return meter


func _process(delta: float) -> void:
	if team_online:
		var watched := _team_view_fighter()
		var domain := liujing_combat.domain_for(watched)
		team_camera.position = watched.position.round() if domain == null else cover.bounds.get_center()
		team_hud.queue_redraw()
	else:
		blue_meter.sync(p1.health, p1.max_health, delta)
		orange_meter.sync(p2.health, p2.max_health, delta)
		duel_hud.queue_redraw()
	if dorm_shake_left > 0.0:
		dorm_shake_left = maxf(0.0, dorm_shake_left - delta)
		var envelope := dorm_shake_left / dorm_shake_duration
		var elapsed := dorm_shake_duration - dorm_shake_left
		var along := dorm_shake_heading * cos(elapsed * 106.0)
		var across := dorm_shake_heading.orthogonal() * sin(elapsed * 83.0) * 0.48
		_set_dorm_shake_offset(((along + across) * dorm_shake_strength * envelope * envelope).round())


func _team_view_fighter() -> Fighter:
	var local := team_players[team_session.slot]
	if local.health == 0:
		for fighter in team_players:
			if fighter.health > 0 and _same_team(fighter, local):
				return fighter
	return local


func _start_dorm_shake(heading: Vector2, strength: float, duration: float) -> void:
	if dorm_shake_left > 0.0 and strength < dorm_shake_strength * dorm_shake_left / dorm_shake_duration:
		return
	dorm_shake_left = duration
	dorm_shake_duration = duration
	dorm_shake_strength = strength
	dorm_shake_heading = heading
	_set_dorm_shake_offset((heading * strength).round())


func _set_dorm_shake_offset(offset: Vector2) -> void:
	var change := offset - dorm_shake_offset
	if change == Vector2.ZERO:
		return
	dorm_shake_offset = offset
	if team_online:
		team_camera.offset = offset
	elif duel_camera != null:
		duel_camera.offset = offset / duel_camera.zoom.x
	else:
		position += change
	queue_redraw()


func _bind_key(action: StringName, key: Key) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	var event := InputEventKey.new()
	event.physical_keycode = key
	if not InputMap.action_has_event(action, event):
		InputMap.action_add_event(action, event)


func _start_round() -> void:
	fantasy_combat.reset()
	liujing_combat.reset()
	reaper_combat.reset()
	willow_combat.reset()
	wu_combat.reset()
	rx_combat.reset()
	atien_combat.reset()
	workshop_combat.reset()
	$Arena.set_fantasy_realm(false)
	$Arena.set_liujing_realm(false)
	if versus_cpu:
		orange_character_id = CpuPilot.opponent(battle_rng, blue_character_id, previous_cpu_character)
		previous_cpu_character = orange_character_id
		cpu.reset(cpu_difficulty, battle_rng)
		var opponent := CharacterRoster.entry(orange_character_id)
		orange_meter.set_team_label("人机  " + opponent.get("short_name", opponent.name))
		orange_meter.set_portrait(opponent.body, CharacterRoster.icon_region(opponent))
	if team_online or online_mode:
		var seed_value := team_session.match_seed if team_online else lan_session.match_seed
		battle_rng.seed = seed_value + online_round
		if online_round == 0:
			map_rng.seed = seed_value ^ 0x4a3e5d
		online_round += 1
		rematch_ready.resize(team_session.player_count if team_online else 2)
		rematch_ready.fill(false)
	var next_map := -1 if training_mode else ArenaMaps.draw_number(map_rng, cover.map_id)
	cover.reset(team_online, next_map)
	$Arena.set_layout(cover.map_id, cover.bounds)
	if duel_camera != null:
		var fit := minf(608.0 / cover.bounds.size.x, 254.0 / cover.bounds.size.y)
		duel_camera.zoom = Vector2.ONE * fit
		duel_camera.position = cover.bounds.get_center() - Vector2(0.0, 10.0 / fit)
	dorm_contacts.clear()
	dorm_shake_left = 0.0
	_set_dorm_shake_offset(Vector2.ZERO)
	royal_allies.clear()
	royal_summon_presses = 0
	cao_shots.clear()
	cao_clones.clear()
	cao_swings.clear()
	chen_spells.clear()
	chen_bursts.clear()
	hu_arrows.clear()
	hu_swings.clear()
	ink_shots.clear()
	light_waves.clear()
	jiang_hits.clear()
	dorm_swings.clear()
	wking_shots.clear()
	flying_axes.clear()
	song_clones.clear()
	wang_clones.clear()
	wang_swings.clear()
	song_hits.clear()
	erase_target = null
	erase_elapsed = 0.0
	erase_overlay.queue_redraw()
	if team_online:
		_spawn_team_players()
	else:
		var spawn := Vector2(168, 190) if training_mode else ArenaMaps.spawn(cover.bounds, 0, 1)
		p1 = _make_fighter(spawn, BLUE, Vector2.RIGHT, BLUE_SLASH, blue_character_id)
		if training_mode:
			p2 = Fighter.new(Vector2(328, 190), DUMMY_TINT, Vector2.LEFT, TRAINING_DUMMY, ORANGE_SLASH)
			if training_ally:
				p2.health = roundi(p2.max_health * 0.5)
			orange_meter.set_team_label("友方假人" if training_ally else "假人")
		else:
			p2 = _make_fighter(ArenaMaps.spawn(cover.bounds, 1, 1), ORANGE, Vector2.LEFT, ORANGE_SLASH, orange_character_id)
		if p1.is_jiang:
			_update_jiang_outfit(p1)
		if p2.is_jiang:
			_update_jiang_outfit(p2)
		blue_meter.reset(p1.health, p1.max_health)
		orange_meter.reset(p2.health, p2.max_health)
	time_left = ROUND_SECONDS
	dummy_repair_left = 0.0
	hitstop_ticks = 0
	round_over = false
	outcome = ""
	queue_redraw()


func _spawn_team_players() -> void:
	team_players.clear()
	var side_count: int = team_session.team_size
	for seat in range(team_session.player_count):
		var blue := seat < side_count
		var spawn := ArenaMaps.spawn(cover.bounds, seat, side_count)
		var fighter := _make_fighter(spawn, BLUE if blue else ORANGE,
			Vector2.RIGHT if blue else Vector2.LEFT, BLUE_SLASH if blue else ORANGE_SLASH,
			StringName(team_session.picks[seat]))
		fighter.team_slot = seat
		team_players.append(fighter)
	p1 = team_players[0]
	p2 = team_players[team_session.team_size]
	team_camera.position = team_players[team_session.slot].position
	team_camera.reset_smoothing()


func _make_fighter(spawn: Vector2, team: Color, facing: Vector2, slash: Texture2D,
		character_id: StringName) -> Fighter:
	var character := CharacterRoster.entry(character_id)
	var fighter := Fighter.new(spawn, team, facing, character.body, slash)
	fighter.character_id = character.id
	fighter.frame_size = character.get("frame_size", fighter.frame_size)
	fighter.directional = character.get("directional", false)
	fighter.uses_ink = character.id == CharacterRoster.LN
	fighter.uses_lantern = character.id == CharacterRoster.LX
	fighter.is_jiang = character.id == CharacterRoster.JIANG
	if character.has("moves"):
		fighter.workshop = WorkshopCombat.Kit.new(character)
	if fighter.is_jiang:
		fighter.appetite = JiangAppetite.new()
	if character.id == CharacterRoster.WKING:
		fighter.wking = WkingPower.new()
	if character.id == CharacterRoster.FANTASY:
		fighter.fantasy = FantasyPower.new()
	if character.id == CharacterRoster.LIUJING:
		fighter.liujing = LiujingPower.new()
	if character.id == CharacterRoster.REAPER:
		fighter.reaper = ReaperPower.new()
	if character.id == CharacterRoster.WILLOW:
		fighter.willow = WillowPower.new()
	if character.id == CharacterRoster.WU:
		fighter.wu = WuPower.new()
	if character.id == CharacterRoster.RX:
		fighter.rx = RxPower.new()
	if character.id == CharacterRoster.ATIEN:
		fighter.atien = AtienCombat.Power.new()
	if character.id == CharacterRoster.SONG:
		fighter.song = SongAxe.new()
	if character.id == CharacterRoster.WANG:
		fighter.wang = WangBlade.new()
	if character.id == CharacterRoster.CHEN:
		fighter.chen = ChenMagic.new()
	if character.id == CharacterRoster.HU:
		fighter.hu = HuArsenal.new()
	if character.id == CharacterRoster.CAO:
		fighter.cao = Cao.new()
	if character.id == CharacterRoster.DORM:
		fighter.dorm = DormLeader.new()
	fighter.max_health = character.get("max_health", fighter.max_health)
	fighter.health = fighter.max_health
	return fighter


func _update_jiang_outfit(fighter: Fighter) -> void:
	var character := CharacterRoster.entry(CharacterRoster.JIANG)
	fighter.body_sheet = character.armor_body if fighter.appetite.armored else character.body
	if team_online or fighter.summon_owner != null:
		return
	var meter := blue_meter if fighter == p1 else orange_meter
	meter.set_portrait(fighter.body_sheet)


func _physics_process(delta: float) -> void:
	var local_action := local_ai.take_action() if local_ai != null else {}
	if team_online or online_mode:
		var held := 0
		for index in range(BLUE_MOVEMENT.size()):
			if Input.is_action_pressed(BLUE_MOVEMENT[index]):
				held |= 1 << index
		if Input.is_action_pressed(&"p1_attack"):
			held |= Lan.ATTACK_HELD
		if Input.is_action_pressed(BLUE_SKILLS[0]):
			held |= Lan.FIRST_SKILL_HELD
		var pressed := Lan.ATTACK_PRESSED if Input.is_action_just_pressed(&"p1_attack") else 0
		for index in range(BLUE_SKILLS.size()):
			if Input.is_action_just_pressed(BLUE_SKILLS[index]):
				pressed |= Lan.FIRST_SKILL << index
		if Input.is_action_just_pressed(&"wking_borrow"):
			pressed |= Lan.WKING_BORROW
		if Input.is_action_just_pressed(&"wking_blink"):
			pressed |= Lan.WKING_BLINK
		if Input.is_action_just_pressed(&"atien_ride"):
			pressed |= Lan.ATIEN_RIDE
		if round_over and Input.is_action_just_pressed(&"round_restart"):
			pressed |= Lan.RESTART
		var next := team_session.exchange(held, pressed, online_summon_presses) if team_online else lan_session.exchange(held, pressed, online_summon_presses)
		online_summon_presses = 0
		if next.is_empty():
			online_wait_seconds += delta
			queue_redraw()
			return
		online_wait_seconds = 0.0
		online_input = next
		delta = Lan.FRAME_SECONDS
	cover.advance(delta)
	for index in range(dorm_contacts.size() - 1, -1, -1):
		dorm_contacts[index].left -= delta
		if dorm_contacts[index].left <= 0.0:
			dorm_contacts.remove_at(index)
	_step_royal_summons()
	var fighters := _main_and_summoned()
	fantasy_combat.tick_effects(delta)
	reaper_combat.tick_effects(delta)
	willow_combat.tick_effects(delta)
	wu_combat.tick_effects(delta)
	for index in range(chen_bursts.size() - 1, -1, -1):
		chen_bursts[index].left -= delta
		if chen_bursts[index].left <= 0.0:
			chen_bursts.remove_at(index)
	for fighter in fighters:
		_clear_fantasy_boost(fighter, delta)
		fighter.liujing_slow_left = maxf(fighter.liujing_slow_left - delta, 0.0)
		_advance_frost(fighter, delta)
		if fighter.dorm != null:
			fighter.dorm.slash_left = maxf(0.0, fighter.dorm.slash_left - delta)
			fighter.dorm.burst_left = maxf(0.0, fighter.dorm.burst_left - delta)
		fighter.cover_hit_left = maxf(0.0, fighter.cover_hit_left - delta)
		fighter.wang_down_left = maxf(0.0, fighter.wang_down_left - delta)
		fighter.wang_kick_flash = maxf(0.0, fighter.wang_kick_flash - delta)
		fighter.wking_flash_left = maxf(fighter.wking_flash_left - delta, 0.0)
		fighter.feedback_left = maxf(fighter.feedback_left - delta, 0.0)
		fighter.impact_left = maxf(fighter.impact_left - delta, 0.0)
		fighter.transform_left = maxf(fighter.transform_left - delta, 0.0)
		fighter.meal_left = maxf(fighter.meal_left - delta, 0.0)
		fighter.hit_flash = maxf(fighter.hit_flash - delta, 0.0)
		fighter.slash_time = maxf(fighter.slash_time - delta, 0.0)
		fighter.spark_time = maxf(fighter.spark_time - delta, 0.0)
		fighter.ink_stamp_left = maxf(fighter.ink_stamp_left - delta, 0.0)
		fighter.tempo_left = maxf(fighter.tempo_left - delta, 0.0)
		fighter.recall.echo_left = maxf(fighter.recall.echo_left - delta, 0.0)
	queue_redraw()

	if training_mode and Input.is_action_just_pressed(&"round_restart"):
		_start_round()
		return
	if training_mode and p1.hu != null and Input.is_action_just_pressed(&"training_target"):
		hu_training_target = (hu_training_target + 1) % HU_TRAINING_TARGETS.size()
	if training_mode and _training_can_switch_side() and Input.is_action_just_pressed(&"training_target"):
		training_ally = not training_ally
		_start_round()
		return
	if (training_mode and p1.wking != null and not p1.wking.spent
			and erase_target == null and Input.is_action_just_pressed(&"training_target")):
		p1.health = 0
		_handle_defeat(p1)
		return
	if round_over:
		if team_online or online_mode:
			for index in range(rematch_ready.size()):
				rematch_ready[index] = rematch_ready[index] or (online_input[index] & Lan.RESTART) != 0
			if not rematch_ready.has(false):
				_start_round()
		elif Input.is_action_just_pressed(&"round_restart"):
			_start_round()
		return
	if erase_target != null:
		_step_erase(delta)
		erase_overlay.queue_redraw()
		return

	var knocked_out := not team_online and not training_mode and (p1.health == 0 or p2.health == 0)
	if team_online and _team_eliminated():
		_finish_round("队伍全灭")
		return
	if not training_mode and not knocked_out:
		time_left = maxf(time_left - delta, 0.0)
		if is_zero_approx(time_left):
			time_left = 0.0
			_finish_round("时间到")
			return

	for fighter in fighters:
		if team_online and fighter.health <= 0:
			continue
		if fighter.summon_owner != null and fighter.health <= 0:
			continue
		var opponent := _opponent_of(fighter)
		atien_combat.advance(fighter, delta)
		workshop_combat.advance(fighter, delta)
		if fighter.liujing != null and fighter.health > 0:
			liujing_combat.advance(fighter, delta, _fantasy_attack_rate(fighter))
		if fighter.reaper != null and fighter.health > 0:
			reaper_combat.advance(self, fighter, delta)
		if fighter.willow != null and fighter.health > 0:
			willow_combat.advance(self, fighter, delta)
		if fighter.wu != null and fighter.health > 0:
			wu_combat.advance(fighter, delta, _fantasy_attack_rate(fighter))
		if fighter.rx != null and fighter.health > 0:
			rx_combat.advance(self, fighter, opponent, delta)
		if fighter.liujing_domain != 0:
			continue
		if fighter.liujing_companion:
			liujing_combat.advance_companion(self, fighter, delta)
		if fighter.fantasy != null and fighter.health > 0:
			fantasy_combat.advance(self, fighter, delta)
		fighter.lantern.advance(delta)
		fighter.stun_left = maxf(fighter.stun_left - delta, 0.0)
		_heal_in_lantern(fighter, delta)
		if fighter.appetite != null:
			_advance_appetite(fighter, delta)
		if fighter.wking != null:
			_advance_wking(fighter, opponent, delta)
		if fighter.wang != null:
			_advance_wang_timers(fighter, opponent, delta)
		if fighter.chen != null:
			_advance_chen_timers(fighter, opponent, delta)
		if fighter.song != null:
			_advance_song_timers(fighter, delta)
		if fighter.hu != null:
			_advance_hu_timers(fighter, delta)
		if fighter.cao != null:
			fighter.cao.advance(delta)
		if fighter.dorm != null:
			_step_dorm_skills(fighter, opponent, delta)
	for clone in song_clones:
		if clone.health > 0:
			atien_combat.advance(clone, delta)
			_clear_fantasy_boost(clone, delta)
			clone.feedback_left = maxf(clone.feedback_left - delta, 0.0)
			_advance_frost(clone, delta)
			clone.hit_flash = maxf(clone.hit_flash - delta, 0.0)
			clone.spark_time = maxf(clone.spark_time - delta, 0.0)
			clone.stun_left = maxf(clone.stun_left - delta, 0.0)
			clone.tempo_left = maxf(clone.tempo_left - delta, 0.0)
			clone.ink_stamp_left = maxf(clone.ink_stamp_left - delta, 0.0)
			_advance_song_timers(clone, delta)

	fantasy_combat.step_judgments(self, delta)
	liujing_combat.tick_timeline(self, delta)
	wu_combat.step_timeline(self, delta)
	rx_combat.step(self, delta)
	if hitstop_ticks > 0:
		hitstop_ticks -= 1
		return

	if knocked_out:
		_advance_knockback(p1, p2)
		_advance_knockback(p2, p1)
		if p1.knockback_ticks == 0 and p2.knockback_ticks == 0:
			_finish_round("击倒")
		return
	if training_mode and p2.health == 0 and p2.liujing_domain == 0:
		dummy_repair_left = maxf(dummy_repair_left - delta, 0.0)
		if is_zero_approx(dummy_repair_left):
			p2.health = p2.max_health
			p2.half_damage_remainder = 0
			p2.ink_marks = 0
			p2.ink_seal = false
			p2.tempo_left = 0.0
			p2.stun_left = 0.0
			p2.wang_down_left = 0.0
			p2.frost_left = 0.0
			p2.deep_frost_left = 0.0
			p2.frozen_left = 0.0
			p2.atien_slow = 0.0
			p2.workshop_slow_left = 0.0
			atien_combat.clear_poison(p2)
			p2.erased = false
			if p1.wking != null:
				p1.wking.pencil_marks = 0
				p1.wking.phase_marks = 0
				p1.wking.phase_sealed = false

	if team_online:
		_control_team_players(delta)
	else:
		_control_duel_players(local_action, delta)
	if erase_target != null:
		jiang_hits.clear()
		dorm_swings.clear()
		song_hits.clear()
		wang_swings.clear()
		hu_swings.clear()
		cao_swings.clear()
		return
	for ally: Fighter in royal_allies.duplicate():
		if ally.health > 0 and not ally.liujing_companion:
			_control_royal_ally(ally, delta)
	atien_combat.step(self, delta)
	workshop_combat.step(self, delta)
	_resolve_jiang_hits()
	fantasy_combat.step_shots(self, delta)
	liujing_combat.step_shots(self, delta)
	willow_combat.step_projectiles(self, delta)
	wu_combat.step_fireballs(self, delta)
	for swing in dorm_swings:
		_dorm_slash(swing.fighter, swing.opponent)
	dorm_swings.clear()
	_step_song_clones(delta)
	for hit in song_hits:
		_hit_song_target(hit.fighter, hit.target, hit.direction, hit.damage, hit.push)
	song_hits.clear()
	_resolve_wang_swings()
	_resolve_hu_swings()
	for swing in cao_swings:
		_cao_slash(swing.fighter, swing.opponent)
	cao_swings.clear()
	for fighter in fighters:
		if not team_online or fighter.health > 0:
			_step_food(fighter, delta)
	_resolve_strikes()
	_step_ink_shots(delta)
	_step_light_waves(delta)
	_step_wking_shots(delta)
	_step_flying_axes(delta)
	_step_chen_spells(delta)
	_step_hu_arrows(delta)
	_step_cao_shots(delta)
	for fighter in fighters:
		if fighter.liujing_domain == 0 and (not team_online or fighter.health > 0):
			_step_cao_ultimate(fighter, _opponent_of(fighter), delta)
	_step_cao_clones(delta)
	_step_wang_clones(delta)
	for index in range(song_clones.size() - 1, -1, -1):
		if song_clones[index].health == 0:
			song_clones.remove_at(index)
	_resolve_recalls()


func _control_team_players(delta: float) -> void:
	for fighter in team_players:
		var other := _opponent_of(fighter)
		if fighter.health > 0:
			var bits := online_input[fighter.team_slot]
			_advance_fighter(fighter, other, _online_move(bits), &"", _online_skill(bits), delta)
		else:
			_advance_knockback(fighter, other)
		if erase_target != null:
			break


func _control_duel_players(local_action: Dictionary, delta: float) -> void:
	var first_move := _online_move(online_input[0]) if online_mode else Input.get_vector(&"p1_left", &"p1_right", &"p1_up", &"p1_down")
	var first_skill := _online_skill(online_input[0]) if online_mode else _pressed_skill(BLUE_SKILLS)
	if not local_action.is_empty():
		first_move = local_action["move"]
		first_skill = local_action["skill"]
		local_ai_attack = int(local_action["attack"])
	_advance_fighter(p1, p2, first_move, &"p1_attack", first_skill, delta)
	local_ai_attack = -1
	if erase_target != null:
		return
	if versus_cpu:
		cpu.drive(self, delta)
	elif not training_mode:
		var second_move := _online_move(online_input[1]) if online_mode else Input.get_vector(&"p2_left", &"p2_right", &"p2_up", &"p2_down")
		var second_skill := _online_skill(online_input[1]) if online_mode else _pressed_skill(ORANGE_SKILLS)
		_advance_fighter(p2, p1, second_move, &"p2_attack", second_skill, delta)
	elif p2.knockback_ticks > 0:
		_advance_knockback(p2, p1)


func _main_and_summoned() -> Array[Fighter]:
	var fighters: Array[Fighter] = []
	if team_online:
		fighters.append_array(team_players)
	else:
		fighters.append(p1)
		fighters.append(p2)
	fighters.append_array(royal_allies)
	return fighters


func _team_leader(fighter: Fighter) -> Fighter:
	if fighter.song_owner != null:
		fighter = fighter.song_owner
	elif fighter.wang_owner != null:
		fighter = fighter.wang_owner
	elif fighter.cao_owner != null:
		fighter = fighter.cao_owner
	while fighter.summon_owner != null:
		fighter = fighter.summon_owner
	return fighter


func _opponent_of(fighter: Fighter) -> Fighter:
	var domain := liujing_combat.domain_for(fighter)
	if domain != null:
		return domain.target if fighter == domain.owner else domain.owner
	if team_online:
		var closest := INF
		var target := team_players[team_session.team_size if _team_leader(fighter).team_slot < team_session.team_size else 0]
		for candidate in team_players:
			if candidate.health > 0 and candidate.liujing_domain == 0 and not _same_team(candidate, fighter):
				var distance := fighter.position.distance_squared_to(candidate.position)
				if distance < closest:
					closest = distance
					target = candidate
		return target
	return p2 if _team_leader(fighter) == p1 else p1


func _same_team(first: Fighter, second: Fighter) -> bool:
	return (_team_leader(first).team_slot < team_session.team_size) == (_team_leader(second).team_slot < team_session.team_size)


func _fantasy_allied(first: Fighter, second: Fighter) -> bool:
	if first.liujing_domain != second.liujing_domain:
		return false
	if team_online:
		return _same_team(first, second)
	var first_leader := _team_leader(first)
	var second_leader := _team_leader(second)
	return first_leader == second_leader or (training_mode and training_ally and (
		(first_leader == p1 and second_leader == p2) or (first_leader == p2 and second_leader == p1)))


func _fantasy_allies(fighter: Fighter) -> Array[Fighter]:
	var allies := _main_and_summoned()
	allies.append_array(song_clones)
	return allies.filter(func(ally: Fighter) -> bool: return ally.health > 0 and _fantasy_allied(fighter, ally))


func _fantasy_enemies(fighter: Fighter) -> Array[Fighter]:
	return _main_and_summoned().filter(func(enemy: Fighter) -> bool:
		return enemy.health > 0 and enemy.liujing_domain == fighter.liujing_domain and not _fantasy_allied(fighter, enemy)
	)


func _fantasy_landing_clear(fighter: Fighter, point: Vector2) -> bool:
	var blockers := _main_and_summoned()
	for blocker in blockers:
		if blocker != fighter and blocker.health > 0 and _overlaps(point, blocker.position, _body_spacing(fighter, blocker)):
			return false
	return true


func _clear_fantasy_boost(fighter: Fighter, delta: float) -> void:
	if fighter.fantasy_boost <= 0.0:
		return
	fighter.fantasy_boost = 0.0 if fighter.fantasy_boost <= delta + 0.000001 else fighter.fantasy_boost - delta
	if fighter.fantasy_boost == 0.0:
		if fighter.fantasy_shield > 0:
			fantasy_combat.clip_pose(fighter, fighter.facing, FantasyPower.Cue.WARD, 0.33, 28.0)
		fighter.fantasy_shield = 0


func _fantasy_attack_rate(fighter: Fighter) -> float:
	var aura_rate := FantasyPower.TEAM_SPEED if fighter.fantasy_boost > 0.0 else 1.0
	return aura_rate * (ReaperPower.DEATH_BONUS if fighter.reaper != null and fighter.reaper.death else 1.0)


func _attack_tick_step(fighter: Fighter) -> int:
	if fighter.fantasy_boost <= 0.0:
		fighter.fantasy_attack_fraction = 0
		return 1
	fighter.fantasy_attack_fraction += FantasyPower.TEAM_SPEED - 1.0
	if fighter.fantasy_attack_fraction < 0.999999:
		return 1
	fighter.fantasy_attack_fraction -= 1.0
	return 2


func _team_eliminated() -> bool:
	var living := [0, 0]
	for fighter in team_players:
		if fighter.health > 0:
			living[0 if fighter.team_slot < team_session.team_size else 1] += 1
	return living.has(0)


func _step_royal_summons() -> void:
	for index in range(royal_allies.size() - 1, -1, -1):
		if royal_allies[index].health <= 0:
			if royal_allies[index].liujing_companion:
				liujing_combat.dismiss(royal_allies[index])
			royal_allies.remove_at(index)
	if round_over:
		return
	if team_online:
		for fighter in team_players:
			_summon_for_player(fighter, online_input[team_session.player_count + fighter.team_slot])
		return
	if online_mode:
		_summon_for_player(p1, online_input[2])
		_summon_for_player(p2, online_input[3])
		return
	for press in range(royal_summon_presses):
		for fighter in [p1, p2]:
			if fighter.wking != null and fighter.health > 0:
				_summon_for_player(fighter, 1)
	royal_summon_presses = 0


func _summon_for_player(fighter: Fighter, count: int) -> void:
	if fighter.wking == null or fighter.health <= 0:
		return
	for press in range(count):
		var id := royal_candidates[battle_rng.randi_range(0, royal_candidates.size() - 1)]
		_summon_royal_ally(fighter, id)


func _summon_royal_ally(owner: Fighter, id: StringName) -> Fighter:
	var enemy := _opponent_of(owner)
	var bounds := cover.bounds.grow(-FIGHTER_SIZE * 0.5)
	var at := owner.position
	var angle := battle_rng.randf() * TAU
	for slot in range(8):
		var heading := Vector2.from_angle(angle + float(slot) * TAU / 8.0)
		var point := (owner.position + heading * 33.0).clamp(bounds.position, bounds.end)
		if cover.is_clear(point, FIGHTER_SIZE * 0.5) and not _overlaps(point, enemy.position, FIGHTER_SIZE):
			at = point
			break
	var face := at.direction_to(enemy.position)
	if face.is_zero_approx():
		face = owner.facing
	var ally := _make_fighter(at, owner.color, face, owner.slash_sheet, id)
	ally.summon_owner = owner
	ally.summon_age = 0.0
	ally.half_damage = true
	ally.max_health = roundi(ally.max_health * 0.5)
	ally.health = ally.max_health
	royal_allies.append(ally)
	return ally


func _spawn_atien_unit(owner: Fighter, unit: AtienCombat.Unit, at: Vector2, vitality: int) -> Fighter:
	var actor := Fighter.new(at, owner.color, owner.facing, owner.body_sheet, owner.slash_sheet)
	actor.character_id = CharacterRoster.ATIEN
	actor.summon_owner = owner
	actor.atien_unit = unit
	actor.half_damage = owner.half_damage
	actor.max_health = vitality
	actor.health = vitality
	royal_allies.append(actor)
	return actor


func _spawn_wu_clone(owner: Fighter, target: Fighter, desired: Vector2, kind: WuPower.Clone) -> Fighter:
	var bounds := cover.bounds.grow(-12.0)
	var at := desired.clamp(bounds.position, bounds.end)
	var landing := at
	if not cover.is_clear(at, 12.0) or not _fantasy_landing_clear(owner, at):
		landing = cover.move_body(owner.position, at, 12.0)
		for ring in [18.0, 32.0, 52.0]:
			var found := false
			for index in range(10):
				var point := (desired + Vector2.from_angle(index * TAU / 10.0) * float(ring)).clamp(bounds.position, bounds.end)
				if cover.is_clear(point, 12.0) and _fantasy_landing_clear(owner, point):
					landing = point
					found = true
					break
			if found:
				break
	var clone := _make_fighter(landing, owner.color, landing.direction_to(target.position), owner.slash_sheet, CharacterRoster.WU)
	clone.wu = null
	clone.wu_clone_kind = kind
	clone.wu_clone_target = weakref(target)
	clone.summon_owner = owner
	clone.half_damage = owner.half_damage
	var copy_hp := roundi(WuPower.COPY_HEALTH * (0.5 if owner.half_damage else 1.0))
	clone.max_health = maxi(1, roundi(owner.max_health * WuPower.DROP_HEALTH_SHARE) if kind == WuPower.Clone.LANDING else copy_hp)
	clone.health = clone.max_health
	clone.wu_clone_recovery = 0.65 if kind == WuPower.Clone.LANDING else 0.0
	royal_allies.append(clone)
	return clone


func _spawn_liujing_companion(owner: Fighter) -> Fighter:
	var bounds := cover.bounds.grow(-12)
	var spawn := Vector2.INF
	for radius in [39.0, 66.0, 93.0]:
		for index in range(12):
			var direction := owner.facing.rotated(index * TAU / 12.0 + PI * 0.62)
			var point: Vector2 = (owner.position + direction * float(radius)).clamp(bounds.position, bounds.end)
			if point.distance_to(owner.position) >= 26.0 and cover.is_clear(point, 10.0) and _fantasy_landing_clear(owner, point):
				spawn = point
				break
		if spawn.is_finite():
			break
	if not spawn.is_finite():
		return null
	var ally := Fighter.new(spawn, owner.color, owner.facing, LIUJING_COMPANION, owner.slash_sheet)
	ally.character_id = CharacterRoster.LIUJING
	ally.directional = true
	ally.frame_size = Vector2(32, 40)
	ally.summon_owner = owner
	ally.half_damage = owner.half_damage
	ally.liujing_companion = true
	ally.liujing_companion_next = LiujingPower.COMPANION_INTERVAL
	ally.max_health = LiujingPower.COMPANION_HEALTH
	ally.health = ally.max_health
	royal_allies.append(ally)
	return ally


func _attack_pressed(fighter: Fighter, action: StringName) -> bool:
	if versus_cpu and fighter == p2:
		return cpu.pressed
	if fighter == p1 and local_ai_attack >= 0:
		return local_ai_attack == 1
	if fighter.summon_owner != null:
		return fighter.summon_attack
	if team_online:
		return (online_input[fighter.team_slot] & Lan.ATTACK_PRESSED) != 0
	if online_mode:
		return (online_input[0 if fighter == p1 else 1] & Lan.ATTACK_PRESSED) != 0
	return Input.is_action_just_pressed(action)


func _attack_held(fighter: Fighter, action: StringName) -> bool:
	if versus_cpu and fighter == p2:
		return cpu.held
	if fighter == p1 and local_ai_attack >= 0:
		return local_ai_attack == 1
	if fighter.summon_owner != null:
		return fighter.summon_hold
	if team_online:
		return (online_input[fighter.team_slot] & Lan.ATTACK_HELD) != 0
	if online_mode:
		return (online_input[0 if fighter == p1 else 1] & Lan.ATTACK_HELD) != 0
	return Input.is_action_pressed(action)


func _first_skill_held(fighter: Fighter) -> bool:
	if versus_cpu and fighter == p2:
		return cpu.first_skill_left > 0.0
	if fighter.summon_owner != null or (fighter == p1 and local_ai_attack >= 0):
		return false
	if team_online:
		return (online_input[fighter.team_slot] & Lan.FIRST_SKILL_HELD) != 0
	if online_mode:
		return (online_input[0 if fighter == p1 else 1] & Lan.FIRST_SKILL_HELD) != 0
	return Input.is_action_pressed(BLUE_SKILLS[0] if fighter == p1 else ORANGE_SKILLS[0])


func _atien_ride_pressed(fighter: Fighter) -> bool:
	if fighter.summon_owner != null or (versus_cpu and fighter == p2):
		return false
	if team_online:
		return (online_input[fighter.team_slot] & Lan.ATIEN_RIDE) != 0
	if online_mode:
		return (online_input[0 if fighter == p1 else 1] & Lan.ATIEN_RIDE) != 0
	return Input.is_action_just_pressed(&"atien_ride" if fighter == p1 else &"atien_ride_orange")


func _control_royal_ally(fighter: Fighter, delta: float) -> void:
	if rx_combat.pinned(fighter):
		return
	if fighter.atien_unit != null:
		atien_combat.drive(self, fighter, delta)
		return
	if fighter.wu_clone_kind != WuPower.Clone.NONE:
		wu_combat.drive_clone(self, fighter, delta)
		return
	var other := _opponent_of(fighter)
	var closest := INF
	for enemy in _combat_targets(other):
		var distance := fighter.position.distance_squared_to(enemy.position)
		if distance < closest:
			other = enemy
			closest = distance
	fighter.summon_age += delta
	fighter.summon_skill_left = maxf(0.0, fighter.summon_skill_left - delta)
	var goal := other.position
	var offset := goal - fighter.position
	var distance := offset.length()
	var direct := cover.first_hit(fighter.position, goal) == null
	var reach := _autonomous_reach(fighter)
	var wants_attack := other.health > 0 and distance <= reach and direct
	var direction := Vector2.ZERO
	if not wants_attack and other.health > 0:
		var radius := FIGHTER_SIZE * _body_scale(fighter) * 0.5
		var waypoint := cover.route(fighter.position, goal, radius, SPEED * delta * 1.6)
		direction = fighter.position.direction_to(waypoint)
	if not offset.is_zero_approx() and fighter.attack_tick < 0:
		fighter.facing = offset.normalized()
	fighter.summon_attack = wants_attack
	fighter.summon_hold = false
	if fighter.chen != null:
		if wants_attack and distance < 68.0 and fmod(fighter.summon_age, 4.0) < 1.05:
			fighter.summon_hold = true
		elif wants_attack:
			fighter.summon_hold = fighter.chen.attack_left <= 0.0 and fighter.chen.held_for == 0.0
	elif fighter.is_jiang:
		fighter.summon_hold = other.health > 0 and direct and distance < 110.0 and fmod(fighter.summon_age, 3.0) < 0.95
	elif fighter.atien != null:
		fighter.summon_hold = wants_attack and fmod(fighter.summon_age, 3.0) < 1.4
	var skill := -1
	if other.health > 0 and fighter.summon_skill_left == 0.0:
		skill = _autonomous_skill(fighter, other, distance, fighter.summon_age)
		if skill >= 0:
			fighter.summon_skill_left = 0.36
	_advance_fighter(fighter, other, direction, &"", skill, delta)


func _autonomous_reach(fighter: Fighter) -> float:
	if fighter.workshop != null:
		return fighter.workshop.range_for_basic() * 0.88
	var reach := 33.0
	match fighter.character_id:
		CharacterRoster.FANTASY: reach = 49.0 if fighter.fantasy.stance else 152.0
		CharacterRoster.LIUJING: reach = 155.0 if fighter.liujing.flow else 43.0
		CharacterRoster.LN: reach = 195.0
		CharacterRoster.LX: reach = 145.0
		CharacterRoster.CHEN: reach = 137.0 if fighter.chen.giant_left == 0.0 else 160.0
		CharacterRoster.SONG: reach = fighter.song.reach() * 0.86
		CharacterRoster.WANG: reach = 40.0
		CharacterRoster.REAPER: reach = 46.0
		CharacterRoster.WILLOW: reach = 150.0 if fighter.willow.flow else 67.0
		CharacterRoster.WU: reach = 45.0
		CharacterRoster.RX: reach = 168.0 if fighter.rx.armored else 152.0
		CharacterRoster.ATIEN: reach = 188.0
		CharacterRoster.HU: reach = fighter.hu.reach() * 0.82
		CharacterRoster.CAO: reach = Cao.SLASH_REACH[0] * 0.89
		CharacterRoster.DORM: reach = fighter.dorm.attack_reach() * 0.88
	return reach


func _autonomous_skill(fighter: Fighter, other: Fighter, distance: float, age: float) -> int:
	if fighter.workshop != null:
		for skill in range(3):
			var slot := (fighter.summon_skill_slot + skill) % 3
			if fighter.workshop.cooldowns[slot + 1] == 0.0:
				fighter.summon_skill_slot = (slot + 1) % 3
				return slot
		return -1
	if fighter.atien != null:
		if fighter.atien.dragon_left <= 0.0 and fighter.atien.active_dragon() == null and age > 4.0:
			return 2
		if fighter.atien.giant_left <= 0.0 and distance < 200.0:
			return 1
		return 0 if fighter.atien.forest_left <= 0.0 else -1
	if fighter.rx != null:
		if not fighter.rx.spent and age > 4.0:
			return 2
		if fighter.rx.car_left == 0.0 and rx_combat._waiting_pin(fighter) != null:
			return 0
		if fighter.rx.trophy_left == 0.0 and distance <= 250.0:
			return 1
		return 0 if fighter.rx.car_left == 0.0 and distance <= 400.0 else -1
	if fighter.uses_ink:
		if not _in_ink_range(fighter, other):
			return -1
		if other.ink_seal:
			return 2 if other.ink_marks >= LN_SKILL_COSTS[2] else -1
		if other.ink_marks >= LN_SKILL_COSTS[1]:
			return 1
		return 0 if distance < 70.0 and other.tempo_left == 0.0 and other.ink_marks >= LN_SKILL_COSTS[0] else -1
	if fighter.uses_lantern:
		if fighter.lantern.can_cast(2) and other.position.distance_to(fighter.lantern.position) <= LanternWard.FLASH_RADIUS:
			return 2
		if fighter.lantern.can_cast(0) and distance < 170.0:
			return 0
		return 1 if fighter.lantern.can_cast(1) and distance > 155.0 else -1
	if fighter.is_jiang:
		if not fighter.appetite.armored and (fighter.health * 2 <= fighter.max_health or age > 5.0):
			return 2
		if fighter.appetite.feast_left == 0.0 and fighter.appetite.cooldown_left == 0.0:
			return 0
		return 1 if fighter.appetite.food_cooldown == 0.0 and fighter.food_left == 0.0 else -1
	if fighter.dorm != null and fighter.hu == null:
		if fighter.dorm.ready_for_form():
			return 2
		if distance < 145.0 and fighter.dorm.feast_left == 0.0 and fighter.dorm.feast_cooldown == 0.0:
			return 0
		return 1 if distance < 115.0 and fighter.dorm.rage_left == 0.0 and fighter.dorm.rage_cooldown == 0.0 else -1
	if fighter.cao != null and fighter.hu == null:
		if fighter.cao.echo_left > 0.0 and (fighter.cao.echo_loss >= 10 or fighter.cao.echo_left < 0.45):
			return 0
		if fighter.cao.echo_left <= 0.0 and fighter.cao.echo_cooldown <= 0.0 and distance < 125.0:
			return 0
		if fighter.cao.gun_cooldown <= 0.0 and distance < 190.0:
			return 1
		return 2 if fighter.cao.ult_cooldown <= 0.0 and distance < 125.0 else -1
	# Cycle the three inputs for kits with independent skill cooldowns.
	if distance > (240.0 if fighter.song != null or fighter.wang != null else 180.0):
		return -1
	var slot := fighter.summon_skill_slot
	fighter.summon_skill_slot = (slot + 1) % 3
	if slot == 2 and fighter.song != null and (fighter.song.swings == 0 or distance > fighter.song.reach()):
		return -1
	return slot


func _online_move(bits: int) -> Vector2:
	return Vector2(int((bits & Lan.RIGHT) != 0) - int((bits & Lan.LEFT) != 0),
		int((bits & Lan.DOWN) != 0) - int((bits & Lan.UP) != 0)).normalized()


func _online_skill(bits: int) -> int:
	for index in range(3):
		if (bits & (Lan.FIRST_SKILL << index)) != 0:
			return index
	return -1


func _pressed_skill(actions: Array[StringName]) -> int:
	for index in range(actions.size()):
		if Input.is_action_just_pressed(actions[index]):
			return index
	return -1


func _advance_fighter(fighter: Fighter, other: Fighter, direction: Vector2,
		attack_action: StringName, skill: int, delta: float) -> void:
	if rx_combat.pinned(fighter):
		fighter.walking = false
		if fighter.rx != null and fighter.rx.held:
			rx_combat._cancel(fighter)
		return
	if fighter.liujing_domain != 0:
		fighter.walking = false
		return
	if fighter.character_id == CharacterRoster.WILLOW and fighter.health > 0:
		if skill == 2 and willow_combat.activate_flow(self, fighter):
			return
		if fighter.willow.invulnerable():
			willow_combat.control(self, fighter, other, direction, attack_action, skill, delta)
			return
	if fighter.wang_down_left > 0.0:
		_advance_knockback(fighter, other)
		return
	if fighter.frozen_left > 0.0:
		fighter.walking = false
		_advance_knockback(fighter, other)
		return
	if fighter.workshop != null:
		workshop_combat.control(self, fighter, other, direction, attack_action, skill, delta)
		return
	if fighter.fantasy != null:
		fantasy_combat.control(self, fighter, other, direction, attack_action, skill, delta)
		return
	if fighter.liujing != null:
		liujing_combat.control(self, fighter, other, direction, attack_action, skill, delta)
		return
	if fighter.character_id == CharacterRoster.REAPER:
		reaper_combat.control(self, fighter, other, direction, attack_action, skill, delta)
		return
	if fighter.character_id == CharacterRoster.WILLOW:
		willow_combat.control(self, fighter, other, direction, attack_action, skill, delta)
		return
	if fighter.wu != null:
		wu_combat.control(self, fighter, other, direction, attack_action, skill, delta)
		return
	if fighter.rx != null:
		rx_combat.control(self, fighter, other, direction, attack_action, skill, delta)
		return
	if fighter.atien != null:
		atien_combat.control(self, fighter, other, direction, attack_action, skill, delta)
		return
	if fighter.wking != null:
		_control_wking(fighter, other, direction, attack_action, skill, delta)
		return
	if fighter.hu != null:
		_control_hu(fighter, other, direction, attack_action, skill, delta)
		return
	if fighter.dorm != null:
		_control_dorm(fighter, other, direction, _attack_pressed(fighter, attack_action), skill, delta)
		return
	if fighter.cao != null:
		_control_cao(fighter, other, direction, _attack_pressed(fighter, attack_action), skill, delta)
		return
	if fighter.is_jiang:
		_advance_jiang(fighter, other, direction, attack_action, skill, delta)
		return
	if fighter.song != null:
		_control_song(fighter, other, direction, _attack_pressed(fighter, attack_action), skill, delta)
		return
	if fighter.wang != null:
		_control_wang(fighter, other, direction, _attack_pressed(fighter, attack_action), skill, delta)
		return
	if fighter.chen != null:
		_control_chen(fighter, other, direction, attack_action, skill, delta)
		return
	fighter.walking = false
	fighter.pose_time += delta
	fighter.recall.advance(delta)
	if fighter.recall.phase == RiftRecall.Phase.WINDUP:
		return
	if fighter.knockback_ticks > 0:
		_advance_knockback(fighter, other)
		return
	if fighter.stun_left > 0.0:
		return

	if fighter.attack_tick >= 0:
		var previous_tick := fighter.attack_tick
		fighter.attack_tick += _attack_tick_step(fighter)
		if previous_tick < WINDUP_TICKS and fighter.attack_tick >= WINDUP_TICKS:
			if fighter.uses_ink:
				var target := _ink_lock_target(fighter, other)
				if target != null:
					_face_ink_target(fighter, target)
					ink_shots.append(InkShot.new(fighter, target))
				else:
					var crate := _ink_crate(fighter)
					if crate != null:
						ink_shots.append(InkShot.new(fighter, null, crate.rect.get_center()))
			elif fighter.uses_lantern:
				light_waves.append(LightWave.new(fighter))
			else:
				fighter.slash_time = SLASH_SECONDS
		var end_tick := WINDUP_TICKS + ACTIVE_TICKS + RECOVERY_TICKS
		if fighter.uses_ink:
			end_tick = LN_ATTACK_END_TICK
		elif fighter.uses_lantern:
			end_tick = LX_ATTACK_END_TICK
		if fighter.attack_tick < end_tick:
			return
		fighter.attack_tick = -1

	if not direction.is_zero_approx():
		fighter.facing = direction.normalized()
		if absf(direction.x) > 0.1:
			fighter.flip_x = direction.x < 0.0
	if skill >= 0 and fighter.uses_ink:
		for target in _combat_targets(other):
			if _cast_ln_skill(fighter, target, skill):
				return
	if skill >= 0 and fighter.uses_lantern and _cast_lantern_skill(fighter, other, skill):
		return
	if skill == 0 and not fighter.uses_ink and not fighter.uses_lantern:
		fighter.recall.press(fighter.position)
		if fighter.recall.phase == RiftRecall.Phase.WINDUP:
			return
	if _attack_pressed(fighter, attack_action):
		var ink_target := _ink_lock_target(fighter, other) if fighter.uses_ink else null
		if not fighter.uses_ink or ink_target != null or _ink_crate(fighter) != null:
			if ink_target != null:
				_face_ink_target(fighter, ink_target)
			fighter.attack_tick = 0
			fighter.swing_connected = false
			return
	var previous := fighter.position
	var speed_scale := _movement_scale(fighter)
	_translate(fighter, other, direction * SPEED * speed_scale * delta)
	fighter.walking = fighter.position != previous


func _advance_knockback(fighter: Fighter, other: Fighter) -> void:
	if fighter.knockback_ticks > 0:
		_translate(fighter, other, fighter.knockback)
		fighter.knockback_ticks -= 1


func _advance_song_timers(fighter: Fighter, delta: float) -> void:
	var axe := fighter.song
	if not axe.advance(delta):
		return
	_song_aftermath(fighter)


func _song_aftermath(fighter: Fighter) -> void:
	var axe := fighter.song
	match battle_rng.randi_range(0, 2):
		0:
			axe.aftermath = SongAxe.Aftermath.FALL
			axe.aftermath_left = SongAxe.PENALTY_SECONDS
			fighter.stun_left = maxf(fighter.stun_left, SongAxe.PENALTY_SECONDS)
		1:
			axe.aftermath = SongAxe.Aftermath.VOMIT
			axe.aftermath_left = 0.4
		2:
			axe.aftermath = SongAxe.Aftermath.CRAWL
			axe.aftermath_left = SongAxe.PENALTY_SECONDS
	fighter.attack_tick = -1


func _control_song(fighter: Fighter, other: Fighter, direction: Vector2,
		attack: bool, skill: int, delta: float) -> void:
	var axe := fighter.song
	fighter.pose_time += delta
	fighter.walking = false
	if fighter.health <= 0:
		return
	if fighter.knockback_ticks > 0:
		_advance_knockback(fighter, other)
		return
	if fighter.stun_left > 0.0 or axe.aftermath == SongAxe.Aftermath.VOMIT:
		return
	var speed_scale := _movement_scale(fighter)
	if axe.aftermath == SongAxe.Aftermath.CRAWL:
		_move_song(fighter, other, direction, SPEED * 0.38 * speed_scale * delta)
		return
	if axe.spin_left > 0.0:
		_spin_song(fighter, other, delta)
		return
	if not direction.is_zero_approx():
		fighter.facing = direction.normalized()
	if skill >= 0:
		_cast_song(fighter, other, skill)
		if axe.spin_left > 0.0:
			_spin_song(fighter, other, delta)
			return
	if fighter.attack_tick >= 0:
		var previous_tick := fighter.attack_tick
		fighter.attack_tick += _attack_tick_step(fighter)
		if previous_tick < SongAxe.SWING_IMPACT_TICK and fighter.attack_tick >= SongAxe.SWING_IMPACT_TICK:
			axe.swings += 1
			axe.swing_flash = 0.19
			_swing_axe(fighter, other, 0.46, SongAxe.SWEEP_DAMAGE)
		elif previous_tick < SongAxe.CHOP_IMPACT_TICK and fighter.attack_tick >= SongAxe.CHOP_IMPACT_TICK:
			axe.swing_flash = 0.19
			for step in range(4):
				_translate(fighter, other, fighter.facing * 2.0)
			_swing_axe(fighter, other, 0.86, SongAxe.CHOP_DAMAGE, SongAxe.CHOP_EXTRA_REACH)
		if fighter.attack_tick < SongAxe.SWING_END_TICK:
			return
		fighter.attack_tick = -1
	if attack:
		fighter.attack_tick = 0
		return
	_move_song(fighter, other, direction, SPEED * 0.91 * speed_scale * delta)


func _move_song(fighter: Fighter, other: Fighter, direction: Vector2, distance: float) -> void:
	var previous := fighter.position
	if not direction.is_zero_approx():
		fighter.facing = direction.normalized()
	_translate(fighter, other, direction * distance)
	fighter.walking = not fighter.position.is_equal_approx(previous)


func _cast_song(fighter: Fighter, other: Fighter, skill: int) -> void:
	var axe := fighter.song
	match skill:
		0:
			if axe.clone_left > 0.0:
				return
			var slot := 0
			for clone in song_clones:
				if clone.song_owner == fighter and clone.health > 0 and clone.song_slot == 0:
					slot = 1
					break
			for clone in song_clones:
				if clone.song_owner == fighter and clone.health > 0 and clone.song_slot == slot:
					return
			var side := fighter.facing.orthogonal() * (-1.0 if slot == 0 else 1.0)
			var bounds := cover.bounds.grow(-FIGHTER_SIZE * 0.5)
			var point := (fighter.position + side * 38.0 - fighter.facing * 13.0).clamp(bounds.position, bounds.end)
			if not cover.is_clear(point, FIGHTER_SIZE * 0.5):
				point = cover.move_body(fighter.position, point, FIGHTER_SIZE * 0.5)
			var clone := _make_fighter(point, fighter.color, fighter.facing, fighter.slash_sheet, CharacterRoster.SONG)
			clone.song_owner = fighter
			clone.half_damage = fighter.half_damage
			clone.song_slot = slot
			clone.max_health = maxi(1, roundi(fighter.max_health / 3.0))
			clone.health = clone.max_health
			song_clones.append(clone)
			axe.clone_left = SongAxe.CLONE_COOLDOWN
		1:
			if axe.throw_left > 0.0:
				return
			axe.throw_left = SongAxe.THROW_COOLDOWN
			flying_axes.append(FlyingAxe.new(fighter, other))
			for clone in song_clones:
				if clone.song_owner == fighter and clone.health > 0:
					flying_axes.append(FlyingAxe.new(clone, other))
		2:
			if axe.ultimate_left > 0.0:
				return
			fighter.attack_tick = -1
			axe.begin_spin(fighter.facing)
			for clone in song_clones:
				if clone.song_owner == fighter and clone.health > 0:
					clone.attack_tick = -1
					clone.song.begin_spin(clone.facing)


func _step_song_clones(delta: float) -> void:
	for clone in song_clones:
		if clone.health <= 0 or clone.wang_down_left > 0.0 or clone.frozen_left > 0.0:
			continue
		var opponent := _opponent_of(clone)
		var offset := opponent.position - clone.position
		var close := offset.length() <= clone.song.reach() * 0.87
		var direction := offset.normalized()
		if close:
			clone.facing = direction
			direction = Vector2.ZERO
		_control_song(clone, opponent, direction, close and opponent.health > 0, -1, delta)


func _swing_axe(fighter: Fighter, other: Fighter, cone: float, damage: int, extra_reach := 0.0) -> void:
	for target in _combat_targets(other):
		var offset := target.position - fighter.position
		var reach := fighter.song.reach() + extra_reach + (_body_scale(target) - 1.0) * FIGHTER_SIZE * 0.5
		if (offset.length_squared() <= reach * reach and not _is_practice_ally(fighter, target)
				and cover.first_hit(fighter.position, target.position) == null
				and (cone < 0.0 or offset.normalized().dot(fighter.facing) >= cone)):
			song_hits.append({"fighter": fighter, "target": target, "direction": offset.normalized(),
				"damage": damage, "push": cone >= 0.0})
	cover.strike(fighter.position, fighter.facing, fighter.song.reach() + extra_reach, cone,
		maxi(1, roundi(damage / (3.0 if fighter.song_owner != null else 1.0))), fighter.half_damage)


func _spin_song(fighter: Fighter, other: Fighter, delta: float) -> void:
	var axe := fighter.song
	axe.rotation = wrapf(axe.rotation + delta * TAU * 2.15, 0.0, TAU)
	axe.drift_left -= delta
	if axe.drift_left <= 0.0:
		axe.drift = axe.drift.rotated(battle_rng.randf_range(-2.4, 2.4))
		axe.drift_left = 0.37 + battle_rng.randf() * 0.28
	var previous := fighter.position
	_translate(fighter, other, axe.drift * SPEED * 1.12 * delta)
	if fighter.position.is_equal_approx(previous):
		axe.drift = -axe.drift.rotated(0.48)
		axe.drift_left = 0.25
	fighter.facing = Vector2.from_angle(axe.rotation)
	fighter.walking = true
	_step_song_spin_hits(fighter, other)


func _step_song_spin_hits(fighter: Fighter, other: Fighter) -> void:
	var axe := fighter.song
	if axe.spin_hit_left == 0.0:
		axe.spin_hit_left = 0.58
		_swing_axe(fighter, other, -1.0, SongAxe.SPIN_DAMAGE)


func _hit_song_target(fighter: Fighter, target: Fighter, direction: Vector2, raw_damage: int, push: bool) -> void:
	var damage := maxi(1, roundi(raw_damage / (3.0 if fighter.song_owner != null else 1.0)))
	if push and fighter.song_owner == null:
		_receive_push_hit(fighter, target, direction, damage)
		hitstop_ticks = maxi(hitstop_ticks, 2)
	else:
		_apply_damage(target, damage, fighter)
		target.spark_time = SPARK_SECONDS
		target.spark_direction = direction


func _step_flying_axes(delta: float) -> void:
	for index in range(flying_axes.size() - 1, -1, -1):
		var axe := flying_axes[index]
		axe.rotation = wrapf(axe.rotation + delta * TAU * 2.6, 0.0, TAU)
		if axe.target.health == 0 and _team_leader(axe.target) != axe.target:
			axe.target = _team_leader(axe.target)
		if axe.target.health == 0:
			continue
		var obstruction := cover.first_hit(axe.position, axe.target.position, 6.0)
		var goal := axe.target.position
		if obstruction != null and not obstruction.obstacle.breakable:
			goal = cover.route(axe.position, goal, 6.0)
		var heading := axe.position.direction_to(goal)
		if obstruction != null:
			axe.direction = heading
		else:
			axe.direction = Vector2.from_angle(rotate_toward(axe.direction.angle(), heading.angle(), delta * 6.5))
		var next := (axe.position + axe.direction * SongAxe.THROW_SPEED * delta).clamp(cover.bounds.position, cover.bounds.end)
		var impact := cover.first_hit(axe.position, next, 6.0)
		if _willow_intercepts(axe.owner, axe.position, next, 6.0, impact.fraction if impact != null else 1.0):
			flying_axes.remove_at(index)
			continue
		if impact != null:
			if impact.obstacle.breakable and impact.obstacle.flash == 0.0:
				cover.damage(impact.obstacle, axe.damage, axe.owner.half_damage)
			continue
		var targets := _combat_targets(axe.target)
		var target := _first_axe_contact(axe, targets, next)
		if target == null:
			axe.position = next
			continue
		if axe.owner.song_owner == null:
			_receive_push_hit(axe.owner, target, axe.direction, axe.damage)
			hitstop_ticks = maxi(hitstop_ticks, 2)
		else:
			_apply_damage(target, axe.damage, axe.owner)
		flying_axes.remove_at(index)


func _first_axe_contact(axe: FlyingAxe, targets: Array[Fighter], next: Vector2) -> Fighter:
	var contact: Fighter
	var distance := INF
	for target in targets:
		var closest := Geometry2D.get_closest_point_to_segment(target.position, axe.position, next)
		var reach := 13.0 + (axe.reach - SongAxe.REACH) * 0.42 + (_body_scale(target) - 1.0) * 8.0
		var travel := axe.position.distance_squared_to(closest)
		if closest.distance_squared_to(target.position) <= reach * reach and travel < distance:
			contact = target
			distance = travel
	return contact


func _combat_targets(opponent: Fighter) -> Array[Fighter]:
	var targets: Array[Fighter] = []
	var leader := _team_leader(opponent)
	if opponent.health > 0:
		targets.append(opponent)
	if team_online:
		for fighter in team_players:
			if fighter != opponent and fighter.health > 0 and _same_team(fighter, leader):
				targets.append(fighter)
	elif leader != opponent and leader.health > 0:
		targets.append(leader)
	for ally in royal_allies:
		if ally != opponent and _belongs_to_side(ally, leader) and ally.health > 0:
			targets.append(ally)
	for clone in song_clones:
		if clone != opponent and _belongs_to_side(clone, leader) and clone.health > 0:
			targets.append(clone)
	for clone in wang_clones:
		if clone != opponent and _belongs_to_side(clone, leader) and clone.health > 0:
			targets.append(clone)
	for clone in cao_clones:
		if clone != opponent and _belongs_to_side(clone, leader) and clone.health > 0:
			targets.append(clone)
	return targets.filter(func(target: Fighter) -> bool: return target.liujing_domain == 0 and not atien_combat.obscured(target))


func _belongs_to_side(fighter: Fighter, leader: Fighter) -> bool:
	return _same_team(fighter, leader) if team_online else _team_leader(fighter) == leader


func _advance_wang_timers(fighter: Fighter, other: Fighter, delta: float) -> void:
	var blade := fighter.wang
	blade.advance(delta)
	if blade.kick_pending <= 0.0:
		return
	blade.kick_pending = maxf(0.0, blade.kick_pending - delta)
	if blade.kick_pending > 0.000001:
		return
	blade.kick_pending = 0.0
	if fighter.health <= 0 or other.health <= 0:
		return
	_apply_damage(other, WangBlade.KICK_DAMAGE, fighter)
	other.wang_kick_flash = 0.31
	_wang_slow(other, WangBlade.KICK_SLOW_SECONDS)


func _control_wang(fighter: Fighter, other: Fighter, direction: Vector2,
		attack: bool, skill: int, delta: float) -> void:
	var blade := fighter.wang
	fighter.pose_time += delta
	fighter.walking = false
	if fighter.health <= 0:
		return
	if fighter.knockback_ticks > 0:
		_advance_knockback(fighter, other)
		return
	if fighter.stun_left > 0.0:
		return
	if not direction.is_zero_approx():
		fighter.facing = direction.normalized()
	match skill:
		0:
			if blade.rush_cooldown == 0.0 and not blade.empowered:
				blade.rush()
		1:
			if blade.kick_cooldown == 0.0 and other.health > 0:
				blade.kick_cooldown = WangBlade.KICK_COOLDOWN
				blade.kick_pending = WangBlade.KICK_WINDUP
		2:
			if blade.ghost_cooldown == 0.0 and not blade.ghosts_active and other.health > 0:
				_spawn_wang_clones(fighter)
	if fighter.attack_tick >= 0:
		var previous_tick := fighter.attack_tick
		fighter.attack_tick += _attack_tick_step(fighter)
		if previous_tick < WangBlade.HIT_TICK and fighter.attack_tick >= WangBlade.HIT_TICK:
			wang_swings.append({"attacker": fighter, "opponent": other})
		if fighter.attack_tick >= WangBlade.ATTACK_TICKS:
			fighter.attack_tick = -1
	if attack and fighter.attack_tick == -1:
		fighter.attack_tick = 0
		blade.thrust = not blade.thrust
	var previous := fighter.position
	var tempo := _movement_scale(fighter)
	var speed := 1.0 + WangBlade.RUSH_SPEED if blade.rush_left > 0.0 else 1.0
	_translate(fighter, other, direction * SPEED * tempo * speed * delta)
	fighter.walking = not fighter.position.is_equal_approx(previous)


func _resolve_wang_swings() -> void:
	var outcomes: Array[Dictionary] = []
	for swing in wang_swings:
		var attacker: Fighter = swing.attacker
		var blade := attacker.wang
		var boosted := blade.empowered
		var reach := WangBlade.REACH + (5.0 if blade.thrust else 0.0)
		var damage := WangBlade.DAMAGE
		if boosted:
			reach *= 1.0 + WangBlade.RUSH_REACH
			damage = roundi(damage * (1.0 + WangBlade.RUSH_DAMAGE))
		blade.slash_left = 0.18
		blade.slash_boosted = boosted
		var target: Fighter
		var closest := INF
		for candidate in _combat_targets(swing.opponent):
			var offset := candidate.position - attacker.position
			var radius := reach + FIGHTER_SIZE * (_body_scale(candidate) - 1.0) * 0.5
			var distance := offset.length_squared()
			if (distance < closest and distance <= radius * radius and cover.first_hit(attacker.position, candidate.position) == null
					and offset.normalized().dot(attacker.facing) >= (0.81 if blade.thrust else 0.55)):
				closest = distance
				target = candidate
		if target != null:
			_apply_damage(target, damage, attacker)
		cover.strike(attacker.position, attacker.facing, reach, 0.81 if blade.thrust else 0.55, damage, attacker.half_damage)
		if boosted:
			outcomes.append({"blade": blade, "hit": target != null})
	for outcome in outcomes:
		outcome.blade.resolve_empowerment(outcome.hit)
	wang_swings.clear()


func _spawn_wang_clones(fighter: Fighter) -> void:
	fighter.wang.ghosts_active = true
	for index in range(WangBlade.CLONE_COUNT):
		var heading := Vector2.from_angle(fighter.facing.angle() + TAU * index / WangBlade.CLONE_COUNT)
		var spawn := cover.move_body(fighter.position, fighter.position + heading * 10.0, 6.0)
		var clone := _make_fighter(spawn, fighter.color, heading, fighter.slash_sheet, CharacterRoster.WANG)
		if fighter.hu != null:
			clone.body_sheet = fighter.body_sheet
		clone.wang = null
		clone.wang_owner = fighter
		clone.max_health = 1
		clone.health = 1
		wang_clones.append(clone)


func _step_wang_clones(delta: float) -> void:
	var bounds := cover.bounds.grow(-9.0)
	for index in range(wang_clones.size() - 1, -1, -1):
		var clone := wang_clones[index]
		clone.wang_age += delta
		if clone.health <= 0 or clone.wang_age >= WangBlade.CLONE_LIFETIME:
			wang_clones.remove_at(index)
			continue
		clone.pose_time += delta
		clone.wang_kick_left = maxf(0.0, clone.wang_kick_left - delta)
		if clone.attack_tick >= 0:
			clone.attack_tick += 1
			if clone.attack_tick >= 12:
				clone.attack_tick = -1
		clone.walking = true
		if clone.wang_age < WangBlade.CLONE_SPREAD:
			var spread := (clone.position + clone.facing * 68.0 * delta).clamp(bounds.position, bounds.end)
			clone.position = cover.move_body(clone.position, spread, 6.0)
			continue
		var target := _opponent_of(clone)
		var goal := cover.route(clone.position, target.position, 6.0)
		clone.facing = clone.position.direction_to(goal)
		var approach := 214.0 * delta
		if goal == target.position:
			approach = minf(approach, maxf(0.0, clone.position.distance_to(goal) - 15.0))
		clone.position = cover.move_body(clone.position, clone.position.move_toward(goal, approach), 6.0)
		clone.walking = approach > 0.0
		if (target.health > 0 and clone.wang_kick_left <= 0.000001
				and clone.position.distance_to(target.position) <= 19.0
				and cover.first_hit(clone.position, target.position) == null):
			_wang_clone_kick(clone.wang_owner, target, clone.facing, battle_rng.randf(), not clone.wang_has_kicked)
			clone.wang_has_kicked = true
			clone.wang_kick_left = WangBlade.CLONE_KICK_INTERVAL
			clone.attack_tick = 0
	for fighter in _main_and_summoned():
		if fighter.wang == null or not fighter.wang.ghosts_active:
			continue
		if not wang_clones.any(func(clone: Fighter): return clone.wang_owner == fighter):
			fighter.wang.ghosts_active = false
			fighter.wang.ghost_cooldown = WangBlade.CLONE_COOLDOWN


func _wang_clone_kick(owner: Fighter, target: Fighter, direction: Vector2, chance: float, first_kick := true) -> void:
	if first_kick:
		_receive_push_hit(owner, target, direction, maxi(1, roundi(target.max_health * WangBlade.CLONE_DAMAGE)))
		target.spark_time = 0.0
	else:
		if target.recall.phase == RiftRecall.Phase.WINDUP:
			_complete_recall(target, false)
		_push_fighter(owner, target, direction)
	target.wang_kick_flash = 0.21
	if target.health <= 0 or target.wang_down_left > 0.0:
		return
	if chance < WangBlade.CLONE_CONTROL_CHANCE:
		_wang_slow(target, WangBlade.CLONE_CONTROL_SECONDS)
	elif chance < WangBlade.CLONE_CONTROL_CHANCE * 2.0:
		target.stun_left = maxf(target.stun_left, WangBlade.CLONE_CONTROL_SECONDS)
	elif chance < WangBlade.CLONE_CONTROL_CHANCE * 3.0:
		target.wang_down_left = WangBlade.CLONE_DOWN_SECONDS
		target.attack_tick = -1
		target.walking = false


func _wang_slow(target: Fighter, duration: float) -> void:
	var scale := 1.0 - WangBlade.KICK_SLOW
	target.tempo_scale = minf(scale, target.tempo_scale) if target.tempo_left > 0.0 else scale
	target.tempo_left = maxf(target.tempo_left, duration)


func _advance_hu_timers(fighter: Fighter, delta: float) -> void:
	var arsenal := fighter.hu
	var focused := arsenal.focus_left > 0.0
	arsenal.advance(delta)
	if focused and arsenal.focus_left == 0.0:
		fighter.attack_tick = -1
	if fighter.song == null:
		return
	for index in range(arsenal.spin_debts.size() - 1, -1, -1):
		arsenal.spin_debts[index] -= delta
		if arsenal.spin_debts[index] <= 0.000001:
			arsenal.spin_debts.remove_at(index)
			_song_aftermath(fighter)
	if arsenal.spin_debts.is_empty() and fighter.song.spin_left == 0.0 and fighter.song.aftermath_left == 0.0:
		fighter.song = null


func _control_hu(fighter: Fighter, other: Fighter, direction: Vector2,
		attack_action: StringName, skill: int, delta: float) -> void:
	var arsenal := fighter.hu
	fighter.walking = false
	if fighter.health <= 0 or fighter.stun_left > 0.0 or fighter.knockback_ticks > 0:
		_advance_knockback(fighter, other)
		return
	if not direction.is_zero_approx() and fighter.attack_tick == -1:
		fighter.facing = direction.normalized()
	match skill:
		0:
			if arsenal.swap_left == 0.0 and arsenal.focus_left == 0.0:
				arsenal.swap()
				fighter.attack_tick = -1
		1:
			if arsenal.focus_left == 0.0 and arsenal.cooldown_left == 0.0:
				arsenal.focus_left = HuArsenal.FOCUS_SECONDS
				fighter.attack_tick = -1
				if arsenal.weapon == HuArsenal.Weapon.BOW:
					hu_arrows.append(HuArrow.new(fighter, other, true))
		2:
			_copy_hu_ultimate(fighter, other)
	if fighter.chen != null and fighter.chen.giant_left > 0.0:
		_control_chen(fighter, other, direction, attack_action, -1, delta)
		return
	if fighter.song != null:
		if fighter.song.spin_left > 0.0:
			fighter.pose_time += delta
			_spin_song(fighter, other, delta)
			return
		if fighter.song.aftermath == SongAxe.Aftermath.VOMIT:
			return
		if fighter.song.aftermath == SongAxe.Aftermath.CRAWL:
			fighter.pose_time += delta
			_move_song(fighter, other, direction, SPEED * 0.38 * _movement_scale(fighter) * delta)
			return
	if _uses_armor_moves(fighter):
		_advance_jiang(fighter, other, direction, attack_action, -1, delta)
		return
	fighter.pose_time += delta
	if fighter.attack_tick >= 0:
		var previous_tick := fighter.attack_tick
		if fighter.dorm != null:
			fighter.dorm.swing_progress += 60.0 * delta * fighter.dorm.attack_rate() * _fantasy_attack_rate(fighter)
			fighter.attack_tick = floori(fighter.dorm.swing_progress)
		else:
			fighter.attack_tick += _attack_tick_step(fighter)
		if previous_tick < arsenal.hit_tick() and fighter.attack_tick >= arsenal.hit_tick():
			if arsenal.weapon == HuArsenal.Weapon.BOW:
				hu_arrows.append(HuArrow.new(fighter, other, false))
			else:
				arsenal.swing_left = 0.15
				hu_swings.append({"fighter": fighter, "other": other})
		if fighter.attack_tick >= arsenal.end_tick():
			fighter.attack_tick = -1
	if fighter.attack_tick == -1 and _attack_pressed(fighter, attack_action):
		fighter.attack_tick = 0
		if fighter.dorm != null:
			fighter.dorm.swing_progress = 0.0
	var pace: float = HuArsenal.MOVE[arsenal.weapon] if fighter.attack_tick >= 0 else 1.0
	if arsenal.focus_left > 0.0 and arsenal.weapon == HuArsenal.Weapon.DAGGER:
		pace *= 1.2
	var previous := fighter.position
	_translate(fighter, other, direction * SPEED * pace * _movement_scale(fighter) * delta)
	fighter.walking = not fighter.position.is_equal_approx(previous)


func _hu_copy_id(other: Fighter) -> StringName:
	return HU_TRAINING_TARGETS[hu_training_target] if training_mode else other.character_id


func _hu_copy_name(id: StringName) -> String:
	match id:
		CharacterRoster.LN: return "合册"
		CharacterRoster.LX: return "熄灯"
		CharacterRoster.JIANG: return "大肉"
		CharacterRoster.SONG: return "乐乐操作"
		CharacterRoster.WANG: return "群影踢"
		CharacterRoster.CHEN: return "变身"
		CharacterRoster.CAO: return "分身 / 光球"
		CharacterRoster.DORM: return "法天象地"
		CharacterRoster.FANTASY: return "王之裁决"
		CharacterRoster.REAPER: return "死神"
		CharacterRoster.WILLOW: return "我心为柳"
		CharacterRoster.WU: return "大胖小子冲击"
		CharacterRoster.RX: return "汽车人变身！"
		CharacterRoster.ATIEN: return "圣龙使者"
		CharacterRoster.LIUJING: return "像素虚拟空间"
	return ""


func _copy_hu_ultimate(fighter: Fighter, other: Fighter) -> bool:
	var arsenal := fighter.hu
	if arsenal.copies <= 0:
		return false
	var id := _hu_copy_id(other)
	if not _cast_borrowed_ultimate(fighter, other, id):
		return false
	if id == CharacterRoster.SONG:
		arsenal.spin_debts.append(SongAxe.ULTIMATE_COOLDOWN)
	arsenal.copies -= 1
	arsenal.borrow_flash = 0.56
	fighter.attack_tick = -1
	return true


func _cast_borrowed_ultimate(fighter: Fighter, other: Fighter, id: StringName) -> bool:
	match id:
		CharacterRoster.LN:
			if other.health <= 0:
				return false
			_apply_damage(other, roundi(other.max_health * LN_FOLD_FRACTION), fighter)
			_flash_ink(other, false, InkEffect.FOLD, 0.40)
		CharacterRoster.LX:
			fighter.lantern.flash_position = fighter.position
			fighter.lantern.flash_left = LanternWard.FLASH_SECONDS
			_lantern_flash(fighter, other, fighter.position)
		CharacterRoster.JIANG:
			if fighter.appetite == null:
				fighter.appetite = JiangAppetite.new()
			fighter.appetite.armored = true
			fighter.health = mini(fighter.max_health, fighter.health + roundi(fighter.max_health * JiangAppetite.ARMOR_HEAL))
			fighter.transform_left = 0.42
		CharacterRoster.SONG:
			if fighter.song == null:
				fighter.song = SongAxe.new()
			fighter.song.begin_spin(fighter.facing)
			fighter.song.ultimate_left = 0.0
		CharacterRoster.WANG:
			if fighter.wang == null:
				fighter.wang = WangBlade.new()
			_spawn_wang_clones(fighter)
		CharacterRoster.CHEN:
			if fighter.chen == null:
				fighter.chen = ChenMagic.new()
			if fighter.wking != null:
				fighter.chen.giant_left = ChenMagic.GIANT_SECONDS
				var spell := ChenSpell.new(fighter, other, true)
				spell.direction = fighter.position.direction_to(other.position)
				chen_spells.append(spell)
			else:
				_begin_chen_giant(fighter, other, battle_rng.randf())
		CharacterRoster.CAO:
			if fighter.cao == null:
				fighter.cao = Cao.new()
			_begin_cao_ultimate(fighter, battle_rng.randi_range(0, 1) == 0)
		CharacterRoster.DORM:
			if other.health <= 0:
				return false
			if fighter.dorm == null:
				fighter.dorm = DormLeader.new()
			_begin_dorm_form(fighter, other)
		CharacterRoster.FANTASY:
			fantasy_combat.cast_judgment(self, fighter, false)
		CharacterRoster.LIUJING:
			liujing_combat.borrow_flow(self, fighter, other)
		CharacterRoster.REAPER:
			reaper_combat.activate_death(fighter, true)
		CharacterRoster.WILLOW:
			willow_combat.borrow_flow(self, fighter, other)
		CharacterRoster.WU:
			return wu_combat.cast_ultimate(self, fighter, other, true)
		CharacterRoster.RX:
			return rx_combat.borrow(self, fighter, other)
		CharacterRoster.ATIEN:
			atien_combat.summon(self, fighter, AtienCombat.Kind.DRAGON)
		_:
			return false
	return true


func _resolve_hu_swings() -> void:
	var hits: Array[Dictionary] = []
	for swing in hu_swings:
		var fighter: Fighter = swing.fighter
		var arsenal := fighter.hu
		var reach := arsenal.reach()
		if fighter.dorm != null and fighter.dorm.form:
			reach *= 1.0 + DormLeader.FORM_BONUS
		var cone: float = HuArsenal.CONES[arsenal.weapon]
		var amount := arsenal.attack_damage()
		for target in _combat_targets(swing.other):
			var offset := target.position - fighter.position
			var size := reach + FIGHTER_SIZE * (_body_scale(target) - 1.0) * 0.5
			if (offset.length_squared() <= size * size and offset.normalized().dot(fighter.facing) >= cone
					and cover.first_hit(fighter.position, target.position) == null):
				hits.append({"target": target, "amount": amount, "source": fighter})
		cover.strike(fighter.position, fighter.facing, reach, cone, amount, fighter.half_damage)
	for hit in hits:
		_apply_damage(hit.target, hit.amount, hit.source)
	hu_swings.clear()


func _step_hu_arrows(delta: float) -> void:
	for index in range(hu_arrows.size() - 1, -1, -1):
		var arrow := hu_arrows[index]
		if arrow.bolt:
			if arrow.opponent.health <= 0 and _team_leader(arrow.opponent) != arrow.opponent:
				arrow.opponent = _team_leader(arrow.opponent)
			if arrow.opponent.health <= 0:
				continue
			arrow.direction = arrow.position.direction_to(arrow.opponent.position)
			var bolt_next := arrow.position.move_toward(arrow.opponent.position, 116.0 * delta)
			if _willow_intercepts(arrow.owner, arrow.position, bolt_next, 5.0):
				hu_arrows.remove_at(index)
				continue
			arrow.position = bolt_next
			if arrow.position.distance_to(arrow.opponent.position) <= 12.0:
				_apply_damage(arrow.opponent, HuArsenal.BOLT_DAMAGE, arrow.owner)
				arrow.opponent.stun_left = maxf(arrow.opponent.stun_left, HuArsenal.BOLT_STUN)
				arrow.opponent.attack_tick = -1
				hu_arrows.remove_at(index)
			continue
		var step := minf(arrow.remaining, 280.0 * delta)
		var next := arrow.position + arrow.direction * step
		if _projectile_stopped(arrow.owner, arrow.position, next, HuArsenal.DAMAGE[HuArsenal.Weapon.BOW], 2.0):
			hu_arrows.remove_at(index)
			continue
		var hit: Fighter
		var nearest := INF
		for target in _combat_targets(arrow.opponent):
			var at := Geometry2D.get_closest_point_to_segment(target.position, arrow.position, next)
			var reach := 7.0 + _body_scale(target) * 5.0
			var travel := arrow.position.distance_squared_to(at)
			if (at.distance_squared_to(target.position) <= reach * reach and travel < nearest
					and cover.first_hit(arrow.position, target.position) == null):
				nearest = travel
				hit = target
		if hit != null:
			_apply_damage(hit, HuArsenal.DAMAGE[HuArsenal.Weapon.BOW], arrow.owner)
			hu_arrows.remove_at(index)
		elif step >= arrow.remaining or not cover.bounds.has_point(next):
			hu_arrows.remove_at(index)
		else:
			arrow.position = next
			arrow.remaining -= step


func _control_cao(fighter: Fighter, other: Fighter, direction: Vector2,
		attack_pressed: bool, skill: int, delta: float) -> void:
	var cao := fighter.cao
	fighter.pose_time += delta
	fighter.walking = false
	if fighter.knockback_ticks > 0:
		_advance_knockback(fighter, other)
		return
	if fighter.stun_left > 0.0 or fighter.health <= 0:
		return
	if skill == 0 and _press_cao_echo(fighter):
		return
	if skill == 1 and cao.gun_cooldown <= 0.0:
		cao.gun_left = Cao.GUN_SECONDS
		cao.gun_cooldown = Cao.GUN_COOLDOWN
		cao.gun_next = 0.0
	if skill == 2 and cao.ult_cooldown <= 0.0 and not _cao_ultimate_active(fighter):
		_begin_cao_ultimate(fighter, battle_rng.randi_range(0, 1) == 0)

	if fighter.attack_tick >= 0:
		var previous_tick := fighter.attack_tick
		fighter.attack_tick += _attack_tick_step(fighter)
		if previous_tick < Cao.IMPACT_TICKS[cao.stage] and fighter.attack_tick >= Cao.IMPACT_TICKS[cao.stage]:
			cao_swings.append({"fighter": fighter, "opponent": other})
		if fighter.attack_tick >= Cao.END_TICKS[cao.stage]:
			fighter.attack_tick = -1
			cao.combo_left = Cao.COMBO_SECONDS if cao.stage == 0 else 0.0
	if fighter.attack_tick < 0:
		if not direction.is_zero_approx():
			fighter.facing = direction.normalized()
		if attack_pressed:
			cao.stage = 1 if cao.combo_left > 0.0 else 0
			cao.combo_left = 0.0
			fighter.attack_tick = 0

	if cao.gun_left > 0.0:
		_step_cao_gun(fighter, other, delta)
	var old_position := fighter.position
	var speed := SPEED * _movement_scale(fighter) * (0.78 if fighter.attack_tick >= 0 else 1.0)
	var motion := direction * speed * delta
	if not _try_cao_vault(fighter, other, motion):
		_translate(fighter, other, motion)
	fighter.walking = not fighter.position.is_equal_approx(old_position)


# True when this press consumed the movement frame by returning to the echo.
func _press_cao_echo(fighter: Fighter) -> bool:
	var cao := fighter.cao
	if cao.echo_left > 0.0:
		cao.return_from = fighter.position
		cao.return_left = 0.36
		fighter.position = cao.anchor
		fighter.facing = cao.anchor_facing
		fighter.health = mini(fighter.max_health, fighter.health + roundi(cao.echo_loss * Cao.ECHO_HEAL))
		cao.echo_left = 0.0
		cao.echo_loss = 0
		return true
	if cao.echo_cooldown <= 0.0:
		cao.anchor = fighter.position
		cao.anchor_facing = fighter.facing
		cao.echo_loss = 0
		cao.echo_left = Cao.ECHO_SECONDS
		cao.echo_cooldown = Cao.ECHO_COOLDOWN
	return false


func _cao_slash(fighter: Fighter, other: Fighter) -> void:
	var cao := fighter.cao
	var boost := cao.echo_left > 0.0
	var reach: float = Cao.SLASH_REACH[cao.stage] * (Cao.ECHO_REACH_SCALE if boost else 1.0)
	var multiplier := Cao.ECHO_DAMAGE_SCALE if boost else 1.0
	var damage: int = roundi(Cao.SLASH_DAMAGE[cao.stage] * multiplier)
	var cone := 0.53 if cao.stage == 0 else 0.40
	cao.swing_left = 0.22
	cao.swing_reach = reach
	for target in _combat_targets(other):
		var offset := target.position - fighter.position
		if (offset.length() <= reach + FIGHTER_SIZE * (_body_scale(target) - 1.0) * 0.5
				and (offset.is_zero_approx() or offset.normalized().dot(fighter.facing) >= cone)
				and cover.first_hit(fighter.position, target.position) == null):
			_apply_damage(target, damage, fighter)
			target.spark_time = 0.12
			target.spark_direction = fighter.facing
	cover.strike(fighter.position, fighter.facing, reach, cone, damage, fighter.half_damage)
	if cao.stage == 1:
		cao_shots.append(Cao.Shot.new(fighter, other, fighter.facing, true, roundi(Cao.WAVE_DAMAGE * multiplier)))


func _step_cao_gun(fighter: Fighter, other: Fighter, delta: float) -> void:
	var cao := fighter.cao
	cao.gun_next -= delta
	if cao.gun_next > 0.0001:
		return
	cao.gun_next += Cao.GUN_INTERVAL
	cao.aim = fighter.position.direction_to(other.position)
	if cao.aim.is_zero_approx():
		cao.aim = fighter.facing
	cao.muzzle_left = 0.07
	cao_shots.append(Cao.Shot.new(fighter, other, cao.aim, false, Cao.BULLET_DAMAGE))


func _try_cao_vault(fighter: Fighter, other: Fighter, motion: Vector2) -> bool:
	var cao := fighter.cao
	if cao.gun_left <= 0.0 or cao.vault_cooldown > 0.0 or motion.is_zero_approx():
		return false
	var radius := float(FIGHTER_SIZE) * 0.5
	var start := fighter.position
	var heading := motion.normalized()
	var obstruction := cover.first_hit(start, start + motion, radius)
	if obstruction == null:
		return false
	var box := obstruction.obstacle.rect.grow(radius)
	var crossed := false
	for distance in range(1, int(Cao.VAULT_DISTANCE) + 1):
		var point := start + heading * distance
		if not cover.bounds.grow(-radius).has_point(point):
			break
		if box.has_point(point):
			crossed = true
		elif crossed:
			if not cover.is_clear(point, radius) or _overlaps(point, other.position, _body_spacing(fighter, other)):
				return false
			fighter.position = point
			cao.vault_from = start
			cao.vault_left = 0.20
			cao.vault_cooldown = 0.45
			return true
	return false


func _step_cao_shots(delta: float) -> void:
	for index in range(cao_shots.size() - 1, -1, -1):
		var shot := cao_shots[index]
		var opponent: Fighter = shot.target
		if shot.wave and opponent.health > 0:
			var desired := shot.position.direction_to(opponent.position)
			if not desired.is_zero_approx():
				shot.direction = Vector2.from_angle(rotate_toward(shot.direction.angle(), desired.angle(), delta * 7.0))
		var travel := minf(shot.remaining, delta * (235.0 if shot.wave else 530.0))
		var next := shot.position + shot.direction * travel
		var radius := 5.0 if shot.wave else 1.0
		var wall := cover.first_hit(shot.position, next, radius)
		var first := wall.fraction if wall != null else INF
		var target: Fighter
		for candidate in _combat_targets(opponent):
			var reach := radius + FIGHTER_SIZE * _body_scale(candidate) * 0.5
			var fraction := 0.0 if shot.position.distance_squared_to(candidate.position) <= reach * reach else (
				Geometry2D.segment_intersects_circle(shot.position, next, candidate.position, reach))
			if fraction >= 0.0 and fraction < first:
				first = fraction
				target = candidate
		if _willow_intercepts(shot.owner, shot.position, next, radius, minf(first, 1.0)):
			cao_shots.remove_at(index)
			continue
		if target != null:
			_apply_damage(target, shot.damage, shot.owner)
			if shot.wave:
				target.spark_time = 0.18
				target.spark_direction = shot.direction
		elif wall != null:
			cover.damage(wall.obstacle, shot.damage, shot.owner.half_damage)
		if target != null or wall != null or not cover.bounds.has_point(next) or is_equal_approx(travel, shot.remaining):
			cao_shots.remove_at(index)
		else:
			shot.position = next
			shot.remaining -= travel


func _cao_ultimate_active(fighter: Fighter) -> bool:
	if fighter.cao.clones_remaining > 0 or fighter.cao.orbit_left > 0.0:
		return true
	for clone in cao_clones:
		if clone.cao_owner == fighter and clone.health > 0:
			return true
	return false


func _begin_cao_ultimate(fighter: Fighter, summon: bool) -> void:
	var cao := fighter.cao
	cao.ult_cooldown = Cao.ULT_COOLDOWN
	if summon:
		if cao.clones_remaining == 0:
			cao.next_batch = Cao.CLONE_BATCH_SECONDS
		cao.clones_remaining += Cao.CLONE_COUNT
	else:
		cao.orbit_left = Cao.ORBIT_SECONDS
		cao.orbit_angle = fighter.facing.angle()
		cao.orbit_contacts.fill(0)


func _step_cao_ultimate(fighter: Fighter, other: Fighter, delta: float) -> void:
	var cao := fighter.cao
	if cao == null or fighter.health <= 0:
		return
	if cao.clones_remaining > 0:
		cao.next_batch -= delta
		if cao.next_batch <= 0.0001:
			for index in range(mini(cao.clones_remaining, 2)):
				_spawn_cao_clone(fighter, other, index)
				cao.clones_remaining -= 1
			cao.next_batch += Cao.CLONE_BATCH_SECONDS
	if cao.orbit_left <= 0.0:
		return
	cao.orbit_left = maxf(0.0, cao.orbit_left - delta)
	var previous: Array[Vector2] = [cao.orbit_at(0), cao.orbit_at(1), cao.orbit_at(2)]
	cao.orbit_angle = fposmod(cao.orbit_angle + Cao.ORBIT_SPEED * delta, TAU)
	for index in range(3):
		var start := fighter.position + previous[index]
		var next := fighter.position + cao.orbit_at(index)
		if _willow_intercepts(fighter, start, next, 7.0):
			cao.orbit_contacts[index] = 0
			continue
		var target: Fighter
		for candidate in _combat_targets(other):
			var reach := 7.0 + FIGHTER_SIZE * _body_scale(candidate) * 0.5
			if (Geometry2D.get_closest_point_to_segment(candidate.position, start, next).distance_squared_to(candidate.position) <= reach * reach
					and cover.first_hit(next, candidate.position) == null):
				target = candidate
				break
		var contact := target.get_instance_id() if target != null else 0
		if target != null and cao.orbit_contacts[index] != contact:
			_apply_damage(target, Cao.ORBIT_DAMAGE, fighter)
			target.spark_time = 0.14
			target.spark_direction = fighter.position.direction_to(target.position)
			fighter.health = mini(fighter.max_health, fighter.health + roundi(fighter.max_health * Cao.ORBIT_HEAL))
		cao.orbit_contacts[index] = contact


func _spawn_cao_clone(fighter: Fighter, other: Fighter, slot: int) -> void:
	var heading := fighter.position.direction_to(other.position)
	if heading.is_zero_approx():
		heading = fighter.facing
	var offset := heading.rotated(-0.75 if slot == 0 else 0.75) * (20.0 + float(fighter.cao.clones_remaining % 4) * 2.0)
	var at := cover.move_body(fighter.position, fighter.position + offset, FIGHTER_SIZE * 0.25)
	var clone := _make_fighter(at, fighter.color, heading, fighter.slash_sheet, CharacterRoster.CAO)
	clone.cao = null
	clone.cao_owner = fighter
	clone.half_damage = fighter.half_damage
	clone.max_health = maxi(1, roundi(fighter.max_health * Cao.CLONE_HEALTH))
	clone.health = clone.max_health
	clone.cao_clone_left = Cao.CLONE_LIFETIME
	cao_clones.append(clone)


func _step_cao_clones(delta: float) -> void:
	for index in range(cao_clones.size() - 1, -1, -1):
		var clone := cao_clones[index]
		var owner := clone.cao_owner
		clone.cao_clone_left -= delta
		if clone.health <= 0 or owner.health <= 0 or clone.cao_clone_left <= 0.0:
			cao_clones.remove_at(index)
			continue
		var opponent := _opponent_of(clone)
		clone.pose_time += delta
		clone.hit_flash = maxf(0.0, clone.hit_flash - delta)
		clone.spark_time = maxf(0.0, clone.spark_time - delta)
		clone.cao_clone_recovery = maxf(0.0, clone.cao_clone_recovery - delta)
		clone.cao_retreat = maxf(0.0, clone.cao_retreat - delta)
		clone.walking = false
		if clone.attack_tick >= 0:
			clone.attack_tick += 1
			if clone.attack_tick >= 18:
				clone.attack_tick = -1
		if clone.knockback_ticks > 0:
			_advance_knockback(clone, opponent)
			continue
		if opponent.health <= 0:
			continue
		var gap := clone.position.distance_to(opponent.position)
		var heading := clone.position.direction_to(opponent.position)
		if not heading.is_zero_approx():
			clone.facing = heading
		var old := clone.position
		if clone.cao_retreat > 0.0:
			_translate(clone, opponent, -clone.facing * Cao.CLONE_SPEED * delta)
		elif gap <= 25.0 and cover.first_hit(clone.position, opponent.position) == null:
			if clone.cao_clone_recovery <= 0.0:
				_apply_damage(opponent, Cao.CLONE_DAMAGE, clone)
				clone.attack_tick = WINDUP_TICKS
				clone.cao_clone_recovery = Cao.CLONE_ATTACK_INTERVAL
				clone.cao_retreat = FIGHTER_SIZE * 0.5 / Cao.CLONE_SPEED
		else:
			var waypoint := cover.route(clone.position, opponent.position, FIGHTER_SIZE * 0.25)
			_translate(clone, opponent, clone.position.direction_to(waypoint) * Cao.CLONE_SPEED * delta)
		clone.walking = clone.position != old


func _advance_frost(fighter: Fighter, delta: float) -> void:
	fighter.frost_left = maxf(0.0, fighter.frost_left - delta)
	fighter.deep_frost_left = maxf(0.0, fighter.deep_frost_left - delta)
	fighter.frozen_left = maxf(0.0, fighter.frozen_left - delta)


func _movement_scale(fighter: Fighter) -> float:
	var scale := fighter.tempo_scale if fighter.tempo_left > 0.0 else 1.0
	if fighter.liujing_slow_left > 0.0:
		scale = minf(scale, 1.0 - LiujingPower.COMPANION_SLOW)
	if fighter.deep_frost_left > 0.0:
		scale = minf(scale, 1.0 - ChenMagic.BOOSTED_ICE_SLOW)
	elif fighter.frost_left > 0.0:
		scale = minf(scale, 1.0 - ChenMagic.ICE_SLOW)
	if reaper_combat.slows(self, fighter):
		scale = minf(scale, ReaperPower.FIELD_PACE)
	if willow_combat.slows(self, fighter):
		scale = minf(scale, WillowPower.TREE_MOVEMENT)
	scale = minf(scale, atien_combat.slow_scale(self, fighter))
	if fighter.workshop_slow_left > 0.0:
		scale = minf(scale, fighter.workshop_slow_scale)
	return scale * (FantasyPower.TEAM_SPEED if fighter.fantasy_boost > 0.0 else 1.0)


func _advance_chen_timers(fighter: Fighter, other: Fighter, delta: float) -> void:
	var magic := fighter.chen
	var was_flying := magic.flight_left > 0.0
	magic.advance(delta)
	magic.attack_left = maxf(magic.attack_left - delta * (_fantasy_attack_rate(fighter) - 1.0), 0.0)
	if was_flying and magic.flight_left == 0.0:
		_land_chen(fighter, other)
	_update_chen_outfit(fighter)


func _update_chen_outfit(fighter: Fighter) -> void:
	var magic := fighter.chen
	var hooded := magic.boost_left > 0.0 or magic.giant_left > 0.0
	if magic.hooded == hooded:
		return
	magic.hooded = hooded
	var info := CharacterRoster.entry(CharacterRoster.CHEN)
	if fighter.hu != null or fighter.wking != null:
		return
	fighter.body_sheet = info.hood_body if hooded else info.body
	if team_online or fighter.summon_owner != null:
		return
	var meter := blue_meter if fighter == p1 else orange_meter
	meter.set_portrait(fighter.body_sheet)


func _land_chen(fighter: Fighter, other: Fighter) -> void:
	var radius := FIGHTER_SIZE * _body_scale(fighter) * 0.5
	var bounds := cover.bounds.grow(-radius)
	var at := fighter.position.clamp(bounds.position, bounds.end)
	var spacing := _body_spacing(fighter, other)
	var best := INF
	var point := at
	for distance in range(0, 129, 4):
		if distance > best:
			break
		for index in range(16 if distance > 0 else 1):
			var candidate := (at + Vector2.from_angle(TAU * index / 16.0) * distance).clamp(bounds.position, bounds.end)
			var travel := fighter.position.distance_to(candidate)
			if travel < best and cover.is_clear(candidate, radius) and not _overlaps(candidate, other.position, spacing):
				point = candidate
				best = travel
	fighter.position = point


func _control_chen(fighter: Fighter, other: Fighter, direction: Vector2,
		attack_action: StringName, skill: int, delta: float) -> void:
	var magic := fighter.chen
	fighter.pose_time += delta
	fighter.walking = false
	fighter.attack_tick = WINDUP_TICKS if magic.attack_left > 0.12 else -1
	if fighter.health <= 0 or magic.fall_left > 0.0 or fighter.stun_left > 0.0 or fighter.knockback_ticks > 0:
		magic.held_for = 0.0
		magic.ice_mode = false
		_advance_knockback(fighter, other)
		return
	if not direction.is_zero_approx():
		fighter.facing = direction.normalized()
	match skill:
		0:
			if magic.boost_left == 0.0 and magic.boost_cooldown == 0.0:
				magic.boost_left = ChenMagic.BOOST_SECONDS
				_update_chen_outfit(fighter)
		1:
			if magic.flight_left == 0.0 and magic.flight_cooldown == 0.0:
				magic.flight_left = ChenMagic.FLIGHT_SECONDS
				magic.flight_cooldown = ChenMagic.FLIGHT_COOLDOWN
		2:
			if magic.giant_left == 0.0 and magic.giant_cooldown == 0.0:
				_begin_chen_giant(fighter, other, battle_rng.randf())
				if magic.fall_left > 0.0:
					magic.held_for = 0.0
					magic.ice_mode = false
					return
	var held := _attack_held(fighter, attack_action)
	var tap := not held and magic.held_for > 0.0 and not magic.ice_mode
	magic.held_for = magic.held_for + delta * _fantasy_attack_rate(fighter) if held else 0.0
	magic.ice_mode = magic.held_for >= ChenMagic.HOLD_SECONDS
	if magic.attack_left == 0.0 and (tap or magic.ice_mode):
		chen_spells.append(ChenSpell.new(fighter, other, tap))
		magic.attack_left = ChenMagic.FIRE_RECOVERY if tap else ChenMagic.ICE_INTERVAL
	var last := fighter.position
	var speed := 1.0 + ChenMagic.FLIGHT_SPEED if magic.flight_left > 0.0 else 1.0
	_translate(fighter, other, direction * SPEED * speed * _movement_scale(fighter) * delta)
	fighter.walking = not last.is_equal_approx(fighter.position)


func _begin_chen_giant(fighter: Fighter, other: Fighter, chance: float) -> void:
	fighter.chen.giant_left = ChenMagic.GIANT_SECONDS
	if fighter.chen.flight_left == 0.0:
		_land_chen(fighter, other)
	if chance < ChenMagic.FALL_CHANCE:
		fighter.chen.fall_left = ChenMagic.FALL_SECONDS
	_update_chen_outfit(fighter)


func _step_chen_spells(delta: float) -> void:
	for index in range(chen_spells.size() - 1, -1, -1):
		var spell := chen_spells[index]
		spell.life -= delta
		if spell.life <= 0.0:
			chen_spells.remove_at(index)
			continue
		var targets := _combat_targets(spell.opponent)
		var steer := spell.direction
		var nearest := 160.0 * 160.0
		for target in targets:
			var offset := target.position - spell.position
			var distance := offset.length_squared()
			if distance < nearest and spell.direction.dot(offset.normalized()) > 0.72:
				nearest = distance
				steer = offset.normalized()
		spell.direction = Vector2.from_angle(rotate_toward(spell.direction.angle(), steer.angle(), delta * 1.2))
		var next := spell.position + spell.direction * (235.0 if spell.fire else 210.0) * delta
		var pierces := spell.fire and spell.giant
		var stopped := (_willow_intercepts(spell.owner, spell.position, next, spell.radius) if pierces
			else _projectile_stopped(spell.owner, spell.position, next, spell.damage, spell.radius * 0.45))
		if not cover.bounds.grow(12).has_point(next) or stopped:
			chen_spells.remove_at(index)
			continue
		var struck: Fighter
		var first := INF
		for target in targets:
			var point := Geometry2D.get_closest_point_to_segment(target.position, spell.position, next)
			var reach := spell.radius + 8.0 * _body_scale(target)
			var travel := spell.position.distance_squared_to(point)
			if travel < first and point.distance_squared_to(target.position) <= reach * reach:
				if pierces or cover.first_hit(spell.position, target.position) == null:
					struck = target
					first = travel
		if struck == null:
			spell.position = next
		else:
			_hit_chen_spell(spell, struck)
			chen_spells.remove_at(index)


func _hit_chen_spell(spell: ChenSpell, target: Fighter) -> void:
	_apply_damage(target, spell.damage, spell.owner)
	if not spell.fire:
		if spell.giant:
			target.frozen_left = ChenMagic.FREEZE_SECONDS
			target.attack_tick = -1
			target.walking = false
			if target.chen != null:
				target.chen.held_for = 0.0
		elif spell.boost:
			target.deep_frost_left = ChenMagic.ICE_SLOW_SECONDS
		else:
			target.frost_left = ChenMagic.ICE_SLOW_SECONDS
		return
	var magic := spell.owner.chen
	magic.fire_hits = (magic.fire_hits + 1) % ChenMagic.FIRE_HITS_FOR_BURST
	if magic.fire_hits != 0:
		return
	chen_bursts.append({"at": target.position, "left": 0.42})
	if target.health > 0:
		_apply_damage(target, ChenMagic.BURST_DAMAGE, spell.owner)
	for neighbor in _combat_targets(spell.opponent):
		if (neighbor != target and neighbor.position.distance_squared_to(target.position) <= 38.0 * 38.0
				and cover.first_hit(target.position, neighbor.position) == null):
			_apply_damage(neighbor, ChenMagic.BURST_DAMAGE, spell.owner)


func _advance_appetite(fighter: Fighter, delta: float) -> void:
	var heal := fighter.appetite.advance(delta, fighter.max_health)
	if fighter.health > 0:
		fighter.health = mini(fighter.health + heal, fighter.max_health)


func _control_dorm(fighter: Fighter, other: Fighter, direction: Vector2,
		attack_pressed: bool, skill: int, delta: float) -> void:
	var dorm := fighter.dorm
	fighter.pose_time += delta
	fighter.walking = false
	if fighter.health <= 0 or fighter.stun_left > 0.0 or fighter.knockback_ticks > 0:
		_advance_knockback(fighter, other)
		return
	_cast_dorm_skill(fighter, other, skill)
	if fighter.attack_tick >= 0:
		var previous := dorm.swing_progress
		dorm.swing_progress += 60.0 * delta * dorm.attack_rate() * _fantasy_attack_rate(fighter)
		if previous < DormLeader.IMPACT_TICK and dorm.swing_progress >= DormLeader.IMPACT_TICK:
			dorm_swings.append({"fighter": fighter, "opponent": other})
		fighter.attack_tick = floori(dorm.swing_progress) if dorm.swing_progress < DormLeader.RECOVERY_TICKS else -1
	if fighter.attack_tick < 0:
		if not direction.is_zero_approx():
			fighter.facing = direction.normalized()
		if attack_pressed:
			fighter.attack_tick = 0
			dorm.swing_progress = 0.0
			dorm.swing_dual = dorm.feast_left > 0.0
	var previous_position := fighter.position
	var rage_speed := 1.0 + DormLeader.RAGE_SPEED if dorm.rage_left > 0.0 else 1.0
	_translate(fighter, other, direction * SPEED * rage_speed * _movement_scale(fighter) * delta)
	fighter.walking = not fighter.position.is_equal_approx(previous_position)


func _cast_dorm_skill(fighter: Fighter, other: Fighter, skill: int) -> void:
	var dorm := fighter.dorm
	match skill:
		0:
			if dorm.feast_left == 0.0 and dorm.feast_cooldown == 0.0:
				dorm.feast_cast = true
				dorm.feast_left = DormLeader.SKILL_SECONDS
				dorm.shield = roundi(fighter.max_health * DormLeader.SHIELD_FRACTION)
				_update_dorm_outfit(fighter)
		1:
			if dorm.rage_left == 0.0 and dorm.rage_cooldown == 0.0:
				dorm.rage_cast = true
				dorm.rage_left = DormLeader.SKILL_SECONDS
				dorm.rage_next = 1.0
				_update_dorm_outfit(fighter)
		2:
			if dorm.ready_for_form() and other.health > 0:
				_begin_dorm_form(fighter, other)


func _begin_dorm_form(fighter: Fighter, other: Fighter) -> void:
	var dorm := fighter.dorm
	dorm.form = true
	dorm.drop_target = weakref(other)
	dorm.drop_at = other.position
	dorm.drop_left = DormLeader.DROP_SECONDS


func _step_dorm_skills(fighter: Fighter, other: Fighter, delta: float) -> void:
	var dorm := fighter.dorm
	var had_feast := dorm.feast_left > 0.0
	var had_rage := dorm.rage_left > 0.0
	var rage_step := minf(delta, dorm.rage_left)
	dorm.advance(delta)
	if had_feast != (dorm.feast_left > 0.0) or had_rage != (dorm.rage_left > 0.0):
		_update_dorm_outfit(fighter)
	if fighter.health <= 0:
		return
	if had_rage:
		dorm.rage_next -= rage_step
		while dorm.rage_next <= 0.000001:
			dorm.rage_next += 1.0
			for target in _combat_targets(other):
				if fighter.position.distance_squared_to(target.position) <= DormLeader.RAGE_RADIUS * DormLeader.RAGE_RADIUS:
					_apply_damage(target, DormLeader.RAGE_DPS, fighter)
	if dorm.drop_left <= 0.0:
		return
	var target: Fighter = dorm.drop_target.get_ref()
	dorm.drop_left = maxf(0.0, dorm.drop_left - delta)
	if target != null and target.health > 0:
		dorm.drop_at = target.position
	if dorm.drop_left <= 0.000001:
		dorm.drop_left = 0.0
		dorm.drop_target = null
		dorm.burst_left = DormEffects.QUAKE_SECONDS
		_start_dorm_shake(Vector2(0.37, 1.0).normalized(), 7.0, 0.33)
		hitstop_ticks = maxi(hitstop_ticks, 6)
		if target != null and target.health > 0:
			_apply_damage(target, roundi(target.max_health * DormLeader.FORM_FRACTION), fighter, true)


func _update_dorm_outfit(fighter: Fighter) -> void:
	if fighter.character_id != CharacterRoster.DORM:
		return
	var info := CharacterRoster.entry(CharacterRoster.DORM)
	var sheet: Texture2D = info.dual_body if fighter.dorm.feast_left > 0.0 else info.body
	fighter.body_sheet = DormLeader.rage_texture(sheet) if fighter.dorm.rage_left > 0.0 else sheet


func _dorm_slash(fighter: Fighter, other: Fighter) -> void:
	var dorm := fighter.dorm
	var reach := dorm.attack_reach()
	dorm.slash_dual = dorm.feast_left > 0.0
	dorm.slash_left = DormEffects.SLASH_SECONDS
	dorm.slash_at = fighter.position
	dorm.slash_heading = fighter.facing
	dorm.slash_reach = reach
	var damage := DormLeader.DUAL_DAMAGE if dorm.slash_dual else DormLeader.BASE_DAMAGE
	var landed := false
	for target in _combat_targets(other):
		var offset := target.position - fighter.position
		var effective_reach := reach + FIGHTER_SIZE * (_body_scale(target) - 1.0) * 0.5
		if (offset.length_squared() <= effective_reach * effective_reach
				and (offset.is_zero_approx() or offset.normalized().dot(fighter.facing) >= DormLeader.CONE)
				and cover.first_hit(fighter.position, target.position) == null):
			var previous_health := target.health
			var previous_shield := target.dorm.shield if target.dorm != null else 0
			_apply_damage(target, damage, fighter)
			target.spark_time = SPARK_SECONDS
			target.spark_direction = fighter.facing
			if target.health < previous_health or (target.dorm != null and target.dorm.shield < previous_shield):
				landed = true
				dorm_contacts.append(DormEffects.Contact.new(target.position, fighter.facing, dorm.slash_dual))
	if landed:
		hitstop_ticks = maxi(hitstop_ticks, 3 if dorm.slash_dual else 4)
		_start_dorm_shake(fighter.facing, 3.0 if dorm.slash_dual else 4.0, 0.14)
	cover.strike(fighter.position, fighter.facing, reach, DormLeader.CONE, damage, fighter.half_damage)


func _advance_jiang(fighter: Fighter, other: Fighter, direction: Vector2, attack_action: StringName, skill: int, delta: float) -> void:
	var appetite := fighter.appetite
	var speed_scale := _movement_scale(fighter)
	if appetite.roll_contact and not _combat_targets(other).any(func(target: Fighter): return _touching(fighter, target)):
		appetite.roll_contact = false
	fighter.pose_time += delta
	fighter.walking = false
	if fighter.attack_tick >= 0:
		var previous_tick := fighter.attack_tick
		fighter.attack_tick += _attack_tick_step(fighter)
		if (appetite.armored and previous_tick < ARMOR_STRIKE_IMPACT_TICKS[appetite.strike_style]
				and fighter.attack_tick >= ARMOR_STRIKE_IMPACT_TICKS[appetite.strike_style]):
			_jiang_armor_strike(fighter, other, appetite.strike_style)
		var end_tick: int = ARMOR_STRIKE_END_TICKS[appetite.strike_style] if appetite.armored else WINDUP_TICKS + ACTIVE_TICKS + RECOVERY_TICKS
		if fighter.attack_tick >= end_tick:
			fighter.attack_tick = -1
	if fighter.knockback_ticks > 0 or fighter.stun_left > 0.0 or fighter.health <= 0:
		appetite.held_for = 0.0
		appetite.rolling = false
		appetite.meteor_contact = false
		appetite.strike_buffer = 0.0
		_advance_knockback(fighter, other)
		return

	if not direction.is_zero_approx() and (not appetite.armored or fighter.attack_tick < 0):
		fighter.facing = direction.normalized()
	var was_rolling := appetite.rolling
	var held := _attack_held(fighter, attack_action)
	var tapped := not held and not was_rolling and (appetite.held_for > 0.0
		or _attack_pressed(fighter, attack_action))
	appetite.held_for = appetite.held_for + delta * _fantasy_attack_rate(fighter) if held else 0.0
	appetite.rolling = appetite.held_for >= JiangAppetite.HOLD_SECONDS
	_cast_jiang_skill(fighter, skill)
	if appetite.armored and tapped:
		appetite.strike_buffer = 0.23
	if appetite.armored and not appetite.rolling and fighter.attack_tick < 0 and appetite.strike_buffer > 0.0:
		appetite.strike_style = 1 - appetite.strike_style if appetite.combo_left > 0.0 else 0
		appetite.combo_left = 0.86
		appetite.strike_buffer = 0.0
		fighter.attack_tick = 0
		return
	if not appetite.armored and tapped and fighter.attack_tick < 0:
		_jiang_bump(fighter, other)
		return
	if appetite.rolling:
		fighter.attack_tick = -1
		appetite.strike_buffer = 0.0
		var base_bonus := METEOR_SPEED_BONUS if appetite.armored else JiangAppetite.ROLL_SPEED
		var bonus := JiangAppetite.FED_ROLL_SPEED if appetite.rolling_feast else 0.0
		var speed := SPEED * (1.0 + base_bonus + bonus) * speed_scale
		var spin_direction := -1.0 if fighter.facing.x < -0.1 or (absf(fighter.facing.x) <= 0.1 and fighter.facing.y < 0.0) else 1.0
		appetite.roll_angle = wrapf(appetite.roll_angle + spin_direction * delta * (17.0 if appetite.armored else 14.0), 0.0, TAU)
		_translate(fighter, other, fighter.facing * speed * delta)
		_roll_into_cover(fighter)
		if appetite.armored:
			_step_meteor_contact(fighter, other)
		else:
			_step_roll_contact(fighter, other)
		return
	appetite.meteor_contact = false
	if appetite.armored and fighter.attack_tick >= 0:
		return
	var previous := fighter.position
	_translate(fighter, other, direction * SPEED * speed_scale * delta)
	fighter.walking = fighter.position != previous


func _jiang_bump(fighter: Fighter, other: Fighter) -> void:
	fighter.attack_tick = WINDUP_TICKS
	# Move in short steps so a nearby target stops the charge at contact.
	var step := fighter.facing * FIGHTER_SIZE * _body_scale(fighter) / 8.0
	for index in range(4):
		_translate(fighter, other, step)
	for target in _combat_targets(other):
		var offset := target.position - fighter.position
		if (not _is_practice_ally(fighter, target) and _touching(fighter, target) and fighter.facing.dot(offset) > 0.0
				and cover.first_hit(fighter.position, target.position) == null):
			_queue_jiang_hit(fighter, target, JiangHit.BUMP, JiangAppetite.BUMP_DAMAGE, fighter.facing)
			return
	cover.strike(fighter.position, fighter.facing, 18.0 * _body_scale(fighter), 0.55, JiangAppetite.BUMP_DAMAGE, fighter.half_damage)


func _jiang_armor_strike(fighter: Fighter, other: Fighter, style: int) -> void:
	var heavy := style == 1
	var step := fighter.facing * (4.0 if heavy else 2.5)
	for index in range(4):
		_translate(fighter, other, step)
	var forward := 0.48 if heavy else 0.68
	for target in _combat_targets(other):
		var offset := target.position - fighter.position
		var reach := (36.0 if heavy else 30.0) + _body_spacing(fighter, target) - FIGHTER_SIZE
		if (not _is_practice_ally(fighter, target) and offset.length_squared() <= reach * reach
				and cover.first_hit(fighter.position, target.position) == null
				and offset.normalized().dot(fighter.facing) >= forward):
			var damage := maxi(1, roundi(target.max_health * JiangAppetite.ARMOR_HIT))
			_queue_jiang_hit(fighter, target, JiangHit.HOOK if heavy else JiangHit.JAB, damage, offset.normalized())
			return
	cover.strike(fighter.position, fighter.facing, (36.0 if heavy else 30.0) * _body_scale(fighter), forward, 8, fighter.half_damage)


func _roll_into_cover(fighter: Fighter) -> void:
	if fighter.cover_hit_left > 0.0:
		return
	var reach := FIGHTER_SIZE * _body_scale(fighter) * 0.5 + 3.0
	var contact := cover.first_hit(fighter.position, fighter.position + fighter.facing * reach)
	if contact != null:
		cover.damage(contact.obstacle, 10 if fighter.appetite.armored else 5, fighter.half_damage)
		fighter.cover_hit_left = 0.55


func _step_meteor_contact(fighter: Fighter, other: Fighter) -> void:
	var appetite := fighter.appetite
	var touching := false
	for target in _combat_targets(other):
		var offset := target.position - fighter.position
		var reach := _body_spacing(fighter, target) + 9.0
		if offset.length_squared() > reach * reach:
			continue
		touching = true
		if (_is_practice_ally(fighter, target) or appetite.meteor_contact or appetite.meteor_cooldown > 0.0
				or cover.first_hit(fighter.position, target.position) != null
				or offset.normalized().dot(fighter.facing) < 0.30):
			continue
		appetite.meteor_contact = true
		appetite.meteor_cooldown = JiangAppetite.METEOR_COOLDOWN
		var damage := maxi(1, roundi(target.max_health * JiangAppetite.METEOR_HIT))
		_queue_jiang_hit(fighter, target, JiangHit.METEOR, damage, offset.normalized())
		return
	if not touching:
		appetite.meteor_contact = false


func _queue_jiang_hit(attacker: Fighter, target: Fighter, kind: JiangHit, damage: int, direction: Vector2) -> void:
	jiang_hits.append({"attacker": attacker, "target": target, "kind": kind, "damage": damage, "direction": direction})


func _resolve_jiang_hits() -> void:
	# Both players can commit hits in the same physics tick.
	for hit in jiang_hits:
		var target: Fighter = hit.target
		var direction: Vector2 = hit.direction
		if hit.kind == JiangHit.BUMP:
			_apply_damage(target, hit.damage, hit.attacker)
			target.spark_time = SPARK_SECONDS
			target.spark_direction = direction
			continue
		_receive_push_hit(hit.attacker, target, direction, hit.damage)
		if hit.kind == JiangHit.ROLL:
			hitstop_ticks = maxi(hitstop_ticks, 2)
			continue
		var strength: int = hit.kind - JiangHit.ROLL
		target.hit_flash = 0.19
		if not training_mode:
			target.knockback = direction * (3.0 + strength * 1.5)
			target.knockback_ticks = 5
		hitstop_ticks = maxi(hitstop_ticks, 3 + strength)
		target.impact_left = JIANG_IMPACT_SECONDS
		target.impact_at = target.position - direction * 11.0 + Vector2(0, -5)
		target.impact_direction = direction
		target.impact_strength = strength
	jiang_hits.clear()


func _step_roll_contact(fighter: Fighter, other: Fighter) -> void:
	var appetite := fighter.appetite
	if appetite.roll_contact:
		return
	for target in _combat_targets(other):
		var offset := target.position - fighter.position
		if (_is_practice_ally(fighter, target) or not _touching(fighter, target)
				or cover.first_hit(fighter.position, target.position) != null
				or offset.normalized().dot(fighter.facing) < 0.30):
			continue
		appetite.roll_contact = true
		var damage := maxi(1, roundi(target.max_health * JiangAppetite.ROLL_HIT_FRACTION))
		if appetite.rolling_feast:
			damage += JiangAppetite.FED_ROLL_DAMAGE
		_queue_jiang_hit(fighter, target, JiangHit.ROLL, damage, offset.normalized())
		return


func _cast_jiang_skill(fighter: Fighter, skill: int) -> void:
	var appetite := fighter.appetite
	match skill:
		0:
			if appetite.feast_left == 0.0 and appetite.cooldown_left == 0.0:
				_eat_food(fighter, battle_rng.randi_range(0, FOOD_COLORS.size() - 1))
		1:
			if appetite.food_cooldown == 0.0 and fighter.food_left == 0.0:
				var bounds := cover.bounds.grow(-FOOD_PICKUP_RADIUS)
				for attempt in range(12):
					var at := Vector2(battle_rng.randf_range(bounds.position.x, bounds.end.x),
						battle_rng.randf_range(bounds.position.y, bounds.end.y)).round()
					if cover.is_clear(at, 5.0):
						fighter.food_position = at
						fighter.food_kind = battle_rng.randi_range(0, FOOD_COLORS.size() - 1)
						fighter.food_left = FOOD_SECONDS
						appetite.food_cooldown = JiangAppetite.FOOD_COOLDOWN
						break
		2:
			if not appetite.armored:
				appetite.armored = true
				fighter.attack_tick = -1
				fighter.health = mini(fighter.max_health, fighter.health + roundi(fighter.max_health * JiangAppetite.ARMOR_HEAL))
				fighter.transform_left = 0.42
				_update_jiang_outfit(fighter)


func _eat_food(fighter: Fighter, kind: int) -> void:
	if fighter.appetite == null:
		fighter.appetite = JiangAppetite.new()
	fighter.appetite.eat()
	fighter.meal_kind = kind
	fighter.meal_left = 0.55


func _step_food(owner: Fighter, delta: float) -> void:
	if owner.food_left <= 0.0:
		return
	owner.food_left = 0.0 if owner.food_left <= delta + 0.000001 else owner.food_left - delta
	if owner.food_left == 0.0:
		return
	var nearest: Fighter
	var best_distance := INF
	for fighter in _main_and_summoned():
		if fighter.health <= 0 or (fighter.appetite != null and fighter.appetite.feast_left > 0.0):
			continue
		var distance: float = fighter.position.distance_squared_to(owner.food_position)
		var reach := FOOD_PICKUP_RADIUS + FIGHTER_SIZE * (_body_scale(fighter) - 1.0) * 0.5
		if distance <= reach * reach and distance < best_distance:
			nearest = fighter
			best_distance = distance
	if nearest != null:
		_eat_food(nearest, owner.food_kind)
		owner.food_left = 0.0


func _body_scale(fighter: Fighter) -> float:
	if fighter.cao_owner != null:
		return 0.5
	if fighter.wking != null:
		return 1.0
	if fighter.chen != null and fighter.chen.giant_left > 0.0:
		return ChenMagic.GIANT_SCALE
	return fighter.appetite.body_scale() if fighter.appetite != null else 1.0


func _body_spacing(first: Fighter, second: Fighter) -> float:
	return FIGHTER_SIZE * (_body_scale(first) + _body_scale(second)) * 0.5


func _touching(first: Fighter, second: Fighter) -> bool:
	return _overlaps(first.position, second.position, _body_spacing(first, second) + 4.0)


func _translate(fighter: Fighter, other: Fighter, motion: Vector2) -> void:
	if fighter.liujing_domain != 0:
		return
	var radius := FIGHTER_SIZE * _body_scale(fighter) * 0.5
	var next: Vector2
	if ((fighter.fantasy != null and fighter.fantasy.grace_left > 0.0)
			or (fighter.liujing != null and fighter.liujing.flow) or (fighter.chen != null and fighter.chen.flight_left > 0.0)):
		var bounds := cover.bounds.grow(-radius)
		next = (fighter.position + motion).clamp(bounds.position, bounds.end)
	else:
		next = cover.move_body(fighter.position, fighter.position + motion, radius)
	if team_online:
		for blocker in team_players:
			if blocker != fighter and blocker.health > 0 and _body_blocks_move(fighter, blocker, next):
				return
	elif _body_blocks_move(fighter, other, next):
		return
	fighter.position = next


func _body_blocks_move(fighter: Fighter, blocker: Fighter, next: Vector2) -> bool:
	if blocker.rx != null and blocker.rx.air_left > 0.0:
		return false
	if blocker.atien_unit != null or fighter.atien_unit != null:
		return false
	var spacing := _body_spacing(fighter, blocker)
	if not _overlaps(next, blocker.position, spacing):
		return false
	# A size increase can create an overlap. Allow a fighter to move out of it.
	return (not _overlaps(fighter.position, blocker.position, spacing)
		or next.distance_squared_to(blocker.position) <= fighter.position.distance_squared_to(blocker.position))


func _overlaps(first: Vector2, second: Vector2, spacing := float(FIGHTER_SIZE)) -> bool:
	var separation := (first - second).abs()
	return separation.x < spacing and separation.y < spacing


func _resolve_recalls() -> void:
	if team_online:
		for fighter in _main_and_summoned():
			if fighter.health > 0 and fighter.liujing_domain == 0 and fighter.recall.return_due():
				var radius := FIGHTER_SIZE * _body_scale(fighter) * 0.5
				var clear := cover.is_clear(fighter.recall.anchor, radius)
				for blocker in team_players:
					if blocker != fighter and blocker.health > 0 and _overlaps(fighter.recall.anchor, blocker.position):
						clear = false
						break
				_complete_recall(fighter, clear)
		return
	if p1.liujing_domain != 0 or p2.liujing_domain != 0:
		return
	var first_due := p1.recall.return_due()
	var second_due := p2.recall.return_due()
	var first_lands := first_due and not _overlaps(p1.recall.anchor, p2.position) and cover.is_clear(p1.recall.anchor, FIGHTER_SIZE * _body_scale(p1) * 0.5)
	var second_lands := second_due and not _overlaps(p2.recall.anchor, p1.position) and cover.is_clear(p2.recall.anchor, FIGHTER_SIZE * _body_scale(p2) * 0.5)
	if first_lands and second_lands and _overlaps(p1.recall.anchor, p2.recall.anchor):
		first_lands = false
		second_lands = false
	if first_due:
		_complete_recall(p1, first_lands)
	if second_due:
		_complete_recall(p2, second_lands)


func _complete_recall(fighter: Fighter, landed: bool) -> void:
	fighter.recall.complete(fighter.position, landed)
	if landed:
		fighter.position = fighter.recall.anchor


func _swing_active(fighter: Fighter) -> bool:
	return fighter.attack_tick >= WINDUP_TICKS and fighter.attack_tick < WINDUP_TICKS + ACTIVE_TICKS


func _can_hit(fighter: Fighter, offset: Vector2) -> bool:
	if (fighter.fantasy != null or fighter.liujing != null or fighter.liujing_companion or fighter.reaper != null
			or fighter.willow != null or fighter.wu != null or fighter.rx != null or fighter.workshop != null):
		return false
	return (not fighter.uses_ink and not fighter.uses_lantern and not fighter.is_jiang and fighter.wking == null
		and fighter.song == null and fighter.wang == null and fighter.chen == null and fighter.hu == null and fighter.cao == null and fighter.dorm == null
		and _swing_active(fighter) and not fighter.swing_connected
		and cover.first_hit(fighter.position, fighter.position + offset) == null
		and offset.length_squared() <= ATTACK_RANGE * ATTACK_RANGE
		and fighter.facing.dot(offset.normalized()) >= cos(ATTACK_HALF_ANGLE))


func _resolve_strikes() -> void:
	if team_online:
		# All selectable fighters use their character-specific attack paths.
		return
	var offset := p2.position - p1.position
	# Resolve both before applying damage so simultaneous strikes can trade.
	var first_hit := p2.health > 0 and not _is_practice_ally(p1, p2) and _can_hit(p1, offset)
	var second_hit := not training_mode and _can_hit(p2, -offset)
	if first_hit:
		p1.swing_connected = true
		_receive_push_hit(p1, p2, offset.normalized(), ATTACK_DAMAGE)
	if second_hit:
		p2.swing_connected = true
		_receive_push_hit(p2, p1, -offset.normalized(), ATTACK_DAMAGE)
	if first_hit or second_hit:
		hitstop_ticks = HITSTOP_TICKS


func _receive_push_hit(attacker: Fighter, fighter: Fighter, direction: Vector2, damage: int, push_ticks := 0) -> void:
	if _combat_invulnerable(fighter) or attacker.liujing_domain != fighter.liujing_domain or (team_online and _same_team(attacker, fighter)):
		return
	if fighter.recall.phase == RiftRecall.Phase.WINDUP:
		_complete_recall(fighter, false)
	var could_revive := fighter.wking != null and not fighter.wking.spent
	_apply_damage(fighter, damage, attacker)
	if could_revive and fighter.wking.phase_two:
		return
	_push_fighter(attacker, fighter, direction, push_ticks)
	fighter.spark_time = SPARK_SECONDS
	fighter.spark_direction = direction


func _push_fighter(attacker: Fighter, fighter: Fighter, direction: Vector2, push_ticks := 0) -> void:
	if _combat_invulnerable(fighter) or attacker.liujing_domain != fighter.liujing_domain:
		return
	fighter.attack_tick = -1
	var extra_push := 1.5 if attacker.lantern.covers(attacker.position) else 1.0
	fighter.knockback = direction * KNOCKBACK_PER_TICK * extra_push
	fighter.knockback_ticks = push_ticks if push_ticks > 0 else KNOCKBACK_TICKS
	fighter.walking = false
	if fighter.liujing_companion or (training_mode and fighter == p2 and push_ticks == 0):
		fighter.knockback_ticks = 0


func _reaper_invulnerable(fighter: Fighter) -> bool:
	return fighter.reaper != null and fighter.reaper.protected_left > 0.0


func _combat_invulnerable(fighter: Fighter) -> bool:
	return (_reaper_invulnerable(fighter) or (fighter.willow != null and fighter.willow.invulnerable())
		or (fighter.rx != null and fighter.rx.air_left > 0.0) or atien_combat.obscured(fighter))


func _apply_damage(fighter: Fighter, amount: int, source: Fighter = null, fixed_damage := false) -> void:
	if _combat_invulnerable(fighter):
		return
	if source != null:
		if fighter.liujing_domain != source.liujing_domain or (team_online and source != fighter and _same_team(source, fighter)):
			return
	var damage := amount
	if source != null and source.reaper != null and source.character_id != CharacterRoster.REAPER and source.reaper.death:
		damage = roundi(damage * ReaperPower.DEATH_BONUS)
	if not fixed_damage:
		if _protected_by_lantern(fighter):
			damage = roundi(damage * LanternWard.DAMAGE_SCALE)
		if fighter.wking != null and fighter.wking.phase_two and fighter.wking.lamp_left > 0.0:
			damage = roundi(damage * 0.70)
		if fighter.appetite != null and fighter.appetite.armored:
			damage = fighter.appetite.reduce_damage(damage)
		if fighter.dorm != null and fighter.dorm.form:
			damage = roundi(damage * (1.0 - DormLeader.FORM_BONUS))
	if source != null and source.half_damage:
		# Health is integral. Carry odd half-points across incoming summon hits.
		var total := damage + fighter.half_damage_remainder
		damage = total >> 1
		fighter.half_damage_remainder = total & 1
	if fighter.workshop != null and fighter.workshop.shield > 0 and damage > 0:
		damage = fighter.workshop.absorb(damage)
	if fighter.fantasy_shield > 0 and damage > 0 and fighter.health > 0:
		var shielded := mini(damage, fighter.fantasy_shield)
		fighter.fantasy_shield -= shielded
		damage -= shielded
		if fighter.fantasy_shield == 0:
			fantasy_combat.clip_pose(fighter, fighter.facing, FantasyPower.Cue.WARD, 0.38, 33.0)
	if damage > 0 and fighter.health > 0:
		if source != null and source.dorm != null and source.dorm.form and source.health > 0:
			source.health = mini(source.max_health, source.health + roundi(source.max_health * DormLeader.LEECH))
		if fighter.dorm != null:
			if fighter.character_id == CharacterRoster.DORM:
				fighter.dorm.hits_taken += 1
			var absorbed := mini(fighter.dorm.shield, damage)
			fighter.dorm.shield -= absorbed
			damage -= absorbed
	if fighter.wang_owner != null and damage > 0:
		fighter.health = 0
		return
	if fighter.cao != null and fighter.cao.echo_left > 0.0:
		fighter.cao.echo_loss += clampi(damage, 0, fighter.health)
	var health_lost := mini(fighter.health, damage)
	fighter.health = maxi(fighter.health - damage, 0)
	if health_lost > 0:
		_register_combat_feedback(fighter, source, health_lost, fixed_damage)
	if damage > 0 and fighter.wang != null and fighter.wang.empowered:
		fighter.wang.clean_rush = false
	fighter.hit_flash = HIT_FLASH_SECONDS
	if fighter.health == 0:
		_handle_defeat(fighter)


func _register_combat_feedback(target: Fighter, source: Fighter, amount: int, heavy: bool) -> void:
	var strength := clampf(float(amount) / 15.0, 0.20, 1.0)
	var play_contact := target.feedback_left < 0.10 or strength > target.feedback_strength + 0.25
	if not play_contact:
		return
	target.feedback_left = CombatFeedback.DURATION
	target.feedback_strength = strength
	target.feedback_ranged = source == null or source.position.distance_squared_to(target.position) > 64.0 * 64.0
	target.feedback_heading = -target.facing if source == null else source.position.direction_to(target.position)
	if target.feedback_heading.is_zero_approx():
		target.feedback_heading = -target.facing
	if source == null:
		target.feedback_tint = target.color
	elif source.wking != null or (source.summon_owner != null and source.summon_owner.wking != null):
		target.feedback_tint = WkingEffects.RED
	else:
		target.feedback_tint = CharacterRoster.entry(source.character_id).accent
	if heavy or (not target.feedback_ranged and amount >= 7):
		hitstop_ticks = maxi(hitstop_ticks, 3 if heavy or amount >= 14 else 2)
	if team_online and team_players[team_session.slot].position.distance_squared_to(target.position) > 340.0 * 340.0:
		return
	var audio := heavy_contact_audio if heavy or amount >= 10 else light_contact_audio
	if DisplayServer.get_name() != "headless" and is_instance_valid(audio):
		audio.play()


func _handle_defeat(fighter: Fighter) -> void:
	if fighter.atien != null or fighter.atien_unit != null:
		atien_combat.defeated(fighter)
	if fighter.wu_clone_kind != WuPower.Clone.NONE:
		wu_combat.dismiss_clone(fighter)
	if fighter.reaper != null:
		reaper_combat.end_flurry(fighter, false)
	var power := fighter.wking
	if power != null and not power.spent:
		power.spent = true
		power.phase_two = true
		power.revive_left = 0.88
		power.attack_left = 0.0
		power.phase_lamp_next = 0.0
		power.phase_ink_next = 0.0
		power.lamp_left = 0.0
		power.call_remaining = 0
		power.mark_left = 0.0
		power.heal_fraction = 0.0
		fighter.health = fighter.max_health
		fighter.stun_left = 0.0
		fighter.wang_down_left = 0.0
		fighter.knockback_ticks = 0
		fighter.attack_tick = -1
		fighter.hit_flash = 0.0
		fighter.tempo_left = 0.0
		return
	if training_mode and fighter == p2:
		dummy_repair_left = DUMMY_REPAIR_SECONDS


func _control_wking(fighter: Fighter, other: Fighter, direction: Vector2,
	attack_action: StringName, skill: int, delta: float) -> void:
	var power := fighter.wking
	fighter.walking = false
	fighter.pose_time += delta
	if fighter.knockback_ticks > 0:
		_advance_knockback(fighter, other)
		return
	if fighter.stun_left > 0.0 or fighter.health <= 0:
		return
	if not direction.is_zero_approx():
		fighter.facing = direction.normalized()
	var extra := _wking_extra_inputs(fighter)
	if extra & Lan.WKING_BLINK:
		_blink_wking(fighter)
	if extra & Lan.WKING_BORROW:
		_cast_wking_borrow(fighter, other)
	if fighter.attack_tick >= 0:
		fighter.attack_tick = -1 if power.attack_left <= 0.06 else fighter.attack_tick + 1
	if fighter.song != null and fighter.song.spin_left > 0.0:
		fighter.song.rotation = wrapf(fighter.song.rotation + delta * TAU * 2.15, 0.0, TAU)
		_step_song_spin_hits(fighter, other)
	if power.phase_two:
		if skill == 0 and other.health > 0 and power.pencil_marks > 0 and power.eraser_left == 0.0:
			power.eraser_left = WkingPower.ERASER_INTERVAL
			_launch_wking_shot(fighter, other, WkingWeapon.ERASER)
	else:
		match skill:
			0:
				if power.lamp_cooldown == 0.0:
					power.borrow_lamp(fighter.position)
			1:
				if power.call_cooldown == 0.0:
					power.call_spirit()
			2:
				if (not power.spent and erase_target == null and other.health > 0 and other.liujing_domain == 0
						and not _combat_invulnerable(other)):
					power.spent = true
					erase_target = other
					erase_elapsed = 0.0
					erase_overlay.queue_redraw()
					return
	if _attack_held(fighter, attack_action) and power.attack_left == 0.0 and other.health > 0:
		power.attack_left = WkingPower.PENCIL_INTERVAL if power.phase_two else WkingPower.ORB_INTERVAL
		_launch_wking_shot(fighter, other, WkingWeapon.PENCIL if power.phase_two else WkingWeapon.ORB)
		fighter.attack_tick = 0
	var previous := fighter.position
	var speed_scale := _movement_scale(fighter)
	_translate(fighter, other, direction * SPEED * speed_scale * delta)
	fighter.walking = fighter.position != previous


func _wking_extra_inputs(fighter: Fighter) -> int:
	if team_online:
		return online_input[fighter.team_slot]
	if online_mode:
		return online_input[0 if fighter == p1 else 1]
	var inputs := Lan.WKING_BORROW if Input.is_action_just_pressed(&"wking_borrow") else 0
	return inputs | (Lan.WKING_BLINK if Input.is_action_just_pressed(&"wking_blink") else 0)


func _blink_wking(fighter: Fighter) -> void:
	var origin := fighter.position
	var radius := FIGHTER_SIZE * _body_scale(fighter) * 0.5
	var bounds := cover.bounds.grow(-radius)
	var distance := 2.0 * FIGHTER_SIZE * _body_scale(fighter)
	var blockers := team_players if team_online else _main_and_summoned()
	for check in range(25):
		var point := origin + fighter.facing * distance * (1.0 - float(check) / 25.0)
		if not bounds.has_point(point) or not cover.is_clear(point, radius):
			continue
		if blockers.any(func(unit: Fighter) -> bool:
			return unit != fighter and unit.health > 0 and _overlaps(point, unit.position, _body_spacing(fighter, unit))
		):
			continue
		fighter.position = point
		break
	fighter.wking.blink_from = origin
	fighter.wking.blink_to = fighter.position
	fighter.wking.blink_left = WkingPower.BLINK_VFX_SECONDS


func _cast_wking_borrow(fighter: Fighter, other: Fighter) -> void:
	if other.health <= 0:
		return
	var id := royal_candidates[battle_rng.randi_range(0, royal_candidates.size() - 1)]
	var prefix := ""
	if id == CharacterRoster.HU:
		prefix = "借招 · "
		id = royal_candidates[(royal_candidates.find(id) + 1 + battle_rng.randi_range(0, royal_candidates.size() - 2)) % royal_candidates.size()]
	if _cast_borrowed_ultimate(fighter, other, id):
		fighter.wking.borrow_name = prefix + _hu_copy_name(id)
		fighter.wking.borrow_target = other.position
		fighter.wking.borrow_left = WkingPower.BORROW_VFX_SECONDS


func _step_erase(delta: float) -> void:
	var before := erase_elapsed
	erase_elapsed += delta
	if before < WkingPower.ERASE_HIT_TIME and erase_elapsed >= WkingPower.ERASE_HIT_TIME:
		erase_target.health = 0
		erase_target.knockback_ticks = 0
		erase_target.attack_tick = -1
		_handle_defeat(erase_target)
		erase_target.erased = erase_target.health == 0
	if erase_elapsed >= WkingPower.ERASE_DURATION:
		erase_target = null
		erase_elapsed = 0.0


func _advance_wking(fighter: Fighter, other: Fighter, delta: float) -> void:
	var power := fighter.wking
	if fighter.health <= 0:
		return
	power.advance(delta)
	power.attack_left = maxf(power.attack_left - delta * (_fantasy_attack_rate(fighter) - 1.0), 0.0)
	if power.phase_two:
		_advance_wking_phase_two(fighter, other, delta)
		return
	if power.lamp_left > 0.0:
		var elapsed := minf(power.lamp_left, delta)
		if fighter.position.distance_to(power.lamp_at) <= WkingPower.LAMP_RADIUS:
			power.heal_fraction += fighter.max_health * 0.02 * elapsed
			var heal := floori(power.heal_fraction + 0.000001)
			fighter.health = mini(fighter.max_health, fighter.health + heal)
			power.heal_fraction = maxf(0.0, power.heal_fraction - heal)
		power.lamp_left = maxf(0.0, power.lamp_left - delta)
		if power.lamp_left <= 0.000001:
			power.lamp_left = 0.0
			power.heal_fraction = 0.0
			power.flash_left = 0.56
			if other.health > 0 and other.position.distance_to(power.lamp_at) <= WkingPower.FLASH_RADIUS:
				other.stun_left = maxf(other.stun_left, 1.0)
				other.attack_tick = -1
	if power.mark_left > 0.0:
		power.mark_left = maxf(0.0, power.mark_left - delta)
		if power.mark_left == 0.0:
			_wking_call_effect(fighter, other, 0.10)
	if power.call_remaining <= 0:
		return
	power.call_next -= delta
	if power.call_next > 0.000001:
		return
	power.call_next += WkingPower.CALL_INTERVAL
	power.call_remaining -= 1
	power.call_pulse = 0.24
	_wking_call_effect(fighter, other, 0.01, 2)
	if power.call_remaining == 0:
		match power.summon_tier:
			1:
				var ally := fighter.health * 2 <= fighter.max_health
				var target := fighter if ally else other
				target.tempo_scale = 1.2 if ally else 0.8
				target.tempo_left = 2.5
			2:
				power.mark_left = 0.75
			3:
				_wking_call_effect(fighter, other, 0.20)


func _wking_call_effect(fighter: Fighter, other: Fighter, fraction: float, fixed_damage := 0) -> void:
	if fighter.health * 2 <= fighter.max_health:
		fighter.health = mini(fighter.max_health, fighter.health + roundi(fighter.max_health * fraction))
	elif other.health > 0:
		_apply_damage(other, fixed_damage if fixed_damage > 0 else roundi(other.max_health * fraction), fighter)
		other.wking_flash_left = 0.22


func _advance_wking_phase_two(fighter: Fighter, other: Fighter, delta: float) -> void:
	var power := fighter.wking
	power.lamp_at = fighter.position
	power.phase_lamp_next -= delta
	if power.phase_lamp_next <= 0.0:
		power.phase_lamp_next += 5.0
		power.lamp_left = 5.0
	power.phase_ink_next -= delta
	if other.health <= 0 or power.phase_ink_next > 0.0:
		return
	power.phase_ink_next = 0.46
	power.call_pulse = 0.24
	_apply_damage(other, 2, fighter)
	other.wking_flash_left = 0.18
	power.phase_marks += 1
	if not power.phase_sealed and power.phase_marks == 6:
		power.phase_sealed = true
		power.phase_marks = 0
	elif power.phase_sealed and power.phase_marks == 8:
		power.phase_sealed = false
		power.phase_marks = 0
		if other.health > 0:
			_apply_damage(other, roundi(other.max_health * 0.25), fighter)


func _launch_wking_shot(fighter: Fighter, other: Fighter, kind: WkingWeapon) -> void:
	var shot := WkingShot.new(fighter, other, kind)
	shot.direction = fighter.position.direction_to(other.position)
	if shot.direction.is_zero_approx():
		shot.direction = fighter.facing
	shot.position = fighter.position + shot.direction * 11.0
	wking_shots.append(shot)


func _step_wking_shots(delta: float) -> void:
	for shot: WkingShot in wking_shots.duplicate():
		var target: Fighter = shot.target
		shot.life -= delta
		if shot.kind != WkingWeapon.ERASER:
			if target.health <= 0:
				var available := _combat_targets(_opponent_of(shot.owner))
				if available.is_empty():
					wking_shots.erase(shot)
					continue
				target = available[0]
				shot.target = target
			var toward: Vector2 = shot.position.direction_to(target.position)
			if not toward.is_zero_approx():
				shot.direction = toward
			var step := (235.0 if shot.kind == WkingWeapon.ORB else 330.0) * delta
			var reach := 8.0 * _body_scale(target)
			var arrived := shot.life <= 0.0 or shot.position.distance_to(target.position) <= step + reach
			var next := shot.position + shot.direction * step
			if _willow_intercepts(shot.owner, shot.position, target.position if arrived else next, 5.0):
				wking_shots.erase(shot)
				continue
			if arrived:
				_hit_wking_shot(shot)
				wking_shots.erase(shot)
				continue
			_advance_wking_trail(shot, next, delta)
			continue
		if shot.life <= 0.0 or not cover.bounds.grow(14).has_point(shot.position) or target.health <= 0:
			wking_shots.erase(shot)
			continue
		var desired: Vector2 = shot.position.direction_to(target.position)
		shot.direction = Vector2.from_angle(rotate_toward(shot.direction.angle(), desired.angle(), 11.0 * delta))
		var next: Vector2 = shot.position + shot.direction * 275.0 * delta
		if _projectile_stopped(shot.owner, shot.position, next, ArenaCover.CRATE_HP, 4.0):
			wking_shots.erase(shot)
			continue
		var closest := Geometry2D.get_closest_point_to_segment(target.position, shot.position, next)
		var reach := 15.0 * _body_scale(target)
		if closest.distance_squared_to(target.position) <= reach * reach:
			_hit_wking_shot(shot)
			wking_shots.erase(shot)
			continue
		_advance_wking_trail(shot, next, delta)


func _advance_wking_trail(shot: WkingShot, next: Vector2, delta: float) -> void:
	shot.trail_clock += delta
	if shot.trail_clock >= 0.033:
		shot.trail_clock = 0.0
		shot.trail.push_front(shot.position)
		if shot.trail.size() > 10:
			shot.trail.pop_back()
	shot.position = next


func _hit_wking_shot(shot: WkingShot) -> void:
	var power := shot.owner.wking
	match shot.kind:
		WkingWeapon.ORB:
			_receive_push_hit(shot.owner, shot.target, shot.direction, WkingPower.ORB_DAMAGE, WkingPower.ORB_KNOCKBACK_TICKS)
		WkingWeapon.PENCIL:
			power.pencil_marks += 1
			_receive_push_hit(shot.owner, shot.target, shot.direction, WkingPower.PENCIL_DAMAGE, WkingPower.PENCIL_KNOCKBACK_TICKS)
		WkingWeapon.ERASER:
			if power.pencil_marks > 0:
				power.pencil_marks -= 1
				_apply_damage(shot.target, roundi(shot.target.max_health / 3.0), shot.owner)
			else:
				return
	shot.target.wking_flash_left = 0.22


func _in_ink_range(fighter: Fighter, target: Fighter) -> bool:
	var distance := fighter.position.distance_squared_to(target.position)
	return target.health > 0 and distance <= LN_SKILL_RANGE * LN_SKILL_RANGE


func _ink_lock_target(fighter: Fighter, opponent: Fighter) -> Fighter:
	var nearest: Fighter
	var best := LN_LOCK_RANGE * LN_LOCK_RANGE
	for target in _combat_targets(opponent):
		var distance := fighter.position.distance_squared_to(target.position)
		if distance <= best and (nearest == null or distance < best):
			best = distance
			nearest = target
	return nearest


func _ink_crate(fighter: Fighter) -> ArenaCover.Obstacle:
	var contact := cover.first_hit(fighter.position, fighter.position + fighter.facing * LN_LOCK_RANGE)
	return contact.obstacle if contact != null and contact.obstacle.breakable else null


func _face_ink_target(fighter: Fighter, target: Fighter) -> void:
	if not fighter.position.is_equal_approx(target.position):
		fighter.facing = fighter.position.direction_to(target.position)


func _is_practice_ally(fighter: Fighter, target: Fighter) -> bool:
	return training_mode and training_ally and fighter == p1 and target == p2


func _training_can_switch_side() -> bool:
	return p1.uses_ink or p1.uses_lantern or p1.fantasy != null or p1.willow != null or p1.atien != null


func _protected_by_lantern(fighter: Fighter) -> bool:
	if team_online:
		for ally in _main_and_summoned():
			if ally.health > 0 and _same_team(ally, fighter) and ally.lantern.covers(fighter.position):
				return true
		return false
	return (fighter.lantern.covers(fighter.position)
		or (_is_practice_ally(p1, fighter) and p1.lantern.covers(fighter.position)))


func _heal_in_lantern(fighter: Fighter, delta: float) -> void:
	if fighter.health <= 0 or fighter.health >= fighter.max_health or not _protected_by_lantern(fighter):
		fighter.lantern_heal = 0.0
		return
	fighter.lantern_heal += LanternWard.HEAL_PER_SECOND * delta
	var whole := floori(fighter.lantern_heal + 0.00001)
	if whole > 0:
		fighter.health = mini(fighter.health + whole, fighter.max_health)
		fighter.lantern_heal = maxf(fighter.lantern_heal - whole, 0.0)


func _cast_lantern_skill(fighter: Fighter, other: Fighter, skill: int) -> bool:
	var ward := fighter.lantern
	if not ward.can_cast(skill):
		return false
	match skill:
		0:
			ward.light(fighter.position)
		1:
			var step := fighter.facing * (LanternWard.DASH_DISTANCE / 12.0)
			for index in range(12):
				var previous := fighter.position
				_translate(fighter, other, step)
				if fighter.position.is_equal_approx(previous):
					break
			ward.carry(fighter.position)
		2:
			ward.extinguish()
			_lantern_flash(fighter, other, ward.flash_position)
	return true


func _lantern_flash(fighter: Fighter, other: Fighter, at: Vector2) -> void:
	for target in _combat_targets(other):
		var close := target.position.distance_squared_to(at) <= LanternWard.FLASH_RADIUS * LanternWard.FLASH_RADIUS
		if close and not _is_practice_ally(fighter, target):
			target.stun_left = LanternWard.STUN_SECONDS
			target.attack_tick = -1
			if target.recall.phase == RiftRecall.Phase.WINDUP:
				_complete_recall(target, false)


func _cast_ln_skill(fighter: Fighter, target: Fighter, skill: int) -> bool:
	if not _in_ink_range(fighter, target) or target.ink_marks < LN_SKILL_COSTS[skill]:
		return false
	if (skill == 1 and target.ink_seal) or (skill == 2 and not target.ink_seal):
		return false
	var allied := _is_practice_ally(fighter, target)
	_face_ink_target(fighter, target)
	target.ink_marks -= LN_SKILL_COSTS[skill]
	match skill:
		0:
			target.tempo_scale = 1.0 + LN_TEMPO_CHANGE if allied else 1.0 - LN_TEMPO_CHANGE
			target.tempo_left = LN_TEMPO_SECONDS
			_flash_ink(target, allied, InkEffect.TEMPO, 0.28)
		1:
			target.ink_seal = true
			_flash_ink(target, allied, InkEffect.SEAL, 0.34)
		2:
			target.ink_seal = false
			var amount := roundi(target.max_health * LN_FOLD_FRACTION)
			if allied:
				target.health = mini(target.max_health, target.health + amount)
			else:
				_apply_damage(target, amount, fighter)
			_flash_ink(target, allied, InkEffect.FOLD, 0.40)
	return true


func _flash_ink(target: Fighter, allied: bool, effect: InkEffect, duration: float) -> void:
	target.ink_allied = allied
	target.ink_effect = effect
	target.ink_effect_duration = duration
	target.ink_stamp_left = duration


func _step_ink_shots(delta: float) -> void:
	var step := INK_SPEED * delta
	for index in range(ink_shots.size() - 1, -1, -1):
		var shot := ink_shots[index]
		var target := shot.target
		if target != null and target.health <= 0:
			ink_shots.remove_at(index)
			continue
		var aim := target.position if target != null else shot.aim
		var next := shot.position.move_toward(aim, step)
		if target == null:
			if _projectile_stopped(shot.owner, shot.position, next, INK_DAMAGE, 2.0) or next == aim:
				ink_shots.remove_at(index)
			else:
				shot.position = next
			continue
		var reach := INK_HIT_RADIUS + step + FIGHTER_SIZE * (_body_scale(target) - 1.0) * 0.5
		var arrived := shot.position.distance_squared_to(target.position) <= reach * reach
		var trace := aim if arrived else next
		if _projectile_stopped(shot.owner, shot.position, trace, INK_DAMAGE, 2.0):
			ink_shots.remove_at(index)
		elif arrived:
			var allied := _is_practice_ally(shot.owner, target)
			target.ink_marks += 1
			_flash_ink(target, allied, InkEffect.STAMP, INK_STAMP_SECONDS)
			if not allied:
				_apply_damage(target, INK_DAMAGE, shot.owner)
			ink_shots.remove_at(index)
		else:
			shot.position = next


func _willow_intercepts(source: Fighter, start: Vector2, stop: Vector2, radius: float,
		travel := 1.0, lateral_width := 0.0) -> bool:
	return willow_combat.intercept(self, source, start, start.lerp(stop, travel), radius, lateral_width)


func _projectile_stopped(source: Fighter, start: Vector2, stop: Vector2, points: int, radius: float,
		lateral_width := 0.0) -> bool:
	var impact := cover.first_hit(start, stop, radius)
	if _willow_intercepts(source, start, stop, radius, impact.fraction if impact != null else 1.0, lateral_width):
		return true
	if impact == null:
		return false
	cover.damage(impact.obstacle, points, source.half_damage)
	return true


func _step_light_waves(delta: float) -> void:
	for index in range(light_waves.size() - 1, -1, -1):
		var wave := light_waves[index]
		var opponent := _opponent_of(wave.owner)
		var step := minf(LX_WAVE_SPEED * delta, wave.remaining)
		var next := wave.position + wave.direction * step
		if _projectile_stopped(wave.owner, wave.position, next, LX_ATTACK_DAMAGE, LX_WAVE_COVER_RADIUS, 13.0):
			light_waves.remove_at(index)
			continue
		var target: Fighter
		var nearest := INF
		for candidate in _combat_targets(opponent):
			if (not _is_practice_ally(wave.owner, candidate) and _wave_hits(wave, candidate, next)
					and cover.first_hit(wave.position, candidate.position) == null):
				var distance := wave.position.distance_squared_to(candidate.position)
				if distance < nearest:
					nearest = distance
					target = candidate
		if target != null:
			_receive_push_hit(wave.owner, target, wave.direction, LX_ATTACK_DAMAGE)
			hitstop_ticks = HITSTOP_TICKS
			light_waves.remove_at(index)
		elif not cover.bounds.has_point(next) or is_equal_approx(step, wave.remaining):
			light_waves.remove_at(index)
		else:
			wave.position = next
			wave.remaining -= step


func _wave_hits(wave: LightWave, target: Fighter, next: Vector2) -> bool:
	var side := wave.direction.orthogonal()
	var reach := LX_WAVE_HIT_RADIUS + FIGHTER_SIZE * (_body_scale(target) - 1.0) * 0.5
	for point in LX_WAVE_CONTACTS:
		var offset: Vector2 = wave.direction * point.x + side * point.y
		var closest := Geometry2D.get_closest_point_to_segment(target.position, wave.position + offset, next + offset)
		if closest.distance_squared_to(target.position) <= reach * reach:
			return true
	return false


func _finish_round(reason: String) -> void:
	round_over = true
	workshop_combat.reset()
	liujing_combat.shots.clear()
	willow_combat.projectiles.clear()
	wu_combat.reset()
	atien_combat.reset()
	liujing_combat.restore_domains()
	for fighter in _main_and_summoned():
		if fighter.reaper != null:
			reaper_combat.end_flurry(fighter, false)
	ink_shots.clear()
	light_waves.clear()
	wking_shots.clear()
	flying_axes.clear()
	chen_spells.clear()
	hu_arrows.clear()
	# Cross-multiplication compares percentages exactly, including ties.
	var first := p1.health * p2.max_health
	var second := p2.health * p1.max_health
	if team_online:
		var hp := [0, 0]
		var maximum := [0, 0]
		for fighter in team_players:
			var side := 0 if fighter.team_slot < team_session.team_size else 1
			hp[side] += fighter.health
			maximum[side] += fighter.max_health
		first = hp[0] * maximum[1]
		second = hp[1] * maximum[0]
	var verdict := "平局"
	if first > second:
		verdict = "蓝队胜" if team_online else ("你赢了" if versus_cpu else "蓝方胜")
	elif second > first:
		verdict = "橙队胜" if team_online else ("人机胜" if versus_cpu else "橙方胜")
	outcome = "%s　%s" % [reason, verdict]
	queue_redraw()


func _draw() -> void:
	if p1 == null or p2 == null:
		return
	var domain := liujing_combat.domain_for(_team_view_fighter() if team_online else p1)
	if domain == null and not team_online:
		domain = liujing_combat.domain_for(p2)
	if domain == null:
		_draw_arena()
	else:
		LiujingEffects.domain_floor(self, cover.bounds, domain.elapsed, team_online)
		for fighter: Fighter in [domain.owner, domain.target]:
			if fighter.reaper != null and fighter.health > 0:
				ReaperEffects.mantle(self, fighter, -domain.offset)
			if fighter.willow != null and fighter.health > 0:
				WillowEffects.stance(self, fighter, willow_combat, -domain.offset)
			if fighter.liujing != null and fighter.liujing.flow:
				LiujingEffects.stance(self, fighter, -domain.offset)
			_draw_fighter(fighter, training_mode and fighter == p2, -domain.offset)
			if team_online and fighter.team_slot >= 0:
				_draw_team_tag(fighter, -domain.offset)
		LiujingEffects.sequence(self, domain, hud_font)
		for effect in liujing_combat.cues:
			if cover.bounds.has_point(effect.at - domain.offset):
				LiujingEffects.cue(self, effect, -domain.offset)


func _draw_arena() -> void:
	var combatants := _main_and_summoned().filter(func(fighter: Fighter) -> bool: return fighter.liujing_domain == 0)
	var willow_trunk := willow_combat.tree_position(self)
	var willow_age := -1.0
	for fighter in combatants:
		if fighter.willow != null and fighter.willow.tree_planted and fighter.health > 0:
			willow_age = maxf(willow_age, fighter.willow.tree_age)
	if willow_age >= 0.0:
		WillowEffects.field(self, willow_trunk, willow_age)
	if not round_over:
		AtienEffects.under(self, atien_combat, combatants, cover.bounds)
	if liujing_combat.realm:
		LiujingEffects.realm_under(self, cover.bounds, liujing_combat.realm_age)
	var outline := Color("#5eafd9") if liujing_combat.realm else (Color("#ac5360") if fantasy_combat.realm else Color("#424f69"))
	draw_rect(cover.bounds, outline, false, 1.0)
	if cover.map_id < 0 and not team_online and not fantasy_combat.realm:
		draw_line(Vector2(320, 84), Vector2(320, 152), Color("#47536a"))
		draw_line(Vector2(320, 228), Vector2(320, 299), Color("#47536a"))
		var center := Vector2(320, 190)
		draw_arc(center, 37.0, 0.0, TAU, 32, Color("#414d64"), 1.0)
		draw_polyline(PackedVector2Array([center + Vector2(0, -17), center + Vector2(12, 0),
			center + Vector2(0, 17), center + Vector2(-12, 0), center + Vector2(0, -17)]),
			Color("#414d64"), 1.0)

	if fantasy_combat.realm:
		FantasyEffects.judgment(self, cover.bounds.get_center(), 0.0)
	for strike in fantasy_combat.judgments:
		FantasyEffects.judgment(self, cover.bounds.get_center(), strike.left)
	if not round_over:
		for fighter in combatants:
			if fighter.reaper != null and fighter.reaper.death and fighter.health > 0:
				ReaperEffects.field(self, fighter)
			if fighter.health > 0 and fighter.fantasy != null and fighter.fantasy.grace_left > 0.0:
				FantasyEffects.grace(self, fighter.position, fighter.pose_time, fighter.fantasy.grace_left, fighter.facing)
			if team_online or fighter == p1 or fighter == p2:
				_draw_recall(fighter)
				_draw_lantern(fighter.lantern)
			if fighter.dorm != null:
				_draw_dorm_ground(fighter)
			if fighter.cao != null:
				_draw_cao_echo(fighter)
			if fighter.food_left > 0.0:
				_draw_food(fighter.food_position, fighter.food_kind)
			if fighter.wking != null:
				_draw_wking_summons(fighter)
	for fighter in combatants:
		if fighter.dorm != null and fighter.dorm.burst_left > 0.0:
			DormEffects.quake(self, fighter.dorm.drop_at, 1.0 - fighter.dorm.burst_left / DormEffects.QUAKE_SECONDS)
	var visible_fighters: Array[Fighter] = combatants.duplicate()
	visible_fighters.append_array(song_clones)
	visible_fighters.append_array(wang_clones)
	visible_fighters.append_array(cao_clones)
	visible_fighters.sort_custom(func(first: Fighter, second: Fighter): return first.position.y < second.position.y)
	var cover_index := 0
	for fighter in visible_fighters:
		while cover_index < cover.items.size() and cover.items[cover_index].rect.end.y <= fighter.position.y + 8.0:
			ArenaFloor.draw_obstacle(self, cover.items[cover_index], fantasy_combat.realm, liujing_combat.realm, cover.map_id)
			cover_index += 1
		if willow_age >= 0.0 and willow_trunk.y <= fighter.position.y:
			WillowEffects.canopy(self, willow_trunk, willow_age)
			willow_age = -1.0
		if team_online and fighter.team_slot >= 0 and fighter.health == 0 and fighter != erase_target:
			continue
		if fighter.wu_clone_kind != WuPower.Clone.NONE and fighter.health <= 0:
			continue
		if fighter.rx != null and fighter.health > 0:
			if fighter.rx.air_left > 0.0:
				continue
			RxEffects.under(self, fighter)
		if fighter.health > 0 and fighter.fantasy_shield > 0:
			FantasyEffects.ward(self, fighter.position, fighter.pose_time)
		if fighter.liujing != null and fighter.health > 0:
			LiujingEffects.stance(self, fighter)
		if fighter.reaper != null and fighter.health > 0:
			ReaperEffects.mantle(self, fighter)
		if fighter.willow != null and fighter.health > 0:
			WillowEffects.stance(self, fighter, willow_combat)
		_draw_fighter(fighter, training_mode and fighter == p2)
		if fighter.wu != null and fighter.wu.charging and fighter.health > 0:
			WuEffects.charging(self, fighter, hud_font)
		if fighter.fantasy != null and fighter.fantasy.stance and fighter.health > 0:
			var radius := 12.0 + sqrt(fighter.fantasy.held) * 7.0
			FantasyEffects.seal(self, fighter.position + Vector2(0, 5), radius, FantasyEffects.RED, fighter.pose_time * 2.5,
				0.82 if fighter.fantasy.held > 0 else 0.32)
			if fighter.fantasy.held >= FantasyPower.CHARGE_THRESHOLD:
				draw_string(hud_font, fighter.position - Vector2(30, 34), "蓄力 %.1f 秒" % fighter.fantasy.held,
					HORIZONTAL_ALIGNMENT_CENTER, 60.0, 10, FantasyEffects.PEARL)
		if fighter.wking == null and fighter.health > 0 and fighter.attack_tick >= 0 and fighter.attack_tick < WINDUP_TICKS:
			CombatFeedback.anticipation(self, fighter.position - Vector2(0, 9), fighter.facing,
				CharacterRoster.entry(fighter.character_id).accent, float(fighter.attack_tick + 1) / WINDUP_TICKS)
		if team_online and fighter.team_slot >= 0 and fighter.health > 0:
			_draw_team_tag(fighter)
		if versus_cpu and fighter == p2 and cpu.windup > 0.0 and not round_over:
			var mark_at := fighter.position.round() + Vector2(-1, -29)
			draw_rect(Rect2(mark_at, Vector2(3, 7)), Color("#ffdb86"))
			draw_rect(Rect2(mark_at + Vector2(0, 9), Vector2(3, 2)), Color("#ffdb86"))
		if fighter.summon_owner != null and fighter.health > 0:
			var bar := Rect2((fighter.position + Vector2(-11, 16)).round(), Vector2(22, 3))
			draw_rect(bar, Color("#202033"))
			bar.size.x = roundf(bar.size.x * float(fighter.health) / fighter.max_health)
			draw_rect(bar, fighter.color.lightened(0.22))
			if fighter.summon_age >= 0.0 and fighter.summon_age < 0.45:
				var fade := 1.0 - fighter.summon_age / 0.45
				WkingEffects.burst(self, fighter.position, fade, 36.0)
		if fighter.song_owner != null:
			_draw_song_clone_feedback(fighter)
	while cover_index < cover.items.size():
		ArenaFloor.draw_obstacle(self, cover.items[cover_index], fantasy_combat.realm, liujing_combat.realm, cover.map_id)
		cover_index += 1
	if willow_age >= 0.0:
		WillowEffects.canopy(self, willow_trunk, willow_age)
	for fighter in combatants:
		_draw_effects(fighter)
	_draw_ink_shots()
	for wave in light_waves:
		_draw_light_wave(wave.position.round(), wave.direction.angle(), 1.0, 1.0)
	for shot in wking_shots:
		WkingEffects.projectile(self, shot.position, shot.direction, shot.kind, shot.trail)
	for shot in fantasy_combat.shots:
		FantasyEffects.shot(self, shot)
	for effect in fantasy_combat.effects:
		FantasyEffects.cue(self, effect)
	for fighter in combatants:
		if fighter.liujing != null and fighter.liujing_domain == 0 and fighter.health > 0:
			LiujingEffects.flying_sword(self, fighter, liujing_combat)
	for shot in liujing_combat.shots:
		LiujingEffects.projectile(self, shot)
	for effect in liujing_combat.cues:
		LiujingEffects.cue(self, effect)
	for effect in reaper_combat.effects:
		ReaperEffects.cue(self, effect)
	for shot in willow_combat.projectiles:
		WillowEffects.projectile(self, shot)
	for effect in willow_combat.effects:
		WillowEffects.cue(self, effect)
	for shot in wu_combat.fireballs:
		WuEffects.fireball(self, shot)
	for burn in wu_combat.burns:
		var target = burn.target.get_ref()
		if target != null and target.health > 0 and target.liujing_domain == 0:
			WuEffects.burning(self, target, burn.clock)
	for descent in wu_combat.descents:
		var target = descent.target.get_ref()
		if target != null and target.liujing_domain == 0:
			var wu_entry := CharacterRoster.entry(CharacterRoster.WU)
			WuEffects.falling(self, descent, wu_entry.body, CharacterRoster.icon_region(wu_entry))
	for effect in wu_combat.effects:
		WuEffects.cue(self, effect)
	var rx_entry := CharacterRoster.entry(CharacterRoster.RX)
	RxEffects.scene(self, rx_combat, rx_entry.armor_body, CharacterRoster.icon_region(rx_entry))
	AtienEffects.over(self, atien_combat)
	workshop_combat.draw_effects(self)
	for axe in flying_axes:
		var at := (axe.position - Vector2(0, 10)).round()
		SongEffects.sweep(self, at, 10.0 + (axe.reach - SongAxe.REACH) * 0.31, axe.rotation, true, 0.6)
		SongEffects.axe(self, at, axe.rotation, axe.reach - SongAxe.REACH, true)
	for spell in chen_spells:
		ChenEffects.projectile(self, spell.position - Vector2(0, 10), spell.direction,
			spell.radius, spell.fire, spell.giant)
	for arrow in hu_arrows:
		HuEffects.arrow(self, arrow.position - Vector2(0, 8), arrow.direction, arrow.bolt)
	for shot in cao_shots:
		_draw_cao_shot(shot)
	for burst in chen_bursts:
		ChenEffects.burst(self, burst.at - Vector2(0, 7), burst.left / 0.42)
	for fighter in combatants:
		_draw_ink_marks(fighter)
		_draw_stun(fighter)
		_draw_jiang_effects(fighter)
		_draw_wang_effects(fighter, _opponent_of(fighter))
		if fighter.hu != null:
			_draw_hu_effects(fighter)
		if fighter.cao != null:
			_draw_cao_effects(fighter)
		if fighter.dorm != null:
			_draw_dorm_effects(fighter)
		if fighter.frozen_left > 0.0:
			ChenEffects.frozen(self, fighter.position, _body_scale(fighter), minf(1.0, fighter.frozen_left / 0.25))
		elif fighter.deep_frost_left > 0.0 or fighter.frost_left > 0.0:
			draw_arc(fighter.position + Vector2(0, 7), 12.0 * _body_scale(fighter), 0.0, TAU,
				20, Color(ChenEffects.ICE_EDGE, 0.54), 1.0)
		if fighter.wking_flash_left > 0.0:
			var after_hit: float = fighter.wking_flash_left / 0.22
			WkingEffects.burst(self, fighter.position - Vector2(0, 10), after_hit, 34.0)

	for contact in dorm_contacts:
		DormEffects.hit_sparks(self, contact)
	for fighter in visible_fighters:
		if fighter.feedback_left > 0.0:
			CombatFeedback.contact(self, fighter.position.round() - Vector2(0, 9), fighter.feedback_heading,
				fighter.feedback_tint, fighter.feedback_strength, fighter.feedback_left, fighter.feedback_ranged)


func _draw_duel_hud() -> void:
	if p1 == null or p2 == null:
		return
	var clock_panel := Rect2(281, 8, 78, 46)
	duel_hud.draw_rect(clock_panel, Color("#111b2c"))
	duel_hud.draw_rect(clock_panel, Color("#3d526b"), false)
	if training_mode:
		_draw_centered("训练", 39, 21, INK)
	else:
		var timer_tint := Color("#ffd29a") if time_left <= 5.0 else INK
		_draw_centered("%02d" % ceili(time_left), 33, 22, timer_tint)
		_draw_centered(ArenaMaps.NAMES[cover.map_id], 48, 9, MUTED)

	var attack_hint := "蓝方：WASD 移动 / J 普攻"
	if p1.liujing != null:
		attack_hint = "WASD / J 短按剑气／长按飞剑" if p1.liujing.flow else "WASD / J 短按劈砍／长按飞剑"
	elif p1.fantasy != null:
		attack_hint = "WASD / J 御剑（长按蓄力）/ K 瞬移" if p1.fantasy.stance else "WASD / J 赤曜法球 / K 瞬移"
	elif p1.character_id == CharacterRoster.REAPER:
		attack_hint = "WASD / J 黑刀三段"
	elif p1.character_id == CharacterRoster.WILLOW:
		attack_hint = "WASD / J 点飞剑・按住护剑・再点齐发" if p1.willow.flow else "WASD / J 两身位疾刺"
	elif p1.character_id == CharacterRoster.WU:
		attack_hint = "WASD / J 草薙剑四段 / 长按 U 蓄火"
	elif p1.rx != null:
		attack_hint = "WASD / J 激光 · 长按聚能" if p1.rx.armored else "WASD / J 气浪 · 长按冲刺"
	elif p1.atien != null:
		attack_hint = "WASD / J 追踪龙焰" if p1.atien.mounted else "WASD / J 点按老鼠 · 长按史莱姆"
	elif p1.is_jiang:
		attack_hint = "WASD 移动 / J 重拳，长按流星锤" if p1.appetite.armored else "WASD 移动 / J 撞击，长按翻滚"
	elif p1.wking != null:
		attack_hint = "WASD / J %s / K 瞬移 / P 大招 / Y 召唤" % ("铅笔" if p1.wking.phase_two else "光球")
	elif p1.song != null:
		attack_hint = "WASD 移动 / J 巨斧 · 成长 %d" % p1.song.swings
	elif p1.wang != null:
		attack_hint = "WASD 移动 / J 太刀，可边走边斩"
	elif p1.chen != null:
		attack_hint = "WASD 移动 / J 火球，长按冰锥"
	if p1.hu != null:
		attack_hint = "WASD 移动 / J " + _hu_attack_name(p1)
	elif p1.dorm != null:
		attack_hint = "WASD 移动 / J 双剑" if p1.dorm.feast_left > 0.0 else "WASD 移动 / J 大剑"
	duel_hud.draw_string(hud_font, Vector2(28, 336), attack_hint,
		HORIZONTAL_ALIGNMENT_LEFT, -1, 13, BLUE)
	duel_hud.draw_string(hud_font, Vector2(28, 352), _skill_hint(p1, ["U", "I", "O"]),
		HORIZONTAL_ALIGNMENT_LEFT, -1, 12, BLUE)
	if training_mode:
		var target_label := "友方假人" if training_ally else "训练假人"
		duel_hud.draw_string(hud_font, Vector2(400, 336), target_label + "  ·  R 重置",
			HORIZONTAL_ALIGNMENT_RIGHT, 212, 13, DUMMY_TINT)
		var target_hint := "T 切换敌方 / 友方假人" if _training_can_switch_side() else "假人血量耗尽后自动恢复"
		if p1.wking != null and not p1.wking.spent:
			target_hint = "T 模拟致命伤"
		if p1.hu != null:
			target_hint = "T 借招目标：%s" % CharacterRoster.entry(_hu_copy_id(p2)).name
		duel_hud.draw_string(hud_font, Vector2(400, 352), target_hint,
			HORIZONTAL_ALIGNMENT_RIGHT, 212, 12, MUTED)
	elif versus_cpu:
		duel_hud.draw_string(hud_font, Vector2(371, 336), "%s人机" % CpuPilot.LEVELS[cpu.level].name,
			HORIZONTAL_ALIGNMENT_RIGHT, 252, 13, ORANGE)
		duel_hud.draw_string(hud_font, Vector2(371, 352), "！表示对手准备出招",
			HORIZONTAL_ALIGNMENT_RIGHT, 252, 12, MUTED)
	else:
		var orange_attack := "方向键移动 / 小键盘0 重拳，长按流星锤" if p2.appetite != null and p2.appetite.armored else "方向键移动 / 小键盘0 撞击，长按翻滚"
		if not p2.is_jiang:
			orange_attack = "方向键移动 / 小键盘0 普攻"
		if p2.rx != null:
			orange_attack = "方向键 / 小键盘0 激光·长按聚能" if p2.rx.armored else "方向键 / 小键盘0 气浪·长按冲刺"
		if p2.atien != null:
			orange_attack = "方向键移动 / 小键盘0 龙焰" if p2.atien.mounted else "方向键移动 / 小键盘0 点按老鼠·长按史莱姆"
		if p2.wking != null:
			orange_attack = "方向键移动 / 小键盘0 %s / K / P / Y" % ("铅笔" if p2.wking.phase_two else "光球")
		elif p2.song != null:
			orange_attack = "方向键移动 / 小键盘0 巨斧 · 成长 %d" % p2.song.swings
		elif p2.wang != null:
			orange_attack = "方向键移动 / 小键盘0 太刀"
		elif p2.chen != null:
			orange_attack = "方向键移动 / 小键盘0 火球，长按冰锥"
		if p2.hu != null:
			orange_attack = "方向键移动 / 小键盘0 " + _hu_attack_name(p2)
		elif p2.dorm != null:
			orange_attack = "方向键移动 / 小键盘0 双剑" if p2.dorm.feast_left > 0.0 else "方向键移动 / 小键盘0 大剑"
		if online_mode:
			orange_attack = orange_attack.replace("方向键移动 / 小键盘0", "WASD 移动 / J")
		duel_hud.draw_string(hud_font, Vector2(371, 336), orange_attack,
			HORIZONTAL_ALIGNMENT_RIGHT, 252, 12, ORANGE)
		duel_hud.draw_string(hud_font, Vector2(371, 352), _skill_hint(p2, ["U", "I", "O"] if online_mode else ["1", "2", "3"]),
			HORIZONTAL_ALIGNMENT_RIGHT, 252, 12, ORANGE)

	if round_over:
		duel_hud.draw_rect(Rect2(147, 150, 346, 84), Color("#101724"))
		duel_hud.draw_rect(Rect2(147, 150, 346, 84), Color("#566781"), false, 1.0)
		_draw_centered(outcome, 184, 21, INK)
		var prompt := "按 R 再来一局"
		if online_mode:
			prompt = "等待对手按 R" if rematch_ready[0 if lan_session.is_host else 1] else "双方按 R 再来一局"
		_draw_centered(prompt, 213, 14, MUTED)
	elif online_mode and lan_session.state == Lan.State.LOADING:
		_draw_centered("等待双方加载…", 177, 20, INK)
	elif online_mode and online_wait_seconds > 0.3:
		_draw_centered("等待对手的网络输入…", 177, 17, INK)


func _draw_erase_overlay() -> void:
	if erase_target != null:
		var at := (get_global_transform_with_canvas() * erase_target.position).clamp(Vector2(18, 55), Vector2(622, 314))
		WkingEffects.erase(erase_overlay, at, erase_elapsed, hud_font)


func _team_player_name(fighter: Fighter) -> String:
	var info := CharacterRoster.entry(fighter.character_id)
	return info.get("short_name", info.name)


func _draw_team_tag(fighter: Fighter, offset := Vector2.ZERO) -> void:
	var center := (fighter.position + offset).round()
	var tint := (BLUE if fighter.team_slot < team_session.team_size else ORANGE).lightened(0.18)
	var bar := Rect2(center + Vector2(-14, 14), Vector2(28, 3))
	draw_rect(bar, Color("#151c2b"))
	bar.size.x = roundf(bar.size.x * fighter.health / fighter.max_health)
	draw_rect(bar, tint)
	if fighter.team_slot == team_session.slot:
		draw_arc(center + Vector2(0, 5), 12.0, 0.0, TAU, 24, Color("#f3f4fc", 0.75))
	draw_string(hud_font, center + Vector2(-40, 27), _team_player_name(fighter),
		HORIZONTAL_ALIGNMENT_CENTER, 80.0, 10, tint)


func _skill_hint(fighter: Fighter, keys: Array) -> String:
	if fighter.workshop != null:
		var labels: Array[String] = []
		for index in range(3):
			var left := ceili(fighter.workshop.cooldowns[index + 1])
			var name: String = fighter.workshop.moves[index + 1].name
			labels.append("%s %s%s" % [keys[index], name, str(left) if left > 0 else ""])
		return "  ".join(labels)
	if fighter.atien != null:
		var power := fighter.atien
		var dragon := power.active_dragon() as Fighter
		var ride_key := "小键盘4" if fighter == p2 and not online_mode and not team_online else "F"
		var state := "圣龙%d" % ceili(power.dragon_left) if power.dragon_left > 0.0 else "圣龙"
		if dragon != null:
			state = "天火%d" % ceili(dragon.atien_unit.aloft) if dragon.atien_unit.aloft > 0.0 else "召回"
			if dragon.atien_unit.aloft == 0.0:
				state += " %s%s龙" % [ride_key, "下" if power.mounted else "上"]
		return "%s 森林%d  %s 召唤%d  %s %s" % [keys[0], ceili(power.forest_left), keys[1],
			ceili(power.giant_left), keys[2], state]
	if fighter.rx != null:
		var rx := fighter.rx
		var form := "装甲" if rx.armored else ("降落" if rx.air_left > 0.0 else "变身")
		if rx.armored and rx.held_for >= RxPower.TAP_THRESHOLD:
			form = "聚能 %.1f" % rx.held_for
		return "%s 转子%d  %s 奖杯%d  %s %s" % [keys[0], ceili(rx.car_left), keys[1], ceili(rx.trophy_left), keys[2], form]
	if fighter.wu != null:
		var wu := fighter.wu
		var fire := "蓄火 %.1f" % wu.charge if wu.charging else "火球%d" % ceili(wu.fire_left)
		var enchant := "附魔 %.1f" % wu.enchant_left if wu.enchant_left > 0.0 else "附魔%d" % ceili(wu.enchant_cooldown)
		return "%s %s  %s %s  %s 冲击%d" % [keys[0], fire, keys[1], enchant, keys[2], ceili(wu.ultimate_left)]
	if fighter.character_id == CharacterRoster.WILLOW:
		var willow := fighter.willow
		return "%s 柳叶%d  %s 惊心%d・%d/10  %s %s" % [keys[0], ceili(willow.tree_left), keys[1],
			ceili(willow.skill_left), willow.marks, keys[2], "护剑 ×%d" % willow.guard_swords if willow.flow else "合一"]
	if fighter.character_id == CharacterRoster.REAPER:
		return "%s 化烟%d  %s 偷鸡%d  %s %s" % [keys[0], ceili(fighter.reaper.mist_cooldown),
			keys[1], ceili(fighter.reaper.flurry_cooldown), keys[2], "死神·已开启" if fighter.reaper.death else "死神"]
	if fighter.liujing != null:
		return "%s 女柳惊%d  %s 连招%d  %s %s" % [keys[0], ceili(fighter.liujing.summon_left),
			keys[1], ceili(fighter.liujing.combo_left), keys[2], "心流" if fighter.liujing.flow else "虚拟空间"]
	if fighter.fantasy != null:
		return "%s 血域%d  %s 恩赐%d  %s %s  K %d" % [keys[0], ceili(fighter.fantasy.ward_cooldown),
			keys[1], ceili(fighter.fantasy.grace_left), keys[2], "亲征" if fighter.fantasy.spent else "裁决",
			ceili(fighter.fantasy.blink_cooldown)]
	if fighter.wking != null:
		var power := fighter.wking
		if power.phase_two:
			return "%s 橡皮　铅笔印记 %d　双灵体" % [keys[0], power.pencil_marks]
		var lamp := "%s 借灯" % keys[0]
		if power.lamp_cooldown > 0.0:
			lamp += " %ds" % ceili(power.lamp_cooldown)
		var call := "%s 唤念" % keys[1]
		if power.call_cooldown > 0.0:
			call += " %ds" % ceili(power.call_cooldown)
		return "%s　%s　%s 擦除%s" % [lamp, call, keys[2], " 已用" if power.spent else ""]
	if fighter.hu != null:
		var arsenal := fighter.hu
		var other := _opponent_of(fighter) if team_online else (p2 if fighter == p1 else p1)
		var borrow := _hu_copy_name(_hu_copy_id(other))
		var status := "%s %d" % [borrow, arsenal.copies] if not borrow.is_empty() else "不可偷"
		var swap := ceili(arsenal.swap_left)
		var focus := ceili(arsenal.focus_left if arsenal.focus_left > 0.0 else arsenal.cooldown_left)
		return "%s 换武器%s　%s 专精%s　%s %s" % [keys[0], " %d" % swap if swap > 0 else "",
			keys[1], " %d" % focus if focus > 0 else "", keys[2], status]
	if fighter.dorm != null:
		var dorm := fighter.dorm
		var feast := "%d 护盾%d" % [ceili(dorm.feast_left), dorm.shield] if dorm.feast_left > 0.0 else _dorm_cooldown(dorm.feast_cooldown)
		var rage := " %d" % ceili(dorm.rage_left) if dorm.rage_left > 0.0 else _dorm_cooldown(dorm.rage_cooldown)
		var form := "持续" if dorm.form else ("就绪" if dorm.ready_for_form() else "未解锁")
		return "%s 贪食%s　%s 暴怒%s　%s %s" % [keys[0], " " + feast if dorm.feast_left > 0.0 else feast, keys[1], rage, keys[2], form]
	if fighter.cao != null:
		var cao := fighter.cao
		var echo := "回返 %d" % ceili(cao.echo_left) if cao.echo_left > 0.0 else "残影"
		var gun := "射击 %d" % ceili(cao.gun_left) if cao.gun_left > 0.0 else "冲锋枪"
		var ultimate := "光球" if cao.orbit_left > 0.0 else ("分身" if _cao_ultimate_active(fighter) else "随机大招")
		if cao.echo_left <= 0.0 and cao.echo_cooldown > 0.0:
			echo += " %d" % ceili(cao.echo_cooldown)
		if cao.gun_left <= 0.0 and cao.gun_cooldown > 0.0:
			gun += " %d" % ceili(cao.gun_cooldown)
		if cao.ult_cooldown > 0.0:
			ultimate += " %d" % ceili(cao.ult_cooldown)
		return "%s %s　%s %s　%s %s" % [keys[0], echo, keys[1], gun, keys[2], ultimate]
	if fighter.chen != null:
		var magic := fighter.chen
		var names := ["强化", "飞行", "变身"]
		var durations := [magic.boost_left, magic.flight_left, magic.giant_left]
		var cooldowns := [magic.boost_cooldown, magic.flight_cooldown, magic.giant_cooldown]
		var parts := PackedStringArray()
		for index in range(3):
			var tag := "%s %s" % [keys[index], names[index]]
			if durations[index] > 0.0:
				tag += " [%d]" % ceili(durations[index])
			elif cooldowns[index] > 0.0:
				tag += " %d" % ceili(cooldowns[index])
			parts.append(tag)
		return "　".join(parts)
	if fighter.uses_ink:
		return "%s 迟到 %d　%s 划名 %d　%s 合册 %d" % [
			keys[0], LN_SKILL_COSTS[0], keys[1], LN_SKILL_COSTS[1], keys[2], LN_SKILL_COSTS[2]]
	if fighter.uses_lantern:
		return _lantern_hint(fighter.lantern, keys)
	if fighter.is_jiang:
		return _jiang_hint(fighter, keys)
	if fighter.song != null:
		var axe := fighter.song
		var names := ["身外身", "飞斧", "乐乐"]
		var cooldowns := [axe.clone_left, axe.throw_left, axe.ultimate_left]
		var parts := PackedStringArray()
		for index in range(names.size()):
			var prompt := "%s %s" % [keys[index], names[index]]
			if cooldowns[index] > 0.0:
				prompt += " %d" % ceili(cooldowns[index])
			parts.append(prompt)
		return "　".join(parts)
	if fighter.wang != null:
		var blade := fighter.wang
		var rush := "%s 加速" % keys[0]
		if blade.rush_cooldown > 0.0:
			rush += " %d" % ceili(blade.rush_cooldown)
		elif blade.empowered:
			rush += " 蓄斩"
		var kick := "%s 空间脚%s" % [keys[1], " %d" % ceili(blade.kick_cooldown) if blade.kick_cooldown > 0.0 else ""]
		var clones := "%s 群影踢" % keys[2]
		if blade.ghosts_active:
			clones += " 分身中"
		elif blade.ghost_cooldown > 0.0:
			clones += " %d" % ceili(blade.ghost_cooldown)
		return "　".join([rush, kick, clones])
	return "%s 回身  ·  %s" % [keys[0], _recall_status(fighter.recall)]


func _dorm_cooldown(left: float) -> String:
	return " %d" % ceili(left) if left > 0.0 else ""


func _jiang_hint(fighter: Fighter, keys: Array) -> String:
	var appetite := fighter.appetite
	var feast := "%s 暴食" % keys[0]
	if appetite.feast_left > 0.0:
		feast += " %ds" % ceili(appetite.feast_left)
	elif appetite.cooldown_left > 0.0:
		feast += " 冷却 %ds" % ceili(appetite.cooldown_left)
	var food := "%s 盛宴" % keys[1]
	if appetite.food_cooldown > 0.0:
		food += " %ds" % ceili(appetite.food_cooldown)
	var armor := "%s 大肉" % keys[2]
	if appetite.armored:
		armor += " 本局生效"
	return "%s　%s　%s" % [feast, food, armor]


func _draw_food(at: Vector2, kind: int) -> void:
	at = at.round()
	draw_rect(Rect2(at + Vector2(-6, -4), Vector2(12, 9)), Color("#151320"))
	draw_rect(Rect2(at + Vector2(-4, -3), Vector2(8, 6)), FOOD_COLORS[kind])
	draw_rect(Rect2(at + Vector2(-2, -3), Vector2(4, 2)), Color("#fff1c7"))
	draw_rect(Rect2(at + Vector2(3, 0), Vector2(2, 3)), Color("#8d5041"))


func _draw_jiang_effects(fighter: Fighter) -> void:
	if fighter.transform_left > 0.0:
		var fraction := fighter.transform_left / 0.42
		draw_arc(fighter.position + Vector2(0, 8), 14.0 + (1.0 - fraction) * 34.0,
			0.0, TAU, 30, Color(JIANG_IMPACT_COLOR, fraction * 0.78), 2.0)
		var shine := fighter.position + Vector2(0, -10)
		draw_line(shine - Vector2(0, 22), shine + Vector2(0, 20), Color("#fff2d0", fraction * 0.52), 3.0)
	if fighter.impact_left > 0.0:
		_draw_jiang_impact(fighter)
	if fighter.meal_left > 0.0:
		var rise := 31.0 + (0.55 - fighter.meal_left) * 18.0
		_draw_food(fighter.position - Vector2(0, rise), fighter.meal_kind)


func _draw_wking_summons(fighter: Fighter) -> void:
	var power := fighter.wking
	var time := fighter.pose_time
	var other := _opponent_of(fighter) if team_online else (p2 if fighter == p1 else p1)
	if power.lamp_left > 0.0:
		var at := power.lamp_at.round()
		WkingEffects.seal(self, at, WkingPower.LAMP_RADIUS, time * 0.8, 0.76)
		var lamp := at + Vector2(-19, -8)
		draw_texture_rect_region(WKING_LX, Rect2(lamp - Vector2(14, 28), Vector2(28, 35)),
			Rect2(0, 80, 32, 40), Color("#ce707d", 0.87))
		draw_rect(Rect2(lamp + Vector2(-7, 3), Vector2(5, 7)), WkingEffects.WINE)
		draw_rect(Rect2(lamp + Vector2(-6, 4), Vector2(3, 5)), WkingEffects.EDGE)
	if power.flash_left > 0.0:
		var edge := power.flash_left / 0.56
		WkingEffects.burst(self, power.lamp_at, edge, WkingPower.FLASH_RADIUS)
	if power.call_remaining > 0 or power.call_pulse > 0.0 or power.mark_left > 0.0 or power.phase_two:
		var center := fighter.position + Vector2(24, sin(time * 5.0) * 3.0)
		var pose := 6 if power.call_pulse > 0.0 else 0
		draw_texture_rect_region(WKING_LN, Rect2(center - Vector2(14, 28), Vector2(28, 35)),
			Rect2(pose * 32, 80, 32, 40), Color("#d27789", 0.85))
		if power.call_pulse > 0.0:
			var origin := center - Vector2(0, 13)
			var ally := not power.phase_two and fighter.health * 2 <= fighter.max_health
			var destination := (fighter.position if ally else other.position) - Vector2(0, 12)
			var fraction := 1.0 - power.call_pulse / 0.24
			var spark := origin.lerp(destination, fraction).round() + Vector2(0, -sin(fraction * PI) * 18.0)
			var tail := origin.lerp(spark, 0.76).round()
			draw_line(tail, spark, Color(WkingEffects.RED, 0.74), 2.0)
			draw_line(origin.lerp(spark, 0.86), spark, Color(WkingEffects.EDGE, 0.92), 1.0)
			draw_circle(spark, 1.5 + 2.0 * (1.0 - fraction), Color(WkingEffects.EDGE, 0.84))
			WkingEffects.seal(self, origin, 24.0 - power.call_pulse * 36.0, time, power.call_pulse * 3.0)
	if other.health > 0 and (power.pencil_marks > 0 or power.mark_left > 0.0 or power.phase_sealed):
		var mark := (other.position - Vector2(0, 32)).round()
		var size := 7.0 if power.mark_left > 0.0 else 4.0
		draw_polyline(PackedVector2Array([mark + Vector2(-size, 0), mark + Vector2(0, -size),
			mark + Vector2(size, 0), mark + Vector2(0, size), mark + Vector2(-size, 0)]), WkingEffects.EDGE, 2.0)
		draw_arc(mark, size + 4.0, time * 2.0, time * 2.0 + PI * 1.5, 20, WkingEffects.RED, 1.0)
	if power.revive_left > 0.0:
		var phase := power.revive_left / 0.88
		WkingEffects.burst(self, fighter.position, phase, 72.0)
		WkingEffects.seal(self, fighter.position - Vector2(0, 12), 28.0 + (1.0 - phase) * 16.0, -time * 2.0, phase)
	if power.blink_left > 0.0:
		var fade := power.blink_left / WkingPower.BLINK_VFX_SECONDS
		WkingEffects.blink(self, power.blink_from, power.blink_to, fade)
		var frame := _directional_frame(fighter)
		for index in range(3):
			var trace := power.blink_from.lerp(power.blink_to, float(index) * 0.30).round()
			var ghost := Rect2(trace + Vector2(-fighter.frame_size.x * 0.5, 9.0 - fighter.frame_size.y), fighter.frame_size)
			draw_texture_rect_region(fighter.body_sheet, ghost, frame, Color(WkingEffects.EDGE, fade * (0.22 + float(index) * 0.06)))
	if power.borrow_left > 0.0:
		WkingEffects.borrow(self, fighter.position, power.borrow_target, power.borrow_left / WkingPower.BORROW_VFX_SECONDS,
			power.borrow_name, hud_font)
	if (fighter.chen != null and fighter.chen.giant_left > 0.0) or (fighter.appetite != null and fighter.appetite.armored):
		WkingEffects.seal(self, fighter.position + Vector2(0, 5), 21.0, time, 0.44)


func _lantern_hint(ward: LanternWard, keys: Array) -> String:
	var names := ["点灯", "提灯行", "熄灯"]
	var parts := PackedStringArray()
	for index in range(names.size()):
		var text := "%s %s" % [keys[index], names[index]]
		if ward.cooldowns[index] > 0.0:
			text += " %d" % ceili(ward.cooldowns[index])
		parts.append(text)
	return "　".join(parts)


func _draw_lantern(ward: LanternWard) -> void:
	if ward.light_left > 0.0:
		var at := ward.position.round()
		draw_circle(at, LanternWard.LIGHT_RADIUS, Color(LX_LANTERN, 0.085))
		draw_arc(at, LanternWard.LIGHT_RADIUS, 0.0, TAU, 56, Color(LX_LANTERN, 0.38), 1.0)
		draw_arc(at, LanternWard.LIGHT_RADIUS - 3.0, -PI / 2.0,
			-PI / 2.0 + TAU * ward.light_left / LanternWard.LIGHT_SECONDS,
			48, Color(LX_LANTERN, 0.74), 2.0)
		draw_circle(at, 13.0, Color(LX_LANTERN, 0.16))
		draw_rect(Rect2(at + Vector2(-5, -10), Vector2(10, 17)), Color("#4c3035"))
		draw_rect(Rect2(at + Vector2(-3, -7), Vector2(6, 11)), LX_LANTERN)
		draw_rect(Rect2(at + Vector2(-1, -5), Vector2(2, 6)), Color("#fff2ce"))
		draw_rect(Rect2(at + Vector2(-6, 5), Vector2(12, 2)), Color("#946343"))
	if ward.flash_left > 0.0:
		var left := ward.flash_left / LanternWard.FLASH_SECONDS
		var radius := 7.0 + (1.0 - left) * (LanternWard.FLASH_RADIUS - 7.0)
		var at := ward.flash_position.round()
		draw_circle(at, radius, Color(LX_LANTERN, left * 0.19))
		draw_arc(at, radius, 0.0, TAU, 42, Color("#fff2cc", left), 2.0)


func _draw_stun(fighter: Fighter) -> void:
	if fighter.stun_left <= 0.0:
		return
	var at := (fighter.position + Vector2(0, -31)).round()
	for offset in [-8, 0, 8]:
		var point := at + Vector2(offset, -2 if offset == 0 else 0)
		draw_line(point - Vector2(2, 0), point + Vector2(2, 0), LX_LANTERN, 1.0)
		draw_line(point - Vector2(0, 2), point + Vector2(0, 2), LX_LANTERN, 1.0)


func _recall_status(recall: RiftRecall) -> String:
	if round_over:
		return "回合结束"
	match recall.phase:
		RiftRecall.Phase.ANCHORED:
			return "可返回 %.1f 秒" % recall.remaining
		RiftRecall.Phase.WINDUP:
			return "回身蓄势"
		RiftRecall.Phase.COOLDOWN:
			return "冷却 %.1f 秒" % recall.remaining
	return "就绪"


func _draw_recall(fighter: Fighter) -> void:
	var recall := fighter.recall
	var anchor := recall.anchor.round()
	var tone := fighter.color
	if recall.phase == RiftRecall.Phase.ANCHORED:
		draw_circle(anchor, 13.0, Color(tone, 0.16))
		draw_arc(anchor, 13.0, -PI / 2.0,
			-PI / 2.0 + TAU * recall.remaining / RiftRecall.ANCHOR_SECONDS, 24, tone, 2.0)
		_draw_rift_diamond(anchor, tone)
	elif recall.phase == RiftRecall.Phase.WINDUP:
		var position := fighter.position.round()
		draw_dashed_line(position, anchor, Color(tone, 0.65), 1.0, 5.0)
		draw_circle(anchor, 16.0, Color(tone, 0.28))
		draw_arc(anchor, 16.0, 0.0, TAU, 24, INK, 2.0)
		draw_arc(position, 16.0, 0.0, TAU, 24, tone, 1.0)
		_draw_rift_diamond(anchor, INK)
	elif recall.echo_left > 0.0:
		var fraction := recall.echo_left / RiftRecall.ECHO_SECONDS
		if recall.returned:
			var radius := roundf(12.0 + 13.0 * (1.0 - fraction))
			for location in [anchor, recall.departure.round()]:
				draw_arc(location, radius, 0.0, TAU, 22, Color(tone, fraction), 2.0)
		else:
			var cross := Color("#ff786e")
			cross.a = fraction
			draw_line(anchor - Vector2(6, 6), anchor + Vector2(6, 6), cross, 2.0)
			draw_line(anchor + Vector2(-6, 6), anchor + Vector2(6, -6), cross, 2.0)


func _draw_rift_diamond(at: Vector2, tint: Color) -> void:
	draw_colored_polygon(PackedVector2Array([
		at + Vector2(0, -5), at + Vector2(4, 0), at + Vector2(0, 5), at + Vector2(-4, 0),
	]), tint)


func _draw_dorm_ground(fighter: Fighter) -> void:
	var dorm := fighter.dorm
	var center := fighter.position.round()
	var red := Color("#ed475a")
	if dorm.rage_left > 0.0:
		var pulse := 0.5 + 0.5 * sin(fighter.pose_time * 9.5)
		draw_circle(center, DormLeader.RAGE_RADIUS, Color(red, 0.11 + pulse * 0.06))
		draw_arc(center, DormLeader.RAGE_RADIUS, 0.0, TAU, 64, Color(red, 0.73), 2.0)
		for index in range(8):
			var phase := TAU * float(index) / 8.0 + fighter.pose_time * 0.72
			var at := center + (Vector2.from_angle(phase) * (DormLeader.RAGE_RADIUS - 8.0 + pulse * 4.0)).round()
			draw_rect(Rect2(at, Vector2(2, 3)), Color("#ffc0a6"))
	if not dorm.form:
		return
	var frame_size := Vector2(32, 40)
	var row := posmod(roundi(fighter.facing.angle() / (TAU / 8.0)), 8)
	var frame := Rect2(0, row * frame_size.y, frame_size.x, frame_size.y)
	var size := frame_size * DormLeader.FORM_SIZE
	var ghost_at := center - fighter.facing * 20.0 - Vector2(0, 7.0)
	if dorm.drop_left > 0.0:
		var progress := 1.0 - dorm.drop_left / DormLeader.DROP_SECONDS
		var target := dorm.drop_at.round()
		draw_circle(target, 26.0, Color(red, 0.18))
		draw_arc(target, 28.0, 0.0, TAU, 36, Color(red, 0.9), 2.0)
		var height := lerpf(118.0, 0.0, progress * progress)
		ghost_at = target - Vector2(0, height)
		for index in range(4):
			var trail := ghost_at + Vector2((float(index) - 1.5) * 17.0, -22.0 - index * 5.0)
			draw_line(trail, trail - Vector2(0, 19.0 + index * 3.0), Color(red, progress * 0.60), 2.0)
	var opacity := 0.92 if dorm.drop_left > 0.0 else 0.62
	var bounds := Rect2((ghost_at + Vector2(-size.x * 0.5, 10.0 - size.y)).round(), size)
	draw_texture_rect_region(DormLeader.form_texture(DORM_ARMOR), bounds, frame, Color(1.0, 1.0, 1.0, opacity))


func _draw_dorm_effects(fighter: Fighter) -> void:
	var dorm := fighter.dorm
	var at := fighter.position.round()
	if dorm.shield > 0:
		var base := Rect2(at + Vector2(-14, 11), Vector2(28, 3))
		draw_rect(base, Color("#3d383b"))
		base.size.x = roundf(base.size.x * dorm.shield / maxf(1.0, roundf(fighter.max_health * DormLeader.SHIELD_FRACTION)))
		draw_rect(base, Color("#f4d789"))
	if dorm.slash_left <= 0.0:
		return
	DormEffects.blade_light(self, dorm.slash_at.round(), dorm.slash_heading, dorm.slash_reach,
		DormEffects.SLASH_SECONDS - dorm.slash_left, dorm.slash_dual)


func _draw_cao_echo(fighter: Fighter) -> void:
	var cao := fighter.cao
	if cao.echo_left > 0.0:
		var row := posmod(roundi(cao.anchor_facing.angle() / (TAU / 8.0)), 8)
		var frame := Rect2(Vector2(0, row * fighter.frame_size.y), fighter.frame_size)
		var at := cao.anchor.round()
		draw_arc(at + Vector2(0, 8), 15.0, 0.0, TAU, 24, Color(Cao.EDGE, 0.60), 1.0)
		draw_texture_rect_region(fighter.body_sheet, Rect2(at + Vector2(-16, -27), fighter.frame_size),
			frame, Color(Cao.EDGE.lightened(0.40), 0.40 + sin(fighter.pose_time * 7.0) * 0.08))
	if cao.return_left > 0.0:
		var fade := cao.return_left / 0.36
		var start := cao.return_from - Vector2(0, 8)
		var end := cao.anchor - Vector2(0, 8)
		draw_line(start, end, Color(Cao.EDGE, fade * 0.55), 2.0)
		draw_arc(cao.anchor, lerpf(28.0, 9.0, fade), 0.0, TAU, 24, Color(Cao.CORE, fade), 2.0)
	if cao.vault_left > 0.0:
		var fade := cao.vault_left / 0.20
		var start := cao.vault_from + Vector2(0, 6)
		var end := fighter.position + Vector2(0, 6)
		draw_polyline(PackedVector2Array([start, start.lerp(end, 0.5) - Vector2(0, 15), end]),
			Color(Cao.CORE, fade * 0.52), 1.0)


func _draw_cao_weapon(fighter: Fighter, body: Transform2D) -> void:
	var cao := fighter.cao
	if fighter.cao_owner != null:
		var clone_hand := WeaponPose.hand(body, fighter.facing)
		var clone_angle := fighter.facing.angle() if fighter.attack_tick >= 0 else WeaponPose.carry_angle(fighter.facing)
		WangEffects.katana(self, clone_hand, clone_angle, 10.0)
		return
	if cao.gun_left > 0.0:
		var grip := WeaponPose.hand(body, fighter.facing, 1, 4.0, 2.0)
		var origin := grip - cao.aim * 4.0 + Vector2(0, -2)
		var barrel := origin + cao.aim * 15.0
		draw_line(origin, barrel, Cao.DARK, 5.0)
		draw_line(origin, barrel, Color("#a99cac"), 2.0)
		draw_line(grip - Vector2(0, 2), grip + Vector2(0, 4), Cao.DARK, 3.0)
		WeaponPose.fist(self, grip, Color("#dfae90"))
		if cao.muzzle_left > 0.0:
			draw_circle(barrel + cao.aim * 2.0, 4.0, Cao.EDGE)
			draw_circle(barrel + cao.aim * 2.0, 2.0, Cao.CORE)
	if fighter.attack_tick >= 0 or cao.gun_left <= 0.0:
		var angle := WeaponPose.carry_angle(fighter.facing)
		var extension := 0.0
		if fighter.attack_tick >= 0:
			var progress := clampf(float(fighter.attack_tick) / float(Cao.IMPACT_TICKS[cao.stage] + 8), 0.0, 1.0)
			var stroke := -1.0 if cao.stage == 1 else 1.0
			angle = WeaponPose.swing_angle(fighter.facing, progress, -1.2 * stroke, 0.9 * stroke)
			extension = sin(progress * PI) * 6.0
		var grip := WeaponPose.hand(body, fighter.facing, -1 if cao.gun_left > 0.0 else 1, extension)
		WangEffects.katana(self, grip, angle, 24.0 if cao.echo_left > 0.0 else 20.0)
		WeaponPose.fist(self, grip, Color("#dfae90"))


func _draw_cao_shot(shot: Cao.Shot) -> void:
	var at := (shot.position - Vector2(0, 8)).round()
	if shot.wave:
		var angle := shot.direction.angle()
		draw_arc(at - shot.direction * 8.0, 13.0, angle - 0.92, angle + 0.92, 16, Color(Cao.DARK, 0.8), 7.0)
		draw_arc(at - shot.direction * 7.0, 13.0, angle - 0.94, angle + 0.94, 16, Cao.EDGE, 4.0)
		draw_arc(at - shot.direction * 6.0, 13.0, angle - 0.78, angle + 0.78, 14, Cao.CORE, 1.5)
	else:
		draw_line(at - shot.direction * 9.0, at, Cao.EDGE, 2.0)
		draw_rect(Rect2(at - Vector2.ONE, Vector2(3, 2)), Cao.CORE)


func _draw_cao_effects(fighter: Fighter) -> void:
	var cao := fighter.cao
	var center := fighter.position.round()
	if cao.swing_left > 0.0:
		var fade := cao.swing_left / 0.22
		var angle := fighter.facing.angle()
		var reach := cao.swing_reach * lerpf(1.0, 0.72, fade)
		draw_arc(center - Vector2(0, 7), reach, angle - 0.92, angle + 0.92, 24, Color(Cao.DARK, fade * 0.76), 6.0)
		draw_arc(center - Vector2(0, 7), reach, angle - 0.86, angle + 0.86, 24, Color(Cao.EDGE, fade), 3.0)
		draw_arc(center - Vector2(0, 7), reach, angle - 0.72, angle + 0.72, 24, Color(Cao.CORE, fade), 1.0)
	if cao.clones_remaining > 0:
		draw_arc(center + Vector2(0, 8), 16.0, 0.0, TAU, 24, Color(Cao.EDGE, 0.52), 1.0)
	if cao.orbit_left > 0.0:
		draw_arc(center, Cao.ORBIT_RADIUS, 0.0, TAU, 45, Color(Cao.EDGE, 0.25), 1.0)
		for index in range(3):
			var at := (center + cao.orbit_at(index)).round() - Vector2(0, 7)
			var angle := cao.orbit_angle + TAU * float(index) / 3.0
			draw_arc(center - Vector2(0, 7), Cao.ORBIT_RADIUS, angle - 0.55, angle, 10, Color(Cao.EDGE, 0.7), 2.0)
			draw_circle(at, 9.0, Color(Cao.DARK, 0.5))
			draw_circle(at, 6.0, Cao.EDGE)
			draw_circle(at, 3.0, Cao.CORE)


func _draw_fighter(fighter: Fighter, stationary_dummy := false, offset := Vector2.ZERO) -> void:
	if fighter.workshop != null and fighter.health > 0 and offset == Vector2.ZERO:
		workshop_combat.draw_fighter(self, fighter)
	if fighter.atien_unit != null:
		if fighter.health > 0 and not atien_combat.obscured(fighter):
			AtienEffects.unit(self, fighter)
		return
	if fighter.liujing_companion:
		if fighter.health > 0:
			LiujingEffects.companion(self, fighter, _directional_frame(fighter))
		return
	if fighter.erased and fighter != erase_target:
		return
	var center := (fighter.position + offset).round()
	if fighter.atien != null and fighter.atien.mounted and fighter.health > 0:
		AtienEffects.mount(self, fighter, center)
		center.y -= 34.0
	if fighter.wang_down_left > 0.0:
		var frame := _directional_frame(fighter) if fighter.directional else Rect2(0, 0, 16, 28)
		var size := fighter.frame_size if fighter.directional else Vector2(32, 56)
		if fighter.character_id == CharacterRoster.DORM:
			size = (size * fighter.dorm.visual_scale()).round()
		draw_set_transform(center + Vector2(-9, 11), 1.38)
		_draw_battle_body(fighter, Rect2(Vector2(-size.x * 0.5, 9.0 - size.y), size), frame, Color("#d2cdea"))
		draw_set_transform(Vector2.ZERO)
		return
	var facing_angle := fighter.facing.angle()
	if (not fighter.is_jiang and fighter.wking == null and fighter.song == null and fighter.wang == null and fighter.wang_owner == null
			and fighter.chen == null and fighter.hu == null and fighter.cao == null and fighter.cao_owner == null
			and fighter.dorm == null and fighter.rx == null
			and fighter.attack_tick >= 0 and fighter.attack_tick < WINDUP_TICKS):
		if fighter.uses_ink:
			var aim := (center + fighter.facing * (19.0 + fighter.attack_tick)).round()
			draw_circle(aim, 2.0 + fighter.attack_tick * 0.5, Color(INK_ACCENT, 0.25))
			draw_circle(aim, 2.0, Color("#ffefd4"))
		elif fighter.uses_lantern:
			var at := (center + fighter.facing * 16.0).round()
			_draw_light_wave(at, facing_angle, 0.45, 0.44)
		else:
			draw_arc(center, ATTACK_RANGE, facing_angle - ATTACK_HALF_ANGLE,
				facing_angle + ATTACK_HALF_ANGLE, 14, Color(fighter.color, 0.36), 1.0)
	var foot_scale := 0.5 if fighter.cao_owner != null else 1.0
	draw_rect(Rect2(center + Vector2(-11 * foot_scale, 8), Vector2(22, 6) * foot_scale), Color(0.025, 0.04, 0.09, 0.7))
	draw_rect(Rect2(center + Vector2(-7 * foot_scale, 12), Vector2(14, 2) * foot_scale), fighter.color)
	if not stationary_dummy and fighter.cao_owner == null:
		_draw_facing_marker(fighter, center)

	if (fighter.is_jiang or _uses_armor_moves(fighter)) and fighter.appetite.rolling:
		_draw_jiang_roll(fighter, center)
		return
	if fighter.directional:
		var body := _draw_directional_body(fighter, center)
		if fighter.character_id == CharacterRoster.WU and fighter.health > 0:
			WuEffects.weapon(self, fighter, body)
		if fighter.rx != null and fighter.health > 0:
			RxEffects.equipment(self, fighter, body)
		if fighter.character_id == CharacterRoster.WILLOW and fighter.health > 0:
			WillowEffects.weapon(self, fighter, body)
		if fighter.character_id == CharacterRoster.REAPER and fighter.health > 0:
			ReaperEffects.weapon(self, fighter, body)
		if fighter.liujing != null and fighter.health > 0:
			LiujingEffects.weapon(self, fighter, liujing_combat, body)
		if fighter.character_id == CharacterRoster.FANTASY and fighter.health > 0:
			FantasyEffects.weapon(self, fighter, body)
		if fighter.character_id == CharacterRoster.DORM and fighter.health > 0:
			DormEffects.weapon(self, fighter, body)
		if _uses_armor_moves(fighter) and fighter.attack_tick >= 0:
			_draw_jiang_strike(fighter, center)
		if fighter.song != null and ((fighter.hu == null and fighter.wking == null) or fighter.song.spin_left > 0.0 or fighter.song.aftermath_left > 0.0):
			_draw_song_equipment(fighter, center, body)
		if fighter.wang != null and fighter.hu == null and fighter.wking == null:
			var blade := fighter.wang
			var blade_angle := WeaponPose.carry_angle(fighter.facing, sin(fighter.pose_time * 11.0) if fighter.walking else 0.0)
			var extension := 0.0
			if fighter.attack_tick >= 0:
				var phase := clampf(float(fighter.attack_tick) / 14.0, 0.0, 1.0)
				blade_angle = (lerp_angle(fighter.facing.angle(), blade_angle, smoothstep(0.54, 1.0, phase))
					if blade.thrust else WeaponPose.swing_angle(fighter.facing, phase, -1.10, 1.04))
				extension = sin(phase * PI) * (9.0 if blade.thrust else 4.0)
			var at := WeaponPose.hand(body, fighter.facing, 1, extension)
			WeaponPose.forearm(self, body, fighter.facing, at, Color("#42414c"))
			WangEffects.katana(self, at, blade_angle, 21.0)
			WeaponPose.fist(self, at, Color("#d6ac91"))
		if fighter.cao_owner != null or (fighter.cao != null and fighter.hu == null and fighter.wking == null):
			_draw_cao_weapon(fighter, body)
		if (fighter.hu != null and not _uses_armor_moves(fighter) and not (fighter.chen != null and fighter.chen.giant_left > 0.0)
				and not (fighter.song != null and (fighter.song.spin_left > 0.0 or fighter.song.aftermath_left > 0.0))):
			_draw_hu_weapon(fighter, body)
		return

	if stationary_dummy and fighter.impact_left > 0.0:
		var recoil := minf(1.0, fighter.impact_left / 0.18)
		center += (fighter.impact_direction * recoil * float(3 + fighter.impact_strength)).round()
	var row := 1 if fighter.walking else 0
	var frame := floori(fighter.pose_time * (11.0 if fighter.walking else 5.0)) % 4
	if fighter.hit_flash > 0.04:
		row = 2
		frame = 0
	elif fighter.attack_tick >= 0:
		frame = 1 if _swing_active(fighter) else 0
		if _swing_active(fighter):
			center += (fighter.facing * 4.0).round()
	var tint := Color.WHITE if fighter.health > 0 else Color(0.53, 0.6, 0.7)
	if fighter.wu_clone_kind == WuPower.Clone.ONE_SWING:
		tint = Color(1.00, 0.82, 0.94, 0.84)
	elif fighter.wu_clone_kind == WuPower.Clone.LANDING:
		tint = Color(0.96, 0.88, 1.00, 0.94)
	var flip := -1.0 if fighter.flip_x else 1.0
	draw_set_transform(center, 0.0, Vector2(flip, 1.0))
	var size := (Vector2(32, 56) * _body_scale(fighter)).round()
	_draw_battle_body(fighter, Rect2(Vector2(-size.x * 0.5, 12 - size.y).round(), size),
		Rect2(frame * 16, row * 28, 16, 28), tint)
	draw_set_transform(Vector2.ZERO)


func _draw_jiang_roll(fighter: Fighter, center: Vector2) -> void:
	var appetite := fighter.appetite
	var side := fighter.facing.orthogonal()
	var radius := roundf((19.0 if appetite.armored else 15.0) * _body_scale(fighter))
	var core := center + Vector2(0, 12 - radius)
	for index in range(3):
		var stagger := sin(fighter.pose_time * 23.0 + index * 1.5) * 5.0
		var at := core - fighter.facing * (radius + 5.0 + index * 5.0) + side * stagger
		var dust := Color("#d79d69", 0.72 - index * 0.15) if appetite.armored else Color("#b19881", 0.43 - index * 0.10)
		draw_line(at.round(), (at - fighter.facing * (7.0 - index)).round(), dust, 2.0)
	if appetite.armored:
		_draw_meteor_head(fighter, core, radius)
	else:
		var flip := -1.0 if fighter.facing.x < -0.1 else 1.0
		var angle := roundf(appetite.roll_angle / (TAU / 16.0)) * (TAU / 16.0)
		draw_set_transform(core, angle, Vector2(flip, 1.0))
		draw_texture_rect(JIANG_CURL, Rect2(Vector2(-radius, -radius), Vector2.ONE * radius * 2.0), false)
		draw_set_transform(Vector2.ZERO)
	if appetite.rolling_feast:
		draw_arc(core, radius + 3.0, appetite.roll_angle, appetite.roll_angle + PI, 14, Color("#efbc72"), 1.0)


func _draw_meteor_head(fighter: Fighter, core: Vector2, radius: float) -> void:
	var spin := fighter.appetite.roll_angle
	var spine := PackedVector2Array()
	for index in range(4):
		var link := core - fighter.facing * (radius - 5.0 + index * 6.0)
		link += Vector2(0, sin(spin * 1.7 - index * 0.8) * index * 1.4)
		spine.append(link.round())
	draw_polyline(spine, Color("#1a1820"), 5.0)
	draw_polyline(spine, Color("#a29383"), 2.0)
	for index in range(1, spine.size()):
		draw_rect(Rect2(spine[index] - Vector2(2, 2), Vector2(4, 4)), Color("#daceb2"), false)

	var contour := PackedVector2Array()
	for index in range(METEOR_SPIKES * 4):
		var angle := spin + float(index) * TAU / float(METEOR_SPIKES * 4)
		var outer := radius if index % 4 == 0 or index % 4 == 1 else radius - 5.0
		contour.append((core + Vector2.from_angle(angle) * outer).round())
	draw_colored_polygon(contour, Color("#171722"))
	contour.append(contour[0])
	draw_polyline(contour, Color("#c0b1a4"), 2.0)
	draw_circle(core, radius - 6.0, Color("#494755"))
	draw_circle(core + Vector2(1, 2), radius - 9.0, Color("#242430"))
	draw_arc(core, radius - 5.0, PI * 0.97, PI * 1.91, 14, Color("#f5e4c4"), 2.0)
	for index in range(METEOR_SPIKES):
		var spoke := Vector2.from_angle(spin + float(index) * TAU / float(METEOR_SPIKES))
		var rivet := (core + spoke * (radius - 6.0)).round()
		draw_rect(Rect2(rivet - Vector2.ONE, Vector2(3, 3)), Color("#d6c7ae"))
	draw_set_transform(core, spin)
	draw_colored_polygon(PackedVector2Array([Vector2(-7, 0), Vector2(0, -7), Vector2(7, 0), Vector2(0, 7)]),
		Color("#857c79"))
	draw_line(Vector2(-5, 0), Vector2(0, -5), Color("#f7dfb5"), 2.0)
	draw_set_transform(Vector2.ZERO)


func _draw_jiang_strike(fighter: Fighter, center: Vector2) -> void:
	var style := fighter.appetite.strike_style
	var impact_tick: int = ARMOR_STRIKE_IMPACT_TICKS[style]
	var tick := fighter.attack_tick
	var reach := clampf(float(tick) / impact_tick, 0.0, 1.0) if tick <= impact_tick else maxf(0.0, 1.0 - (tick - impact_tick) / 8.0)
	if reach <= 0.0:
		return
	var aim := fighter.facing
	var side := aim.orthogonal()
	var sweep := lerpf(-7.0, 10.0, reach) if style == 1 else -5.0
	var shoulder := center + Vector2(0, -11) + side * (3.0 if style == 1 else -3.0)
	var fist := (shoulder + aim * (8.0 + (17.0 if style == 1 else 13.0) * reach) + side * sweep).round()
	draw_line(shoulder, fist, Color("#181824"), 10.0)
	draw_line(shoulder, fist, Color("#aaa0a0"), 6.0)
	draw_line(shoulder + Vector2(0, 1), fist + Vector2(0, 1), Color("#4c4955"), 4.0)
	draw_rect(Rect2(fist - Vector2(4, 4), Vector2(8, 8)), Color("#d4c4b3"))
	draw_rect(Rect2(fist - Vector2(3, 2), Vector2(6, 5)), Color("#68616a"))
	if tick >= impact_tick:
		var angle := aim.angle()
		var fade := reach * 0.83
		draw_arc(center + Vector2(0, -9), 28.0 if style == 1 else 23.0,
			angle - (0.86 if style == 1 else 0.33), angle + (0.73 if style == 1 else 0.28),
			15, Color(JIANG_IMPACT_COLOR, fade), 2.0)


func _draw_jiang_impact(fighter: Fighter) -> void:
	var at := fighter.impact_at.round()
	var fraction := fighter.impact_left / JIANG_IMPACT_SECONDS
	var elapsed := 1.0 - fraction
	var strength := float(fighter.impact_strength)
	var angle := fighter.impact_direction.angle()
	var radius := 8.0 + strength * 3.0 + elapsed * 22.0
	draw_arc(at, radius, angle - 1.45, angle + 1.45, 18, Color(JIANG_IMPACT_COLOR, fraction), 2.0)
	if fighter.impact_strength >= 2:
		draw_arc(at + Vector2(0, 10), radius * 1.18, 0.0, TAU, 24, Color(JIANG_IMPACT_COLOR, fraction * 0.44), 2.0)
	for index in range(7):
		var ray := Vector2.from_angle(angle + (float(index) - 3.0) * 0.52)
		var inner := (at + ray * (3.0 + elapsed * 18.0)).round()
		var outer := (at + ray * (10.0 + strength * 3.0 + elapsed * 29.0)).round()
		draw_line(inner, outer, Color(JIANG_IMPACT_COLOR, fraction), 2.0)
		draw_rect(Rect2(outer, Vector2(2, 2)), Color("#fff0c6", fraction))
	if fraction > 0.64:
		var core := Color("#fff1cb", fraction)
		draw_line(at - Vector2(9, 0), at + Vector2(9, 0), core, 3.0)
		draw_line(at - Vector2(0, 8), at + Vector2(0, 8), core, 3.0)


func _draw_directional_body(fighter: Fighter, center: Vector2) -> Transform2D:
	var size := (fighter.frame_size * _body_scale(fighter)).round()
	if fighter.character_id == CharacterRoster.DORM:
		size = (fighter.frame_size * fighter.dorm.visual_scale()).round()
	var region := _directional_frame(fighter)
	var column := roundi(region.position.x / fighter.frame_size.x)
	var sheet_scale := size / fighter.frame_size
	var hit_shift := _hit_body_shift(fighter)
	var tint := Color.WHITE if fighter.health > 0 else Color(0.53, 0.6, 0.7)
	if fighter.reaper != null and fighter.reaper.flash_left > 0.0:
		tint = Color("#73617f").lerp(tint, 1.0 - clampf(fighter.reaper.flash_left / 0.18, 0.0, 1.0))
	if fighter.liujing != null and fighter.liujing.flow:
		center.y -= roundf(4.0 + 2.0 * sin(fighter.pose_time * 7.0))
		tint = tint.lerp(LiujingEffects.WHITE, 0.4)
	if fighter.fantasy != null and fighter.health > 0:
		var fantasy := fighter.fantasy
		if fantasy.grace_left > 0.0:
			draw_arc(center + Vector2(0, 9), 14.0, 0.0, TAU, 24, Color(FantasyEffects.GOLD, 0.46), 1.0)
			center.y -= roundf(5.0 + sin(fighter.pose_time * 7.0) * 2.0)
		if fantasy.attack_left > 0.0:
			var duration := 0.28 if fantasy.stance else 0.24
			var phase := sin(clampf(1.0 - fantasy.attack_left / duration, 0.0, 1.0) * PI)
			var style := posmod(fantasy.combo - 1, 3)
			match style:
				FantasyPower.Cue.SLASH:
					center += (fighter.facing.orthogonal() * phase * 3.0).round()
				FantasyPower.Cue.THRUST:
					center += (fighter.facing * phase * 5.0).round()
				FantasyPower.Cue.CROSS:
					center += (fighter.facing * phase * 2.0 + Vector2(0, -phase * 4.0)).round()
		if fantasy.stance:
			tint = tint.lerp(FantasyEffects.PEARL, 0.22)
	if fighter.song_owner != null:
		tint = Color(fighter.color.lightened(0.56), 0.76)
	if fighter.wang_owner != null:
		tint = Color("#91dcef", 0.65)
	if fighter.cao_owner != null:
		tint = Color("#ffbdd3", 0.88)
		center.y -= 4.0
	if fighter.cao != null and fighter.cao.vault_left > 0.0:
		center.y -= roundf(sin(fighter.cao.vault_left / 0.20 * PI) * 10.0)
	if fighter.chen != null:
		if fighter.chen.flight_left > 0.0 and fighter.chen.fall_left == 0.0:
			var hover := roundf(16.0 + sin(fighter.pose_time * 7.0) * 2.0)
			draw_arc(center + Vector2(0, 9), 17.0 * sqrt(_body_scale(fighter)), 0.0, TAU, 24,
				Color(ChenEffects.ICE_EDGE, 0.45), 1.0)
			center.y -= hover
		if fighter.chen.fall_left > 0.0:
			draw_set_transform(center + Vector2(-16, 8), 1.38)
			_draw_battle_body(fighter, Rect2(Vector2(-size.x * 0.5, -size.y * 0.72), size), region, tint)
			draw_set_transform(Vector2.ZERO)
			return WeaponPose.body_pose(center + Vector2(-16, 8), fighter.facing, column, sheet_scale,
				1.38, size.y * 0.28, hit_shift)
	if fighter.song != null and fighter.song.aftermath in [SongAxe.Aftermath.FALL, SongAxe.Aftermath.CRAWL]:
		var angle := 1.02 if fighter.song.aftermath == SongAxe.Aftermath.CRAWL else PI * 0.47
		draw_set_transform(center + Vector2(-9, 9), angle)
		_draw_battle_body(fighter, Rect2(Vector2(-size.x * 0.5, 8.0 - size.y).round(), size), region, tint)
		draw_set_transform(Vector2.ZERO)
		return WeaponPose.body_pose(center + Vector2(-9, 9), fighter.facing, column, sheet_scale, angle, 8.0, hit_shift)
	if fighter.character_id == CharacterRoster.DORM and fighter.attack_tick >= 0:
		var dorm := fighter.dorm
		var winding := fighter.attack_tick < DormLeader.IMPACT_TICK
		var phase := -1.0 if winding else DormEffects.SLASH_SECONDS - dorm.slash_left
		var pose := DormEffects.swing_pose(fighter.facing, dorm.swing_progress / DormLeader.IMPACT_TICK,
			phase, dorm.swing_dual if winding else dorm.slash_dual)
		var rotated_origin := (center + Vector2(0, 10) + pose.origin).round()
		draw_set_transform(rotated_origin, pose.get_rotation())
		_draw_battle_body(fighter, Rect2(Vector2(-size.x * 0.5, 3.0 - size.y).round(), size), region, tint)
		draw_set_transform(Vector2.ZERO)
		return WeaponPose.body_pose(rotated_origin, fighter.facing, column, sheet_scale, pose.get_rotation(), 3.0, hit_shift)
	_draw_battle_body(fighter,
		Rect2(center + Vector2(-size.x * 0.5, 13.0 - size.y).round(), size), region, tint)
	return WeaponPose.body_pose(center, fighter.facing, column, sheet_scale, 0.0, 13.0, hit_shift)


func _draw_song_equipment(fighter: Fighter, center: Vector2, body: Transform2D) -> void:
	var axe := fighter.song
	var grip := WeaponPose.hand(body, fighter.facing)
	var angle := WeaponPose.carry_angle(fighter.facing, sin(fighter.pose_time * 11.0) if fighter.walking else 0.0)
	if axe.aftermath == SongAxe.Aftermath.FALL:
		grip = center + Vector2(6, 8)
		angle = 0.28
	elif axe.aftermath == SongAxe.Aftermath.CRAWL:
		angle -= 0.17
	elif axe.aftermath == SongAxe.Aftermath.VOMIT:
		var opacity := minf(1.0, axe.aftermath_left * 3.3)
		var at := center - Vector2(0, 13)
		for index in range(5):
			var splash := fighter.facing.rotated((index - 2) * 0.16)
			var point := (at + splash * (8.0 + index * 3.0 + (1.0 - opacity) * 9.0)).round()
			draw_rect(Rect2(point, Vector2(3, 2)), Color("#a5ad58", opacity))
	elif axe.spin_left > 0.0:
		angle = axe.rotation
		SongEffects.sweep(self, grip, axe.reach() - 10.0, angle, true, 0.88)
	elif fighter.attack_tick >= 0:
		var tick := fighter.attack_tick
		var lifting := SongAxe.SWING_IMPACT_TICK + 3
		if tick < lifting:
			var swing := float(tick) / lifting
			grip = WeaponPose.hand(body, fighter.facing, 1, sin(swing * PI) * 6.0)
			angle = WeaponPose.swing_angle(fighter.facing, swing * 0.69, -1.23, 1.03)
		elif tick < SongAxe.CHOP_IMPACT_TICK:
			var ready := inverse_lerp(lifting, SongAxe.CHOP_IMPACT_TICK, tick)
			grip = WeaponPose.hand(body, fighter.facing, 1, ready * 3.0, ready * 4.0)
			angle = lerp_angle(fighter.facing.angle() + 0.9, -PI * 0.5, ready)
		else:
			var follow := clampf(float(tick - SongAxe.CHOP_IMPACT_TICK) / 10.0, 0.0, 1.0)
			grip = WeaponPose.hand(body, fighter.facing, 1, (1.0 - follow) * 7.0)
			angle = lerp_angle(fighter.facing.angle(), angle, follow)
		if axe.swing_flash > 0.0:
			var fraction := axe.swing_flash / 0.19
			if tick < SongAxe.CHOP_IMPACT_TICK:
				SongEffects.sweep(self, center - Vector2(0, 7), axe.reach() - 4.0, fighter.facing.angle(), false, fraction)
			else:
				SongEffects.chop(self, center, fighter.facing, axe.reach() + SongAxe.CHOP_EXTRA_REACH, fraction)
	SongEffects.axe(self, grip, angle, axe.reach() - SongAxe.REACH)
	if axe.aftermath != SongAxe.Aftermath.FALL:
		WeaponPose.fist(self, grip, Color("#d6ab9b"))


func _hu_attack_name(fighter: Fighter) -> String:
	if fighter.chen != null and fighter.chen.giant_left > 0.0:
		return "火球，长按冰柱"
	if _uses_armor_moves(fighter):
		return "重拳，长按流星锤"
	var arsenal := fighter.hu
	if arsenal.focus_left > 0.0:
		if arsenal.weapon == HuArsenal.Weapon.SWORD:
			return "双剑"
		if arsenal.weapon == HuArsenal.Weapon.SABER:
			return "巨刀"
	return HuArsenal.NAMES[arsenal.weapon]


func _uses_armor_moves(fighter: Fighter) -> bool:
	return (fighter.is_jiang or fighter.hu != null) and fighter.appetite != null and fighter.appetite.armored


func _draw_hu_weapon(fighter: Fighter, body: Transform2D) -> void:
	var arsenal := fighter.hu
	var extension := 0.0
	var angle := WeaponPose.carry_angle(fighter.facing)
	var off_angle := WeaponPose.carry_angle(fighter.facing, 0.0, -1)
	if fighter.attack_tick >= 0 and arsenal.weapon != HuArsenal.Weapon.BOW:
		var phase := clampf(float(fighter.attack_tick) / float(arsenal.hit_tick() + 4), 0.0, 1.0)
		angle = WeaponPose.swing_angle(fighter.facing, phase, -1.17, 0.86)
		off_angle = WeaponPose.swing_angle(fighter.facing, phase, -0.74, 1.09, -1)
		extension = sin(phase * PI) * 5.0
	elif arsenal.weapon == HuArsenal.Weapon.BOW and fighter.attack_tick >= 0:
		extension = 6.0
		angle = fighter.facing.angle()
	var grip := WeaponPose.hand(body, fighter.facing, 1, extension)
	var off := WeaponPose.hand(body, fighter.facing, -1, extension * 0.75)
	WeaponPose.forearm(self, body, fighter.facing, grip, Color("#403c47"))
	if arsenal.weapon == HuArsenal.Weapon.SWORD and arsenal.focus_left > 0.0:
		WeaponPose.forearm(self, body, fighter.facing, off, Color("#403c47"), -1)
	HuEffects.weapon(self, grip, angle, arsenal.weapon, arsenal.focus_left > 0.0, off, off_angle)
	WeaponPose.fist(self, grip, Color("#e5b898"))
	if arsenal.weapon == HuArsenal.Weapon.SWORD and arsenal.focus_left > 0.0:
		WeaponPose.fist(self, off, Color("#e5b898"))
	if arsenal.swing_left > 0.0:
		HuEffects.cut(self, grip, fighter.facing.angle(), arsenal.reach(), arsenal.weapon,
			arsenal.focus_left > 0.0, arsenal.swing_left / 0.15)


func _draw_hu_effects(fighter: Fighter) -> void:
	var arsenal := fighter.hu
	var at := fighter.position.round() + Vector2(0, 9)
	if arsenal.focus_left > 0.0 or (fighter.appetite != null and fighter.appetite.armored):
		draw_arc(at, 17.0, 0.0, TAU, 24, Color(HuEffects.FOCUS, 0.66), 1.0)
	if arsenal.borrow_flash > 0.0:
		var fraction := arsenal.borrow_flash / 0.56
		var radius := 17.0 + (1.0 - fraction) * 35.0
		draw_arc(at, radius, 0.0, TAU, 30, Color(HuEffects.BRIGHT, fraction * 0.84), 2.0)


func _draw_wang_effects(fighter: Fighter, other: Fighter) -> void:
	var center := fighter.position.round()
	if fighter.wang_kick_flash > 0.0:
		WangEffects.kick(self, center - Vector2(0, 8), fighter.facing,
			clampf(fighter.wang_kick_flash / 0.31, 0.0, 1.0))
	if fighter.wang_down_left > 0.0:
		draw_circle(center, 23.0, Color(WangEffects.SPACE, 0.13))
		draw_arc(center, 23.0, 0.0, TAU, 26, Color(WangEffects.EDGE, 0.65), 1.0)
		return
	if fighter.wang == null:
		return
	var blade := fighter.wang
	if blade.rush_left > 0.0 and fighter.walking:
		var side := fighter.facing.orthogonal()
		for index in range(4):
			var start := (center - fighter.facing * (13.0 + index * 6.0) + side * (index * 5.0 - 7.0)).round()
			draw_line(start, (start - fighter.facing * 10.0).round(), Color(WangEffects.RUSH, 0.62 - index * 0.1), 2.0)
	if blade.slash_left > 0.0:
		var reach := WangBlade.REACH + (5.0 if blade.thrust else 0.0)
		if blade.slash_boosted:
			reach *= 1.0 + WangBlade.RUSH_REACH
		WangEffects.cut(self, center - Vector2(0, 7), fighter.facing, reach,
			blade.thrust, blade.slash_boosted, blade.slash_left / 0.18)
	if blade.kick_pending > 0.0:
		WangEffects.portal(self, center + fighter.facing * 23.0 - Vector2(0, 9), fighter.pose_time * 8.0)
		WangEffects.portal(self, other.position - other.facing * 23.0 - Vector2(0, 9), -fighter.pose_time * 8.0)


func _draw_song_clone_feedback(clone: Fighter) -> void:
	var at := (clone.position - Vector2(11, 31)).round()
	draw_rect(Rect2(at - Vector2.ONE, Vector2(24, 5)), Color("#121722"))
	draw_rect(Rect2(at, Vector2(roundf(22.0 * clone.health / clone.max_health), 3)), clone.color.lightened(0.20))
	_draw_effects(clone)
	_draw_ink_marks(clone)
	_draw_stun(clone)


func _draw_battle_body(fighter: Fighter, bounds: Rect2, region: Rect2, tint: Color) -> void:
	if fighter.feedback_left > CombatFeedback.DURATION - 0.07:
		var peak := (fighter.feedback_left - (CombatFeedback.DURATION - 0.07)) / 0.07
		tint = tint.lerp(fighter.feedback_tint.lightened(0.55), peak * fighter.feedback_strength * 0.72)
		bounds.position += _hit_body_shift(fighter)
	if fighter != erase_target or erase_elapsed < 0.67:
		draw_texture_rect_region(fighter.body_sheet, bounds, region, tint)
		return
	if fighter.wking != null and fighter.wking.revive_left > 0.0:
		draw_texture_rect_region(fighter.body_sheet, bounds, region, tint)
		return
	var progress := smoothstep(0.67, WkingPower.ERASE_HIT_TIME, erase_elapsed)
	for row in range(10):
		var edge := clampf(1.0 - progress * (1.24 + float((row * 57) % 7) * 0.09), 0.0, 1.0)
		if edge <= 0.0:
			continue
		var strip := Rect2(bounds.position + Vector2(0, row * bounds.size.y / 10.0),
			Vector2(bounds.size.x * edge, bounds.size.y / 10.0))
		var source := Rect2(region.position + Vector2(0, row * region.size.y / 10.0),
			Vector2(region.size.x * edge, region.size.y / 10.0))
		draw_texture_rect_region(fighter.body_sheet, strip, source, tint.lerp(WkingEffects.EDGE, progress * 0.75))


func _hit_body_shift(fighter: Fighter) -> Vector2:
	var peak := clampf((fighter.feedback_left - (CombatFeedback.DURATION - 0.07)) / 0.07, 0.0, 1.0)
	return fighter.feedback_heading * roundf(peak * fighter.feedback_strength * 3.0)


func _directional_frame(fighter: Fighter) -> Rect2:
	var row := posmod(roundi(fighter.facing.angle() / (TAU / 8.0)), 8)
	var column := floori(fighter.pose_time * 3.0) % 2
	if fighter.walking:
		column = 2 + (floori(fighter.pose_time * 11.0) % 4)
	if fighter.attack_tick >= 0:
		var impact_tick := WINDUP_TICKS
		if fighter.wking == null:
			if fighter.song != null:
				impact_tick = SongAxe.SWING_IMPACT_TICK
			if fighter.wang != null:
				impact_tick = WangBlade.HIT_TICK
			if fighter.hu != null:
				impact_tick = fighter.hu.hit_tick()
			elif fighter.cao != null:
				impact_tick = Cao.IMPACT_TICKS[fighter.cao.stage]
			elif fighter.dorm != null:
				impact_tick = DormLeader.IMPACT_TICK
		column = 6 if fighter.attack_tick < impact_tick else 7
	if fighter.hit_flash > 0.04:
		column = 8
	return Rect2(Vector2(column, row) * fighter.frame_size, fighter.frame_size)


func _draw_ink_shots() -> void:
	for shot in ink_shots:
		var center := shot.position.round()
		var color := INK_ALLY if _is_practice_ally(shot.owner, shot.target) else INK_ACCENT
		draw_circle(center, 10.0, Color(color, 0.13))
		draw_circle(center, 8.0, Color(color, 0.32))
		draw_circle(center, 6.0, color)
		draw_circle(center, 3.5, Color("#fff1db"))
		draw_rect(Rect2(center - Vector2(2, 2), Vector2(2, 2)), Color.WHITE)


func _draw_light_wave(at: Vector2, angle: float, scale_factor: float, opacity: float) -> void:
	var shape := PackedVector2Array(LX_WAVE_SHAPE)
	draw_set_transform(at, angle, Vector2.ONE * scale_factor * 1.12)
	draw_colored_polygon(shape, Color(LX_LANTERN, 0.28 * opacity))
	draw_set_transform(at, angle, Vector2.ONE * scale_factor)
	draw_colored_polygon(shape, Color(LX_LANTERN, opacity))
	var edge := shape.slice(1, 8)
	draw_polyline(edge, Color("#fff4d5", opacity), 1.4)
	draw_set_transform(Vector2.ZERO)


func _draw_ink_marks(fighter: Fighter) -> void:
	if fighter.ink_marks == 0 and not fighter.ink_seal and fighter.tempo_left == 0.0 and fighter.ink_stamp_left == 0.0:
		return
	var center := fighter.position.round()
	var color := INK_ALLY if fighter.ink_allied else INK_ACCENT
	if fighter.ink_stamp_left > 0.0:
		_draw_ink_pulse(fighter, center, color)
	if fighter.ink_marks == 0 and not fighter.ink_seal and fighter.tempo_left == 0.0:
		return
	var text := "印  %d" % fighter.ink_marks
	if fighter.ink_seal:
		text += "  册"
	if fighter.tempo_left > 0.0:
		text += "  ↑" if fighter.tempo_scale > 1.0 else "  ↓"
	var anchor := center + Vector2(0, 26 if center.y < 126 else -39)
	var width := ceili(hud_font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x) + 12
	var back := Rect2((anchor - Vector2(width * 0.5, 8.0)).round(), Vector2(width, 16))
	draw_rect(back, Color("#281c2d"))
	draw_rect(back, color.darkened(0.4) if fighter.ink_seal else INK_OUTLINE, false)
	draw_string(hud_font, back.position + Vector2(6, 12), text,
		HORIZONTAL_ALIGNMENT_LEFT, -1, 11, color)


func _draw_ink_pulse(fighter: Fighter, center: Vector2, color: Color) -> void:
	var fraction := fighter.ink_stamp_left / fighter.ink_effect_duration
	var tint := Color(color, fraction)
	var radius := roundf(9.0 + (1.0 - fraction) * 14.0)
	match fighter.ink_effect:
		InkEffect.TEMPO:
			var sign_y := -1.0 if fighter.tempo_scale > 1.0 else 1.0
			for x in [-17.0, 17.0]:
				var at := center + Vector2(x, sign_y * radius)
				draw_polyline(PackedVector2Array([at + Vector2(-4, -sign_y * 4),
					at, at + Vector2(4, -sign_y * 4)]), tint, 2.0)
		InkEffect.SEAL:
			var square := Vector2.ONE * radius
			draw_rect(Rect2(center - square, square * 2.0), tint, false, 2.0)
			draw_line(center + Vector2(-radius, 0), center + Vector2(radius, 0), tint, 1.0)
		InkEffect.FOLD:
			var page := roundf(4.0 + 18.0 * fraction)
			draw_polyline(PackedVector2Array([center + Vector2(-page, -17), center,
				center + Vector2(page, -17)]), tint, 3.0)
			draw_polyline(PackedVector2Array([center + Vector2(-page, 13), center,
				center + Vector2(page, 13)]), tint, 2.0)
			draw_arc(center, radius + 10.0, 0.0, TAU, 26, tint, 2.0)
		InkEffect.STAMP:
			draw_polyline(PackedVector2Array([center + Vector2(0, -radius),
				center + Vector2(radius, 0), center + Vector2(0, radius),
				center + Vector2(-radius, 0), center + Vector2(0, -radius)]), tint, 2.0)


func _draw_facing_marker(fighter: Fighter, center: Vector2) -> void:
	var marker := (center + fighter.facing * 16.0).round()
	var side := fighter.facing.orthogonal()
	var arrow := PackedVector2Array([
		(marker + fighter.facing * 4.0).round(),
		(marker - fighter.facing * 2.0 + side * 3.0).round(),
		(marker - fighter.facing * 2.0 - side * 3.0).round(),
	])
	draw_colored_polygon(arrow, fighter.color)

func _draw_effects(fighter: Fighter) -> void:
	var center := fighter.position.round()
	if fighter.slash_time > 0.0:
		_draw_effect(fighter.slash_sheet, fighter.slash_time / SLASH_SECONDS, Vector2(136, 104),
			Vector2(43, 62), center, fighter.facing.angle(), 0.88)
	if fighter.spark_time > 0.0:
		_draw_effect(HIT_SPARK, fighter.spark_time / SPARK_SECONDS, Vector2(136, 80),
			Vector2(43, 47), center + Vector2(0, -9), fighter.spark_direction.angle(), 0.62)


func _draw_effect(sheet: Texture2D, fraction_left: float, frame_size: Vector2, pivot: Vector2,
		center: Vector2, angle: float, scale_factor: float) -> void:
	var frame := mini(floori((1.0 - fraction_left) * 8.0), 7)
	var column := frame % 4
	var row := 0 if frame < 4 else 1
	var source := Rect2(Vector2(column, row) * frame_size, frame_size)
	draw_set_transform(center, angle, Vector2.ONE * scale_factor)
	draw_texture_rect_region(sheet, Rect2(-pivot, frame_size), source,
		Color(1.0, 1.0, 1.0, minf(fraction_left * 3.0, 1.0)))
	draw_set_transform(Vector2.ZERO)


func _draw_centered(value: String, baseline: float, size: int, tint: Color) -> void:
	duel_hud.draw_string(hud_font, Vector2(0, baseline), value, HORIZONTAL_ALIGNMENT_CENTER, 640, size, tint)
