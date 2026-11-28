class_name PostureFix
extends SkeletonModifier3D
## Straightens the Mixamo clips on MakeHuman bodies. Runs after the animation, every frame.
## - Collarbones: Mixamo clips (Walk most of all) drop them on top of MakeHuman's already sloped ones, so he looks
##   narrow when walking. They're lifted back to rest and the upper arms turned back, so the arm swing stays as animated.
## - Waist: every clip leans the torso back from the Spine bone. It's tilted forward there and the neck turned back
##   by the same amount, so the head still faces where the clip points it.

## 0 = clip unchanged, 1 = collarbones fully at rest.
@export_range(0.0, 1.0) var shoulder_amount := 1.0
## Degrees the torso is tilted forward at the waist.
@export_range(-20.0, 20.0) var waist_forward_deg := 7.0
## How much the neck cancels the waist tilt. Garden work lets the gaze follow the hands.
@export_range(0.0, 1.0) var neck_counterbalance := 1.0


func _process_modification_with_delta(_delta: float) -> void:
	var sk := get_skeleton()
	for side in ["Left", "Right"]:
		var clav := sk.find_bone(side + "Shoulder")
		var arm := sk.find_bone(side + "UpperArm")
		if clav < 0 or arm < 0:
			continue
		var old := sk.get_bone_pose_rotation(clav)
		var new := old.slerp(sk.get_bone_rest(clav).basis.get_rotation_quaternion(), shoulder_amount)
		sk.set_bone_pose_rotation(clav, new)
		# same parent, so keeping the arm's world rotation is just undoing the collarbone change locally
		sk.set_bone_pose_rotation(arm, new.inverse() * old * sk.get_bone_pose_rotation(arm))
	var spine := sk.find_bone("Spine")
	var neck := sk.find_bone("Neck")
	if spine >= 0 and neck >= 0:
		_pitch(sk, spine, waist_forward_deg)
		_pitch(sk, neck, -waist_forward_deg * neck_counterbalance)


## Turns a bone forward (+) or back (-) around the body's side-to-side axis. The skeleton faces +Z, X is to its left.
func _pitch(sk: Skeleton3D, bone: int, deg: float) -> void:
	var parent := sk.get_bone_global_pose(sk.get_bone_parent(bone)).basis.get_rotation_quaternion()
	var r := Quaternion(Vector3.RIGHT, deg_to_rad(deg))
	sk.set_bone_pose_rotation(bone, parent.inverse() * r * parent * sk.get_bone_pose_rotation(bone))
