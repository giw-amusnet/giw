extends AudioStreamPlayer3D
## Plays its stream now and then, after a random pause: house creaks, the broken gate's hinge.
## Give it an AudioStreamRandomizer (e.g. assets/audio/house_creaks/house_creaks.tres) so each play differs.

@export var min_gap := 8.0
@export var max_gap := 25.0


func _ready() -> void:
	finished.connect(_wait)
	_wait()


func _wait() -> void:
	get_tree().create_timer(randf_range(min_gap, max_gap), false).timeout.connect(play)
