@tool
class_name BareTree
extends Node3D
## A tree built from code, so the yard needs no heavy tree models: leafless and dead-looking, or with `leaves`
## (young spring leaves at the twig tips, in the past).
## Change `tree_seed` for a different tree. The mesh and the trunk collider are rebuilt when the
## scene loads and aren't saved into the scene file.

@export var tree_seed := 1:
	set(v):
		tree_seed = v
		_rebuild()
@export_range(2.0, 16.0, 0.1) var height := 7.0:
	set(v):
		height = v
		_rebuild()
@export_range(0.05, 0.8, 0.01) var trunk_radius := 0.22:
	set(v):
		trunk_radius = v
		_rebuild()
## How many times the branches split.
@export_range(1, 6) var levels := 5:
	set(v):
		levels = v
		_rebuild()
## 0 = branches reach up, 1 = they hang down.
@export_range(0.0, 1.0) var droop := 0.25:
	set(v):
		droop = v
		_rebuild()
@export var material: Material:
	set(v):
		material = v
		if _mesh:
			_mesh.material_override = v
## 0 = bare; up to 1 = small leaves clustered at the twig tips.
@export_range(0.0, 1.0) var leaves := 0.0:
	set(v):
		leaves = v
		_rebuild()
@export var leaf_color := Color(0.5, 0.66, 0.27):
	set(v):
		leaf_color = v
		_rebuild()
## Give the trunk a collider (off for trees the player can't reach).
@export var collide := true:
	set(v):
		collide = v
		_rebuild()

var _mesh: MeshInstance3D
var _body: StaticBody3D
var _rng := RandomNumberGenerator.new()
var _st: SurfaceTool
var _leaf_st: SurfaceTool


func _ready() -> void:
	_rebuild()


func _rebuild() -> void:
	if not is_inside_tree():
		return
	if _mesh:
		_mesh.queue_free()
		_mesh = null
	if _body:
		_body.queue_free()
		_body = null
	_rng.seed = tree_seed
	_st = SurfaceTool.new()
	_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_leaf_st = SurfaceTool.new()
	_leaf_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var lean := Vector3(_rng.randf_range(-0.12, 0.12), 1.0, _rng.randf_range(-0.12, 0.12)).normalized()
	var trunk := height * 0.42
	_branch(Vector3.ZERO, lean, trunk, trunk_radius, levels)
	_mesh = MeshInstance3D.new()
	var mesh := _st.commit()
	_mesh.mesh = mesh
	if leaves > 0.0:
		_leaf_st.commit(mesh)
		mesh.surface_set_material(0, material)
		var leaf := StandardMaterial3D.new()
		leaf.vertex_color_use_as_albedo = true
		leaf.albedo_color = leaf_color
		leaf.cull_mode = BaseMaterial3D.CULL_DISABLED
		leaf.roughness = 0.85
		leaf.backlight_enabled = true
		leaf.backlight = Color(0.35, 0.45, 0.15)
		mesh.surface_set_material(1, leaf)
	else:
		_mesh.material_override = material
	add_child(_mesh, false, INTERNAL_MODE_FRONT)
	if collide:
		_body = StaticBody3D.new()
		var shape := CollisionShape3D.new()
		var cyl := CylinderShape3D.new()
		cyl.radius = trunk_radius
		cyl.height = trunk
		shape.shape = cyl
		shape.position.y = trunk / 2.0
		_body.add_child(shape)
		add_child(_body, false, INTERNAL_MODE_FRONT)


func _branch(base: Vector3, dir: Vector3, length: float, radius: float, level: int) -> void:
	var segments := 3 if level > 1 else 2
	var sides := clampi(level + 2, 4, 8)
	var snapped := level > 2 and level < levels and _rng.randf() < 0.15  # a dead branch broken off short
	if snapped:
		length *= 0.4
	var tip_radius := radius * (0.62 if level > 1 and not snapped else 0.2)
	var pos := base
	var d := dir
	var r := radius
	var sag := droop * 0.3 * float(levels - level + 1) / levels
	for s in segments:
		var wobble := Vector3(_rng.randf_range(-1, 1), _rng.randf_range(-0.3, 0.3), _rng.randf_range(-1, 1)) * 0.18
		d = (d + wobble + Vector3.DOWN * sag).normalized()
		var next := pos + d * (length / segments)
		var next_r := lerpf(radius, tip_radius, float(s + 1) / segments)
		_tube(pos, next, r, next_r, sides)
		pos = next
		r = next_r
	if level <= 1 and not snapped and leaves > 0.0:
		_leaf_cluster(pos, d)
	if level <= 1 or snapped:
		return
	var count := _rng.randi_range(2, 3)
	var spin := _rng.randf() * TAU
	var ref := Vector3.RIGHT if absf(d.x) < 0.9 else Vector3.BACK
	for i in count:
		var side := d.cross(ref).normalized().rotated(d, spin + TAU * i / count + _rng.randf_range(-0.4, 0.4))
		var child := d.rotated(side, deg_to_rad(_rng.randf_range(22.0, 48.0)))
		_branch(pos, child, length * _rng.randf_range(0.58, 0.78), r * _rng.randf_range(0.8, 1.0), level - 1)


## A tapered tube from a to b with radial normals (the bark material draws both sides).
func _tube(a: Vector3, b: Vector3, ra: float, rb: float, sides: int) -> void:
	var axis := (b - a).normalized()
	var u := axis.cross(Vector3.UP if absf(axis.y) < 0.95 else Vector3.RIGHT).normalized()
	var v := axis.cross(u)
	for i in sides:
		var a0 := TAU * i / sides
		var a1 := TAU * (i + 1) / sides
		var n0 := u * cos(a0) + v * sin(a0)
		var n1 := u * cos(a1) + v * sin(a1)
		var quad := [[a + n0 * ra, n0], [b + n0 * rb, n0], [b + n1 * rb, n1], [a + n1 * ra, n1]]
		for k in [0, 1, 2, 0, 2, 3]:
			_st.set_normal(quad[k][1])
			_st.add_vertex(quad[k][0])


## Small leaves around a twig tip, each a quad turned at random, lit as if facing up so the crown isn't dark inside.
func _leaf_cluster(tip: Vector3, dir: Vector3) -> void:
	for i in roundi(leaves * 16.0):
		var at := tip + dir * _rng.randf_range(-0.25, 0.15) + Vector3(_rng.randf_range(-1, 1), _rng.randf_range(-0.6, 1), _rng.randf_range(-1, 1)) * 0.22
		var size := _rng.randf_range(0.07, 0.13)
		var n := Vector3(_rng.randf_range(-1, 1), _rng.randf_range(0.2, 1), _rng.randf_range(-1, 1)).normalized()
		var u := n.cross(Vector3.RIGHT if absf(n.x) < 0.9 else Vector3.BACK).normalized() * size
		var v := n.cross(u).normalized() * size * 1.4
		var shade := _rng.randf_range(0.8, 1.15)
		_leaf_st.set_color(Color(shade, shade * _rng.randf_range(0.95, 1.05), shade * 0.9))
		_leaf_st.set_normal((n + Vector3.UP).normalized())
		for k in [-u - v, u - v, u + v, -u - v, u + v, -u + v]:
			_leaf_st.add_vertex(at + k)
