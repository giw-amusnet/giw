class_name Interactable
extends Area3D
## Something the player can use by looking at it and pressing, or holding, "interact" (E).
## Give it a CollisionShape3D child that covers the object. It lives on physics layer 2
## ("interactable"), which is what the player's Interactor looks for.
## The Interactor sets `holding`; hold progress fills and drains here, so it keeps draining
## after the player looks away.

## Fired on a press, or when a hold completes.
signal interacted
## Hold progress changed, 0..1.
signal progress_changed(value: float)

enum Mode { PRESS, HOLD }

@export var mode: Mode = Mode.PRESS
## Shown under the key prompt, e.g. "Go to Bellwash". Empty: just the key.
@export var prompt := ""
## Seconds of holding to complete.
@export var hold_time := 3.0
## How many times faster progress drains than it fills.
@export var drain_speed := 2.0
## Off: no prompt, can't be used, and the Interactor looks straight through it (to what's behind).
@export var enabled := true:
	set(value):
		enabled = value
		collision_layer = 2 if enabled else 0
		if not enabled:
			holding = false
## Furthest the player's eye can be to use it, in metres.
@export var max_distance := 3.0
## A hold that completed stops being usable.
@export var one_shot := true

var holding := false
var progress := 0.0:
	set(value):
		value = clampf(value, 0.0, 1.0)
		if value != progress:
			progress = value
			progress_changed.emit(progress)


func _ready() -> void:
	collision_layer = 2 if enabled else 0
	collision_mask = 0
	monitoring = false


func _process(delta: float) -> void:
	if mode != Mode.HOLD:
		return
	if holding and enabled:
		progress += delta / hold_time
		if progress >= 1.0:
			holding = false
			if one_shot:
				enabled = false
			interacted.emit()
	elif progress > 0.0 and (enabled or not one_shot):
		progress -= delta / hold_time * drain_speed


## Called by the Interactor on a press.
func press() -> void:
	if enabled and mode == Mode.PRESS:
		interacted.emit()
