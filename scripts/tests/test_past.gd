extends SceneTree
## The first visit to the past and the changed present, played through (Story_Script.md, S03-S06): Danny talks to
## Grandma on her bench, looks in her seed tin (Maggie's cosmos), keeps the magazine open at the cosmos and shows her,
## holds the pot while she plants it; the portrait takes him back to a changed 2026: Grandma's part of the portrait in
## colour, the girl leading him out by the hand and slipping away, Grandma in her garden, the hug, the bench, Grandpa.
## Prints PASS//FAIL lines and exits with the number of failures (~2 minutes).
## Run: godot --headless --path . -s res://scripts/tests/test_past.gd

const HandSurface = preload("res://scripts/tests/hand_surface.gd")

var fails := 0
var table_clearance := INF
var porch_clearance := INF
var return_hand_clearance := INF
var grip_frames := 0
var wrist_error := 0.0
var smallest_clay_gap := INF
var largest_contact_gap := 0.0
var planting := false
var wood_hits := 0
var child_contact_frames := 0
var child_clay_gap := INF
var child_contact_gap := 0.0
var scoop_frames := 0
var max_wrist_bend := 0.0
var max_elbow_speed := 0.0
var previous_elbow := Vector3.ZERO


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


## Includes the photo frame's generated meshes and both hinged pages.
func mesh_bounds(node: Node) -> AABB:
	var bounds := AABB()
	if node is MeshInstance3D and node.mesh:
		bounds = node.global_transform * node.get_aabb()
	for child in node.get_children(true):
		var next := mesh_bounds(child)
		if next != AABB():
			bounds = next if bounds == AABB() else bounds.merge(next)
	return bounds


func footprint(bounds: AABB) -> Rect2:
	return Rect2(bounds.position.x, bounds.position.z, bounds.size.x, bounds.size.z)


func sample_scoop(rig: Skeleton3D, hand_target: Node3D) -> void:
	for modifier in rig.get_children():
		if modifier is HandGrip and modifier.wrist_frame == hand_target:
			var elbow := rig.to_global(rig.get_bone_global_pose(rig.find_bone("RightLowerArm")).origin)
			var wrist := rig.to_global(rig.get_bone_global_pose(rig.find_bone("RightHand")).origin)
			var knuckles := rig.to_global(rig.get_bone_global_pose(rig.find_bone("RightMiddleProximal")).origin)
			max_wrist_bend = maxf(max_wrist_bend, (wrist - elbow).angle_to(knuckles - wrist))
			if scoop_frames > 0:
				max_elbow_speed = maxf(max_elbow_speed, previous_elbow.distance_to(elbow) / rig.get_process_delta_time())
			previous_elbow = elbow
			scoop_frames += 1
			return


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var story := root.get_node("Story")
	var era := root.get_node("Era")
	story.reset()
	story.door_unlocked = true
	story.visited_past = true
	era.current = 1
	change_scene_to_file("res://scenes/past_may_2001.tscn")
	check(await wait_scene("Past2001"), "12 May 2001 loaded")
	var past := current_scene
	var player: CharacterBody3D = past.get_node("Player")
	var eleanor: Node3D = past.get_node("Eleanor")
	var portrait := get_first_node_in_group("family_portrait") as FamilyPortrait
	check(player.get("view") == 1 and past.find_child("Ansel_paperhat_export", true, false).visible == false, "Danny, in third person")
	check(SitPose.on(eleanor).influence > 0.99, "Grandma sits on her bench")
	var table: StaticBody3D = past.get_node("House/Garden/SideTable")
	var pot_root: Node3D = past.get_node("QuestProps/ChosenPot")
	var rig: Skeleton3D = eleanor.find_child("GeneralSkeleton", true, false)
	var grandma_hands := HandSurface.new(eleanor.find_child("Grandmother_export", true, false))
	var danny_hands := HandSurface.new(player.find_child("Ansel_export", true, false))
	var workbench := HandSurface.solid([past.get_node("House/Garden/PottingBench/Top"),
		past.get_node("House/Garden/Compost/wooden_bucket_01"), past.get_node("House/Garden/Compost/wooden_bucket_01_handle")])
	var pot: FlowerPot = pot_root.get_node("Pot")
	var west_post: CSGBox3D = past.get_node("House/Exterior/Shell/Porch/CSGBox3D3")
	danny_hands.rig.skeleton_updated.connect(func() -> void:
		if planting and past.beat == past.Beat.HOLDING:
			danny_hands.sample()
			if danny_hands.crosses(workbench):
				wood_hits += 1
			var clearance := danny_hands.clay_clearance(pot_root)
			child_clay_gap = minf(child_clay_gap, minf(clearance.x, clearance.y))
			if pot.soil > 0.01 and pot.soil < 0.99:
				child_contact_frames += 1
				child_contact_gap = maxf(child_contact_gap, maxf(clearance.x, clearance.y))
	)
	rig.skeleton_updated.connect(func() -> void:
		if planting and past.beat == past.Beat.HOLDING:
			grandma_hands.sample()
			sample_scoop(rig, past.get_node("QuestProps/PlantingHand"))
			if grandma_hands.crosses(workbench):
				wood_hits += 1
		if eleanor.get_node("AnimationPlayer").current_animation in [&"Walk", &"Sad_Walk"]:
			var at := table.to_local(eleanor.global_position)
			var half_size: Vector3 = table.get_node("CollisionShape3D").shape.size / 2.0
			var gap := Vector2(maxf(absf(at.x) - half_size.x, 0.0), maxf(absf(at.z) - half_size.z, 0.0))
			table_clearance = minf(table_clearance, gap.length())
			var post := west_post.to_local(eleanor.global_position)
			var post_gap := Vector2(maxf(absf(post.x) - west_post.size.x / 2.0, 0.0), maxf(absf(post.z) - west_post.size.z / 2.0, 0.0))
			porch_clearance = minf(porch_clearance, post_gap.length())
		if eleanor.get_node("AnimationPlayer").current_animation == &"Sad_Walk":
			var hips := rig.get_bone_global_pose(rig.find_bone("Hips"))
			for side in ["Left", "Right"]:
				var palm := rig.get_bone_global_pose(rig.find_bone(side + "MiddleProximal")).origin
				return_hand_clearance = minf(return_hand_clearance, absf((hips.affine_inverse() * palm).x))
		if eleanor.get_node("PotSocket").remote_path != NodePath():
			grip_frames += 1
			if grip_frames % 10 == 1:
				grandma_hands.sample()
				var clearance := grandma_hands.clay_clearance(pot_root)
				smallest_clay_gap = minf(smallest_clay_gap, minf(clearance.x, clearance.y))
				largest_contact_gap = maxf(largest_contact_gap, maxf(clearance.x, clearance.y))
			for side in ["Left", "Right"]:
				var wrist := rig.to_global(rig.get_bone_global_pose(rig.find_bone(side + "Hand")).origin)
				wrist_error = maxf(wrist_error, wrist.distance_to(pot_root.get_node(side + "Side").global_position))
	)
	var hair := eleanor.find_child("Grandmother_short03_export", true, false) as MeshInstance3D
	check(hair.get_surface_override_material(0) != null, "her hair not yet grey")
	check(is_zero_approx((portrait.get_node("Photo") as MeshInstance3D).get_instance_shader_parameter(&"dust")), "the portrait is new: no dust")
	check(portrait.global_position.distance_to(Vector3(-4.25, 2.0, 0.53)) < 0.05, "on the same wall")
	var beds: Node3D = past.get_node("House/Garden")
	check(past.restorations == 1 and beds.scene_file_path == "res://scenes/props/grandmother_garden.tscn", "May uses the restored garden furnishings")
	check(past.find_children("PottingBench", "", true, false).size() == 1 and past.find_children("WateringCan", "", true, false).size() == 1, "there is one workbench and one watering can in May")
	check(beds.get_node("Bench").to_local(eleanor.global_position).length() < 0.4, "Eleanor sits on the restored garden bench")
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
	check(reachable(talk, Vector3(-3.5, 1.0, 9.4)), "Danny can approach Grandma from the garden")
	talk.press()
	check(await until(func() -> bool: return subtitle() == "Grandma: Hello, Danny.", 6.0), "Grandma: Hello, Danny.")
	check(await until(func() -> bool: return subtitle() == "Grandma: You can stay, if you like.", 50.0), "she makes room for him")
	var look: Interactable = past.get_node("QuestProps/SeedTin/Look")
	check(await until(func() -> bool: return look.enabled and not player.input_locked, 6.0), "the seed tin can be looked in")
	check(reachable(look, Vector3(-3.7, 1.0, 8.5)), "Danny can reach the seed tin over the table")
	look.press()
	await frames(3)
	check(past.get_node("Cameras/Packet").current, "close on the packet")
	check((past.get_node("QuestProps/SeedTin/Packet/Writing") as Label3D).text == "Cosmos\n— Maggie", "Cosmos — Maggie")
	check(await until(func() -> bool: return subtitle() == "Grandma: All along her path. You could hardly get to the door.", 40.0), "she talks about Maggie's cosmos")
	var magazine: Node3D = past.get_node("LivingRoom/Magazine")
	var cover: MeshInstance3D = magazine.get_node("Model/Cover")
	var cover_rect := cover.get_aabb()
	for label: Label3D in [magazine.get_node("Model/Title"), magazine.get_node("Model/Issue")]:
		var printed := cover.global_transform.affine_inverse() * label.global_transform * label.get_aabb()
		check(printed.position.x >= cover_rect.position.x + 0.008 and printed.end.x <= cover_rect.end.x - 0.008
			and printed.position.y >= cover_rect.position.y + 0.005 and printed.end.y <= cover_rect.end.y - 0.005,
			"%s fits inside the magazine cover with a print margin" % label.name)
	var take: Interactable = magazine.get_node("Take")
	check(await until(func() -> bool: return take.enabled and not player.input_locked, 6.0), "the magazine on the coffee table in the sitting room can be opened")
	Engine.time_scale = 1.0

	# Approach the low table from the hall at Danny's real eye height and use the camera ray.
	player.global_position = Vector3(-4.45, 0.0, 3.7)
	player.frame_subject(magazine, 0.06)
	var interactor: Interactor = player.find_child("Interactor", true, false)
	check(await until(func() -> bool: return interactor.target == take, 4.0), "Danny can target the magazine from beside the coffee table")
	player.clear_focus()

	# the magazine: read a page, turn to the cosmos, keep it open there
	await tap()
	var reader: Magazine = past.get_node("Reader")
	check(reader.is_open and player.input_locked, "the magazine opens full screen")
	await tap()
	check(subtitle() == "Our path never looked that tidy.", "Garden paths (%s)" % subtitle())
	await key(&"move_right")
	await key(&"move_right")
	check(reader.get("_page") == 2 and reader.get("_prompt").label == "Keep this page open", "D turns to the cosmos; prompt: Keep this page open")
	await tap()
	var open: Node3D = past.get_node("OpenMagazine")
	check(not reader.is_open and open.visible and not past.get_node("LivingRoom/Magazine").visible, "he keeps it open and carries it")
	check(await until(func() -> bool: return subtitle() == "The same flowers.", 3.0), "The same flowers.")
	var place: Interactable = past.get_node("QuestProps/PlaceSpot")
	check(place.enabled and not player.input_locked, "he can show her the page")
	Engine.time_scale = 3.0
	player.global_position = Vector3(-3.9, -0.15, 8.55)
	player.frame_subject(place, 0.02)
	check(await until(func() -> bool: return interactor.target == place, 5.0), "Danny can show the page from the aisle")
	await tap()
	check(await until(func() -> bool: return subtitle() == "Grandma: Yes. That's them.", 10.0), "Grandma: Yes. That's them.")
	var spread := mesh_bounds(open)
	var surface := mesh_bounds(table)
	var page_space := footprint(spread).grow(0.05)
	check(is_zero_approx(open.fold_degrees) and spread.size.y < 0.001
		and spread.position.y > surface.end.y and spread.position.y < surface.end.y + 0.005
		and footprint(surface).encloses(footprint(spread)), "both pages lie flat on the garden table")
	check(not footprint(spread).intersects(footprint(mesh_bounds(beds.get_node("BenchPot")))), "the empty pot leaves room on the table for the open magazine")
	check(not page_space.intersects(footprint(mesh_bounds(past.get_node("QuestProps/MaggiePhoto"))))
		and not page_space.intersects(footprint(mesh_bounds(past.get_node("QuestProps/SeedTin")))),
		"the magazine leaves five centimetres around the frame and seed tin")
	check(await until(func() -> bool: return subtitle() == "Grandma: One pot. I could manage one.", 45.0), "she chooses one pot")
	check(SitPose.on(eleanor).influence < 0.01, "she got up")
	var steady: Interactable = past.get_node("QuestProps/ChosenPot/Steady")
	check(await until(func() -> bool: return steady.enabled and not player.input_locked, 10.0), "he can hold it steady")
	player.global_position = Vector3(-4.55, -0.15, 7.4)
	Engine.time_scale = 1.0
	player.frame_subject(steady, 0.07)
	check(await until(func() -> bool: return interactor.target == steady, 5.0), "the pot can be targeted from the garden path")
	planting = true
	await tap()
	var body_sk: Skeleton3D = player.get_node("Body/Heir").find_child("GeneralSkeleton", true, false)
	check(await until(func() -> bool: return body_sk.find_children("*", "TwoBoneIK3D", false, false).size() == 2, 10.0), "both his hands on the pot")
	check(await until(func() -> bool: return pot.soil > 0.99, 30.0), "she fills it with compost")
	var camera := root.get_camera_3d()
	var view := root.get_visible_rect()
	var inset := Rect2(view.position + view.size * 0.04, view.size * 0.92)
	var in_shot := true
	var subjects: Array[Vector3] = [pot_root.global_position + Vector3.UP * FlowerPot.HEIGHT,
		past.get_node("House/Garden/Compost/Earth").global_position]
	for skeleton: Skeleton3D in [rig, body_sk]:
		subjects.append(skeleton.to_global(skeleton.get_bone_global_pose(skeleton.find_bone("Head")).origin))
	for subject in subjects:
		in_shot = in_shot and not camera.is_position_behind(subject) and inset.has_point(camera.unproject_position(subject))
	check(in_shot, "the planting shot frames both faces, the pot, and the open bucket")
	check(await until(func() -> bool: return subtitle() == "Grandma: There. That's enough. You can let go.", 30.0), "You can let go.")
	Engine.time_scale = 3.0
	check(await until(func() -> bool: return subtitle() == "Grandma: For now. I'll see it when I make the tea.", 15.0), "it goes by the door")
	planting = false
	check(child_contact_frames > 30 and child_clay_gap > 0.0 and child_contact_gap < 0.004,
		"Danny reaches clear of the clay and keeps both hands against it through both scoops")
	check(wood_hits == 0, "their hands clear the worktop, bucket wall and handle from approach to release")
	check(scoop_frames > 60 and max_wrist_bend < deg_to_rad(38.0) and max_elbow_speed < 1.8,
		"Grandma scoops with a relaxed wrist and a continuous elbow path")
	check(await until(func() -> bool: return subtitle() == "Grandma: Thank you for holding that.", 80.0), "she thanks him")
	check(grip_frames > 60 and wrist_error < 0.008, "both wrists follow the pot through the lift and set-down")
	check(smallest_clay_gap > 0.0 and largest_contact_gap < 0.004 and is_finite(smallest_clay_gap), "both hands stay against the outside of the clay")
	check(past.get_node("QuestProps/ChosenPot").global_position.distance_to(pot_spot) < 0.05, "the pot stands by the front door")
	check(await until(func() -> bool: return SitPose.on(eleanor).influence > 0.99 and not interactor.locked and not player.input_locked, 20.0), "back on her bench; control back")
	check(pot.flowers == 0 and left_door_pot.flowers == 0 and not beds.has_node("FrontGarden"), "the memory garden is still flowerless after Danny plants the seeds")
	check(table_clearance > 0.25, "Grandma walks clear of the garden table on both trips")
	check(is_finite(porch_clearance) and porch_clearance > 0.45, "Grandma and the pot clear the west porch post in both directions")
	check(is_finite(return_hand_clearance) and return_hand_clearance > 0.19, "Grandma's palms swing outside her skirt on her way back")
	await rig.skeleton_updated
	var palms_rest_inward := true
	for side in ["Left", "Right"]:
		var wrist := rig.get_bone_global_pose(rig.find_bone(side + "Hand")).origin
		var knuckle := rig.get_bone_global_pose(rig.find_bone(side + "MiddleProximal")).origin
		var along_palm := (knuckle - wrist).normalized()
		var inward := -along_palm.x if side == "Left" else along_palm.x
		palms_rest_inward = palms_rest_inward and inward > 0.4 and along_palm.z > 0.65 and along_palm.y > -0.40
	check(palms_rest_inward, "both palms lie diagonally across her thighs when she sits")
	Engine.time_scale = 1.0

	# the portrait, gently: back to a changed present
	portrait.use.press()
	var back_in_present := await wait_scene("PresentGarden")
	check(back_in_present, "the touch takes him back to 2026")
	if not back_in_present:
		quit(fails)
		return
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
	var doorway: Vector3 = main.get_node("House/Doors/LivingRoomDoor").global_position
	var post: CSGBox3D = main.get_node("House/Exterior/Shell/Porch/CSGBox3D3")
	var route := {"farthest_z": -INF, "door_gap": INF, "post_gap": INF}
	var sample_route := func() -> void:
		if not girl.visible:
			return
		if reunion.beat == reunion.Beat.GIRL:
			route.farthest_z = maxf(route.farthest_z, girl.global_position.z)
			route.door_gap = minf(route.door_gap, girl.global_position.distance_to(doorway))
		elif reunion.beat == reunion.Beat.GARDEN:
			var at := post.to_local(girl.global_position)
			var gap := Vector2(maxf(absf(at.x) - post.size.x * 0.5, 0.0),
				maxf(absf(at.z) - post.size.z * 0.5, 0.0))
			route.post_gap = minf(route.post_gap, gap.length())
	physics_frame.connect(sample_route)
	check(await until(func() -> bool: return subtitle() == "Girl: Come and see.", 40.0), "the girl crosses the hall: Come and see.")
	check(route.farthest_z < doorway.z + 0.15 and route.door_gap < 0.1,
		"Lily turns straight into the portrait-room opening")
	check(girl.visible and main.get_node("Girl/Flower").visible, "with her flower")
	check(await until(func() -> bool: return hand.enabled and hand.prompt == "Take her hand", 6.0), "she holds out her hand")
	hand.press()
	Engine.time_scale = 2.0
	check(await until(func() -> bool: return player.global_position.z > 7.5, 30.0), "she leads him out of the house")
	check((main.get_node("House/Doors/FrontDoor") as Node3D).get("_open") > 0.9, "through the front door")
	check(await until(func() -> bool: return not player.input_locked, 20.0), "she lets go at the garden")
	check(await until(func() -> bool: return not girl.visible, 20.0), "and slips away round the house")
	physics_frame.disconnect(sample_route)
	check(is_finite(route.post_gap) and route.post_gap > 0.35, "Lily runs around the outside of the porch post")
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
	for actor_rig: Skeleton3D in [sk, her_sk]:
		await actor_rig.skeleton_updated
		var partner: Node3D = player if actor_rig == her_sk else eleanor2
		for side: String in ["Right", "Left"]:
			var wrist := Hug.bone_at(actor_rig, side + "Hand")
			var knuckle := Hug.bone_at(actor_rig, side + "MiddleProximal")
			var middle := Hug.bone_at(actor_rig, side + "MiddleIntermediate")
			var tip := Hug.bone_at(actor_rig, side + "MiddleDistal")
			var curl := rad_to_deg((middle - knuckle).angle_to(tip - middle))
			check(partner.to_local(wrist).z > 0.035 and curl > 10 and curl < 38,
				"%s %s hand wraps the back with gently bent fingers" % [actor_rig.get_parent().name, side])
			if actor_rig == her_sk:
				check(tip.y > wrist.y + 0.025, "Grandma rests her %s hand curled upwards" % side)
	check(await until(func() -> bool: return (main.get_node("HUD/Prompt") as Control).modulate.a > 0.9 and main.get_node("HUD/Prompt").label == "Let go", 10.0), "prompt: Let go")
	await tap()
	check(await until(func() -> bool: return player.get("view") == 0, 4.0), "he lets go; back in first person")
	check(await until(func() -> bool: return subtitle() == "Grandma: Of course you can.", 10.0), "Can I stay a while? Of course you can.")
	var sit: Interactable = reunion.get_node("Garden/SitSpot")
	check(await until(func() -> bool: return sit.enabled and SitPose.on(eleanor2).influence > 0.99, 20.0), "she sits on her bench; he can sit with her")
	check(eleanor2.global_position.distance_to(garden.get_node("Bench/Seat1").global_position) < 0.05, "Grandma sits on the shared bench")
	sit.press()
	check(await until(func() -> bool: return subtitle() == "Grandma: Always too many.", 90.0), "they talk about Maggie")
	var bench: Node3D = garden.get_node("Bench")
	var bench_cam: Camera3D = reunion.get_node("Garden/BenchCamera")
	var top: Control = main.get_node("HUD/BarTop")
	var bottom: Control = main.get_node("HUD/BarBottom")
	check(bench_cam.current and bench.to_local(bench_cam.global_position).z < -1.0, "bench conversation seen from the front")
	check(top.offset_bottom > 100 and bottom.offset_top < -100, "both black bars frame the bench")
	check(player.get_node("Body").is_visible_in_tree() and SitPose.on(player).influence > 0.99
		and player.global_position.distance_to(garden.get_node("Bench/Seat2").global_position) < 0.05, "Daniel is seated beside Grandma")
	var picture := Rect2(0.05, 0.13, 0.90, 0.73)
	for person: Node3D in [player, eleanor2]:
		var face := person.global_position + Vector3.UP * 1.20
		check(bench_cam.is_position_in_frustum(face) and picture.has_point(bench_cam.unproject_position(face) / root.get_visible_rect().size),
			"%s is framed between the bars" % person.name)
	check(await until(func() -> bool: return main.get_node("HUD/Prompt").label == "Stand up" and (main.get_node("HUD/Prompt") as Control).modulate.a > 0.9, 10.0), "prompt: Stand up")
	await tap()
	check(await until(func() -> bool: return story.reunited and not player.input_locked, 10.0), "he gets up; done")
	check(main.get_node("Player/Camera3D").current and SitPose.on(player).influence < 0.01
		and top.offset_bottom < 1 and bottom.offset_top > -1, "standing restores the player's camera and the full frame")
	check(await until(func() -> bool: return (reunion.get_node("Eleanor/Talk") as Interactable).enabled, 30.0), "Grandma back at her pots, a word from her on E")
	check(portrait.get_node_or_null("AfterLook") != null, "the portrait gives a thought now")
	player.global_position = Vector3(-4.1, 0.0, 1.6)
	check(await until(func() -> bool: return subtitle().begins_with("Grandpa used to ask"), 4.0), "inside, Grandpa's figure catches his eye")
	Engine.time_scale = 1.0
	print("DONE fails=%d" % fails)
	quit(fails)
