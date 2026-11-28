extends Node3D
## Attach to a model whose light sits inside it (oil lamp, lantern, bulb) so the model doesn't block its own light.
## Done at runtime so scenes don't have to store edited copies of the model's meshes.


func _ready() -> void:
	for m in find_children("*", "GeometryInstance3D", true, false):
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
