@tool
class_name Flower
extends Node3D
## One flower built from code: a stem with two leaves and a bloom of petals. Its origin is the bottom of the stem.
## A cosmos (Maggie's flower) has eight broad notched petals round a yellow heart: the girl carries one
## (scenes/props/flower.tscn), and they grow in Grandma's pots (FlowerPot). FlowerBed tops its plants with the round bloom.

enum Kind { ROUND, COSMOS }

## Stem length in metres.
const STEM := 0.3

@export var color := Color(0.86, 0.46, 0.6):
	set(v):
		color = v
		_rebuild()
@export var kind := Kind.ROUND:
	set(v):
		kind = v
		_rebuild()

var _parts: Array[Node] = []


func _ready() -> void:
	_rebuild()


func _rebuild() -> void:
	if not is_inside_tree():
		return
	for p in _parts:
		p.queue_free()
	_parts.clear()
	var stem := MeshInstance3D.new()
	stem.mesh = stem_mesh()
	var bloom := MeshInstance3D.new()
	bloom.mesh = cosmos_mesh() if kind == Kind.COSMOS else bloom_mesh()
	bloom.position.y = STEM
	var tint := StandardMaterial3D.new()
	tint.vertex_color_use_as_albedo = true
	tint.albedo_color = color
	tint.cull_mode = BaseMaterial3D.CULL_DISABLED
	tint.roughness = 0.7
	bloom.set_surface_override_material(0, tint)  # the petals; a cosmos keeps its yellow heart
	for n: Node in [stem, bloom]:
		add_child(n, false, INTERNAL_MODE_FRONT)
		_parts.append(n)


static var _stem: ArrayMesh
static var _bloom: ArrayMesh
static var _cosmos: ArrayMesh


## A thin green stem STEM long with two leaves, from the origin up.
static func stem_mesh() -> ArrayMesh:
	if _stem:
		return _stem
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_color(Color(0.3, 0.45, 0.2))
	var r := 0.004
	for i in 4:
		var a0 := TAU * i / 4.0
		var a1 := TAU * (i + 1) / 4.0
		var p0 := Vector3(cos(a0) * r, 0, sin(a0) * r)
		var p1 := Vector3(cos(a1) * r, 0, sin(a1) * r)
		var up := Vector3(0, STEM, 0)
		for p: Vector3 in [p0, p0 + up, p1 + up, p0, p1 + up, p1]:
			st.set_normal(Vector3(p.x, 0, p.z).normalized())
			st.add_vertex(p)
	for leaf in [[0.09, 0.0], [0.16, PI]]:  # height, direction
		var at := Vector3(0, leaf[0], 0)
		var out := Vector3(cos(leaf[1]), 0.5, sin(leaf[1])).normalized() * 0.07
		var side := Vector3(-sin(leaf[1]), 0, cos(leaf[1])) * 0.014
		st.set_normal(Vector3.UP)
		for p: Vector3 in [at, at + out * 0.5 + side, at + out, at, at + out, at + out * 0.5 - side]:
			st.add_vertex(p)
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.roughness = 0.9
	_stem = st.commit()
	_stem.surface_set_material(0, mat)
	return _stem


## A bloom about 7 cm across: a ring of cupped petals round a darker heart, facing up. White, so the
## instance colour (FlowerBed) or the material colour (Flower) tints it.
static func bloom_mesh() -> ArrayMesh:
	if _bloom:
		return _bloom
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var petals := 11
	for ring in 2:
		for i in petals:
			var a := TAU * (i + ring * 0.5) / petals
			var dir := Vector3(cos(a), 0, sin(a))
			var side := Vector3(-sin(a), 0, cos(a))
			var length := 0.036 if ring == 0 else 0.026
			var lift := 0.012 if ring == 0 else 0.02
			var base := Vector3(0, 0.004 * ring, 0)
			var mid := base + dir * length * 0.55 + Vector3(0, lift * 0.5, 0)
			var tip := base + dir * length + Vector3(0, lift, 0)
			var w := 0.009 if ring == 0 else 0.008
			st.set_color(Color.WHITE if ring == 0 else Color(0.9, 0.9, 0.9))
			st.set_normal((Vector3.UP * 2.0 - dir).normalized())
			for p: Vector3 in [base, mid + side * w, tip, base, tip, mid - side * w]:
				st.add_vertex(p)
	st.set_color(Color(0.45, 0.36, 0.12))  # the heart
	st.set_normal(Vector3.UP)
	for i in 8:
		var a0 := TAU * i / 8.0
		var a1 := TAU * (i + 1) / 8.0
		var h := Vector3(0, 0.012, 0)
		for p: Vector3 in [h, h + Vector3(cos(a1), 0, sin(a1)) * 0.009, h + Vector3(cos(a0), 0, sin(a0)) * 0.009]:
			st.add_vertex(p)
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.roughness = 0.7
	_bloom = st.commit()
	_bloom.surface_set_material(0, mat)
	return _bloom


## A cosmos about 8 cm across: eight broad petals with notched tips, slightly cupped, round a raised yellow heart.
## Surface 0 (the petals) is white for the tint; surface 1 is the heart.
static func cosmos_mesh() -> ArrayMesh:
	if _cosmos:
		return _cosmos
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 8:
		var a := TAU * i / 8.0 + 0.2
		var dir := Vector3(cos(a), 0, sin(a))
		var side := Vector3(-sin(a), 0, cos(a))
		var base := dir * 0.006
		var mid := dir * 0.024 + Vector3(0, 0.006, 0)
		var tip := dir * 0.04 + Vector3(0, 0.01, 0)
		var notch := dir * 0.036 + Vector3(0, 0.009, 0)
		st.set_color(Color.WHITE)
		st.set_normal((Vector3.UP * 2.0 - dir).normalized())
		var w := 0.011
		for p: Vector3 in [base, mid + side * w, mid - side * w,
				mid + side * w, tip + side * w * 0.8, notch, mid + side * w, notch, mid - side * w,
				notch, tip - side * w * 0.8, mid - side * w, notch, tip, tip + side * w * 0.8, notch, tip - side * w * 0.8, tip]:
			st.add_vertex(p)
	var petals := st.commit()
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.roughness = 0.7
	petals.surface_set_material(0, mat)
	var heart := SurfaceTool.new()
	heart.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 10:
		var a0 := TAU * i / 10.0
		var a1 := TAU * (i + 1) / 10.0
		var top := Vector3(0, 0.016, 0)
		var r := 0.008
		var p0 := Vector3(cos(a0) * r, 0.008, sin(a0) * r)
		var p1 := Vector3(cos(a1) * r, 0.008, sin(a1) * r)
		heart.set_normal((p0 + p1 + Vector3.UP * 0.02).normalized())
		for p: Vector3 in [top, p1, p0, p0, p1, Vector3(p1.x, 0.0, p1.z), p0, Vector3(p1.x, 0.0, p1.z), Vector3(p0.x, 0.0, p0.z)]:
			heart.add_vertex(p)
	heart.commit(petals)
	var gold := StandardMaterial3D.new()
	gold.albedo_color = Color(0.95, 0.72, 0.12)
	gold.roughness = 0.85
	petals.surface_set_material(1, gold)
	_cosmos = petals
	return _cosmos
