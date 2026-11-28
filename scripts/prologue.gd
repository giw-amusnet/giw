extends Node
## Brinport, 24 November 2026: the opening in Daniel's apartment (scenes/apartment.tscn).
## A short cutscene with black bars: Daniel sits at the kitchen table, someone comes up the stairs outside
## and pushes an envelope under the front door, he turns round and gets up, and the player takes over.
## Picking the envelope up opens the estate office's letter about Grandpa's house and its deed (scenes/letter.tscn); his keys are in the envelope
## too. Before that the front door only opens onto an empty landing; once the letter is read it becomes
## "Hold E: Go to Bellwash". Without
## the car keys from the table Daniel stops ("I'm forgetting something..."); with them it fades out and
## travels to the house (scenes/main.tscn) with the drive heard over black (Transition).

## Out of the flat: the street, where he drives off (brinport_street.gd), then Bellwash.
const NEXT_SCENE := "res://scenes/brinport_street.tscn"
const START_LINES: PackedStringArray = ["Post? Nobody writes to me."]
const LANDING_LINES: PackedStringArray = ["No one's there."]
const AFTER_LETTER_LINES: PackedStringArray = [
	"The big one for the front. I still remember that.",
	"Bellwash... I should probably drive out there.",
	"Though I could take a last look around first.",
]
const NO_KEYS_LINES: PackedStringArray = ["I'm forgetting something..."]
const NO_KEYS_AGAIN_LINES: PackedStringArray = ["The car keys. I left them on the table."]

## The envelope that slides in (starts under the door). Its Interactable child picks it up.
@export var envelope: Node3D
## Where the envelope comes to rest, against the work shoe.
@export var envelope_rest: Node3D
## The front door (door.gd). This script opens and shuts it; its own Interactable is switched off.
@export var front_door: Node3D
## What the player uses on the front door.
@export var door_use: Interactable
## The car keys on the table (needed to leave). Its "Pick" Interactable picks them up, "Jingle" plays.
@export var car_keys: Node3D
## The chair Daniel sits on at the start.
@export var chair: Node3D
@export var sit_eye_height := 1.12
## When he turns round in the chair he leans this far (world space) to look past the chair back.
@export var lean := Vector3(0.42, 0.0, 0.1)
@export var lean_eye_height := 1.2
## Seconds to hold E on the door to leave.
@export var leave_hold_time := 1.6
## Start with control and the envelope already on the floor (for trying things in the editor).
@export var skip_cutscene := false

@onready var _player: CharacterBody3D = $"../Player"
@onready var _camera: Camera3D = $"../Player/Camera3D"
@onready var _interactor: Interactor = $"../Player/Camera3D/Interactor"
@onready var _hud: CanvasLayer = $"../HUD"
@onready var _stage: VoicedStage = $"../Stage"
@onready var _letter: CanvasLayer = $"../Letter"
@onready var _landing: AudioStreamPlayer3D = $LandingSteps
@onready var _chair_scrape: AudioStreamPlayer3D = $ChairScrape
@onready var _house_key: AudioStreamPlayer = $HouseKey

var _pickup: Interactable
var _slide: AudioStreamPlayer3D
var _read := false
var _has_keys := false
var _tried_without_keys := 0


func _ready() -> void:
	Era.current = Era.Period.NOW
	_pickup = envelope.get_node("Interactable")
	_slide = envelope.get_node("Slide")
	_pickup.enabled = false
	_pickup.interacted.connect(_on_pickup)
	door_use.interacted.connect(_on_door)
	front_door.get_node("LeafBody/Interactable").enabled = false
	car_keys.get_node("Pick").interacted.connect(_on_keys)
	_letter.closed.connect(_on_letter_closed)
	_hud.watch(_interactor)
	if skip_cutscene:
		envelope.global_transform = envelope_rest.global_transform
		_pickup.enabled = true
		_hud.fade_from_black(1.0)
	else:
		_opening()


## Turn the player's view to look at `target` from `eye`: (yaw for the body, pitch for the camera).
static func look_angles(eye: Vector3, target: Vector3) -> Vector2:
	var d := target - eye
	return Vector2(atan2(-d.x, -d.z), atan2(d.y, Vector2(d.x, d.z).length()))


func _opening() -> void:
	_lock(true)
	_hud.set_letterbox(true, 0.0)
	var stand_at := _player.global_position  # where the Player sits in the scene is where Daniel gets up to
	var stand_eye := _camera.position.y
	var base_fov := _camera.fov
	_player.global_position = Vector3(chair.global_position.x, stand_at.y, chair.global_position.z)
	_player.rotation.y = 0.0  # facing the window, the cup in front of him
	_camera.position.y = sit_eye_height
	_camera.rotation.x = deg_to_rad(-16.0)
	_hud.fade_from_black(3.5)

	await _wait(1.5)
	_hud.caption("24 November 2026  ·  Brinport", 3.5)
	await _wait(5.5)
	_landing.play()  # someone comes up the stairs outside
	await _wait(0.4)
	var lean_to := _player.global_position + lean
	var look := look_angles(lean_to + Vector3(0, lean_eye_height, 0), envelope_rest.global_position)
	var turn := create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	turn.tween_property(_player, "rotation:y", look.x, 1.9)
	turn.tween_property(_player, "global_position", lean_to, 1.9)
	turn.tween_property(_camera, "position:y", lean_eye_height, 1.9)
	turn.tween_property(_camera, "rotation:x", look.y, 1.9)
	turn.tween_property(_camera, "fov", 46.0, 2.4)
	await turn.finished
	await _wait(0.1)
	_slide_envelope()
	await _wait(2.6)  # watch it stop; the steps go back down the stairs

	_chair_scrape.play()
	var stand := create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	stand.tween_property(_camera, "position:y", stand_eye, 1.1)
	stand.tween_property(_player, "global_position", stand_at, 1.1)
	stand.tween_property(_camera, "fov", base_fov, 1.4)
	stand.tween_property(_camera, "rotation:x", deg_to_rad(-12.0), 1.1)
	await stand.finished
	_hud.set_letterbox(false, 0.9)
	await _wait(0.6)
	_lock(false)
	_pickup.enabled = true
	await _wait(0.5)
	_stage.thoughts(START_LINES)


func _slide_envelope() -> void:
	var from := envelope.global_transform
	var to := envelope_rest.global_transform
	_slide.play()
	create_tween().tween_method(func(k: float) -> void: envelope.global_transform = from.interpolate_with(to, k),
		0.0, 1.0, 0.95).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)


func _on_pickup() -> void:
	_pickup.enabled = false
	envelope.visible = false
	_lock(true)
	_letter.open()


func _on_letter_closed() -> void:
	_read = true
	_lock(false)
	door_use.mode = Interactable.Mode.HOLD
	door_use.hold_time = leave_hold_time
	door_use.prompt = "Go to Bellwash"
	door_use.enabled = true
	await _wait(0.5)
	_house_key.play()  # the house key slides out of the envelope
	_stage.thoughts(AFTER_LETTER_LINES)


func _on_keys() -> void:
	_has_keys = true
	car_keys.get_node("Pick").enabled = false
	car_keys.get_node("Jingle").play()
	await _wait(0.3)
	car_keys.visible = false  # in his pocket; the sound plays on


## The front door: before the letter, a look out onto the empty landing; after it, the way to Bellwash
## (once Daniel has his car keys).
func _on_door() -> void:
	if _read:
		if _has_keys:
			_leave()
		else:
			_stage.thoughts(NO_KEYS_AGAIN_LINES if _tried_without_keys > 0 else NO_KEYS_LINES)
			_tried_without_keys += 1
			door_use.progress = 0.0
			door_use.enabled = true  # a completed hold switches itself off
		return
	door_use.enabled = false
	front_door.interact()  # opens a little (open_degrees on the door); it creaks and shuts with its own sounds
	await _wait(1.0)
	_stage.thoughts(LANDING_LINES)
	await _wait(1.8)
	front_door.interact()  # pull it shut again
	await _wait(1.1)
	if not _read:
		door_use.enabled = true


func _leave() -> void:

	_lock(true)
	front_door.interact()
	_hud.fade_to_black(1.3)
	for n in get_tree().get_nodes_in_group(&"ambience"):
		if n is AudioStreamPlayer3D or n is AudioStreamPlayer:
			create_tween().tween_property(n, "volume_db", -60.0, 1.3)
	await _wait(1.5)
	Transition.travel(NEXT_SCENE)


func _lock(on: bool) -> void:
	_player.input_locked = on
	_interactor.locked = on
	_hud.set_cutscene(on)


func _wait(seconds: float) -> Signal:
	return get_tree().create_timer(seconds, false).timeout
