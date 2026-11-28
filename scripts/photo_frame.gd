@tool
class_name PhotoFrame
extends Node3D
## A small framed photo standing on its back leg, built from code. Its origin is the middle of its bottom edge; the
## picture faces +Z. `faded` warms and washes the colours out, like an old print.

@export var photo: Texture2D:
	set(v):
		photo = v
		_rebuild()
## Outside size of the frame, in metres.
@export var size := Vector2(0.14, 0.19):
	set(v):
		size = v
		_rebuild()
@export_range(0.0, 1.0) var faded := 0.0:
	set(v):
		faded = v
		_rebuild()
@export var frame_color := Color(0.3, 0.2, 0.12)

var _parts: Array[Node] = []


func _ready() -> void:
	_rebuild()


func _rebuild() -> void:
	if not is_inside_tree():
		return
	for p in _parts:
		p.queue_free()
	_parts.clear()
	var lean := Node3D.new()
	lean.rotation.x = deg_to_rad(-12.0)
	_add(lean)
	var frame := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = Vector3(size.x, size.y, 0.012)
	frame.mesh = b
	var fm := StandardMaterial3D.new()
	fm.albedo_color = frame_color
	fm.roughness = 0.5
	frame.material_override = fm
	frame.position = Vector3(0, size.y / 2.0, 0)
	lean.add_child(frame)
	var pic := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = size - Vector2(0.024, 0.024)
	pic.mesh = q
	var pm := StandardMaterial3D.new()
	pm.albedo_texture = photo
	pm.albedo_color = Color(1, 1, 1).lerp(Color(1.0, 0.92, 0.78), faded)
	pm.roughness = 0.35
	pic.material_override = pm
	pic.position = Vector3(0, size.y / 2.0, 0.0065)
	lean.add_child(pic)
	var leg := MeshInstance3D.new()
	var l := BoxMesh.new()
	l.size = Vector3(0.03, size.y * 0.75, 0.006)
	leg.mesh = l
	leg.material_override = fm
	leg.position = Vector3(0, size.y * 0.36, -0.04)
	leg.rotation.x = deg_to_rad(28.0)
	_add(leg)


func _add(n: Node) -> void:
	add_child(n, false, INTERNAL_MODE_FRONT)
	_parts.append(n)
