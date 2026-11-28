class_name Gesture
extends Node
## Hands-on moments (stirring, icing, writing, cutting): while `active`, the mouse stops turning the view and moves
## Danny's hand over a work area instead, and holding E puts the hand to work. The scene reads what the hand did:
## `turns` for circles (a spoon), `travel` for scrubbing and strokes (icing, a pencil), `pull` and `peak` for a pull
## or a flick (scissors, an egg). Nothing here can fail; it only reports. The scene locks the player's walking and
## the Interactor while it is active, and shows its own prompt.

signal pressed
signal released

## Work-area widths the hand moves per mouse count.
@export var sensitivity := 0.0016

var active := false
## Where the hand is in the work area: (0, 0) far left, (1, 1) near right.
var hand := Vector2(0.5, 0.5)
## How much faster the hand crosses each axis. A page wider than it is deep sets y to width / depth, so the hand
## moves as far down the page as across it for the same mouse movement. start() puts it back to (1, 1).
var stretch := Vector2.ONE
## E (or the left mouse button) is down. It has to be pressed afresh after start(): the press that began the
## moment doesn't count.
var held := false
## E went down since the last frame.
var just_pressed := false
## Circles drawn while held, either way round; `angle` is the same, signed, in radians (a spoon follows it).
var turns := 0.0
var angle := 0.0
## How far the hand has travelled while held, in work-area widths.
var travel := 0.0
## How far the hand has moved since E went down, and the fastest it went (widths per second).
var pull := Vector2.ZERO
var peak := 0.0
## Fastest downward stroke during this press, in work-area widths per real second.
var peak_down := 0.0
var _down_speed := 0.0
## How fast the hand is moving now (widths per second, smoothed).
var speed := 0.0

var _moved := Vector2.ZERO  # since the last frame
var _dir := Vector2.ZERO
var _fresh := false  # E has been up since start()


func start(at := Vector2(0.5, 0.5)) -> void:
	hand = at
	stretch = Vector2.ONE
	reset()
	held = false
	just_pressed = false
	_fresh = false
	active = true


func stop() -> void:
	active = false
	if held:
		held = false
		released.emit()


## Forgets what the hand has done so far (between two steps of the same moment).
func reset() -> void:
	turns = 0.0
	angle = 0.0
	travel = 0.0
	pull = Vector2.ZERO
	peak = 0.0
	peak_down = 0.0
	_down_speed = 0.0
	_dir = Vector2.ZERO
	_moved = Vector2.ZERO


func _input(event: InputEvent) -> void:
	if active and event is InputEventMouseMotion:
		var d: Vector2 = event.screen_relative * sensitivity  # real mouse counts, whatever the window is stretched to
		hand = (hand + d * stretch).clamp(Vector2.ZERO, Vector2.ONE)
		_moved += d
		get_viewport().set_input_as_handled()  # the view stays still


func _process(delta: float) -> void:
	if not active:
		return
	var down := Input.is_action_pressed(&"interact") or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
	_fresh = _fresh or not down
	down = down and _fresh
	just_pressed = down and not held
	if down and not held:
		held = true
		pull = Vector2.ZERO
		peak = 0.0
		peak_down = 0.0
		_down_speed = 0.0
		_dir = Vector2.ZERO
		pressed.emit()
	elif held and not down:
		held = false
		released.emit()
	delta /= maxf(Engine.time_scale, 0.01)  # a hand's speed is in real seconds
	speed = lerpf(speed, _moved.length() / maxf(delta, 0.001), 1.0 - exp(-14.0 * delta))
	if held:
		_down_speed = lerpf(_down_speed, maxf(_moved.y, 0.0) / maxf(delta, 0.001), 1.0 - exp(-14.0 * delta))
		peak_down = maxf(peak_down, _down_speed)
		pull += _moved
		travel += _moved.length()
		peak = maxf(peak, speed)
		if _moved.length() > 0.003:
			var dir := _moved.normalized()
			if _dir != Vector2.ZERO:
				var turned := _dir.angle_to(dir)
				if absf(turned) < 2.0:  # a reversal is scrubbing, not a circle
					angle += turned
			_dir = dir
		turns = absf(angle) / TAU
	_moved = Vector2.ZERO
