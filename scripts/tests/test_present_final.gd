extends SceneTree
## The last present, played through (Story_Script.md, S16 to S19): the portrait fills with colour and becomes the
## recent photograph, his parents in the kitchen and holding on to them, Audrey and the real Lily at the door,
## Grandpa's box and the nine diary pages, the flower for Lily, the glass showing the house of the opening and her
## echo going in to him, her hand, dinner, the title, the menu. Also checks every line has its voice clip.
## Prints PASS/FAIL lines and exits with the number of failures (~2 minutes).
## Run: godot --headless --path . -s res://scripts/tests/test_present_final.gd

var fails := 0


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


func hold(on: bool) -> void:
	if on:
		Input.action_press(&"interact")
	else:
		Input.action_release(&"interact")
	await frames(3)


func tap() -> void:
	await hold(true)
	await hold(false)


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
	change_scene_to_file("res://scenes/present_final.tscn")
	await frames(30)
	var main := current_scene
	check(main != null and main.name == "PresentFinal", "the last present loads")
	var beat := main.get_node("Beat")
	var B: Dictionary = beat.Beat
	var player: CharacterBody3D = main.get_node("Player")
	var stage: VoicedStage = main.get_node("Stage")
	var lily: Node3D = main.get_node("Lily")
	var portrait := get_first_node_in_group("family_portrait") as FamilyPortrait
	check(main.get("restorations") == 7 and main.get_node_or_null("House/Neglect") == null, "origin's house map for the last stage: garden, outside and inside all restored")
	check(main.get_node("House/LivingRoom").find_child("Wingback", true, false) != null, "with its sitting room")
	check(main.get_node("Claire").scene_file_path == Cast.CLAIRE and main.get_node("Thomas").scene_file_path == Cast.THOMAS, "Mom and Dad are the cast's models")
	check(not lily.visible and not main.get_node("Audrey").visible, "Audrey and Lily aren't here yet")
	var silent: Array[String] = []
	for group: Array in beat.SPOKEN:
		for text: String in group:
			if text != "" and not stage.has_voice(text):
				silent.append(text)
	for line: Array in beat.HOLDING:
		if not stage.has_voice(line[1]):
			silent.append(line[1])
	for page: int in beat.AT_PAGE:
		if not stage.has_voice(beat.AT_PAGE[page]):
			silent.append(beat.AT_PAGE[page])
	check(silent.is_empty(), "every line of S16 to S19 has its voice clip %s" % [silent])
	Engine.time_scale = 3.0

	# S16
	check(await until(func() -> bool: return portrait.colour_of(FamilyPortrait.Part.PARENTS) > 0.99 and portrait.colour_of(FamilyPortrait.Part.DANNY) > 0.99, 20.0), "the colour reaches Mom, Dad and the boy")
	check(await until(func() -> bool: return beat.beat == B.PHOTO and beat._recent.material_override.albedo_color.a > 0.99, 20.0), "then it is a recent photograph: seven people")
	portrait.use.press()
	check(await skip_until(func() -> bool: return beat.beat == B.KITCHEN and not player.input_locked, 30.0), "voices from the kitchen: Mom?")
	player.global_position = Vector3(3.0, 0.0, 4.6)
	check(await until(func() -> bool: return beat.beat == B.PARENTS, 3.0), "they are there")
	var prompt: Control = main.get_node("HUD/Prompt")
	check(await skip_until(func() -> bool: return prompt.modulate.a > 0.9 and prompt.label == "Hold to hug Mom and Dad", 40.0), "prompt: hold to hug Mom and Dad")
	check(player.get("view") == 1 and main.get_node("ActivityCamera").current, "seen from beside them")
	for who: Node3D in [player, main.get_node("Claire"), main.get_node("Thomas")]:
		var feet := Transform3D(Basis.IDENTITY, Vector3(who.global_position.x, 0.06, who.global_position.z))
		check(absf(who.global_position.y) < 0.06 and not player.test_move(feet, Vector3.ZERO, null, 0.001, true),
			"%s has clear floor for the reunion hug" % who.name)
	await hold(true)
	var sk: Skeleton3D = player.find_child("GeneralSkeleton", true, false)
	check(await until(func() -> bool: return sk.find_children("*", "TwoBoneIK3D", false, false).size() == 2, 3.0), "his arms round them")
	check(await until(func() -> bool: return subtitle() == beat.HOLDING[2][1], 40.0), "You're shaking. / Just give me a second. / Take your time.")
	await hold(false)
	check(await skip_until(func() -> bool: return beat.beat == B.LILY, 60.0), "a key in the door: Audrey, and Lily running to him")
	check(player.get("view") == 0, "back in first person")
	check(lily.visible and not lily.get_children().any(func(n: Node) -> bool: return n is Ghost), "the real Lily: solid, no echo")
	check(lily.global_position.distance_to(player.global_position) < 1.2, "she has run to him")

	# S17
	main.get_node("Lily/Hug").press()
	check(await until(func() -> bool: return subtitle() == beat.SHOES[3], 60.0), "No. I was with Mom. We couldn't find my shoes.")
	check(await skip_until(func() -> bool: return beat.beat == B.BOX and not player.input_locked, 60.0), "Grandpa has a box for him")
	check(main.get_node("Arthur").visible and (main.get_node("Arthur") as Node3D).global_position.x < -2.0, "Grandpa is by his chair in the living room")
	check(await until(func() -> bool: return (main.get_node("Bird") as Node3D).global_position.distance_to(lily.global_position) < 1.3, 30.0), "Lily has the wooden bird")

	# S18
	main.get_node("Arthur/Talk").press()
	var open: Interactable = main.get_node("Box/Open")
	check(await skip_until(func() -> bool: return open.enabled and not player.input_locked, 40.0), "the box of notebooks")
	open.press()
	await frames(10)
	var reader: CanvasLayer = beat._reader
	check(reader != null and reader.is_open and reader.get_node("Pages").get_child_count() == 9, "nine pages, read full screen")
	check("I found a letter in my drawer" in (reader.get_node("Pages").get_child(0).get_node("Text") as RichTextLabel).text, "26 August 2001: he found the letter")
	check(is_instance_valid(beat._past), "meanwhile the old house is made ready for the glass")
	check(beat._past.has_node("House/Neglect") and beat._past.has_node("House/Exterior/Yard/Fence"), "the glass shows the neglected arrival map")
	var seventeenth := false
	for i in 9:
		await create_timer(reader.read_time + 0.6).timeout
		if i == 7:
			seventeenth = subtitle() == beat.AT_PAGE[7]
		await press()
		await frames(6)
	check(seventeenth, "17 November 2024: the seventeenth")
	check(await until(func() -> bool: return not reader.is_open, 5.0), "and a next day; the notebook closed")
	check(await skip_until(func() -> bool: return beat.beat == B.JOIN, 90.0), "Grandma's flower for Lily; Daddy, come and look")
	check(beat._flower.global_position.distance_to(lily.global_position) < 1.3, "Lily holds the pink cosmos")

	# S19
	player.global_position = lily.global_position + Vector3(-0.5, 0.0, 0.9)
	check(await until(func() -> bool: return beat.beat == B.CONNECTION, 3.0), "he joins her at the portrait")
	var glass: StandardMaterial3D = beat._glass.material_override
	check(await until(func() -> bool: return glass.albedo_color.a > 0.99, 30.0), "the glass shows the house as it was")
	var echo: Node3D = beat._echo
	check(echo.get_children().any(func(n: Node) -> bool: return n is Ghost), "her echo there is the ghost of the opening")
	check(await until(func() -> bool: return subtitle() == beat.THIS_WAY, 60.0), "This way.")
	check(lily.global_position.distance_to(main.get_node("Marks/LilyFrame").global_position) < 0.2, "the real Lily stays beside him")
	check(await skip_until(func() -> bool: return beat.beat == B.HAND, 90.0), "the glass clears; they are called to dinner")
	check(is_zero_approx(glass.albedo_color.a) and not is_instance_valid(beat._past), "the old house is gone again")
	check(SitPose.on(main.get_node("Thomas")).influence > 0.99, "the family is at the table")
	main.get_node("Lily/Hand").press()
	check(await skip_until(func() -> bool: return player.global_position.x > 1.0, 60.0), "he takes her hand and goes with her")
	check(await until(func() -> bool: return beat.beat == B.END, 30.0), "to the table")
	check(await until(func() -> bool: return (beat.get_node("Title/Name") as Label).modulate.a > 0.9, 20.0), "NO BEGINNING")
	var menu := false
	for i in 3000:
		if current_scene != null and current_scene.name == "MainMenu":
			menu = true
			break
		await process_frame
	check(menu, "and back to the main menu")
	Engine.time_scale = 1.0
	print("\n%d failure(s)" % fails)
	quit(fails)
