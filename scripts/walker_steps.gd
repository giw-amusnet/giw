class_name WalkerSteps
extends AudioStreamPlayer3D
## Footsteps for someone a cutscene moves (Stage.walk() moves people along marks by setting their position):
## put it under the person. A step every `stride` metres they travel along the ground, the sound from the floor
## under them (StepSurface). Under the player it only plays while input_locked: walking freely, player.gd does it.

@export var stride := 0.72

var _last := Vector3.ZERO
var _walked := 0.0


func _ready() -> void:
	if bus == &"Master":
		bus = &"Footsteps"
	unit_size = 3.0
	max_db = -2.0
	_last = (get_parent() as Node3D).global_position


func _physics_process(_delta: float) -> void:
	var who := get_parent() as Node3D
	var p := who.global_position
	var moved := Vector2(p.x - _last.x, p.z - _last.z).length()
	_last = p
	var locked: Variant = who.get(&"input_locked")
	if moved > 0.5 or (locked is bool and not locked):
		return  # put somewhere else in one go, or a player walking by themselves
	if moved < 0.0005:
		_walked = stride * 0.6  # standing: the first step comes soon after setting off
		return
	_walked += moved
	if _walked < stride:
		return
	_walked = 0.0
	var exclude: Array[RID] = []
	if who is CollisionObject3D:
		exclude.append((who as CollisionObject3D).get_rid())
	stream = StepSurface.sound_at(who, p, exclude)
	play()
