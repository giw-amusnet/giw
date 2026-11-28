@tool
extends Node3D

const PLANK_ROUGHNESS := preload("res://assets/textures/weathered_brown_planks/weathered_brown_planks_rough.jpg")


func prepare_for_planting() -> void:
	$FrontGarden.free()
	for node in find_children("*", "Node3D", true, false):
		if node is FlowerPot:
			node.flowers = 0


func apply_garden_reflections(reflection_layer: int) -> void:
	var top: MeshInstance3D = $PottingBench/Top
	var damp_wood := top.material_override.duplicate() as StandardMaterial3D
	damp_wood.roughness_texture = PLANK_ROUGHNESS
	damp_wood.roughness = 0.58
	damp_wood.clearcoat_enabled = true
	damp_wood.clearcoat = 0.65
	damp_wood.clearcoat_roughness = 0.2
	top.material_override = damp_wood
	top.layers |= reflection_layer

	var iron := $Bench/Side1.material_override.duplicate() as StandardMaterial3D
	iron.albedo_color = Color(0.24, 0.25, 0.24)
	iron.metallic = 0.78
	iron.roughness = 0.34
	for part: MeshInstance3D in [$Bench/Side1, $Bench/Side2, $Bench/Post1, $Bench/Post2]:
		part.material_override = iron
		part.layers |= reflection_layer
