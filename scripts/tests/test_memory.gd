extends SceneTree
## Senna's memory played through (tableau, packing, the time running out, the key moment), then the 2008 side:
## the door from both sides, the stone, what was left behind. "hit" takes the keys at the door, "miss" lets the
## moment pass. Prints PASS/FAIL lines and exits with the number of failures (~2 minutes, it runs in real time).
## Run: godot --headless --path . -s res://scripts/tests/test_memory.gd -- hit      (or: -- miss)
## Screenshots: leave out --headless and add a folder after hit/miss.

var fails := 0
var shots := ""
var mode := "hit"


func check(cond: bool, what: String) -> void:
	print(("PASS  " if cond else "FAIL  ") + what)
	if not cond:
		fails += 1


func frames(n: int) -> void:
	for i in n:
		await physics_frame


func shot(name: String) -> void:
	if shots == "":
		return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(shots.path_join(mode + "_" + name + ".png"))


func press() -> void:
	var e := InputEventAction.new()
	e.action = &"interact"
	e.pressed = true
	Input.parse_input_event(e)
	await frames(2)
	var r := InputEventAction.new()
	r.action = &"interact"
	r.pressed = false
	Input.parse_input_event(r)
	await frames(2)


## Waits (real time) until cond is true or the time is up; returns cond.
func until(cond: Callable, seconds: float) -> bool:
	var end := Time.get_ticks_msec() + int(seconds * 1000.0)
	while not cond.call() and Time.get_ticks_msec() < end:
		await process_frame
	return cond.call()


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	mode = args[0] if args.size() > 0 else "hit"
	shots = args[1] if args.size() > 1 else ""
	var era := root.get_node("Era")
	var story := root.get_node("Story")
	story.memory_done = false
	era.current = 1
	change_scene_to_file("res://scenes/memory_1977.tscn")
	await frames(10)
	var mem := current_scene
	var player: CharacterBody3D = mem.get_node("Player")
	var hud := mem.get_node("HUD")
	await create_timer(4.0).timeout
	await shot("1_tableau")
	var started := Time.get_ticks_msec()
	check(await until(func() -> bool: return not player.input_locked, 100.0), "the tableau hands over to packing")
	check(Time.get_ticks_msec() - started > 35000, "Davor's briefing takes its time (%d s)" % ((Time.get_ticks_msec() - started) / 1000))
	await frames(5)
	var objective := hud.get_node("Objective") as RichTextLabel
	var timer := hud.get_node("Timer") as Label
	check(objective.visible and objective.text.contains("Pack Leda"), "objective shown when packing starts")
	check(timer.visible and (timer.text == "1:00" or timer.text == "0:59"), "a minute on the clock (%s)" % timer.text)
	var books: Node3D = mem.get_node("Pickups/Schoolbooks")
	var overlay_on := false
	for g: GeometryInstance3D in books.find_children("*", "GeometryInstance3D", true, false):
		overlay_on = overlay_on or g.material_overlay != null
	check(overlay_on, "pickups glow")
	await create_timer(1.0).timeout
	await shot("2_packing")

	# walk up to the schoolbooks and take them
	player.global_position = Vector3(books.global_position.x + 0.9, 3.0, books.global_position.z + 0.4)
	await frames(6)
	var prompt = hud.get_node("Prompt")
	check(prompt.label == "Take the schoolbooks", "near the books: the prompt offers them (%s)" % prompt.label)
	await create_timer(0.4).timeout
	check(prompt.modulate.a > 0.5, "and it shows")
	await shot("3_near_books")
	await press()
	await frames(3)
	check(not is_instance_valid(books) or books.is_queued_for_deletion(), "the books are gone once taken")
	check(&"schoolbooks" in story.items, "taken items are kept in Story right away (%s)" % [story.items])
	check(objective.text.contains("[s]Leda's schoolbooks"), "struck off the list")
	var app: Node3D = mem.get_node("Pickups/Application")
	player.global_position = Vector3(app.global_position.x - 0.9, 3.0, app.global_position.z)
	await frames(6)
	await press()
	await frames(3)
	check(story.items == [&"schoolbooks", &"application"], "two of three packed (%s)" % [story.items])
	check(not is_instance_valid(app) or app.is_queued_for_deletion(), "the application suitcase is gone once taken")
	var house_case := mem.get_node("House/Upstairs/BoxRoom/vintage_suitcase/vintage_suitcase_02_bottom") as Node3D
	check(not house_case.visible, "and the house has no second copy of it")
	await create_timer(0.5).timeout
	await shot("4_list")

	# the clock runs out upstairs: the departure starts by itself
	mem.get("_packing").time_left = 0.3
	check(await until(func() -> bool: return mem.get("_departing"), 3.0), "time out starts the departure")
	await create_timer(2.0).timeout
	check(not objective.visible, "objective cleared for the cutscene")
	var heard := [false, false]  # Davor, Senna
	check(await until(func() -> bool:
		heard[0] = heard[0] or (mem.get_node("Davor/Steps") as AudioStreamPlayer3D).playing
		heard[1] = heard[1] or (mem.get_node("Player/Steps") as AudioStreamPlayer3D).playing
		return mem.get("_key_open"), 70.0), "reaches the key moment at the front door")
	check(heard[0] and heard[1], "footsteps in the cutscene (Davor %s, Senna %s)" % heard)
	await create_timer(0.3).timeout
	check(is_equal_approx(Engine.time_scale, 0.35), "the moment slows down")
	var bar1: float = prompt.bar
	await until(func() -> bool: return false, 0.5)
	var bar2: float = prompt.bar
	check(bar1 > 0.0 and bar2 < bar1, "the bar under the prompt runs down (%.2f -> %.2f)" % [bar1, bar2])
	check(prompt.label.begins_with("Take the keys"), "the prompt says what it does")
	await shot("5_keys")
	if mode == "hit":
		await press()
	check(await until(func() -> bool: return not mem.get("_key_open"), 5.0), "the key moment ends")
	await frames(2)
	check(is_equal_approx(Engine.time_scale, 1.0), "normal speed again")
	await create_timer(4.2).timeout
	await shot("6_outcome")
	check(await until(func() -> bool: return current_scene != mem, 40.0), "back to 2008")
	check(story.memory_done and story.door_locked == (mode == "hit"), "the door is %s in 2008" % ("locked" if story.door_locked else "unlocked"))
	await frames(20)
	var main := current_scene
	var ret := main.get_node("Return")
	check(main.get_node_or_null("House/Hallway/vintage_suitcase") == null, "the suitcases Davor took are gone from the hall")
	await frames(2)
	check(main.get_node_or_null("Return/LeftBehind/Blanket") != null, "the blanket she left is still on the sewing table")
	check(main.get_node_or_null("Return/LeftBehind/Schoolbooks") == null and main.get_node_or_null("Return/LeftBehind/Application") == null, "what she took is not")
	check(not (main.get_node("House/Upstairs/BoxRoom/vintage_suitcase/vintage_suitcase_02_bottom") as Node3D).visible, "nor the application suitcase")
	check((main.get_node("HUD/Objective") as RichTextLabel).text == "[b]Get into the house[/b]", "only the main objective (%s)" % (main.get_node("HUD/Objective") as RichTextLabel).text)
	var blanket_look := main.get_node("Return/LeftBehind/Blanket/Look") as Interactable
	check(blanket_look is Thought and blanket_look.enabled, "the blanket has a thought on E")
	var stone := main.get_node_or_null("House/Exterior/Now/LooseStone") as Interactable
	check(stone != null, "the stone lies by the path")
	var own: Interactable = main.get_node("House/Doors/FrontDoor/LeafBody/Interactable")
	check(own.enabled, "the front door's own handle works now")
	var mp: CharacterBody3D = main.get_node("Player")
	var cam: Camera3D = mp.get_node("Camera3D")
	var interactor: Interactor = main.get_node("Player/Camera3D/Interactor")
	var door: Node3D = main.get_node("House/Doors/FrontDoor")
	await create_timer(2.6).timeout
	await shot("7_2008")
	if mode == "hit":
		check(stone.enabled, "locked: the stone can be picked up")
		mp.global_position = Vector3(0.95, -0.1, 10.8)
		mp.rotation.y = 0.0
		cam.rotation.x = -atan2(1.45, 1.2)
		await frames(8)
		check(interactor.target == stone, "the stone is targeted (%s)" % interactor.target)
		await shot("8_stone")
		await press()
		await frames(3)
		check(ret.get("_has_stone"), "picked up the stone")
		ret.call("_on_window")
		await create_timer(2.5).timeout
		check(mp.global_position.distance_to(Vector3(-6.2, 0.05, 2.75)) < 0.5, "climbed in through the side window")
	else:
		check(not stone.enabled, "unlocked: the stone is just a stone")
		mp.global_position = Vector3(0.0, -0.1, 7.3)
		mp.rotation.y = 0.0
		cam.rotation.x = -0.1
		await frames(8)
		check(interactor.target == own or interactor.target == get_first_node_in_group("intro_door"), "the door is targeted from outside (%s)" % interactor.target)
		await press()
		await create_timer(1.3).timeout
		check(door.get("_open") > 0.9, "it opens")
	# from inside the hall
	mp.global_position = Vector3(0.0, 0.0, 4.6)
	mp.rotation.y = PI
	cam.rotation.x = -0.1
	await frames(8)
	var doorway := get_first_node_in_group("intro_door") as Interactable
	check(interactor.target == own or interactor.target == doorway, "from inside, the door is targeted (%s)" % interactor.target)
	if mode == "hit":
		await press()
		await create_timer(0.5).timeout
		check(door.get("_open") < 0.1, "locked from inside too: it only rattles")
	else:
		await press()
		await create_timer(1.3).timeout
		check(door.get("_open") < 0.1, "and shuts from inside")
		await press()
		await create_timer(1.3).timeout
		check(door.get("_open") > 0.9, "and opens again from inside")
	print("DONE fails=%d" % fails)
	quit(fails)
