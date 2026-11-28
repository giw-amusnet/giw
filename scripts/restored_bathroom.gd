@tool
extends RefCounted

const WALL_TILE := preload("res://assets/materials/restored_bathroom_wall.tres")
const FLOOR_PATTERN := preload("res://shaders/restored_bathroom_floor.gdshader")


static func apply(house: Node3D) -> void:
	var structure := house.get_node("Upstairs/Structure")
	# The four thin room-side finishes use the same door and window cuts as the wall behind them.
	for surface in ["CSGBox3D17", "CSGBox3D18", "CSGBox3D19", "CSGBox3D20"]:
		var wall: CSGBox3D = structure.get_node("Walls").get_node(surface)
		wall.material = WALL_TILE

	var tile := ShaderMaterial.new()
	tile.shader = FLOOR_PATTERN
	structure.get_node("Floor/CSGBox3D2").material = tile
