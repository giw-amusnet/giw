extends SkeletonModifier3D
## Dialogue gestures layered over each grandparent's base animation.

# Segment duration, then chest pitch, head pitch, upper arm pitch, and elbow pitch in degrees.
const GESTURES := {
	&"nod": [[0.26, Vector4(0.4, 5, 0, 0)], [0.42, Vector4.ZERO]],
	&"welcome": [[0.42, Vector4(1.5, -2, -9, -18)], [0.22, Vector4(1.5, -1, -9, -18)], [0.55, Vector4.ZERO]],
	&"flower": [[0.5, Vector4(2, 3, -13, -22)], [0.35, Vector4(2, 2, -13, -22)], [0.55, Vector4.ZERO]],
}

var actor: Node3D
var arm_side := "Right"
var turn_body := true

var _chest := -1
var _head := -1
var _upper_arm := -1
var _forearm := -1
var _focus_yaw := 0.0
var _head_yaw := 0.0
var _pose := Vector4.ZERO
var _gesture: Tween
var _turn: Tween


func _ready() -> void:
	var skeleton := get_skeleton()
	_chest = skeleton.find_bone("UpperChest")
	_head = skeleton.find_bone("Head")
	_upper_arm = skeleton.find_bone(arm_side + "UpperArm")
	_forearm = skeleton.find_bone(arm_side + "LowerArm")
	_focus_yaw = actor.global_rotation.y


func face(at: Vector3, open_to_yard := 0.0, turn_delay := 0.0) -> void:
	var direction := at - actor.global_position
	direction.y = 0.0
	if direction.length_squared() < 0.0025:
		return
	_focus_yaw = atan2(-direction.x, -direction.z)
	if not turn_body:
		return
	var body := direction.normalized().lerp(Vector3.FORWARD, open_to_yard)
	var body_yaw := atan2(-body.x, -body.z)
	var start := actor.global_rotation.y
	if _turn:
		_turn.kill()
	_turn = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_turn.tween_property(actor, "global_rotation:y", start + angle_difference(start, body_yaw), 0.74).set_delay(turn_delay)


func gesture(cue: StringName) -> void:
	if _gesture:
		_gesture.kill()
	_gesture = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	for key: Array in GESTURES[cue]:
		_gesture.tween_property(self, "_pose", key[1], key[0])


func settle() -> void:
	if _gesture:
		_gesture.kill()
		_gesture = create_tween()
		_gesture.tween_property(self, "_pose", Vector4.ZERO, 0.14)


func _process_modification_with_delta(delta: float) -> void:
	var skeleton := get_skeleton()
	var look := clampf(angle_difference(actor.global_rotation.y, _focus_yaw), -0.45, 0.45)
	_head_yaw = lerpf(_head_yaw, look, 1.0 - exp(-10.0 * delta))
	var outward := 1.0 if arm_side == "Left" else -1.0
	_rotate(skeleton, _chest, Vector3(deg_to_rad(_pose.x), _head_yaw * 0.18, 0.0))
	_rotate(skeleton, _head, Vector3(deg_to_rad(_pose.y), _head_yaw * 0.82, 0.0))
	_rotate(skeleton, _upper_arm, Vector3(deg_to_rad(_pose.z), 0.0, deg_to_rad(-_pose.z * outward * 0.3)))
	_rotate(skeleton, _forearm, Vector3(deg_to_rad(_pose.w), 0.0, 0.0))


func _rotate(skeleton: Skeleton3D, bone: int, angles: Vector3) -> void:
	if bone < 0 or angles.is_zero_approx():
		return
	var parent := skeleton.get_bone_global_pose(skeleton.get_bone_parent(bone)).basis.get_rotation_quaternion()
	var offset := parent.inverse() * Quaternion.from_euler(angles) * parent
	skeleton.set_bone_pose_rotation(bone, (offset * skeleton.get_bone_pose_rotation(bone)).normalized())
