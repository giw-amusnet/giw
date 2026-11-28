extends SceneTree
## The present after the grandfather's memory, played through: the mended house, the call from Honey, talking to
## the grandparents, the girl appearing, running inside and vanishing in the living room.
## Prints PASS/FAIL lines and exits with the number of failures (~1.5 minutes).
## Run: godot --headless --path . -s res://scripts/tests/test_present_honey.gd

var fails := 0


func check(cond: bool, what: String) -> void:
	print(("PASS  " if cond else "FAIL  ") + what)
	if not cond:
		fails += 1


func frames(n: int) -> void:
	for i in n:
		await physics_frame


func seconds(s: float) -> void:
	await create_timer(s).timeout


func until(cond: Callable, limit: float) -> bool:
	var t := 0.0
	while not cond.call() and t < limit:
		await create_timer(0.2).timeout
		t += 0.2
	return cond.call()


func aim(player: Node3D, eye_target: Vector3) -> void:
	var cam: Camera3D = player.get_node("Camera3D")
	var eye := player.global_position + Vector3(0, 1.6, 0)
	var d := (eye_target - eye).normalized()
	player.rotation.y = atan2(-d.x, -d.z)
	cam.rotation.x = asin(d.y)


func press_interact() -> void:
	var e := InputEventAction.new()
	e.action = &"interact"
	e.pressed = true
	root.push_input(e)
	await frames(2)
	e = e.duplicate()
	e.pressed = false
	root.push_input(e)


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	change_scene_to_file("res://scenes/present_honey.tscn")
	await frames(20)
	var main := current_scene
	check(main != null and main.name == "PresentHoney", "scene loaded")
	var beat := main.get_node("Beat")
	var player: CharacterBody3D = main.get_node("Player")
	var interactor: Interactor = main.get_node("Player/Camera3D/Interactor")
	var talk: Interactable = beat.get_node("Talk")
	var girl: Node3D = main.get_node("Daughter")
	check(main.get_node_or_null("House/Neglect") == null, "no dust or debris in the mended house")
	check(not main.get_node("House/Doors/FrontDoor").locked, "front door unlocked")
	check(not girl.visible, "the girl isn't there yet")
	check(not talk.enabled, "can't talk before the call")

	check(await until(func() -> bool: return beat._ringing, 15.0), "the phone rings")
	check((beat.get_node("Ring") as AudioStreamPlayer).playing, "ring sound plays")
	await press_interact()
	await frames(5)
	check(not beat._ringing and player.input_locked, "answered: on the phone, standing still")
	for i in 6:  # debug: Space skips each line of the call
		var k := InputEventKey.new()
		k.keycode = KEY_SPACE
		k.pressed = true
		root.push_input(k)
		await frames(3)
	check(await until(func() -> bool: return talk.enabled, 2.0), "Space skipped the call's lines")
	check(await until(func() -> bool: return talk.enabled, 60.0), "after the call the grandparents can be talked to")
	check(not player.input_locked, "control back after the call")

	player.global_position = Vector3(3.1, 0.0, 14.2)
	await frames(10)
	aim(player, talk.global_position)
	await frames(10)
	check(interactor.target == talk, "grandparents targeted from the yard")
	await press_interact()
	await frames(5)
	check(player.input_locked, "talking: control locked")
	check(await until(func() -> bool: return girl.visible, 60.0), "the girl appears")
	check(await until(func() -> bool: return beat._following, 60.0), "she runs off and the player can follow")
	check(not player.input_locked, "control back to follow her")
	check(await until(func() -> bool: return main.get_node_or_null("Daughter") == null, 20.0), "she is gone once in the living room")

	player.global_position = Vector3(-3.0, 0.0, 3.0)
	await frames(10)
	check(not beat._following, "entering the living room ends the chase")
	print("\n%d failure(s)" % fails)
	quit(fails)
