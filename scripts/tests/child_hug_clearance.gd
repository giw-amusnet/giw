extends RefCounted
## Samples the posed skin rather than the IK targets. Each sleeve, trouser leg,
## torso and head is tested separately so space between limbs stays empty.

class PosedMesh:
	var rig: Skeleton3D
	var attachment: BoneAttachment3D
	var instance: MeshInstance3D
	var vertices: PackedVector3Array
	var bones: PackedInt32Array
	var weights: PackedFloat32Array
	var indices: PackedInt32Array
	var binds: Array[int] = []
	var sections: PackedStringArray
	var joints: PackedStringArray
	var stride: int
	var posed: PackedVector3Array

	func _init(mesh: MeshInstance3D) -> void:
		instance = mesh
		var data := mesh.mesh.surface_get_arrays(0)
		vertices = data[Mesh.ARRAY_VERTEX]
		indices = data[Mesh.ARRAY_INDEX]
		posed.resize(vertices.size())
		if not mesh.skin:
			attachment = mesh.get_parent() as BoneAttachment3D
			rig = attachment.get_parent() as Skeleton3D
			sections.resize(vertices.size())
			sections.fill(attachment.bone_name)
			joints = sections.duplicate()
			return
		rig = instance.get_node(instance.skeleton)
		bones = data[Mesh.ARRAY_BONES]
		weights = data[Mesh.ARRAY_WEIGHTS]
		stride = bones.size() / vertices.size()
		for i in mesh.skin.get_bind_count():
			var b := mesh.skin.get_bind_bone(i)
			binds.append(b if b >= 0 else rig.find_bone(mesh.skin.get_bind_name(i)))
		for i in vertices.size():
			var best := i * stride
			for j in range(best + 1, best + stride):
				if weights[j] > weights[best]:
					best = j
			var joint := String(rig.get_bone_name(binds[bones[best]]))
			joints.append(joint)
			var side := "Left" if joint.begins_with("Left") else "Right"
			if "Head" in joint or "Neck" in joint:
				sections.append("Head")
			elif "UpperArm" in joint:
				sections.append(side + "UpperArm")
			elif "LowerArm" in joint:
				sections.append(side + "Forearm")
			elif "Hand" in joint or "Index" in joint or "Middle" in joint or "Ring" in joint or "Little" in joint or "Thumb" in joint:
				sections.append(side + "Hand")
			elif "Leg" in joint or "Foot" in joint or "Toes" in joint:
				sections.append(side + "Leg")
			else:
				sections.append("Torso")

	func update() -> void:
		if attachment:
			var bone := rig.get_bone_global_pose(rig.find_bone(attachment.bone_name))
			posed = rig.global_transform * bone * instance.transform * vertices
			return
		var matrices: Array[Transform3D] = []
		for i in binds.size():
			matrices.append(rig.global_transform * rig.get_bone_global_pose(binds[i]) * instance.skin.get_bind_pose(i))
		for i in vertices.size():
			var p := Vector3.ZERO
			for j in range(i * stride, (i + 1) * stride):
				if weights[j] > 0:
					p += (matrices[bones[j]] * vertices[i]) * weights[j]
			posed[i] = p


const AXES := [Vector3.RIGHT, Vector3.BACK, Vector3(0.7071, 0, 0.7071), Vector3(-0.7071, 0, 0.7071)]

var rigs: Array[Skeleton3D] = []
var child_skins: Array[PosedMesh] = []
var adult_skins: Array[PosedMesh] = []

func _init(child_meshes: Array, adult_meshes: Array) -> void:
	for mesh: MeshInstance3D in child_meshes:
		child_skins.append(PosedMesh.new(mesh))
	for mesh: MeshInstance3D in adult_meshes:
		adult_skins.append(PosedMesh.new(mesh))
	for skin: PosedMesh in child_skins + adult_skins:
		if skin.rig not in rigs:
			rigs.append(skin.rig)


## Capture one frame while all bone modifiers are active.
func capture(tree: SceneTree) -> void:
	for rig in rigs:
		rig.skeleton_updated.connect(update.bind(rig), CONNECT_ONE_SHOT)
	await tree.process_frame
	await tree.process_frame


## Call once for each skeleton from its skeleton_updated signal, while modifiers
## are applied. sample() then examines those cached, world-space skin positions.
func update(rig: Skeleton3D) -> void:
	for skin: PosedMesh in child_skins + adult_skins:
		if skin.rig == rig:
			skin.update()


## Returns the deepest overlap for each combination of adult and child body part.
## With individual_joints enabled, results name the child's dominant skinning bone.
func sample(vertex_step: int = 4, individual_joints := false) -> Dictionary:
	var worst := {}
	for adult in adult_skins:
		var faces := {}
		var bounds := {}
		for i in range(0, adult.indices.size(), 3):
			var a := adult.indices[i]
			var part := adult.sections[a]
			if not faces.has(part):
				faces[part] = PackedVector3Array()
				bounds[part] = AABB(adult.posed[a], Vector3.ZERO)
			for j in 3:
				var vertex := adult.posed[adult.indices[i + j]]
				faces[part].append(vertex)
				bounds[part] = bounds[part].expand(vertex)
		for part: String in faces:
			var shell := TriangleMesh.new()
			shell.create_from_faces(faces[part])
			for child in child_skins:
				for i in range(0, child.posed.size(), vertex_step):
					var p := child.posed[i]
					if not bounds[part].has_point(p):
						continue
					var penetration := INF
					for axis: Vector3 in AXES:
						var front := shell.intersect_segment(p + axis, p)
						var back := shell.intersect_segment(p - axis, p)
						if front.is_empty() or back.is_empty():
							penetration = 0.0
							break
						penetration = minf(penetration, minf(p.distance_to(front.position), p.distance_to(back.position)))
					if penetration > 0.002:
						var joint := child.joints[i] if individual_joints else child.sections[i]
						var key := String(adult.instance.name) + "/" + part + ":" + joint
						worst[key] = maxf(worst.get(key, 0.0), penetration)
	return worst


## Require both palm and finger skin near the actual garment or hair triangles.
static func palm_rests_on(skin: PosedMesh, hand: String,
		receiver: PosedMesh, regions: Array) -> bool:
	var faces := PackedVector3Array()
	for i in range(0, receiver.indices.size(), 3):
		if receiver.sections[receiver.indices[i]] in regions:
			for j in 3:
				faces.append(receiver.posed[receiver.indices[i + j]])
	var surface := TriangleMesh.new()
	surface.create_from_faces(faces)
	var palm := false
	var fingers := false
	# A palm can touch diagonally, particularly around the curve of the skull.
	var directions: Array[Vector3] = []
	for x in [-1, 0, 1]:
		for y in [-1, 0, 1]:
			for z in [-1, 0, 1]:
				var axis := Vector3(x, y, z)
				if axis != Vector3.ZERO:
					directions.append(axis.normalized())
	for i in range(0, skin.posed.size(), 2):
		if skin.sections[i] != hand:
			continue
		var point := skin.posed[i]
		for axis in directions:
			var offset := axis * 0.13
			var hit := surface.intersect_segment(point + offset, point - offset)
			if hit.is_empty() or point.distance_to(hit.position) > 0.018:
				continue
			if skin.joints[i] == hand:
				palm = true
			elif "Thumb" not in skin.joints[i]:
				fingers = true
			if palm and fingers:
				return true
	return false
