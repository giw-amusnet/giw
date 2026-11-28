extends CanvasLayer
## Everything drawn over the game: centre dot, interact prompt, subtitles, captions, cinematic bars,
## the focus effect and fades. In group "hud".

## Height of each cinematic bar (top and bottom), in pixels of the 1920x1080 base size.
const BAR_HEIGHT := 118.0
## The guide girl's subtitles: a cold pale blue over the usual warm white.
const GHOST_TINT := Color(0.78, 0.88, 1.0)

@onready var _dot: Control = $Dot
@onready var _prompt: Control = $Prompt
@onready var _subtitle: Label = $Subtitle
@onready var _caption: Label = $Caption
@onready var _bar_top: ColorRect = $BarTop
@onready var _bar_bottom: ColorRect = $BarBottom
@onready var _focus: ColorRect = $Focus
@onready var _fade: ColorRect = $Fade
@onready var _timer: Label = $Timer
@onready var _objective: RichTextLabel = $Objective

var _interactor: Interactor
var _prompt_tween: Tween
var _subtitle_tween: Tween
var _caption_tween: Tween
var _bar_tween: Tween
var _fade_tween: Tween
var _say_id := 0
var _thought_voice := AudioStreamPlayer.new()


func _ready() -> void:
	add_child(_thought_voice)
	_prompt.modulate.a = 0.0
	_subtitle.modulate.a = 0.0
	_timer.visible = false
	_objective.visible = false
	_caption.modulate.a = 0.0
	set_letterbox(false, 0.0)
	set_focus(0.0)


## Follow what the player's Interactor is looking at.
func watch(interactor: Interactor) -> void:
	_interactor = interactor
	interactor.target_changed.connect(_on_target_changed)


func _process(_delta: float) -> void:
	if _interactor and is_instance_valid(_interactor.target):
		var t := _interactor.target
		_prompt.progress = t.progress
		_prompt.hold = t.mode == Interactable.Mode.HOLD  # an Interactable can change mode while looked at
		_prompt.label = t.prompt


func _on_target_changed(target: Interactable) -> void:
	if target:
		_prompt.hold = target.mode == Interactable.Mode.HOLD
		_prompt.progress = target.progress
		_prompt.label = target.prompt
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
		_thought_voice.stop()
		_tween_subtitle(0.0, 0.3)


## Black bars at the top and bottom of the screen, for cutscenes. Slides them in or out.
func set_letterbox(on: bool, seconds := 0.8) -> void:
	var h := BAR_HEIGHT if on else 0.0
	if _bar_tween:
		_bar_tween.kill()
	if seconds <= 0.0:
		_bar_top.offset_bottom = h
		_bar_bottom.offset_top = -h
		return
	_bar_tween = create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_bar_tween.tween_property(_bar_top, "offset_bottom", h, seconds)
	_bar_tween.tween_property(_bar_bottom, "offset_top", -h, seconds)


## Shows the lines one after the other at the bottom of the screen. A new call replaces what's showing.
## `ghost`: the guide girl's words, paler, each leaving a fading echo of itself.
## `thought_clip` can supply a recording for each subtitle in a sequence of thoughts.
func say(lines: PackedStringArray, seconds_per_line := 2.8, ghost := false, thought_clip := Callable()) -> void:
	_say_id += 1
	var id := _say_id
	_thought_voice.stop()
	_subtitle.self_modulate = GHOST_TINT if ghost else Color.WHITE
	for line in lines:
		_subtitle.text = line
		_tween_subtitle(1.0, 0.35)
		var duration := seconds_per_line + line.length() * 0.02
		if thought_clip.is_valid() and not line.is_empty():
			var take: Dictionary = thought_clip.call(line)
			if not take.is_empty():
				var clip: AudioStream = take.clip
				_thought_voice.stream = clip
				_thought_voice.volume_db = take.gain_db
				_thought_voice.bus = take.bus
				_thought_voice.play()
				duration = maxf(duration, clip.get_length() + 0.3)
		if ghost:
			_echo(line, 0.35, 0.4)
			_echo(line, 0.75, 0.22)
		await get_tree().create_timer(duration, false).timeout
		if id != _say_id:
			return
		_tween_subtitle(0.0, 0.5)
		# Another subtitle can kill the tween. Keep the wait cancellable in that case too.
		await get_tree().create_timer(0.5, false).timeout
		if id != _say_id:
			return


## A copy of a subtitle that swells and fades after `delay`, like the words coming back off the walls.
func _echo(text: String, delay: float, alpha: float) -> void:
	var e := _subtitle.duplicate() as Label
	e.text = text
	e.modulate.a = 0.0
	add_child(e)
	move_child(e, _subtitle.get_index())  # behind the line itself
	e.pivot_offset = _subtitle.size * 0.5
	var t := create_tween()
	t.tween_interval(delay)
	t.tween_property(e, "modulate:a", alpha, 0.15)
	t.tween_property(e, "scale", Vector2(1.09, 1.09), 1.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	t.parallel().tween_property(e, "modulate:a", 0.0, 1.5)
	t.tween_callback(e.queue_free)


func _tween_subtitle(alpha: float, seconds: float) -> void:
	if _subtitle_tween:
		_subtitle_tween.kill()
	_subtitle_tween = create_tween()
	_subtitle_tween.tween_property(_subtitle, "modulate:a", alpha, seconds)


## A place/date title low on the screen (in the bottom bar when it's showing), e.g. "Bellwash".
func caption(text: String, seconds := 4.0) -> void:
	_caption.text = text
	if _caption_tween:
		_caption_tween.kill()
	_caption_tween = create_tween()
	_caption_tween.tween_property(_caption, "modulate:a", 1.0, 1.5)
	_caption_tween.tween_interval(seconds)
	_caption_tween.tween_property(_caption, "modulate:a", 0.0, 1.5)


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


## The colour fades go to and come from (black unless changed; white for the portrait's daylight).
func set_fade_colour(c: Color) -> void:
	_fade.color = Color(c, _fade.color.a)


## Seconds left, as a small number at the top of the screen.
func show_timer(seconds: float) -> void:
	_timer.visible = true
	var left := ceili(seconds)
	_timer.text = "%d:%02d" % [left / 60, left % 60]


func hide_timer() -> void:
	_timer.visible = false


## Shows the key prompt without anything being looked at (a timed press in a cutscene, something near
## enough to take). `label` goes under the key.
func show_prompt(on: bool, label := "") -> void:
	_prompt.hold = false
	_prompt.progress = 0.0
	_prompt.bar = -1.0
	if on:
		_prompt.label = label
	_tween_prompt(1.0 if on else 0.0)


## The bar under the prompt for a quick press: how much of the time is left, 0..1. Below 0 hides it.
func set_prompt_bar(left: float) -> void:
	_prompt.bar = left


## A short list in the top-left corner: a title, then one line per entry; entries in `done` are struck through.
## An empty title hides it.
func set_objective(title: String, entries: PackedStringArray = [], done: PackedStringArray = []) -> void:
	_objective.visible = title != ""
	var t := "[b]%s[/b]" % title
	for e in entries:
		t += ("\n[color=#8d877c][s]%s[/s][/color]" % e) if e in done else ("\n%s" % e)
	_objective.text = t


## Cut straight to black.
func black() -> void:
	_kill_fade()
	_fade.color.a = 1.0


func _kill_fade() -> void:
	if _fade_tween:
		_fade_tween.kill()
