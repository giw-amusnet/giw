@tool
extends Node3D

const WALLPAPER := preload("res://assets/textures/sitting_room/faded_floral_wallpaper.jpg")
const WALLPAPER_NORMAL := preload("res://assets/textures/Wallpaper001A/Wallpaper001A_nor.jpg")
const LEATHER_GRAIN := preload("res://assets/textures/sitting_room/leather_grain.jpg")
const LEATHER_NORMAL := preload("res://assets/textures/sitting_room/leather_grain_normal.png")


func apply_to(house: Node3D, restored: bool) -> void:
	var room := house.get_node("LivingRoom")
	room.get_node("Furniture/CoveredSofa").free()
	room.get_node("Furniture/CSGBox3D").free()
	room.get_node("ArmChair_01").free()
	var coffee_table: Node3D = room.get_node("WoodenTable_01")
	var side_table: Node3D = room.get_node("ClassicNightstand_01")
	var wingback: Node3D = get_node("Wingback")
	var sofa: Node3D = get_node("Chesterfield")
	var rug: MeshInstance3D = get_node("Rug")

	if restored:
		coffee_table.position = Vector3(-3.53, 0, 4.61)
		coffee_table.rotation_degrees.y = -90.0
		side_table.position = Vector3(-2.94, 0, 5.61)
		side_table.rotation_degrees.y = -125.0
		room.get_node("vintage_oil_lamp").free()
		_finish_walls_and_door(house)
		_finish_coffee_table(coffee_table)
		for fixture in [$LeftSconce, $RightSconce, $RestoredDetails/ReadingLamp]:
			_glow(fixture)
	else:
		get_node("RestoredDetails").free()
		sofa.get_node("Textiles").free()
		wingback.get_node("ChairCushion").free()
		sofa.position = Vector3(-6.32, 0, 4.44)
		sofa.rotation_degrees.y = 82.0
		wingback.position = Vector3(-4.7, 0, 2.20)
		wingback.rotation_degrees.y = 165.0
		rug.position = Vector3(-4.47, 0.016, 2.56)
		rug.rotation_degrees.y = -13.0
		var faded := rug.material_override.duplicate() as StandardMaterial3D
		faded.albedo_color = Color("#817879")
		rug.material_override = faded

	_finish_leather(sofa, restored)
	_finish_leather(wingback, restored)


func _finish_leather(seat: Node3D, restored: bool) -> void:
	var upholstery := seat.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D
	for surface in upholstery.mesh.get_surface_count():
		var material := upholstery.get_active_material(surface) as StandardMaterial3D
		if "leather" not in material.resource_name.to_lower():
			continue
		var finish := material.duplicate() as StandardMaterial3D
		finish.albedo_texture = LEATHER_GRAIN
		finish.normal_enabled = true
		finish.normal_texture = LEATHER_NORMAL
		finish.normal_scale = 0.29
		finish.uv1_triplanar = true
		finish.uv1_scale = Vector3.ONE * 1.65
		finish.roughness = material.roughness + 0.06
		finish.albedo_color = material.albedo_color.darkened(0.12)
		if not restored:
			finish.albedo_color = finish.albedo_color.lerp(Color("#51453c"), 0.32)
			finish.roughness = 0.75
		upholstery.set_surface_override_material(surface, finish)


func _finish_walls_and_door(house: Node3D) -> void:
	var wallpaper := StandardMaterial3D.new()
	wallpaper.albedo_color = Color("#ad8c64")
	wallpaper.albedo_texture = WALLPAPER
	wallpaper.normal_enabled = true
	wallpaper.normal_texture = WALLPAPER_NORMAL
	wallpaper.normal_scale = 0.38
	wallpaper.uv1_triplanar = true
	wallpaper.uv1_scale = Vector3.ONE * 0.83
	wallpaper.roughness = 0.91
	var walls := house.get_node("Structure/Walls")
	for panel in range(9, 13):
		walls.get_node("CSGBox3D%d" % panel).material = wallpaper

	var door := house.get_node("Doors/LivingRoomDoor")
	var stain := StandardMaterial3D.new()
	stain.albedo_color = Color("#745139")
	stain.roughness = 0.72
	stain.cull_mode = BaseMaterial3D.CULL_DISABLED
	door.get_node("Hinge/Leaf").material_override = stain
	for board: CSGBox3D in door.get_node("Frame").get_children():
		board.material = stain
	door.start_open = 1.0


func _finish_coffee_table(table: Node3D) -> void:
	var model := table.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D
	var finish := model.get_active_material(0).duplicate() as StandardMaterial3D
	finish.albedo_color = finish.albedo_color.darkened(0.25)
	finish.roughness = 0.83
	finish.metallic_specular = 0.21
	model.set_surface_override_material(0, finish)


func _glow(fixture: Node3D) -> void:
	var model := fixture.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D
	for surface in model.mesh.get_surface_count():
		var material := model.get_active_material(surface) as StandardMaterial3D
		if material.resource_name == "Parchment shade":
			var shade := material.duplicate() as StandardMaterial3D
			shade.emission_enabled = true
			shade.emission = Color("#ffcc80")
			shade.emission_energy_multiplier = 0.25
			model.set_surface_override_material(surface, shade)
