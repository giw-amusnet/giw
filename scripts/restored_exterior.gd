@tool
extends RefCounted
## Grandfather's repairs, applied to a fresh house before its era-specific nodes enter the tree.

const CLAPBOARD := preload("res://assets/materials/restored_clapboard.tres")
const TRIM := preload("res://assets/materials/snow_white_door_paint.tres")
const PORCH_LANTERN := preload("res://scenes/props/porch_lantern.tscn")
const KITCHEN_PENDANT := preload("res://scenes/props/kitchen_pendant.tscn")


static func apply(house: Node3D) -> void:
	house.get_node("Doors/FrontDoor").weathered_wood = false
	var exterior := house.get_node("Exterior")
	var shell := exterior.get_node("Shell")
	var cladding := shell.get_node("Cladding")
	var old_siding: Material = cladding.get_node("CSGBox3D").material
	var old_trim: Material = shell.get_node("Porch/CSGBox3D2").material
	for board: CSGBox3D in cladding.get_children():
		if board.material == old_siding:
			board.material = CLAPBOARD
		elif board.material == old_trim:
			board.material = TRIM

	var porch := shell.get_node("Porch")
	for timber: CSGBox3D in porch.get_children():
		if timber.material == old_trim:
			timber.material = TRIM
	var rail := exterior.get_node("Then/Dressing/PorchRail") as CSGBox3D
	rail.owner = null
	rail.reparent(porch, false)
	rail.material = TRIM
	porch.add_child(PORCH_LANTERN.instantiate())

	var roof := shell.get_node("Roof")
	var west: CSGBox3D = roof.get_node("CSGBox3D")
	var east: CSGBox3D = roof.get_node("CSGBox3D2")
	east.basis = west.basis
	east.position.y = west.position.y
	var slate := west.material.duplicate() as StandardMaterial3D
	slate.albedo_color = Color(0.69, 0.74, 0.78)
	for panel in roof.get_children():
		if panel is CSGPolygon3D:
			panel.material = CLAPBOARD
		elif panel.operation == CSGShape3D.OPERATION_SUBTRACTION:
			panel.free()
		elif panel.material == old_trim:
			panel.material = TRIM
		else:
			panel.material = slate
	shell.get_node("PorchRoof/CSGBox3D").material = slate
	for brick: CSGBox3D in shell.get_node("Chimney").get_children():
		if brick.operation == CSGShape3D.OPERATION_SUBTRACTION:
			brick.free()

	# Keep the intact crossbars and glass that the present-day era normally removes.
	for group in ["Structure/WindowFrames", "Structure/WindowGlass", "Upstairs/Structure/WindowGlass"]:
		for part in house.get_node(group).get_children():
			if part.is_in_group(&"era_then"):
				part.remove_from_group(&"era_then")
	for damage in ["WindowDamage", "WindowGrime", "LivingWindowDust", "PorchDamage"]:
		exterior.get_node("Now").get_node(damage).free()


static func light_fixtures(house: Node3D) -> void:
	house.get_node("Kitchen").add_child(KITCHEN_PENDANT.instantiate())
	var oil_light: OmniLight3D = house.get_node("LivingRoom/vintage_oil_lamp/DimLamplight")
	oil_light.light_color = Color(1.0, 0.72, 0.44)
	oil_light.omni_range = 4.1
	for room in ["Study", "Bedroom", "Upstairs/SewingRoom"]:
		# All four oil lamps share the same model and wick position.
		house.get_node(room + "/vintage_oil_lamp").add_child(oil_light.duplicate())

	var opal := StandardMaterial3D.new()
	opal.emission_enabled = true
	opal.emission = Color(1.0, 0.80, 0.60)
	opal.emission_energy_multiplier = 1.5
	for path in ["Hallway/Bulb", "Hallway/DimBulb", "Upstairs/Landing/DyingBulb"]:
		var fixture: CSGCombiner3D = house.get_node(path)
		fixture.get_node("CSGBox3D").material = opal
		var light := OmniLight3D.new()
		light.name = "BulbLight"
		light.light_color = opal.emission
		light.light_energy = 2.1
		light.light_size = 0.065
		light.omni_range = 4.25
		light.shadow_enabled = true
		fixture.add_child(light)
