extends SceneTree
## The second visit, played through (Story_Script.md, S06.3 to S08): from Grandma's present, the first look at the
## portrait and the touch on Grandpa's figure; 9 June 2001 as Danny: the portrait won't take him back early, the bird
## on the bottom shelf, showing it to Grandpa, the bench, holding the wing, Henry's phone call, the clamp, the plan for
## tomorrow; then the portrait back to a present where Grandpa is alive. Also checks every line has its voice clip.
## Prints PASS/FAIL lines and exits with the number of failures (~1.5 minutes).
## Run: godot --headless --path . -s res://scripts/tests/test_memory_grandpa.gd

var fails := 0

## Sample Danny's posed clothing and fingers during both shelf pickups and both
## placements. The long clamp must also clear the front rail as it turns flat.
class BenchClearance:
	const PosedMesh = preload("res://scripts/tests/child_hug_clearance.gd").PosedMesh
	var skins := []
	var solids: Array[AABB] = []
	var workshop_from_world: Transform3D
	var ticks := 0
	var samples := 0
	var deepest := 0.0
	var lowest := INF
	var max_wrist_bend := 0.0

	func _init(memory: Node3D) -> void:
		workshop_from_world = memory.get_node("Workshop").global_transform.affine_inverse()
		for part: CSGBox3D in memory.get_node("House/Exterior/Shed/Workbench/Frame").get_children():
			solids.append(workshop_from_world * part.global_transform * AABB(-part.size * 0.5, part.size))
		for mesh: MeshInstance3D in memory._body.find_children("*", "MeshInstance3D", true, false):
			if mesh.skin and mesh.is_visible_in_tree():
				skins.append(PosedMesh.new(mesh))
		var rig: Skeleton3D = memory._body.find_child("GeneralSkeleton", true, false)
		rig.skeleton_updated.connect(_sample.bind(memory))

	func _sample(memory: Node3D) -> void:
		ticks += 1
		if ticks % 4 or not is_instance_valid(memory._reach) or not memory._body.is_visible_in_tree():
			return
		samples += 1
		if memory._reach.influence > 0.98:
			var rig: Skeleton3D = memory._reach.get_skeleton()
			var elbow := rig.get_bone_global_pose(rig.find_bone("RightLowerArm")).origin
			var wrist := rig.get_bone_global_pose(rig.find_bone("RightHand")).origin
			var knuckle := rig.get_bone_global_pose(rig.find_bone("RightMiddleProximal")).origin
			max_wrist_bend = maxf(max_wrist_bend, (wrist - elbow).angle_to(knuckle - wrist))
		var front := solids[0].end.z
		for skin in skins:
			skin.update()
			for vertex: Vector3 in skin.posed:
				var point := workshop_from_world * vertex
				if point.z <= front:
					_measure(point)
		if memory._clamp._carrier != null:
			for part in memory._clamp.get_children():
				if part is CSGBox3D or part is CSGCylinder3D:
					for corner in 8:
						var point: Vector3 = workshop_from_world * part.to_global(part.get_aabb().get_endpoint(corner))
						lowest = minf(lowest, point.y)
						_measure(point)

	func _measure(point: Vector3) -> void:
		for box in solids:
			if box.has_point(point):
				var inset := (box.end - point).min(point - box.position)
				deepest = maxf(deepest, inset[inset.min_axis_index()])


func check(cond: bool, what: String) -> void:
	print(("PASS  " if cond else "FAIL  ") + what)
	if not cond:
		fails += 1


func frames(n: int) -> void:
	for i in n:
		await physics_frame


func subtitle() -> String:
	return (current_scene.get_node("HUD/Subtitle") as Label).text


func wait_scene(name: String, max_frames := 1200) -> bool:
	for i in max_frames:
		if current_scene != null and current_scene.name == name:
			await frames(5)
			return true
		await process_frame
	return false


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


## Stands Danny at `at` and turns the third-person camera to look at `target`, as the player would.
func aim(player: CharacterBody3D, at: Vector3, target: Vector3) -> void:
	player.global_position = at
	await frames(5)
	var pivot: Node3D = player.get_node("CameraPivot")
	var cam: Camera3D = player.find_child("ThirdPersonCamera", true, false)
	for i in 12:  # allow the spring arm to settle between the workbench and the sloping hut wall
		var d := (target - cam.global_position).normalized()
		var off := -cam.global_basis.z
		pivot.rotation.y += atan2(-d.x, -d.z) - atan2(-off.x, -off.z)
		pivot.rotation.x = clampf(pivot.rotation.x + asin(d.y) - asin(off.y), -1.2, 0.6)
		await frames(6)


func press_e() -> void:
	for down in [true, false]:
		var key := InputEventKey.new()
		key.physical_keycode = KEY_E
		key.keycode = KEY_E
		key.pressed = down
		root.push_input(key)


## Verify the live ray from both sides; --west uses the western approach for the actual press.
func use_from_aisles(player: CharacterBody3D, target: Interactable, point: Vector3,
		west: Vector3, east: Vector3) -> void:
	var positions := [west, east]
	if OS.get_cmdline_user_args().has("west"):
		positions.reverse()
	var interactor: Interactor = player.find_child("Interactor", true, false)
	for at: Vector3 in positions:
		await aim(player, at, point)
		check(interactor.target == target, "%s is reachable from the %s aisle" % [
			target.prompt, "west" if at == west else "east"])
	await press_e()


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var story := root.get_node("Story")
	var era := root.get_node("Era")
	story.door_unlocked = true
	story.grandma_saved = true
	story.reunited = true  # he has sat with Grandma
	change_scene_to_file("res://scenes/present_garden.tscn")
	check(await wait_scene("PresentGarden"), "Grandma's present loads")
	var portrait := get_first_node_in_group("family_portrait") as FamilyPortrait
	var look := portrait.get_node_or_null("AfterLook") as Thought
	check(look != null and look.enabled, "the portrait gives a first look (reunion.gd)")
	check(portrait.use.enabled and portrait.use.prompt == "Touch Grandpa's photograph", "behind it, Grandpa's figure can be touched")
	look.press()
	await frames(3)
	check(not look.enabled, "looked once: the look steps aside")
	portrait.use.press()
	check(await wait_scene("MemoryGrandpa"), "touching it goes into 9 June 2001")
	var main := current_scene
	var clearance := BenchClearance.new(main)
	check(era.current == 1, "the past")
	var player: CharacterBody3D = main.get_node("Player")
	var arthur: Node3D = main.get_node("Arthur")
	var talk: Interactable = main.get_node("Arthur/Talk")
	var workshop: Node3D = main.get_node("Workshop")
	var bird: Node3D = workshop.get_node("Bird")
	check(main.restorations == 1 and main.has_node("House/Exterior/Yard/Terrain/Collision"), "the June memory uses the grandmother stage terrain")
	check(main.has_node("House/Garden/FrontGarden") and main.find_children("PottingBench", "", true, false).size() == 1, "the restored May planting and its shared furniture remain")
	var garden := main.get_node("House/RestoredGarden")
	check(garden.scene_file_path == "res://scenes/props/grandmother_lunchtime.tscn" and main.get_node("House/WorldEnvironment").environment == garden.garden_environment, "June uses the planted map's sky and lighting")
	check(garden.get_node("EveningSun").is_visible_in_tree() and not main.has_node("House/Exterior/Then/Dressing/Sun"), "only the planted map lights the garden")
	check(garden.get_node("Trees").is_visible_in_tree() and garden.get_node("Grass").is_visible_in_tree() and not main.has_node("House/Exterior/Then/Dressing/SpringLawn"), "June keeps the planted map's trees and grass")
	check(workshop.global_transform.is_equal_approx(main.get_node("House/Exterior/Shed").global_transform), "the workshop interaction points follow the shed on the terrain")
	var stage: VoicedStage = main.get_node("Stage")
	portrait = get_first_node_in_group("family_portrait") as FamilyPortrait
	check(portrait.colour_of(FamilyPortrait.Part.ELEANOR) > 0.99 and is_zero_approx(portrait.colour_of(FamilyPortrait.Part.ARTHUR)), "the portrait: Grandma in colour, Grandpa still grey")
	check(era.current == 1 and main.has_node("House/Neglect/IndoorAmbient") and main.has_node("House/Exterior/Now/WindowDamage"), "the workshop memory keeps the planted stage’s light and unrepaired house")
	check(player.get("view") == 1, "Danny, in third person")
	check(SitPose.on(arthur).influence > 0.99, "Grandpa sits on his stool in the shed")
	check(not (main.get_node("House/Exterior/Shed/Workbench/UnfinishedBird") as Node3D).visible, "the bird isn't on the bench yet")
	var silent: Array[String] = []
	var lines: Array = [main.PLANTING, main.CALENDAR, main.TAKE_BIRD, main.HOLD_IT, main.LET_GO, main.TOMORROW, main.LOOK_AROUND,
		main.HINT_BIRD, main.HINT_CLAMP, main.GLUE_DRY, main.TOO_EARLY, main.CLAMP_TAKE]
	for text: String in lines + main.GREETING + main.SHOW_BIRD + main.MENDED + main.PHONE_CALL + main.CLAMPED:
		if text != "" and not stage.has_voice(text):
			silent.append(text)
	check(silent.is_empty(), "every line of S07 and S08 has its voice clip %s" % [silent])

	portrait.use.press()
	await frames(5)
	check(current_scene == main and subtitle() == main.TOO_EARLY, "the portrait too early: there's something to do with him first")
	check(not story.grandpa_saved, "touching the portrait early leaves the exterior worn")
	talk.press()
	await frames(5)
	check(subtitle() == main.LOOK_AROUND, "Grandpa before the bird: have a look around")
	var interactor: Interactor = player.find_child("Interactor", true, false)
	var bird_take: Interactable = main.get_node("Workshop/Bird/Take")
	# Cross the threshold from the terrain onto the workshop floor using Danny's movement.
	player.global_position = workshop.to_global(Vector3(0, 0.16, 2.1))
	player.get_node("CameraPivot").global_rotation.y = workshop.global_rotation.y
	await frames(5)
	Input.action_press(&"move_forward")
	var inside := await until(func() -> bool: return workshop.to_local(player.global_position).z < 0.9, 4.0)
	Input.action_release(&"move_forward")
	check(inside and absf(workshop.to_local(player.global_position).y) < 0.12, "Danny can walk into the open hut from the terrain")
	check(await until(func() -> bool: return main._greeted, 3.0), "in the shed doorway: Grandpa? / In here, Danny.")
	check(await skip_until(func() -> bool: return not main._busy, 20.0), "greeted")
	var west := workshop.to_global(Vector3(-0.42, 0.024, 0.60))
	var east := workshop.to_global(Vector3(0.60, 0.024, 0.35))
	await use_from_aisles(player, bird_take, bird.global_position + Vector3.UP * 0.05, west, east)
	check(await until(func() -> bool: return main.beat == main.Beat.SHOW and not player.input_locked, 12.0), "Danny finishes lifting the bird and regains control")
	check(bird.global_position.distance_to(player.global_position) < 1.2, "and carries it")
	await use_from_aisles(player, talk, talk.get_node("Shape").global_position, west, east)
	await frames(5)
	check(player.input_locked, "showing him the bird: a staged moment")
	var place: Interactable = main.get_node("Workshop/Place")
	check(await skip_until(func() -> bool: return place.enabled and not player.input_locked, 40.0), "he gets up and makes room at the bench")
	check(SitPose.on(arthur).influence < 0.01, "Grandpa is on his feet")
	var play_camera: Camera3D = root.get_camera_3d()
	await aim(player, east, place.global_position)
	check(interactor.target == place, "the cleared space on the workbench can be reached from the aisle")
	await press_e()
	var hold: Interactable = main.get_node("Workshop/Hold")
	var gesture: Gesture = main.get_node("Gesture")
	check(await skip_until(func() -> bool: return gesture.active, 30.0), "Grandpa invites Danny to fit the loose wing")
	check(subtitle() == main.LINE_UP, "Grandpa asks for alignment while the loose wing is in Danny's control")
	check(bird.global_position.distance_to(workshop.get_node("Marks/BirdOnBench").global_position) < 0.01, "on the bench")
	var wing: Node3D = bird.get_node("Wing")
	var joint: Node3D = bird.get_node("WingMended")
	var repair_cam: Camera3D = main.get_node("Workshop/RepairCamera")
	check(root.get_camera_3d() == repair_cam and not main._body.visible and player.input_locked, "the close-up gives the repair the full frame")
	check(repair_cam.is_position_in_frustum(wing.global_position) and repair_cam.is_position_in_frustum(joint.global_position), "the loose piece and its peg are both in view")
	var loose_start := wing.position
	Input.action_press(&"interact")
	await create_timer(2.2).timeout
	Input.action_release(&"interact")
	check(not hold.enabled and wing.position.is_equal_approx(loose_start), "holding still cannot fit a misplaced wing")
	Input.action_press(&"move_left")
	await frames(6)
	Input.action_release(&"move_left")
	check(wing.position.x < loose_start.x - 0.008, "movement keys slide the wing across the bench")
	var mouse := InputEventMouseMotion.new()
	mouse.screen_relative = Vector2(0.5 - gesture.hand.x, -0.15) / gesture.sensitivity
	root.push_input(mouse)
	await frames(3)
	check(absf(wing.position.x - joint.position.x) < 0.002 and wing.position.z < loose_start.z - 0.01, "the mouse can line up the peg hole")
	Input.action_press(&"move_forward")
	check(await until(func() -> bool: return hold.enabled, 2.0), "the wing seats when it reaches the joint")
	Input.action_release(&"move_forward")
	check(wing.transform.is_equal_approx(joint.transform), "the fitted wing follows the slope of the joint")
	check(subtitle() == main.FITTED, "Grandpa acknowledges the wing when the peg lines up")
	Input.action_press(&"interact")
	await create_timer(0.8).timeout
	check(hold.progress > 0.30 and main._fit_meter.visible, "holding the joint seats the peg and shows progress")
	Input.action_release(&"interact")
	await frames(20)
	check(hold.enabled and is_zero_approx(hold.progress) and wing.transform.is_equal_approx(joint.transform), "letting go early preserves the fit for another try")
	var button := InputEventMouseButton.new()
	button.button_index = MOUSE_BUTTON_LEFT
	button.pressed = true
	Input.parse_input_event(button)
	check(await until(func() -> bool: return not hold.enabled, 4.0), "a two-second mouse hold sets the wing")
	button = button.duplicate()
	button.pressed = false
	Input.parse_input_event(button)

	var clamp_take: Interactable = main.get_node("Workshop/Clamp/Take")
	var phone: Node3D = main.get_node("Workshop/Phone")
	var answer: Interactable = phone.get_node("Answer")
	var lamp: Node3D = phone.get_node("Panel/SpeakerLight")
	var ring: AudioStreamPlayer3D = phone.get_node("Ring")
	check(await skip_until(func() -> bool: return answer.enabled and ring.playing, 30.0), "the workshop phone rings after the bird is repaired")
	check(root.get_camera_3d() == play_camera and main._body.visible and not gesture.active and not main._fit_meter.visible, "Danny and his play camera return after the repair")
	check(main.get_node_or_null("Workshop/HenryChair") == null and not clamp_take.enabled, "the chair stays with Henry, and the clamp waits until Grandpa asks")
	var phone_at := workshop.to_global(Vector3(phone.position.x, 0.024, phone.position.z + 0.66))
	await aim(player, phone_at, answer.global_position + Vector3.UP * 0.09)
	check(interactor.target == answer, "Danny can reach the ringing speakerphone from the aisle")
	await press_e()
	await frames(3)
	check(not ring.playing and not answer.enabled and lamp.visible and subtitle() == main.PHONE_CALL[0], "answering stops the ring and Henry speaks through the lit speakerphone")
	check(root.get_camera_3d() == repair_cam and repair_cam.is_position_in_frustum(lamp.global_position) and not main._body.visible, "Danny does not obscure the view of the phone answering")
	check(stage.voice.bus == &"Telephone" and AudioServer.get_bus_send(AudioServer.get_bus_index(&"Telephone")) == &"Dialogue", "Henry's telephone voice uses the dialogue mix")
	check(await skip_until(func() -> bool: return subtitle() == main.PHONE_CALL[1], 5.0) and stage.voice.bus == &"Dialogue", "Grandpa answers in the room")
	check(root.get_camera_3d() == play_camera and main._body.visible, "the conversation returns to Grandpa and Danny")
	check(await skip_until(func() -> bool: return "Bring Audrey over tomorrow" in subtitle(), 45.0), "Arthur invites Henry and Audrey over tomorrow to work on the chair")
	check(await skip_until(func() -> bool: return clamp_take.enabled and not player.input_locked, 45.0), "the call ends and Grandpa asks Danny to set out the clamp")
	check(not lamp.visible and stage.bus == &"Dialogue", "the phone hangs up before the clamp handoff")
	await aim(player, workshop.to_global(Vector3(-0.4, 0.024, 0.9)), main.get_node("Workshop/Calendar").global_position)
	check(interactor.target == main.get_node("Workshop/Calendar/Look"), "the calendar by the door can be read")
	portrait.use.press()
	await frames(5)
	check(subtitle() == main.TOO_EARLY, "the portrait waits until the clamp is ready for tomorrow")
	var clamp: Node3D = main.get_node("Workshop/Clamp")
	await use_from_aisles(player, clamp_take, clamp.global_position + Vector3.UP * 0.05,
		workshop.to_global(Vector3(-0.12, 0.024, 1.15)), east)
	check(await until(func() -> bool: return main.beat == main.Beat.PASS and not player.input_locked, 12.0), "Danny finishes lifting the clamp and regains control")
	check(talk.prompt == "Set the clamp on Grandpa's bench", "he takes the clamp to set it out")
	await use_from_aisles(player, talk, talk.get_node("Shape").global_position, west, east)
	check(await skip_until(func() -> bool: return main.beat == main.Beat.RETURN and not main._busy, 60.0), "the plan for tomorrow is made")
	var ready: Node3D = workshop.get_node("Marks/ClampOnBench")
	check(clamp.global_transform.is_equal_approx(ready.global_transform), "the clamp is waiting on the bench when Danny leaves")
	check(clearance.samples >= 80 and clearance.deepest < 0.003, "Danny and the clamp clear the workbench through both pickups and placements")
	check(clearance.max_wrist_bend < deg_to_rad(55.0), "Danny lifts from his elbow with his wrist aligned to his forearm")
	check(clearance.lowest >= workshop.get_node("Marks/DannyClamp").position.y - 0.003, "the carried clamp stays above the workshop floor")
	check(portrait.use.prompt == "Touch Grandpa's face in the portrait", "and the portrait calls him back")
	talk.press()
	await frames(5)
	check(subtitle() == main.GLUE_DRY, "Grandpa afterwards: we'll let the glue dry")

	portrait.use.press()
	check(await skip_until(func() -> bool: return current_scene != null and current_scene.name == "PresentHoney", 30.0), "the touch takes him back to 2026")
	await frames(10)
	check(era.current == 0, "the present")
	portrait = get_first_node_in_group("family_portrait") as FamilyPortrait
	check(await until(func() -> bool: return portrait.colour_of(FamilyPortrait.Part.ARTHUR) > 0.99, 15.0), "Grandpa's part of the portrait fills with colour")
	check(story.grandma_saved and story.grandpa_saved, "the garden and the workshop memory both survive the return")
	check(current_scene.get("restorations") == 3, "Daniel returns to the garden and repaired exterior")
	print("\n%d failure(s)" % fails)
	quit(fails)
