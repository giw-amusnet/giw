@tool
class_name FlowerPot
extends Node3D
## A terracotta pot built from code: empty, with compost in it (`soil`), or with cosmos in flower (`flowers`, in
## Maggie's colours: pink, white and deep rose). Its origin is the middle of its base. Grandma's pots, empty in 2001
## and flowering after she starts again (past_may_2001.gd, reunion.gd).

const HEIGHT := 0.13
const RADIUS := 0.085
const BASE_RADIUS := RADIUS * 0.74
const RIM_RADIUS := RADIUS + 0.01
const RIM_HEIGHT := 0.024
const SEGMENTS := 24
const PALETTE: Array[Color] = [Color(0.93, 0.52, 0.7), Color(0.96, 0.94, 0.93), Color(0.72, 0.16, 0.36), Color(0.9, 0.62, 0.78)]

## How full of compost: 0 empty .. 1 up to just under the rim.
@export_range(0.0, 1.0) var soil := 0.0:
	set(v):
		soil = v
		_place_soil()
## Cosmos flowering in it (with compost, whatever `soil` says).
@export_range(0, 14) var flowers := 0:
	set(v):
		flowers = v
		_rebuild()
@export var pot_seed := 1:
	set(v):
		pot_seed = v
		_rebuild()
## Lying on its side, empty: an untended pot.
@export var tipped := false:
	set(v):
		tipped = v
		_rebuild()

var _parts: Array[Node] = []
var _soil: MeshInstance3D

static var _clay: StandardMaterial3D
static var _earth: StandardMaterial3D
static var _clay_caps: ArrayMesh


func _ready() -> void:
	_rebuild()


func _rebuild() -> void:
	if not is_inside_tree():
		return
	for p in _parts:
		p.queue_free()
	_parts.clear()
	var rng := RandomNumberGenerator.new()
	rng.seed = pot_seed
	var pot := Node3D.new()
	_add(pot)
	if tipped:
		pot.rotation = Vector3(deg_to_rad(90.0), rng.randf() * TAU, 0)
		pot.position.y = RADIUS * 0.9
	var body := MeshInstance3D.new()
	var c := CylinderMesh.new()
	c.top_radius = RADIUS
	c.bottom_radius = BASE_RADIUS
	c.height = HEIGHT
	c.cap_top = false
	c.radial_segments = SEGMENTS
	c.rings = 1
	body.mesh = c
	body.position.y = HEIGHT / 2.0
	body.material_override = _clay_material()
	pot.add_child(body)
	var rim := MeshInstance3D.new()
	var r := CylinderMesh.new()
	r.top_radius = RIM_RADIUS
	r.bottom_radius = RIM_RADIUS
	r.height = RIM_HEIGHT
	r.cap_top = false
	r.cap_bottom = false
	r.radial_segments = SEGMENTS
	r.rings = 1
	rim.mesh = r
	rim.position.y = HEIGHT - RIM_HEIGHT * 0.5
	rim.material_override = _clay_material()
	pot.add_child(rim)
	var caps := MeshInstance3D.new()
	caps.mesh = _caps_mesh()
	caps.material_override = _clay_material()
	pot.add_child(caps)
	_soil = MeshInstance3D.new()
	var d := CylinderMesh.new()
	d.top_radius = RADIUS - 0.004
	d.bottom_radius = RADIUS - 0.004
	d.height = 0.006
	d.radial_segments = 20
	_soil.mesh = d
	_soil.material_override = _earth_material()
	pot.add_child(_soil)
	_place_soil()
	if tipped:
		return
	for i in flowers:
		var f := Flower.new()
		f.kind = Flower.Kind.COSMOS
		f.color = PALETTE[rng.randi() % PALETTE.size()]
		var a := rng.randf() * TAU
		var out := rng.randf_range(0.0, 0.05)
		f.position = Vector3(cos(a) * out, HEIGHT - 0.02, sin(a) * out)
		f.rotation = Vector3(rng.randf_range(-0.25, 0.25), rng.randf() * TAU, rng.randf_range(-0.25, 0.25))
		f.scale = Vector3.ONE * rng.randf_range(0.8, 1.35)
		pot.add_child(f)


func _place_soil() -> void:
	if not is_instance_valid(_soil):
		return
	var level := 1.0 if flowers > 0 else soil
	_soil.visible = level > 0.01
	_soil.position.y = lerpf(0.01, HEIGHT - 0.02, level)
	var r := lerpf(BASE_RADIUS, RADIUS, _soil.position.y / HEIGHT) - 0.004
	(_soil.mesh as CylinderMesh).top_radius = r
	(_soil.mesh as CylinderMesh).bottom_radius = r


func _add(n: Node) -> void:
	add_child(n, false, INTERNAL_MODE_FRONT)
	_parts.append(n)


## Join the raised lip to the wall and give the inside a floor above the tabletop.
static func _caps_mesh() -> ArrayMesh:
	if _clay_caps == null:
		var surface := SurfaceTool.new()
		surface.begin(Mesh.PRIMITIVE_TRIANGLES)
		_add_flat_ring(surface, HEIGHT, RADIUS, RIM_RADIUS, Vector3.UP)
		var lower := HEIGHT - RIM_HEIGHT
		_add_flat_ring(surface, lower, lerpf(BASE_RADIUS, RADIUS, lower / HEIGHT), RIM_RADIUS, Vector3.DOWN)
		var floor_height := 0.004
		_add_flat_ring(surface, floor_height, 0.0, lerpf(BASE_RADIUS, RADIUS, floor_height / HEIGHT), Vector3.UP)
		_clay_caps = surface.commit()
	return _clay_caps


static func _add_flat_ring(surface: SurfaceTool, height: float, inner: float, outer: float, normal: Vector3) -> void:
	var step := TAU / SEGMENTS * normal.y
	for i in SEGMENTS:
		var a := Vector3(sin(i * step), 0.0, cos(i * step))
		var b := Vector3(sin((i + 1) * step), 0.0, cos((i + 1) * step))
		var face := PackedVector3Array([a * outer, a * inner, b * outer])
		if inner > 0.0:
			face.append_array(PackedVector3Array([b * outer, a * inner, b * inner]))
		for vertex in face:
			surface.set_normal(normal)
			surface.add_vertex(vertex + Vector3.UP * height)


static func _clay_material() -> StandardMaterial3D:
	if _clay == null:
		_clay = StandardMaterial3D.new()
		_clay.albedo_color = Color(0.68, 0.36, 0.22)
		_clay.roughness = 0.92
		_clay.cull_mode = BaseMaterial3D.CULL_DISABLED
	return _clay


static func _earth_material() -> StandardMaterial3D:
	if _earth == null:
		_earth = StandardMaterial3D.new()
		_earth.albedo_color = Color(0.17, 0.12, 0.08)
		_earth.roughness = 1.0
	return _earth
