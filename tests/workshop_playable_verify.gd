extends SceneTree

const Battle := preload("res://main.gd")
const Roster := preload("res://character_roster.gd")
const Guide := preload("res://character_guide.gd")
const SAMPLE := &"workshop_wind_demo"
const STEP := 1.0 / 60.0
var game: Battle
var hero: Battle.Fighter
var dummy: Battle.Fighter
var failures := 0
var passes := 0


func _initialize() -> void:
	create_timer(24.0).timeout.connect(func(): quit(9))
	_run.call_deferred()


func _run() -> void:
	change_scene_to_file("res://title_screen.tscn")
	await scene_changed
	current_scene.get_node("Training").pressed.emit()
	await scene_changed
	var picker := current_scene
	var card := picker.get_node("CardList/Cards/workshop_wind_demo") as Button
	_check(card != null and Guide.skills(SAMPLE).size() == 4 and Roster.playable().size() == Roster.playable(false).size() + 1,
		"generated role appears in local selection and has all four configurable moves")
	card.pressed.emit()
	await _capture("workshop-select")
	picker.get_node("Confirm").pressed.emit()
	await scene_changed
	game = current_scene as Battle
	game.set_physics_process(false)
	_setup()
	_check(hero.character_id == SAMPLE and hero.workshop != null and hero.max_health == 100
		and hero.body_sheet.get_size() == Vector2(288, 320),
		"training scene instantiates the imported fighter with eight directions")
	await _press(&"p1_attack")
	_check(game.workshop_combat.shots.size() == 1 and game.workshop_combat.shots[0].target == dummy,
		"J selects a target and casts a homing projectile")
	dummy.position += Vector2(6, 31)
	await _capture("workshop-battle")
	_frames(41)
	_check(dummy.health == dummy.max_health - 6, "homing follows a displaced target and deals six damage")

	_setup()
	var wall = game.cover.items.filter(func(item): return not item.breakable)[0]
	hero.position = wall.rect.get_center() - Vector2(wall.rect.size.x * 0.5 + 36, 0)
	dummy.position = wall.rect.get_center() + Vector2(wall.rect.size.x * 0.5 + 36, 0)
	await _press(&"p1_attack")
	_frames(50)
	_check(dummy.health == dummy.max_health and game.workshop_combat.shots.is_empty(), "cover blocks the workshop projectile")

	_setup()
	dummy.position = hero.position + Vector2(68, 0)
	var start := hero.position
	await _press(&"p1_skill_1")
	_check(hero.position.x > start.x + 25 and dummy.health == dummy.max_health - 12,
		"U moves the actual fighter and hits the dummy once")
	await _press(&"p1_skill_1")
	_check(dummy.health == dummy.max_health - 12 and hero.workshop.cooldowns[1] > 5.5, "cooldown blocks a repeated dash")

	_setup()
	hero.health = 49
	await _press(&"p1_skill_2")
	game._apply_damage(hero, 10, dummy)
	_check(hero.health == 57 and hero.workshop.shield == 2, "I heals and the shield really absorbs damage")
	_frames(181)
	game._apply_damage(hero, 3, dummy)
	_check(hero.health == 54 and hero.workshop.shield == 0, "expired shield no longer absorbs damage")

	_setup()
	dummy.position = hero.position + Vector2(70, 0)
	await _press(&"p1_skill_3")
	_check(dummy.health == dummy.max_health and not hero.workshop.pending.is_empty(), "O displays a delayed burst before dealing damage")
	await _capture("workshop-telegraph")
	_frames(27)
	_check(dummy.health == dummy.max_health - 20 and is_equal_approx(game._movement_scale(dummy), 0.7),
		"burst deals the configured damage and slows the dummy by thirty percent")
	_frames(128)
	_check(is_equal_approx(game._movement_scale(dummy), 1.0), "slow clears on expiry")
	_setup()
	_check(hero.workshop.cooldowns[3] == 0.0 and game.workshop_combat.shots.is_empty()
		and dummy.workshop_slow_left == 0.0, "round reset clears workshop state")
	hero = null
	dummy = null
	await _check_other_modes()
	print("Workshop checks passed: ", passes)
	quit(1 if failures > 0 else 0)


func _check_other_modes() -> void:
	change_scene_to_file("res://title_screen.tscn")
	await scene_changed
	current_scene.get_node("VersusAI").pressed.emit()
	await scene_changed
	current_scene.get_node("CardList/Cards/workshop_wind_demo").pressed.emit()
	current_scene.get_node("Confirm").pressed.emit()
	await scene_changed
	game = current_scene as Battle
	_check(game.versus_cpu and game.p1.character_id == SAMPLE and game.p2.character_id != SAMPLE,
		"generated fighter can enter the existing random CPU mode")

	change_scene_to_file("res://title_screen.tscn")
	await scene_changed
	current_scene.get_node("Local").pressed.emit()
	await scene_changed
	current_scene.get_node("Confirm").pressed.emit()
	current_scene.get_node("CardList/Cards/workshop_wind_demo").pressed.emit()
	current_scene.get_node("Confirm").pressed.emit()
	await scene_changed
	game = current_scene as Battle
	game.set_physics_process(false)
	game.cover.items.clear()
	game.p1.position = Vector2(248, 200)
	game.p2.position = Vector2(326, 200)
	game.p2.facing = Vector2.LEFT
	await _press(&"p2_attack")
	_check(game.p2.character_id == SAMPLE and game.workshop_combat.shots.size() == 1
		and game.workshop_combat.shots[0].source == game.p2, "local orange side uses the same generated kit through keypad input")


func _setup() -> void:
	game._start_round()
	hero = game.p1
	dummy = game.p2
	hero.position = Vector2(212, 196)
	dummy.position = Vector2(350, 196)
	hero.facing = Vector2.RIGHT


func _press(action: StringName) -> void:
	await process_frame
	var event := InputEventAction.new()
	event.action = action
	event.pressed = true
	Input.parse_input_event(event)
	Input.flush_buffered_events()
	await physics_frame
	game._physics_process(STEP)
	Input.action_release(action)
	await physics_frame


func _frames(count: int) -> void:
	for index in range(count):
		game._physics_process(STEP)


func _capture(name: String) -> void:
	if OS.get_cmdline_user_args().is_empty():
		return
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	_check(image.save_png(OS.get_cmdline_user_args()[0].path_join(name + ".png")) == OK, "captured " + name)


func _check(condition: bool, message: String) -> void:
	if condition:
		passes += 1
		print("PASS: ", message)
	else:
		failures += 1
		printerr("FAIL: ", message)
