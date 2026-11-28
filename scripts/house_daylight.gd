extends Node3D
## Walkable daylight reference for the house.

const HEIGHT_SAMPLE_LAYER := 1 << 2
const ORIGINAL_GROUND_HEIGHT := -0.15
const OLD_GRASS := "res://assets/models/grass_medium_02/grass_medium_02.gltf"

var _viewport: Viewport
var _previous_msaa: Viewport.MSAA


func _ready() -> void:
	_viewport = get_viewport()
	_previous_msaa = _viewport.msaa_3d
	_viewport.msaa_3d = Viewport.MSAA_4X
	$HUD.watch($Player/Camera3D/Interactor)
	$House/Exterior/Now/Trees.queue_free()


func _physics_process(_delta: float) -> void:
	# Settle the existing weeds and deadwood onto the replacement ground once.
	set_physics_process(false)
	var terrain := get_world_3d().direct_space_state
	var ray := PhysicsRayQueryParameters3D.new()
	ray.collision_mask = HEIGHT_SAMPLE_LAYER
	for group in [$House/Exterior/Now/Weeds, $House/Exterior/Now/Deadwood]:
		for prop: Node3D in group.get_children():
			if prop.scene_file_path == OLD_GRASS:
				prop.queue_free()
				continue
			var at := prop.global_position
			ray.from = at + Vector3.UP * 4.0
			ray.to = at + Vector3.DOWN * 2.0
			var hit := terrain.intersect_ray(ray)
			if not hit.is_empty():
				prop.global_position.y += hit.position.y - ORIGINAL_GROUND_HEIGHT


func _exit_tree() -> void:
	if is_instance_valid(_viewport):
		_viewport.msaa_3d = _previous_msaa
