extends BoneAttachment3D
## The picked cosmos stays in the pinch of Lily's left hand through the walk, run and wave.

func _ready() -> void:
	var girl := get_parent() as Node3D
	var sk: Skeleton3D = girl.find_child("GeneralSkeleton", true, false)
	set_use_external_skeleton(true)
	set_external_skeleton(get_path_to(sk))
	bone_name = &"LeftHand"
	HandGrip.on(girl, "Left")
