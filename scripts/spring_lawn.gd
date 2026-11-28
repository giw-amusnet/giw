extends Node
## Give this visit a spring lawn using a local copy of the yard's ground material.

@export var tint := Color(0.46, 0.66, 0.3)


func _ready() -> void:
	var terrain := get_node_or_null(^"../../../Yard/Terrain/Ground") as MeshInstance3D
	if terrain:
		var spring := terrain.material_override.duplicate() as ShaderMaterial
		spring.set_shader_parameter(&"grass_tint", tint)
		terrain.material_override = spring
		var fields := terrain.get_node_or_null("../../OuterFields") as MeshInstance3D
		if fields:
			fields.material_override = spring
		return
	var ground := get_node_or_null(^"../../../Ground")
	if ground == null:
		return
	var done := {}
	for box: CSGBox3D in ground.find_children("*", "CSGBox3D", false, false):
		var mat := box.material as StandardMaterial3D
		if mat == null or mat.albedo_texture == null or not "grass" in mat.albedo_texture.resource_path:  # not the path stones
			continue
		if not done.has(mat):
			var green: StandardMaterial3D = mat.duplicate()
			green.albedo_color = tint
			done[mat] = green
		box.material = done[mat]
