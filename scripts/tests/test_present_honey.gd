extends SceneTree
## The present after the second visit, played through (Story_Script.md, S09 and S10): the mended house and the
## portrait, the call from Honey, Grandpa's note on the hall table and the bird, the grandparents in the garden, Lily
## appearing, running inside, waiting at the doorway and gone in the portrait room. Also checks every line has its
## voice clip. Prints PASS/FAIL lines and exits with the number of failures (~1.5 minutes).
## Run: godot --headless --path . -s res://scripts/tests/test_present_honey.gd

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


func tap() -> void:  # press and release E, as real input events
	for pressed in [true, false]:
		var e := InputEventAction.new()
		e.action = &"interact"
		e.pressed = pressed
		Input.parse_input_event(e)
		await frames(2)


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	change_scene_to_file("res://scenes/present_honey.tscn")
	await frames(20)
	var main := current_scene
	check(main != null and main.name == "PresentHoney", "scene loaded")
	var beat := main.get_node("Beat")
	var player: CharacterBody3D = main.get_node("Player")
	var talk: Interactable = main.get_node("Arthur/Talk")
	var girl: Node3D = main.get_node("Girl")
	var read: Interactable = main.get_node("Hall/Letter/Read")
	var stage: VoicedStage = main.get_node("Stage")
	var portrait := get_first_node_in_group("family_portrait") as FamilyPortrait
	check(main.get("restorations") == 3, "origin's house map for this stage: the garden and Grandpa's repairs to the outside")
	check(main.get_node_or_null("House/Garden/Bench") != null and main.get_node_or_null("House/RestoredGarden") != null, "Grandma's garden is there")
	check(not main.has_node("House/Exterior/Now/WindowDamage") and main.has_node("House/Exterior/Shell/Porch/PorchRail"), "the windows and porch have been repaired")
	check(main.has_node("House/Neglect") and not main.has_node("House/RestoredInterior"), "the interior still awaits the parents' memory")
	check((main.get_node("Eleanor") as Node3D).global_position.distance_to((main.get_node("House/Garden/Bench") as Node3D).global_position) < 0.6, "and she is on its bench")
	check(portrait.colour_of(FamilyPortrait.Part.ELEANOR) > 0.99, "Grandma in colour in the portrait")
	check(not main.get_node("House/Doors/FrontDoor").locked, "front door unlocked")
	check(SitPose.on(main.get_node("Eleanor")).influence > 0.99, "Grandma sits on her bench")
	check(not girl.visible and not talk.enabled and not read.enabled, "nothing to do before the call")
	var silent: Array[String] = []
	var lines: Array = [beat.BIRD, beat.WAIT, beat.IN_HERE, beat.LOOK, beat.READY, beat.GRANDPA_FIRST]
	for text: String in lines + beat.OPENING + beat.CALL + beat.AFTER_LETTER + beat.TALK + beat.LILY + beat.GONE:
		if text != "" and not stage.has_voice(text):
			silent.append(text)
	check(silent.is_empty(), "every line of S09 and S10 has its voice clip %s" % [silent])

	check(await until(func() -> bool: return portrait.colour_of(FamilyPortrait.Part.ARTHUR) > 0.99, 15.0), "Grandpa's part of the portrait fills with colour")
	check(await skip_until(func() -> bool: return beat.beat == beat.Beat.RINGING, 20.0), "the phone rings")
	check(beat.get_node("Ring").playing and main.get_node("HUD/Prompt").label == "Answer: Honey", "Honey; prompt: Answer")
	await tap()
	check(beat.beat == beat.Beat.CALL and player.input_locked, "answered: on the phone, standing still")
	check(await skip_until(func() -> bool: return beat.beat == beat.Beat.LETTER, 60.0), "the call ends")
	check(not player.input_locked and read.enabled and not talk.enabled, "the letter first, then the garden")
	portrait.use.press()
	await frames(5)
	check(subtitle() == beat.GRANDPA_FIRST, "the portrait before the garden: I need to see him")

	read.press()
	await frames(5)
	check(beat._letter.is_open and player.input_locked, "Grandpa's note, full screen")
	check("Bring Audrey and Lily" in (beat._letter.get_node("Pages/LetterPage/Text") as RichTextLabel).text and beat._letter.get_node_or_null("Pages/DeedPage") == null, "one page, the script's text")
	await create_timer(beat._letter.read_time + 1.0).timeout
	await tap()
	check(await until(func() -> bool: return not beat._letter.is_open and not player.input_locked, 5.0), "put away")
	check(await skip_until(func() -> bool: return beat.beat == beat.Beat.GARDEN and talk.enabled, 30.0), "voices from the garden: find Grandpa")
	main.get_node("Bird/Look").press()
	await frames(5)
	check(subtitle() == beat.BIRD, "the wooden bird on the mantel, mended")

	player.global_position = Vector3(-0.9, -0.15, 9.6)  # out in the garden, by Grandpa
	talk.press()
	await frames(5)
	check(player.input_locked, "talking to Grandpa: a staged moment")
	check(await skip_until(func() -> bool: return girl.visible, 60.0), "Lily comes out of the house")
	check(await skip_until(func() -> bool: return beat.beat == beat.Beat.FOLLOW and not player.input_locked, 60.0), "she runs back in; he can follow")
	var doorway: Vector3 = main.get_node("Marks/GirlDoorway").global_position
	check(await until(func() -> bool: return girl.global_position.distance_to(doorway) < 0.1, 20.0), "she waits at the portrait-room doorway")
	await create_timer(1.0).timeout
	check(girl.global_position.distance_to(doorway) < 0.1, "she keeps waiting until he's in the house")
	talk.press()
	await frames(5)
	check(subtitle() == beat.READY, "Grandpa afterwards: we'll be here when you're ready")
	player.global_position = Vector3(0.0, 0.0, 4.5)
	check(await skip_until(func() -> bool: return girl.global_position.distance_to(main.get_node("Marks/GirlRoom").global_position) < 0.1, 20.0), "seen from the hall, she goes to the frame")
	player.global_position = Vector3(-3.0, 0.0, 3.0)
	await frames(10)
	check(beat.beat == beat.Beat.EMPTY and not girl.visible, "she's gone when he enters the portrait room")
	check(await skip_until(func() -> bool: return portrait.use.prompt == "Touch your parents' faces", 20.0), "his parents, still grey: the portrait can be touched")
	portrait.use.press()
	var past := false
	for i in 900:
		if current_scene != null and current_scene.name == "PastAugust2001":
			past = true
			break
		await process_frame
	check(past and root.get_node("Era").current == 1, "the touch takes him into 24 August 2001")
	print("\n%d failure(s)" % fails)
	quit(fails)
