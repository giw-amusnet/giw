class_name Highlight
extends RefCounted
## Marks something the player can take with a soft glow (shaders/highlight.gdshader as each mesh's
## material_overlay). Highlight.set_on(node, 0.5) for "can be taken", ~1.2 for "in reach", 0 to clear.

const SHADER := preload("res://shaders/highlight.gdshader")


static func set_on(node: Node, strength: float) -> void:
	var mat: ShaderMaterial = null
	if strength > 0.0:
		mat = ShaderMaterial.new()
		mat.shader = SHADER
		mat.set_shader_parameter(&"strength", strength)
	var all: Array[Node] = node.find_children("*", "GeometryInstance3D", true, false)
	if node is GeometryInstance3D:
		all.append(node)
	for g: GeometryInstance3D in all:
		g.material_overlay = mat
