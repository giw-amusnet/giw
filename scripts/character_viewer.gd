extends Node3D
## Debug viewer for character models: slow turntable under studio light.
## Space = next animation, Left/Right = turn, Esc = quit.

const CLIPS: PackedStringArray = ["Idle", "Walk", "Sad_Idle", "Sad_Walk", "Standing_Idle", "Talking", "Interact"]

@export var turn_speed := 0.35  # radians per second

@onready var _turntable: Node3D = $Turntable
@onready var _label: Label = $UI/Label
var _clip := 0


func _ready() -> void:
	_play()


func _process(delta: float) -> void:
	var dir := Input.get_axis("ui_left", "ui_right")
	_turntable.rotate_y((turn_speed if is_zero_approx(dir) else dir * 1.5) * delta)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept"):
		_clip = (_clip + 1) % CLIPS.size()
		_play()
	elif event.is_action_pressed("ui_cancel"):
		get_tree().quit()


func _play() -> void:
	for ap: AnimationPlayer in _turntable.find_children("AnimationPlayer", "AnimationPlayer", true, false):
		ap.play(CLIPS[_clip])
	_label.text = "%s   (Space: next animation, Left/Right: turn, Esc: quit)" % CLIPS[_clip]
