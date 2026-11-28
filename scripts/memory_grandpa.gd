extends "res://scripts/house_map.gd"
## Saturday 9 June 2001: the second visit (Story_Script.md, S07 "The Wooden Bird" and S08 "Someone to Hold the Other
## End"). Danny again, in third person as on 12 May (past_may_2001.gd). Grandma has kept planting: more pots by the
## front door. Grandpa sits idle on his stool in the shed. Danny takes the broken wooden bird from the bench's bottom
## shelf, shows it to him and asks to be shown how to mend it, puts it on the bench and holds the wing steady (hold E,
## two seconds) while Grandpa glues it. Henry calls from the fence about a wobbly chair; after a short fade it is in
## the shed, Grandpa has Henry hold one end while Danny passes the red-handled clamp, and asks him round tomorrow with
## his granddaughter Audrey. After that the portrait takes him back to the present, changed again
## (present_honey.tscn); before it, it only gives a line. Load it with Era.current already at THEN (to_grandpa.gd does).
## Henry is only a voice: the script allows it, and there is no model for him.
## Lines: "Grandpa: ..." and "Henry: ..." are spoken, Danny's own words are in quotes, the rest is Daniel's inner
## voice; "" is a beat of silence. The Stage is a VoicedStage, so each line plays its clip.

const PLANTING := "She kept planting."
const GREETING := ["\"Grandpa?\"", "Grandpa: In here, Danny. Mind the box by your feet."]
const CALENDAR := "Only a few weeks after the flowers."
const TAKE_BIRD := "He made this for me. I remember the broken wing."
const SHOW_BIRD := [
	"\"Did you make this?\"",
	"Grandpa: Every crooked inch.",
	"\"Can you fix it?\"",
	"Grandpa: I suppose I could.",
	"\"Could you show me?\"",
	"",
	"Grandpa: You want to mend it?",
	"\"Yes.\"",
	"Grandpa: All right. Bring it here. Assistants do the sweeping, though.",
	"\"Even if it's your mess?\"",
	"Grandpa: Especially then.",
]
const HOLD_IT := "Grandpa: Line these edges up. That's it. Hold it there."
const LET_GO := "Grandpa: Good. Let go slowly."
const MENDED := [
	"\"We fixed it.\"",
	"Grandpa: We did. Leave it flat while the glue sets.",
	"I remember this bench. I don't remember standing beside him.",
	"Henry: Arthur? Have you got a minute?",
	"Grandpa: Depends what you've broken.",
	"Henry: A chair. I thought I'd start small.",
]
const CHAIR := [
	"Henry: Heard you working. Thought you might have a look at this.",
	"Henry: It wobbles whenever anyone sits down.",
	"Grandpa: And you've tried sitting somewhere else?",
	"Henry: Very helpful. Shall I take it home?",
	"Grandpa: No, bring it through. Let's have a look.",
	"Grandpa: Stay a moment, Henry. Hold this end for me.",
	"Henry: Here?",
	"Grandpa: A little higher. There. Danny, pass us that clamp.",
]
const CLAMPED := [
	"Grandpa: Thank you. Keep holding it, Henry.",
	"Henry: I haven't moved.",
	"Grandpa: Good. You've a talent for it.",
	"Grandpa: That'll do. We'll leave it overnight.",
	"Henry: I was trying to get the garden ready before my granddaughter comes round.",
	"Grandpa: What's her name?",
	"Henry: Audrey. She's seven. She'll want to know who broke her chair.",
	"Grandpa: Tell her the truth. Furniture leads a difficult life.",
	"Grandpa: Bring Audrey over tomorrow. Danny's here. They can paint this bird while we sort out the rest of that chair.",
	"Henry: You don't mind?",
	"Grandpa: Wouldn't have asked if I did.",
	"\"She can paint the wings.\"",
	"Henry: She'll like that.",
	"Grandpa: After lunch?",
	"Henry: After lunch. I'll bring something for tea.",
	"Grandpa: Then we're agreed.",
	"",
	"Grandpa: You were a help today, Danny.",
	"\"Can we make something else?\"",
	"Grandpa: We can. Let's finish one thing at a time.",
]
const TOMORROW := "Tomorrow. He had something planned for tomorrow."
const LOOK_AROUND := "Grandpa: Have a look around, Danny. Just mind the bench."
const HINT_BIRD := "Grandpa: There's a little wooden bird on that bottom shelf. I wondered where its wing had gone."
const HINT_CLAMP := "Grandpa: The clamp's on the lower shelf, Danny. Red handle."
const GLUE_DRY := "Grandpa: We'll let the glue dry now. Thank you, lad."
const TOO_EARLY := "There's something I can do with him first."
const STILL_WAITING := "They're still waiting for me at the bench."
## Seconds without progress before the one fallback hint (Story_Script.md, "Shared interaction rules").
const HINT_AFTER := 45.0

enum Beat { FIND, SHOW, PLACE, HOLD, CLAMP, PASS, RETURN, LEAVING }
var beat := Beat.FIND

@onready var _player: CharacterBody3D = $Player
@onready var _body: Node3D = $Player/Body/Heir
@onready var _interactor: Interactor = $Player.find_child("Interactor", true, false)
@onready var _hud: CanvasLayer = $HUD
@onready var _stage: VoicedStage = $Stage
@onready var _arthur: Node3D = $Arthur
@onready var _talk: Interactable = $Arthur/Talk
@onready var _bird: Node3D = $Workshop/Bird  # carried.gd
@onready var _bird_take: Interactable = $Workshop/Bird/Take
@onready var _place: Interactable = $Workshop/Place
@onready var _hold: Interactable = $Workshop/Hold
@onready var _clamp: Node3D = $Workshop/Clamp  # carried.gd
@onready var _clamp_take: Interactable = $Workshop/Clamp/Take
@onready var _henry_chair: Node3D = $Workshop/HenryChair
@onready var _portrait: FamilyPortrait = get_tree().get_first_node_in_group(&"family_portrait")

var _busy := false  # lines playing: Grandpa and the portrait don't answer
var _greeted := false
var _planting_seen := false
var _idle := 0.0
var _hinted := false
var _hands: Array[TwoBoneIK3D] = []  # Danny's, on the wing


func _ready() -> void:
	Cast.dress(_player)
	Cast.dress(_arthur)
	$Player/CameraPivot.position.y = 1.0  # an eight-year-old: the camera lower and closer
	$Player/CameraPivot/SpringArm3D.spring_length = 1.8
	_hud.watch(_interactor)
	_portrait.set_dust(0.0)
	_portrait.set_colour(FamilyPortrait.Part.ELEANOR, 1.0)  # the first visit; Grandpa is still grey
	_portrait.use.mode = Interactable.Mode.PRESS
	_portrait.use.prompt = "Touch family portrait"
	_portrait.use.one_shot = false
	_portrait.use.max_distance = 3.2
	_portrait.use.enabled = true
	_portrait.use.interacted.connect(_on_portrait)
	$House/Doors/FrontDoor.locked = false
	$House/Doors/FrontDoor.set_open(1.0)
	$House/Doors/LivingRoomDoor.set_open(1.0)
	var shed: Node3D = $House/Exterior/Shed
	# The actors, shelf pickups and both hands use coordinates local to the workshop floor.
	$Workshop.global_transform = shed.global_transform
	shed.get_node("DoorLeft").set_open(1.0)  # the workshop door stands open
	shed.get_node("DoorRight").set_open(1.0)
	shed.get_node("Workbench/UnfinishedBird").visible = false  # in 2001 it's the bird on the shelf, its wing off
	$Workshop/Calendar/Month.text = "JUNE"
	$Workshop/Calendar/Day.text = "9"
	$Workshop/Calendar/Look.interacted.connect(func() -> void: _stage.say(CALENDAR))
	_henry_chair.visible = false
	for i: Interactable in [_place, _hold, _clamp_take]:
		i.enabled = false
	_talk.interacted.connect(_on_talk)
	_bird_take.interacted.connect(_on_bird_taken)
	_place.interacted.connect(_on_bird_placed)
	_hold.progress_changed.connect(_on_hold_progress)
	_hold.interacted.connect(_on_wing_held)
	_clamp_take.interacted.connect(_on_clamp_taken)
	# Grandpa on his stool, not making anything
	_stage.stand(_arthur, &"ArthurStool")
	SitPose.on(_arthur).influence = 1.0
	_stage.play(_arthur, &"Sad_Idle", &"")
	_hud.set_fade_colour(Color(1.0, 0.97, 0.9))
	_hud.fade_from_black(2.4)
	await _stage.wait(1.2)
	_hud.set_fade_colour(Color.BLACK)
	_hud.caption("9 June 2001", 3.0)
	_hud.set_objective("Find Grandpa.")


func _process(delta: float) -> void:
	var p := _player.global_position
	if not _planting_seen and p.z > 6.3 and p.y < 1.0:  # out of the front door, past the pots by the step
		_planting_seen = true
		_stage.say(PLANTING)
	if not _greeted and p.distance_to(_arthur.global_position) < 2.6:  # in the workshop doorway
		_greeted = true
		_greet()
	# a nudge from Grandpa if he's stuck
	if _greeted and beat in [Beat.FIND, Beat.CLAMP] and not _busy and not _hinted:
		_idle += delta
		if _idle > HINT_AFTER:
			_hinted = true
			_stage.say(HINT_BIRD if beat == Beat.FIND else HINT_CLAMP)


func _greet() -> void:
	_busy = true
	if beat == Beat.FIND:
		_hud.set_objective("")
	_stage.play(_arthur, &"Idle", &"")  # he looks up and sets his tools aside
	_stage.face(_arthur, _player.global_position, 0.8)
	await _lines(GREETING)
	_busy = false


func _on_talk() -> void:
	if _busy:
		return
	match beat:
		Beat.FIND:
			_stage.say(LOOK_AROUND)
		Beat.SHOW:
			_show_bird()
		Beat.CLAMP:
			_stage.say(HINT_CLAMP)
		Beat.PASS:
			_pass_clamp()
		Beat.RETURN:
			_stage.say(GLUE_DRY)


func _on_bird_taken() -> void:
	_bird_take.enabled = false
	_bird.carry(_body)  # the bird and its wing together
	beat = Beat.SHOW
	_hud.set_objective("Ask Grandpa about the bird.")
	_talk.prompt = "Show Grandpa the bird"
	_stage.say(TAKE_BIRD)


func _show_bird() -> void:
	beat = Beat.PLACE
	_talk.prompt = "Speak to Grandpa"
	_hud.set_objective("")
	_cutscene(true)
	_stage.face(_player, _arthur.global_position, 0.4)
	_stage.face(_arthur, _player.global_position, 0.6)
	await _lines(SHOW_BIRD)
	# he gets up and clears a place at the bench
	await _stage.stand_up(_arthur, 1.2)
	await _stage.walk(_arthur, [&"ArthurBench"], 0.8)
	_stage.face(_arthur, _stage.mark(&"BirdOnBench").global_position, 0.4)
	_stage.play(_arthur, &"Interact", &"Idle")
	_cutscene(false)
	_place.enabled = true


func _on_bird_placed() -> void:
	_place.enabled = false
	beat = Beat.HOLD
	_cutscene(true)
	_bird.drop()
	_bird.global_transform = _stage.mark(&"BirdOnBench").global_transform
	await _stage.walk(_player, [&"DannyBench"], 1.0)
	await _stage.face(_player, _bird.global_position, 0.4).finished
	_stage.play(_arthur, &"Interact", &"Idle")  # he cleans the joint, a little glue
	await _stage.wait(1.6)
	await _lines([HOLD_IT])
	_cutscene(false)
	_hold.enabled = true


## E held: both of Danny's hands go to the wing. Letting go early breaks nothing: he tries again.
func _on_hold_progress(progress: float) -> void:
	if progress > 0.0 and _hands.is_empty() and beat == Beat.HOLD:
		_hands = [_stage.reach(_body, "Left", $Workshop/Marks/WingLeft, $Workshop/Marks/ElbowLeft, 0.3),
			_stage.reach(_body, "Right", $Workshop/Marks/WingRight, $Workshop/Marks/ElbowRight, 0.3)]


func _on_wing_held() -> void:
	beat = Beat.CLAMP  # Henry's chair is next; the clamp can be taken once Grandpa asks for it
	_cutscene(true)
	_stage.play(_arthur, &"Interact", &"Idle")  # the peg goes in
	var wing: Node3D = _bird.get_node("Wing")
	create_tween().tween_property(wing, "transform", (_bird.get_node("WingMended") as Node3D).transform, 0.4)
	await _lines([LET_GO])
	for ik in _hands:
		_stage.release(ik, 0.6)
	_hands.clear()
	_stage.face(_arthur, _player.global_position, 0.6)
	await _lines(MENDED)
	# the action comes back to the bench with the chair already there (no carrying sequence)
	_hud.fade_to_black(0.6)
	await _stage.wait(1.0)
	_henry_chair.visible = true
	_stage.stand(_arthur, &"ArthurChair")
	_hud.fade_from_black(0.8)
	await _lines(CHAIR)
	_cutscene(false)
	_idle = 0.0
	_hinted = false
	_clamp_take.enabled = true
	Highlight.set_on(_clamp, 0.5)  # he's asked for it: show where it is
	_hud.set_objective("Bring Grandpa the red-handled clamp.")


func _on_clamp_taken() -> void:
	_clamp_take.enabled = false
	Highlight.set_on(_clamp, 0.0)
	_clamp.carry(_body)
	beat = Beat.PASS
	_talk.prompt = "Pass Grandpa the clamp"


func _pass_clamp() -> void:
	beat = Beat.RETURN
	_talk.prompt = "Speak to Grandpa"
	_hud.set_objective("")
	_cutscene(true)
	_clamp.drop()
	_clamp.global_transform = _stage.mark(&"ClampOnChair").global_transform
	_stage.play(_arthur, &"Interact", &"Idle")
	await _lines(CLAMPED)
	_cutscene(false)
	_hud.set_objective("Return to the family portrait.")
	_portrait.use.prompt = "Touch Grandpa's face in the portrait"


func _on_portrait() -> void:
	if _busy or beat == Beat.LEAVING:
		return
	if beat < Beat.RETURN:
		_stage.say(TOO_EARLY if beat < Beat.CLAMP else STILL_WAITING)
		return
	beat = Beat.LEAVING
	_portrait.use.enabled = false
	_hud.set_objective("")
	_cutscene(true)
	await _stage.face(_player, _portrait.global_position, 0.3).finished
	await _stage.line(TOMORROW)
	_stage.reach(_body, "Right", $Marks/GlassTouch, $Marks/GlassElbow, 0.6)
	$Sounds/Swell.play()
	create_tween().tween_method(_hud.set_focus, 0.0, 1.0, 2.0)
	await _stage.wait(1.6)
	_hud.fade_to_black(1.2)
	for n in get_tree().get_nodes_in_group(&"ambience"):
		if n is AudioStreamPlayer or n is AudioStreamPlayer3D:
			create_tween().tween_property(n, "volume_db", -60.0, 1.2)
	await _stage.wait(1.6)
	_hud.set_focus(0.0)
	Story.grandpa_saved = true
	Era.current = Era.Period.NOW
	get_tree().change_scene_to_file(Story.present_house_scene())


## Lines one after the other; Grandpa gestures while a line is his.
func _lines(lines: Array) -> void:
	var anim: AnimationPlayer = _arthur.get_node("AnimationPlayer")
	for text: String in lines:
		var his := text.begins_with("Grandpa:")
		if his:
			anim.play(&"Talking", 0.4)
		await _stage.line(text)
		if his:
			anim.play(&"Idle", 0.5)


## A staged moment: Danny stands still, nothing can be used, and Grandpa doesn't answer E.
func _cutscene(on: bool) -> void:
	_busy = on
	_player.input_locked = on
	_interactor.locked = on
	_hud.set_cutscene(on)
