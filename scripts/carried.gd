extends Node3D
## A prop someone carries (a flower, a magazine). After carry(), it stays at one
## of the carrier's bones, upright and turned the way the carrier faces.

## Humanoid bone it follows.
@export var bone := &"RightHand"
## Where it sits from the bone, in the carrier's own directions (x right, y up, z back).
@export var offset := Vector3.ZERO
## An optional contact point on the prop. Its position stays on the chosen finger.
@export var grip: Marker3D
var grip_rotation := Basis.IDENTITY

var _carrier: Node3D
var _skeleton: Skeleton3D
var _bone := -1
var _bone_position := Vector3.ZERO


func _ready() -> void:
	process_priority = 10  # after the animation has posed the skeleton


## `who` is a character scene's root (scenes/characters/*.tscn).
func carry(who: Node3D) -> void:
	drop()
	_carrier = who
	_skeleton = who.find_child("GeneralSkeleton", true, false)
	if not _skeleton:
		return
	_bone = _skeleton.find_bone(bone)
	if _bone < 0:
		return
	if grip:
		grip_rotation = who.global_basis.orthonormalized().inverse() * global_basis
	_skeleton.skeleton_updated.connect(_read_pose)
	_read_pose()
	_process(0.0)


## Stops following: it stays where it is (put it down with global_transform).
func drop() -> void:
	if is_instance_valid(_skeleton) and _skeleton.skeleton_updated.is_connected(_read_pose):
		_skeleton.skeleton_updated.disconnect(_read_pose)
	_bone = -1
	_carrier = null
	_skeleton = null


func _read_pose() -> void:
	_bone_position = _skeleton.get_bone_global_pose(_bone).origin


func _process(_delta: float) -> void:
	if _bone < 0 or not is_instance_valid(_skeleton):
		return
	var at := _skeleton.to_global(_bone_position)
	var facing := _carrier.global_basis.orthonormalized()
	if grip:
		var held := facing * grip_rotation
		global_transform = Transform3D(held, at - held * grip.position)
	else:
		global_transform = Transform3D(facing, at + facing * offset)
