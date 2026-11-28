extends SceneTree
## The third visit, played through (Story_Script.md, S11 to S14), with the mouse doing what Danny's hands do: the
## argument heard from the stairs (muffled below, a creak if he hurries), cutting Grandma's cosmos, the jar, tracing
## the note, setting the jar down, hiding from Mom and watching her find it, bed; then the cake: handing her the
## right things (and a wrong one), the eggs, stirring through their talk, the icing and the bit he missed, the cake
## to the table; Dad home, the run and the hug, holding on to both of them, and the size of his piece.
## Also checks every line has its voice clip. Prints PASS/FAIL lines and exits with the number of failures (~2 min).
## Run: godot --headless --path . -s res://scripts/tests/test_past_august.gd

const ChildHugClearance = preload("res://scripts/tests/child_hug_clearance.gd")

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


func check_hug_contacts(people: Array, danny: Node3D) -> void:
	var child_rig: Skeleton3D = danny.find_child("GeneralSkeleton", true, false)
	var cradle := false
	for who: Node3D in people:
		var rig: Skeleton3D = who.find_child("GeneralSkeleton", true, false)
		await rig.skeleton_updated
		var settled := 0
		for grip in rig.get_children():
			if not grip is HandGrip or not grip.wrist_frame:
				continue
			var arm := grip.wrist_frame.get_parent() as Hug.Arm
			if not arm:
				continue
			var side := "Left" if grip._wrist == rig.find_bone("LeftHand") else "Right"
			var shoulder := Hug.bone_at(rig, side + "UpperArm")
			var elbow := Hug.bone_at(rig, side + "LowerArm")
			var hand := Hug.bone_at(rig, side + "Hand")
			var bend := (shoulder - elbow).angle_to(hand - elbow)
			if hand.distance_to(arm.hand.global_position) < 0.025 and bend < deg_to_rad(157.0):
				settled += 1
			if arm.get_parent() == child_rig and arm.bone_name == "Head" and elbow.y < shoulder.y:
				cradle = true
		check(settled == 2, "%s keeps both hands in contact with softly bent arms" % who.name)
	check(cradle, "Dad cradles the back of Danny's head with his elbow lowered")


func watch_hug_clearance(child: Node3D, parents: Array, samples: int, label: String) -> void:
	var adults: Array[MeshInstance3D] = []
	for who: Node3D in parents:
		var clothes := "Bram_male_casualsuit05_export" if who.name == &"Thomas" else "Sive_female_elegantsuit01_export"
		var skin := "Bram_export" if who.name == &"Thomas" else "Sive_export"
		adults.append(who.find_child(clothes, true, false))
		adults.append(who.find_child(skin, true, false))
	var clearance := ChildHugClearance.new([
		child.find_child("Ansel_male_casualsuit03_export", true, false),
		child.find_child("Ansel_export", true, false),
		child.find_child("Hair", true, false),
	], adults)
	var depth := 0.0
	var deepest_pair := ""
	for i in samples:
		await clearance.capture(self)
		var hits := clearance.sample(6)
		for pair: String in hits:
			if hits[pair] > depth:
				depth = hits[pair]
				deepest_pair = pair
		await frames(2)
	var contact := " at " + deepest_pair if deepest_pair else ""
	check(depth <= 0.006, "%s: Danny clears both skin and clothing (%.1f mm%s)" % [label, depth * 1000.0, contact])


## Check the skinned pads against the item during the lift, tilt and set-down.
## Surface distances are in local metres; the egg's own scale makes it oval.
func watch_counter_contact(prop: Node3D, kind: String, wrist_parent: Node3D, claire: Node3D) -> void:
	var skin := ChildHugClearance.PosedMesh.new(claire.find_child("Sive_export", true, false))
	var picked_from := prop.global_position
	var premature_motion := 0.0
	if not await until(func() -> bool: return wrist_parent.has_node("MomsHand"), 8.0):
		check(false, "Mom reaches the %s" % kind)
		return
	var hand = wrist_parent.get_node("MomsHand")
	var gap := 0.0
	var depth := 0.0
	var samples := 0
	while is_instance_valid(hand) and is_instance_valid(hand.reach):
		await skin.rig.skeleton_updated
		if not is_instance_valid(hand) or not is_instance_valid(hand.reach):
			break
		if samples == 0 and hand.grip.influence < 0.98 and kind not in ["icing", "bowl"]:
			premature_motion = maxf(premature_motion, prop.global_position.distance_to(picked_from))
		if hand.reach.influence > 0.995 and hand.grip.influence > 0.995:
			skin.update()
			var pads := {"Hand": INF, "Thumb": INF, "Finger": INF}
			for i in range(0, skin.posed.size(), 2):
				if skin.sections[i] != "RightHand":
					continue
				var bone := skin.joints[i]
				var pad := "Hand" if bone == "RightHand" else ("Thumb" if "Thumb" in bone else "Finger")
				if kind in ["shell", "icing"] and pad == "Finger" and "Index" not in bone:
					continue
				var v := prop.to_local(skin.posed[i])
				var d: float
				if kind == "shell":
					var box: Vector3 = v.abs() - (prop as CSGBox3D).size * 0.5
					d = box.max(Vector3.ZERO).length() + minf(box[box.max_axis_index()], 0.0)
				elif kind == "egg":
					d = v.length() - (prop as CSGSphere3D).radius
				elif kind == "icing":
					d = v.length()
				else:
					var shape: CSGCylinder3D = prop.get_node("Shape/Outside" if kind == "bowl" else "Jar")
					var radial := Vector2(v.x, v.z).length()
					var distances := Vector2(radial - shape.radius, absf(v.y - shape.position.y) - shape.height * 0.5)
					if kind == "bowl":
						distances.x = maxf(distances.x, (prop.get_node("Shape/Inside") as CSGCylinder3D).radius - radial)
					d = distances.max(Vector2.ZERO).length() + minf(maxf(distances.x, distances.y), 0.0)
				pads[pad] = minf(pads[pad], d)
				depth = maxf(depth, -d)
			var touch: float = pads.Finger if kind == "icing" else maxf(pads.Finger, pads.Thumb)
			if kind in ["salt", "flour", "sugar", "bowl"]:
				touch = maxf(touch, pads.Hand)
			gap = maxf(gap, touch)
			samples += 1
		await frames(4)
	check(samples > 0 and premature_motion < 0.001 and gap < (0.024 if kind == "icing" else 0.009) and depth < 0.005,
		"Mom's fingers %s the %s (%d samples, %.1f mm gap, %.1f mm deepest contact)" % [
			"point to" if kind == "icing" else "hold", kind, samples, 1000.0 * gap, 1000.0 * depth])


func subtitle() -> String:
	return (current_scene.get_node("HUD/Subtitle") as Label).text


func check_serving_hand(knife: Node3D, mom: Node3D) -> void:
	var wrist := knife.get_node("ServingWrist") as Node3D
	var handle := knife.get_node("Handle") as CSGBox3D
	var skin := ChildHugClearance.PosedMesh.new(mom.find_child("Sive_export", true, false))
	var rig := skin.rig
	var hand := PackedInt32Array()
	for i in range(0, skin.joints.size(), 2):
		if skin.sections[i] == "RightHand":
			hand.append(i)
	var offsets := 0.0
	var pad_gap := 0.0
	var frames_checked := 0
	while is_instance_valid(wrist) and not wrist.top_level:
		await rig.skeleton_updated
		if wrist.top_level:
			break
		offsets = maxf(offsets, Hug.bone_at(rig, "RightHand").distance_to(wrist.global_position))
		skin.update()
		var pads := {}
		var local := handle.global_transform.affine_inverse()
		for i in hand:
			var joint := skin.joints[i]
			if joint in ["RightHand", "RightThumbDistal", "RightIndexDistal", "RightMiddleDistal"]:
				var outside: Vector3 = ((local * skin.posed[i]).abs() - handle.size * 0.5).max(Vector3.ZERO)
				pads[joint] = minf(pads.get(joint, INF), outside.length())
		for gap: float in pads.values():
			pad_gap = maxf(pad_gap, gap)
		frames_checked += 1
		await create_timer(0.08).timeout
	check(frames_checked >= 20 and offsets < 0.008 and pad_gap < 0.008,
		"Mom holds the handle with her palm, fingers and thumb while aiming, slicing and serving (%.1f mm)" % [pad_gap * 1000.0])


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


## Send a real downward mouse stroke at the requested speed. Gesture smooths
## single-frame motion at about thirteen work-area widths per second.
func flick(peak: float) -> void:
	Input.action_press(&"interact")
	await process_frame
	await process_frame
	mouse(Vector2(0, peak / (13.0 * gesture.sensitivity)))
	# Gesture samples mouse motion on rendered frames. Several physics ticks
	# can occur before a single sample in the accelerated story playthrough.
	await process_frame
	await process_frame
	Input.action_release(&"interact")
	await create_timer(0.20).timeout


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
	var danny := player.get_node("Body/Heir") as Node3D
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
	var bus := AudioServer.get_bus_index(&"Muffled")
	var muffle := AudioServer.get_bus_effect(bus, 0) as AudioEffectLowPassFilter
	check(stage.bus == &"Muffled" and AudioServer.get_bus_send(bus) == &"Dialogue"
		and muffle.cutoff_hz < 1500.0 and AudioServer.get_bus_volume_db(bus) < -8.0, "muffled from downstairs")
	player.global_position = Vector3(0.6, 3.0, -1.5)
	await frames(10)
	check(muffle.cutoff_hz > 8000.0 and AudioServer.get_bus_volume_db(bus) > -3.0, "clear from the landing")
	player.global_position = Vector3(-0.9, 0.05, 2.5)
	(player.get_node("CameraPivot") as Node3D).rotation = Vector3.ZERO
	await frames(5)
	Input.action_press(&"move_forward")  # straight up the stairs without a pause
	check(await until(func() -> bool: return stage.hush, 6.0), "hurrying up the stairs: a tread creaks and the voices stop")
	check(main.get_node("Sounds/Creak").playing, "the creak")
	Input.action_release(&"move_forward")
	check(await until(func() -> bool: return not stage.hush and main._lower > 0.0, 5.0), "then they carry on, lower")
	check(await skip_until(func() -> bool: return main.beat == B.FLOWER, 40.0), "the argument ends; something for Mom")
	check(stage.bus == &"Dialogue", "his own thoughts return to the dialogue mix")
	main.get_node("Upstairs/Listen").press()
	await frames(5)
	check(subtitle() == main.LISTEN, "their door: he can only listen")

	# the flower
	main.get_node("Eleanor/Talk").press()
	check(await skip_until(func() -> bool: return gesture.active, 30.0), "Grandma holds out a stem; her scissors on it")
	var flower: Node3D = main.get_node("Garden/Flower")
	var scissors: Node3D = main.get_node("Garden/Scissors")
	var blade_a: Node3D = scissors.get_node("BladeA")
	check(flower.visible and scissors.visible, "the flower and the scissors")
	var on_stem := scissors.to_local(flower.global_position)
	check(absf(on_stem.x) < 0.008 and absf(on_stem.y) < 0.008 and on_stem.z > -0.09 and on_stem.z < -0.025,
		"the stem sits between the two blades, clear of the hinge")
	var shot := root.get_camera_3d()
	var shot_size := shot.get_viewport().get_visible_rect().size
	var blossom := (flower.get_node("Flower") as Node3D).to_global(Vector3.UP * Flower.STEM)
	var petal := shot.unproject_position(blossom) / shot_size
	var cut_point := shot.unproject_position(flower.global_position) / shot_size
	check(petal.y > 0.10 and petal.y < 0.45 and cut_point.y < 0.75 and cut_point.x > 0.60 and cut_point.x < 0.85,
		"the full blossom and cut sit inside the frame, clear of the prompt and subtitle")
	await hold(true)
	await frames(10)
	check(main.beat == B.CUT, "holding E alone doesn't cut")
	mouse(Vector2(0, 82))
	var partly_closed := await until(func() -> bool: return blade_a.rotation.y < 0.40, 0.5)
	check(partly_closed and blade_a.rotation.y > 0.06 and flower.has_node("StemTip"),
		"a short pull partly closes the scissors around the uncut stem")
	await hold(false)
	check(await until(func() -> bool: return blade_a.rotation.y > 0.44, 0.5), "releasing a partial pull reopens the scissors")
	await hold(true)
	for i in 8:
		mouse(Vector2(0, 30))
		await frames(2)
	check(await until(func() -> bool: return main.beat == B.JAR, 4.0), "hold and pull: the stem is cut")
	check(not flower.has_node("StemTip") and not scissors.visible, "the snipped end falls free before the handoff")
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
	check(not danny.is_visible_in_tree() and main.get_node("Upstairs/Pencil").is_visible_in_tree(),
		"only the pencil follows the mouse over the note")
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
	check(danny.is_visible_in_tree(), "Danny is visible again as he carries the note")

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
	check(not danny.is_visible_in_tree() and main.get_node("Hand/Cursor").is_visible_in_tree(),
		"the ingredient cursor moves over the tray with Danny out of the shot")
	var things: Node3D = main.get_node("Kitchen/Tray/Things")
	var batter: Node3D = main.get_node("Kitchen/Bowl/Batter")
	var salt_home: Vector3 = (things.get_node("Salt") as Node3D).position
	watch_counter_contact(things.get_node("Salt"), "salt", things.get_node("Salt"), claire)
	await over(things.get_node("Salt"))
	check(main._hover == things.get_node("Salt"), "his hand finds the jar it is over")
	await tap()
	await create_timer(2.5).timeout
	check(not batter.visible and (things.get_node("Salt") as Node3D).position.distance_to(salt_home) < 0.01, "the wrong jar: she just puts it back")
	var early_egg: Node3D = things.get_node("Egg1")
	watch_counter_contact(early_egg, "egg", early_egg, claire)
	await over(early_egg)
	await tap()
	await create_timer(2.2).timeout
	watch_counter_contact(things.get_node("Flour"), "flour", things.get_node("Flour"), claire)
	await over(things.get_node("Flour"))
	await tap()
	check(await until(func() -> bool: return batter.visible, 8.0), "the flour goes in")
	check(await until(func() -> bool: return main._cursor.visible, 5.0), "Mom sets down the flour before asking for sugar")
	watch_counter_contact(things.get_node("Sugar"), "sugar", things.get_node("Sugar"), claire)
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
	await hold(true)
	mouse(Vector2(0, 240))
	await frames(2)
	await hold(false)
	await frames(10)
	check(egg2.visible and main._egg == egg2, "the selection click and its movement cannot crack the second egg")
	await hold(true)
	mouse(Vector2(0, -180))
	await frames(2)
	await hold(false)
	check(egg2.visible, "an upward flick leaves the egg in his hand")
	var shell: Node3D = main.get_node("Kitchen/Bowl/Shell")
	watch_counter_contact(shell, "shell", shell, claire)
	await flick(main.HARD * 1.5)
	check(not egg2.visible and (main.get_node("Kitchen/Bowl/Shell") as Node3D).visible, "too hard: shell in the bowl, and she fishes it out")
	check(await skip_until(func() -> bool: return main.beat == B.STIR, 20.0), "now stir")
	check(not danny.is_visible_in_tree() and not main.get_node("Hand/Cursor").is_visible_in_tree()
		and main.get_node("Kitchen/Bowl/Spoon").is_visible_in_tree(), "the spoon is visible on its own as he stirs")
	watch_counter_contact(main.get_node("Kitchen/Bowl"), "bowl", main.get_node("Kitchen/Bowl/RimNear"), claire)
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
	check(not danny.is_visible_in_tree() and main.get_node("Kitchen/Spatula").is_visible_in_tree(),
		"the icing spatula follows the mouse with Danny out of the shot")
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
	watch_counter_contact(main.get_node("Marks/Missed"), "icing", main.get_node("Marks/Missed"), claire)
	check(await until(func() -> bool: return subtitle() == main.MISSED[0], 5.0), "You missed a bit.")
	var missed: Vector3 = icing.to_local(main.get_node("Marks/Missed").global_position)
	check(missed.z > 0.0, "she points at the bare patch he really left (the near side)")
	check(await skip_until(func() -> bool: return main.beat == B.CAKE, 30.0), "That's the design.")
	check(danny.is_visible_in_tree(), "he steps back into view to carry the cake")
	main.get_node("Kitchen/CakeHolder/Take").press()
	await frames(10)
	check(main.beat == B.TABLE and (main.get_node("Kitchen/CakeHolder") as Node3D).global_position.distance_to(player.global_position) < 1.3, "he carries the cake")
	main.get_node("Kitchen/Table/Set").press()

	# S14: Dad
	check(await skip_until(func() -> bool: return main.beat == B.RUN, 40.0), "later that afternoon: Dad's key, Hello?")
	check(thomas.visible and is_equal_approx(player.third_person_speed, main.RUN_SPEED), "he can run to him")
	player.global_position = thomas.global_position + Vector3(0.3, 0.0, -0.7)
	watch_hug_clearance(player, [thomas], 20, "Doorway approach and embrace")
	check(await until(func() -> bool: return main.beat == B.TALK, 3.0), "the hug starts when he gets there, with no press")
	var sk: Skeleton3D = player.find_child("GeneralSkeleton", true, false)
	check(await until(func() -> bool: return sk.find_children("*", "TwoBoneIK3D", false, false).size() == 2, 3.0), "his arms round Dad")
	await create_timer(1.15).timeout
	await check_hug_contacts([player, thomas], player)
	await skip_until(func() -> bool: return subtitle() == main.HELP[0], 30.0)
	watch_hug_clearance(player, [thomas], 18, "Doorway release")
	check(await skip_until(func() -> bool: return main.beat == B.HUG, 90.0), "they talk at the table; Can we all sit here?")
	var prompt: Control = main.get_node("HUD/Prompt")
	check(await until(func() -> bool: return prompt.modulate.a > 0.9 and prompt.label == "Hold to hug Mom and Dad", 10.0), "prompt: hold to hug Mom and Dad")
	var chair: Node3D = house.get_node("Kitchen/painted_wooden_chair_03")
	check(chair.global_basis.y.normalized().is_equal_approx(Vector3.UP), "the kitchen chair stands upright during the hug")
	for who: Node3D in [player, thomas, claire]:
		var feet := Transform3D(Basis.IDENTITY, Vector3(who.global_position.x, 0.06, who.global_position.z))
		check(absf(who.global_position.y) < 0.06 and not player.test_move(feet, Vector3.ZERO, null, 0.001, true),
			"%s has clear floor for the hug" % who.name)
	watch_hug_clearance(player, [thomas, claire], 28, "Family approach, hold and release")
	await hold(true)
	var settled := func() -> bool:
		var hands := 0
		for who: Node3D in [player, thomas, claire]:
			var rig: Skeleton3D = who.find_child("GeneralSkeleton", true, false)
			for child in rig.get_children():
				if child is Hug.Arm:
					if child.approach.is_valid():
						return false
					hands += 1
		return hands == 6
	check(await until(settled, 3.0), "all six hands finish reaching before checking the embrace")
	check(sk.find_children("*", "TwoBoneIK3D", false, false).size() == 2, "holding E: he holds on to both")
	await check_hug_contacts([player, thomas, claire], player)
	var touch := ChildHugClearance.new([
		player.find_child("Ansel_export", true, false),
		player.find_child("Ansel_male_casualsuit03_export", true, false),
		player.find_child("Hair", true, false),
	], [
		thomas.find_child("Bram_male_casualsuit05_export", true, false),
		claire.find_child("Sive_female_elegantsuit01_export", true, false),
		thomas.find_child("Bram_export", true, false),
		claire.find_child("Sive_export", true, false),
	])
	await touch.capture(self)
	check(ChildHugClearance.palm_rests_on(touch.child_skins[0], "LeftHand", touch.adult_skins[0], ["Torso"]), "Danny's left palm and fingers rest on Dad’s jacket")
	check(ChildHugClearance.palm_rests_on(touch.child_skins[0], "RightHand", touch.adult_skins[1], ["Torso"]), "Danny's right palm and fingers rest on Mom’s jacket")
	check(ChildHugClearance.palm_rests_on(touch.adult_skins[2], "RightHand", touch.child_skins[2], ["Head"]), "Dad's palm and fingers cup the back of Danny’s head")
	check(ChildHugClearance.palm_rests_on(touch.adult_skins[3], "LeftHand", touch.child_skins[1], ["Torso"]), "Mom's palm and fingers rest on Danny’s back")
	await hold(false)
	await create_timer(1.6).timeout
	check(main.beat == B.HUG and prompt.label == "Hold to hug Mom and Dad", "letting go early loses nothing: he can hold on again")
	check(sk.find_children("*", "TwoBoneIK3D", false, false).is_empty(), "releasing the hold frees Danny's arms")
	await hold(true)
	check(await until(func() -> bool: return subtitle() == main.HOLDING[0][1], 10.0), "his thoughts come while he holds on")
	check(await skip_until(func() -> bool: return subtitle() == main.HOLDING[1][1], 30.0), "I'd forgotten that.")
	await create_timer(1.0).timeout
	check(main.beat == B.HUG, "and he holds on as long as E is held")
	await hold(false)
	check(await skip_until(func() -> bool: return main.beat == B.PIECE and gesture.active, 60.0), "they sit down; he chooses his piece")
	check(SitPose.on(thomas).influence > 0.99, "Dad has a chair at the table")
	var knife := main.get_node("Kitchen/Knife") as Node3D
	var cake := main.get_node("Kitchen/CakeHolder/Cake") as Cake
	check_serving_hand(knife, claire)
	var first_heading := knife.global_basis.x.slide(Vector3.UP).normalized()
	await hand_to(Vector2(0.95, 0.5))
	await frames(6)
	var chosen_heading := knife.global_basis.x.slide(Vector3.UP).normalized()
	check(first_heading.angle_to(chosen_heading) > deg_to_rad(55), "moving across the cake rotates the blade to the chosen slice")
	await tap()
	await create_timer(0.16).timeout
	var tip_height := cake.to_local(knife.global_position).y
	check(tip_height > 0.011 and tip_height < Cake.HEIGHT and chosen_heading.dot(knife.global_basis.x.normalized()) > 0.98,
		"the knife cuts down into the sponge along the selected radius")
	check(await skip_until(func() -> bool: return main.beat == B.LETTER, 30.0), "The big one.")
	var slice: Node3D = main.get_node_or_null("Kitchen/CakeHolder/Cake/Slice")
	check(slice != null and slice.global_position.distance_to(main.get_node("Marks/DannyPlate").global_position) < 0.2, "his piece is on his plate, as big as he made it")
	check(knife.visible and not knife.has_node("ServingWrist") and knife.global_position.distance_to(main.get_node("Marks/KnifeRest").global_position) < 0.005,
		"Mom leaves the knife beside the plate after setting down the slice")
	if slice:
		var first_cut := main.get_node("Kitchen/FirstCut") as Node3D
		var expected := first_cut.global_basis.x.angle_to(chosen_heading)
		var rim_width := 0.0
		for vertex: Vector3 in slice.get_child(0).mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
			var radial := vertex.slide(Vector3.UP)
			if radial.length() > Cake.RADIUS * 0.99:
				rim_width = maxf(rim_width, first_cut.global_basis.x.angle_to(slice.global_basis * radial))
		check(absf(rim_width - expected) < 0.005, "the wedge served on his plate matches the two cuts he saw")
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
