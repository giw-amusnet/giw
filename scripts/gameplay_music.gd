extends AudioStreamPlayer
## One score follows the player between places. The title screen plays its own theme.


func _ready() -> void:
	stream = preload("res://assets/audio/theme_music/05-Between-the-Rings.wav")
	bus = &"Music"
	volume_db = -6.0
	get_tree().scene_changed.connect(_sync_playback)
	_sync_playback.call_deferred()


func _sync_playback() -> void:
	var scene := get_tree().current_scene
	if scene == null:
		return
	if scene.scene_file_path == Pause.MENU_SCENE:
		stop()
	elif not playing:
		play()
