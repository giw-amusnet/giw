extends Node
## The present after the second visit (Story_Script.md, S09 "Honey" and S10 "You Didn't Tell Us"). Grandpa is alive
## too. The scene is origin's house map for this stage (scenes/stages/03_grandfather.tscn: house_map.gd builds the
## House with Grandma's garden and Grandpa's repairs to the outside), and the two of them are out there, she on her
## bench, he beside Henry's old chair. Daniel comes back in front of the portrait and
## Grandpa's part of it fills with colour; a ring he doesn't remember is on his hand; his phone rings ("Honey":
## Audrey, his wife, with Lily at home). The estate notice on the hall table is now a note from Grandpa asking him
## over; the mended bird is on the mantel. In the garden he speaks to Grandpa and learns Audrey is Henry Mercer's
## granddaughter; then Lily comes out of the house with her cosmos, runs back in, waits at the portrait-room doorway
## and is gone when he gets there. memory_grandpa.tscn loads it when Danny touches the portrait.
## Then *Touch your parents' faces* takes him into the third visit (past_august_2001.tscn).
## Not staged yet: the hug (a beat of silence instead) and her fading (she's gone in a frame).
## Lines: "Name: ..." is spoken, Daniel's own words are in quotes, the rest is his inner voice; "" is a beat of
## silence. The Stage is a VoicedStage, so each line plays its clip.

const LETTER_SCENE := preload("res://scenes/letter.tscn")
const PAST_SCENE := "res://scenes/past_august_2001.tscn"
const PULL_TIME := 1.6
## Story_Script.md, S09.3, word for word.
const LETTER := """[i]November 2026

Danny,

Come over on Saturday afternoon if you can. Bring Audrey and Lily. Your grandmother wants to show you the last of the cosmos before the frost gets them.

Henry and I finally fixed the latch on the back door. You can stop lifting it with your knee.

You still have your key. Let yourself in if we're in the garden.

Love,
Grandpa

P.S. I found your wooden bird. The wing's still holding.[/i]"""
const OPENING := ["Grandpa, too.", "I don't remember a wedding."]
const CALL := [
	"\"Hello?\"",
	"Audrey: Hi. What time will you be home?",
	"\"I'm sorry—who is this?\"",
	"Audrey: Daniel? It's Audrey. Your wife. Can you hear me?",
	"\"Audrey.\"",
	"Audrey: Yes. Are you all right?",
	"\"I am. I found some old things. I'm a bit lost in my head.\"",
	"Audrey: Okay. Take a minute. Lily wants to show you her drawing.",
	"\"Lily's there with you?\"",
	"Audrey: Yes, here at home. She's been asking when Daddy's coming back.",
	"Lily (on the phone): Mom! Ask Dad if he's coming!",
	"Audrey: I'm asking him.",
	"\"I can hear her.\"",
	"Audrey: She wants you to see it before she adds anything else.",
	"\"Tell her I'd like that.\"",
	"Audrey: If you're going to be a while, we can come over later.",
	"\"Yes. Please.\"",
	"Audrey: All right. Keep your phone on.",
	"\"I will.\"",
	"",
	"A wife. A daughter. Lives I haven't lived.",
]
const AFTER_LETTER := [
	"He was expecting a visit. This is still their house.",
	"Grandpa: Ellie, did you put the cups out?",
	"Grandma: On the little table.",
]
const BIRD := "The same dent in the beak. The wing we repaired."
const TALK := [
	"\"Grandpa.\"",
	"Grandpa: Danny. There you are.",
	"\"I thought…\"",
	"Grandpa: What's the matter?",
	"\"Can I hug you?\"",
	"Grandpa: Course you can.",
	"",
	"Grandpa: Good to see you, lad.",
	"\"You too.\"",
	"Grandma: I told him you'd come today.",
	"Grandpa: I had it in writing.",
	"\"You fixed the house.\"",
	"Grandpa: Henry and I did a bit each week. Fix a door, you notice a window. Kept us busy.",
	"\"Henry Mercer?\"",
	"Grandpa: Audrey's grandpa. Still claims that chair introduced the two of you.",
	"\"Audrey is Henry's granddaughter.\"",
	"Grandpa: That's right. They used to come over on Sundays.",
	"Grandma: We've photographs somewhere. You children painted everything you could reach.",
	"\"I'd like to see them.\"",
	"Grandpa: We'll dig them out.",
]
const LILY := [
	"Grandpa: Lily! Come and show us that flower.",
	"Lily: I picked the pink one.",
	"Grandma: You didn't tell us Lily was with you.",
	"\"Lily?\"",
	"Lily: Dad, come on. I want to show you something.",
	"Audrey said she was at home. I heard her.",
]
const WAIT := "\"Lily—wait.\""
const IN_HERE := "Lily: Dad? In here."
const LOOK := "Lily: Dad, look."
const GONE := ["\"Lily?\"", "Mom. Dad."]
const READY := "Grandpa: We'll be here when you're ready."
const GRANDPA_FIRST := "I heard Grandpa outside. I need to see him."
## The script's fallback hint is on-screen text, not a spoken line.
const HINT_LETTER: PackedStringArray = ["The letter on the hall table has changed."]
## Seconds without progress before a fallback hint (Story_Script.md, "Shared interaction rules").
const HINT_AFTER := 45.0
const GIRL_WALK := 1.0
const GIRL_RUN := 2.4  # faster than the player (2.0), so she's out of sight before he catches up

enum Beat { ARRIVED, RINGING, CALL, LETTER, GARDEN, TALKING, FOLLOW, EMPTY }
var beat := Beat.ARRIVED

@onready var _player: CharacterBody3D = $"../Player"
@onready var _camera: Camera3D = $"../Player/Camera3D"
@onready var _interactor: Interactor = $"../Player/Camera3D/Interactor"
@onready var _hud: CanvasLayer = $"../HUD"
@onready var _stage: VoicedStage = $"../Stage"
var _front: Node3D
@onready var _eleanor: Node3D = $"../Eleanor"
@onready var _arthur: Node3D = $"../Arthur"
@onready var _talk: Interactable = $"../Arthur/Talk"
@onready var _girl: Node3D = $"../Girl"
@onready var _flower: Node3D = $"../Girl/Flower"
@onready var _read: Interactable = $"../Hall/Letter/Read"
@onready var _bird: Node3D = $"../Bird"
@onready var _ring: AudioStreamPlayer = $Ring
var _portrait: FamilyPortrait

var _letter: CanvasLayer
var _letter_read := false
var _chat_id := 0  # bumped to end the grandparents' turn-taking loop
var _idle := 0.0
var _hinted := false


func _ready() -> void:
	await get_parent().ready  # house_map.gd builds the House in its own _ready, after ours
	_front = $"../House/Doors/FrontDoor"
	_portrait = get_tree().get_first_node_in_group(&"family_portrait")
	Cast.dress(_arthur)
	_portrait.set_dust(0.0)
	_portrait.set_colour(FamilyPortrait.Part.ELEANOR, 1.0)
	_portrait.use.mode = Interactable.Mode.PRESS
	_portrait.use.prompt = "Touch family portrait"
	_portrait.use.one_shot = false
	_portrait.use.max_distance = 2.8
	_portrait.use.enabled = false
	_portrait.use.interacted.connect(_on_portrait)
	_front.locked = false
	_front.set_open(1.0)  # the grandparents left it open; Lily runs in and out through it
	$"../House/Doors/LivingRoomDoor".set_open(1.0)  # her way to the portrait
	# Grandpa's note where the estate notice lay; the one page of it, read with letter.tscn
	_letter = LETTER_SCENE.instantiate()
	_letter.get_node("Pages/DeedPage").free()
	(_letter.get_node("Pages/LetterPage/Text") as RichTextLabel).text = LETTER
	add_child(_letter)
	_letter.closed.connect(_on_letter_closed)
	_read.enabled = false
	_read.interacted.connect(_on_read)
	(_bird.get_node("Wing") as Node3D).transform = (_bird.get_node("WingMended") as Node3D).transform  # still holding
	(_bird.get_node("Look") as Interactable).interacted.connect(func() -> void: _stage.say(BIRD))
	_girl.visible = false
	_flower.carry(_girl)
	_stage.stand(_eleanor, &"EleanorSeat")
	SitPose.on(_eleanor).influence = 1.0
	_stage.stand(_arthur, &"ArthurSpot")
	_gossip()
	_talk.enabled = false
	_talk.interacted.connect(_on_talk)
	_ring.finished.connect(func() -> void: if beat == Beat.RINGING: _ring.play())
	_stage.stand(_player, &"PortraitSpot")
	_camera.rotation.x = 0.22
	_lock(true)
	_hud.fade_from_black(2.5)
	await _stage.wait(1.6)
	await _portrait.bloom(FamilyPortrait.Part.ARTHUR, 4.5).finished
	await _stage.wait(0.4)
	for text: String in OPENING:  # the second as he lowers his hand: a wedding ring catches the light
		await _stage.line(text)
	beat = Beat.RINGING
	_ring.play()
	_hud.show_prompt(true, "Answer: Honey")  # the script's phone display "Honey" and prompt "Answer", in one


func _unhandled_input(event: InputEvent) -> void:
	if beat == Beat.RINGING and event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		_answer()


func _process(delta: float) -> void:
	var p := _player.global_position
	if beat == Beat.FOLLOW and p.x < -1.7 and p.z > 0.0 and p.z < 6.0 and p.y < 2.0:  # inside the portrait room
		_room_empty()
	if beat == Beat.LETTER and not _letter_read and not _letter.is_open and not _hinted:
		_idle += delta
		if _idle > HINT_AFTER:
			_hinted = true
			_hud.say(HINT_LETTER)


func _answer() -> void:
	beat = Beat.CALL
	_ring.stop()
	_hud.show_prompt(false)
	for text: String in CALL:
		await _stage.line(text)
	beat = Beat.LETTER
	_lock(false)
	_read.enabled = true
	_portrait.use.enabled = true
	_hud.set_objective("Read the letter in the entrance hall.")


func _on_read() -> void:
	_lock(true)
	_letter.open()


## The letter stays readable; his reaction, and the voices from the garden, come only the first time.
func _on_letter_closed() -> void:
	_lock(false)
	if _letter_read:
		return
	_letter_read = true
	_hud.set_objective("")
	for text: String in AFTER_LETTER:
		await _stage.line(text)
	beat = Beat.GARDEN
	_talk.enabled = true
	_hud.set_objective("Find Grandpa in the garden.")


func _on_talk() -> void:
	if beat != Beat.GARDEN:
		if beat > Beat.TALKING:
			_stage.say(READY)
		return
	beat = Beat.TALKING
	_hud.set_objective("")
	_lock(true)
	_hud.set_cutscene(true)
	_chat_id += 1  # stop their gossip: the lines now say who talks
	_stage.face(_arthur, _player.global_position, 0.6)
	_listen(_eleanor)
	_listen(_arthur)
	await _lines(TALK)
	# Lily comes out of the house; Grandpa turns to her
	_stage.stand(_girl, &"GirlAppear")
	_girl.visible = true
	_stage.face(_arthur, _stage.mark(&"GirlStop").global_position, 0.8)
	await _stage.walk(_girl, [&"GirlStep", &"GirlStop"], GIRL_WALK)
	_stage.face(_girl, _player.global_position, 0.4)
	await _lines(LILY)
	beat = Beat.FOLLOW  # before she runs, so she waits for him at the doorway however fast the lines go
	_lily_run()
	await _stage.line(WAIT)
	_hud.set_cutscene(false)
	_lock(false)
	_hud.set_objective("Follow Lily.")
	_stage.face(_arthur, _eleanor.global_position, 0.8)
	_gossip()


## Back into the house to the portrait-room doorway; she waits there until he can see her, then goes to the frame.
func _lily_run() -> void:
	await _stage.walk(_girl, [&"GirlStep", &"GirlDoor", &"GirlHall", &"GirlDoorway"], GIRL_RUN)
	var waited := 0.0
	while beat == Beat.FOLLOW and not _in_hall():
		_stage.face(_girl, _player.global_position, 0.2)
		await _stage.wait(0.25)
		waited += 0.25
		if waited >= HINT_AFTER and waited - 0.25 < HINT_AFTER:
			_stage.say(IN_HERE)
	if beat != Beat.FOLLOW:
		return
	_stage.face(_girl, _player.global_position, 0.3)
	await _stage.line(LOOK)
	if beat == Beat.FOLLOW:
		await _stage.walk(_girl, [&"GirlRoom"], GIRL_WALK)


func _in_hall() -> bool:
	var p := _player.global_position
	return absf(p.x) < 1.5 and p.z < 5.9 and p.z > -6.0 and p.y < 2.0


## She fades beside the frame as he comes in. shortcut: gone in one frame, no fade yet.
func _room_empty() -> void:
	beat = Beat.EMPTY
	_girl.visible = false
	_flower.visible = false
	_hud.set_objective("")
	for text: String in GONE:
		await _stage.line(text)
	_hud.set_objective("Look at your parents in the portrait.")
	_portrait.use.prompt = "Touch your parents' faces"


## Before the garden it only gives a line; at the end it pulls him into the third visit, as in intro.gd.
func _on_portrait() -> void:
	if beat < Beat.TALKING:
		_stage.say(GRANDPA_FIRST)
	if beat != Beat.EMPTY or _portrait.use.prompt != "Touch your parents' faces":
		return
	_portrait.use.enabled = false
	_hud.set_objective("")
	_lock(true)
	_hud.set_cutscene(true)
	var from := _camera.global_transform
	var to := _portrait.focus_point.global_transform
	var pull := create_tween()
	pull.tween_method(func(k: float) -> void: _camera.global_transform = from.interpolate_with(to, k),
		0.0, 1.0, PULL_TIME).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	_hud.set_fade_colour(Color(1.0, 0.97, 0.9))
	_hud.fade_to_black(PULL_TIME + 0.4)
	await _stage.wait(PULL_TIME + 0.8)
	for n in get_tree().get_nodes_in_group(&"ambience"):
		if n.has_method("stop"):
			n.stop()
	Era.current = Era.Period.THEN
	get_tree().change_scene_to_file(PAST_SCENE)


## The two of them chatting with each other: they take turns, one talks while the other listens.
func _gossip() -> void:
	_chat_id += 1
	var id := _chat_id
	var talker := _eleanor
	while id == _chat_id and is_inside_tree():
		var listener := _arthur if talker == _eleanor else _eleanor
		_speak(talker)
		_listen(listener)
		await _stage.wait(randf_range(3.0, 6.5))
		talker = listener


func _speak(who: Node3D) -> void:
	var anim: AnimationPlayer = who.get_node("AnimationPlayer")
	anim.play(&"Talking", 0.5, randf_range(0.9, 1.1))
	anim.seek(randf() * anim.current_animation_length)  # don't start every turn on the same gesture


func _listen(who: Node3D) -> void:
	var anim: AnimationPlayer = who.get_node("AnimationPlayer")
	anim.play(&"Idle", 0.6, randf_range(0.85, 1.0))
	anim.seek(randf() * anim.current_animation_length)


## Lines one after the other; whichever grandparent has the line gestures, the other listens.
func _lines(lines: Array) -> void:
	for text: String in lines:
		if text.begins_with("Grandma:") or text.begins_with("Grandpa:"):
			var talker := _eleanor if text.begins_with("Grandma:") else _arthur
			_speak(talker)
			_listen(_arthur if talker == _eleanor else _eleanor)
		await _stage.line(text)


func _lock(on: bool) -> void:
	_player.input_locked = on
	_interactor.locked = on
