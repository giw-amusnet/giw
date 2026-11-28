class_name FamilyPortrait
extends Node3D
## The black-and-white family portrait above the living-room mantel (Story_Outline.md, "Rules of the portrait"):
## Grandpa and Grandma, Mom and Dad, and Danny at eight in front, his hand blurred because he moved just before the
## shutter. In the present it's under dusty glass. Touching it takes Daniel into his childhood; each thing he changes
## there brings one person's part of it back in colour. Its Interactable is set up by whoever runs the scene
## (intro.gd, past_may_2001.gd, reunion.gd); FocusPoint is where the camera ends up when it pulls him in.

enum Part { ELEANOR, ARTHUR, PARENTS, DANNY }

## Where Grandma's face and Danny's blurred hand are in the photo (scripts/portrait_studio.gd prints them).
const FACE_UV := Vector2(0.406, 0.295)
const HAND_UV := Vector2(0.436, 0.751)

@onready var use: Interactable = $Interactable
@onready var focus_point: Marker3D = $FocusPoint
@onready var _photo: MeshInstance3D = $Photo
var _colour := Vector4.ZERO
var _dust := 0.0
var _wiped := 0.0


func _ready() -> void:
	_photo.set_instance_shader_parameter(&"colour", _colour)


## Standing in the living room in front of the portrait: on the ground floor, on the photo's side of the wall
## (so not in the study behind it), and within `limit` metres of it across the floor.
func near(pos: Vector3, limit := 2.0) -> bool:
	var to := pos - global_position
	return pos.y < 1.0 and to.dot(global_basis.z) > 0.0 and Vector2(to.x, to.z).length() < limit


## 0 black and white .. 1 in colour, straight away.
func set_colour(part: Part, amount: float) -> void:
	_colour[part] = amount
	_photo.set_instance_shader_parameter(&"colour", _colour)


func colour_of(part: Part) -> float:
	return _colour[part]


## The colour comes back into one part, from the middle of the figure outwards.
func bloom(part: Part, seconds := 4.0) -> Tween:
	var t := create_tween()
	t.tween_method(func(a: float) -> void: set_colour(part, a), colour_of(part), 1.0, seconds) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	return t


## Dust on the glass: 0 clean .. 1 years of it.
func set_dust(amount: float) -> void:
	_dust = amount
	_photo.set_instance_shader_parameter(&"dust", amount)


## How much of the dust has been wiped from Grandma's face: 0 none .. 1 a clear patch round it.
func set_wiped(amount: float) -> void:
	_wiped = amount
	_photo.set_instance_shader_parameter(&"wiped", amount)


func wiped() -> float:
	return _wiped


## A point on the photo (uv 0..1 from its top left), in the world.
func point_at(uv: Vector2) -> Vector3:
	var size: Vector2 = (_photo.mesh as QuadMesh).size
	return _photo.to_global(Vector3((uv.x - 0.5) * size.x, (0.5 - uv.y) * size.y, 0.005))
