extends Node2D

const Lan := preload("res://lan_session.gd")
const Maps := preload("res://arena_maps.gd")
const FRAME := Rect2(511, 264, 121, 72)
const BLUE := Color("#6bc8ff")
const ORANGE := Color("#ffae79")
const PALE := Color("#e4edf8")
const BORDER := Color("#425770")
const PANEL := Color("#101a2b", 0.94)

var battle
var hud_font: Font


func _draw() -> void:
	if battle == null or battle.team_players.is_empty():
		return
	var session = battle.team_session
	var local_slot: int = session.slot
	var players: Array = battle.team_players
	draw_rect(Rect2(5, 5, 266, 34), PANEL)
	draw_rect(Rect2(369, 5, 266, 34), PANEL)
	for index in range(players.size()):
		var fighter = players[index]
		var tint := BLUE if index < battle.team_session.team_size else ORANGE
		var x := (10.0 if index < battle.team_session.team_size else 374.0) + (index % int(session.team_size)) * 65.0
		var name: String = battle._team_player_name(fighter)
		if index == local_slot:
			draw_rect(Rect2(x - 2, 7, 64, 30), BORDER, false)
		draw_string(hud_font, Vector2(x, 19), name,
			HORIZONTAL_ALIGNMENT_LEFT, 62.0, 9, tint if fighter.health > 0 else BORDER)
		draw_rect(Rect2(x, 23, 60, 5), BORDER)
		draw_rect(Rect2(x, 23, 60.0 * fighter.health / fighter.max_health, 5), tint)
	_center(Rect2(280, 5, 80, 35), "%03d" % ceili(battle.time_left), 17, 18)
	if battle.cover.map_id >= 0:
		draw_string(hud_font, Vector2(280, 36), Maps.NAMES[battle.cover.map_id],
			HORIZONTAL_ALIGNMENT_CENTER, 80.0, 9, PALE)
	var player = players[local_slot]
	var instruction: String = battle._skill_hint(player, ["U", "I", "O"])
	draw_rect(Rect2(5, 324, 496, 31), PANEL)
	var special := " / K 瞬移 / P 大招 / Y 召唤" if player.wking != null else ""
	if player.fantasy != null:
		special = " / K 瞬移"
	if player.liujing != null:
		special = " / 短按剑气 / 长按飞剑" if player.liujing.flow else " / 长按飞剑"
	if player.willow != null and player.willow.flow:
		special = " / 点飞剑 / 按住护剑 / 再点齐发"
	if player.wu != null:
		special = " / 按住 U 蓄火"
	if player.rx != null:
		special = " / 长按聚能" if player.rx.armored else " / 长按冲刺"
	draw_string(hud_font, Vector2(12, 336), "WASD 移动 / J 普攻%s · %d/%d HP" % [special, player.health, player.max_health],
		HORIZONTAL_ALIGNMENT_LEFT, 470.0, 11, BLUE if local_slot < session.team_size else ORANGE)
	draw_string(hud_font, Vector2(12, 350), instruction, HORIZONTAL_ALIGNMENT_LEFT, 470.0, 11, PALE)
	_draw_minimap(players, local_slot)
	if battle.round_over:
		_center(Rect2(141, 141, 358, 82), battle.outcome, 21, 34)
		draw_string(hud_font, Vector2(141, 203), "全员按 R 重开  %d / %d" % [battle.rematch_ready.count(true), players.size()],
			HORIZONTAL_ALIGNMENT_CENTER, 358.0, 13, PALE)
	elif session.state == Lan.State.LOADING or battle.online_wait_seconds > 0.4:
		var message := "等待全员加载…" if session.state == Lan.State.LOADING else "等待对战输入同步…"
		_center(Rect2(201, 142, 238, 46), message, 15, 29)
	elif player.health == 0:
		_center(Rect2(209, 48, 222, 25), "已出局 · 观战队友", 12, 17)


func _draw_minimap(players: Array, local_slot: int) -> void:
	draw_rect(FRAME, PANEL)
	draw_rect(FRAME, BORDER, false)
	var bounds: Rect2 = battle.cover.bounds
	var scale := FRAME.grow(-3.0).size / bounds.size
	var origin := FRAME.position + Vector2(3, 3)
	for item in battle.cover.items:
		if item.hp > 0:
			draw_rect(Rect2(origin + (item.rect.position - bounds.position) * scale,
				item.rect.size * scale), Color("#9d7955") if item.breakable else BORDER)
	for index in range(players.size()):
		var fighter = players[index]
		if fighter.health == 0 or fighter.liujing_domain != 0:
			continue
		var point: Vector2 = origin + (fighter.position - bounds.position) * scale
		draw_circle(point, 2.0 if index != local_slot else 3.0, BLUE if index < battle.team_session.team_size else ORANGE)
		if index == local_slot:
			draw_arc(point, 4.0, 0.0, TAU, 14, PALE)


func _center(rect: Rect2, message: String, size: int, baseline: float) -> void:
	draw_rect(rect, PANEL)
	draw_rect(rect, BORDER, false)
	draw_string(hud_font, rect.position + Vector2(0, baseline), message,
		HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, size, PALE)
