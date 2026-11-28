extends Node
## Bellwash after the drive from Brinport (Story.arriving, intro.gd starts it): seen from the lane, Daniel's car comes
## over the hill on Millrace Lane in the fog with its headlights on and pulls up by the house; the engine stops, the
## screen goes dark, a car door shuts, and he is standing at the gate, in first person.

## Over the eastern hill and down to where the car stays parked (Exterior/Now/Car): points on the lane, on the ground.
const ROUTE: Array[Vector3] = [
	Vector3(46.0, 1.25, 22.9), Vector3(34.0, 2.95, 22.9), Vector3(27.0, 3.55, 22.9), Vector3(20.0, 2.7, 23.0),
	Vector3(14.0, 1.35, 23.1), Vector3(8.5, 0.5, 23.15), Vector3(3.4, 0.18, 23.15),
]
const DRIVE_TIME := 11.0
## Where the camera stands: on the verge west of the gate, looking up the lane.
const CAMERA_AT := Vector3(-4.2, 1.45, 25.4)
const DOOR_SHUT := preload("res://assets/audio/door_shut/door_shut.ogg")

var _cam := Camera3D.new()
var _follow: Node3D


func play(player: CharacterBody3D, stage: Stage, car: Node3D, hud: CanvasLayer) -> void:
	_cam.fov = 50.0
	add_child(_cam)
	_cam.global_position = CAMERA_AT
	_follow = car
	car.global_position = ROUTE[0]
	car.lights(true)
	car.engine(true, 3.0)
	await car.drive(PackedVector3Array(ROUTE), DRIVE_TIME)
	await stage.wait(0.6)
	car.engine(false)
	hud.fade_to_black(1.4)
	await stage.wait(0.7)
	car.lights(false)
	await stage.wait(1.0)
	var door := AudioStreamPlayer3D.new()
	door.stream = DOOR_SHUT
	car.add_child(door)
	door.play()
	set_process(false)
	(player.get_node("Camera3D") as Camera3D).make_current()  # he is at the gate, where the scene put him
	await stage.wait(0.9)
	hud.fade_from_black(1.8)
	queue_free()


func _process(_delta: float) -> void:
	if not is_instance_valid(_cam) or not _cam.is_inside_tree():
		return
	_cam.make_current()  # the player's camera mustn't take over mid-shot
	if is_instance_valid(_follow):
		var target := _follow.global_position + Vector3(0.0, 1.0, 0.0)
		var look := _cam.global_transform.looking_at(target, Vector3.UP)
		_cam.global_basis = _cam.global_basis.slerp(look.basis, 0.08).orthonormalized()
