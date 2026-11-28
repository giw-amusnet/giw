class_name SitPose
extends SkeletonModifier3D
## A seated pose anchored to the seat top, with the feet planted and hands resting on the thighs.
## The actor's origin stays on the floor so getting up blends back into locomotion.

## Extra depth between the thigh joints and the fabric resting on the seat.
@export var clothing_clearance := 0.0
var seat_height := 0.445  # garden_bench.tscn, measured at the top of the planks
var _resting_fingers: Dictionary[int, Quaternion] = {}


func _ready() -> void:
	var sk := get_skeleton()
	for side in ["Left", "Right"]:
		for digit in ["Index", "Middle", "Ring", "Little"]:
			for segment in ["Proximal", "Intermediate", "Distal"]:
				var joint := sk.find_bone(side + digit + segment)
				if joint >= 0:
					var rest := sk.get_bone_rest(joint).basis.get_rotation_quaternion()
					var bend := 13.0 if segment == "Intermediate" else 7.0
					_resting_fingers[joint] = rest * Quaternion(Vector3.RIGHT, deg_to_rad(bend))


func _process_modification_with_delta(_delta: float) -> void:
	var sk := get_skeleton()
	var hips := sk.find_bone("Hips")
	var thigh := sk.find_bone("LeftUpperLeg")
	var shin := sk.find_bone("LeftLowerLeg")
	var thigh_length := sk.get_bone_global_rest(thigh).origin.distance_to(sk.get_bone_global_rest(shin).origin)
	var pelvis_above_leg := sk.get_bone_global_rest(hips).origin.y - sk.get_bone_global_rest(thigh).origin.y
	var pelvis := sk.get_bone_global_rest(hips).origin
	pelvis.y = seat_height + thigh_length * 0.23 + clothing_clearance + pelvis_above_leg
	var parent := sk.get_bone_parent(hips)
	if parent >= 0:
		pelvis = sk.get_bone_global_pose(parent).affine_inverse() * pelvis
	sk.set_bone_pose_position(hips, pelvis)
	for side in ["Left", "Right"]:
		var upper := sk.find_bone(side + "UpperLeg")
		var lower := sk.find_bone(side + "LowerLeg")
		var foot := sk.find_bone(side + "Foot")
		var ankle := sk.get_bone_global_rest(foot).origin
		var knee := sk.get_bone_global_pose(upper).origin
		# Godot humanoids face +Z in skeleton space. Bring the knees over the ankles.
		knee.y = ankle.y + sk.get_bone_global_rest(lower).origin.distance_to(ankle)
		knee.z += sqrt(maxf(0.0, thigh_length * thigh_length - pow(knee.y - sk.get_bone_global_pose(upper).origin.y, 2)))
		knee.x += 0.018 if side == "Left" else -0.018
		aim_bone(sk, upper, lower, knee)
		ankle.z = knee.z + 0.025
		ankle.x = knee.x
		aim_bone(sk, lower, foot, ankle)
		var foot_rest := sk.get_bone_global_rest(foot).basis.get_rotation_quaternion()
		sk.set_bone_pose_rotation(foot, sk.get_bone_global_pose(lower).basis.get_rotation_quaternion().inverse() * foot_rest)
		var arm := sk.find_bone(side + "UpperArm")
		var forearm := sk.find_bone(side + "LowerArm")
		var hand := sk.find_bone(side + "Hand")
		var sign_x := 1.0 if side == "Left" else -1.0
		var shoulder := sk.get_bone_global_pose(arm).origin
		aim_bone(sk, arm, forearm, shoulder + Vector3(sign_x * 0.055, -0.22, 0.080))
		var thigh_mid := sk.get_bone_global_pose(upper).origin.lerp(knee, 0.52)
		var lap_height := thigh_length * 0.423 + clothing_clearance * 0.14
		aim_bone(sk, forearm, hand, thigh_mid + Vector3(sign_x * 0.045, lap_height, 0.015))
		# Lay the palms along the slope of the lap, with the thumbs toward each other.
		var fingers := Vector3(-sign_x * 0.58, -0.25, 0.80).normalized()
		var toward_lap := Vector3.RIGHT.cross(fingers).normalized()
		var palm := Basis(fingers.cross(toward_lap), fingers, toward_lap)
		var parent_rotation := sk.get_bone_global_pose(forearm).basis.get_rotation_quaternion()
		sk.set_bone_pose_rotation(hand, parent_rotation.inverse() * palm.get_rotation_quaternion())
	for joint in _resting_fingers:
		sk.set_bone_pose_rotation(joint, _resting_fingers[joint])


static func aim_bone(sk: Skeleton3D, bone: int, child: int, target: Vector3) -> void:
	var pose := sk.get_bone_global_pose(bone)
	var along := (sk.get_bone_global_pose(child).origin - pose.origin).normalized()
	var toward := (target - pose.origin).normalized()
	var parent := sk.get_bone_global_pose(sk.get_bone_parent(bone)).basis.get_rotation_quaternion()
	sk.set_bone_pose_rotation(bone, (parent.inverse() * Quaternion(along, toward) * pose.basis.get_rotation_quaternion()).normalized())


static func on(who: Node) -> SitPose:
	var sk: Skeleton3D = who.find_child("GeneralSkeleton", true, false)
	for child in sk.get_children():
		if child is SitPose:
			return child
	var sit := SitPose.new()
	sit.influence = 0.0
	sk.add_child(sit)
	return sit
