extends SceneTree
## The second visit, played through (Story_Script.md, S06.3 to S08): from Grandma's present, the first look at the
## portrait and the touch on Grandpa's figure; 9 June 2001 as Danny: the portrait won't take him back early, the bird
## on the bottom shelf, showing it to Grandpa, the bench, holding the wing, Henry's chair, the clamp, the plan for
## tomorrow; then the portrait back to a present where Grandpa is alive. Also checks every line has its voice clip.
## Prints PASS/FAIL lines and exits with the number of failures (~1.5 minutes).
## Run: godot --headless --path . -s res://scripts/tests/test_memory_grandpa.gd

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
	check(era.current == 1 and main.has_node("House/Neglect/IndoorAmbient") and main.has_node("House/Exterior/Now/WindowDamage") and not main.has_node("House/Exterior/Now/Car"), "the workshop memory keeps the planted stage’s light and unrepaired house")
	check(player.get("view") == 1, "Danny, in third person")
	check(SitPose.on(arthur).influence > 0.99, "Grandpa sits on his stool in the shed")
	check(not (main.get_node("House/Exterior/Shed/Workbench/UnfinishedBird") as Node3D).visible, "the bird isn't on the bench yet")
	var silent: Array[String] = []
	var lines: Array = [main.PLANTING, main.CALENDAR, main.TAKE_BIRD, main.HOLD_IT, main.LET_GO, main.TOMORROW, main.LOOK_AROUND,
		main.HINT_BIRD, main.HINT_CLAMP, main.GLUE_DRY, main.TOO_EARLY, main.STILL_WAITING]
	for text: String in lines + main.GREETING + main.SHOW_BIRD + main.MENDED + main.CHAIR + main.CLAMPED:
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
	await aim(player, workshop.to_global(Vector3(0, 0.024, 0.3)), bird.global_position + Vector3(0, 0.05, 0))
	check(interactor.target == bird_take, "looking at the bird under the bench finds it (the bench doesn't block it)")
	bird_take.press()
	await frames(5)
	check(main.beat == main.Beat.SHOW and talk.prompt == "Show Grandpa the bird", "he takes the bird from the bottom shelf")
	check(bird.global_position.distance_to(player.global_position) < 1.2, "and carries it")
	player.global_position = workshop.to_global(Vector3(0, 0.024, 0.7))
	check(await until(func() -> bool: return main._greeted, 3.0), "in the shed doorway: Grandpa? / In here, Danny.")
	check(await skip_until(func() -> bool: return not main._busy, 20.0), "greeted")

	talk.press()
	await frames(5)
	check(player.input_locked, "showing him the bird: a staged moment")
	var place: Interactable = main.get_node("Workshop/Place")
	check(await skip_until(func() -> bool: return place.enabled and not player.input_locked, 40.0), "he gets up and makes room at the bench")
	check(SitPose.on(arthur).influence < 0.01, "Grandpa is on his feet")
	place.press()
	var hold: Interactable = main.get_node("Workshop/Hold")
	check(await skip_until(func() -> bool: return hold.enabled and not player.input_locked, 30.0), "the bird is on the bench: hold it there")
	check(bird.global_position.distance_to(main.get_node("Workshop/Marks/BirdOnBench").global_position) < 0.01, "on the bench")
	await aim(player, player.global_position, bird.global_position)
	check(interactor.target == hold, "looking at the bird on the bench finds the wing to hold")
	Input.action_press(&"interact")
	await create_timer(0.8).timeout
	var sk: Skeleton3D = player.find_child("GeneralSkeleton", true, false)
	check(sk.find_children("*", "TwoBoneIK3D", false, false).size() == 2, "both hands on the wing")
	Input.action_release(&"interact")
	await frames(20)
	check(hold.enabled and hold.progress < 0.3, "let go early: nothing broken, try again")
	Input.action_press(&"interact")
	check(await until(func() -> bool: return not hold.enabled, 4.0), "held for two seconds: the wing is set")
	Input.action_release(&"interact")

	var clamp_take: Interactable = main.get_node("Workshop/Clamp/Take")
	check(await skip_until(func() -> bool: return clamp_take.enabled and not player.input_locked, 60.0), "Henry's chair: Grandpa asks for the clamp")
	await aim(player, workshop.to_global(Vector3(-0.4, 0.024, 0.9)), main.get_node("Workshop/Calendar").global_position)
	check(interactor.target == main.get_node("Workshop/Calendar/Look"), "the calendar by the door can be read")
	check((main.get_node("Workshop/HenryChair") as Node3D).visible, "Henry's chair is in the shed")
	portrait.use.press()
	await frames(5)
	check(subtitle() == main.STILL_WAITING, "the portrait now: they're still waiting at the bench")
	await aim(player, workshop.to_global(Vector3(0.1, 0.024, -0.1)), main.get_node("Workshop/Clamp").global_position + Vector3(0, 0.03, 0))
	check(interactor.target == clamp_take, "looking at the clamp on the bottom shelf finds it")
	clamp_take.press()
	await frames(5)
	check(talk.prompt == "Pass Grandpa the clamp", "he takes the clamp")
	talk.press()
	check(await skip_until(func() -> bool: return main.beat == main.Beat.RETURN and not main._busy, 60.0), "the plan for tomorrow is made")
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
