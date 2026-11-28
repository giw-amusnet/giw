extends SceneTree
## The first visit to the past and the changed present, played through (Story_Script.md, S03-S06): Danny talks to
## Grandma on her bench, looks in her seed tin (Maggie's cosmos), keeps the magazine open at the cosmos and shows her,
## holds the pot while she plants it; the portrait takes him back to a changed 2026: Grandma's part of the portrait in
## colour, the girl leading him out by the hand and slipping away, Grandma in her garden, the hug, the bench, Grandpa.
## Prints PASS//FAIL lines and exits with the number of failures (~2 minutes).
## Run: godot --headless --path . -s res://scripts/tests/test_past.gd

var fails := 0


func check(cond: bool, what: String) -> void:
	print(("PASS  " if cond else "FAIL  ") + what)
	if not cond:
		fails += 1


func frames(n: int) -> void:
	for i in n:
		await physics_frame


func tap() -> void:  # press and release E, as real input events
	await key(&"interact")


func key(action: StringName) -> void:
	var e := InputEventAction.new()
	e.action = action
	e.pressed = true
	Input.parse_input_event(e)
	await frames(2)
	var r := InputEventAction.new()
	r.action = action
	r.pressed = false
	Input.parse_input_event(r)
	await frames(2)


func subtitle() -> String:
	return (current_scene.get_node("HUD/Subtitle") as Label).text


func wait_scene(name: String, max_frames := 900) -> bool:
	for i in max_frames:
		if current_scene != null and current_scene.name == name:
			await frames(5)
			return true
		await process_frame
	return false


## Waits (game time, sped up) until `cond` is true or `seconds` have passed.
func until(cond: Callable, seconds: float) -> bool:
	var t := 0.0
	while t < seconds:
		if cond.call():
			return true
		await create_timer(0.1).timeout
		t += 0.1
	return cond.call()


func reachable(item: Interactable, eye: Vector3) -> bool:
	var target: Vector3 = item.get_node("Shape").global_position
	var ray := PhysicsRayQueryParameters3D.create(eye, target, 3)
	ray.collide_with_areas = true
	return eye.distance_to(target) <= item.max_distance and item.get_world_3d().direct_space_state.intersect_ray(ray).get("collider") == item


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var story := root.get_node("Story")
	var era := root.get_node("Era")
	story.reset()
	story.door_unlocked = true
	story.visited_past = true
	era.current = era.Period.NOW
	change_scene_to_file("res://scenes/past_may_2001.tscn")
	check(await wait_scene("Past2001"), "12 May 2001 loaded")
	var past := current_scene
	var player: CharacterBody3D = past.get_node("Player")
	var eleanor: Node3D = past.get_node("Eleanor")
	var portrait := get_first_node_in_group("family_portrait") as FamilyPortrait
	check(player.get("view") == 1 and past.find_child("Ansel_paperhat_export", true, false).visible == false, "Danny, in third person")
	check(SitPose.on(eleanor).influence > 0.99, "Grandma sits on her bench")
	var hair := eleanor.find_child("Grandmother_short03_export", true, false) as MeshInstance3D
	check(hair.get_surface_override_material(0) != null, "her hair not yet grey")
	check(is_zero_approx((portrait.get_node("Photo") as MeshInstance3D).get_instance_shader_parameter(&"dust")), "the portrait is new: no dust")
	check(portrait.global_position.distance_to(Vector3(-4.25, 2.0, 0.53)) < 0.05, "on the same wall")
	var beds: Node3D = past.get_node("House/Garden")
	check(past.restorations == 1 and beds.scene_file_path == "res://scenes/props/grandmother_garden.tscn", "May uses the restored garden furnishings")
	check(past.find_children("PottingBench", "", true, false).size() == 1 and past.find_children("WateringCan", "", true, false).size() == 1, "there is one workbench and one watering can in May")
	check(eleanor.global_position.is_equal_approx(beds.get_node("Bench/Seat2").global_position), "Eleanor sits on the restored garden bench")
	var left_door_pot: FlowerPot = beds.get_node("Pots/ByTheDoor3")
	var door_pot_spot := left_door_pot.global_position
	check(left_door_pot.flowers == 0, "the pot beside the door has no flowers in May")
	check(past.has_node("House/Exterior/Yard/Terrain/Collision") and past.has_node("House/Exterior/Lane/TerrainRoad"), "the garden stands on the estate terrain and lane")
	check(era.current == 1 and past.has_node("House/Exterior/Now/WindowDamage") and past.has_node("House/Exterior/Now/Car"), "the childhood visit keeps the original weathered house")
	var morning: Environment = past.get_node("House/WorldEnvironment").environment
	var has_fog := (morning.volumetric_fog_enabled and morning.volumetric_fog_density > 0.0) or (morning.fog_enabled and morning.fog_density > 0.0)
	check(has_fog and past.get_node("House/Exterior/Now/GroundMist").is_visible_in_tree(), "May keeps the arrival fog over the garden")
	check(morning.sky.resource_path == "res://assets/materials/arrival_sky.tres" and past.get_node("House/Hallway/DimBulb/DimLamplight").is_visible_in_tree(), "the childhood scene uses the arrival sky over the garden-stage corridor lamp")
	var pot_spot: Vector3 = past.get_node("Marks/PotByDoor").global_position
	check(pot_spot.distance_to(door_pot_spot) > FlowerPot.RADIUS * 2.0 and pot_spot.distance_to(door_pot_spot) < 0.5, "the quest pot has a free spot beside the existing pot")
	Engine.time_scale = 3.0
	check(await until(func() -> bool: return subtitle() == "Grandma: I nearly phoned you this morning, Maggie.", 20.0), "through the open door: she's talking to Maggie")
	var front: Node3D = past.get_node("House/Doors/FrontDoor")
	check(front.get("_open") > 0.9, "the front door stands open")

	# the portrait won't take him back yet
	portrait.use.press()
	await frames(3)
	check(subtitle() == "I'm not ready to go." and current_scene == past and not story.grandma_saved, "an unfinished visit does not restore the garden")

	var talk: Interactable = past.get_node("Eleanor/Talk")
	check(await until(func() -> bool: return talk.enabled, 8.0), "Grandma can be talked to")
	check(reachable(talk, Vector3(-3.5, 1.0, 9.4)), "Danny can aim at talk in the garden")
	talk.press()
	check(await until(func() -> bool: return subtitle() == "Grandma: Hello, Danny.", 6.0), "Grandma: Hello, Danny.")
	check(await until(func() -> bool: return subtitle() == "Grandma: You can stay, if you like.", 50.0), "she makes room for him")
	var look: Interactable = past.get_node("QuestProps/SeedTin/Look")
	check(await until(func() -> bool: return look.enabled and not player.input_locked, 6.0), "the seed tin can be looked in")
	check(reachable(look, Vector3(-4.85, 1.0, 8.8)), "Danny can aim at look in the garden")
	look.press()
	await frames(3)
	check(past.get_node("Cameras/Packet").current, "close on the packet")
	check((past.get_node("QuestProps/SeedTin/Packet/Writing") as Label3D).text == "Cosmos\n— Maggie", "Cosmos — Maggie")
	check(await until(func() -> bool: return subtitle() == "Grandma: All along her path. You could hardly get to the door.", 40.0), "she talks about Maggie's cosmos")
	var take: Interactable = past.get_node("QuestProps/Magazine/Take")
	check(await until(func() -> bool: return take.enabled and not player.input_locked, 6.0), "the magazine under the table can be opened")
	Engine.time_scale = 1.0

	# the magazine: read a page, turn to the cosmos, keep it open there
	check(reachable(take, Vector3(-3.7, .88, 7.98)), "Danny can aim at take in the garden")
	take.press()
	var reader: Magazine = past.get_node("Reader")
	check(reader.is_open and player.input_locked, "the magazine opens full screen")
	await tap()
	check(subtitle() == "Our path never looked that tidy.", "Garden paths (%s)" % subtitle())
	await key(&"move_right")
	await key(&"move_right")
	check(reader.get("_page") == 2 and reader.get("_prompt").label == "Keep this page open", "D turns to the cosmos; prompt: Keep this page open")
	await tap()
	var open: Node3D = past.get_node("OpenMagazine")
	check(not reader.is_open and open.visible and not past.get_node("QuestProps/Magazine").visible, "he keeps it open and carries it")
	check(await until(func() -> bool: return subtitle() == "The same flowers.", 3.0), "The same flowers.")
	var place: Interactable = past.get_node("QuestProps/PlaceSpot")
	check(place.enabled and not player.input_locked, "he can show her the page")
	Engine.time_scale = 3.0
	check(reachable(place, Vector3(-3.7, 1.0, 7.95)), "Danny can aim at place in the garden")
	place.press()
	check(await until(func() -> bool: return subtitle() == "Grandma: Yes. That's them.", 10.0), "Grandma: Yes. That's them.")
	check(await until(func() -> bool: return subtitle() == "Grandma: One pot. I could manage one.", 45.0), "she chooses one pot")
	check(SitPose.on(eleanor).influence < 0.01, "she got up")
	var steady: Interactable = past.get_node("QuestProps/ChosenPot/Steady")
	check(await until(func() -> bool: return steady.enabled and not player.input_locked, 10.0), "he can hold it steady")
	check(reachable(steady, Vector3(-4.4, 1.0, 7.45)), "Danny can aim at steady in the garden")
	steady.press()
	var body_sk: Skeleton3D = player.get_node("Body/Heir").find_child("GeneralSkeleton", true, false)
	check(await until(func() -> bool: return body_sk.find_children("*", "TwoBoneIK3D", false, false).size() == 2, 10.0), "both his hands on the pot")
	var pot: FlowerPot = past.get_node("QuestProps/ChosenPot/Pot")
	check(await until(func() -> bool: return pot.soil > 0.99, 30.0), "she fills it with compost")
	check(await until(func() -> bool: return subtitle() == "Grandma: There. That's enough. You can let go.", 30.0), "You can let go.")
	check(await until(func() -> bool: return subtitle() == "Grandma: For now. I'll see it when I make the tea.", 15.0), "it goes by the door")
	check(await until(func() -> bool: return subtitle() == "Grandma: Thank you for holding that.", 80.0), "she thanks him")
	check(past.get_node("QuestProps/ChosenPot").global_position.is_equal_approx(pot_spot), "the pot stands by the front door")
	check(pot.flowers == 0 and left_door_pot.flowers == 0 and not beds.has_node("FrontGarden"), "the memory garden is still flowerless after Danny plants the seeds")
	check(await until(func() -> bool: return SitPose.on(eleanor).influence > 0.99 and not player.input_locked, 20.0), "back on her bench; control back")
	Engine.time_scale = 1.0

	# the portrait, gently: back to a changed present
	portrait.use.press()
	check(await wait_scene("PresentGarden"), "the touch takes him into the restored present-day garden")
	var main := current_scene
	check(era.current == 0 and story.grandma_saved, "the present has changed: Grandma lived")
	var reunion := main.get_node_or_null("Reunion")
	var garden: Node3D = main.get_node("House/Garden")
	check(reunion != null and garden.get_node("FrontGarden").is_visible_in_tree(), "Grandma and the stage's flower beds are in the present")
	check(garden.get_node("Pots/ByTheDoor3").global_position.is_equal_approx(door_pot_spot), "the present keeps the flowering pot in exactly the same place")
	check(main.find_children("PottingBench", "", true, false).size() == 1, "one shared set of garden furniture")
	check(garden.get_node("Pots/ByTheDoor3").flowers > 0 and not main.has_node("QuestProps"), "the same doorstep pot flowers in the present and the memory props retire")
	var env: Environment = main.get_node("House/WorldEnvironment").environment
	var foggy := (env.volumetric_fog_enabled and env.volumetric_fog_density > 0.0) or (env.fog_enabled and env.fog_density > 0.0)
	check(main.has_node("House/RestoredGarden/IndoorDust") and not foggy, "the restored garden uses its midday light")
	check(main.has_node("House/Exterior/Now/WindowDamage") and main.has_node("House/Neglect"), "the exterior and interior still need their own quests")
	player = main.get_node("Player")
	check(player.global_position.distance_to(Vector3(-4.1, 0, 3.2)) < 0.2 and player.input_locked, "back in front of the portrait")
	portrait = get_first_node_in_group("family_portrait") as FamilyPortrait
	check(not portrait.use.enabled, "the portrait doesn't pull him back in")
	check(await until(func() -> bool: return portrait.colour_of(FamilyPortrait.Part.ELEANOR) > 0.99, 10.0), "Grandma's part of the portrait fills with colour")
	check(is_zero_approx(portrait.colour_of(FamilyPortrait.Part.ARTHUR)) and is_zero_approx(portrait.colour_of(FamilyPortrait.Part.PARENTS)), "the others stay black and white")
	var girl: Node3D = main.get_node("Girl")
	var hand: Interactable = main.get_node("Girl/Talk")
	check(await until(func() -> bool: return subtitle() == "Girl: Come and see.", 40.0), "the girl crosses the hall: Come and see.")
	check(girl.visible and main.get_node("Girl/Flower").visible, "with her flower")
	check(await until(func() -> bool: return hand.enabled and hand.prompt == "Take her hand", 6.0), "she holds out her hand")
	hand.press()
	Engine.time_scale = 2.0
	check(await until(func() -> bool: return player.global_position.z > 7.5, 30.0), "she leads him out of the house")
	check((main.get_node("House/Doors/FrontDoor") as Node3D).get("_open") > 0.9, "through the front door")
	check(await until(func() -> bool: return not player.input_locked, 20.0), "she lets go at the garden")
	check(await until(func() -> bool: return not girl.visible, 20.0), "and slips away round the house")
	var eleanor2: Node3D = reunion.get_node("Eleanor")
	player.global_position = eleanor2.global_position + Vector3(0.6, 0.0, -1.8)
	check(await until(func() -> bool: return subtitle() == "Grandma: There you are, Danny.", 6.0), "Grandma: There you are, Danny.")
	var hug: Interactable = reunion.get_node("Eleanor/Hug")
	check(await until(func() -> bool: return hug.enabled and hug.prompt == "Hug her", 15.0), "prompt: Hug her")
	hug.press()
	check(await until(func() -> bool: return player.get("view") == 1, 4.0), "the embrace, seen from beside them")
	var sk: Skeleton3D = player.find_child("GeneralSkeleton", true, false)
	check(await until(func() -> bool: return sk.find_children("*", "TwoBoneIK3D", false, false).size() == 2, 3.0), "his arms round her")
	var her_sk: Skeleton3D = eleanor2.find_child("GeneralSkeleton", true, false)
	check(her_sk.find_children("*", "TwoBoneIK3D", false, false).size() == 2, "hers round him")
	check(await until(func() -> bool: return subtitle() == "Grandma: You were here on Sunday.", 20.0), "You were here on Sunday.")
	check(await until(func() -> bool: return (main.get_node("HUD/Prompt") as Control).modulate.a > 0.9 and main.get_node("HUD/Prompt").label == "Let go", 10.0), "prompt: Let go")
	await tap()
	check(await until(func() -> bool: return player.get("view") == 0, 4.0), "he lets go; back in first person")
	check(await until(func() -> bool: return subtitle() == "Grandma: Of course you can.", 10.0), "Can I stay a while? Of course you can.")
	var sit: Interactable = reunion.get_node("Garden/SitSpot")
	check(await until(func() -> bool: return sit.enabled and SitPose.on(eleanor2).influence > 0.99, 20.0), "she sits on her bench; he can sit with her")
	check(eleanor2.global_position.distance_to(garden.get_node("Bench/Seat1").global_position) < 0.05, "Grandma sits on the shared bench")
	sit.press()
	check(await until(func() -> bool: return subtitle() == "Grandma: Always too many.", 90.0), "they talk about Maggie")
	check(player.global_position.distance_to(garden.get_node("Bench/Seat2").global_position) < 0.05 and main.get_node("Player/Camera3D").position.y < 1.2, "Daniel sits beside her on the same bench")
	check(await until(func() -> bool: return main.get_node("HUD/Prompt").label == "Stand up" and (main.get_node("HUD/Prompt") as Control).modulate.a > 0.9, 10.0), "prompt: Stand up")
	await tap()
	check(await until(func() -> bool: return story.reunited and not player.input_locked, 10.0), "he gets up; done")
	check(await until(func() -> bool: return (reunion.get_node("Eleanor/Talk") as Interactable).enabled, 30.0), "Grandma back at her pots, a word from her on E")
	check(portrait.get_node_or_null("AfterLook") != null, "the portrait gives a thought now")
	player.global_position = Vector3(-3.2, 0.0, 3.4)
	check(await until(func() -> bool: return subtitle().begins_with("Grandpa used to ask"), 4.0), "inside, Grandpa's figure catches his eye")
	Engine.time_scale = 1.0
	print("DONE fails=%d" % fails)
	quit(fails)
