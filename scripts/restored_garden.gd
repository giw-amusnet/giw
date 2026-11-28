@tool
extends Node3D

@export var garden_environment: Environment
@export var camera_attributes: CameraAttributesPractical
@export var front_window_glass: ShaderMaterial


## The story return and the map previews share this garden on a fresh instance of the dark house.
func apply_to(house: Node3D, _furnishings: Node3D, keep_arrival_weather := false) -> void:
	var exterior: Node3D = house.get_node("Exterior")
	var yard: Node3D = exterior.get_node("Yard")
	transform = exterior.transform * yard.transform
	var present := exterior.get_node("Now")
	for old_growth in ["Trees", "Deadwood", "Weeds"]:
		present.get_node(old_growth).free()
	if keep_arrival_weather:
		$EveningSun.hide()
		$WindowReflections.hide()
		return

	yard.get_node("Terrain/Ground").set_instance_shader_parameter(&"evening_ridge", true)
	yard.get_node("OuterFields").set_instance_shader_parameter(&"evening_ridge", true)
	var world_environment: WorldEnvironment = house.get_node("WorldEnvironment")
	world_environment.environment = garden_environment
	if not world_environment.camera_attributes:
		world_environment.camera_attributes = camera_attributes
	house.get_node("MorningSun").hide()

	present.get_node("GroundMist").hide()
	present.get_node("NoMistIndoors").hide()
	present.get_node("Wind").volume_db = -18.0
	var garden_windows: int = $WindowReflections.reflection_mask
	for group in ["Structure/WindowGlass", "Upstairs/Structure/WindowGlass"]:
		for pane: MeshInstance3D in house.get_node(group).get_children():
			var size := pane.get_aabb().size
			if pane.position.z > 0.0 and size.z < size.x:
				pane.material_override = front_window_glass
				pane.layers = garden_windows
	for pane: MeshInstance3D in present.get_node("WindowGrime").get_children():
		pane.set_instance_shader_parameter(&"garden_glass", true)
		if pane.basis.z.z > 0.9:
			pane.layers = garden_windows
	var living_window: MeshInstance3D = present.get_node("LivingWindowDust")
	living_window.set_instance_shader_parameter(&"garden_glass", true)
	living_window.layers = garden_windows
