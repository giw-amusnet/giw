class_name HouseWear
## How worn the inside of the present-day house looks: the flat paint on its walls, ceilings, built-in fittings and
## doors (the team's colours: warm_beige_wall_paint.tres, csg_box_sage.tres, snow_white_door_paint.tres...) is swapped
## for the worn-surface shader (shaders/worn_surface.gdshaderinc) with the same colour, at `wear` 0..1. Textured
## materials (floors, models), glass and anything that glows are left alone, and so is the outside (its cladding has
## its own weathering and the grandfather's repairs).
## Call it on a house that isn't in the tree yet, or is, before its first frame (story_house.gd does it in _enter_tree).

const WALL := preload("res://shaders/worn_wall.gdshader")
const DOOR := preload("res://shaders/worn_door.gdshader")
const STAINS := preload("res://assets/textures/decrepit_wallpaper/decrepit_wallpaper_diff.jpg")
const FLAKING := preload("res://assets/textures/wood_peeling_paint_weathered/wood_peeling_paint_weathered_diff.jpg")
## Doors flake this much at full wear.
const DOOR_PEEL := 0.7
## How far the stained texture replaces the paint on doors (walls: all the way).
const DOOR_PAPER := 0.6

## Nodes of the house the wear doesn't reach.
const OUTSIDE: Array[StringName] = [&"Exterior", &"WorldEnvironment"]


## `parts`: the house's children to wear (all of them but OUTSIDE).
static func cover(parts: Array, wear: float) -> void:
	if wear <= 0.0:
		return
	var swapped := {}  # original material -> worn copy, so shared paint stays shared
	for child: Node in parts:
		if child.name not in OUTSIDE:
			_cover(child, wear, swapped)


## The outside trim (door surround, window frames, porch posts: the material `trim`) under `shell`, worn and flaking
## like the doors until the grandfather repaints it (restored_exterior.gd).
static func cover_trim(shell: Node, trim: Material, wear: float) -> void:
	var paint := trim as StandardMaterial3D
	if wear <= 0.0 or paint == null:
		return
	var worn := _make(paint, wear, true)
	for n in shell.find_children("*", "CSGShape3D", true, false):
		if "material" in n and n.material == trim:
			n.material = worn


static func _cover(node: Node, wear: float, swapped: Dictionary) -> void:
	if node is CSGShape3D and "material" in node:
		node.material = _worn(node.material, wear, swapped)
	elif node is MeshInstance3D:
		var mesh_node := node as MeshInstance3D
		if mesh_node.material_override:
			mesh_node.material_override = _worn(mesh_node.material_override, wear, swapped)
	for child in node.get_children():
		_cover(child, wear, swapped)


static func _worn(material: Material, wear: float, swapped: Dictionary) -> Material:
	if material in swapped:
		return swapped[material]
	var paint := material as StandardMaterial3D
	if paint == null or paint.albedo_texture or paint.emission_enabled \
			or paint.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED or paint.albedo_color.a < 1.0:
		swapped[material] = material
		return material
	var worn := _make(paint, wear, paint.cull_mode == BaseMaterial3D.CULL_DISABLED)
	swapped[material] = worn
	return worn


static func _make(paint: StandardMaterial3D, wear: float, door: bool) -> ShaderMaterial:
	var worn := ShaderMaterial.new()
	worn.shader = DOOR if door else WALL
	worn.set_shader_parameter(&"albedo_color", paint.albedo_color)
	worn.set_shader_parameter(&"roughness_value", paint.roughness)
	worn.set_shader_parameter(&"wear", wear)
	worn.set_shader_parameter(&"stain_tex", STAINS)
	worn.set_shader_parameter(&"peel_tex", FLAKING)
	worn.set_shader_parameter(&"peel", DOOR_PEEL if door else 0.0)
	worn.set_shader_parameter(&"paper", DOOR_PAPER if door else 1.0)
	return worn
