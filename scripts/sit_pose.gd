class_name SitPose
extends SkeletonModifier3D
## Bends whoever's skeleton it's on into sitting, on top of whatever clip plays (the animation library has no sitting
## clip): thighs forward, knees bent, a slight lean, and the hips lowered by a thigh's length, so the feet stay on the
## ground in front of the seat. `influence` blends it in: 0 standing .. 1 seated. Put the person where their hips go,
## at the back of the seat: SitPose.seat() places and fades them in.

## Degrees the thighs come forward and the knees bend.
@export var hip_angle := 86.0
@export var knee_angle := 84.0
## Degrees the back leans forward (negative: back).
@export var lean := 4.0

var _thigh := -1.0


func _process_modification_with_delta(_delta: float) -> void:
	var sk := get_skeleton()
	if sk == null:
		return
	var hips := sk.find_bone("Hips")
	if _thigh < 0.0:
		var up := sk.find_bone("LeftUpperLeg")
		var low := sk.find_bone("LeftLowerLeg")
		_thigh = sk.get_bone_global_rest(up).origin.distance_to(sk.get_bone_global_rest(low).origin)
	for side in ["Left", "Right"]:
		var thigh := sk.find_bone(side + "UpperLeg")
		var shin := sk.find_bone(side + "LowerLeg")
		sk.set_bone_pose_rotation(thigh, sk.get_bone_pose_rotation(thigh) * Quaternion(Vector3.RIGHT, deg_to_rad(hip_angle)))
		sk.set_bone_pose_rotation(shin, sk.get_bone_pose_rotation(shin) * Quaternion(Vector3.RIGHT, deg_to_rad(knee_angle)))
	var spine := sk.find_bone("Spine")
	if spine >= 0:
		sk.set_bone_pose_rotation(spine, sk.get_bone_pose_rotation(spine) * Quaternion(Vector3.RIGHT, deg_to_rad(-lean)))
	sk.set_bone_pose_position(hips, sk.get_bone_pose_position(hips) + Vector3(0, -_thigh, 0))


## Adds a SitPose to a character scene's skeleton (scenes/characters/*.tscn), or returns the one it has.
static func on(who: Node) -> SitPose:
	var sk: Skeleton3D = who.find_child("GeneralSkeleton", true, false)
	for c in sk.get_children():
		if c is SitPose:
			return c
	var sit := SitPose.new()
	sit.influence = 0.0
	sk.add_child(sit)
	return sit
