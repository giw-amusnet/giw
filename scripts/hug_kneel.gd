extends SkeletonModifier3D
## Lower onto both knees to greet a standing child. The knees open to either
## side and the shins fold behind, leaving space in front for the child.

var amount := 0.0
var hip_height := 0.38


static func blend(stage: Stage, actor: Node3D, weight: float, seconds := 0.8, height := 0.38) -> Tween:
	var rig := actor.find_child("GeneralSkeleton", true, false) as Skeleton3D
	var kneel := rig.get_node_or_null("HugKneel")
	if kneel == null:
		kneel = new()
		kneel.name = "HugKneel"
		kneel.hip_height = height
		rig.add_child(kneel)
	var tween := stage.create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(kneel, "amount", weight, seconds)
	if is_zero_approx(weight):
		tween.tween_callback(kneel.queue_free)
	return tween


func _process_modification_with_delta(_delta: float) -> void:
	if is_zero_approx(amount):
		return
	var sk := get_skeleton()
	var hips := sk.find_bone("Hips")
	var rest := sk.get_bone_global_rest(hips).origin
	var pelvis := sk.get_bone_global_pose(hips).origin.lerp(Vector3(rest.x, rest.y * hip_height, rest.z - 0.095), amount)
	var parent := sk.get_bone_parent(hips)
	if parent >= 0:
		pelvis = sk.get_bone_global_pose(parent).affine_inverse() * pelvis
	sk.set_bone_pose_position(hips, pelvis)
	for side in ["Left", "Right"]:
		var thigh := sk.find_bone(side + "UpperLeg")
		var shin := sk.find_bone(side + "LowerLeg")
		var foot := sk.find_bone(side + "Foot")
		var toes := sk.find_bone(side + "Toes")
		var hip := sk.get_bone_global_pose(thigh).origin
		var rest_knee := sk.get_bone_global_rest(shin).origin
		var rest_ankle := sk.get_bone_global_rest(foot).origin
		var thigh_length := rest_knee.distance_to(sk.get_bone_global_rest(thigh).origin)
		var shin_length := rest_knee.distance_to(rest_ankle)
		var knee_height := lerpf(rest_knee.y, thigh_length * 0.15, amount)
		var forward := Vector3(0.33 if side == "Left" else -0.33, 0.0, 1.0).normalized()
		var knee := hip + forward * sqrt(maxf(0.0, thigh_length ** 2 - (hip.y - knee_height) ** 2))
		knee.y = knee_height
		SitPose.aim_bone(sk, thigh, shin, knee)
		var toe_length := rest_ankle.distance_to(sk.get_bone_global_rest(toes).origin)
		var ankle_y := lerpf(rest_ankle.y, toe_length * 0.91, amount)
		var ankle := knee - Vector3.BACK * sqrt(maxf(0.0, shin_length ** 2 - (knee.y - ankle_y) ** 2))
		ankle.y = ankle_y
		SitPose.aim_bone(sk, shin, foot, ankle)
		var roll := lerpf(0.0, deg_to_rad(53.0), amount)
		SitPose.aim_bone(sk, foot, toes, ankle + Vector3(0, -sin(roll), cos(roll)) * toe_length)
