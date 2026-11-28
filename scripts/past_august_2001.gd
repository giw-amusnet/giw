extends "res://scripts/house_map.gd"
## 24 and 25 August 2001: the third visit, for Mom and Dad (Story_Script.md, S11 "Upstairs Voices", S12 "Mrs. Wife",
## S13 "The Cake", S14 "A Chair at the Table" and S15 "To the Boy I Used to Be"). Danny in third person, as on the other visits. E starts
## conversations and quick looks; what Danny does with his hands is done with the mouse (Gesture): the mouse stops
## turning the view and moves his hand, and holding E puts it to work. Nothing can fail and nothing is lost; what the
## player makes (the handwriting, the icing, the size of his piece) is what the story keeps.
##
## S11: Mom and Dad argue behind their bedroom door upstairs; the voices are muffled from below and clearer the
##   higher he is on the stairs, and if he hurries a tread creaks and they fall silent a moment, then go on lower.
##   Grandma, in the garden, chooses a cosmos and holds it out; he cuts it with her scissors (hold E, pull) and takes
##   it in the little jar from her table. The water slops if he turns or starts too fast ("Keep it upright, love.").
## S12: at his desk he traces the note's faint words with the pencil (hold E): the line he draws is the note. In
##   their room he puts the jar where he likes on Mom's nightstand; the note leans against it. Then her footsteps on
##   the stairs: she waits at the top until he is in his own room, and he watches through the gap of his door as
##   she finds it. He goes to bed (a plain press).
## S13: in the morning Mom asks for the things on the tray one at a time and he hands them over (the wrong jar just
##   goes back), cracks the eggs on the rim (flick down; too hard and she fishes the shell out), stirs in circles
##   while they talk (each line waits for a few turns of the spoon; her hand comes over his), spreads the icing
##   ("You missed a bit" is the barest patch he really left) and carries the cake to the table (it tips if he turns
##   fast).
## S14: Dad's key in the door; he runs to him and the hug starts when he gets there. The two of them talk. He holds E
##   to hold on to them both, as long as he likes, and chooses how big his piece is where Mom's knife goes.
## S15: back at his desk he writes to the boy he was (two pages, read full screen; no typing), leaves them with the
##   blank notebook in his own drawer, and the portrait takes him to the last present (present_final.tscn).
## Their bedroom is the upstairs box room, dressed for 2001 here (the house has no other room for it; in 2026 it is
## the room where everything is packed away). Load with Era.current at THEN (present_honey.gd does).
## Lines: "Name: ..." is spoken, Danny's own words are in quotes, the rest is Daniel's inner voice. The Stage is a
## VoicedStage, so each line plays its clip.

const ARGUMENT := [
	"Mom: You said you'd be home by six.",
	"Dad: The job wasn't finished.",
	"Mom: I know. I needed you to call.",
	"Dad: And tell you what? That I was late again?",
	"Mom: Yes. So I wasn't standing at the window.",
	"Dad: Claire, I'm tired.",
	"Mom: So am I.",
]
const AFTER_ARGUMENT := [
	"I used to count the quiet seconds. Wait to see if it was over.",
	"They were arguing when they left the day of the crash. Seventeenth of November. Two years ago.",
	"I can't know what changes that. But I can do something here.",
]
const ASK_FLOWER := ["\"Grandma, can I have one of these?\"", "Grandma: Who is it for?", "\"Mom.\""]
const THIS_ONE := "Grandma: This one, then. There's a little jar on the table."
const FIRST_POT := [
	"Grandma: From that first little pot. They've done rather well, haven't they?",
	"\"They have.\"",
	"I wouldn't have had this to give her.",
]
const UPRIGHT := "Grandma: Keep it upright, love."
const CALENDAR := "August. The garden's had a summer."
const LISTEN := "I'll give them a minute."
const HINT_FLOWER := "Grandma might let me take one of her flowers."
const SMILE := "Something to make her smile."
const ENOUGH := "That's probably enough pretending to be Dad."
const KNOW := ["She'll know it was me.", "", "Maybe that's all right."]
const MRS_WIFE := "Mom: Mrs. Wife."
const HANDWRITING := "Definitely my handwriting."
const NOTEBOOK := "I used about three pages of this. Mostly drawings."
const HINT_BOOK := "She keeps her book beside the bed. She'll see it there."
const IN_THE_MORNING := "I want to see her in the morning."
const NO_SHOUTING := "No shouting."
const SLEEPYHEAD := "Mom: Morning, sleepyhead."
const ASK_CAKE := [
	"\"Mom, can we make a cake?\"",
	"Mom: A cake?",
	"\"Together. For when Dad gets home.\"",
	"Mom: All right. Wash your hands. I'll find the big bowl.",
]
const TRAY := "Mom: The tray's beside the cupboard. Can you bring it over?"
## What she asks for, in order, and what is said as each is handed over (the conversation happens while he works).
const ASKS := [
	["Flour", ["Mom: Did you leave something in my room last night?", "\"Maybe.\""]],
	["Sugar", ["Mom: Your father doesn't usually call me Mrs. Wife."]],
	["Egg", ["\"I thought you might like it.\""]],
	["Egg", ["Mom: I did. Thank you."]],
]
## Each waits for a few turns of the spoon.
const STIRRING := [
	"\"Are you still angry with Dad?\"",
	"Mom: We've been finding it hard to talk to each other.",
	"\"I just wanted you to stop.\"",
	"Mom: I know, sweetheart. But that's for us to work on. You don't have to make it right.",
	"\"Can we still have cake?\"",
	"Mom: Oh, absolutely.",
]
const HINT_STIR := "Mom: Come on, chef. I need someone to stir."
const MISSED := ["Mom: You missed a bit.", "\"That's the design.\"", "Mom: Of course. My mistake."]
const KEPT := "She kept it."
const HELLO := "Dad: Hello?"
const DAD := ["\"Dad! Mom made you a cake!\"", "", "Dad: Did she now?"]
const HELP := ["Mom: I had help.", "Dad: Important help?", "\"I did the design.\"", "Dad: I can see that."]
const UNFAIR := [
	"Dad: I was unfair to you last night.",
	"Dad: You asked for a phone call. I acted like you'd given me another job.",
	"Mom: I wanted to know what was happening. I don't like spending the evening worrying.",
	"Dad: I'll call. Even if all I can say is that I'm late.",
	"Mom: Thank you. But we still need to talk.",
	"Dad: After dinner? Just us. I won't find something urgent to do in the shed.",
	"Mom: I'd like that.",
]
const SORRY := ["Dad: I'm sorry we upset you, Danny.", "\"Can we all sit here?\"", "Dad: Yes. We can."]
## Said while he holds on: [seconds held before it, the thought].
const HOLDING := [[1.2, "Dad's coat still smells the same."], [4.0, "I'd forgotten that."]]
const CHOOSE := "Mom: The designer gets to choose his piece."
const BIG_ONE := ["\"The big one.\"", "Dad: Excellent design decision."]
const REMEMBER := "I want to remember this one."
const CORNER := "Dad: Leave me a bit of that corner, will you?"
const HINT_PAPER := "There's paper upstairs. And something I want that boy to know."
const CLEVERER := ["I spent years thinking computers were for people cleverer than me.", "Maybe we can start a little earlier."]
## Story_Script.md, S15, word for word.
const FIRST_PAGE := """[b]Something you might like[/b]

Danny,

Ask about computers. Not just the games people put on them. Ask how you could make a game yourself.

You can give a computer instructions and watch an idea become something you can move, change, and play with. A picture can move because you told it how. A little world can have rules you made up.

It will go wrong. Quite often, at first. That doesn't mean you aren't good at it. It means there is something to work out.

If someone offers you an old computer, say yes. Ask for help. Make something small, then see what else it could become.

You don't have to be good at something before you're allowed to enjoy it."""
const SECOND_PAGE := """To the boy I used to be,

Please keep a diary.

Write about Grandma's flowers and the things Grandpa teaches you. Write about the people you meet, the questions you ask, and whatever makes Mom and Dad laugh at dinner.

Write about the difficult days too. You don't owe these pages a happy story. Just an honest one.

I used to think the important moments would announce themselves. Most of them don't. They look like someone asking you to hold a flowerpot, or offering you a chair, or calling you downstairs.

When you have something kind to say, say it. When you want to spend a little longer with someone, stay. You won't always know what those moments mean to them.

You don't have to put everyone's life right. Be curious. Let people help you. Make a little room for them when you can.

And write it down, even when nothing extraordinary happens.

One day, I'd like to know the life you lived.

When someone calls you downstairs, go. There will be time to finish the page afterward.

With love,
You, a little older."""
const WRITE_BACK := "I hope you write back."
const DRAWINGS := "I was always making things. I just didn't know what to call it."
const HINT_DRAWER := "If I want him to find this, it needs to stay here."
const ONE_MORE := "One more thing. For me."
const LETTER_SCENE := preload("res://scenes/letter.tscn")
## Every line above, for the test that checks each has its clip.
const SPOKEN := [ARGUMENT, AFTER_ARGUMENT, ASK_FLOWER, [THIS_ONE], FIRST_POT, [UPRIGHT, CALENDAR, LISTEN, HINT_FLOWER, SMILE,
	ENOUGH], KNOW, [MRS_WIFE, HANDWRITING, NOTEBOOK, HINT_BOOK, IN_THE_MORNING, NO_SHOUTING, SLEEPYHEAD], ASK_CAKE, [TRAY],
	STIRRING, [HINT_STIR], MISSED, [KEPT, HELLO], DAD, HELP, UNFAIR, SORRY, [CHOOSE], BIG_ONE, [REMEMBER, CORNER,
	HINT_PAPER], CLEVERER, [SECOND_PAGE, WRITE_BACK, DRAWINGS, HINT_DRAWER, ONE_MORE]]

## Seconds without progress before a fallback hint (Story_Script.md, "Shared interaction rules").
const HINT_AFTER := 45.0
## Seconds of walking up the stairs without a pause that count as hurrying; how long the voices stop for.
const HURRY := 1.3
const HUSH := 2.6
## The three lines of the note on the page, as bands of it (the faint words he traces).
const NOTE_LINES: Array[Rect2] = [Rect2(0.24, 0.1, 0.52, 0.24), Rect2(0.28, 0.38, 0.44, 0.24), Rect2(0.14, 0.66, 0.72, 0.24)]
## How much of each line's width has to be traced.
const TRACED := 0.6
## Turns of the spoon before the next line; how much of the cake has to be iced before she looks.
const TURNS_PER_LINE := 1.3
const ICED := 0.72
## An egg on the rim: slower than this is only a tap; faster than HARD puts shell in the bowl.
const CRACK := 1.0
const HARD := 4.2
## How fast he runs to Dad, in m/s (he walks at 1.0).
const RUN_SPEED := 2.6
const HugKneel = preload("res://scripts/hug_kneel.gd")
const FamilyPose = preload("res://scripts/present_family_pose.gd")

enum Beat { ARGUMENT, FLOWER, CUT, JAR, NOTE, WRITING, CARRY, PLACING, HIDE, PEEK, BED, MORNING, ASK, WASH, TRAY, HAND,
	STIR, ICING, CAKE, TABLE, RUN, TALK, HUG, PIECE, LETTER, PAGE2, DRAWER, RETURN, LEAVING }
var beat := Beat.ARGUMENT

@onready var _player: CharacterBody3D = $Player
@onready var _body: Node3D = $Player/Body/Heir
@onready var _interactor: Interactor = $Player.find_child("Interactor", true, false)
@onready var _hud: CanvasLayer = $HUD
@onready var _stage: VoicedStage = $Stage
@onready var _gesture: Gesture = $Gesture
@onready var _cam: Camera3D = $ActivityCamera
@onready var _eleanor: Node3D = $Eleanor
@onready var _claire: Node3D = $Claire
@onready var _thomas: Node3D = $Thomas
@onready var _flower: Node3D = $Garden/Flower
@onready var _scissors: Node3D = $Garden/Scissors
@onready var _jar: Node3D = $Garden/Jar  # careful_carry.gd
@onready var _note: Node3D = $Upstairs/Note
@onready var _ink: PaintSurface = $Upstairs/Note/Ink
@onready var _pencil: Node3D = $Upstairs/Pencil
@onready var _nightstand: Node3D = $Upstairs/NightstandArea
@onready var _counter: Node3D = $Kitchen/CounterArea
@onready var _tray: Node3D = $Kitchen/Tray
@onready var _bowl: Node3D = $Kitchen/Bowl
@onready var _spoon: Node3D = $Kitchen/Bowl/Spoon
@onready var _cake: Cake = $Kitchen/CakeHolder/Cake
@onready var _cake_holder: Node3D = $Kitchen/CakeHolder  # careful_carry.gd
@onready var _spatula: Node3D = $Kitchen/Spatula
@onready var _cursor: Node3D = $Hand/Cursor
@onready var _portrait: FamilyPortrait = get_tree().get_first_node_in_group(&"family_portrait")
@onready var _their_door: Node3D = $House/Upstairs/Doors/BoxRoomDoor

var _idle := 0.0
var _hinted := false
var _arguing := false
var _stair_run := 0.0
var _creak_quiet := 0.0
var _lower := 0.0  # dB the voices drop by once they've heard him
var _upright_said := false
var _in_kitchen := false
var _pending: Array = []  # lines waiting to be said while he works
var _chatting := false
var _holds: Array[TwoBoneIK3D] = []  # his hands on what he carries
var _grip: Grip  # and their shape round it
var _hover: Node3D  # what his hand is over on the tray
var _egg: Node3D  # the egg in his hand
var _counter_lean: PostureFix
var _base_speed := 1.0
var _garden_id := 0  # bumped to stop Grandma's gardening loop


func _ready() -> void:
	Cast.dress(_player)
	Cast.younger(_eleanor)
	$Player/CameraPivot.position.y = 1.0  # an eight-year-old: the camera lower and closer
	$Player/CameraPivot/SpringArm3D.spring_length = 1.8
	_base_speed = _player.third_person_speed
	_hud.watch(_interactor)
	_portrait.set_dust(0.0)
	_portrait.set_colour(FamilyPortrait.Part.ELEANOR, 1.0)
	_portrait.set_colour(FamilyPortrait.Part.ARTHUR, 1.0)
	_portrait.use.mode = Interactable.Mode.PRESS
	_portrait.use.prompt = "Touch family portrait"
	_portrait.use.one_shot = false
	_portrait.use.enabled = true
	_portrait.use.interacted.connect(_on_portrait)
	$House/Doors/FrontDoor.locked = false
	$House/Doors/FrontDoor.set_open(1.0)
	$House/Doors/KitchenDoor.open_degrees = 165.0
	for door in ["LivingRoomDoor", "KitchenDoor"]:
		$House/Doors.get_node(door).set_open(1.0)
	$House/Upstairs/Doors/ChildsRoomDoor.set_open(1.0)
	_dress_their_room()
	_put_out_flames()
	# The family uses both chairs in August. Keep the hug and its approach clear of the fallen chair.
	$House/Kitchen/painted_wooden_chair_03.transform = Transform3D(Basis.IDENTITY, Vector3(3.9, 0, 2.05))
	$House/Kitchen/tea_set_01.queue_free()  # the table is clear for baking
	$Calendar/Month.text = "AUGUST"
	$Calendar/Day.text = "24"
	$Calendar/Weekday.text = "FRIDAY"
	$Calendar/Look.interacted.connect(func() -> void: _stage.say(CALENDAR))
	# their door is shut while they argue; he can only listen at it
	_their_door.get_node("LeafBody/Interactable").enabled = false
	$Upstairs/Listen.interacted.connect(func() -> void: if not _arguing: _stage.say(LISTEN))
	for who: Node3D in [_claire, _thomas]:
		who.visible = false
	_flower.visible = false
	_scissors.visible = false
	_pencil.visible = false
	_spatula.visible = false
	_cursor.visible = false
	_bowl.visible = false
	_cake_holder.visible = false
	$Kitchen/Plates.visible = false
	$Kitchen/Knife.visible = false
	_wire($Eleanor/Talk, _on_eleanor, false)
	_wire($Garden/Jar/Take, _on_jar_taken, false)
	_wire($Upstairs/Desk/Write, _on_write, false)
	_wire($Upstairs/Desk/Notebook, func() -> void: _stage.say(NOTEBOOK), true)
	_wire($Upstairs/NightstandArea/Leave, _on_leave, false)
	_wire($Upstairs/Note/Look, func() -> void: _stage.say(HANDWRITING), false)
	_wire($Upstairs/Bed/Sleep, _on_sleep, false)
	_wire($Claire/Talk, _on_claire, false)
	_wire($Claire/Pocket, func() -> void: _stage.say(KEPT), false)
	_wire($Kitchen/Wash, _on_wash, false)
	_wire($Kitchen/Tray/Bring, _on_tray, false)
	_wire($Kitchen/CakeHolder/Take, _on_cake_taken, false)
	_wire($Kitchen/Table/Set, _on_cake_set, false)
	_wire($Kitchen/Table/Look, func() -> void: _stage.say(REMEMBER), false)
	_wire($Thomas/Talk, func() -> void: _stage.say(CORNER), false)
	_wire($Upstairs/Desk/Letter, _on_letter, false)
	_wire($Upstairs/Desk/Drawer, _on_drawer, false)
	_wire($Upstairs/Drawings/Look, func() -> void: _stage.say(DRAWINGS), true)
	_jar.spilled.connect(_on_jar_spilled)
	_cake_holder.spilled.connect(func() -> void: $Sounds/Plate.play())
	_stage.stand(_eleanor, &"EleanorPots")
	_garden()
	_stage.stand(_player, &"ChildStart")
	_hud.set_fade_colour(Color(1.0, 0.97, 0.9))
	_hud.fade_from_black(2.4)
	await _stage.wait(1.2)
	_hud.set_fade_colour(Color.BLACK)
	_hud.caption("24 August 2001", 3.0)
	await _stage.wait(2.0)
	_argue()


func _wire(what: Interactable, to: Callable, on: bool) -> void:
	what.enabled = on
	what.interacted.connect(to)


## Mom and Dad's bedroom in 2001: the box room without its boxes, with their bed and her nightstand (in the scene,
## under Upstairs/TheirRoom).
func _dress_their_room() -> void:
	var room: Node3D = $House/Upstairs/BoxRoom
	for c in room.get_children():
		if c.name != &"Furniture":
			c.queue_free()
	room.get_node("Furniture/CSGCylinder3D").queue_free()  # the rolled rug


## It's daytime: no candle is lit. lamp.gd hides flame meshes, but the brass candleholders' flames are a surface of
## the candle mesh (a picture of a flame on black), so those surfaces are made invisible here.
func _put_out_flames() -> void:
	var out := StandardMaterial3D.new()
	out.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	out.albedo_color = Color(0, 0, 0, 0)
	for m: MeshInstance3D in $House.find_children("*", "MeshInstance3D", true, false):
		for i in m.mesh.get_surface_count() if m.mesh else 0:
			var mat := m.mesh.surface_get_material(i)
			if mat and "flame" in mat.resource_name.to_lower():
				m.set_surface_override_material(i, out)


func _process(delta: float) -> void:
	var p := _player.global_position
	if _arguing:
		_hear_argument(p, delta)
	if beat == Beat.HIDE and p.x < -1.7 and p.y > 2.5:  # in his own room
		_peek()
	if beat == Beat.MORNING and not _in_kitchen and p.x > 1.7 and p.z > 0.2 and p.y < 1.0:
		_in_kitchen = true
		_good_morning()
	if beat == Beat.RUN and p.distance_to(_thomas.global_position) < 1.0:
		_reach_dad()
	# a nudge if he's stuck
	var stuck: bool = (beat in [Beat.FLOWER, Beat.CARRY, Beat.LETTER, Beat.DRAWER] and not _player.input_locked) \
		or (beat == Beat.STIR and not _chatting and not (_gesture.held and _gesture.speed > 0.2))
	_idle = _idle + delta if stuck else 0.0
	if _idle > HINT_AFTER and not _hinted:
		_hinted = true
		_stage.say({Beat.FLOWER: HINT_FLOWER, Beat.CARRY: HINT_BOOK, Beat.STIR: HINT_STIR, Beat.LETTER: HINT_PAPER,
			Beat.DRAWER: HINT_DRAWER}[beat])


# ---- S11: upstairs voices ----

## Their argument, behind the door. No press: it plays as he comes into the hall, and how well he hears it is up
## to him (_hear_argument).
func _argue() -> void:
	_arguing = true
	var bus := AudioServer.get_bus_index(&"Muffled")
	if bus < 0:
		bus = AudioServer.bus_count
		AudioServer.add_bus(bus)
		AudioServer.set_bus_name(bus, &"Muffled")
		AudioServer.set_bus_send(bus, &"Dialogue")
		AudioServer.add_bus_effect(bus, AudioEffectLowPassFilter.new())
	_stage.bus = &"Muffled"
	for text: String in ARGUMENT:
		await _stage.line(text)
	_arguing = false
	_stage.hush = false
	_stage.bus = &"Dialogue"
	AudioServer.set_bus_volume_db(bus, 0.0)
	await _stage.wait(1.6)  # a silence; footsteps move away inside
	for text: String in AFTER_ARGUMENT:
		await _stage.line(text)
	beat = Beat.FLOWER
	_idle = 0.0
	$Eleanor/Talk.enabled = true
	_hud.set_objective("Find something for Mom")


## Muffled from downstairs, clearer the higher he is. A hurried climb makes a tread creak: they stop, then go on lower.
func _hear_argument(p: Vector3, delta: float) -> void:
	var near := clampf(p.y / 3.0, 0.0, 1.0)
	var bus := AudioServer.get_bus_index(&"Muffled")
	var filter := AudioServer.get_bus_effect(bus, 0) as AudioEffectLowPassFilter
	filter.cutoff_hz = lerpf(1100.0, 9000.0, near * near)  # muffled, but still plainly two people talking
	AudioServer.set_bus_volume_db(bus, lerpf(-9.0, -2.0, near) - _lower)
	var on_stairs := p.y > 0.25 and p.y < 2.85 and p.x < -0.3
	var moving := Vector2(_player.get_real_velocity().x, _player.get_real_velocity().z).length()
	_stair_run = _stair_run + delta if (on_stairs and moving > 0.5) else 0.0
	_creak_quiet -= delta
	if _stair_run > HURRY and _creak_quiet <= 0.0:
		_stair_run = 0.0
		_creak_quiet = 6.0
		_hush()


func _hush() -> void:
	$Sounds/Creak.play()
	_stage.hush = true
	await _stage.wait(HUSH)
	_lower = 7.0
	_stage.hush = false


func _on_eleanor() -> void:
	if beat != Beat.FLOWER:
		if beat >= Beat.NOTE and beat < Beat.MORNING:
			_stage.say(UPRIGHT)
		return
	beat = Beat.CUT
	_hud.set_objective("")
	_cutscene(true)
	_garden_id += 1
	_stage.play(_eleanor, &"Idle", &"")
	await _stage.walk(_player, [&"DannyCut"], 1.0)
	_stage.face(_player, _eleanor.global_position, 0.4)
	_stage.face(_eleanor, _player.global_position, 0.6)
	for text: String in ASK_FLOWER:
		await _stage.line(text)
	await _stage.wait(1.0)  # she studies him a moment, then chooses a stem
	_stage.play(_eleanor, &"Interact", &"Idle")
	await _stage.wait(1.6)
	_flower.visible = true
	var out := _stage.reach(_eleanor, "Right", $Marks/StemHeld, $Marks/StemElbow, 0.8)
	var grip := HandGrip.on(_eleanor, "Right")
	var rig := grip.get_skeleton()
	var pinch_stem := func() -> void:
		var thumb := Hug.bone_at(rig, "RightThumbDistal")
		var finger := Hug.bone_at(rig, "RightIndexIntermediate")
		_flower.global_position = thumb.lerp(finger, 0.5) - Vector3.UP * 0.09
	rig.skeleton_updated.connect(pinch_stem)
	pinch_stem.call()
	await _stage.line(THIS_ONE)
	while out.influence < 0.999:
		await get_tree().process_frame
	await rig.skeleton_updated
	var stem := _flower.global_position
	var frame_left := Vector3(-0.73, 0, 0.65) * 0.14
	_tool_shot(stem + Vector3(0.58, 0.57, 0.65) + frame_left, stem + Vector3.UP * 0.10 + frame_left, 34.0)
	_scissors.global_basis = Basis.looking_at(Vector3(-0.74, 0.05, -0.67), Vector3.UP)
	_set_scissors(0.0)
	_scissors.visible = true
	_gesture.start()
	_hud.show_prompt(true, "Hold and drag to snip the stem")
	var cut := 0.0
	var full_pull := false
	while cut < 1.0:
		await get_tree().process_frame
		var squeeze := clampf(_gesture.pull.length() / 0.25, 0.0, 1.0) if _gesture.held else 0.0
		full_pull = full_pull or squeeze >= 1.0
		cut = move_toward(cut, 1.0 if full_pull else squeeze, get_process_delta_time() * 7.0)
		_set_scissors(cut)
	$Sounds/Snip.play()
	_gesture.stop()
	_hud.show_prompt(false)
	var tip: Node3D = _flower.get_node("StemTip")
	tip.reparent($Garden)
	var follow := create_tween().set_parallel()
	follow.tween_property(tip, "position:y", tip.position.y - 0.48, 0.32).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	follow.tween_property(tip, "rotation:z", 1.1, 0.32)
	follow.tween_property(_scissors, "global_position", _scissors.global_position + _scissors.global_basis.z * 0.12, 0.35).set_trans(Tween.TRANS_SINE)
	await follow.finished
	tip.queue_free()
	_scissors.visible = false
	_stage.release(out, 0.6)
	_stage.release(grip, 0.45)
	rig.skeleton_updated.disconnect(pinch_stem)
	_flower.carry(_body)
	_shot_end()
	_cutscene(false)
	beat = Beat.JAR
	$Garden/Jar/Take.enabled = true
	_garden()


func _set_scissors(squeeze: float) -> void:
	# The stalk stays between the edges, midway along the blades. The hinge
	# advances a little as the handles close, then the two blades pass each other.
	var closed := smoothstep(0.0, 1.0, squeeze)
	_scissors.global_position = _flower.global_position + _scissors.global_basis.z * lerpf(0.072, 0.050, closed)
	var opening := lerpf(0.46, -0.035, closed)
	_scissors.get_node("BladeA").rotation.y = opening
	_scissors.get_node("BladeB").rotation.y = -opening


## The flower goes in the jar and he carries both, carefully.
func _on_jar_taken() -> void:
	$Garden/Jar/Take.enabled = false
	beat = Beat.NOTE
	_flower.drop()
	_flower.reparent(_jar, false)
	_flower.transform = Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 0.55), Vector3(0, 0.01, 0))  # cut short for a jar
	_pick_up(_jar)
	# their room is empty now: the door opens
	$Upstairs/Listen.enabled = false
	_their_door.get_node("LeafBody/Interactable").enabled = true
	$Upstairs/Desk/Write.enabled = true
	for text: String in FIRST_POT:
		await _stage.line(text)


func _on_jar_spilled() -> void:
	$Sounds/Slosh.play()
	($Garden/Jar/Drips as CPUParticles3D).restart()
	if not _upright_said and _player.global_position.distance_to(_eleanor.global_position) < 9.0 and _player.global_position.z > 6.0:
		_upright_said = true
		_stage.say(UPRIGHT)


# ---- S12: Mrs. Wife ----

## He traces the faint words with the pencil; the line is his own.
func _on_write() -> void:
	$Upstairs/Desk/Write.enabled = false
	beat = Beat.WRITING
	_cutscene(true)
	_put_down(_jar, _stage.mark(&"JarOnDesk").global_transform)
	await _stage.walk(_player, [&"DannyDesk"], 1.0)
	_stage.face(_player, _note.global_position, 0.4)
	await _stage.line(SMILE)
	_tool_shot(_note.global_position + Vector3(0, 0.5, 0.0), _note.global_position, 36.0, Vector3.FORWARD)
	_pencil.visible = true
	_gesture.start(Vector2(0.2, 0.2))
	_gesture.stretch.y = _ink.size.x / _ink.size.y  # the page is wider than deep: the pencil goes as far down as across
	var quick := _gesture.sensitivity
	_gesture.sensitivity = quick * 0.6  # a pencil is finer work than a spoon
	_hud.show_prompt(true, "Hold E or the mouse button: write over the words")
	var prompted := true
	var done := false
	while not done:
		await get_tree().process_frame
		_pencil.global_position = _ink.point(_gesture.hand)  # the pencil's point is its origin: the line starts under it
		if _gesture.held:
			if prompted:
				prompted = false
				_hud.show_prompt(false)  # it sits over the middle line
			_ink.stroke(_gesture.hand)
			_loop($Sounds/Pencil, _gesture.speed > 0.05)
		else:
			_ink.lift()
			_loop($Sounds/Pencil, false)
			done = NOTE_LINES.all(func(band: Rect2) -> bool: return _ink.columns(band) >= TRACED)
	_loop($Sounds/Pencil, false)
	_gesture.stop()
	_gesture.sensitivity = quick
	_hud.show_prompt(false)
	_pencil.visible = false
	for words: Label3D in $Upstairs/Note/Guide.get_children():
		create_tween().tween_property(words, "modulate:a", 0.0, 1.2)  # only his own line is left
	await _stage.wait(1.0)
	_shot_end()
	await _stage.line(ENOUGH)
	# the flower and the note together, as one thing to carry
	$Sounds/Paper.play()
	_note.reparent(_jar, false)
	_note.transform = Transform3D(Basis(Vector3.RIGHT, deg_to_rad(80.0)), Vector3(0, 0.1, 0.05)).scaled_local(Vector3.ONE * 0.6)
	_pick_up(_jar)
	_cutscene(false)
	beat = Beat.CARRY
	_idle = 0.0
	_hinted = false
	$Upstairs/NightstandArea/Leave.enabled = true


## He puts the jar where he likes on her nightstand (the mouse moves it, E sets it down); the note leans against it.
func _on_leave() -> void:
	$Upstairs/NightstandArea/Leave.enabled = false
	beat = Beat.PLACING
	_cutscene(true)
	await _stage.walk(_player, [&"DannyNightstand"], 1.0)
	_stage.face(_player, _nightstand.global_position, 0.3)
	_jar.drop()
	_shot(_nightstand.global_position + Vector3(-0.85, 0.7, 0.0), _nightstand.global_position, 40.0)
	_gesture.start()
	_hud.show_prompt(true, "Move it where you like, then set it down")
	while not _gesture.just_pressed:
		await get_tree().process_frame
		_jar.global_transform = Transform3D(Basis.IDENTITY, _on_area(_nightstand, Vector2(0.36, 0.2)) + Vector3(0, 0.03, 0))
	_gesture.stop()
	_hud.show_prompt(false)
	_let_go()
	_jar.global_position.y = _nightstand.global_position.y
	$Sounds/Plate.play()
	# the note against it, facing the room
	_note.reparent($Upstairs)
	_note.global_transform = Transform3D(Basis(Vector3.UP, -PI / 2.0) * Basis(Vector3.RIGHT, deg_to_rad(72.0)),
		_jar.global_position + Vector3(-0.07, 0.085, 0.0)).scaled_local(Vector3.ONE * 0.6)
	$Sounds/Paper.play()
	await _stage.wait(1.4)  # no hurry: he can look at it
	for text: String in KNOW:
		await _stage.line(text)
	_shot_end()
	_cutscene(false)
	$Upstairs/Note/Look.enabled = true
	# her footsteps on the stairs: she waits at the top until he's out of sight, in his own room
	beat = Beat.HIDE
	_hud.set_objective("Mom's coming upstairs. Get to your room.")
	_claire.visible = true
	_stage.stand(_claire, &"HallFoot")
	_stage.walk(_claire, [&"StairTop"], 0.75)


## From his own doorway, through the gap: she finds the note.
func _peek() -> void:
	beat = Beat.PEEK
	_hud.set_objective("")
	_cutscene(true)
	_hud.set_letterbox(true, 1.0)
	$House/Upstairs/Doors/ChildsRoomDoor.set_open(0.2)
	_their_door.set_open(1.0)
	_stage.stand(_player, &"DannyPeek")
	_shot(_stage.mark(&"PeekEye").global_position, _nightstand.global_position + Vector3(-0.5, 0.45, 0), 21.0)
	while _claire.global_position.distance_to(_stage.mark(&"StairTop").global_position) > 0.1:
		await get_tree().process_frame
	await _stage.walk(_claire, [&"LandingTurn", &"LandingDoor", &"TheirRoomIn", &"ByNightstand"], 0.8)
	_stage.face(_claire, _note.global_position, 0.5)
	await _stage.wait(1.0)
	var take := _stage.reach(_claire, "Right", _note, $Marks/PeekElbow, 0.7)  # she picks it up and reads
	await _stage.wait(1.4)
	_stage.face(_claire, _stage.mark(&"TheirRoomIn").global_position, 0.8)
	await _stage.line(MRS_WIFE)
	await _stage.wait(1.6)  # a small, surprised laugh; she puts it back carefully
	_stage.release(take, 0.8)
	await _stage.wait(1.2)
	_hud.set_letterbox(false, 0.8)
	_shot_end()
	_cutscene(false)
	beat = Beat.BED
	_hud.set_objective("Go to bed")
	$Upstairs/Bed/Sleep.enabled = true


func _on_sleep() -> void:
	$Upstairs/Bed/Sleep.enabled = false
	_hud.set_objective("")
	_cutscene(true)
	_hud.fade_to_black(1.5)
	await _stage.wait(2.2)
	# the next morning: Mom at the counter, the note in her apron pocket, Dad at work
	$Calendar/Day.text = "25"
	$Calendar/Weekday.text = "SATURDAY"
	$Upstairs/Note/Look.enabled = false
	_note.reparent($Claire, false)
	_note.transform = Transform3D(Basis(Vector3.RIGHT, deg_to_rad(84.0)), Vector3(0.17, 0.86, -0.1)).scaled_local(Vector3.ONE * 0.22)
	_stage.stand(_claire, &"ClaireCounter")
	_stage.play(_claire, &"Idle", &"")
	_stage.stand(_player, &"DannyBedside")
	$House/Upstairs/Doors/ChildsRoomDoor.set_open(1.0)
	_hud.caption("The next morning", 3.0)
	await _stage.wait(3.4)
	$Sounds/Plate.play()  # a spoon touches a cup
	_hud.fade_from_black(2.0)
	_cutscene(false)
	beat = Beat.MORNING


# ---- S13: the cake ----

func _good_morning() -> void:
	await _stage.line(NO_SHOUTING)
	_stage.face(_claire, _player.global_position, 0.8)
	await _stage.line(SLEEPYHEAD)
	beat = Beat.ASK
	$Claire/Talk.prompt = "Ask Mom to bake a cake"
	$Claire/Talk.enabled = true


func _on_claire() -> void:
	if beat != Beat.ASK:
		return
	$Claire/Talk.enabled = false
	_cutscene(true)
	_stage.face(_player, _claire.global_position, 0.4)
	for text: String in ASK_CAKE:
		await _stage.line(text)
	_bowl.visible = true
	$Claire/Pocket.enabled = true
	_cutscene(false)
	beat = Beat.WASH
	$Kitchen/Wash.enabled = true


func _on_wash() -> void:
	$Kitchen/Wash.enabled = false
	_cutscene(true)
	$Sounds/Wash.play()
	await _stage.wait(1.8)
	_stage.face(_claire, _player.global_position, 0.5)
	await _stage.line(TRAY)
	_cutscene(false)
	beat = Beat.TRAY
	$Kitchen/Tray/Bring.enabled = true


## He brings the tray to the counter, and the baking starts: the view goes to the counter and the mouse moves his hand.
func _on_tray() -> void:
	$Kitchen/Tray/Bring.enabled = false
	_cutscene(true)
	_pick_up(_tray, true)
	await _stage.walk(_player, [&"DannyCounter"], 1.0)
	_stage.face(_player, _counter.global_position, 0.3)
	_put_down(_tray, _stage.mark(&"TrayOnCounter").global_transform)
	$Sounds/Plate.play()
	_stage.face(_claire, _tray.global_position.lerp(_bowl.global_position, 0.35), 0.5)
	_counter_lean = PostureFix.new()
	_counter_lean.shoulder_amount = 0.0
	_counter_lean.waist_forward_deg = 16.0
	_counter_lean.neck_counterbalance = 0.3
	_counter_lean.influence = 0.0
	_claire.find_child("GeneralSkeleton", true, false).add_child(_counter_lean)
	create_tween().set_trans(Tween.TRANS_SINE).tween_property(_counter_lean, "influence", 1.0, 0.5)
	await _step_to(&"DannyStool")  # the counter is as high as his shoulders: up on his stool, he can reach the bowl
	beat = Beat.HAND
	_tool_shot(_counter.global_position + Vector3(-0.24, 1.08, 0.1), _counter.global_position + Vector3(0, 0.05, 0.05), 44.0)
	_cursor.visible = true
	_gesture.start(Vector2(0.4, 0.6))
	for ask: Array in ASKS:
		await _hand_over(ask[0], ask[1])
	while _chatting:
		await get_tree().process_frame
	await _stir()
	await _bake()
	await _ice()


## She asks for one thing; he hands things over until it's the right one (the wrong jar just goes back).
func _hand_over(what: String, say: Array) -> void:
	_hud.set_objective("Mom needs the %s" % ("flour" if what == "Flour" else ("sugar" if what == "Sugar" else "eggs")))
	while true:
		_hud.show_prompt(true, "Hand it to her")
		_cursor.show()
		var picked: Node3D = await _pick()
		_hud.show_prompt(false)
		_cursor.hide()
		if not picked.name.begins_with(what):
			await _put_back(picked)
			continue
		if what == "Egg":
			await _crack(picked)
		else:
			await _pour(picked)
		break
	_hud.show_prompt(false)
	_chatter(say)


## Waits for E with his hand over something on the tray, and returns it.
func _pick() -> Node3D:
	while true:
		await get_tree().process_frame
		var at := _on_area(_counter, Vector2(0.95, 0.5))
		var over: Node3D = null
		for item: Node3D in _tray.get_node("Things").get_children():
			if item.visible and Vector2(item.global_position.x - at.x, item.global_position.z - at.z).length() < 0.07:
				over = item
		if over != _hover:
			if _hover:
				Highlight.set_on(_hover, 0.0)
			_hover = over
			if _hover:
				Highlight.set_on(_hover, 0.6)
		if _hover and _gesture.just_pressed:
			Highlight.set_on(_hover, 0.0)
			var got := _hover
			_hover = null
			return got
	return null


class CounterHand extends Marker3D:
	var reach: TwoBoneIK3D
	var grip: HandGrip

	func open() -> Tween:
		var tween := create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		tween.tween_property(grip, "influence", 0.0, 0.22)
		tween.tween_property(reach, "influence", 0.0, 0.32).set_delay(0.07)
		tween.tween_callback(grip.queue_free).set_delay(0.40)
		tween.tween_callback(reach.queue_free).set_delay(0.40)
		return tween


## Attach the wrist frame to the prop. The fingers settle before the prop starts
## moving and follow its rotation all the way back to the counter.
func _reach_at_counter(prop: Node3D, offset: Vector3, along: Vector3, palm: Vector3, curl: Vector3) -> CounterHand:
	var hand := CounterHand.new()
	hand.name = "MomsHand"
	prop.add_child(hand)
	along = along.normalized()
	palm = palm.slide(along).normalized()
	hand.global_transform = Transform3D(Basis(along.cross(palm), along, palm), prop.global_position + offset)
	hand.reach = _stage.reach(_claire, "Right", hand, $Marks/ClaireElbowRight)
	hand.reach.influence = 0.0
	hand.grip = HandGrip.on(_claire, "Right", hand, false, curl)
	hand.grip.influence = 0.0
	var tween := create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(hand.reach, "influence", 1.0, 0.44)
	tween.tween_property(hand.grip, "influence", 1.0, 0.35).set_delay(0.12)
	return hand


func _hold_ingredient(item: Node3D) -> CounterHand:
	var hand: CounterHand
	if item is CSGSphere3D:
		hand = _reach_at_counter(item, Vector3(-0.067, 0.105, 0.010), Vector3(0.44, -0.88, 0.12),
			Vector3.DOWN, Vector3(55, 70, 40))
		hand.grip.shape_finger("Right", "Index", Vector3(32, 48, 22))
	else:
		hand = _reach_at_counter(item, Vector3(-0.071, 0.095, 0.049), Vector3(1.0, -0.10, 0.08),
			Vector3(0.1, -0.10, -1), Vector3(21, 42, 29))
	await _stage.wait(0.50)
	return hand


func _put_back(item: Node3D) -> void:
	var home := item.global_position
	var hand := await _hold_ingredient(item)
	var move := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	move.tween_property(item, "global_position", home + Vector3(-0.035, 0.105, 0.012), 0.30)
	move.tween_interval(0.22)
	move.tween_property(item, "global_position", home, 0.32)
	await move.finished
	$Sounds/Plate.play()
	await hand.open().finished
	hand.queue_free()


func _pour(jar: Node3D) -> void:
	var home := jar.global_transform
	var hand := await _hold_ingredient(jar)
	var over := _bowl.global_position + Vector3(-0.025, 0.23, -0.070)
	var tilted := Transform3D(home.basis.rotated(Vector3.RIGHT, deg_to_rad(108.0)), over)
	var move := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	move.tween_property(jar, "global_position", home.origin + Vector3(-0.015, 0.12, 0.0), 0.28)
	move.tween_property(jar, "global_position", over, 0.42)
	move.tween_property(jar, "global_transform", tilted, 0.38)
	move.tween_callback($Sounds/Pour.play)
	var batter: Node3D = _bowl.get_node("Batter")
	move.tween_callback(batter.show)
	move.tween_property(batter, "position:y", batter.position.y + 0.012, 0.52)
	move.tween_callback(_bowl.get_node("Lumps").show)
	move.tween_property(jar, "global_transform", Transform3D(home.basis, over), 0.35)
	move.tween_property(jar, "global_position", home.origin + Vector3.UP * 0.11, 0.4)
	move.tween_property(jar, "global_position", home.origin, 0.25)
	await move.finished
	await hand.open().finished
	hand.queue_free()


## The egg in his hand: hold E and flick down on the rim. Too gentle is only a tap; too hard and she fishes out shell.
func _crack(egg: Node3D) -> void:
	_egg = egg
	# The click that chose the egg, and the mouse movement that reached it, are over.
	_gesture.start(_gesture.hand)
	_hud.show_prompt(true, "Hold and flick down: crack it on the rim")
	var picked_up := egg.global_position
	var lift := 0.0
	while true:
		await get_tree().process_frame
		var angle := lerpf(-0.65, 0.75, _gesture.hand.x)
		var rim := _bowl.global_position + Vector3(-cos(angle) * 0.134, 0.126, sin(angle) * 0.134)
		var above := rim + Vector3.UP * lerpf(0.115, 0.015, _gesture.hand.y)
		lift = minf(lift + get_process_delta_time() / 0.28, 1.0)
		egg.global_position = picked_up.lerp(above, smoothstep(0.0, 1.0, lift))
		if not _gesture.held and _gesture.peak_down > 0.0:
			var hit := _gesture.peak_down
			_gesture.reset()
			if hit < CRACK:
				continue
			var tap := create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			tap.tween_property(egg, "global_position", rim, 0.09)
			await tap.finished
			$Sounds/Egg.play()
			egg.visible = false
			_hud.show_prompt(false)
			_hud.set_objective("")
			var yolks: Node3D = _bowl.get_node("Yolks")
			(yolks.get_child(1 if (yolks.get_child(0) as Node3D).visible else 0) as Node3D).visible = true
			if hit > HARD:
				await _remove_shell(egg)
			break
	_egg = null


## Pinch the shell at the surface and set it down on the tray before letting go.
func _remove_shell(egg: Node3D) -> void:
	var shell: Node3D = _bowl.get_node("Shell")
	var home := shell.global_transform
	shell.show()
	var fingers := Vector3(0.44, -0.88, 0.12).normalized()
	var hand := _reach_at_counter(shell, Vector3(-0.047, 0.118, 0.032), fingers, Vector3.DOWN, Vector3(55, 70, 40))
	hand.grip.shape_finger("Right", "Index", Vector3(48, 52, 27))
	await _stage.wait(0.52)
	var discard := _tray.to_global(Vector3(-0.06 if egg.name == &"Egg1" else 0.06, 0.020, 0.105))
	var lift := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	lift.tween_property(shell, "global_position", home.origin + Vector3.UP * 0.14, 0.3)
	lift.tween_property(shell, "global_position", discard + Vector3.UP * 0.08, 0.40)
	lift.tween_property(shell, "global_position", discard, 0.26)
	await lift.finished
	await hand.open().finished
	shell.remove_child(hand)
	hand.queue_free()
	var chip := shell.duplicate() as Node3D
	_tray.add_child(chip)
	chip.global_transform = shell.global_transform
	shell.hide()
	shell.global_transform = home


## Lines waiting their turn while he keeps working.
func _chatter(lines: Array) -> void:
	_pending.append_array(lines)
	if _chatting:
		return
	_chatting = true
	while not _pending.is_empty():
		await _stage.line(_pending.pop_front())
	_chatting = false


## Circles with the mouse; the batter goes from lumpy to smooth. Each line waits for a few turns: if he stops, so
## does she.
func _stir() -> void:
	beat = Beat.STIR
	_idle = 0.0
	_hinted = false
	_shot_to(_bowl.global_position + Vector3(-0.12, 0.8, 0.0), _bowl.global_position + Vector3(0.02, 0.05, 0), 42.0, 1.2)  # down into the bowl
	_hud.set_objective("Stir")
	_hud.show_prompt(true, "Hold and stir in circles")
	_cursor.hide()
	_spoon.visible = true
	var lumps: Node3D = _bowl.get_node("Lumps")
	# Mom keeps the bowl steady while the player moves the spoon.
	var rim: Marker3D = _bowl.get_node("RimNear")
	var holding := _reach_at_counter(rim, Vector3.ZERO, Vector3(0.58, -0.10, -0.81), Vector3(0.81, 0, 0.58), Vector3(14, 35, 22))
	_gesture.reset()
	var said := 0
	var next := TURNS_PER_LINE
	var total := TURNS_PER_LINE * (STIRRING.size() + 1)
	var was_chatting := false
	while said < STIRRING.size() or _chatting or _gesture.turns < next:
		await get_tree().process_frame
		var a := _gesture.angle
		# the bowl of the spoon goes round wide, his hand round small above it: the handle leans back to him
		var ring := Vector3(cos(a), 0.0, sin(a))
		var low := ring * 0.065 + Vector3(0, 0.06, 0)
		var held := ring * 0.03 + Vector3(-0.09, 0.225, 0.02)
		_spoon.transform = Transform3D(Basis(Quaternion(Vector3.UP, (held - low).normalized())), low)
		_loop($Sounds/Stir, _gesture.held and _gesture.speed > 0.15)
		lumps.scale = Vector3.ONE * (1.0 - clampf(_gesture.turns / total, 0.0, 1.0))
		if was_chatting and not _chatting:
			next = _gesture.turns + TURNS_PER_LINE  # the turns for the next line count from the end of this one
		was_chatting = _chatting
		if not _chatting and said < STIRRING.size() and _gesture.turns >= next:
			var text: String = STIRRING[said]
			said += 1
			_chatter([text])
			was_chatting = true
	_loop($Sounds/Stir, false)
	lumps.visible = false
	await holding.open().finished
	holding.queue_free()
	_hud.set_objective("")
	_hud.show_prompt(false)


## A step up onto his stool at the counter, or back down to the floor (he is in a cutscene: nothing pulls him down).
func _step_to(mark: StringName) -> void:
	var t := create_tween().set_trans(Tween.TRANS_SINE)
	t.tween_property(_player, "global_position", _stage.mark(mark).global_position, 0.6)
	await t.finished


## She pours it into the tin and sees to the oven: a short cut, no waiting.
func _bake() -> void:
	_gesture.stop()
	await _stage.wait(1.0)  # a small smile between them
	_hud.fade_to_black(1.0)
	await _stage.wait(1.6)
	_bowl.visible = false
	_tray.visible = false
	_cake_holder.visible = true
	$Sounds/Plate.play()
	await _stage.wait(1.2)
	_hud.fade_from_black(1.2)


## He spreads the icing; what's bare when she looks is the bit he missed, and it stays.
func _ice() -> void:
	beat = Beat.ICING
	var icing := _cake.icing
	_tool_shot(_cake.global_position + Vector3(-0.12, 0.8, 0.0), _cake.global_position + Vector3(0.02, 0.05, 0), 42.0)
	_hud.set_objective("Spread the icing")
	_hud.show_prompt(true, "Hold and spread")
	_spatula.visible = true
	_gesture.start()
	while icing.coverage() < ICED:
		await get_tree().process_frame
		var at := icing.point(_gesture.hand)
		_spatula.global_position = at
		if _gesture.held:
			icing.stroke(_gesture.hand)
		else:
			icing.lift()
		_loop($Sounds/Icing, _gesture.held and _gesture.speed > 0.05)
	_loop($Sounds/Icing, false)
	icing.lift()
	_gesture.stop()
	_hud.set_objective("")
	_hud.show_prompt(false)
	$Marks/Missed.global_position = icing.point(icing.barest())
	var along := Vector3(0.85, -0.48, 0.20).normalized()
	var palm := Vector3.DOWN.slide(along).normalized()
	var fingertip := Basis(along.cross(palm), along, palm) * Vector3(0.023, 0.159, 0.012)
	var point := _reach_at_counter($Marks/Missed, Vector3.UP * 0.010 - fingertip, along, palm, Vector3(35, 55, 25))
	point.grip.shape_finger("Right", "Index", Vector3(2, 4, 5))
	await _stage.wait(0.60)
	for text: String in MISSED:
		await _stage.line(text)
		if text == MISSED[0]:
			await _stage.wait(0.12)
			await point.open().finished
			point.queue_free()
	_spatula.visible = false
	_stage.release(_counter_lean, 0.5)
	_shot_end()
	await _step_to(&"DannyCounter")  # down off the stool
	_cutscene(false)
	beat = Beat.CAKE
	_hud.set_objective("Set the cake on the table")
	$Kitchen/CakeHolder/Take.enabled = true


func _on_cake_taken() -> void:
	$Kitchen/CakeHolder/Take.enabled = false
	beat = Beat.TABLE
	_pick_up(_cake_holder, true)
	$Kitchen/Table/Set.enabled = true


func _on_cake_set() -> void:
	$Kitchen/Table/Set.enabled = false
	_hud.set_objective("")
	_cutscene(true)
	_put_down(_cake_holder, _stage.mark(&"CakeOnTable").global_transform)
	$Sounds/Plate.play()
	await _stage.wait(1.2)
	_afternoon()


# ---- S14: a chair at the table ----

func _afternoon() -> void:
	_hud.fade_to_black(1.2)
	await _stage.wait(1.6)
	_hud.caption("Later that afternoon", 3.0)
	_stage.stand(_claire, &"ClaireAfternoon")
	_stage.stand(_player, &"DannyAfternoon")
	_thomas.visible = true
	_stage.stand(_thomas, &"ThomasDoor")
	$Kitchen/Plates.visible = true
	await _stage.wait(3.2)
	_hud.fade_from_black(1.6)
	$Sounds/Keys.play()  # Dad's key in the door
	await _stage.wait(1.4)
	$Sounds/Door.play()
	await _stage.wait(0.8)
	await _stage.line(HELLO)
	_cutscene(false)
	# he really runs to him: the hug starts when he gets there
	beat = Beat.RUN
	_player.third_person_speed = RUN_SPEED
	_hud.set_objective("Run to Dad")


func _reach_dad() -> void:
	beat = Beat.TALK
	_player.third_person_speed = _base_speed
	_hud.set_objective("")
	_cutscene(true)
	var toward := (_thomas.global_position - _player.global_position).slide(Vector3.UP).normalized()
	if toward.is_zero_approx():
		toward = Vector3.BACK
	var side := toward.cross(Vector3.UP)
	_settle_hug_idle(_thomas)
	_stage.face(_thomas, _thomas.global_position - toward, 0.35)
	HugKneel.blend(_stage, _thomas, 0.64, 0.85)
	var mid := _thomas.global_position + Vector3.UP * 0.91
	_shot(_stage.mark(&"DoorHugCamera").global_position, mid, 45.0)
	_hud.set_letterbox(true, 0.65)
	var contact := _thomas.global_position - toward * 0.342 + side * 0.005
	var postures := _embrace_posture(_thomas, contact, 20.0)
	# He gathers his hands to his chest before his last step past Dad's knees.
	var gather := _welcome_arms(_body)
	await _stage.walk(_player, [contact - toward * 0.16], 1.45)
	await _stage.turn(_stage.facing(_player), atan2(-toward.x, -toward.z), 0.22).finished
	_settle_hug_idle($Player/Body)
	postures.append_array(_embrace_posture(_body, _thomas.global_position + side * 0.25, 17.0))
	await _stage.wait(0.60)
	var arms: Array[Hug.Arm] = [
		_doorway_arm("Right", toward, Vector3(0.118, 0.058, -0.198)),
		_doorway_arm("Left", toward, Vector3(0.109, 0.027, -0.194)),
		Hug.wrap_arm(_stage, _thomas, _body, "Right", -toward, "Head", Vector3(0.139, 0.014, 0.083), 0.88, 0.9, Vector3(0.93, -0.47, 0.54)),
		Hug.wrap_arm(_stage, _thomas, _body, "Left", -toward, "Spine", Vector3(0.160, 0.110, 0.086), 0.34, 0.9, Vector3(1.16, -0.62, 0.77)),
	]
	arms[3].enter_after(0.22)
	_stage.release(gather, 0.75)
	# His fingers curve over the back of Danny's hair.
	arms[2].grip.wrist_limit = deg_to_rad(76.0)
	var across := (side + Vector3.UP * 0.37 + toward * 0.63).normalized()
	var against := (toward + side * 0.2).slide(across).normalized().rotated(across, deg_to_rad(11.0))
	arms[2].hand.global_basis = Basis(across.cross(against), across, against)
	var lean_in := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	lean_in.tween_interval(0.23)
	lean_in.tween_property(_player, "global_position", contact, 0.50)
	for text: String in DAD:
		await _stage.line(text)
	$House/Doors/KitchenDoor.set_open(1.0)
	await _stage.walk(_claire, [&"CounterEnd", &"NorthAisle", &"NearDoor", &"ClaireDoorway"], 0.9)
	await _stage.line(HELP[0])
	var open := create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	for i in 2:
		var arm := arms[i]
		var outside := side * (1.0 if i == 0 else -1.0)
		var low_elbow := _player.global_position + outside * 0.025 + Vector3.UP * 0.48 + toward * 0.095
		open.tween_property(arm.elbow, "position", arm.shoulder.to_local(low_elbow), 0.28)
		var lower := arm.hand.global_position - toward * 0.035 - Vector3.UP * 0.16
		var withdraw := lower - toward * 0.08 - Vector3.UP * 0.08
		open.tween_property(arm.hand, "position", arm.to_local(lower), 0.28)
		open.tween_property(arm.hand, "position", arm.to_local(withdraw), 0.28).from(arm.to_local(lower)).set_delay(0.28)
	for i in [2, 3]:
		var arm := arms[i]
		var outside := arm.hand.global_position + side * (-0.17 if i == 2 else 0.17)
		if i == 3:
			outside -= toward * 0.095 + Vector3.UP * 0.065
		open.tween_property(arm.hand, "position", arm.to_local(outside), 0.46).set_delay(0.35)
	await open.finished
	var step_back := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	step_back.tween_property(_player, "global_position", contact - toward * 0.33, 0.62)
	await Hug.release(_stage, arms).finished
	for pose in postures:
		_stage.release(pose, 0.7)
	await HugKneel.blend(_stage, _thomas, 0.0, 0.8).finished
	(_thomas.get_node("AnimationPlayer") as AnimationPlayer).play(&"Idle", 0.45)
	($Player/Body/AnimationPlayer as AnimationPlayer).stop(true)
	($Player/Body/AnimationTree as AnimationTree).active = true
	_shot_end()
	_hud.set_letterbox(false, 0.7)
	for text: String in HELP.slice(1):
		await _stage.line(text)
	# to the table: he hangs up his coat and, instead of going back out, pulls out a chair
	await _walk_together([
		[_claire, [&"InsideTurn", &"ChairAisle", &"ClaireTalk"], 0.9],
		[_player, [&"HallCorner", &"HallDoor", &"InsideTurn", &"ChairAisle", &"DannyTalk"], 1.2],
		[_thomas, [&"HallCorner", &"HallDoor", &"InsideTurn", &"ChairAisle", &"PastChair", &"ThomasTalk"], 0.9],
	])
	await _stage.wait(1.2)
	$Sounds/Chair.play()
	_stage.face(_thomas, _claire.global_position, 0.6)
	_stage.face(_claire, _thomas.global_position, 0.6)
	for text: String in UNFAIR:
		await _stage.line(text)
	_stage.face(_thomas, _player.global_position, 0.6)
	_stage.face(_claire, _player.global_position, 0.6)
	for text: String in SORRY:
		await _stage.line(text)
	await _walk_together([[_thomas, [&"HugDad"], 0.8], [_claire, [&"HugMom"], 0.8]])
	await _family_hug()
	await _piece()


func _walk_together(routes: Array) -> void:
	var arrived: Array[Node3D] = []
	var walk := func(who: Node3D, marks: Array, speed: float) -> void:
		await _stage.walk(who, marks, speed)
		arrived.append(who)
	for route: Array in routes:
		walk.callv(route)
	while arrived.size() < routes.size():
		await get_tree().process_frame


## Ease out of the run and the shifting idle before their hands meet. Both
## settle into the opening pose of their own idle, beneath the live hug IK.
func _settle_hug_idle(who: Node3D) -> void:
	var rig := who.find_child("GeneralSkeleton", true, false) as Skeleton3D
	var player := who.get_node("AnimationPlayer") as AnimationPlayer
	var idle := player.get_animation(&"Idle")
	var settle := Animation.new()
	settle.length = 0.55
	for track in idle.get_track_count():
		var type := idle.track_get_type(track)
		if type != Animation.TYPE_ROTATION_3D and type != Animation.TYPE_POSITION_3D:
			continue
		var path := idle.track_get_path(track)
		var bone := rig.find_bone(path.get_subname(0))
		if bone < 0:
			continue
		var target := settle.add_track(type)
		settle.track_set_path(target, path)
		var current: Variant = rig.get_bone_pose_rotation(bone) if type == Animation.TYPE_ROTATION_3D else rig.get_bone_pose_position(bone) / rig.motion_scale
		settle.track_insert_key(target, 0.0, current)
		settle.track_insert_key(target, settle.length, idle.track_get_key_value(track, 0))
	var library := AnimationLibrary.new()
	library.add_animation(&"Settle", settle)
	if player.has_animation_library(&"Embrace"):
		player.remove_animation_library(&"Embrace")
	player.add_animation_library(&"Embrace", library)
	var locomotion := who.get_node_or_null("AnimationTree") as AnimationTree
	if locomotion:
		locomotion.active = false
	player.play(&"Embrace/Settle")


## Danny lifts his hands between Dad's open sleeves and hooks his fingers over
## the front of the jacket. There is room for Dad's arms to gather him from outside.
func _doorway_arm(which: String, toward: Vector3, contact: Vector3) -> Hug.Arm:
	var arm := Hug.wrap_arm(_stage, _body, _thomas, which, toward, "UpperChest", contact,
		0.3, 0.80, Vector3(0.06, -0.72, -0.28 if which == "Right" else -0.17))
	var outward := toward.cross(Vector3.UP) * (1.0 if which == "Right" else -1.0)
	var dad := arm.get_parent() as Skeleton3D
	dad.skeleton_updated.connect(func() -> void:
		arm.hand.global_position = _player.global_position + outward * 0.13 + Vector3.UP * 0.79 - toward * 0.02
	, CONNECT_ONE_SHOT)
	var fingers := (Vector3.UP * 0.64 + toward * 0.69 + outward * 0.25).normalized()
	var palm := toward.slide(fingers).normalized()
	arm.hand.global_basis = Basis(fingers.cross(palm), fingers, palm)
	return arm


## Mom crouches beside Dad; Danny holds both of them for as long as E is held. His thoughts come while he holds on,
## and he lets go when he chooses. Letting go early loses nothing: he can hold on again.
func _family_hug() -> void:
	beat = Beat.HUG
	_stage.turn(_stage.facing(_player), _stage.mark(&"DannyTalk").global_rotation.y, 0.4)
	var parents: Array[Node3D] = [_thomas, _claire]
	_settle_hug_idle($Player/Body)
	var postures := _embrace_posture(_body, _thomas.global_position, 16.0, true)
	for who in parents:
		_settle_hug_idle(who)
		_stage.face(who, _player.global_position + Vector3.LEFT * (0.06 if who == _thomas else 0.52), 0.4)
		HugKneel.blend(_stage, who, 0.48 if who == _thomas else 1.0, 0.9)
		postures.append_array(_embrace_posture(who, _player.global_position, 18.0 if who == _thomas else 7.0))
	var mid := _player.global_position + Vector3(0, 0.85, 0)
	_shot(mid + Vector3(1.78, 0.32, -0.70), mid, 48.0)
	_hud.set_letterbox(true, 1.0)
	await _stage.wait(0.95)
	await Hug.hold_on(_stage, "Hold to hug Mom and Dad", _wrap_parents, HOLDING, func(text: String) -> void: _chatter([text]))
	for pose in postures:
		_stage.release(pose, 0.8)
	for who in parents:
		HugKneel.blend(_stage, who, 0.0, 0.9)
	_hud.set_letterbox(false, 0.8)
	await _stage.wait(0.9)
	for who in parents:
		(who.get_node("AnimationPlayer") as AnimationPlayer).play(&"Idle", 0.45)
	($Player/Body/AnimationPlayer as AnimationPlayer).stop(true)
	($Player/Body/AnimationTree as AnimationTree).active = true
	_shot_end()


## Parents offer both arms before Danny comes in and open them again on release.
## He can lift his shorter arms inside theirs without brushing through their sleeves.
class WelcomingArms extends SkeletonModifier3D:
	var close_to_chest := false

	func _process_modification_with_delta(_delta: float) -> void:
		var sk := get_skeleton()
		for side: String in ["Left", "Right"]:
			var outward := 1.0 if side == "Left" else -1.0
			var upper := sk.find_bone(side + "UpperArm")
			var elbow := sk.find_bone(side + "LowerArm")
			var hand := sk.find_bone(side + "Hand")
			var shoulder := sk.get_bone_global_pose(upper).origin
			var upper_direction := Vector3(outward * 0.14, -0.98, 0.1) if close_to_chest else Vector3(outward * 0.80, -0.56, 0.45)
			SitPose.aim_bone(sk, upper, elbow, shoulder + upper_direction)
			var bend := sk.get_bone_global_pose(elbow).origin
			var forearm_direction := Vector3(-outward * 0.12, 0.86, 0.54) if close_to_chest else Vector3(outward * 0.20, 0.45, 0.86)
			SitPose.aim_bone(sk, elbow, hand, bend + forearm_direction)


func _embrace_posture(who: Node3D, partner: Vector3, lean: float, ready_arms := false) -> Array[SkeletonModifier3D]:
	var sk: Skeleton3D = who.find_child("GeneralSkeleton", true, false)
	var posture := PostureFix.new()
	posture.shoulder_amount = 0.0
	posture.waist_forward_deg = lean
	posture.neck_counterbalance = 0.0
	posture.influence = 0.0
	sk.add_child(posture)
	create_tween().set_trans(Tween.TRANS_SINE).tween_property(posture, "influence", 1.0, 0.8)
	var gaze := FamilyPose.new()
	gaze.actor = who
	gaze.turn_body = false
	sk.add_child(gaze)
	gaze.face(partner)
	var layers: Array[SkeletonModifier3D] = [posture, gaze]
	if who != _body or ready_arms:
		layers.append(_welcome_arms(who))
	return layers


func _welcome_arms(who: Node3D) -> WelcomingArms:
	var sk: Skeleton3D = who.find_child("GeneralSkeleton", true, false)
	var welcome := WelcomingArms.new()
	welcome.close_to_chest = who == _body
	welcome.influence = 0.0
	sk.add_child(welcome)
	create_tween().set_trans(Tween.TRANS_SINE).tween_property(welcome, "influence", 1.0, 0.45)
	return welcome


func _wrap_parents() -> Array[Hug.Arm]:
	var behind_danny := _stage.facing(_player).global_basis.z
	var behind_parents := -behind_danny
	# Danny's cheek meets Dad's coat. Mom supports his back beneath Dad's
	# hand at his crown; the parents' inside arms close around each other.
	var arms: Array[Hug.Arm] = [
		Hug.wrap_arm(_stage, _body, _thomas, "Left", (behind_danny + Vector3.FORWARD * 0.22).normalized(), "Spine",
			Vector3(-0.012, 0.069, 0.211), 0.40, 0.85, Vector3(-0.68, -0.52, 1.10),
			(behind_parents + Vector3.FORWARD).normalized()),
		Hug.wrap_arm(_stage, _body, _claire, "Right", (behind_danny + Vector3.BACK * 0.5).normalized(), "UpperChest",
			Vector3(0.071, 0.062, 0.124), 0.40, 0.85, Vector3(-0.88, -0.46, 0.12),
			(behind_parents + Vector3.BACK).normalized()),
		Hug.wrap_arm(_stage, _thomas, _body, "Right", behind_danny, "Head",
			Vector3(0.093, 0.035, 0.087), 0.88, 0.9, Vector3(0.60, -0.64, 0.18)),
		Hug.wrap_arm(_stage, _claire, _body, "Left", behind_danny, "Spine",
			Vector3(0.130, -0.010, 0.060), 0.40, 0.85, Vector3(0.70, -1.02, 0.70)),
		Hug.wrap_arm(_stage, _thomas, _claire, "Left", behind_parents, "UpperChest",
			Vector3(0.060, 0.040, 0.095), 0.22, 0.95, Vector3(-0.48, -0.58, 0.29)),
		Hug.wrap_arm(_stage, _claire, _thomas, "Right", behind_parents, "Spine",
			Vector3(0.070, -0.045, 0.137), 0.28, 0.95, Vector3(-0.48, -0.60, 0.29)),
	]
	# Both jackets face him. His short reach opens across the front of his
	# own chest before he settles a palm on each parent's nearer side.
	for i in 2:
		var arm := arms[i] as Hug.SideArm
		var outside := Vector3.FORWARD if i == 0 else Vector3.BACK
		var near := _player.global_position
		# BoneAttachment exposes the unmodified standing pose here. Resolve the waypoints
		# during skeleton_updated, when the parents have settled onto their knees.
		var start := near + behind_parents * 0.055 + outside * 0.105 + Vector3.UP * (0.71 if i == 0 else 0.775)
		var turn_at := near + behind_parents * (0.005 if i == 0 else 0.035) + outside * 0.215 + Vector3.UP * (0.68 if i == 0 else 0.805)
		var rig := arm.get_parent() as Skeleton3D
		rig.skeleton_updated.connect(func() -> void:
			var bone := rig.global_transform * rig.get_bone_global_pose(rig.find_bone(arm.bone_name))
			arm.outside = bone.affine_inverse() * start
			arm.corner = bone.affine_inverse() * turn_at
			arm.along_side = arm.around_back
			arm.sweep(arm.progress)
		, CONNECT_ONE_SHOT)
	arms[2].hand.global_position += Vector3.UP * 0.055 + behind_danny * 0.035
	for i in range(2, arms.size()):
		arms[i].enter_after(0.26)
		arms[i].open_delay = 0.22
	return arms


## Claire shifts her weight toward the tool and follows it with her gaze.
## Her feet stay beside the table while the serving hand moves from cake to plate.
class ServingPosture extends SkeletonModifier3D:
	var tool: Node3D
	var lean := Vector2.ZERO

	func _process_modification_with_delta(delta: float) -> void:
		var sk := get_skeleton()
		var goal := sk.to_local(tool.global_position)
		var shoulder := sk.get_bone_global_pose(sk.find_bone("RightUpperArm")).origin
		var across := goal - shoulder
		var desired := Vector2(clampf(0.26 + across.z * 0.65, 0.20, 0.52), clampf(-across.x * 1.05, -0.36, 0.36))
		lean = lean.lerp(desired, 1.0 - exp(-12.0 * delta))
		var spine := sk.find_bone("Spine")
		var waist := sk.get_bone_global_pose(spine)
		waist.basis = Basis.from_euler(Vector3(lean.x, 0, lean.y)) * waist.basis
		sk.set_bone_global_pose(spine, waist)
		var head := sk.find_bone("Head")
		var face := sk.get_bone_global_pose(head)
		var forward := (face.basis * sk.get_bone_global_rest(head).basis.inverse() * Vector3.BACK).normalized()
		var look := Quaternion(forward, (goal - face.origin).normalized())
		var blend := minf(1.0, deg_to_rad(36.0) / maxf(look.get_angle(), 0.001))
		face.basis = Basis(Quaternion.IDENTITY.slerp(look, blend)) * face.basis
		sk.set_bone_global_pose(head, face)


## They sit down; Mom cuts. He aims where her knife goes: his piece is as big as he makes it.
func _piece() -> void:
	beat = Beat.PIECE
	_stage.walk(_claire, [&"ChairAisle", &"ClaireCut"], 0.9)
	_stage.walk(_player, [&"ChairAisle", &"InsideTurn", &"TableEndAisle", &"DannyTable"], 1.0)
	await _stage.walk(_thomas, [&"ThomasBeforeSeat"], 0.9)
	await _stage.sit(_thomas, _stage.mark(&"ThomasSeat"), 1.2)
	while _claire.global_position.distance_to(_stage.mark(&"ClaireCut").global_position) > 0.02:
		await get_tree().process_frame
	await _stage.face(_claire, _cake.global_position, 0.4).finished
	_stage.face(_player, _cake.global_position, 0.4)
	await _stage.line(CHOOSE)
	var knife: Node3D = $Kitchen/Knife
	# All slice sizes keep the handle on Claire's side of the table.
	var first := 0.18
	var angle := deg_to_rad(lerpf(25.0, 150.0, 0.35))
	var top := _cake.icing.position.y
	var blade_at := func(heading: float, stroke: float) -> void:
		var radial := Basis(Vector3.UP, -heading)
		var pitch := lerpf(deg_to_rad(10.0), deg_to_rad(3.5), stroke)
		# The edge starts above the icing and rocks down to the plate. A short
		# draw through the sponge keeps the tip on the chosen radial cut.
		var tip := radial * Vector3(-0.009 * sin(PI * stroke), lerpf(top + 0.015, 0.011, stroke), 0)
		knife.global_transform = _cake.global_transform * Transform3D(radial * Basis(Vector3.BACK, pitch), tip)
	blade_at.call(first + angle, 0.0)
	var wrist := Marker3D.new()
	wrist.name = "ServingWrist"
	knife.add_child(wrist)
	# +X runs from the blade tip toward the handle. Her knuckles lie above
	# the grip with her thumb on the far side of it.
	var along := Vector3(-0.198, 0.139, 0.970).normalized()
	var palm := Vector3(-0.112, -0.987, 0.118).slide(along).normalized()
	wrist.basis = Basis(along.cross(palm), along, palm)
	wrist.position = Vector3(0.2275, 0.0194, -0.0896)
	var elbow := Marker3D.new()
	_claire.add_child(elbow)
	elbow.position = Vector3(0.31, 1.08, -0.08)
	var rig := _claire.find_child("GeneralSkeleton", true, false) as Skeleton3D
	var lean := ServingPosture.new()
	lean.tool = knife
	lean.influence = 0.0
	rig.add_child(lean)
	create_tween().tween_property(lean, "influence", 1.0, 0.55)
	var reach := _stage.reach(_claire, "Right", wrist, elbow, 0.60)
	var grasp := HandGrip.on(_claire, "Right", wrist, false, Vector3(55, 68, 37))
	grasp.influence = 0.0
	create_tween().tween_property(grasp, "influence", 1.0, 0.55)
	await _stage.wait(0.65)
	knife.visible = true
	_tool_shot(_cake.global_position + Vector3(0.18, 0.56, -0.60), _cake.global_position + Vector3(0, 0.085, 0.03), 40.0)
	_gesture.start(Vector2(0.35, 0.5))
	_hud.show_prompt(true, "Move left or right to choose a slice, then press to cut")
	$Kitchen/FirstCut.global_transform = _cake.global_transform * Transform3D(Basis(Vector3.UP, -first), Vector3.UP * (top + 0.002))
	$Kitchen/FirstCut.visible = true
	while not _gesture.just_pressed:
		await get_tree().process_frame
		var chosen := deg_to_rad(lerpf(25.0, 150.0, _gesture.hand.x))
		angle = move_toward(angle, chosen, deg_to_rad(300.0) * get_process_delta_time())
		blade_at.call(first + angle, 0.0)
	var selected := deg_to_rad(lerpf(25.0, 150.0, _gesture.hand.x))
	_gesture.stop()
	_hud.show_prompt(false)
	if absf(selected - angle) > 0.001:
		var align := create_tween()
		align.tween_method(func(a: float) -> void: blade_at.call(first + a, 0.0), angle, selected, absf(selected - angle) / deg_to_rad(300.0))
		await align.finished
	angle = selected
	$Sounds/Knife.play()
	var stroke := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	stroke.tween_method(func(depth: float) -> void: blade_at.call(first + angle, depth), 0.0, 1.0, 0.60)
	await stroke.finished
	var slice := _cake.cut(first, first + angle)
	$Kitchen/FirstCut.visible = false
	var plate: Vector3 = _stage.mark(&"DannyPlate").global_position
	var plate_view := plate.lerp(_cake.global_position, 0.5) + Vector3(0.085, 0.07, 0.07)
	_shot_to(plate_view + Vector3(0.15, 0.63, -0.68), plate_view, 48.0, 0.65)
	# Draw the blade out along the cut, turn it flat beyond the rim, and slide
	# it under the chosen piece. The slice travels on the blade to Danny's plate.
	var cut_dir := Vector3(cos(first + angle), 0, sin(first + angle))
	var middle := first + angle * 0.5
	var serving_dir := Vector3(cos(middle), 0, sin(middle))
	var flat := _cake.global_transform * Transform3D(Basis(Vector3.UP, -middle) * Basis(Vector3.BACK, deg_to_rad(14.0)) * Basis(Vector3.RIGHT, PI * 0.5), Vector3.UP * 0.003)
	var withdraw := knife.global_position + Vector3.UP * 0.11 + _cake.global_basis * cut_dir * 0.04
	var outside := flat.origin + _cake.global_basis * serving_dir * (Cake.RADIUS + 0.018)
	var serve := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	serve.tween_property(knife, "global_position", withdraw, 0.28)
	serve.tween_property(knife, "global_transform", Transform3D(flat.basis, outside + Vector3.UP * 0.09), 0.68)
	serve.tween_property(knife, "global_position", outside, 0.24)
	serve.tween_property(knife, "global_transform", flat, 0.28)
	await serve.finished
	var land := plate - slice.global_basis * serving_dir * Cake.RADIUS * 0.5
	var blade_offset := knife.global_position - slice.global_position
	var t := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	for move: Array in [[slice.global_position + Vector3.UP * 0.085, 0.25], [land + Vector3.UP * 0.085, 0.70], [land, 0.25]]:
		t.tween_property(slice, "global_position", move[0], move[1])
		t.parallel().tween_property(knife, "global_position", move[0] + blade_offset, move[1])
	await t.finished
	$Sounds/Plate.play()
	var clear := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	clear.tween_property(knife, "global_position", knife.global_position + _cake.global_basis * serving_dir * (Cake.RADIUS + 0.025), 0.32)
	var rest := _stage.mark(&"KnifeRest").global_transform
	var on_tip := Transform3D(rest.basis * Basis(Vector3.UP, deg_to_rad(16.0)), rest.origin)
	clear.tween_property(knife, "global_transform", on_tip.translated(Vector3.UP * 0.095), 0.55)
	clear.tween_property(knife, "global_transform", on_tip, 0.32)
	await clear.finished
	wrist.top_level = true
	_stage.release(grasp, 0.24)
	var set_down := create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	set_down.tween_property(knife, "global_transform", rest, 0.18)
	set_down.tween_property(wrist, "global_position", wrist.global_position + Vector3.UP * 0.075, 0.30)
	await set_down.finished
	var retreat := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	retreat.tween_property(wrist, "global_position", _claire.to_global(Vector3(0.19, 1.04, -0.02)), 0.42)
	await retreat.finished
	_stage.release(reach, 0.35)
	_stage.release(lean, 0.55)
	_shot_end()
	await _stage.wait(0.45)
	wrist.queue_free()
	elbow.queue_free()
	for text: String in BIG_ONE:
		await _stage.line(text)
	await _stage.wait(1.5)  # a shared, ordinary laugh
	_cutscene(false)
	$Kitchen/Table/Look.enabled = true
	$Thomas/Talk.enabled = true
	# S15: something for himself
	beat = Beat.LETTER
	_idle = 0.0
	_hinted = false
	_hud.set_objective("Leave something for yourself")
	$Upstairs/Desk/Letter.enabled = true


# ---- S15: to the boy I used to be ----

## At his desk again: the first page, then (E again) the second. They are read full screen, at his own pace; there
## is nothing to type. The second is read aloud.
func _on_letter() -> void:
	var desk: Interactable = $Upstairs/Desk/Letter
	desk.enabled = false
	_hud.set_objective("")
	_cutscene(true)
	var second := beat == Beat.PAGE2
	if not second:
		await _stage.walk(_player, [&"DannyDesk"], 1.0)
		_stage.face(_player, $Upstairs/Desk.global_position, 0.4)
		$Upstairs/Desk/Pages.visible = true  # the blank notebook opened, set beside two sheets
		$Sounds/Paper.play()
		for text: String in CLEVERER:
			await _stage.line(text)
	var page := LETTER_SCENE.instantiate()
	page.get_node("Pages/DeedPage").free()
	var words := page.get_node("Pages/LetterPage/Text") as RichTextLabel
	words.text = "[i]%s[/i]" % (SECOND_PAGE if second else FIRST_PAGE)
	words.add_theme_font_size_override("italics_font_size", 19 if second else 21)
	add_child(page)
	page.open()
	if second:
		_stage.speak(SECOND_PAGE)
	await page.closed
	_stage.voice.stop()
	page.queue_free()
	_cutscene(false)
	_idle = 0.0
	_hinted = false
	if second:
		beat = Beat.DRAWER
		$Upstairs/Desk/Drawer.enabled = true
	else:
		beat = Beat.PAGE2
		desk.prompt = "Write the second page"
		desk.enabled = true


## The pages where his younger self will find them, the notebook beside them.
func _on_drawer() -> void:
	$Upstairs/Desk/Drawer.enabled = false
	$Upstairs/Desk/Pages.visible = false
	$Upstairs/Desk/NotebookModel.visible = false
	$Upstairs/Desk/Notebook.enabled = false
	$Sounds/Paper.play()
	beat = Beat.RETURN
	_portrait.use.prompt = "Touch family portrait"
	await _stage.line(WRITE_BACK)
	_hud.set_objective("Return to the family portrait.")


## Before the morning it only gives a line, and again until his letter is in the drawer; then it takes him back to
## the present, changed for the last time.
func _on_portrait() -> void:
	if beat < Beat.MORNING:
		_stage.say(IN_THE_MORNING)
	elif beat >= Beat.LETTER and beat < Beat.RETURN:
		_stage.say(ONE_MORE)
	if beat != Beat.RETURN:
		return
	beat = Beat.LEAVING
	_portrait.use.enabled = false
	_hud.set_objective("")
	_cutscene(true)
	await _stage.face(_player, _portrait.global_position, 0.3).finished
	_stage.reach(_body, "Right", $Marks/GlassTouch, $Marks/GlassElbow, 0.6)
	$Sounds/Swell.play()
	create_tween().tween_method(_hud.set_focus, 0.0, 1.0, 2.0)
	await _stage.wait(1.6)
	_hud.fade_to_black(1.2)
	await _stage.wait(1.6)
	_hud.set_focus(0.0)
	Story.parents_saved = true
	Era.current = Era.Period.NOW
	get_tree().change_scene_to_file(Story.present_house_scene())


# ---- shared ----

## Grandma at work by her cosmos: bends to them, straightens, a pause, again (as in reunion.gd).
func _garden() -> void:
	_garden_id += 1
	var id := _garden_id
	var anim: AnimationPlayer = _eleanor.get_node("AnimationPlayer")
	while id == _garden_id and is_inside_tree():
		anim.play(&"Interact", 0.4)
		await _stage.wait(anim.get_animation(&"Interact").length + randf_range(0.8, 2.2))
		if id == _garden_id:
			anim.play(&"Idle", 0.5)
			await _stage.wait(randf_range(0.6, 1.4))


## Where his hand is over a work area (a Marker3D whose X runs left to right and Z towards the view), `size` metres.
func _on_area(area: Node3D, size: Vector2) -> Vector3:
	var at := area.to_global(Vector3((_gesture.hand.x - 0.5) * size.x, 0.0, (_gesture.hand.y - 0.5) * size.y))
	_cursor.global_position = at + Vector3(0, 0.004, 0)
	return at


## Carried in front of him with both hands (carried.gd on the thing, bone Chest). Its Left and Right markers are
## where his wrists go, in his own directions while he carries it (x to his left, z forward). `under`: held from
## below, like a tray or a plate, rather than round its sides, like a jar.
func _pick_up(thing: Node3D, under := false) -> void:
	_let_go()
	thing.carry(_body)
	_holds = [_stage.reach(_body, "Left", thing.get_node("Left"), $Player/Body/ElbowLeft, 0.4),
		_stage.reach(_body, "Right", thing.get_node("Right"), $Player/Body/ElbowRight, 0.4)]
	_grip = Grip.new()
	if under:
		_grip.palm = Vector3(0.5, 1.0, 0.0)
		_grip.fingers = Vector3(0.25, 0.0, 1.0)
		_grip.curl = 22.0
	_grip.influence = 0.0
	_body.find_child("GeneralSkeleton", true, false).add_child(_grip)  # after the reaches: it runs last
	create_tween().tween_property(_grip, "influence", 1.0, 0.4)


func _put_down(thing: Node3D, at: Transform3D) -> void:
	_let_go()
	thing.drop()
	thing.global_transform = at


func _let_go() -> void:
	for ik in _holds:
		_stage.release(ik, 0.3)
	_holds.clear()
	if is_instance_valid(_grip):
		_grip.queue_free()


## The view for a hands-on moment, and back to the one over his shoulder.
func _shot(from: Vector3, at: Vector3, fov: float, up := Vector3.UP) -> void:
	_cam.fov = fov
	_cam.look_at_from_position(from, at, up)
	_cam.make_current()


## The pencil or utensil shows exactly where input lands in a close-up.
func _tool_shot(from: Vector3, at: Vector3, fov: float, up := Vector3.UP) -> void:
	_body.hide()
	_shot(from, at, fov, up)


## Moves the hands-on view somewhere else, smoothly (in on the bowl for the stirring).
func _shot_to(from: Vector3, at: Vector3, fov: float, seconds: float) -> void:
	var start := _cam.global_transform
	var end := Transform3D(Basis.IDENTITY, from).looking_at(at, Vector3.UP)
	var t := create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t.tween_method(func(k: float) -> void: _cam.global_transform = start.interpolate_with(end, k), 0.0, 1.0, seconds)
	t.tween_property(_cam, "fov", fov, seconds)


func _shot_end() -> void:
	_body.show()
	(_player.find_child("ThirdPersonCamera", true, false) as Camera3D).make_current()


## Replays a short sound for as long as `on` (the strokes of a pencil, a spoon going round).
func _loop(sound: AudioStreamPlayer, on: bool) -> void:
	if on and not sound.playing:
		sound.play()
	elif not on and sound.playing:
		sound.stop()


## A staged or hands-on moment: Danny doesn't walk and nothing else can be used.
func _cutscene(on: bool) -> void:
	_player.input_locked = on
	_interactor.locked = on
	_hud.set_cutscene(on)
