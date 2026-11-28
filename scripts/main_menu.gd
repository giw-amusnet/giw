extends Node3D
## The main menu (scenes/main_menu.tscn): the house in Bellwash at night, empty and cold, seen from the lane
## by a camera that drifts slowly along it, with the menu music and the wind. Play pushes in towards the house
## while everything fades to black, then starts the game in Daniel's flat (the prologue). Graphics steps through the
## quality levels (the Graphics autoload). Quit closes the game.

const FIRST_SCENE := "res://scenes/apartment.tscn"
## Chapters (menu > Chapters): where each part of the story starts, and how far the story has got by then.
const CHAPTERS: Array[Dictionary] = [
	{title = "Prologue: The letter", scene = FIRST_SCENE},
	{title = "I. The key", scene = "res://scenes/main.tscn"},
	{title = "II. Grandma's cosmos  (12 May 2001)", scene = "res://scenes/past_may_2001.tscn", then = true,
		story = {door_unlocked = true, visited_past = true}},
	{title = "III. Grandma", scene = "res://scenes/present_garden.tscn",
		story = {door_unlocked = true, visited_past = true, grandma_saved = true, back_from_past = true}},
	{title = "IV. The wooden bird  (9 June 2001)", scene = "res://scenes/memory_grandpa.tscn", then = true,
		story = {door_unlocked = true, visited_past = true, grandma_saved = true, reunited = true}},
	{title = "V. Grandpa", scene = "res://scenes/present_honey.tscn",
		story = {door_unlocked = true, visited_past = true, grandma_saved = true, reunited = true, grandpa_saved = true}},
]
## Height of a menu row (button and gap).
const ROW := 44.0

## Night over the house (instead of the house's grey morning).
@export var menu_environment: Environment
## Seconds the house takes to come out of the dark when the menu opens.
@export var fade_in_time := 3.0
## Seconds from pressing Play to black.
@export var fade_out_time := 3.5
## How far the camera drifts each way along the lane, and how long one sway takes (seconds).
@export var drift := Vector3(1.5, 0.25, 0.6)
@export var drift_period := 70.0
## How far the camera moves towards the house after Play.
@export var push_in := 2.4

@onready var _camera: Camera3D = $Camera
@onready var _music: AudioStreamPlayer = $Music
@onready var _wind: AudioStreamPlayer = $Wind
@onready var _ui: Control = $UI/Menu
@onready var _black: ColorRect = $UI/Black
@onready var _play: Button = $UI/Menu/Buttons/Play
@onready var _quit: Button = $UI/Menu/Buttons/Quit
@onready var _graphics: Button = $UI/Menu/Buttons/Graphics

var _home: Transform3D
var _target: Vector3
var _t := 0.0
var _push := 0.0
var _leaving := false
var _chapters := Button.new()
var _list := VBoxContainer.new()


func _enter_tree() -> void:
	Era.current = Era.Period.NOW


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var env := $House/WorldEnvironment as WorldEnvironment
	env.environment = menu_environment
	$House/MorningSun.visible = false
	$House/Exterior/Now/Car.visible = false  # Daniel hasn't come yet
	$House/Exterior/Now/Wind.stop()  # The menu fades its own copy of the same wind loop.
	_home = _camera.global_transform
	_target = $LookAt.global_position
	_t = drift_period * 0.25  # start mid-sway, already moving
	_play.pressed.connect(_on_play)
	_quit.pressed.connect(_on_quit)
	_graphics.text = Graphics.label()
	_graphics.pressed.connect(_on_graphics)
	_build_chapters()
	$UI/Menu/Title.text = str(ProjectSettings.get_setting("application/config/name")).to_upper()
	_ui.modulate.a = 0.0
	_black.color.a = 1.0
	var vol_music := _music.volume_db
	var vol_wind := _wind.volume_db
	_music.volume_db = -50.0
	_wind.volume_db = -50.0
	_music.play()
	_wind.play()
	var t := create_tween().set_parallel()
	t.tween_property(_black, "color:a", 0.0, fade_in_time).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t.tween_property(_music, "volume_db", vol_music, fade_in_time * 0.8).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	t.tween_property(_wind, "volume_db", vol_wind, fade_in_time).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	t.tween_property(_ui, "modulate:a", 1.0, 1.6).set_delay(fade_in_time * 0.6)
	_play.grab_focus()


func _process(delta: float) -> void:
	_t += delta
	var s := sin(TAU * _t / drift_period)
	var pos := _home.origin + Vector3(drift.x * s, drift.y * sin(TAU * _t / (drift_period * 0.37)), drift.z * cos(TAU * _t / drift_period))
	var toward := (_target - pos).normalized()
	pos += toward * _push
	# a breath of handheld sway, so the shot never sits dead still
	var look := _target + Vector3(sin(_t * 0.31) * 0.12, sin(_t * 0.23) * 0.08, 0.0)
	_camera.look_at_from_position(pos, look)


func _on_graphics() -> void:
	Graphics.cycle()
	_graphics.text = Graphics.label()


func _on_play() -> void:
	_leave_for(FIRST_SCENE, {})


## Chapters: a list of the story's parts in place of the menu, and Back.
func _build_chapters() -> void:
	var buttons: VBoxContainer = $UI/Menu/Buttons
	_chapters.text = "Chapters"
	_chapters.alignment = HORIZONTAL_ALIGNMENT_LEFT
	buttons.add_child(_chapters)
	buttons.move_child(_chapters, 1)
	buttons.offset_bottom += ROW  # grow downwards: Play stays where it was, clear of the title's line
	_chapters.pressed.connect(_show_chapters.bind(true))
	_play.focus_neighbor_bottom = _play.get_path_to(_chapters)
	_graphics.focus_neighbor_top = _graphics.get_path_to(_chapters)
	_list.visible = false
	_list.add_theme_constant_override(&"separation", 10)
	$UI/Menu.add_child(_list)
	_list.anchor_top = 1.0
	_list.anchor_bottom = 1.0
	_list.offset_left = buttons.offset_left
	_list.offset_right = buttons.offset_right
	# Where the title stands: the title and its line step aside while the list is open, so it fits above the bottom.
	_list.offset_top = ($UI/Menu/Title as Control).offset_top + 40.0
	_list.offset_bottom = _list.offset_top + ROW * (CHAPTERS.size() + 1)
	for chapter: Dictionary in CHAPTERS:
		var b := Button.new()
		b.text = chapter.title
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.pressed.connect(func() -> void: _leave_for(chapter.scene, chapter))
		_list.add_child(b)
	var back := Button.new()
	back.text = "Back"
	back.alignment = HORIZONTAL_ALIGNMENT_LEFT
	back.pressed.connect(_show_chapters.bind(false))
	_list.add_child(back)
	var marker := $UI/Menu/Marker
	for b: Button in [_chapters] + _list.get_children():
		b.mouse_entered.connect(b.grab_focus)
		b.focus_entered.connect(marker._mark.bind(b))
		b.focus_exited.connect(marker._unmark)


func _show_chapters(on: bool) -> void:
	$UI/Menu/Buttons.visible = not on
	$UI/Menu/Title.visible = not on
	$UI/Menu/Rule.visible = not on
	_list.visible = on
	(_list.get_child(0) if on else _chapters).grab_focus()


## Fades out towards the house (Play, or a chapter), then starts `scene` with Story and Era as `chapter` says.
func _leave_for(scene: String, chapter: Dictionary) -> void:
	if _leaving:
		return
	_leaving = true
	for b in [_play, _graphics, _quit, _chapters] + _list.get_children():
		b.disabled = true
	_play.release_focus()
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
	var t := create_tween().set_parallel()
	t.tween_property(_ui, "modulate:a", 0.0, 1.0)
	t.tween_property(self, "_push", push_in, fade_out_time).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	t.tween_property(_black, "color:a", 1.0, fade_out_time).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	t.tween_property(_music, "volume_db", -50.0, fade_out_time + 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	t.tween_property(_wind, "volume_db", -50.0, fade_out_time).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	await t.finished
	await get_tree().create_timer(0.6, false).timeout  # a moment of black before the flat
	Story.reset()
	for flag: String in chapter.get("story", {}):
		Story.set(flag, chapter.story[flag])
	Era.current = Era.Period.THEN if chapter.get("then", false) else Era.Period.NOW
	Transition.travel(scene)


func _on_quit() -> void:
	if _leaving:
		return
	_leaving = true
	_play.disabled = true
	_graphics.disabled = true
	_quit.disabled = true
	var t := create_tween().set_parallel()
	t.tween_property(_black, "color:a", 1.0, 0.8)
	t.tween_property(_music, "volume_db", -50.0, 0.8)
	t.tween_property(_wind, "volume_db", -50.0, 0.8)
	await t.finished
	get_tree().quit()
