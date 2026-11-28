extends SceneTree
## The apartment prologue, played through: the cutscene, the letter, the thoughts, the car keys, the door and
## the drive into the Bellwash scene. Prints PASS/FAIL lines and exits with the number of failures (~1 minute).
## Run: godot --headless --path . -s res://scripts/tests/test_prologue.gd

var fails := 0


func check(cond: bool, what: String) -> void:
	print(("PASS  " if cond else "FAIL  ") + what)
	if not cond:
		fails += 1


func frames(n: int) -> void:
	for i in n:
		await physics_frame


func aim(player: Node3D, target: Vector3) -> void:
	var cam: Camera3D = player.get_node("Camera3D")
	var d := (target - cam.global_position).normalized()
	player.rotation.y = atan2(-d.x, -d.z)
	cam.rotation.x = asin(d.y)


func tap() -> void:  # press and release E, as real input events (for PRESS interactables and the letter)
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


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	check(load("res://scripts/main_menu.gd").FIRST_SCENE == "res://scenes/apartment.tscn", "Play in the main menu starts in the apartment")
	check(root.get_node_or_null("Transition") != null, "Transition autoload present")
	change_scene_to_file("res://scenes/apartment.tscn")
	# the swap happens on a later frame; after a slow load several physics steps can run before it
	for i in 300:
		if current_scene != null:
			break
		await process_frame
	await frames(5)
	var apt := current_scene
	check(apt != null and apt.name == "Apartment", "apartment loaded")
	var score: AudioStreamPlayer = root.get_node("GameplayMusic")
	var playback := score.get_stream_playback()
	var player: CharacterBody3D = apt.get_node("Player")
	var cam: Camera3D = player.get_node("Camera3D")
	var interactor: Interactor = player.get_node("Camera3D/Interactor")
	var hud := apt.get_node("HUD")
	var pro := apt.get_node("Prologue")
	var envelope: Node3D = apt.get_node("Hall/Envelope")
	var pickup: Interactable = envelope.get_node("Interactable")
	var door_use: Interactable = apt.get_node("Hall/DoorUse")
	var letter := apt.get_node("Letter")

	# the cutscene
	check(player.input_locked and interactor.locked, "player has no control during the opening")
	check((hud.get_node("BarTop") as Control).offset_bottom > 100.0, "cinematic bars are on")
	check(absf(cam.position.y - 1.12) < 0.01, "sitting at the table (eye %.2f)" % cam.position.y)
	check(not pickup.enabled, "envelope can't be picked up during the opening")
	var start_z := envelope.global_position.z
	Engine.time_scale = 4.0
	await create_timer(1.6 * 4.0).timeout   # 1.6 s real
	check((hud.get_node("Caption") as Label).text.contains("24 November 2026"), "date caption")
	await create_timer(13.7 - 6.4 + 0.2).timeout
	Engine.time_scale = 1.0
	for i in 40:
		if not player.input_locked:
			break
		await create_timer(0.1).timeout
	await create_timer(0.1).timeout
	check(not player.input_locked and not interactor.locked, "control handed over after the opening")
	await create_timer(0.4).timeout
	check((hud.get_node("BarTop") as Control).offset_bottom < 1.0, "cinematic bars gone")
	check(absf(cam.position.y - player.eye_height) < 0.01, "standing (eye %.2f)" % cam.position.y)
	check(envelope.global_position.distance_to(apt.get_node("Hall/EnvelopeRest").global_position) < 0.01 and start_z > 4.4,
		"envelope slid in under the door to the shoe")
	check(pickup.enabled, "envelope can be picked up")
	var yaw := wrapf(player.rotation.y, -PI, PI)
	check(absf(absf(yaw) - PI) < 0.5, "facing the hall after turning round (yaw %.2f)" % yaw)
	await create_timer(1.0).timeout
	check(subtitle().begins_with("Post?"), "hint line after the opening (%s)" % subtitle())

	# free to move: not stuck in the chair
	var p0 := player.global_position
	Input.action_press("move_forward")
	await frames(30)
	Input.action_release("move_forward")
	check(player.global_position.distance_to(p0) > 0.5, "can walk away from the table (%.2f m)" % player.global_position.distance_to(p0))
	check(player.call("_floor_sound") == load("res://assets/audio/footsteps/steps_wood.tres"), "footsteps: wood floor in the flat")

	# a thought: the cold cup
	player.global_position = Vector3(-0.12, 0, -0.3)
	await frames(5)
	aim(player, apt.get_node("Table/CupLook").global_position)
	await frames(5)
	check(interactor.target == apt.get_node("Table/CupLook"), "the cup can be looked at (target=%s)" % interactor.target)
	await tap()
	check(subtitle() == "Gone cold.", "cup thought (%s)" % subtitle())
	for t in ["Table/ShirtLook", "CalendarLook", "FrameLook", "Window/Look"]:
		var a: Area3D = apt.get_node(t)
		var spot := a.global_position + (Vector3(0, 0, 0) if t != "Window/Look" else Vector3.ZERO)
		var best := Vector3.ZERO
		for c: Vector3 in [Vector3(-0.15, 0, -0.55), Vector3(-1.4, 0, 0.9), Vector3(1.6, 0, 0.2), Vector3(-0.2, 0, -0.5), Vector3(-1.5, 0, -0.6), Vector3(1.2, 0, -1.2), Vector3(-1.8, 0, 1.4)]:
			var eye: Vector3 = c + Vector3.UP * player.eye_height
			if eye.distance_to(spot) < 2.0 and (best == Vector3.ZERO or eye.distance_to(spot) < best.distance_to(spot) + 1.6 * 0.0):
				best = c
		player.global_position = best
		await frames(4)
		aim(player, spot)
		await frames(4)
		check(interactor.target == a, "%s can be looked at from %s (target=%s)" % [t, best, interactor.target])

	# the front door before the letter: an empty landing
	player.global_position = Vector3(0.8, 0, 3.4)
	await frames(5)
	aim(player, door_use.global_position)
	await frames(5)
	check(interactor.target == door_use, "front door targeted from the hall")
	check(door_use.mode == Interactable.Mode.PRESS and door_use.prompt == "", "before the letter the door is a plain press")
	var leaf: Node3D = apt.get_node("Hall/FrontDoor").leaf
	var rest_basis := leaf.basis
	await tap()
	await create_timer(1.2).timeout
	check(not leaf.basis.is_equal_approx(rest_basis), "door opens a little")
	check(subtitle() == "No one's there.", "landing line (%s)" % subtitle())
	Input.action_press("move_forward")
	await frames(60)
	Input.action_release("move_forward")
	check(player.global_position.z < 4.45, "can't walk out onto the landing (z=%.2f)" % player.global_position.z)
	await create_timer(2.4).timeout
	check(leaf.basis.is_equal_approx(rest_basis), "door pulled shut again")
	check(door_use.enabled, "door usable again")

	# pick up the envelope and read
	player.global_position = Vector3(0.75, 0, 2.9)
	await frames(5)
	aim(player, envelope.global_position)
	await frames(5)
	check(interactor.target == pickup, "envelope targeted on the floor (target=%s)" % interactor.target)
	await tap()
	check(letter.is_open and player.input_locked and not envelope.visible, "letter opens, envelope picked up, player still")
	await tap()
	check(letter.get("_page") == 0, "can't skip the letter straight away")
	await create_timer(3.3).timeout
	check(letter.get_node("Prompt").label == "Next", "after a moment: Next")
	await tap()
	check(letter.get("_page") == 1, "turned to the deed")
	await tap()
	check(letter.is_open, "can't put it away straight away")
	await create_timer(3.3).timeout
	check(letter.get_node("Prompt").label == "Put away", "after a moment: Put away")
	await tap()
	await create_timer(0.7).timeout
	check(not letter.is_open and not player.input_locked, "letter put away, control back")
	await create_timer(0.3).timeout
	check(subtitle().begins_with("The big one for the front"), "his keys were in the envelope (%s)" % subtitle())
	check((pro.get_node("HouseKey") as AudioStreamPlayer).playing, "the key jingles")
	await create_timer(4.4).timeout
	check(subtitle().contains("drive out there"), "drive hint (%s)" % subtitle())
	await create_timer(4.4).timeout
	check(subtitle().contains("look around"), "look-around hint (%s)" % subtitle())
	check(door_use.mode == Interactable.Mode.HOLD and door_use.prompt == "Go to Bellwash", "door now: hold E, Go to Bellwash")

	# hold E on the door without the car keys: he stops
	player.global_position = Vector3(0.8, 0, 3.4)
	await frames(5)
	aim(player, door_use.global_position)
	await frames(5)
	check(interactor.target == door_use, "door targeted again")
	check((hud.get_node("Prompt")).label == "Go to Bellwash", "the prompt shows the label")
	Input.action_press("interact")
	await create_timer(1.8).timeout
	Input.action_release("interact")
	await frames(3)
	check(not player.input_locked and current_scene == apt, "without the keys he doesn't leave")
	check(subtitle() == "I'm forgetting something...", "forgetting-something line (%s)" % subtitle())
	check(door_use.enabled and door_use.progress < 0.1, "the door can be tried again")
	var leaf2: Node3D = apt.get_node("Hall/FrontDoor").leaf
	check(leaf2.basis.is_equal_approx(rest_basis), "the door stayed shut")
	await create_timer(0.3).timeout
	Input.action_press("interact")
	await create_timer(1.8).timeout
	Input.action_release("interact")
	await frames(3)
	check(subtitle().begins_with("The car keys"), "second try: names the keys (%s)" % subtitle())

	# the keys on the table
	var keys: Node3D = apt.get_node("Table/CarKeys")
	var pick: Interactable = keys.get_node("Pick")
	player.global_position = Vector3(0.55, 0, -1.3)
	await frames(5)
	aim(player, pick.global_position)
	await frames(5)
	check(interactor.target == pick, "car keys targeted on the table (target=%s)" % interactor.target)
	await tap()
	check(keys.get_node("Jingle").playing and not pick.enabled, "keys picked up (jingle)")
	await create_timer(1.0).timeout
	check(not keys.visible, "keys gone from the table")

	# now: off to Bellwash
	player.global_position = Vector3(0.8, 0, 3.4)
	await frames(5)
	aim(player, door_use.global_position)
	await frames(5)
	Input.action_press("interact")
	await create_timer(1.8).timeout
	Input.action_release("interact")
	check(player.input_locked, "leaving: player locked")
	await create_timer(1.6).timeout
	check((hud.get_node("Fade") as ColorRect).color.a > 0.99 if is_instance_valid(hud) else true, "screen black")
	# the street: he walks to his car and drives off (brinport_street.gd), then Bellwash
	check(await _until_scene("BrinportStreet", 10.0), "out in the street")
	check(not is_instance_valid(apt), "the flat is gone")
	Engine.time_scale = 4.0
	check(await _until_scene("Main", 40.0), "drove off to Bellwash")
	Engine.time_scale = 1.0
	await frames(10)
	check(current_scene != null and current_scene.name == "Main", "arrived: the house scene (%s)" % (current_scene.name if current_scene else "none"))
	check(not root.get_node("Transition").busy, "transition finished")
	check(score.playing and playback != null and score.get_stream_playback() == playback,
		"the same music playback continues from the flat through the drive to Bellwash")
	if current_scene and current_scene.name == "Main":
		var p := current_scene.get_node("Player") as Node3D
		check(p.global_position.z > 17.5, "standing by the gate")
		await create_timer(1.6).timeout
		check((current_scene.get_node("HUD/Caption") as Label).text == "Bellwash", "Bellwash caption")
	print("DONE fails=%d" % fails)
	quit(fails)


## Waits (game time, so Engine.time_scale speeds it up) until the current scene is `scene_name`, or `limit` seconds.
func _until_scene(scene_name: String, limit: float) -> bool:
	var waited := 0.0
	while waited < limit:
		if current_scene != null and current_scene.name == scene_name:
			return true
		await create_timer(0.25).timeout
		waited += 0.25
	return false
