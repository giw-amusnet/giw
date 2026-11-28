extends Node
## Bellwash, outside the locked house on a foggy morning (after the drive from the apartment, see prologue.gd).
## Try the front door, go to the boarded living-room window, wipe the grime off the glass between the boards
## (hold E), see Senna's portrait above the mantel, hold E to focus on it, and get pulled into her memory.
## Once the memory has been played (Story.memory_done), return_2008.gd runs the present instead.
## Finds things by group: "intro_door" (an Interactable), "intro_window" (the grime, window_dust.gd) and
## "intro_photo" (the photo, with an Interactable child and a FocusPoint marker where the camera ends up).

const MEMORY_SCENE := "res://scenes/memory_1977.tscn"
const DOOR_LINES: PackedStringArray = ["It's locked...", "Maybe I can see inside through one of the windows."]
const DOOR_AGAIN_LINES: PackedStringArray = ["Still locked."]
const WIPED_LINES: PackedStringArray = ["There's a portrait above the fireplace..."]

## Field of view when the focus is complete.
@export var focus_fov := 35.0
## Seconds the camera takes to pull into the photo.
@export var pull_time := 1.4
## Seconds of black before the memory starts.
@export var black_time := 0.5
@export var fade_in_time := 3.0

@onready var _player: CharacterBody3D = $"../Player"
@onready var _camera: Camera3D = $"../Player/Camera3D"
@onready var _interactor: Interactor = $"../Player/Camera3D/Interactor"
@onready var _hud: CanvasLayer = $"../HUD"
@onready var _tick: AudioStreamPlayer = $Tick
@onready var _swell: AudioStreamPlayer = $Swell

var _door: Interactable
var _window: WindowDust
var _photo: Interactable
var _focus_point: Node3D
var _base_fov: float
var _door_tried := false


func _ready() -> void:
	if Story.memory_done:
		(get_tree().get_first_node_in_group(&"intro_window") as WindowDust).show_wiped()  # he wiped it before
		return
	_door = get_tree().get_first_node_in_group(&"intro_door") as Interactable
	var photo_root := get_tree().get_first_node_in_group(&"intro_photo")
	_photo = photo_root.find_child("Interactable", true, false) as Interactable
	_focus_point = photo_root.find_child("FocusPoint", true, false) as Node3D
	_window = get_tree().get_first_node_in_group(&"intro_window") as WindowDust
	_window.use.enabled = false  # the window can be wiped once the door has been tried
	_window.wiped.connect(_on_window_wiped)
	_photo.enabled = false  # and the photo used once the window is wiped
	_base_fov = _camera.fov
	_door.interacted.connect(_on_door_tried)
	_photo.progress_changed.connect(_on_focus_progress)
	_photo.interacted.connect(_on_photo_focused)
	_hud.watch(_interactor)
	_hud.fade_from_black(fade_in_time)
	await get_tree().create_timer(1.2, false).timeout
	_hud.caption("Bellwash", 3.0)


func _unhandled_input(event: InputEvent) -> void:
	# debug builds: F9 jumps straight into the memory
	if OS.is_debug_build() and event is InputEventKey and event.pressed and event.keycode == KEY_F9 and not Story.memory_done:
		Era.current = Era.Period.THEN
		get_tree().change_scene_to_file(MEMORY_SCENE)


func _on_door_tried() -> void:
	_door.get_node("LockedSound").play()
	_hud.say(DOOR_AGAIN_LINES if _door_tried else DOOR_LINES)
	if not _door_tried:
		_window.use.enabled = true
	_door_tried = true


func _on_window_wiped() -> void:
	_hud.say(WIPED_LINES)
	_photo.enabled = true


func _on_focus_progress(progress: float) -> void:
	var k := smoothstep(0.0, 1.0, progress)
	_camera.fov = lerpf(_base_fov, focus_fov, k)
	_hud.set_focus(k)
	if progress > 0.0:
		if not _tick.playing:
			_tick.play()
		_tick.volume_db = linear_to_db(lerpf(0.08, 1.0, progress))
	else:
		_tick.stop()


func _on_photo_focused() -> void:
	_player.input_locked = true
	_interactor.locked = true
	_hud.set_cutscene(true)
	_swell.play()
	var from := _camera.global_transform
	var to := _focus_point.global_transform
	var pull := create_tween()
	pull.tween_method(func(k: float) -> void: _camera.global_transform = from.interpolate_with(to, k),
		0.0, 1.0, pull_time).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	await pull.finished
	_hud.black()
	_tick.stop()
	_swell.stop()
	for n in get_tree().get_nodes_in_group(&"ambience"):
		if n.has_method("stop"):
			n.stop()
	await get_tree().create_timer(black_time, false).timeout
	Era.current = Era.Period.THEN
	get_tree().change_scene_to_file(MEMORY_SCENE)
