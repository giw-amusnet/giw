extends SceneTree
## Preview presets and independent restoration combinations. Run with --headless -s.

const MAPS := [
	"res://scenes/stages/01_arrival.tscn",
	"res://scenes/stages/02_grandmother.tscn",
	"res://scenes/stages/03_grandfather.tscn",
	"res://scenes/stages/04_parents.tscn",
]
const PRESETS := [0, 1, 3, 7]

var failures := 0
var arrival_indoor_energy: float


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var era := root.get_node("Era")
	var authored_garden: Dictionary
	var garden_before_planting: Dictionary
	var arrival_weather: Array
	var garden_weather: Array

	for i in MAPS.size():
		era.current = era.Period.THEN
		if change_scene_to_file(MAPS[i]) != OK:
			quit(1)
			return
		await scene_changed
		await physics_frame
		_check_map(PRESETS[i])
		if PRESETS[i] == 7:
			_check_sitting_room_route()
		if PRESETS[i] == 0:
			arrival_weather = _outdoor_weather()
		if PRESETS[i] == 1:
			authored_garden = _garden_layout()
			garden_before_planting = _garden_layout(true)
			garden_weather = _outdoor_weather()
			var lens := current_scene.get_node("House/RestoredGarden/EveningSun/LensGlare") as MeshInstance3D
			var player := current_scene.get_node("Player") as Node3D
			for z in [10.0, 6.3, 3.0]:
				player.position = Vector3(0.0, 0.1, z)
				await process_frame
				await process_frame
				var exposure: float = lens.get_instance_shader_parameter(&"daylight_exposure")
				if z == 6.3:
					check(exposure > 0.0 and exposure < 1.0, "the doorway blends the outdoor flare")
				else:
					check(is_equal_approx(exposure, 1.0 if z == 10.0 else 0.0), "outdoor flare at Z %s" % z)
		check(era.is_now(), "map shows the present after a historical scene")
		check(not current_scene.get_node("House/Doors/FrontDoor").locked, "front door can be opened")

	# Revisit the neglected map, then apply each restoration without its usual predecessors.
	for mask in [0, 4, 6, 2, 5, 1, 0]:
		current_scene.restorations = mask
		await process_frame
		await process_frame
		_check_map(mask)

	# Use the actual story scenes, including the same property in Grandma's and Grandpa's memories.
	for scene in ["past_may_2001", "present_garden", "memory_grandpa"]:
		if change_scene_to_file("res://scenes/%s.tscn" % scene) != OK:
			quit(1)
			return
		await scene_changed
		await physics_frame
		var layout := _garden_layout()
		var expected := garden_before_planting if scene == "past_may_2001" else authored_garden
		check(layout.size() == expected.size(), "%s has the expected garden scenery" % scene)
		for path in expected:
			if layout.get(path) != expected[path]:
				check(false, "%s differs from stage 02 at %s" % [scene, path])
				break
		var expected_weather := arrival_weather if scene == "past_may_2001" else garden_weather
		check(_outdoor_weather() == expected_weather, "%s uses the matching stage's sun, sky and fog" % scene)

	print("House map checks: %d failures" % failures)
	quit(failures)


## Compare scene instances, rendered meshes and the settings of procedurally grown pots in their world positions.
func _garden_layout(before_planting := false) -> Dictionary:
	var house := current_scene.get_node("House")
	var beds := house.get_node_or_null("Garden/FrontGarden")
	var layout := {}
	for path in ["Garden", "RestoredGarden/Trees", "RestoredGarden/Grass", "RestoredGarden/RoadsideTrees",
			"Exterior/Yard", "Exterior/Lane/TerrainRoad", "Exterior/Now/Car"]:
		var branch := house.get_node_or_null(path)
		check(branch != null, "shared garden scenery at " + path)
		if not branch:
			continue
		for node: Node3D in [branch] + branch.find_children("*", "Node3D", true, true):
			if before_planting and beds and (node == beds or beds.is_ancestor_of(node)):
				continue
			var part := [node.scene_file_path, node.global_transform, node.is_visible_in_tree()]
			if node is MeshInstance3D and node.mesh:
				part.append(node.mesh.resource_path)
			elif node is MultiMeshInstance3D and node.multimesh:
				part.append(node.multimesh.resource_path)
			elif node is CollisionShape3D and node.shape:
				part.append(node.shape.resource_path)
			elif node is FlowerPot:
				part.append_array([node.get_script().resource_path, node.pot_seed, 0 if before_planting else node.flowers, node.soil, node.tipped])
			layout[house.get_path_to(node)] = part
	return layout


func _outdoor_weather() -> Array:
	var house := current_scene.get_node("House")
	var env: Environment = house.get_node("WorldEnvironment").environment
	var foggy := (env.volumetric_fog_enabled and env.volumetric_fog_density > 0.0) or (env.fog_enabled and env.fog_density > 0.0)
	var weather := [env.sky.resource_path, foggy, house.get_node("Exterior/Now/GroundMist").is_visible_in_tree()]
	for sun: DirectionalLight3D in house.find_children("*", "DirectionalLight3D", true, false):
		if sun.is_visible_in_tree() and sun.light_energy > 0.0:
			weather.append([house.get_path_to(sun), sun.global_transform, sun.light_color, sun.light_energy])
	return weather


func _check_map(mask: int) -> void:
	var house := current_scene.get_node("House")
	var garden := bool(mask & 1)
	var exterior := bool(mask & 2)
	var interior := bool(mask & 4)
	var midday := mask == 1
	var environment: Environment = house.get_node("WorldEnvironment").environment
	var mist: FogVolume = house.get_node("Exterior/Now/GroundMist")
	var morning_sun: DirectionalLight3D = house.get_node("MorningSun")
	if mask == 0:
		arrival_indoor_energy = house.get_node("Neglect/IndoorAmbient").ambient_color_energy
	check(current_scene.restorations == mask, "preset %d" % mask)
	check(house.has_node("Garden/FrontGarden") == garden, "garden beds")
	check(house.has_node("Garden/Label") == garden, "Maggie's garden label")
	if garden:
		check(house.get_node("Garden/Bench").scene_file_path == "res://scenes/props/garden_bench.tscn", "Grandma's original bench")
		check(house.get_node("Garden/PottingBench").scene_file_path == "res://scenes/props/potting_bench.tscn", "Grandma's original potting bench")
		check(not mist.visible, "the arrival mist clears from the garden")
		var garden_sun: DirectionalLight3D = house.get_node("RestoredGarden/EveningSun")
		check(garden_sun.visible and garden_sun.shadow_enabled and not morning_sun.visible, "restored garden uses its own shadow-casting sun")
		var elevation := rad_to_deg(asin(garden_sun.global_basis.z.normalized().y))
		if midday:
			var sunlight := garden_sun.light_color
			check(elevation > 40.0 and sunlight.r > sunlight.g and sunlight.g > sunlight.b and sunlight.r - sunlight.b > 0.18,
				"the grandmother stage has high, golden daylight")
		else:
			check(elevation < 25.0, "later restorations retain the low evening sun")
		var lens: MeshInstance3D = garden_sun.get_node("LensGlare")
		check((lens.get_instance_shader_parameter(&"check_camera_shadow") == true) == midday, "lunchtime glare follows sunlight at the camera")
		var player_camera: Camera3D = current_scene.get_node("Player/Camera3D")
		var probe: ReflectionProbe = house.get_node("RestoredGarden/WindowReflections")
		check((player_camera.cull_mask & lens.layers) != 0 and (probe.cull_mask & lens.layers) == 0, "camera sees the lens flare and window reflections exclude it")
		if midday:
			var pane: MeshInstance3D = house.get_node("Structure/WindowGlass/Glass2")
			var reflectance = pane.material_override.get_shader_parameter(&"face_reflectance")
			check(reflectance is float and reflectance > 0.04 and (pane.layers & probe.reflection_mask) != 0,
				"front glass reflects the garden even on the straight approach")
			var fill: ReflectionProbe = house.get_node("Neglect/IndoorAmbient")
			check(fill.ambient_color_energy > arrival_indoor_energy, "lunchtime skylight reaches the interior")
			for path in ["LivingWindowDust", "WindowGrime/Glass6"]:
				var dirt: MeshInstance3D = house.get_node("Exterior/Now/" + path)
				var opacity = dirt.get_instance_shader_parameter(&"indoor_grime_opacity")
				check(opacity is float and opacity > 0.0 and opacity < 1.0 and dirt.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,
					"daylight passes through the remaining grime on %s" % path)
		var top: MeshInstance3D = house.get_node("Garden/PottingBench/Top")
		var finish := top.material_override as BaseMaterial3D
		check(finish != null and finish.clearcoat_enabled == midday, "the polished bench top belongs to the grandmother stage")
		check(((top.layers & probe.reflection_mask) != 0) == midday, "the grandmother's bench top receives local garden reflections")
	else:
		check(mist.visible and mist.shape == RenderingServer.FOG_VOLUME_SHAPE_ELLIPSOID, "local arrival mist")
		check(morning_sun.visible and morning_sun.shadow_enabled and morning_sun.light_volumetric_fog_energy > 0.0, "morning sun illuminates the mist")
	check(house.has_node("Exterior/Now/Trees") != garden, "original bare trees")
	var outdoor_fog := (environment.volumetric_fog_enabled and environment.volumetric_fog_density > 0.0
		or environment.fog_enabled and environment.fog_density > 0.0)
	check(outdoor_fog != garden, "only the morning has outdoor fog")
	check(house.has_node("RestoredGarden/IndoorDust") == midday, "the lunchtime dust stays indoors")
	check(house.has_node("Exterior/Now/WindowDamage") != exterior, "window boards")
	check(house.has_node("Exterior/Shell/Porch/PorchRail") == exterior, "repaired porch")
	check(house.has_node("Exterior/Shell/Porch/PorchLantern/Glow") == exterior, "porch light follows the exterior repair")
	check(house.has_node("Neglect") != interior, "indoor decay")
	_check_sitting_room(house, interior)
	var repair_lights := exterior and not interior
	var dim_lamps := house.find_children("DimLamplight", "OmniLight3D", true, false)
	var lamp_count := 0 if interior else (4 if repair_lights else 1)
	check(dim_lamps.size() == lamp_count, "oil lamp count for the current restoration")
	for path in ["Hallway/Bulb", "Hallway/DimBulb", "Upstairs/Landing/DyingBulb"]:
		var light := house.get_node_or_null(path + "/BulbLight") as OmniLight3D
		check((light != null) == repair_lights, "working repair-stage bulb at " + path)
		if light:
			check(light.is_visible_in_tree() and light.shadow_enabled and light.light_energy > 0.0
				and house.get_node(path + "/CSGBox3D").material.emission_enabled, "lit globe at " + path)
	var table_lights := house.find_children("TableLight", "OmniLight3D", true, false)
	check(table_lights.size() == (1 if repair_lights or interior else 0), "one kitchen pendant after repairs")
	check(house.has_node("LivingRoom/vintage_oil_lamp/DimLamplight") == (not interior and not midday), "the sitting-room oil lamp is out at lunchtime")
	var pendant := house.get_node_or_null("Hallway/DimBulb/DimLamplight") as OmniLight3D
	check((pendant != null) == midday, "only lunchtime uses the rear corridor pendant")
	if pendant:
		check(pendant.is_visible_in_tree() and pendant.shadow_enabled and pendant.light_energy > 0.0 and
			pendant.light_color.r > pendant.light_color.b and house.find_children("*", "OmniLight3D", true, false).size() == 1,
			"one warm shadow-casting corridor light is on")
	check(house.has_node("RestoredInterior/Kitchen/FruitBowl") == interior, "food on the kitchen table")
	check(house.has_node("Hallway/Pictures/HallPicture1/Photo/FramedPrint") == interior, "hallway art")
	for path in ["Structure/Walls/CSGBox3D5", "Upstairs/Structure/Walls/CSGBox3D5"]:
		var hall: CSGBox3D = house.get_node(path)
		check(hall.material.albedo_color.is_equal_approx(Color("#b9a07b")), "warm beige hall and landing in every stage")
	for path in ["Structure/Walls/CSGBox3D17", "Upstairs/Structure/Walls/CSGBox3D21"]:
		var room: CSGBox3D = house.get_node(path)
		check(room.material.albedo_color.is_equal_approx(Color("#92a18a")), "sage kitchen and box room in every stage")
	var bathroom_wall: CSGBox3D = house.get_node("Upstairs/Structure/Walls/CSGBox3D17")
	var bathroom_floor: CSGBox3D = house.get_node("Upstairs/Structure/Floor/CSGBox3D2")
	check(bathroom_wall.material.resource_path.ends_with("/restored_bathroom_wall.tres") == interior, "bathroom wall tile")
	var floor_finish := bathroom_floor.material as ShaderMaterial
	var tiled_floor := floor_finish != null and floor_finish.shader.resource_path.ends_with("/restored_bathroom_floor.gdshader")
	check(tiled_floor == interior, "bathroom floor tile")
	check(house.has_node("Exterior/Yard/Fence/Gate"), "accessible yard")
	check(house.get_node("Exterior/Yard/Terrain/Collision").shape != null, "terrain collision")
	var workshop: Node3D = house.get_node("Exterior/Shed")
	var yard_ground: MeshInstance3D = house.get_node("Exterior/Yard/Terrain/Ground")
	var ground_paint: ShaderMaterial = yard_ground.material_override
	check(yard_ground.get_instance_shader_parameter(&"workshop_path") == true
		and ground_paint.get_shader_parameter(&"workshop_mask") is Texture2D,
		"the walk to the workshop is painted on the yard in every stage")
	check(workshop.scene_file_path == "res://scenes/props/shed.tscn" and workshop.is_visible_in_tree()
		and workshop.has_node("DoorLeft") and workshop.has_node("DoorRight") and workshop.has_node("Workbench/UnfinishedBird"),
		"the original workshop stands beside the house in every stage")
	var fields: MeshInstance3D = house.get_node("Exterior/Yard/OuterFields")
	var woods: MultiMeshInstance3D = house.get_node("Exterior/Yard/Woodland")
	var lane: MeshInstance3D = house.get_node("Exterior/Lane/TerrainRoad/Surface")
	var bends: MeshInstance3D = house.get_node("Exterior/Lane/TerrainRoad/Bends")
	check(fields.get_aabb().size.x > house.get_node("Exterior/Yard/Terrain/Ground").get_aabb().size.x
		and woods.multimesh.instance_count > 0 and bends.get_aabb().size.x > lane.get_aabb().size.x,
		"the lane continues into wooded countryside in every stage")


func _check_sitting_room(house: Node3D, restored: bool) -> void:
	var room := house.get_node("LivingRoom")
	var sitting := room.get_node("SittingRoom")
	check(sitting.has_node("Chesterfield/Leather/chesterfield") and sitting.has_node("Wingback/Leather/wingback"),
		"same tufted seating in every stage")
	check(not room.has_node("Furniture/CoveredSofa") and not room.has_node("ArmChair_01"), "old seating is replaced")
	check(sitting.has_node("Chesterfield/Textiles/WineThrow") == restored, "sofa dressing only in the restored room")
	check(sitting.find_children("*", "OmniLight3D", true, false).size() == (3 if restored else 0),
		"sconces and shaded lamp only work in the restored room")
	var fixture: MeshInstance3D = sitting.get_node("LeftSconce/Brass/wall_sconce")
	var lit_shades := 0
	for surface in fixture.mesh.get_surface_count():
		var material := fixture.get_active_material(surface) as StandardMaterial3D
		if material.emission_enabled:
			lit_shades += 1
	check(lit_shades == (1 if restored else 0), "sconce shades only glow in the restored room")
	var chair: Node3D = sitting.get_node("Wingback")
	check(is_equal_approx(chair.position.x, -3.59 if restored else -4.7), "chair is rearranged only after the interior restoration")


func _check_sitting_room_route() -> void:
	var house: Node3D = current_scene.get_node("House")
	var player: CharacterBody3D = current_scene.get_node("Player")
	var body: CollisionShape3D = player.get_node("CollisionShape3D")
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = body.shape
	query.collision_mask = player.collision_mask
	query.exclude = [player.get_rid()]
	var route: Array[Vector3] = [
		Vector3(-0.8, 0.05, 3.0), Vector3(-5.05, 0.05, 3.0),
		Vector3(-5.05, 0.05, 1.50), Vector3(-4.25, 0.05, 1.50),
	]
	for step in range(route.size() - 1):
		query.transform.origin = route[step] + body.position
		query.motion = route[step + 1] - route[step]
		var motion := house.get_world_3d().direct_space_state.cast_motion(query)
		check(is_equal_approx(motion[0], 1.0), "clear route from the door to the family portrait, segment %d" % step)


func check(ok: bool, label: String) -> void:
	if not ok:
		failures += 1
		push_error("%s (restorations %s)" % [label, current_scene.restorations])
