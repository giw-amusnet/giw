extends ReflectionProbe
## Ease out of the grey morning grade as the camera enters the house.

@export var arrival_environment: Environment
@export_range(0.0, 2.0) var indoor_saturation := 0.74

@onready var outdoor_saturation := arrival_environment.adjustment_saturation


func _process(_delta: float) -> void:
	if get_world_3d().environment != arrival_environment:
		return
	var camera := get_viewport().get_camera_3d()
	if camera:
		var distance_to_walls := size * 0.5 - to_local(camera.global_position).abs()
		var inside := smoothstep(0.0, 1.0, distance_to_walls[distance_to_walls.min_axis_index()])
		var saturation := lerpf(outdoor_saturation, indoor_saturation, inside)
		if not is_equal_approx(arrival_environment.adjustment_saturation, saturation):
			arrival_environment.adjustment_saturation = saturation
