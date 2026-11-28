class_name FamilyHouse
## The Reeds' house once it's looked after again (Story_Outline.md, "Present states", P2): Grandpa and Henry mended
## it a bit each week. house.tscn is the worn house of the original present; call mend() from a scene's _ready,
## with the House instance, for the present after the second visit (present_honey.gd).

## era_now nodes that aren't damage: the daylight, and what still stands outside in late autumn.
const KEEP_IN_AUTUMN: Array[StringName] = [&"MorningSun", &"Trees", &"Wind", &"Car"]


## Everything tagged era_now (dust, debris, dust sheets, boarded and broken windows, the holes in the roof and
## chimney, fallen slates, the shed's cobwebs) goes, except the nodes named in `keep`. The fog thins.
static func mend(house: Node3D, keep: Array[StringName]) -> void:
	for n in house.get_tree().get_nodes_in_group(Era.NOW_GROUP):
		if not house.is_ancestor_of(n) or n.name in keep:
			continue
		if n.name == &"Now":  # the exterior's: keep what's asked for among its children
			for child in n.get_children():
				if child.name not in keep:
					child.queue_free()
		else:
			n.queue_free()
	house.get_node("LivingRoom/MantelCrack").queue_free()
	var world: WorldEnvironment = house.get_node("WorldEnvironment")
	world.environment = world.environment.duplicate()  # the scene's own copy is shared with the next load
	world.environment.volumetric_fog_density = 0.006
