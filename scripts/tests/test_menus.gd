extends SceneTree
## The main menu and the pause menu, played through: the menu over the house (music, the car gone, Play in
## focus, Esc does nothing there), Play fading into the flat with Story reset, then Esc in the flat: the game
## stops (the cutscene's tweens and timers wait), shows Brinport and the date, Resume carries on from where it
## stopped, and Exit goes back to the menu, which is always the house in 2026 (one fence, one gate). Prints PASS/FAIL lines and exits with the number of failures (~40 s).
## Run: godot --headless --path . -s res://scripts/tests/test_menus.gd

const MENU := "res://scenes/main_menu.tscn"
const FLAT := "res://scenes/apartment.tscn"

var fails := 0


func check(cond: bool, what: String) -> void:
	print(("PASS  " if cond else "FAIL  ") + what)
	if not cond:
		fails += 1


## Real seconds, also while the game is paused.
func wait(seconds: float) -> void:
	await create_timer(seconds, true).timeout


func esc() -> void:
	var e := InputEventAction.new()
	e.action = &"ui_cancel"
	e.pressed = true
	Input.parse_input_event(e)
	await process_frame
	await process_frame
	var r := InputEventAction.new()
	r.action = &"ui_cancel"
	r.pressed = false
	Input.parse_input_event(r)
	await process_frame


func arrive(path: String, limit: float) -> bool:
	var left := limit
	while left > 0.0 and (root.get_node("Transition").busy or current_scene == null or current_scene.scene_file_path != path):
		await wait(0.1)
		left -= 0.1
	return current_scene != null and current_scene.scene_file_path == path and not root.get_node("Transition").busy


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var pause: CanvasLayer = root.get_node("Pause")
	check(ProjectSettings.get_setting("application/run/main_scene") == MENU, "the game starts in the main menu")

	# --- the main menu ---
	change_scene_to_file(MENU)
	await wait(2.0)
	var menu := current_scene
	check(menu != null and menu.name == "MainMenu", "main menu loaded")
	var music: AudioStreamPlayer = menu.get_node("Music")
	check(music.playing, "menu music plays")
	check((music.stream as AudioStreamWAV).loop_mode == AudioStreamWAV.LOOP_FORWARD, "menu music loops")
	check(menu.get_node("Wind").playing, "wind plays under it")
	check(not menu.get_node("House/Exterior/Now/Car").visible, "Daniel's car isn't at the house yet")
	check(menu.find_children("Gate", "", true, false).size() == 1, "one gate")
	check(menu.get_node_or_null("House/Exterior/Fence/Gate") != null, "the fence and its gate are there in 2026")
	check(menu.get_node("House/WorldEnvironment").environment == menu.menu_environment, "night over the house")
	check(menu.get_node("UI/Menu/Title").text == "GIW", "title from the project name")
	var play: Button = menu.get_node("UI/Menu/Buttons/Play")
	check(play.has_focus(), "Play has focus (Enter starts)")
	var cam: Camera3D = menu.get_node("Camera")
	var p0 := cam.global_position
	await wait(1.0)
	check(cam.global_position.distance_to(p0) > 0.005, "the camera drifts")
	await esc()
	check(not paused and not pause.visible, "Esc does nothing in the menu")

	# --- Play: fade to black, then the flat ---
	var story := root.get_node("Story")
	story.grandma_saved = true
	story.visited_past = true
	story.door_unlocked = true
	var black: ColorRect = menu.get_node("UI/Black")
	play.pressed.emit()
	await wait(1.5)
	check(black.color.a > 0.15 and black.color.a < 0.95, "Play fades to black gradually (%.2f after 1.5 s)" % black.color.a)
	check(play.disabled, "the menu can't be used again while it fades")
	check(await arrive(FLAT, 15.0), "Play arrives in the flat")
	check(not story.grandma_saved and not story.visited_past and not story.door_unlocked, "a new game starts with Story reset")

	# --- pause in the flat, during the opening cutscene ---
	var flat := current_scene
	var player: Node3D = flat.get_node("Player")
	var fade: ColorRect = flat.get_node("HUD/Fade")
	var yaw0 := player.rotation.y
	await wait(3.0)
	await esc()
	check(paused, "Esc pauses the game")
	check(pause.visible and pause.is_open, "the pause menu shows")
	check(pause.get_node("Card/Text/Place").text == "Brinport", "it says where: Brinport")
	check(pause.get_node("Card/Text/Date").text == "24 November 2026", "and when: 24 November 2026")
	check(not pause.get_node("Card/Text/Note").visible, "no note under the date in the present")
	check((pause.get_node("Card/Buttons/Resume") as Button).has_focus(), "Resume has focus")
	var a0 := fade.color.a
	await wait(4.0)
	check(is_equal_approx(fade.color.a, a0), "the fade-in stops while paused")
	check(is_equal_approx(player.rotation.y, yaw0), "the cutscene doesn't move on while paused")
	await esc()
	check(not paused, "Esc again resumes")
	await wait(0.5)
	check(not pause.visible, "the pause menu has gone")
	await wait(0.5)
	check(is_equal_approx(player.rotation.y, yaw0), "the cutscene's waits didn't run during the pause (he hasn't turned yet)")
	await wait(4.6)
	check(not is_equal_approx(player.rotation.y, yaw0), "the cutscene carries on after it (he turns round)")

	# --- Resume button, then Exit ---
	await esc()
	check(paused, "paused again")
	(pause.get_node("Card/Buttons/Resume") as Button).pressed.emit()
	await wait(0.4)
	check(not paused and not pause.visible, "Resume carries on")
	await esc()
	root.get_node("Era").current = 1  # as if leaving from the past (2001)
	(pause.get_node("Card/Buttons/Exit") as Button).pressed.emit()
	await wait(0.3)
	check(paused, "the game stays paused while Exit fades out")
	check(await arrive(MENU, 15.0), "Exit goes back to the main menu")
	check(not paused and Engine.time_scale == 1.0, "not paused and normal speed in the menu")
	check(not pause.visible, "the pause menu is hidden in the menu")
	check(root.get_node("Era").current == 0 and is_instance_valid(current_scene.get_node_or_null("House/Exterior/Now")), "the menu is in 2026 after leaving the past")
	check(current_scene.get_node_or_null("House/Exterior/Then") == null, "no 2001 dressing in the menu")
	await wait(1.0)
	check(current_scene.get_node("Music").playing, "the menu music plays again")

	print("DONE fails=%d" % fails)
	quit(fails)
