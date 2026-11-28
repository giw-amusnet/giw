extends RefCounted
## The rendered hand skin after IK. Wrist markers alone miss contact by the fingertips.

var _body: MeshInstance3D
var rig: Skeleton3D
var _bind_bones := PackedInt32Array()
var _vertices: PackedVector3Array
var _bones: PackedInt32Array
var _weights: PackedFloat32Array
var _influences: int
var _side := PackedInt32Array()
var _hands := PackedInt32Array()
var _edges: Array[Vector2i] = []
var _posed := PackedVector3Array()


func _init(body: MeshInstance3D) -> void:
	_body = body
	rig = body.get_node(body.skeleton)
	var surface := body.mesh.surface_get_arrays(0)
	_vertices = surface[Mesh.ARRAY_VERTEX]
	_bones = surface[Mesh.ARRAY_BONES]
	_weights = surface[Mesh.ARRAY_WEIGHTS]
	_influences = _bones.size() / _vertices.size()
	var wrists := [rig.find_bone("LeftHand"), rig.find_bone("RightHand")]
	var bind_side := PackedInt32Array()
	for i in body.skin.get_bind_count():
		var bone := body.skin.get_bind_bone(i)
		if bone < 0:
			bone = rig.find_bone(body.skin.get_bind_name(i))
		_bind_bones.append(bone)
		while bone >= 0 and bone not in wrists:
			bone = rig.get_bone_parent(bone)
		bind_side.append(wrists.find(bone))

	_posed.resize(_vertices.size())
	for v in _vertices.size():
		var first := v * _influences
		var strongest := first
		for j in range(first + 1, first + _influences):
			if _weights[j] > _weights[strongest]:
				strongest = j
		var side := bind_side[_bones[strongest]]
		_side.append(side)
		if side >= 0:
			_hands.append(v)

	var indices: PackedInt32Array = surface[Mesh.ARRAY_INDEX]
	var unique := {}
	for face in range(0, indices.size(), 3):
		for j in 3:
			var a := indices[face + j]
			var b := indices[face + (j + 1) % 3]
			if _side[a] >= 0 and _side[a] == _side[b]:
				unique[Vector2i(mini(a, b), maxi(a, b))] = true
	_edges.assign(unique.keys())


func sample() -> void:
	var binds: Array[Transform3D] = []
	for i in _bind_bones.size():
		binds.append(rig.global_transform * rig.get_bone_global_pose(_bind_bones[i]) * _body.skin.get_bind_pose(i))
	for v in _hands:
		var p := Vector3.ZERO
		for j in range(v * _influences, (v + 1) * _influences):
			p += (binds[_bones[j]] * _vertices[v]) * _weights[j]
		_posed[v] = p


static func solid(meshes: Array[MeshInstance3D]) -> TriangleMesh:
	var faces := PackedVector3Array()
	for instance in meshes:
		faces.append_array(instance.global_transform * instance.mesh.get_faces())
	var result := TriangleMesh.new()
	result.create_from_faces(faces)
	return result


func crosses(solid_mesh: TriangleMesh) -> bool:
	for edge in _edges:
		if not solid_mesh.intersect_segment(_posed[edge.x], _posed[edge.y]).is_empty():
			return true
	return false


func clay_clearance(pot: Node3D) -> Vector2:
	var pottery := pot.get_node("Pot").get_child(0, true)
	var wall: CylinderMesh = pottery.get_child(0).mesh
	var rim: CylinderMesh = pottery.get_child(1).mesh
	var inverse := pot.global_transform.affine_inverse()
	var nearest := Vector2(INF, INF)
	for v in _hands:
		var p := inverse * _posed[v]
		var radial := Vector2(p.x, p.z).length()
		var radius := lerpf(wall.bottom_radius, wall.top_radius, clampf(p.y / wall.height, 0.0, 1.0))
		var wall_gap := maxf(radial - radius, maxf(-p.y, p.y - wall.height))
		var rim_gap := maxf(radial - rim.top_radius, maxf(wall.height - rim.height - p.y, p.y - wall.height))
		nearest[_side[v]] = minf(nearest[_side[v]], minf(wall_gap, rim_gap))
	return nearest
