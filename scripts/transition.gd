extends CanvasLayer
## Autoload "Transition": moves the player from one place to the next with the screen black.
## It frees the current scene first, so two places are never loaded at once, plays the journey sound,
## loads the next scene in the background meanwhile, then switches to it. The next scene fades itself in
## (its HUD starts black), so call travel() once the screen is already black.

var busy := false
var _black := ColorRect.new()
var _audio := AudioStreamPlayer.new()


func _ready() -> void:
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS
	_black.color = Color.BLACK
	_black.set_anchors_preset(Control.PRESET_FULL_RECT)
	_black.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_black.visible = false
	add_child(_black)
	_audio.bus = &"Effects"
	_audio.volume_db = -7.0
	add_child(_audio)


## Leaves the current scene for `scene_path`, with `journey` playing over black (it is waited for).
func travel(scene_path: String, journey: AudioStream = null) -> void:
	if busy:
		return
	busy = true
	_black.visible = true
	await get_tree().process_frame  # let the caller's own frame finish before its scene goes
	get_tree().unload_current_scene()
	ResourceLoader.load_threaded_request(scene_path)
	if journey:
		_audio.stream = journey
		_audio.play()
		await get_tree().create_timer(journey.get_length()).timeout
	while ResourceLoader.load_threaded_get_status(scene_path) == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
		await get_tree().process_frame
	get_tree().change_scene_to_packed(ResourceLoader.load_threaded_get(scene_path))
	await get_tree().scene_changed
	_black.visible = false
	busy = false
