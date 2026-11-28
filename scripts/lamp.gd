extends "res://scripts/no_shadow.gd"
## Attach to a lamp, lantern, candle or bulb model. Like no_shadow.gd, the model doesn't block its own light.
## The house's lamps are props: the present has no power, and the past is daytime. Unless `lit` is on, the model's
## glow is put out: flame meshes are hidden and glowing surfaces get an unlit copy.

@export var lit := false


func _ready() -> void:
	super()
	if not lit:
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
