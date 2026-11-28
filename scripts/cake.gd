class_name Cake
extends Node3D
## The cake Danny and Mom bake (Story_Script.md, S13 and S14): a round sponge built from code, with the icing the
## player spread on it (the Icing child, a PaintSurface). cut() takes a wedge out of it, as big as the player made it;
## the wedge keeps its own part of the icing, bare patch and all.

const RADIUS := 0.12
const HEIGHT := 0.065
const SPONGE := Color(0.72, 0.52, 0.3)
const CRUMB := Color(0.9, 0.78, 0.52)

@onready var icing: PaintSurface = $Icing

var _sponge: MeshInstance3D


func _ready() -> void:
	_sponge = MeshInstance3D.new()
	add_child(_sponge)
	_sponge.mesh = _piece(0.0, TAU)


## Cuts out the wedge from angle `from` to `to` (radians round the cake, 0 along its +X towards +Z) and returns it
## as its own node, still in place: move it to a plate.
func cut(from: float, to: float) -> Node3D:
	_sponge.mesh = _piece(to, from + TAU)
	icing.mesh = _top(to, from + TAU)
	var wedge := Node3D.new()
	wedge.name = "Slice"
	var sponge := MeshInstance3D.new()
	sponge.mesh = _piece(from, to)
	wedge.add_child(sponge)
	var top := MeshInstance3D.new()
	top.mesh = _top(from, to)
	top.material_override = icing.material_override
	top.position = icing.position
	wedge.add_child(top)
	add_child(wedge)
	return wedge


## The sponge between two angles: top, bottom, crust, and the two cut faces if it isn't the whole cake.
func _piece(from: float, to: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var steps := maxi(2, ceili((to - from) / TAU * 40.0))
	var top := Vector3(0, HEIGHT, 0)
	for i in steps:
		var a := _rim(lerpf(from, to, float(i) / steps))
		var b := _rim(lerpf(from, to, float(i + 1) / steps))
		st.set_color(SPONGE)
		_tri(st, top, b + top, a + top)
		_tri(st, Vector3.ZERO, a, b)
		_tri(st, a, a + top, b + top)
		_tri(st, a, b + top, b)
	if to - from < TAU - 0.001:
		st.set_color(CRUMB)
		for edge: Vector3 in [_rim(from), _rim(to)]:
			_tri(st, Vector3.ZERO, top, edge + top)
			_tri(st, Vector3.ZERO, edge + top, edge)
	st.generate_normals()
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.roughness = 0.9
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	st.set_material(mat)
	return st.commit()


## The top of the cake between two angles, mapped onto the icing's texture.
func _top(from: float, to: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var steps := maxi(2, ceili((to - from) / TAU * 40.0))
	for i in steps:
		for p: Vector3 in [Vector3.ZERO, _rim(lerpf(from, to, float(i) / steps)), _rim(lerpf(from, to, float(i + 1) / steps))]:  # clockwise from above
			st.set_normal(Vector3.UP)
			st.set_uv(Vector2(p.x, p.z) / (RADIUS * 2.0) + Vector2(0.5, 0.5))
			st.add_vertex(p)
	return st.commit()


func _rim(a: float) -> Vector3:
	return Vector3(cos(a), 0.0, sin(a)) * RADIUS


func _tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3) -> void:
	st.add_vertex(a)
	st.add_vertex(b)
	st.add_vertex(c)
