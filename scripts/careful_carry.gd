extends "res://scripts/carried.gd"
## A carried thing that minds how it's carried (a jar of water, a cake on a plate): it tips as the carrier turns and
## starts or stops, and says so (`spilled`) when that's overdone: swinging right round does it, a change of direction
## doesn't. Nothing is lost by it.

signal spilled

## Radians of tilt per radian/second of turning, and per metre/second² of speeding up or slowing down.
@export var turn_sway := 0.16
@export var move_sway := 0.07
## Tilt, in radians, at which it spills.
@export var limit := 0.3

## How far it's tipped now, in radians.
var tilt := Vector2.ZERO
var _yaw := 0.0
var _at := Vector3.ZERO
var _velocity := Vector3.ZERO
var _fresh := true
var _quiet := 0.0  # seconds until it can spill again


func carry(who: Node3D) -> void:
	super(who)
	_fresh = true
	tilt = Vector2.ZERO


func _process(delta: float) -> void:
	super(delta)
	if _bone < 0 or delta <= 0.0:
		return
	var yaw := _carrier.global_rotation.y
	var at := _carrier.global_position
	if _fresh:
		_fresh = false
		_yaw = yaw
		_at = at
		_velocity = Vector3.ZERO
	var velocity := (at - _at) / delta
	var want := Vector2(angle_difference(_yaw, yaw) / delta * turn_sway, (velocity - _velocity).length() * move_sway)
	tilt = tilt.lerp(want.limit_length(0.6), 1.0 - exp(-3.0 * delta))  # slow to tip: a quarter turn isn't enough
	_yaw = yaw
	_at = at
	_velocity = velocity
	global_basis = global_basis * Basis(Vector3.FORWARD, tilt.x) * Basis(Vector3.RIGHT, tilt.y)
	_quiet -= delta
	if tilt.length() > limit and _quiet <= 0.0:
		_quiet = 2.5
		spilled.emit()
