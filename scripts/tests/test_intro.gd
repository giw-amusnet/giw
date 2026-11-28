extends SceneTree
## The opening at the house, played through (Story_Script.md, S01-S02): Unlock and Open on the front door, a step
## inside ("I should have come sooner."), the girl coming in behind him and leading him to the dusty family portrait,
## looking at it (his blurred hand), wiping the dust from Grandma's face, and the pull into 12 May 2001. Also the yard,
## the lane, the car and the shed, and a few things to look at.
## Prints PASS//FAIL lines and exits with the number of failures (~1 minute).
## Run: godot --headless --path . -s res://scripts/tests/test_intro.gd

var fails := 0


func check(cond: bool, what: String) -> void:
	print(("PASS  " if cond else "FAIL  ") + what)
	if not cond:
		fails += 1


func frames(n: int) -> void:
	for i in n:
		await physics_frame


func aim(player: Node3D, eye_target: Vector3) -> void:
	# turn the body (yaw) and camera (pitch) so the eye looks at eye_target
	var cam: Camera3D = player.get_node("Camera3D")
	var eye := cam.global_position
	var d := (eye_target - eye).normalized()
	player.rotation.y = atan2(-d.x, -d.z)
	cam.rotation.x = asin(d.y)


func tap() -> void:  # press and release E, as real input events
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


func subtitle() -> String:
	return (current_scene.get_node("HUD/Subtitle") as Label).text


## Waits until `cond` is true or `seconds` have passed.
func until(cond: Callable, seconds: float) -> bool:
	var t := 0.0
	while t < seconds:
		if cond.call():
			return true
		await create_timer(0.1).timeout
		t += 0.1
	return cond.call()


func wait_scene(name: String, max_frames := 600) -> bool:
	for i in max_frames:
		if current_scene != null and current_scene.name == name:
			await frames(5)
			return true
		await process_frame
	return false


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var story := root.get_node("Story")
	var era := root.get_node("Era")
	story.reset()
	era.current = 0
	change_scene_to_file("res://scenes/main.tscn")
	check(await wait_scene("Main"), "main scene loaded")
	var main := current_scene
	var entrance: Node3D = main.get_node("House/Doors/FrontDoor")
	var timber := (entrance.leaf as MeshInstance3D).get_active_material(0) as StandardMaterial3D
	check(timber.albedo_texture != null and timber.normal_enabled, "the neglected entrance shows its weathered timber")
	var fence: Node3D = main.get_node("House/Exterior/Fence")
	var west: Node3D = fence.get_node("FrontWPost8")
	var east: Node3D = fence.get_node("FrontEPost1")
	var gravel: CSGBox3D = main.get_node("House/Exterior/Ground/CSGBox3D6")
	var gap := (west.global_position + east.global_position) / 2.0
	var path_center := gravel.global_position + gravel.global_basis.z * ((gap.z - gravel.global_position.z) / gravel.global_basis.z.z)
	check(absf(path_center.x - gap.x) < 0.03, "the gravel path meets the centre of the open gate")
	var ray := PhysicsRayQueryParameters3D.create(gap + Vector3(0, 0.4, -0.9), gap + Vector3(0, 0.4, 1.5), 1)
	check(fence.get_world_3d().direct_space_state.intersect_ray(ray).is_empty(), "the gateway is clear through to the driveway")
	check(get_nodes_in_group("era_then").is_empty(), "no past-only nodes left in the present (%d)" % get_nodes_in_group("era_then").size())
	var lamps := main.find_children("*", "OmniLight3D", true, false)
	check(lamps.size() == 1 and lamps[0] == main.get_node("House/LivingRoom/vintage_oil_lamp/DimLamplight"), "the dim sitting-room lamp lights the arrival")
	var env: Environment = main.get_node("House/WorldEnvironment").environment
	var foggy := (env.volumetric_fog_enabled and env.volumetric_fog_density > 0.0) or (env.fog_enabled and env.fog_density > 0.0)
	check(foggy and not main.has_node("House/Garden"), "the first visit opens on the foggy, unrestored house")
	check(main.get_node_or_null("Reunion") == null, "the changed present isn't there yet (no Grandma, no garden)")
	var grime := main.get_node("House/Exterior/Now/WindowGrime")
	check(grime.get_child_count() == 15, "grime on the other 15 panes")
	check(main.find_children("LooseStone", "", true, false).is_empty(), "the old loose stone is gone")
	for tree: Node3D in main.get_node("House/Exterior/Now/Trees").get_children():
		var p := tree.global_position
		check(absf(p.z - 22.5) > 2.1 or absf(p.x) > 45.0, "%s is off the lane" % tree.name)
	var car := main.get_node_or_null("House/Exterior/Now/Car") as Node3D
	check(car != null and car.global_position.z > 21.0, "the car is parked on the lane behind the gate")
	# the shed, east of the house, with two doors that open
	var shed := main.get_node_or_null("House/Exterior/Shed") as Node3D
	check(shed != null and shed.global_position.x > 9.0, "the shed stands east of the house")
	var left: Node3D = shed.get_node("DoorLeft")
	var right: Node3D = shed.get_node("DoorRight")
	check(left.get("_open") > 0.1 and is_zero_approx(right.get("_open")), "one shed door hangs ajar, the other is shut")
	right.interact()
	await create_timer(1.5).timeout
	check(right.get("_open") > 0.99, "the shed door opens")
	right.interact()
	await create_timer(1.5).timeout
	check(right.get("_open") < 0.01, "and shuts")
	check(shed.find_child("Workbench", true, false) != null and shed.find_child("ToolBoard", true, false) != null, "a workbench and tools inside")
	check(shed.get_node_or_null("Neglect") != null, "the shed has cobwebs and dust in 2026")
	for t: Node3D in main.get_node("House/Exterior/Now/Trees").get_children():
		var lp := shed.to_local(t.global_position)
		check(not (absf(lp.x) < 2.2 and lp.z > -1.8 and lp.z < 3.0), "%s doesn't block the shed" % t.name)


	var player: CharacterBody3D = main.get_node("Player")
	var interactor: Interactor = main.get_node("Player/Camera3D/Interactor")
	var intro: Node = main.get_node("Intro")
	var door := get_first_node_in_group("intro_door") as Interactable
	var front: Node3D = main.get_node("House/Doors/FrontDoor")
	var portrait := get_first_node_in_group("family_portrait") as FamilyPortrait
	var girl: Node3D = main.get_node("Girl")
	check(portrait != null and not portrait.use.enabled, "the family portrait is there, not usable yet")
	check(is_zero_approx(portrait.colour_of(FamilyPortrait.Part.ELEANOR)), "the portrait is black and white")
	var photo := portrait.get_node("Photo") as MeshInstance3D
	check(is_equal_approx(photo.get_instance_shader_parameter(&"dust"), 1.0), "and dusty")
	check(door.prompt == "Unlock" and front.locked, "front door locked, prompt: Unlock")
	check(not girl.visible, "no girl yet")

	# Walk from the gate to the porch, then unlock and open the front door.
	Input.action_press("move_forward")
	for i in 420:
		await physics_frame
		if player.global_position.z < 7.3:
			break
	Input.action_release("move_forward")
	check(player.global_position.z < 7.4 and player.global_position.y > -0.03, "the lane leads onto the porch")
	aim(player, door.global_position)
	await frames(5)
	check(interactor.target == door, "front door targeted from the porch")
	await tap()
	check(not front.locked and door.prompt == "Open" and story.door_unlocked, "first press unlocks it; prompt: Open")
	check(front.get("_open") < 0.05, "unlocking doesn't open it")
	check(not girl.visible, "still no girl")
	await tap()
	await create_timer(1.2).timeout
	check(front.get("_open") > 0.9 and door.prompt == "Close", "second press opens it; prompt: Close")

	# a step inside: the letter on the hall table; the girl is already in the living room, by the portrait
	player.global_position = Vector3(0.0, 0.0, 4.9)
	await frames(4)
	check(player.input_locked, "a moment inside")
	check(main.get_node("Search/HallTable/Letter").visible, "he puts the letter on the hall table")
	check(subtitle() == "\"I should have come sooner.\"", "I should have come sooner. (%s)" % subtitle())
	check(await until(func() -> bool: return girl.visible, 12.0), "the girl appears")
	check(girl.global_position.distance_to(main.get_node("Marks/GirlCabinet").global_position) < 0.2, "already in the living room, by the fireplace (not appearing in front of him)")
	check(not girl.has_node("Flower"), "the guide arrives empty-handed")
	var guide: Ghost = girl.get_node("Ghost")
	check(not guide._materials.is_empty() and guide._materials.all(func(m: BaseMaterial3D) -> bool:
		return m.albedo_color.a <= 0.46), "the room shows through Lily's clothes and skin at the opening")
	check(await until(func() -> bool: return subtitle().begins_with("\"Hello? Are you here"), 20.0), "Hello? Are you here with someone?")
	check(await until(func() -> bool: return subtitle() == "Girl: This way.", 10.0), "Girl: This way.")
	check(main.get_node("Stage").voice.bus == &"Ghost" and girl.get_node("Steps").bus == &"Ghost", "the early guide's voice and footsteps echo")
	check(await until(func() -> bool: return not player.input_locked, 15.0), "control back")
	check(girl.global_position.distance_to(Vector3(-3.05, 0, 2.05)) < 0.2, "she's waiting in the living room, by the portrait")

	# not from the study, on the other side of the portrait's wall (issue #52)
	player.global_position = Vector3(-4.25, 0.0, -0.8)
	await frames(10)
	check(intro.beat == intro.Beat.FOLLOW, "the portrait cutscene doesn't start from behind the wall")
	# he follows her in: she points to the photograph
	player.global_position = Vector3(-4.6, 0.0, 1.9)
	await frames(4)
	check(await until(func() -> bool: return subtitle() == "Girl: There.", 4.0), "Girl: There.")
	check(await until(func() -> bool: return portrait.use.enabled, 12.0), "the portrait can be looked at")
	check(portrait.use.mode == Interactable.Mode.PRESS and portrait.use.prompt == "Look at the photograph", "prompt: Look at the photograph")
	player.global_position = Vector3(-4.1, 0.0, 1.6)
	await frames(4)
	aim(player, portrait.global_position)
	await frames(6)
	check(interactor.target == portrait.use, "the portrait is targeted in front of the mantel")
	await tap()
	check(player.input_locked, "a close look")
	check(await until(func() -> bool: return subtitle().begins_with("Mom always said"), 5.0), "Mom always said I moved just before the shutter.")
	check(await until(func() -> bool: return subtitle() == "She was right.", 12.0), "She was right.")
	check(main.get_node("Player/Camera3D").fov < 15.0, "a close view of his blurred hand")
	check(await until(func() -> bool: return not player.input_locked, 10.0), "control back")
	check(not girl.visible, "the girl has gone")
	check(main.get_node("Search/Doorway").enabled, "the empty doorway can be called into")
	check(portrait.use.mode == Interactable.Mode.HOLD and portrait.use.prompt == "Wipe the dust from her face", "prompt: hold to wipe the dust from her face")

	# hold E: the dust comes off her face, regret, and the pull
	aim(player, portrait.global_position)
	await frames(6)
	check(interactor.target == portrait.use, "the portrait targeted again")
	Input.action_press("interact")
	await create_timer(0.8).timeout
	check(subtitle().begins_with("Grandma. I was sixteen"), "regret while holding (%s)" % subtitle())
	check(portrait.wiped() > 0.05, "the dust is coming off")
	check(await until(func() -> bool: return subtitle().begins_with("Mom and Dad"), 5.0), "more regret (%s)" % subtitle())
	check(await until(func() -> bool: return subtitle().begins_with("And Grandpa"), 6.0), "last regret (%s)" % subtitle())
	check(await until(func() -> bool: return player.input_locked, 6.0), "control locks when the wipe finishes")
	Input.action_release("interact")
	check(player.input_locked and portrait.wiped() > 0.99, "the hold completes: her face is clean, and he's pulled in")
	var reached_past := await until(func() -> bool: return current_scene != null and current_scene.name == "Past2001", 10.0)
	check(reached_past, "12 May 2001 loads after the last thought finishes")
	if not reached_past:
		quit(fails)
		return
	await frames(5)
	var past := current_scene
	check(era.current == 1 and story.visited_past, "era: the past; visited_past set")
	check(past.find_child("Ansel_paperhat_export", true, false).visible == false, "Danny has no paper hat")
	check((past.get_node("Player") as Node).get("view") == 1, "the past is played in third person")
	print("DONE fails=%d" % fails)
	quit(fails)
