extends Node3D
## Daniel's car (scenes/props/saloon.tscn: car_saloon.glb turned so its front points along +X, like the CSG car it
## replaced, so Exterior/Now/Car keeps its transform). Headlights and tail lights, the engine, and drive(): along a
## path over the ground, turning to follow it, the wheels rolling.

const WHEEL_RADIUS := 0.32

@export var headlight_energy := 4.0
@export var tail_energy := 0.6

@onready var _engine: AudioStreamPlayer3D = $Engine
@onready var _heads: Array[Light3D] = [$HeadlightL, $HeadlightR]
@onready var _tail: Light3D = $TailLights
@onready var _wheels: Array[Node3D] = []

var _wheel_centres: Array[Vector3] = []
var _roll := 0.0


func _ready() -> void:
	for n in $Model.find_children("Wheel*", "MeshInstance3D", true, false):
		_wheels.append(n)
		_wheel_centres.append((n as MeshInstance3D).get_aabb().get_center())
	lights(false)


func lights(on: bool) -> void:
	for h in _heads:
		h.light_energy = headlight_energy if on else 0.0
	_tail.light_energy = tail_energy if on else 0.0


## The engine recording: starts, idles and pulls away (car_engine.ogg), from `from` seconds in.
func engine(on: bool, from := 0.0) -> void:
	if on:
		_engine.play(from)
	else:
		create_tween().tween_property(_engine, "volume_db", -60.0, 0.8)


## Drives through `points` (world space, on the ground) in `seconds`, easing in and out, facing the way it goes.
func drive(points: PackedVector3Array, seconds: float) -> void:
	var path := Curve3D.new()
	for p in points:
		path.add_point(p)
	var length := path.get_baked_length()
	var t := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t.tween_method(func(d: float) -> void: _place(path, d), 0.0, length, seconds)
	await t.finished


func _place(path: Curve3D, d: float) -> void:
	var at := path.sample_baked(d)
	var ahead := path.sample_baked(minf(d + 0.5, path.get_baked_length()))
	if d + 0.5 > path.get_baked_length():
		ahead = at + (at - path.sample_baked(maxf(d - 0.5, 0.0)))
	_roll += (at - global_position).length() / WHEEL_RADIUS
	global_position = at
	var fwd := (ahead - at).normalized()
	if fwd.length() > 0.1:
		var side := fwd.cross(Vector3.UP).normalized()  # the car's local +Z
		global_basis = Basis(fwd, side.cross(fwd), side)
	for i in _wheels.size():
		var c := _wheel_centres[i]
		_wheels[i].transform = Transform3D(Basis(Vector3.RIGHT, -_roll), Vector3.ZERO).translated_local(-c).translated(c)
