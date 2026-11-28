class_name Grip
extends SkeletonModifier3D
## Shapes a character's hands round what they hold, once the arm IK (Stage.reach) has put the wrists there: without
## it the hands stay flat and open, as the walk clip leaves them. Each palm turns to face `palm`, the fingers point
## along `fingers`, and they curl. Both directions are for the right hand, in the skeleton's own space (x to the
## character's left, y up, z forward); the left hand mirrors them. Add it after the reaches, so it runs last.

@export var palm := Vector3(1, 0, 0)
@export var fingers := Vector3(0, 0.25, 1)
## Degrees each finger joint curls towards the palm.
@export_range(0.0, 90.0) var curl := 40.0
## Which hands are shaped. One hand alone (a spoon, a pencil) leaves the other as the animation has it.
var sides: Array[String] = ["Right", "Left"]

const FINGERS := ["Index", "Middle", "Ring", "Little"]
const JOINTS := ["Proximal", "Intermediate", "Distal"]


func _process_modification_with_delta(_delta: float) -> void:
	var sk := get_skeleton()
	if sk == null:
		return
	for side: String in sides:
		var hand := sk.find_bone(side + "Hand")
		if hand < 0:
			continue
		var mirror := Vector3(1, 1, 1) if side == "Right" else Vector3(-1, 1, 1)
		# in the rest pose a hand's Y runs along the fingers and its Z is the palm's normal
		var along := (fingers * mirror).normalized()
		var normal := (palm * mirror)
		normal = (normal - along * normal.dot(along)).normalized()
		var pose := sk.get_bone_global_pose(hand)
		sk.set_bone_global_pose(hand, Transform3D(Basis(along.cross(normal), along, normal), pose.origin))
		for finger: String in FINGERS:
			for joint: String in JOINTS:
				var b := sk.find_bone(side + finger + joint)
				if b >= 0:
					sk.set_bone_pose_rotation(b, sk.get_bone_rest(b).basis.get_rotation_quaternion() * Quaternion(Vector3.RIGHT, deg_to_rad(curl)))
