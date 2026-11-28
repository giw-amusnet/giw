extends CanvasLayer
## Autoload "Pause" (scenes/pause_menu.tscn). Esc in the game stops everything (the tree is paused: sound,
## cutscenes, the packing timer) and shows, over a blurred still of the game, where and when the player is,
## with Resume, Graphics and Exit. Resume (or Esc again) carries on; Graphics steps through the quality levels (the
## Graphics autoload; the change shows behind the menu); Exit fades to black and goes back to the main menu.
## It only opens in a scene with a Player, and not while Transition is moving between places.

const MENU_SCENE := "res://scenes/main_menu.tscn"
## Where and when each scene is: place, date, and a line under them ("" for none).
const PLACES := {
	"res://scenes/apartment.tscn": ["Brinport", "24 November 2026", ""],
	"res://scenes/main.tscn": ["Bellwash", "24 November 2026", ""],
	"res://scenes/past_may_2001.tscn": ["Bellwash", "12 May 2001", "Danny, eight years old"],
	"res://scenes/memory_grandpa.tscn": ["Bellwash", "9 June 2001", "Danny, eight years old"],
	"res://scenes/past_august_2001.tscn": ["Bellwash", "24 August 2001", "Danny, eight years old"],
	"res://scenes/present_final.tscn": ["Bellwash", "24 November 2026", ""],
	"res://scenes/present_honey.tscn": ["Bellwash", "24 November 2026", ""],
}

var is_open := false
var _mouse_before := Input.MOUSE_MODE_CAPTURED
var _tween: Tween
var _leaving := false

@onready var _blur: ColorRect = $Blur
@onready var _card: Control = $Card
@onready var _place: Label = $Card/Text/Place
@onready var _date: Label = $Card/Text/Date
@onready var _note: Label = $Card/Text/Note
@onready var _resume: Button = $Card/Buttons/Resume
@onready var _exit: Button = $Card/Buttons/Exit
@onready var _graphics: Button = $Card/Buttons/Graphics
@onready var _black: ColorRect = $Black


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	_black.visible = false
	_resume.pressed.connect(close)
	_exit.pressed.connect(_on_exit)
	_graphics.pressed.connect(_on_graphics)


func _input(event: InputEvent) -> void:
	if not event.is_action_pressed("ui_cancel") or event.is_echo():
		return
	if is_open:
		get_viewport().set_input_as_handled()
		close()
	elif can_pause():
		get_viewport().set_input_as_handled()
		open()


## True in a place the player walks around in (it has a Player), when nothing is changing scene.
func can_pause() -> bool:
	var scene := get_tree().current_scene
	return not is_open and not _leaving and not Transition.busy and scene != null and scene.has_node("Player")


func open() -> void:
	if not can_pause():
		return
	is_open = true
	get_tree().paused = true
	_mouse_before = Input.mouse_mode
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var place: Array = PLACES.get(get_tree().current_scene.scene_file_path, ["", "", ""])
	_place.text = place[0]
	_date.text = place[1]
	var day := get_tree().current_scene.get_node_or_null("Calendar/Day") as Label3D
	if day:  # past_august_2001 turns its calendar to the 25th in the morning
		_date.text = "%s August 2001" % day.text
	_note.text = place[2]
	_note.visible = place[2] != ""
	_graphics.text = Graphics.label()
	visible = true
	_fade(1.0, 0.25)
	_resume.grab_focus()


func close() -> void:
	if not is_open or _leaving:
		return
	is_open = false
	get_tree().paused = false
	Input.mouse_mode = _mouse_before
	var focus := get_viewport().gui_get_focus_owner()
	if focus:
		focus.release_focus()
	_fade(0.0, 0.15).finished.connect(func() -> void: set_visible(is_open))


func _fade(to: float, seconds: float) -> Tween:
	if _tween:
		_tween.kill()
	_tween = create_tween().set_parallel().set_ignore_time_scale(true)  # the key moment slows time down
	_tween.tween_property(_blur.material, "shader_parameter/amount", to, seconds)
	_tween.tween_property(_card, "modulate:a", to, seconds)
	return _tween


func _on_graphics() -> void:
	Graphics.cycle()
	_graphics.text = Graphics.label()


func _on_exit() -> void:
	if _leaving:
		return
	_leaving = true
	_resume.disabled = true
	_graphics.disabled = true
	_exit.disabled = true
	_black.color.a = 0.0
	_black.visible = true
	var t := create_tween().set_ignore_time_scale(true)
	t.tween_property(_black, "color:a", 1.0, 0.7)
	await t.finished
	Engine.time_scale = 1.0
	get_tree().paused = false
	is_open = false
	Era.current = Era.Period.NOW  # the menu is the house in 2026, also when leaving from the past
	Transition.travel(MENU_SCENE)  # its own black is up straight away, and the game is freed under it
	visible = false
	_black.visible = false
	_resume.disabled = false
	_graphics.disabled = false
	_exit.disabled = false
	_leaving = false
