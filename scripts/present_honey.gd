extends Node
## The present after the second visit (Story_Script.md, S09 "Honey" and S10 "You Didn't Tell Us"). Grandpa is alive
## too. The scene is origin's house map for this stage (scenes/stages/03_grandfather.tscn: house_map.gd builds the
## House with Grandma's garden and Grandpa's repairs to the outside), and the two of them are out there, she on her
## bench, he beside Henry's old chair. Daniel comes back in front of the portrait and
## Grandpa's part of it fills with colour; a ring he doesn't remember is on his hand; his phone rings ("Honey":
## Audrey, his wife, with Lily at home). The estate notice on the hall table is now a note from Grandpa asking him
## over; the mended bird is on the mantel. In the garden he speaks to Grandpa and learns Audrey is Henry Mercer's
## granddaughter; then Lily comes out of the house and runs back in, waits at the portrait-room doorway
## and is gone when he gets there. memory_grandpa.tscn loads it when Danny touches the portrait.
## Then *Touch your parents' faces* takes him into the third visit (past_august_2001.tscn).
## Arthur gives Daniel a quiet hug and pats his back beside the old chair.
## Lines: "Name: ..." is spoken, Daniel's own words are in quotes, the rest is his inner voice; "" is a beat of
## silence. The Stage is a VoicedStage, so each line plays its clip.

const LETTER_SCENE := preload("res://scenes/letter.tscn")
const PAST_SCENE := "res://scenes/past_august_2001.tscn"
const PULL_TIME := 1.6
const FamilyPose = preload("res://scripts/present_family_pose.gd")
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
const GREETING := [
	"\"Grandpa.\"",
	"Grandpa: Danny. There you are.",
	"\"I thought…\"",
	"Grandpa: What's the matter?",
	"\"Can I hug you?\"",
	"Grandpa: Course you can.",
]
const TALK := [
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
const GIRL_RUN_CLIP_SPEED := 2.7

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
@onready var _read: Interactable = $"../Hall/Letter/Read"
@onready var _bird: Node3D = $"../Bird"
@onready var _ring: AudioStreamPlayer = $Ring
var _portrait: FamilyPortrait

var _letter: CanvasLayer
var _letter_read := false
var _at_portrait := false
var _idle := 0.0
var _hinted := false
var _eleanor_pose: FamilyPose
var _arthur_pose: FamilyPose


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
	_stage.stand(_eleanor, &"EleanorSeat")
	SitPose.on(_eleanor).influence = 1.0
	_stage.stand(_arthur, &"ArthurSpot")
	_eleanor_pose = _pose_family_member(_eleanor, "Left", &"Idle", 0.91, 1.7)
	_eleanor_pose.turn_body = false  # she keeps her seat while following the conversation
	_arthur_pose = _pose_family_member(_arthur, "Right", &"Idle", 0.98, 4.1)
	_eleanor_pose.face(_arthur.global_position)
	_arthur_pose.face(_eleanor.global_position, 0.42)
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
	_player.input_locked = false
	_hud.show_prompt(true, "Answer: Honey")  # the script's phone display "Honey" and prompt "Answer", in one


func _unhandled_input(event: InputEvent) -> void:
	if beat == Beat.RINGING and event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		_answer()


func _process(delta: float) -> void:
	if beat == Beat.FOLLOW and _at_portrait and _in_portrait_room():  # inside the portrait room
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
	_player.frame_subject(_arthur, 1.42)
	_eleanor_pose.face(_player.global_position)
	_arthur_pose.face(_player.global_position, 0.0, 0.12)
	await _lines(GREETING, {1: &"welcome"})
	await _hug_grandpa()
	await _lines(TALK, {7: &"nod", 10: &"nod"})
	# Lily comes out of the house; Grandpa turns to her
	_stage.stand(_girl, &"GirlAppear")
	_girl.visible = true
	var stop := _stage.mark(&"GirlStop")
	if stop.global_position.distance_to(_player.global_position) < 1.25:
		stop.global_position = Vector3(0.05, -0.15, 8.85)
	var arrival := stop.global_position
	_player.frame_subject(_girl, 0.78)
	_eleanor_pose.face(arrival)
	_arthur_pose.face(arrival, 0.1, 0.12)
	await _stage.walk(_girl, [&"GirlStep", &"GirlStop"], GIRL_WALK)
	await _stage.face(_girl, _player.global_position, 0.4).finished
	var greeting: AnimationPlayer = _girl.get_node("AnimationPlayer")
	greeting.set_blend_time(&"Lily/Wave", &"Idle", 0.18)
	_stage.play(_girl, &"Lily/Wave")
	await _lines(LILY, {})
	if greeting.current_animation == &"Lily/Wave":
		await greeting.animation_finished
		await _stage.wait(0.18)  # let the queued idle finish blending if the dialogue was skipped
	beat = Beat.FOLLOW  # before she runs, so she waits for him at the doorway however fast the lines go
	_hud.set_cutscene(false)
	_lock(false)
	_player.clear_focus()
	_hud.set_objective("Follow Lily.")
	_lily_run()
	await _stage.line(WAIT)
	_eleanor_pose.face(_arthur.global_position)
	_arthur_pose.face(_eleanor.global_position, 0.42)


## Beside the chair, Arthur keeps one arm around Daniel while the other hand pats his jacket.
func _hug_grandpa() -> void:
	var previous_view: int = _player.view
	var start := _stage.mark(&"DanielAtChair").global_position
	var toward := (_arthur.global_position - start).slide(Vector3.UP).normalized()
	var contact := _arthur.global_position - toward * 0.235 + toward.cross(Vector3.UP) * 0.135
	var body: Node3D = _player.get_node("Body/Heir")
	_player.clear_focus()
	_player.global_rotation.y = atan2(-toward.x, -toward.z)
	_player.set_view_mode(1)
	_player.global_position = start
	_arthur_pose.face(start)
	_eleanor_pose.face(_arthur.global_position)
	_hud.set_letterbox(true, 0.55)
	var camera: Camera3D = $"../GrandpaHugCamera"
	camera.look_at(_arthur.global_position + Vector3(0.15, 1.28, 0.08))
	camera.make_current()
	await _stage.walk(_player, [contact - toward * 0.23], 0.95)
	_stage.turn(_stage.facing(_player), _player.rotation.y, 0.30)
	var posture: PostureFix = body.find_child("PostureFix", true, false)
	var upright := posture.waist_forward_deg
	var close := create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	close.tween_property(_player, "global_position", contact, 0.65)
	close.tween_property(posture, "waist_forward_deg", upright + 7.0, 0.75)
	var arms: Array[Hug.Arm] = []
	arms.append(Hug.wrap_arm(_stage, body, _arthur, "Right", toward, "UpperChest", Vector3(0.14, 0.07, 0.15)))
	var lower := Hug.wrap_arm(_stage, body, _arthur, "Left", toward, "UpperChest", Vector3(0.15, -0.08, 0.109))
	lower.elbow.global_position.y -= 0.24
	lower.hand.rotate_object_local(Vector3.RIGHT, deg_to_rad(8.0))
	arms.append(lower)
	var pat := Hug.wrap_arm(_stage, _arthur, body, "Right", -toward, "UpperChest", Vector3(0.15, -0.045, 0.14), 0.4, 0.95)
	pat.elbow.global_position.y += 0.085
	arms.append(pat)
	var waist := Hug.wrap_arm(_stage, _arthur, body, "Left", -toward, "UpperChest", Vector3(0.15, -0.155, 0.106), 0.45, 1.05)
	waist.elbow.global_position.y -= 0.20
	waist.hand.rotate_object_local(Vector3.RIGHT, deg_to_rad(14.0))
	arms.append(waist)
	await _stage.wait(1.26)
	var rest := pat.hand.position
	var lift := -pat.hand.basis.z.normalized() * 0.065 + pat.hand.basis.y.normalized() * 0.015
	var touch := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	touch.tween_property(pat.hand, "position", rest + lift, 0.29)
	touch.tween_property(pat.hand, "position", rest, 0.24)
	await touch.finished
	await _stage.wait(0.56)
	var step_back := create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	step_back.tween_property(posture, "waist_forward_deg", upright, 0.7)
	step_back.tween_property(_player, "global_position", start, 0.82).set_delay(0.18)
	Hug.release(_stage, arms)
	await step_back.finished
	_player.set_view_mode(previous_view)
	_player.frame_subject(_arthur, 1.42)
	_hud.set_letterbox(false, 0.6)


## Back into the house to the portrait-room doorway; she waits there until he can see her, then goes to the frame.
func _lily_run() -> void:
	await _run_to_doorway()
	var waited := 0.0
	while beat == Beat.FOLLOW and not (_in_hall() or _in_portrait_room()):
		_stage.face(_girl, _player.global_position, 0.2)
		await _stage.wait(0.25)
		waited += 0.25
		if waited >= HINT_AFTER and waited - 0.25 < HINT_AFTER:
			_stage.say(IN_HERE)
	if beat != Beat.FOLLOW:
		return
	_stage.face(_girl, _player.global_position, 0.3)
	_player.frame_subject(_girl, 0.78)
	await _stage.line(LOOK)
	if beat == Beat.FOLLOW:
		await _stage.walk(_girl, [&"GirlInside", &"GirlRoom"], GIRL_WALK)
		_at_portrait = true
		_player.clear_focus()


func _run_to_doorway() -> void:
	var route := _girl_route([&"GirlStep", &"GirlDoor", &"GirlHall", &"GirlDoorway"])
	var length := route.get_baked_length()
	var anim: AnimationPlayer = _girl.get_node("AnimationPlayer")
	var footsteps: WalkerSteps = _girl.get_node("Steps")
	var walk_stride := footsteps.stride
	footsteps.stride = GIRL_RUN_CLIP_SPEED * anim.get_animation(&"Lily/Run").length * 0.5
	anim.play(&"Lily/Run", 0.2)
	const ACCELERATION := 7.5
	var pace := 0.0
	var distance := 0.0
	while distance < length and beat == Beat.FOLLOW:
		await get_tree().physics_frame
		if get_tree().paused:
			continue
		var delta := get_physics_process_delta_time()
		var braking_speed := sqrt(2.0 * ACCELERATION * (length - distance))
		pace = move_toward(pace, minf(GIRL_RUN, braking_speed), ACCELERATION * delta)
		distance = minf(distance + pace * delta, length)
		var heading := route.sample_baked(minf(distance + 0.18, length)) - _girl.global_position
		if Vector2(heading.x, heading.z).length_squared() > 0.000001:
			var yaw := atan2(-heading.x, -heading.z)
			_girl.global_rotation.y = lerp_angle(_girl.global_rotation.y, yaw, 1.0 - exp(-14.0 * delta))
		_girl.global_position = route.sample_baked(distance)
		anim.speed_scale = maxf(0.45, pace / GIRL_RUN_CLIP_SPEED)
	footsteps.stride = walk_stride
	anim.speed_scale = 1.0
	anim.play(&"Idle", 0.25)


func _girl_route(marks: Array[StringName]) -> Curve3D:
	var route := Curve3D.new()
	route.bake_interval = 0.05
	var previous := _girl.global_position
	route.add_point(previous)
	# Round close to the marks so Lily still fits through each doorway.
	for i in range(marks.size() - 1):
		var corner := _stage.mark(marks[i]).global_position
		var next := _stage.mark(marks[i + 1]).global_position
		var radius := minf(0.22, minf(previous.distance_to(corner), corner.distance_to(next)) * 0.25)
		var incoming := (corner - previous).normalized() * radius
		var outgoing := (next - corner).normalized() * radius
		route.add_point(corner - incoming, Vector3.ZERO, incoming * (2.0 / 3.0))
		route.add_point(corner + outgoing, -outgoing * (2.0 / 3.0))
		previous = corner
	route.add_point(_stage.mark(marks.back()).global_position)
	return route


func _in_hall() -> bool:
	var p := _player.global_position
	return absf(p.x) < 1.5 and p.z < 5.9 and p.z > -6.0 and p.y < 2.0


func _in_portrait_room() -> bool:
	var p := _player.global_position
	return p.x < -1.7 and p.z > 0.0 and p.z < 6.0 and p.y < 2.0


func _room_empty() -> void:
	beat = Beat.EMPTY
	_hud.set_objective("")
	_player.frame_subject(_girl, 0.78)
	await _stage.wait(0.55)
	var fade := create_tween().set_parallel()
	for mesh: GeometryInstance3D in _girl.find_children("*", "GeometryInstance3D", true, false):
		fade.tween_property(mesh, "transparency", 1.0, 0.7)
	await fade.finished
	_girl.visible = false
	_player.clear_focus()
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


func _pose_family_member(who: Node3D, side: String, idle: StringName, speed: float, phase: float) -> FamilyPose:
	var pose := FamilyPose.new()
	pose.actor = who
	pose.arm_side = side
	who.find_child("GeneralSkeleton", true, false).add_child(pose)
	var anim: AnimationPlayer = who.get_node("AnimationPlayer")
	anim.play(idle, 0.0, speed)
	anim.seek(phase, true)
	return pose


## Hold on Lily through her entrance and the brief interjection about her.
func _lines(lines: Array, cues: Dictionary) -> void:
	for i in lines.size():
		var text: String = lines[i]
		var talker: FamilyPose
		if text.begins_with("Grandma:"):
			talker = _eleanor_pose
		elif text.begins_with("Grandpa:"):
			talker = _arthur_pose
		if talker and not _girl.visible:
			_player.frame_subject(talker.actor, 1.03 if talker == _eleanor_pose else 1.42)
		if talker and cues.has(i):
			talker.gesture(cues[i])
		await _stage.line(text)
		if talker and cues.has(i):
			talker.settle()


func _lock(on: bool) -> void:
	_player.input_locked = on
	_interactor.locked = on
