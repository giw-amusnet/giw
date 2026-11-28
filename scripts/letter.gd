extends CanvasLayer
## Papers read full screen (the letter from Bellwash and its deed). Each child of Pages is one page.
## The prompt to turn the page, or put the papers away after the last one, only shows after `read_time`,
## so the player doesn't skip past them by accident.

signal closed

## Seconds a page is shown before it can be turned or put away.
@export var read_time := 3.0

@onready var _dim: ColorRect = $Dim
@onready var _pages: Array[Node] = $Pages.get_children()
@onready var _prompt: Control = $Prompt
@onready var _rustle: AudioStreamPlayer = $Rustle

var is_open := false
var _page := -1
var _can_turn := false
var _tween: Tween


func _ready() -> void:
	visible = false
	_dim.modulate.a = 0.0
	_prompt.modulate.a = 0.0
	for p: Control in _pages:
		p.modulate.a = 0.0


func open() -> void:
	is_open = true
	visible = true
	create_tween().tween_property(_dim, "modulate:a", 1.0, 0.4)
	_show_page(0)


func _show_page(i: int) -> void:
	_can_turn = false
	create_tween().tween_property(_prompt, "modulate:a", 0.0, 0.15)
	if _page >= 0:
		_slide(_pages[_page], false)
	_page = i
	_slide(_pages[i], true)
	_rustle.play()
	await get_tree().create_timer(read_time, false).timeout
	if _page != i or not is_open:
		return
	_prompt.label = "Next" if i < _pages.size() - 1 else "Put away"
	create_tween().tween_property(_prompt, "modulate:a", 1.0, 0.4)
	_can_turn = true


## Brings a page up into view, or lifts it away.
func _slide(page: Control, show: bool) -> void:
	var t := create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	if show:
		page.position.y = 60.0
		t.tween_property(page, "position:y", 0.0, 0.5)
		t.tween_property(page, "modulate:a", 1.0, 0.4)
	else:
		t.tween_property(page, "position:y", -40.0, 0.35)
		t.tween_property(page, "modulate:a", 0.0, 0.3)


func _unhandled_input(event: InputEvent) -> void:
	if not is_open or not _can_turn or not event.is_action_pressed("interact"):
		return
	get_viewport().set_input_as_handled()
	if _page < _pages.size() - 1:
		_show_page(_page + 1)
	else:
		_close()


func _close() -> void:
	_can_turn = false
	is_open = false
	_rustle.play()
	_slide(_pages[_page], false)
	var t := create_tween().set_parallel()
	t.tween_property(_dim, "modulate:a", 0.0, 0.4)
	t.tween_property(_prompt, "modulate:a", 0.0, 0.2)
	await t.finished
	visible = false
	_page = -1
	closed.emit()
