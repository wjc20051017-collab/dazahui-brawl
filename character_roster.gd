extends RefCounted

const LN := &"ln"
const LX := &"lx"
const JIANG := &"jiang"
const WKING := &"wking"
const SONG := &"song"
const WANG := &"wang"
const CHEN := &"chen"
const HU := &"hu"
const CAO := &"cao"
const DORM := &"jiang_dorm"
const FANTASY := &"chenshao_fantasy"
const LIUJING := &"liujing"
const REAPER := &"wang_fantasy"
const WILLOW := &"willow_heart"
const WU := &"wu_xianxian"
const RX := &"rx_8"
const ATIEN := &"atien"
const DormLeader := preload("res://dorm_leader.gd")
const ReaperPower := preload("res://reaper_power.gd")
const WillowPower := preload("res://willow_power.gd")
const WuPower := preload("res://wu_power.gd")
const RxPower := preload("res://rx_power.gd")
const Workshop := preload("res://workshop/catalog.gd")

const CHARACTERS := [
	{
		"id": LN,
		"name": "LN",
		"body": preload("res://art/ln-sprites.png"),
		"portrait": preload("res://art/ln-portrait.png"),
		"accent": Color("#d88696"),
		"frame_size": Vector2(32, 40),
		"directional": true,
		"max_health": 94,
	},
	{
		"id": LX,
		"name": "LX",
		"body": preload("res://art/lx-sprites.png"),
		"portrait": preload("res://art/lx-portrait.png"),
		"accent": Color("#efc684"),
		"frame_size": Vector2(32, 40),
		"directional": true,
		"max_health": 100,
	},
	{
		"id": JIANG,
		"name": "寝室长",
		"body": preload("res://art/jiang-casual-sprites.png"),
		"portrait": preload("res://art/jiang-casual-portrait.png"),
		"armor_body": preload("res://art/jiang-armor-sprites.png"),
		"armor_portrait": preload("res://art/jiang-armor-portrait.png"),
		"accent": Color("#dfc4a1"),
		"frame_size": Vector2(32, 40),
		"directional": true,
		"max_health": 110,
	},
	{
		"id": WKING,
		"name": "WKING",
		"body": preload("res://art/wking-sprites.png"),
		"portrait": preload("res://art/wking-portrait.png"),
		"throne_portrait": preload("res://art/wking-throne.png"),
		"accent": Color("#cd536c"),
		"frame_size": Vector2(32, 40),
		"directional": true,
		"max_health": 100,
		"balance_exempt": true,
	},
	{
		"id": SONG,
		"name": "牢宋",
		"body": preload("res://art/song-sprites.png"),
		"portrait": preload("res://art/song-portrait.png"),
		"boast_portrait": preload("res://art/song-boast-portrait.png"),
		"accent": Color("#b8c3ce"),
		"frame_size": Vector2(32, 40),
		"directional": true,
		"max_health": 105,
	},
	{
		"id": WANG,
		"name": "汪浣熊",
		"body": preload("res://art/wang-sprites.png"),
		"portrait": preload("res://art/wang-portrait.png"),
		"accent": Color("#91d0db"),
		"frame_size": Vector2(32, 40),
		"directional": true,
		"max_health": 95,
	},
	{
		"id": CHEN,
		"name": "CX",
		"body": preload("res://art/chen-sprites.png"),
		"portrait": preload("res://art/chen-portrait.png"),
		"hood_body": preload("res://art/chen-hood-sprites.png"),
		"hood_portrait": preload("res://art/chen-hood-portrait.png"),
		"accent": Color("#80d8a3"),
		"frame_size": Vector2(32, 40),
		"directional": true,
		"max_health": 92,
	},
	{
		"id": HU,
		"name": "胡涛",
		"body": preload("res://art/hu-sprites.png"),
		"portrait": preload("res://art/hu-portrait.png"),
		"accent": Color("#99d9d0"),
		"frame_size": Vector2(32, 40),
		"directional": true,
		"max_health": 100,
	},
	{
		"id": CAO,
		"name": "CJH",
		"body": preload("res://art/cao-sprites.png"),
		"portrait": preload("res://art/cao-front-portrait.png"),
		"side_portrait": preload("res://art/cao-side-portrait.png"),
		"accent": Color("#e8809e"),
		"frame_size": Vector2(32, 40),
		"directional": true,
		"max_health": 100,
	},
	{
		"id": DORM,
		"name": "寝室长〔双剑〕",
		"short_name": "双剑",
		"body": preload("res://art/jiang-dorm-sprites.png"),
		"dual_body": preload("res://art/jiang-dorm-sprites.png"),
		"portrait": preload("res://art/jiang-dorm-portrait.png"),
		"accent": Color("#f2cd9f"),
		"frame_size": Vector2(32, 40),
		"directional": true,
		"max_health": DormLeader.BASE_HEALTH,
	},
	{
		"id": FANTASY,
		"name": "臣少〔异世界幻想〕",
		"short_name": "臣少",
		"body": preload("res://art/fantasy-sprites.png"),
		"portrait": preload("res://art/fantasy-throne.png"),
		"battle_portrait": preload("res://art/fantasy-battle.png"),
		"accent": Color("#ef687c"),
		"frame_size": Vector2(32, 40),
		"directional": true,
		"max_health": 100,
	},
	{
		"id": LIUJING,
		"name": "柳惊",
		"body": preload("res://art/liujing-chibi-v2.png"),
		"portrait": preload("res://art/liujing-portrait.png"),
		"companion_portrait": preload("res://art/liujing-companion-portrait.png"),
		"accent": Color("#72cdff"),
		"frame_size": Vector2(32, 40),
		"directional": true,
		"max_health": 100,
	},
	{
		"id": REAPER,
		"name": "汪浣熊〔异世界幻想〕",
		"short_name": "熊·异界",
		"body": preload("res://art/wang-sprites.png"),
		"portrait": preload("res://art/wang-fantasy-with-sword.png"),
		"accent": Color("#b6a3c1"),
		"frame_size": Vector2(32, 40),
		"directional": true,
		"max_health": ReaperPower.HEALTH,
	},
	{
		"id": WILLOW,
		"name": "柳叶惊心剑",
		"short_name": "惊心剑",
		"body": preload("res://art/willow-chibi.png"),
		"portrait": preload("res://art/willow-portrait.png"),
		"sword_detail": preload("res://art/willow-jade-blade-detail.png"),
		"tree_detail": preload("res://art/willow-tree.png"),
		"accent": Color("#99e7c2"),
		"frame_size": Vector2(32, 40),
		"directional": true,
		"max_health": WillowPower.HEALTH,
	},
	{
		"id": WU,
		"name": "吴贤贤",
		"body": preload("res://art/wu-chibi.png"),
		"portrait": preload("res://art/wu-portrait.png"),
		"accent": Color("#ffc3d9"),
		"frame_size": Vector2(32, 40),
		"directional": true,
		"max_health": WuPower.HEALTH,
	},
	{
		"id": RX,
		"name": "RX-8",
		"body": preload("res://art/rx-chibi.png"),
		"portrait": preload("res://art/rx-portrait.png"),
		"armor_body": preload("res://art/rx-armor-chibi.png"),
		"armor_portrait": preload("res://art/rx-armor-portrait.png"),
		"accent": Color("#ff6c75"),
		"frame_size": Vector2(32, 40),
		"directional": true,
		"max_health": RxPower.HEALTH,
	},
	{
		"id": ATIEN,
		"name": "阿添",
		"body": preload("res://art/atien-chibi.png"),
		"portrait": preload("res://art/atien-portrait.png"),
		"accent": Color("#b9e6ac"),
		"frame_size": Vector2(32, 40),
		"directional": true,
		"max_health": 100,
	},
]


static func playable(include_workshop := true) -> Array:
	return CHARACTERS + Workshop.ENTRIES if include_workshop else CHARACTERS


static func entry(character_id: StringName) -> Dictionary:
	for character in playable():
		if character.id == character_id:
			return character
	return CHARACTERS[0]


static func icon(character: Dictionary) -> AtlasTexture:
	var texture := AtlasTexture.new()
	texture.atlas = character.body
	texture.region = icon_region(character)
	return texture


static func icon_region(character: Dictionary) -> Rect2:
	var frame_size: Vector2 = character.get("frame_size", Vector2(16, 28))
	var row := 2 if character.get("directional", false) else 0
	return Rect2(Vector2(0, row * frame_size.y), frame_size)
