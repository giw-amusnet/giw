extends Node
## In the past the yard is a spring lawn: while this is loaded, the yard's withered grass (Exterior/Ground) is tinted
## green. Lives in scenes/then/exterior_then.tscn, so it only exists in the past.

@export var tint := Color(0.46, 0.66, 0.3)


func _ready() -> void:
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
