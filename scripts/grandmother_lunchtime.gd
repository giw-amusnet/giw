@tool
extends "res://scripts/restored_garden.gd"

const WINDOW_SKYLIGHT := preload("res://scenes/props/window_skylight.tscn")

var _indoor_sky: ReflectionProbe
var _last_exposure := -1.0
@onready var _lens: MeshInstance3D = $EveningSun/LensGlare


func apply_to(house: Node3D, furnishings: Node3D, keep_arrival_weather := false) -> void:
	super(house, furnishings, keep_arrival_weather)
	furnishings.apply_garden_reflections($WindowReflections.reflection_mask)
	_light_corridor_lamp(house, keep_arrival_weather)
	if keep_arrival_weather:
		$IndoorDust.hide()
		set_process(false)
		return
	# Diffuse skylight reveals the rooms around the directional sun patches.
	_indoor_sky = house.get_node("Neglect/IndoorAmbient")
	_indoor_sky.ambient_color = Color(0.80, 0.85, 0.91)
	_indoor_sky.ambient_color_energy = 0.22
	var pane_anchor: MeshInstance3D = house.get_node("Upstairs/Structure/WindowGlass/Glass2")
	if is_node_ready():
		_bind_reflecting_window(pane_anchor)
	else:
		ready.connect(_bind_reflecting_window.bind(pane_anchor), CONNECT_ONE_SHOT)
	var present := house.get_node("Exterior/Now")
	for pane: MeshInstance3D in present.get_node("WindowGrime").get_children():
		pane.set_instance_shader_parameter(&"indoor_grime_opacity", 0.50)
	present.get_node("LivingWindowDust").set_instance_shader_parameter(&"indoor_grime_opacity", 0.50)
	# Broad skylight enters the sitting room and kitchen through their actual apertures.
	for opening in ["LivingWindowDust", "WindowGrime/Glass", "WindowGrime/Glass6", "WindowGrime/Glass7Broken"]:
		present.get_node(opening).add_child(WINDOW_SKYLIGHT.instantiate())


func _light_corridor_lamp(house: Node3D, keep_oil_lamp := false) -> void:
	var oil_lamp: Node3D = house.get_node("LivingRoom/vintage_oil_lamp")
	var light: OmniLight3D = oil_lamp.get_node("DimLamplight")
	var bulb: CSGCombiner3D = house.get_node("Hallway/DimBulb")
	if keep_oil_lamp:
		# Under the arrival weather the sitting room stays lit by its oil lamp, as on the arrival map.
		light = light.duplicate()
		bulb.add_child(light)
	else:
		light.owner = null
		light.reparent(bulb, false)
		# On the story return the oil lamp has already made its glass transparent for the wick.
		var chimney: MeshInstance3D = oil_lamp.get_node("vintage_oil_lamp_glass")
		chimney.set_surface_override_material(0, null)
	light.get_node("Wick").free()
	light.position = Vector3.ZERO
	light.light_color = Color(1.0, 0.75, 0.43)
	light.light_energy = 1.65
	light.omni_range = 3.15
	var globe: CSGBox3D = bulb.get_node("CSGBox3D")
	var glass := globe.material.duplicate() as StandardMaterial3D
	glass.emission_enabled = true
	glass.emission = light.light_color
	glass.emission_energy_multiplier = 1.25
	globe.material = glass


func _bind_reflecting_window(pane: MeshInstance3D) -> void:
	# Sample a patch of glass between the sash bars. Keep the anchor relative to the lens rig.
	var patch := pane.get_aabb().get_center() + pane.get_aabb().size * Vector3(-0.22, 0.20, 0.5)
	_lens.set_instance_shader_parameter(&"reflector_position", _lens.to_local(pane.to_global(patch)))
	_lens.set_instance_shader_parameter(&"reflector_normal", (_lens.global_basis.inverse() * pane.global_basis.z).normalized())


func _process(_delta: float) -> void:
	var camera := get_viewport().get_camera_3d()
	if not camera or not is_instance_valid(_indoor_sky):
		return
	var eye := _indoor_sky.to_local(camera.global_position)
	# Also keep the basement shaded. Ease the outdoor reflection in across the threshold.
	var outside := Vector3(absf(eye.x), eye.y, absf(eye.z)) - _indoor_sky.size * 0.5
	var exposure := smoothstep(-0.55, 1.2, outside[outside.max_axis_index()])
	if not is_equal_approx(exposure, _last_exposure):
		_lens.set_instance_shader_parameter(&"daylight_exposure", exposure)
		_last_exposure = exposure
