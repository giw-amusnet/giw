extends SceneTree
## The opening at the house, played through: the gate, the locked door, wiping the window, the pull into
## Senna's memory, then 2008 after it (locked route, the side window); also the lane, the car, the trees and
## the window grime. Prints PASS/FAIL lines and exits with the number of failures (~1 minute).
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
	var eye := player.global_position + Vector3(0, 1.6, 0)
	var d := (eye_target - eye).normalized()
	player.rotation.y = atan2(-d.x, -d.z)
	cam.rotation.x = asin(d.y)


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var era := root.get_node_or_null("Era")
	check(era != null, "Era autoload present")
	change_scene_to_file("res://scenes/main.tscn")
	await frames(20)
	var main := current_scene
	check(main != null and main.name == "Main", "main scene loaded")
	check(get_nodes_in_group("era_then").is_empty(), "no past-only nodes left in the present (%d)" % get_nodes_in_group("era_then").size())
	check(not get_nodes_in_group("era_now").is_empty(), "present-only nodes exist")
	check(main.get_node_or_null("House/Neglect/Decay") != null, "ground floor decay is in")
	check(main.get_node_or_null("House/Exterior/Now/Trees") != null, "exterior trees are in")
	var lights := 0
	for l in main.find_children("*", "OmniLight3D", true, false):
		lights += 1
	check(lights == 0, "no light sources in the house (%d)" % lights)
	var player: CharacterBody3D = main.get_node("Player")
	var interactor: Interactor = main.get_node("Player/Camera3D/Interactor")
	var door := get_first_node_in_group("intro_door") as Interactable
	var photo_root := get_first_node_in_group("intro_photo") as Node3D
	var photo := photo_root.find_child("Interactable", true, false) as Interactable
	check(door != null and photo != null, "door and photo found")
	check(not photo.enabled, "photo not focusable before the door")
	var dust := get_first_node_in_group("intro_window") as WindowDust
	check(dust != null and not dust.use.enabled, "living-room window grime found, not wipeable before the door")
	var grime := main.get_node("House/Exterior/Now/WindowGrime")
	var outward := 0
	for g: Node3D in grime.get_children():
		var flat := Vector3(g.global_position.x, 0, g.global_position.z)
		if g.global_basis.z.dot(flat.normalized()) > 0.6:
			outward += 1
	check(grime.get_child_count() == 15 and outward == 15, "grime on the 15 other panes (3 broken), facing out (%d/%d)" % [outward, grime.get_child_count()])
	check(grime.find_children("*", "Area3D", true, false).is_empty(), "only the living-room window can be wiped")
	check(dust.global_position.distance_to(Vector3(-4.25, 1.5, 6.0)) < 0.05, "the wipeable grime is on the boarded living-room window (%s)" % dust.global_position)
	var grass := load("res://assets/audio/footsteps/steps_grass.tres")
	var wood := load("res://assets/audio/footsteps/steps_wood.tres")
	var concrete := load("res://assets/audio/footsteps/steps_concrete.tres")
	for tree: Node3D in main.get_node("House/Exterior/Now/Trees").get_children():
		var p := tree.global_position
		check(absf(p.z - 22.5) > 2.1 or absf(p.x) > 45.0, "%s is off the lane (%s)" % [tree.name, p])
		var lc := (main.get_node("House/Exterior/Now/Car") as Node3D).to_local(p)
		check(not (absf(lc.x) < 2.4 and absf(lc.z) < 1.3), "%s is not in the car" % tree.name)
	var car := main.get_node_or_null("House/Exterior/Now/Car") as Node3D
	check(car != null and car.global_position.z > 21.0, "the car is parked on the lane behind the gate")
	check(main.get_node_or_null("House/Exterior/Lane/Road") != null, "the lane is there")
	var stone := main.get_node_or_null("House/Exterior/Now/LooseStone") as Interactable
	check(stone != null and not stone.enabled, "the loose stone lies by the path from the start, not usable yet")
	check(main.get_node_or_null("House/Exterior/DoorPanel") == null, "no fixed door panel in front of the real door")

	# standing on the ground at spawn, by the gate
	await frames(60)
	check(absf(player.global_position.y - (-0.15)) < 0.08, "player stands on the yard (y=%.3f)" % player.global_position.y)
	check(player.global_position.z > 17.5 and absf(player.global_position.x) < 1.0, "spawns by the gate (%s)" % player.global_position)
	check(player.call("_floor_sound") == grass, "footsteps: grass in the yard")
	player.global_position = Vector3(0, -0.1, 10.8)
	await frames(10)

	# walk forward onto the porch: should climb the step ramp
	player.rotation.y = 0.0
	Input.action_press("move_forward")
	await frames(150)
	Input.action_release("move_forward")
	check(player.global_position.z < 8.0 and player.global_position.y > -0.03, "walked up onto the porch (pos=%s)" % player.global_position)
	check(player.global_position.z > 6.1, "the door stops the player (z=%.2f)" % player.global_position.z)
	check(player.call("_floor_sound") == wood, "footsteps: wood on the porch")
	var on_porch := player.global_position
	player.global_position = Vector3(3.0, -0.1, 21.2)
	await frames(10)
	check(player.call("_floor_sound") == concrete, "footsteps: gravel on the lane")
	player.global_position = on_porch
	await frames(10)

	# look at the door
	aim(player, Vector3(0, 1.1, 6.0))
	await frames(5)
	check(interactor.target == door, "door is targeted from the porch")
	photo_root.get_tree()  # keep reference alive
	door.press()
	await frames(2)
	var hud := main.get_node("HUD")
	check((hud.get_node("Subtitle") as Label).text.begins_with("It's locked"), "door says it's locked")
	check(not photo.enabled and dust.use.enabled, "after the door the window can be wiped, the photo not yet")

	# to the boarded living-room window: first the grime on the glass between the boards is in the way
	player.global_position = Vector3(-4.25, -0.1, 7.0)
	await frames(10)
	var photo_center := photo_root.global_position
	aim(player, photo_center)
	await frames(5)
	check(interactor.target == dust.use, "the living-room window's grime is targeted (target=%s)" % interactor.target)
	check(dust.use.prompt == "Wipe the dust", "wipe prompt text")
	Input.action_press("interact")
	await create_timer(1.0).timeout
	Input.action_release("interact")
	await create_timer(0.6).timeout
	var part: float = dust.get_instance_shader_parameter(&"clean")
	check(part > 0.3 and dust.use.progress < part, "half a wipe stays wiped while progress drains (clean=%.2f progress=%.2f)" % [part, dust.use.progress])
	Input.action_press("interact")
	await create_timer(2.6).timeout
	Input.action_release("interact")
	check(not dust.use.enabled and photo.enabled, "window wiped: photo becomes focusable")
	check((hud.get_node("Subtitle") as Label).text.begins_with("There's a portrait"), "wiped line shows")
	await frames(5)
	check(interactor.target == photo, "the portrait is targeted through the gap in the boards (target=%s)" % interactor.target)

	# a short hold, then let go: progress rises then drains
	Input.action_press("interact")
	await create_timer(1.0).timeout
	var mid := photo.progress
	check(mid > 0.2 and mid < 0.5, "progress rises while holding (%.2f)" % mid)
	var cam: Camera3D = player.get_node("Camera3D")
	check(cam.fov < 70.0, "camera zooms in while holding (fov=%.1f)" % cam.fov)
	Input.action_release("interact")
	await create_timer(0.8).timeout
	check(photo.progress < mid * 0.2, "progress drains after letting go (%.2f)" % photo.progress)

	# full hold: pulled into the memory
	Input.action_press("interact")
	await create_timer(3.3).timeout
	check(not photo.enabled and player.input_locked, "hold completes, player locked for the pull")
	Input.action_release("interact")
	await create_timer(1.2).timeout
	var fade := hud.get_node("Fade") as ColorRect
	check(fade.color.a > 0.99, "screen is black after the pull")
	await create_timer(0.9).timeout
	check(current_scene != null and current_scene.name == "Memory1977", "moved on to Senna's memory (%s)" % (current_scene.name if current_scene else "none"))
	check(era.current == 1, "era is now THEN")
	var then_tree := current_scene.get_node_or_null("House/Exterior/Then/Dressing/Trees/BareTree11") as Node3D
	check(then_tree != null and absf(then_tree.global_position.z - 22.3) > 2.0, "1977: no tree beside the departing car's path")
	await frames(10)

	# back in the present, locked route: the wiped window stays wiped; breaking the side window takes its grime too
	var story := root.get_node("Story")
	story.memory_done = true
	story.door_locked = true
	era.current = 0
	change_scene_to_file("res://scenes/main.tscn")
	await frames(20)
	main = current_scene
	dust = get_first_node_in_group("intro_window") as WindowDust
	check(dust.get_instance_shader_parameter(&"clean") == 1.0 and not dust.use.enabled, "after the memory the living-room window is still wiped")
	var ret := main.get_node("Return")
	ret.set("_has_stone", true)
	ret.call("_on_window")
	await frames(3)
	check(main.get_node_or_null("House/Structure/WindowGlass/Glass") == null and main.get_node_or_null("House/Exterior/Now/WindowGrime/Glass") == null, "the side window breaks, glass and grime gone")
	await create_timer(2.0).timeout
	print("DONE fails=%d" % fails)
	quit(fails)
