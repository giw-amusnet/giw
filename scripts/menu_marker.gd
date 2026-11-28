extends ColorRect
## The short line beside the menu item in focus (main menu and pause menu). Hovering an item focuses it,
## so the mouse and the keyboard (arrows, Enter) move the same marker.

## The container whose Button children it marks.
@export var buttons: Container

var _tween: Tween


func _ready() -> void:
	modulate.a = 0.0
	for b in buttons.get_children():
		if b is Button:
			b.mouse_entered.connect(b.grab_focus)
			b.focus_entered.connect(_mark.bind(b))
			b.focus_exited.connect(_unmark)


func _mark(b: Button) -> void:
	if not is_inside_tree():
		return
	await get_tree().process_frame  # the container has laid its buttons out by then
	if not is_inside_tree():
		return
	var y := b.global_position.y + b.size.y * 0.5
	if _tween:
		_tween.kill()
	if modulate.a < 0.5:
		global_position.y = y
	_tween = create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT).set_ignore_time_scale(true)
	_tween.tween_property(self, "global_position:y", y, 0.18)
	_tween.tween_property(self, "modulate:a", 1.0, 0.18)


func _unmark() -> void:
	if not is_inside_tree():
		return  # the menu is going away
	await get_tree().process_frame
	if is_inside_tree() and get_viewport().gui_get_focus_owner() == null:
		if _tween:
			_tween.kill()
		_tween = create_tween().set_ignore_time_scale(true)
		_tween.tween_property(self, "modulate:a", 0.0, 0.15)
