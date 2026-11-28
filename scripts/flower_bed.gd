@tool
class_name FlowerBed
extends Node3D
## A bed of turned soil with flowering plants in it, built from code (no flower models needed): flowers in the
## present once she's alive (reunion.gd). Each plant is a low mound of leaves with a few blooms of one colour on top.
## Change `bed_seed` for a different planting. The meshes are rebuilt when the scene loads and aren't saved into the
## scene file. The blooms are Flower.bloom_mesh(), like the girl's flower (scripts/flower.gd).

@export var size := Vector2(4.0, 1.2):
	set(v):
		size = v
		_rebuild()
## Number of plants.
@export_range(1, 400) var count := 50:
	set(v):
		count = v
		_rebuild()
@export var bed_seed := 1:
	set(v):
		bed_seed = v
		_rebuild()
## The bloom colours, picked at random (late-autumn chrysanthemums and asters, faded a little).
@export var palette: PackedColorArray = [
	Color(0.86, 0.36, 0.64), Color(0.95, 0.92, 0.86), Color(0.92, 0.48, 0.16), Color(0.96, 0.78, 0.22),
	Color(0.72, 0.14, 0.2), Color(0.58, 0.44, 0.86)]:
	set(v):
		palette = v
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
	var rng := RandomNumberGenerator.new()
	rng.seed = bed_seed

	var soil := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(size.x, 0.08, size.y)
	soil.mesh = box
	soil.position.y = 0.0
	var dirt := StandardMaterial3D.new()
	dirt.albedo_color = Color(0.2, 0.15, 0.11)
	dirt.roughness = 1.0
	soil.material_override = dirt
	_add(soil)

	# each plant: a low mound of leaves with a few blooms on top, all in one colour
	var mound := SphereMesh.new()
	mound.radius = 0.5
	mound.height = 1.0
	mound.radial_segments = 8
	mound.rings = 4
	var leaf := StandardMaterial3D.new()
	leaf.albedo_color = Color(0.2, 0.32, 0.15)
	leaf.roughness = 0.9
	mound.material = leaf
	var mounds := MultiMesh.new()
	mounds.transform_format = MultiMesh.TRANSFORM_3D
	mounds.mesh = mound
	mounds.instance_count = count
	var per := 5
	var blooms := MultiMesh.new()
	blooms.transform_format = MultiMesh.TRANSFORM_3D
	blooms.use_colors = true
	blooms.mesh = Flower.bloom_mesh()
	blooms.instance_count = count * per
	for i in count:
		var at := Vector3(rng.randf_range(-0.5, 0.5) * (size.x - 0.25), 0.04, rng.randf_range(-0.5, 0.5) * (size.y - 0.25))
		var r := rng.randf_range(0.11, 0.18)
		var h := rng.randf_range(0.12, 0.24)
		mounds.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3(r * 2.0, h * 2.0, r * 2.0)), at + Vector3(0, h * 0.5, 0)))
		var c := palette[rng.randi() % palette.size()] if not palette.is_empty() else Color.WHITE
		for k in per:
			var off := Vector3(rng.randf_range(-1, 1), 0, rng.randf_range(-1, 1)) * r * 0.8
			var tilt := Basis(Vector3(rng.randf_range(-1, 1), 0, rng.randf_range(-1, 1)).normalized(), rng.randf_range(0.0, 0.5))
			var b := tilt * Basis(Vector3.UP, rng.randf() * TAU)
			var top := at + off + Vector3(0, h * rng.randf_range(0.9, 1.15) + 0.02, 0)
			blooms.set_instance_transform(i * per + k, Transform3D(b.scaled(Vector3.ONE * rng.randf_range(1.5, 2.1)), top))
			blooms.set_instance_color(i * per + k, c * rng.randf_range(0.85, 1.1))
	for mm in [mounds, blooms]:
		var m := MultiMeshInstance3D.new()
		m.multimesh = mm
		_add(m)


func _add(n: Node) -> void:
	add_child(n, false, INTERNAL_MODE_FRONT)
	_parts.append(n)
