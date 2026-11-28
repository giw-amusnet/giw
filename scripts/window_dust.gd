class_name WindowDust
extends MeshInstance3D
## Grime on a window pane (shaders/window_dust.gdshader). Holding E on its Interactable child wipes a
## patch clean; the wiped part never comes back, even if the player lets go halfway.

signal wiped

@onready var use: Interactable = $Interactable
@onready var _sound: AudioStreamPlayer3D = $WipeSound
var _clean := 0.0
var _last := 0.0


func _ready() -> void:
	set_instance_shader_parameter(&"clean", 0.0)
	use.progress_changed.connect(_on_progress)
	use.interacted.connect(_on_wiped)


func _on_progress(p: float) -> void:
	var rubbing := p > _last
	_last = p
	if rubbing and not _sound.playing:
		_sound.play()
	elif not rubbing:
		_sound.stop()
	if p > _clean:
		_clean = p
		set_instance_shader_parameter(&"clean", _clean)


## The pane as it is once wiped, without a sound or the signal (back in the present after the memory).
func show_wiped() -> void:
	_clean = 1.0
	set_instance_shader_parameter(&"clean", 1.0)
	use.enabled = false


func _on_wiped() -> void:
	_clean = 1.0
	set_instance_shader_parameter(&"clean", 1.0)
	_sound.stop()
	wiped.emit()
