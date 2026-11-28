extends Node3D
## A prop someone carries (a flower, a magazine). After carry(), it stays at one
## of the carrier's bones, upright and turned the way the carrier faces.

## Humanoid bone it follows.
@export var bone := &"RightHand"
## Where it sits from the bone, in the carrier's own directions (x right, y up, z back).
@export var offset := Vector3.ZERO

var _carrier: Node3D
var _skeleton: Skeleton3D
var _bone := -1


func _ready() -> void:
	process_priority = 10  # after the animation has posed the skeleton


## `who` is a character scene's root (scenes/characters/*.tscn).
func carry(who: Node3D) -> void:
	_carrier = who
	_skeleton = who.find_child("GeneralSkeleton", true, false)
	_bone = _skeleton.find_bone(bone)


## Stops following: it stays where it is (put it down with global_transform).
func drop() -> void:
	_bone = -1
	_carrier = null


func _process(_delta: float) -> void:
	if _bone < 0:
		return
	var at := _skeleton.global_transform * _skeleton.get_bone_global_pose(_bone).origin
	var facing := _carrier.global_basis.orthonormalized()
	global_transform = Transform3D(facing, at + facing * offset)
