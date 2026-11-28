extends CanvasLayer
## Everything drawn over the game: centre dot, interact prompt, subtitles, the focus effect and fades.

@onready var _dot: Control = $Dot
@onready var _prompt: Control = $Prompt
@onready var _subtitle: Label = $Subtitle
@onready var _focus: ColorRect = $Focus
@onready var _fade: ColorRect = $Fade
@onready var _timer: Label = $Timer

var _interactor: Interactor
var _prompt_tween: Tween
var _subtitle_tween: Tween
var _fade_tween: Tween
var _say_id := 0


func _ready() -> void:
	_prompt.modulate.a = 0.0
	_subtitle.modulate.a = 0.0
	_timer.visible = false
	set_focus(0.0)


## Follow what the player's Interactor is looking at.
func watch(interactor: Interactor) -> void:
	_interactor = interactor
	interactor.target_changed.connect(_on_target_changed)


func _process(_delta: float) -> void:
	if _interactor and is_instance_valid(_interactor.target):
		_prompt.progress = _interactor.target.progress


func _on_target_changed(target: Interactable) -> void:
	if target:
		_prompt.hold = target.mode == Interactable.Mode.HOLD
		_prompt.progress = target.progress
	_tween_prompt(1.0 if target else 0.0)


func _tween_prompt(alpha: float) -> void:
	if _prompt_tween:
		_prompt_tween.kill()
	_prompt_tween = create_tween()
	_prompt_tween.tween_property(_prompt, "modulate:a", alpha, 0.2)


## Hides the dot, the prompt and any subtitle (during a cutscene).
func set_cutscene(on: bool) -> void:
	_dot.visible = not on
	if on:
		_tween_prompt(0.0)
		_say_id += 1
		_tween_subtitle(0.0, 0.3)


## Shows the lines one after the other at the bottom of the screen. A new call replaces what's showing.
func say(lines: PackedStringArray, seconds_per_line := 2.8) -> void:
	_say_id += 1
	var id := _say_id
	for line in lines:
		_subtitle.text = line
		_tween_subtitle(1.0, 0.35)
		await get_tree().create_timer(seconds_per_line).timeout
		if id != _say_id:
			return
		_tween_subtitle(0.0, 0.5)
		await _subtitle_tween.finished
		if id != _say_id:
			return


func _tween_subtitle(alpha: float, seconds: float) -> void:
	if _subtitle_tween:
		_subtitle_tween.kill()
	_subtitle_tween = create_tween()
	_subtitle_tween.tween_property(_subtitle, "modulate:a", alpha, seconds)


## Strength of the focus effect (sepia, dark blurred edges), 0..1.
func set_focus(amount: float) -> void:
	_focus.visible = amount > 0.001
	(_focus.material as ShaderMaterial).set_shader_parameter("amount", amount)


func fade_from_black(seconds: float) -> void:
	_kill_fade()
	_fade.color.a = 1.0
	_fade_tween = create_tween()
	_fade_tween.tween_property(_fade, "color:a", 0.0, seconds).set_ease(Tween.EASE_IN)


func fade_to_black(seconds: float) -> void:
	_kill_fade()
	_fade_tween = create_tween()
	_fade_tween.tween_property(_fade, "color:a", 1.0, seconds)


## Seconds left, as a small number at the top of the screen.
func show_timer(seconds: float) -> void:
	_timer.visible = true
	_timer.text = str(ceili(seconds))


func hide_timer() -> void:
	_timer.visible = false


## Shows the key prompt without anything being looked at (a timed press in a cutscene).
func show_prompt(on: bool) -> void:
	_prompt.hold = false
	_tween_prompt(1.0 if on else 0.0)


## Cut straight to black.
func black() -> void:
	_kill_fade()
	_fade.color.a = 1.0


func _kill_fade() -> void:
	if _fade_tween:
		_fade_tween.kill()
