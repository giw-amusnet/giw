extends SceneTree
## The main menu and the pause menu, played through: the menu over the house (music, the car gone, Play in
## focus, Esc does nothing there), Play fading into the flat with Story reset, then Esc in the flat: the game
## stops (the cutscene's tweens and timers wait), shows Brinport and the date, Resume carries on from where it
## stopped, Graphics steps through Low / Medium / High (both menus), and Exit goes back to the menu, which is always the house in 2026 (one fence, one gate). Prints PASS/FAIL lines and exits with the number of failures (~40 s).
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
	var graphics := root.get_node("Graphics")
	graphics.persist = false  # don't change the player's saved setting
	var quality_before: int = graphics.quality
	check(ProjectSettings.get_setting("application/run/main_scene") == MENU, "the game starts in the main menu")

	# --- the main menu ---
	change_scene_to_file(MENU)
	await wait(2.0)
	var menu := current_scene
	check(menu != null and menu.name == "MainMenu", "main menu loaded")
	var music: AudioStreamPlayer = menu.get_node("Music")
	var score: AudioStreamPlayer = root.get_node("GameplayMusic")
	check(music.playing, "menu music plays")
	check((music.stream as AudioStreamWAV).loop_mode == AudioStreamWAV.LOOP_FORWARD, "menu music loops")
	check(music.stream.resource_path == "res://assets/audio/menu_theme/menu_theme.wav" and not score.playing,
		"the title has its own music")
	check(menu.get_node("Wind").playing and not menu.get_node("House/Exterior/Now/Wind").playing,
		"one wind loop plays under the title music")
	check(not menu.get_node("House/Exterior/Now/Car").visible, "Daniel's car isn't at the house yet")
	check(menu.find_children("Gate", "", true, false).filter(func(g: Node) -> bool: return g.is_visible_in_tree()).size() == 1, "one gate in sight (the dark house hides the old fence)")
	check(menu.get_node_or_null("House/Exterior/Fence/Gate") != null, "the fence and its gate are there in 2026")
	check(menu.get_node("House/WorldEnvironment").environment == menu.menu_environment, "night over the house")
	check(menu.get_node("UI/Menu/Title").text == "GIW", "title from the project name")
	var play: Button = menu.get_node("UI/Menu/Buttons/Play")
	check(play.has_focus(), "Play has focus (Enter starts)")
	var gfx: Button = menu.get_node("UI/Menu/Buttons/Graphics")
	check(gfx.text == "Graphics: " + ["Low", "Medium", "High"][graphics.quality], "the Graphics button says the quality")
	graphics.quality = 2
	gfx.pressed.emit()
	check(graphics.quality == 0 and gfx.text == "Graphics: Low", "Graphics steps High -> Low (wrapping round)")
	await wait(0.2)
	var night: Environment = menu.menu_environment
	check(not night.volumetric_fog_enabled and not night.ssao_enabled and night.fog_enabled, "Low: no volumetric fog or SSAO, plain fog instead")
	check(root.scaling_3d_scale < 1.0, "Low: the 3D view is rendered smaller and scaled up")
	gfx.pressed.emit()
	await wait(0.2)
	check(graphics.quality == 1 and night.volumetric_fog_enabled and night.ssao_enabled and not night.fog_enabled, "Medium: the effects are back as made")
	check(root.scaling_3d_scale == 1.0, "Medium: full resolution")
	var sun_reach := []
	for l: DirectionalLight3D in menu.find_children("*", "DirectionalLight3D", true, false):
		sun_reach.append(l.directional_shadow_max_distance)
	check(sun_reach.all(func(d: float) -> bool: return d <= 30.0), "Medium: the sun's shadows reach 30 m at most")
	gfx.pressed.emit()
	await wait(0.2)
	check(graphics.quality == 2 and gfx.text == "Graphics: High", "then High")
	graphics.quality = quality_before
	gfx.text = graphics.label()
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
	check(score.playing and score.stream.resource_path == "res://assets/audio/theme_music/05-Between-the-Rings.wav",
		"Between the Rings starts in the flat")
	score.seek(score.stream.get_length() - 0.25)
	check(not story.grandma_saved and not story.visited_past and not story.door_unlocked, "a new game starts with Story reset")

	# --- pause in the flat, during the opening cutscene ---
	var flat := current_scene
	var player: Node3D = flat.get_node("Player")
	var fade: ColorRect = flat.get_node("HUD/Fade")
	var yaw0 := player.rotation.y
	await wait(3.0)
	check(score.playing and score.get_playback_position() < 5.0, "the gameplay track wraps past its end")
	await esc()
	check(paused, "Esc pauses the game")
	check(score.stream_paused, "the score pauses with the scene")
	check(pause.visible and pause.is_open, "the pause menu shows")
	check(pause.get_node("Card/Text/Place").text == "Brinport", "it says where: Brinport")
	check(pause.get_node("Card/Text/Date").text == "24 November 2026", "and when: 24 November 2026")
	check(not pause.get_node("Card/Text/Note").visible, "no note under the date in the present")
	check((pause.get_node("Card/Buttons/Resume") as Button).has_focus(), "Resume has focus")
	check((pause.get_node("Card/Buttons/Graphics") as Button).text == graphics.label(), "the pause menu has the Graphics button too")
	var a0 := fade.color.a
	await wait(4.0)
	check(is_equal_approx(fade.color.a, a0), "the fade-in stops while paused")
	check(is_equal_approx(player.rotation.y, yaw0), "the cutscene doesn't move on while paused")
	await esc()
	check(not paused, "Esc again resumes")
	check(score.playing and not score.stream_paused, "the score resumes with the scene")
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
	await wait(1.0)  # Era removes the past dressing at the end of the scene-change frame.
	check(root.get_node("Era").current == 0 and is_instance_valid(current_scene.get_node_or_null("House/Exterior/Now")), "the menu is in 2026 after leaving the past")
	var then_dressing := current_scene.get_node_or_null("House/Exterior/Then")
	check(then_dressing == null or then_dressing.is_queued_for_deletion(), "no 2001 dressing in the menu (gone, or going at the end of this frame)")
	await wait(1.0)
	check(current_scene.get_node("Music").playing, "the menu music plays again")
	check(not score.playing, "the gameplay score stops on returning to the title")

	print("DONE fails=%d" % fails)
	quit(fails)
