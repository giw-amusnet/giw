extends Node
## The present after the grandfather's memory (docs/story.md, end of "Second visit"): he steps out of the mended
## house and finds his grandparents together in the yard. His phone rings ("Honey": Audrey, his wife), he talks
## to his grandparents (Grandpa jokes about her grandfather Henry), the blonde girl appears and they greet her as
## his daughter. She giggles, runs back inside, and is gone when he reaches the portrait room (the living room).
## How she was there before anything changed stays unanswered on purpose.
## shortcut: nothing loads this scene yet (the grandfather's memory isn't built); open it and press F6.

const CALL: PackedStringArray = [
	"\"Hello? ...Who is this?\"",
	"Honey: Audrey... your wife? Are you trying to play a prank on me right now?",
	"Audrey: Your daughter is upset because you didn't bring her with you to your grandparents' house.",
	"Audrey: You'd better buy her a souvenir, unless you want to face her anger. She really becomes a handful when she gets angry.",
	"Wife? Since when do I have a wife? Or a daughter, for that matter...",
	"This must be another effect of the picture... But why? And more importantly, how?",
]
const TALK: PackedStringArray = [
	"\"Grandma. Grandpa.\"",
	"Grandpa: There he is! Your grandma told me you were here.",
	"Grandpa: Did you get scolded by your wife again? Ha! She really is a handful, just like her grandfather Henry.",
	"Grandfather Henry... the neighbour?",
	"Grandpa found his tools again, and Henry shares the same passion. Maybe they grew close... and maybe our families did too.",
]
const GIRL: PackedStringArray = [
	"Grandma: Oh! Why didn't you tell us you brought your daughter too?",
	"Grandpa: Look at you! Come here, little one.",
	"Daughter? This little girl? How is that possible?",
	"She was here before I changed anything. How could she...",
	"(She giggles.)",
]
const GONE: PackedStringArray = ["She's not here.", "Gone again. Just like the first time."]
## Reading time for a line: this much, plus READ_PER_CHAR seconds per character (as in memory_1977.gd).
const READ_BASE := 1.6
const READ_PER_CHAR := 0.055
const WALK_CLIP_SPEED := 1.4  # m/s the Mixamo "Walk" clip covers at normal speed
const GIRL_WALK := 1.0
const GIRL_RUN := 2.4  # faster than the player (2.0), so she's out of sight before he catches up

@onready var _player: CharacterBody3D = $"../Player"
@onready var _hud: CanvasLayer = $"../HUD"
@onready var _interactor: Interactor = $"../Player/Camera3D/Interactor"
@onready var _front: Node3D = $"../House/Doors/FrontDoor"
@onready var _grandma: Node3D = $"../Grandmother"
@onready var _grandpa: Node3D = $"../Grandfather"
@onready var _girl: Node3D = $"../Daughter"
@onready var _talk: Interactable = $Talk
@onready var _ring: AudioStreamPlayer = $Ring

var _ringing := false
var _following := false
var _chat_id := 0  # bumped to end the grandparents' turn-taking loop
var _skip := false  # debug: Space was pressed during a line


func _ready() -> void:
	for floor_neglect in ["../House/Neglect", "../House/Upstairs/Neglect", "../House/Basement/Neglect"]:
		get_node(floor_neglect).queue_free()  # shortcut: the mended house is only "no dust or debris" until the grandfather beat restores it properly
	_front.locked = false
	_front.set_open(1.0)  # he's just come out
	$"../House/Doors/LivingRoomDoor".set_open(1.0)  # the girl's way to the portrait
	_girl.visible = false
	_gossip()
	_talk.enabled = false
	_talk.interacted.connect(_on_talk)
	_ring.finished.connect(func() -> void: if _ringing: _ring.play())
	_hud.watch(_interactor)
	_hud.fade_from_black(2.5)
	await _wait(2.0)
	await _lines(["Grandma and Grandpa... together.", "Whatever I change in there changes out here. Maybe I can change the rest too."])
	await _wait(2.0)
	_ringing = true
	_interactor.locked = true  # nothing else is targeted while the phone rings, so the prompt stays up
	_ring.play()
	_hud.show_prompt(true, "Answer: Honey")


func _unhandled_input(event: InputEvent) -> void:
	# debug builds: Space skips the line on screen
	if OS.is_debug_build() and event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_SPACE:
		_skip = true
	if _ringing and event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		_answer()


func _physics_process(_delta: float) -> void:
	var p := _player.global_position
	if _following and p.x < -1.7 and p.z > 0.0 and p.z < 6.0 and p.y < 2.0:  # inside the living room
		_following = false
		_hud.say(GONE)
		_hud.set_objective("")


func _answer() -> void:
	_ringing = false
	_ring.stop()
	_hud.show_prompt(false)
	_player.input_locked = true
	await _lines(CALL)
	_player.input_locked = false
	_interactor.locked = false
	_talk.enabled = true
	_hud.set_objective("Talk to Grandma and Grandpa")


func _on_talk() -> void:
	_talk.enabled = false
	_hud.set_objective("")
	_player.input_locked = true
	_interactor.locked = true
	_chat_id += 1  # stop their gossip: the lines now say who talks
	for who: Node3D in [_grandma, _grandpa]:
		_face(who, _player.global_position)
		_listen(who)
	await _lines(TALK)
	# the girl comes round the corner of the house
	_girl.global_position = $Marks/GirlCorner.global_position
	_girl.visible = true
	await _walk(_girl, [$Marks/GirlStop], GIRL_WALK)
	_face(_girl, _player.global_position)
	for who: Node3D in [_grandma, _grandpa]:
		_face(who, _girl.global_position)
	await _lines(GIRL)
	# and runs back into the house
	_player.input_locked = false
	_interactor.locked = false
	_hud.set_objective("Follow her")
	_following = true
	_gossip()
	await _walk(_girl, [$Marks/GirlStep, $Marks/GirlDoor, $Marks/GirlHall, $Marks/GirlDoorway, $Marks/GirlRoom], GIRL_RUN)
	_girl.queue_free()  # out of sight in the portrait room: where she goes is the mystery


## The two of them chatting with each other: they take turns, one talks while the other listens.
func _gossip() -> void:
	_chat_id += 1
	var id := _chat_id
	_face(_grandma, _grandpa.global_position)
	_face(_grandpa, _grandma.global_position)
	var talker := _grandma
	while id == _chat_id:
		var listener := _grandpa if talker == _grandma else _grandma
		_speak(talker)
		_listen(listener)
		await _wait(randf_range(3.0, 6.5))
		talker = listener


func _speak(who: Node3D) -> void:
	var anim: AnimationPlayer = who.get_node("AnimationPlayer")
	anim.play(&"Talking", 0.5, randf_range(0.9, 1.1))
	anim.seek(randf() * anim.current_animation_length)  # don't start every turn on the same gesture


func _listen(who: Node3D) -> void:
	var anim: AnimationPlayer = who.get_node("AnimationPlayer")
	anim.play(&"Idle" if who == _grandpa else &"Standing_Idle", 0.6, randf_range(0.85, 1.0))
	anim.seek(randf() * anim.current_animation_length)


func _lines(lines: PackedStringArray) -> void:
	for text in lines:
		if text.begins_with("Grandma:") or text.begins_with("Grandpa:"):  # whoever has the line gestures
			var talker := _grandma if text.begins_with("Grandma:") else _grandpa
			_speak(talker)
			_listen(_grandpa if talker == _grandma else _grandma)
		var read := READ_BASE + text.length() * READ_PER_CHAR
		_hud.say([text], read - text.length() * 0.02)  # say() adds 0.02 s per character itself
		_skip = false
		var left := read + 0.9
		while left > 0.0 and not _skip:
			await get_tree().process_frame
			if not get_tree().paused:
				left -= get_process_delta_time()


## Turns someone (front −Z) to face a point, upright.
func _face(who: Node3D, at: Vector3) -> void:
	at.y = who.global_position.y
	if who.global_position.distance_to(at) > 0.05:
		who.look_at(at, Vector3.UP)


func _walk(who: Node3D, marks: Array, speed: float) -> void:
	var anim: AnimationPlayer = who.get_node("AnimationPlayer")
	anim.play(&"Walk", 0.2, speed / WALK_CLIP_SPEED)
	for mark: Node3D in marks:
		_face(who, mark.global_position)
		var step := create_tween()
		step.tween_property(who, "global_position", mark.global_position, who.global_position.distance_to(mark.global_position) / speed)
		await step.finished
	anim.play(&"Idle", 0.3)


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, false).timeout
