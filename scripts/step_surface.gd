class_name StepSurface
extends RefCounted
## Which footstep sound the floor at a spot makes, for the player (player.gd) and for anyone a cutscene walks
## (walker_steps.gd). A floor tagged with the metadata "surface" ("wood", "stone" or "grass", on the collider or a
## parent such as a CSG combiner) decides it. Untagged floors fall back to a guess from position: the house
## footprint and the porch are wood, the basement is concrete, everything else is grass.

const WOOD := preload("res://assets/audio/footsteps/steps_wood.tres")
const GRASS := preload("res://assets/audio/footsteps/steps_grass.tres")
const CONCRETE := preload("res://assets/audio/footsteps/steps_concrete.tres")


static func sound_at(in_world: Node3D, pos: Vector3, exclude: Array[RID] = []) -> AudioStream:
	match surface_at(in_world, pos, exclude):
		&"wood": return WOOD
		&"stone": return CONCRETE
		&"grass": return GRASS
	if pos.y < -0.5:
		return CONCRETE  # basement
	var in_house := absf(pos.x) < 7.0 and absf(pos.z) < 6.0
	var on_porch := absf(pos.x) < 1.7 and pos.z > 6.0 and pos.z < 8.1
	return WOOD if in_house or on_porch else GRASS


## The "surface" metadata of what's under `pos`, or &"" if it has none.
static func surface_at(in_world: Node3D, pos: Vector3, exclude: Array[RID] = []) -> StringName:
	var from := pos + Vector3.UP * 0.3
	var query := PhysicsRayQueryParameters3D.create(from, from + Vector3.DOWN * 0.8, 1, exclude)
	var n: Object = in_world.get_world_3d().direct_space_state.intersect_ray(query).get("collider")
	while n is Node and not n is Viewport:
		if n.has_meta(&"surface"):
			return StringName(n.get_meta(&"surface"))
		n = n.get_parent()
	return &""
