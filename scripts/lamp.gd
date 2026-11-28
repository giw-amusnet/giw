extends "res://scripts/no_shadow.gd"
## Attach to a lamp, lantern, candle or bulb model. Like no_shadow.gd, the model doesn't block its own light.
## In the present the house is dark, so unless `lit_in_present` is on, the model's glow goes out too:
## flame meshes are hidden and glowing surfaces get an unlit copy. (The OmniLight3D beside the model is
## tagged "era_then" separately, so it only exists in the past.)

@export var lit_in_present := false


func _ready() -> void:
	super()
	if Era.is_now() and not lit_in_present:
		_put_out()


func _put_out() -> void:
	for m: MeshInstance3D in find_children("*", "MeshInstance3D", true, false):
		if "flame" in m.name.to_lower():
			m.visible = false
			continue
		for i in m.get_surface_override_material_count():
			var mat := m.get_active_material(i)
			if mat is BaseMaterial3D and mat.emission_enabled:
				var unlit: BaseMaterial3D = mat.duplicate()
				unlit.emission_enabled = false
				m.set_surface_override_material(i, unlit)
