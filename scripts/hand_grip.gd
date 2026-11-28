class_name HandGrip
extends SkeletonModifier3D
## Shapes the fingers around a stem, against a pot or resting on a loved one's
## back. With a frame, the palm turns after the arm IK places the wrist.

const RESTING_CURLS := {
	"Index": Vector3(7, 13, 6), "Middle": Vector3(11, 19, 9),
	"Ring": Vector3(16, 24, 13), "Little": Vector3(21, 28, 15),
}

var wrist_frame: Node3D
## A loose handful can turn with the forearm. A fitted grip follows its prop exactly.
var wrist_limit := PI
var _wrist: int
var _forearm: int
var _thumb: int
var _index: int
var _joints: Array[int] = []
var _rotations: Array[Quaternion] = []


static func on(who: Node3D, side: String, frame: Node3D = null, resting_palm := false,
		finger_curl := Vector3.ZERO) -> HandGrip:
	var sk: Skeleton3D = who.find_child("GeneralSkeleton", true, false)
	var grip := HandGrip.new()
	grip.wrist_frame = frame
	grip._wrist = sk.find_bone(side + "Hand")
	grip._forearm = sk.find_bone(side + "LowerArm")
	grip._index = sk.find_bone(side + "IndexProximal")
	grip._thumb = sk.find_bone(side + "ThumbProximal")
	for finger in ["Index", "Middle", "Ring", "Little"]:
		var angles := Vector3(48, 60, 26) if frame == null else Vector3(14, 22, 17)
		if not finger_curl.is_zero_approx():
			angles = finger_curl
		elif resting_palm:
			angles = RESTING_CURLS[finger]
		elif frame and finger == "Little":
			angles.x += 19.0
		elif frame == null and finger in ["Ring", "Little"]:
			angles += Vector3(6, 8, 5)
		for j in 3:
			var bone := sk.find_bone(side + finger + ["Proximal", "Intermediate", "Distal"][j])
			grip._joints.append(bone)
			grip._rotations.append(sk.get_bone_rest(bone).basis.get_rotation_quaternion() * Quaternion(Vector3.RIGHT, deg_to_rad(angles[j])))
	if frame:
		for segment in ["Metacarpal", "Proximal", "Distal"]:
			var thumb := sk.find_bone(side + "Thumb" + segment)
			grip._joints.append(thumb)
			var rotation := sk.get_bone_rest(thumb).basis.get_rotation_quaternion()
			var handed := 1.0 if side == "Right" else -1.0
			if resting_palm and segment == "Metacarpal":
				rotation = Quaternion(Vector3.UP, handed * deg_to_rad(24.0)) * rotation
			elif segment == "Proximal":
				var opposition := -handed * deg_to_rad(4.0 if resting_palm else 13.0)
				var curl := deg_to_rad(8.0 if resting_palm else 25.0)
				rotation *= Quaternion(Vector3.RIGHT, curl) * Quaternion(Vector3.BACK, opposition)
			grip._rotations.append(rotation)
	sk.add_child(grip)
	return grip


## Override one finger, for a pointing index or a pinch.
func shape_finger(side: String, finger: String, angles: Vector3) -> void:
	var sk := get_skeleton()
	for j in 3:
		var bone := sk.find_bone(side + finger + ["Proximal", "Intermediate", "Distal"][j])
		var slot := _joints.find(bone)
		if slot >= 0:
			_rotations[slot] = sk.get_bone_rest(bone).basis.get_rotation_quaternion() * Quaternion(Vector3.RIGHT, deg_to_rad(angles[j]))


func _process_modification_with_delta(_delta: float) -> void:
	var sk := get_skeleton()
	if wrist_frame:
		var parent := sk.global_basis * sk.get_bone_global_pose(sk.get_bone_parent(_wrist)).basis
		var pose := (parent.inverse() * wrist_frame.global_basis).orthonormalized().get_rotation_quaternion()
		if wrist_limit < PI:
			var neutral := sk.get_bone_rest(_wrist).basis.get_rotation_quaternion()
			var angle := neutral.angle_to(pose)
			if angle > wrist_limit:
				pose = neutral.slerp(pose, wrist_limit / angle)
		sk.set_bone_pose_rotation(_wrist, pose)
	else:
		# Carry the flower a little forward of the skirt, retaining the arm swing of the clip.
		var upper := sk.get_bone_global_pose(sk.get_bone_parent(_forearm)).basis.get_rotation_quaternion()
		var bend := upper.inverse() * Quaternion(Vector3.RIGHT, deg_to_rad(-18.0)) * upper
		sk.set_bone_pose_rotation(_forearm, (bend * sk.get_bone_pose_rotation(_forearm)).normalized())
	for i in _joints.size():
		sk.set_bone_pose_rotation(_joints[i], _rotations[i])
	if wrist_frame:
		return
	# Oppose the thumb to the side of the index finger around the stem.
	var thumb := sk.get_bone_global_pose(_thumb)
	var hand := sk.get_bone_global_pose(_wrist)
	var index := sk.get_bone_global_pose(_index).origin
	var pinch := index + hand.basis * Vector3(0, 0.005, 0.026)
	var aim := Quaternion(thumb.basis.y.normalized(), (pinch - thumb.origin).normalized())
	var parent := sk.get_bone_global_pose(sk.get_bone_parent(_thumb)).basis.get_rotation_quaternion()
	sk.set_bone_pose_rotation(_thumb, (parent.inverse() * aim * thumb.basis.get_rotation_quaternion()).normalized())
