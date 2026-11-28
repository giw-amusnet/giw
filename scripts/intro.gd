extends Node
## Bellwash, late autumn 2026: Daniel comes to the house his grandfather Arthur left him (Story_Script.md, S01 "The Key"
## and S02 "Five People"). The front door is locked: E unlocks it with the key from the estate letter, E again opens it.
## A step inside he puts the letter down ("I should have come sooner."), and small footsteps come in behind him: a
## little blonde girl with a cosmos at her side passes him, looks back from the living-room doorway ("This way.") and
## goes in. She shows him the family portrait over the mantel ("There."), and while he looks at it she slips out.
## Looking at the photograph (E): Mom always said he moved just before the shutter, and his hand is a blur. Then
## holding E wipes the dust from Grandma's face; regret takes over and the portrait pulls him into his childhood
## (past_may_2001.tscn), into daylight. Things to look at around the house give him a thought (Search).
## Completing the May visit leads to present_garden.tscn.

const PAST_SCENE := "res://scenes/past_may_2001.tscn"
const ARRIVAL := preload("res://scripts/arrival.gd")
const SOONER := "\"I should have come sooner.\""
const ASK := "\"Hello? Are you here with someone?\""
const THIS_WAY := "Girl: This way."
const THERE := "Girl: There."
const KNOW := "\"Do you know these people?\""
const SHUTTER := "Mom always said I moved just before the shutter."
const RIGHT := "She was right."
const HINT: PackedStringArray = ["I can barely see Grandma through the dust."]
## Shown one after the other while E is held on the portrait, at these points of the wipe.
const REGRET := [
	[0.04, "Grandma. I was sixteen at her funeral."],
	[0.36, "Mom and Dad. Two years this month."],
	[0.68, "And Grandpa, on his own in here all that time."],
]
## Seconds without wiping before the hint.
const HINT_AFTER := 45.0

signal _regret_finished

## How fast the girl walks in past him, in m/s.
@export var girl_speed := 1.5
## Field of view looking at the photograph, and closer, at Danny's hand.
@export var look_fov := 30.0
@export var hand_fov := 9.0
## Field of view when the pull into the portrait is complete.
@export var focus_fov := 32.0
## Seconds the camera takes to pull into the portrait.
@export var pull_time := 1.6
@export var fade_in_time := 3.0

@onready var _player: CharacterBody3D = $"../Player"
@onready var _camera: Camera3D = $"../Player/Camera3D"
@onready var _interactor: Interactor = $"../Player/Camera3D/Interactor"
@onready var _hud: CanvasLayer = $"../HUD"
@onready var _stage: Stage = $"../Stage"
@onready var _girl: Node3D = $"../Girl"
var _front: Node3D
var _door: Interactable
var _portrait: FamilyPortrait
@onready var _letter: Node3D = $"../Search/HallTable/Letter"
@onready var _where: Thought = $"../Search/Doorway"
@onready var _tick: AudioStreamPlayer = $Tick
@onready var _swell: AudioStreamPlayer = $Swell
@onready var _unlock: AudioStreamPlayer3D = $Unlock
@onready var _garden: AudioStreamPlayer = $Garden
@onready var _paper: AudioStreamPlayer3D = $Paper

enum Beat { OUTSIDE, INSIDE, FOLLOW, SHOWN, LOOKED, PULLED }
var beat := Beat.OUTSIDE
var _base_fov: float
var _regret_shown := 0
var _regret_queue := PackedStringArray()
var _speaking_regret := false
var _idle := 0.0
var _hinted := false


func _ready() -> void:
	# The stage root builds the house, its front door, and the portrait in _ready.
	await get_parent().ready
	_front = $"../House/Doors/FrontDoor"
	_door = get_tree().get_first_node_in_group(&"intro_door")
	_portrait = get_tree().get_first_node_in_group(&"family_portrait")
	_girl.visible = false
	_letter.visible = false
	_where.enabled = false
	_base_fov = _camera.fov
	_setup_front_door()
	_portrait.set_dust(1.0)
	_portrait.use.enabled = false
	_portrait.use.progress_changed.connect(_on_touch_progress)
	_portrait.use.interacted.connect(_on_portrait)
	_hud.fade_from_black(fade_in_time)
	if Story.arriving:
		_arrive.call_deferred()  # once the scene has finished starting up
	await _stage.wait(1.2)
	_hud.caption("Bellwash", 3.0)


## Straight after the drive from Brinport: the car pulls up, the screen goes dark, and he is at the gate (arrival.gd).
func _arrive() -> void:
	Story.arriving = false
	_lock(true)
	var arrival := ARRIVAL.new()
	add_child(arrival)
	await arrival.play(_player, _stage, $"../House/Exterior/Now/Car", _hud)
	_lock(false)


func _process(delta: float) -> void:
	match beat:
		Beat.OUTSIDE:
			if _player.global_position.z < 5.2 and absf(_player.global_position.x) < 1.4:
				_inside()
		Beat.FOLLOW:
			if _portrait.near(_player.global_position):
				_show_portrait()
		Beat.LOOKED:
			_idle = 0.0 if _portrait.use.progress > 0.0 else _idle + delta
			if _idle > HINT_AFTER and not _hinted:
				_hinted = true
				_stage.thoughts(HINT)


func _unhandled_input(event: InputEvent) -> void:
	# debug builds: F9 jumps straight into the past
	if OS.is_debug_build() and event is InputEventKey and event.pressed and event.keycode == KEY_F9 and not Story.grandma_saved:
		Era.current = Era.Period.THEN
		get_tree().change_scene_to_file(PAST_SCENE)


## The front door is worked from the doorway (the "intro_door" Interactable): Unlock (with the key from the
## envelope), then Open / Close. door.gd's own hook-up is taken off so a press does only what this says.
func _setup_front_door() -> void:
	if _door.interacted.is_connected(_front.interact):
		_door.interacted.disconnect(_front.interact)
	_door.interacted.connect(_on_front_door)
	_front.locked = not Story.door_unlocked
	_door.prompt = "Open" if Story.door_unlocked else "Unlock"


func _on_front_door() -> void:
	if _front.locked:
		_unlock.play()
		_front.locked = false
		Story.door_unlocked = true
		_door.prompt = "Open"
		return
	_front.interact()
	if not _girl.visible and beat < Beat.INSIDE:
		_girl_waits()  # out of sight from the porch
	await _stage.wait(0.05)
	_door.prompt = "Close" if _door.prompt == "Open" else "Open"


## She is already in the house when he opens the door: in the living room, by the fireplace, looking up at the
## photograph, out of sight from the porch, empty-handed.
func _girl_waits() -> void:
	_stage.stand(_girl, &"GirlCabinet")
	_stage.face(_girl, _portrait.global_position, 0.01)
	_girl.visible = true


## A step inside: he puts the letter down. His eyes go through the living-room doorway: a little girl is standing
## by the fireplace. She turns and looks at him, says where to go, and looks back up at the photograph.
func _inside() -> void:
	beat = Beat.INSIDE
	_lock(true)
	_letter.visible = true
	_paper.play()
	await _stage.line(SOONER)
	if not _girl.visible:
		_girl_waits()
	await _stage.wait(0.6)
	_player.frame_subject(_girl, 0.8)  # his view drifts to her
	await _stage.wait(1.6)
	await _stage.face(_girl, _camera.global_position, 0.8).finished
	await _stage.line(ASK)
	await _stage.ghost_line(THIS_WAY)
	_player.clear_focus()
	_stage.face(_girl, _portrait.global_position, 0.8)
	beat = Beat.FOLLOW
	_lock(false)


## He comes into the room after her: she points up at the photograph.
func _show_portrait() -> void:
	beat = Beat.SHOWN
	_player.frame_subject(_girl, 0.8)
	await _stage.wait(0.6)
	_stage.face(_girl, _portrait.global_position, 0.4)
	var point := _stage.reach(_girl, "Right", $"../Marks/GirlPoint", $"../Marks/GirlPointElbow", 0.5)
	await _stage.ghost_line(THERE)
	await _stage.line(KNOW)
	_stage.release(point, 0.6)
	_player.clear_focus()
	_portrait.use.mode = Interactable.Mode.PRESS
	_portrait.use.prompt = "Look at the photograph"
	_portrait.use.one_shot = false
	_portrait.use.enabled = true


func _on_portrait() -> void:
	if _portrait.use.mode == Interactable.Mode.PRESS:
		if beat == Beat.SHOWN:
			_examine()
		return
	_pull()


## A close look at the five of them, then at his own blurred hand. Meanwhile, behind him, she slips out.
func _examine() -> void:
	beat = Beat.LOOKED
	_portrait.use.enabled = false
	_lock(true)
	_hud.set_cutscene(true)
	_girl_leaves()
	await _look_at(_portrait.point_at(Vector2(0.5, 0.45)), look_fov, 1.4)
	await _stage.line(SHUTTER)
	await _look_at(_portrait.point_at(FamilyPortrait.HAND_UV), hand_fov, 1.8)
	await _stage.wait(0.6)
	await _stage.line(RIGHT)
	await _look_at(_portrait.point_at(FamilyPortrait.FACE_UV), _base_fov, 1.4)
	_hud.set_cutscene(false)
	_lock(false)
	_where.enabled = true
	_portrait.use.mode = Interactable.Mode.HOLD
	_portrait.use.prompt = "Wipe the dust from her face"
	_portrait.use.hold_time = 5.0
	_portrait.use.one_shot = true
	_portrait.use.enabled = true


func _girl_leaves() -> void:
	await _stage.wait(0.8)
	await _stage.walk(_girl, [&"GirlInside", &"LivingDoor", &"HallTurn", &"GirlGone"], girl_speed)
	_girl.visible = false


func _look_at(point: Vector3, fov: float, seconds: float) -> void:
	var look := _look_angles(_camera.global_position, point)
	var t := create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t.tween_method(func(a: float) -> void: _player.rotation.y = a, _player.rotation.y,
		_player.rotation.y + angle_difference(_player.rotation.y, look.x), seconds)
	t.tween_property(_camera, "rotation:x", look.y, seconds)
	t.tween_property(_camera, "fov", fov, seconds)
	await t.finished


func _on_touch_progress(progress: float) -> void:
	if _portrait.use.mode != Interactable.Mode.HOLD:
		return
	var k := smoothstep(0.0, 1.0, progress)
	_camera.fov = lerpf(_base_fov, focus_fov, k)
	_hud.set_focus(k)
	_portrait.set_wiped(maxf(_portrait.wiped(), progress))  # what's wiped stays wiped
	if progress > 0.0:
		if not _tick.playing:
			_tick.play()
		_tick.volume_db = linear_to_db(lerpf(0.08, 1.0, progress))
		while _regret_shown < REGRET.size() and progress >= REGRET[_regret_shown][0]:
			_regret_queue.append(REGRET[_regret_shown][1])
			_regret_shown += 1
		if not _speaking_regret and not _regret_queue.is_empty():
			_speak_regret()
	else:
		_tick.stop()
		_regret_shown = 0  # let go: the next try starts over
		_regret_queue.clear()


func _speak_regret() -> void:
	_speaking_regret = true
	while not _regret_queue.is_empty():
		var line := _regret_queue[0]
		_regret_queue.remove_at(0)
		await _stage.thoughts([line], 0.8)
	_speaking_regret = false
	_regret_finished.emit()


## His fingertips on the glass: a watering can set down on stone somewhere, and the room fills with daylight.
func _pull() -> void:
	beat = Beat.PULLED
	_lock(true)
	if _speaking_regret:
		await _regret_finished
	_hud.set_cutscene(true)
	_swell.play()
	_garden.play()
	var from := _camera.global_transform
	var to := _portrait.focus_point.global_transform
	var pull := create_tween()
	pull.tween_method(func(k: float) -> void: _camera.global_transform = from.interpolate_with(to, k),
		0.0, 1.0, pull_time).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	_hud.set_fade_colour(Color(1.0, 0.97, 0.9))
	_hud.fade_to_black(pull_time + 0.4)
	await _stage.wait(pull_time + 0.5)
	_tick.stop()
	_swell.stop()
	for n in get_tree().get_nodes_in_group(&"ambience"):
		if n.has_method("stop"):
			n.stop()
	await _stage.wait(0.3)
	Story.visited_past = true
	Era.current = Era.Period.THEN
	get_tree().change_scene_to_file(PAST_SCENE)


func _lock(on: bool) -> void:
	_player.input_locked = on
	_interactor.locked = on


## (yaw for the body, pitch for the camera) to look at `target` from `eye`.
static func _look_angles(eye: Vector3, target: Vector3) -> Vector2:
	var d := target - eye
	return Vector2(atan2(-d.x, -d.z), atan2(d.y, Vector2(d.x, d.z).length()))
