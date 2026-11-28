class_name Ghost
extends Node
## Makes its parent a ghost. The girl who guides Daniel is an echo of Lily from the ending, and only he sees her:
## every mesh under the parent turns a little see-through, glows faintly round its edges (shaders/ghost_rim.gdshader)
## and casts no shadow, and she wavers, never quite there. What she carries (a Flower) stays solid: it's real. Only
## the guide gets this node; the real Lily, at the ending, is solid. Her lines go through Stage.ghost_line (an
## echoing whisper). Meshes added under the parent later are caught by calling haunt() again.

const RIM := preload("res://shaders/ghost_rim.gdshader")
const DEPTH := preload("res://shaders/ghost_depth.gdshader")

@export_range(0.0, 1.0) var opacity := 0.8
## How far her opacity drifts either way, as a fraction of it.
@export_range(0.0, 0.5) var waver := 0.08

var _materials: Array[BaseMaterial3D] = []
var _alphas: PackedFloat32Array = []
var _others: Array[GeometryInstance3D] = []  # meshes with a shader of their own: faded as a whole
var _rim: ShaderMaterial
var _t := 0.0


func _ready() -> void:
	_rim = ShaderMaterial.new()
	_rim.shader = RIM
	haunt.call_deferred()  # after the parent's children are in place


func haunt() -> void:
	var found: Array[GeometryInstance3D] = []
	for g: GeometryInstance3D in _geometry(get_parent(), found):
		if g.has_meta(&"ghost"):
			continue
		g.set_meta(&"ghost", true)
		g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var mi := g as MeshInstance3D
		if mi == null or mi.mesh == null:
			_others.append(g)
			continue
		for s in mi.mesh.get_surface_count():
			var m := mi.get_active_material(s)
			if not m is BaseMaterial3D:
				_others.append(g)
				continue
			var ghost := m.duplicate() as BaseMaterial3D
			ghost.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			ghost.next_pass = _rim
			# her depth first, all of it before any of her colour (a lower priority draws earlier among see-through
			# things), so you see through her to the room, never through her to the inside of her clothes
			var depth := ShaderMaterial.new()
			depth.shader = DEPTH
			depth.render_priority = -1
			depth.next_pass = ghost
			mi.set_surface_override_material(s, depth)
			_materials.append(ghost)
			_alphas.append(ghost.albedo_color.a)
	_apply(1.0)


## Every mesh under a node, the internal ones too, except anything in a Flower she carries.
func _geometry(n: Node, found: Array[GeometryInstance3D]) -> Array[GeometryInstance3D]:
	for c in n.get_children(true):
		if c is Flower:
			continue
		if c is GeometryInstance3D:
			found.append(c)
		_geometry(c, found)
	return found


func _process(delta: float) -> void:
	_t += delta
	# two slow sines out of step: a drift that doesn't read as a pulse
	_apply(1.0 + waver * (0.6 * sin(_t * 1.3) + 0.4 * sin(_t * 3.1 + 1.7)))


func _apply(k: float) -> void:
	var a := clampf(opacity * k, 0.0, 1.0)
	for i in _materials.size():
		_materials[i].albedo_color.a = _alphas[i] * a
	for g in _others:
		if is_instance_valid(g):
			g.transparency = 1.0 - a
	_rim.set_shader_parameter(&"fade", clampf(k, 0.0, 1.2))
