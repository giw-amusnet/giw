extends SceneTree
## The third visit, played through (Story_Script.md, S11 to S14), with the mouse doing what Danny's hands do: the
## argument heard from the stairs (muffled below, a creak if he hurries), cutting Grandma's cosmos, the jar, tracing
## the note, setting the jar down, hiding from Mom and watching her find it, bed; then the cake: handing her the
## right things (and a wrong one), the eggs, stirring through their talk, the icing and the bit he missed, the cake
## to the table; Dad home, the run and the hug, holding on to both of them, and the size of his piece.
## Also checks every line has its voice clip. Prints PASS/FAIL lines and exits with the number of failures (~2 min).
## Run: godot --headless --path . -s res://scripts/tests/test_past_august.gd

var fails := 0
var main: Node
var gesture: Gesture


func check(cond: bool, what: String) -> void:
	print(("PASS  " if cond else "FAIL  ") + what)
	if not cond:
		fails += 1


func frames(n: int) -> void:
	for i in n:
		await physics_frame


func subtitle() -> String:
	return (current_scene.get_node("HUD/Subtitle") as Label).text


func until(cond: Callable, seconds: float) -> bool:
	var t := 0.0
	while t < seconds:
		if cond.call():
			return true
		await create_timer(0.1).timeout
		t += 0.1
	return cond.call()


## Presses Space (debug: skips the line on screen) until cond holds, for at most `seconds`.
func skip_until(cond: Callable, seconds: float) -> bool:
	var t := 0.0
	while t < seconds and not cond.call():
		var k := InputEventKey.new()
		k.keycode = KEY_SPACE
		k.pressed = true
		root.push_input(k)
		await create_timer(0.1).timeout
		t += 0.1
	return cond.call()


func mouse(counts: Vector2) -> void:
	var e := InputEventMouseMotion.new()
	e.relative = counts
	e.screen_relative = counts
	Input.parse_input_event(e)


## Moves his hand to `uv` of the work area, over a few frames.
func hand_to(uv: Vector2, steps := 6) -> void:
	for i in steps:
		mouse((uv - gesture.hand) / float(steps - i) / gesture.sensitivity / gesture.stretch)
		await frames(2)


func hold(on: bool) -> void:
	if on:
		Input.action_press(&"interact")
	else:
		Input.action_release(&"interact")
	await frames(3)


func tap() -> void:
	await hold(true)
	await hold(false)


## His hand over something on the counter.
func over(item: Node3D) -> void:
	var local: Vector3 = (main.get_node("Kitchen/CounterArea") as Node3D).to_local(item.global_position)
	await hand_to(Vector2(local.x / 0.95 + 0.5, local.z / 0.5 + 0.5))
	await frames(4)


## A flick of the hand with E held, whose fastest moment is `peak` work-area widths a second. (The speed is set
## rather than timed: how fast simulated frames go by isn't the game's business.)
func flick(peak: float) -> void:
	await hold(true)
	mouse(Vector2(0, 12))
	await frames(2)
	gesture.peak = peak
	await hold(false)
	await frames(4)


## Presses and releases E as real input events (the full-screen reader listens for those, not for the key's state).
func press() -> void:
	for pressed in [true, false]:
		var e := InputEventAction.new()
		e.action = &"interact"
		e.pressed = pressed
		Input.parse_input_event(e)
		await frames(2)


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var story := root.get_node("Story")
	story.grandma_saved = true
	story.grandpa_saved = true
	root.get_node("Era").current = 1
	change_scene_to_file("res://scenes/past_august_2001.tscn")
	await frames(30)
	main = current_scene
	check(main != null and main.name == "PastAugust2001", "24 August 2001 loads")
	gesture = main.get_node("Gesture")
	var player: CharacterBody3D = main.get_node("Player")
	var stage: VoicedStage = main.get_node("Stage")
	var claire: Node3D = main.get_node("Claire")
	var thomas: Node3D = main.get_node("Thomas")
	var B: Dictionary = main.Beat
	check(claire.scene_file_path == Cast.CLAIRE and thomas.scene_file_path == Cast.THOMAS, "Mom and Dad are the cast's models (as in the portrait)")
	check(not claire.visible and not thomas.visible, "they're behind their door")
	check(main.get_node_or_null("House/Upstairs/BoxRoom/cardboard_box_01") == null and main.get_node_or_null("Upstairs/TheirRoom/Bed") != null, "the box room is their bedroom in 2001")
	var house := main.get_node("House")
	check(house.has_node("Exterior/Yard/Terrain/Collision") and house.has_node("Exterior/Yard/Fence/Gate"), "August uses the authored terrain and fence")
	check(main.restorations == 3 and house.has_node("Exterior/Shell/Porch/PorchRail")
		and not house.has_node("RestoredInterior"), "the parents' visit begins at Grandpa's exterior stage")
	var garden := house.get_node("RestoredGarden")
	check(house.get_node("WorldEnvironment").environment == garden.garden_environment
		and garden.get_node("EveningSun").is_visible_in_tree(), "the August memory uses the stage's sky and sunlight")
	check(house.has_node("Garden/FrontGarden") and main.find_children("PottingBench", "", true, false).size() == 1, "the scissors and jar share Grandma's planted garden")
	var table: Node3D = house.get_node("Garden/SideTable")
	var jar_at_start: Vector3 = main.get_node("Garden/Jar").global_position
	var tabletop_offset := table.to_local(jar_at_start)
	check(Vector2(tabletop_offset.x, tabletop_offset.z).length() < 0.3 and tabletop_offset.y > 0.4, "the flower jar is on the garden side table")
	var silent: Array[String] = []
	for group: Array in main.SPOKEN:
		for text: String in group:
			if text != "" and not stage.has_voice(text):
				silent.append(text)
	for ask: Array in main.ASKS:
		for text: String in ask[1]:
			if not stage.has_voice(text):
				silent.append(text)
	for thought: Array in main.HOLDING:
		if not stage.has_voice(thought[1]):
			silent.append(thought[1])
	check(silent.is_empty(), "every line of S11 to S14 has its voice clip %s" % [silent])

	# S11: the argument
	check(await until(func() -> bool: return main._arguing, 8.0), "their voices start, with no press")
	await frames(10)
	var muffle := AudioServer.get_bus_effect(AudioServer.get_bus_index(&"Muffled"), 0) as AudioEffectLowPassFilter
	check(stage.bus == &"Muffled" and muffle.cutoff_hz < 1500.0 and stage.voice.volume_db < -8.0, "muffled from downstairs")
	player.global_position = Vector3(0.6, 3.0, -1.5)
	await frames(10)
	check(muffle.cutoff_hz > 8000.0 and stage.voice.volume_db > -3.0, "clear from the landing")
	player.global_position = Vector3(-0.9, 0.05, 2.5)
	(player.get_node("CameraPivot") as Node3D).rotation = Vector3.ZERO
	await frames(5)
	Input.action_press(&"move_forward")  # straight up the stairs without a pause
	check(await until(func() -> bool: return stage.hush, 6.0), "hurrying up the stairs: a tread creaks and the voices stop")
	check(main.get_node("Sounds/Creak").playing, "the creak")
	Input.action_release(&"move_forward")
	check(await until(func() -> bool: return not stage.hush and main._lower > 0.0, 5.0), "then they carry on, lower")
	check(await skip_until(func() -> bool: return main.beat == B.FLOWER, 40.0), "the argument ends; something for Mom")
	check(stage.bus == &"Master", "his own thoughts aren't muffled")
	main.get_node("Upstairs/Listen").press()
	await frames(5)
	check(subtitle() == main.LISTEN, "their door: he can only listen")

	# the flower
	main.get_node("Eleanor/Talk").press()
	check(await skip_until(func() -> bool: return gesture.active, 30.0), "Grandma holds out a stem; her scissors on it")
	var flower: Node3D = main.get_node("Garden/Flower")
	check(flower.visible and main.get_node("Garden/Scissors").visible, "the flower and the scissors")
	await hold(true)
	await frames(10)
	check(main.beat == B.CUT, "holding E alone doesn't cut")
	for i in 8:
		mouse(Vector2(0, 30))
		await frames(2)
	check(await until(func() -> bool: return main.beat == B.JAR, 4.0), "hold and pull: the stem is cut")
	await hold(false)
	var jar: Node3D = main.get_node("Garden/Jar")
	main.get_node("Garden/Jar/Take").press()
	await frames(10)
	check(main.beat == B.NOTE and flower.get_parent() == jar, "the flower in the jar, and he carries it")
	check(jar.global_position.distance_to(player.global_position) < 1.3, "in front of him")
	jar.spilled.emit()
	await frames(3)
	check(main.get_node("Sounds/Slosh").playing and main._upright_said, "carried too fast: it slops, and Grandma says to keep it upright")
	await skip_until(func() -> bool: return subtitle() == main.FIRST_POT[2], 20.0)

	# S12: the note
	Engine.time_scale = 2.0
	main.get_node("Upstairs/Desk/Write").press()
	check(await skip_until(func() -> bool: return gesture.active and main.beat == B.WRITING, 30.0), "at his desk: the pencil")
	var ink: PaintSurface = main.get_node("Upstairs/Note/Ink")
	await hand_to(Vector2(0.5, 0.05))
	await frames(10)
	check(main.beat == B.WRITING and ink.coverage() == 0.0, "moving the pencil without E writes nothing")
	for band: Rect2 in main.NOTE_LINES:  # over each faint line, a little shakily
		await hand_to(Vector2(band.position.x, band.get_center().y))
		await hold(true)
		for i in 10:
			await hand_to(Vector2(lerpf(band.position.x, band.end.x, (i + 1) / 10.0), band.get_center().y + (0.03 if i % 2 == 0 else -0.03)), 2)
		await hold(false)
	check(ink.coverage() > 0.0 and ink.columns(main.NOTE_LINES[2]) >= main.TRACED, "his own line over the words")
	var note: Node3D = main.get_node("Upstairs/Note")
	check(await skip_until(func() -> bool: return main.beat == B.CARRY, 30.0), "the note is written; he takes it with the flower")
	check(note.get_parent() == jar, "one thing to carry")

	main.get_node("Upstairs/NightstandArea/Leave").press()
	check(await skip_until(func() -> bool: return gesture.active and main.beat == B.PLACING, 30.0), "at her nightstand: where shall it go")
	await hand_to(Vector2(0.2, 0.8))
	await frames(6)
	var chosen := jar.global_position
	await tap()
	check(await until(func() -> bool: return not gesture.active, 3.0), "E sets it down")
	check(Vector2(jar.global_position.x - chosen.x, jar.global_position.z - chosen.z).length() < 0.02, "where he chose")
	check(note.global_position.distance_to(jar.global_position) < 0.2 and note.global_basis.y.dot(Vector3.UP) < 0.5, "the note leans against it")
	check(await skip_until(func() -> bool: return main.beat == B.HIDE, 30.0), "her footsteps: time to be out of the room")
	check(claire.visible, "Mom is on her way up")
	var top: Vector3 = main.get_node("Marks/StairTop").global_position
	check(await until(func() -> bool: return claire.global_position.distance_to(top) < 0.1, 30.0), "she comes to the top of the stairs")
	await create_timer(2.0).timeout
	check(claire.global_position.distance_to(top) < 0.1 and main.beat == B.HIDE, "and waits there while he is still in sight")
	player.global_position = Vector3(-3.0, 3.0, 3.0)
	check(await until(func() -> bool: return main.beat == B.PEEK, 3.0), "in his own room: he watches through the gap")
	check(main.get_node("ActivityCamera").current, "from his doorway")
	check(await until(func() -> bool: return subtitle() == main.MRS_WIFE, 60.0), "she finds it: Mrs. Wife.")
	check(await skip_until(func() -> bool: return main.beat == B.BED, 30.0), "then bed")
	main.get_node("Upstairs/Bed/Sleep").press()
	check(await until(func() -> bool: return main.beat == B.MORNING and not player.input_locked, 30.0), "the next morning")
	check((main.get_node("Calendar/Day") as Label3D).text == "25", "25 August")

	# S13: the cake
	player.global_position = Vector3(3.0, 0.0, 4.6)
	check(await skip_until(func() -> bool: return main.beat == B.ASK, 30.0), "no shouting; Morning, sleepyhead")
	main.get_node("Claire/Talk").press()
	check(await skip_until(func() -> bool: return main.beat == B.WASH, 30.0), "a cake: wash your hands")
	check(note.get_parent() == claire, "the note is in her apron pocket")
	main.get_node("Kitchen/Wash").press()
	check(await skip_until(func() -> bool: return main.beat == B.TRAY, 30.0), "the tray's beside the cupboard")
	main.get_node("Kitchen/Tray/Bring").press()
	check(await until(func() -> bool: return main.beat == B.HAND and gesture.active, 30.0), "the tray on the counter; his hand over it")
	var things: Node3D = main.get_node("Kitchen/Tray/Things")
	var batter: Node3D = main.get_node("Kitchen/Bowl/Batter")
	var salt_home: Vector3 = (things.get_node("Salt") as Node3D).position
	await over(things.get_node("Salt"))
	check(main._hover == things.get_node("Salt"), "his hand finds the jar it is over")
	await tap()
	await create_timer(2.5).timeout
	check(not batter.visible and (things.get_node("Salt") as Node3D).position.distance_to(salt_home) < 0.01, "the wrong jar: she just puts it back")
	await over(things.get_node("Flour"))
	await tap()
	check(await until(func() -> bool: return batter.visible, 8.0), "the flour goes in")
	await over(things.get_node("Sugar"))
	await tap()
	await create_timer(4.0).timeout
	var egg1: Node3D = things.get_node("Egg1")
	var egg2: Node3D = things.get_node("Egg2")
	await over(egg1)
	await tap()
	await frames(10)
	await flick(main.CRACK * 0.5)
	check(egg1.visible, "a tap on the rim: not yet")
	await flick((main.CRACK + main.HARD) / 2.0)
	check(not egg1.visible and (main.get_node("Kitchen/Bowl/Yolks/Yolk1") as Node3D).visible, "a firmer one: cracked")
	check(not (main.get_node("Kitchen/Bowl/Shell") as Node3D).visible, "cleanly")
	await skip_until(func() -> bool: return not main._chatting, 10.0)
	await over(egg2)
	await tap()
	await frames(10)
	await flick(main.HARD * 1.5)
	check(not egg2.visible and (main.get_node("Kitchen/Bowl/Shell") as Node3D).visible, "too hard: shell in the bowl, and she fishes it out")
	check(await skip_until(func() -> bool: return main.beat == B.STIR, 20.0), "now stir")
	await create_timer(1.5).timeout
	check(not main.STIRRING.has(subtitle()), "nobody speaks until the spoon moves")
	var lumps: Node3D = main.get_node("Kitchen/Bowl/Lumps")
	await hold(true)
	var a := 0.0
	var t := 0.0
	while main.beat == B.STIR and t < 90.0:
		for i in 4:  # round and round
			a += 0.5
			mouse(Vector2(cos(a), sin(a)) * 28.0)
			await frames(1)
		var k := InputEventKey.new()
		k.keycode = KEY_SPACE
		k.pressed = true
		root.push_input(k)
		t += 0.07
	await hold(false)
	check(main.beat == B.ICING and gesture.turns == 0.0, "stirred through their talk: smooth")
	check(not lumps.visible, "no lumps left")
	check(await until(func() -> bool: return gesture.active and (main.get_node("Kitchen/CakeHolder") as Node3D).visible, 20.0), "out of the oven and cool: the icing")
	var holder: Node3D = main.get_node("Kitchen/CakeHolder")
	var icing: PaintSurface = main.get_node("Kitchen/CakeHolder/Cake/Icing")
	await hand_to(Vector2(0.1, 0.12))
	await hold(true)
	var row := 0
	while main.beat == B.ICING and gesture.active and row < 12:  # from the far side down, in rows
		await hand_to(Vector2(0.92 if row % 2 == 0 else 0.08, 0.12 + row * 0.1), 4)
		row += 1
	await hold(false)
	check(icing.coverage() >= main.ICED and icing.coverage() < 0.95, "mostly iced, and she looks")
	check(await until(func() -> bool: return subtitle() == main.MISSED[0], 5.0), "You missed a bit.")
	var missed: Vector3 = icing.to_local(main.get_node("Marks/Missed").global_position)
	check(missed.z > 0.0, "she points at the bare patch he really left (the near side)")
	check(await skip_until(func() -> bool: return main.beat == B.CAKE, 30.0), "That's the design.")
	main.get_node("Kitchen/CakeHolder/Take").press()
	await frames(10)
	check(main.beat == B.TABLE and (main.get_node("Kitchen/CakeHolder") as Node3D).global_position.distance_to(player.global_position) < 1.3, "he carries the cake")
	main.get_node("Kitchen/Table/Set").press()

	# S14: Dad
	check(await skip_until(func() -> bool: return main.beat == B.RUN, 40.0), "later that afternoon: Dad's key, Hello?")
	check(thomas.visible and is_equal_approx(player.third_person_speed, main.RUN_SPEED), "he can run to him")
	player.global_position = thomas.global_position + Vector3(0.3, 0.0, -0.7)
	check(await until(func() -> bool: return main.beat == B.TALK, 3.0), "the hug starts when he gets there, with no press")
	var sk: Skeleton3D = player.find_child("GeneralSkeleton", true, false)
	check(sk.find_children("*", "TwoBoneIK3D", false, false).size() == 2, "his arms round Dad")
	check(await skip_until(func() -> bool: return main.beat == B.HUG, 90.0), "they talk at the table; Can we all sit here?")
	var prompt: Control = main.get_node("HUD/Prompt")
	check(await until(func() -> bool: return prompt.modulate.a > 0.9 and prompt.label == "Hold to hug Mom and Dad", 10.0), "prompt: hold to hug Mom and Dad")
	var chair: Node3D = house.get_node("Kitchen/painted_wooden_chair_03")
	check(chair.global_basis.y.normalized().is_equal_approx(Vector3.UP), "the kitchen chair stands upright during the hug")
	for who: Node3D in [player, thomas, claire]:
		var feet := Transform3D(Basis.IDENTITY, Vector3(who.global_position.x, 0.06, who.global_position.z))
		check(absf(who.global_position.y) < 0.06 and not player.test_move(feet, Vector3.ZERO, null, 0.001, true),
			"%s has clear floor for the hug" % who.name)
	await hold(true)
	await create_timer(0.6).timeout
	check(sk.find_children("*", "TwoBoneIK3D", false, false).size() == 2, "holding E: he holds on to both")
	await hold(false)
	await create_timer(1.6).timeout
	check(main.beat == B.HUG and prompt.label == "Hold to hug Mom and Dad", "letting go early loses nothing: he can hold on again")
	await hold(true)
	check(await until(func() -> bool: return subtitle() == main.HOLDING[0][1], 10.0), "his thoughts come while he holds on")
	check(await skip_until(func() -> bool: return subtitle() == main.HOLDING[1][1], 30.0), "I'd forgotten that.")
	await create_timer(1.0).timeout
	check(main.beat == B.HUG, "and he holds on as long as E is held")
	await hold(false)
	check(await skip_until(func() -> bool: return main.beat == B.PIECE and gesture.active, 60.0), "they sit down; he chooses his piece")
	check(SitPose.on(thomas).influence > 0.99, "Dad has a chair at the table")
	await hand_to(Vector2(0.95, 0.5))
	await frames(6)
	await tap()
	check(await skip_until(func() -> bool: return main.beat == B.LETTER, 30.0), "The big one.")
	var slice: Node3D = main.get_node_or_null("Kitchen/CakeHolder/Cake/Slice")
	check(slice != null and slice.global_position.distance_to(main.get_node("Marks/DannyPlate").global_position) < 0.2, "his piece is on his plate, as big as he made it")
	main.get_node("Thomas/Talk").press()
	await frames(5)
	check(subtitle() == main.CORNER, "Dad: leave me a bit of that corner")

	# S15: the letter
	var portrait := get_first_node_in_group("family_portrait") as FamilyPortrait
	portrait.use.press()
	await frames(5)
	check(subtitle() == main.ONE_MORE and main.beat == B.LETTER, "the portrait: one more thing, for himself")
	check(not story.parents_saved, "touching the portrait before leaving the letter keeps the interior unrestored")
	var desk: Interactable = main.get_node("Upstairs/Desk/Letter")
	desk.press()
	var reader := func() -> Node:  # the page being read, if one is up
		var up := main.get_children().filter(func(n: Node) -> bool: return n is CanvasLayer and n.has_signal("closed"))
		return null if up.is_empty() else up.back()
	check(await skip_until(func() -> bool: return reader.call() != null and reader.call().is_open, 40.0), "at his desk: the first page, full screen")
	check("Ask about computers" in (reader.call().get_node("Pages/LetterPage/Text") as RichTextLabel).text, "something he might like")
	await create_timer(reader.call().read_time + 1.0).timeout
	await press()
	check(await until(func() -> bool: return main.beat == B.PAGE2 and desk.enabled and desk.prompt == "Write the second page", 10.0), "prompt: write the second page")
	desk.press()
	check(await until(func() -> bool: return reader.call() != null and reader.call().is_open and stage.voice.playing, 10.0), "the second page, read aloud")
	check("Please keep a diary" in (reader.call().get_node("Pages/LetterPage/Text") as RichTextLabel).text, "please keep a diary")
	await create_timer(reader.call().read_time + 1.0).timeout
	await press()
	check(await until(func() -> bool: return main.beat == B.DRAWER and not stage.voice.playing, 10.0), "put away; the reading stops with it")
	main.get_node("Upstairs/Desk/Drawer").press()
	check(await skip_until(func() -> bool: return main.beat == B.RETURN and subtitle() == main.WRITE_BACK, 10.0), "the letter and the notebook stay in his drawer: I hope you write back")
	portrait.use.press()
	var back := false
	for i in 1500:
		if current_scene != null and current_scene.name == "PresentFinal":
			back = true
			break
		await process_frame
	check(back and root.get_node("Era").current == 0, "the portrait takes him back to the present, for the last time")
	check(back and story.parents_saved and current_scene.get("restorations") == 7 and current_scene.has_node("House/RestoredInterior"), "finishing the parents' quest returns to the furnished family home")
	Engine.time_scale = 1.0
	print("\n%d failure(s)" % fails)
	quit(fails)
