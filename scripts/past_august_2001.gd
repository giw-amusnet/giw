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
@onready var _hand: Marker3D = $Hand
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
var _hand_ik: TwoBoneIK3D
var _holds: Array[TwoBoneIK3D] = []  # his hands on what he carries
var _grip: Grip  # and their shape round it
var _hover: Node3D  # what his hand is over on the tray
var _egg: Node3D  # the egg in his hand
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
	_portrait.use.max_distance = 3.2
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
		AudioServer.add_bus_effect(bus, AudioEffectLowPassFilter.new())
	_stage.bus = &"Muffled"
	for text: String in ARGUMENT:
		await _stage.line(text)
	_arguing = false
	_stage.hush = false
	_stage.bus = &"Master"
	_stage.voice.volume_db = 0.0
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
	var filter := AudioServer.get_bus_effect(AudioServer.get_bus_index(&"Muffled"), 0) as AudioEffectLowPassFilter
	filter.cutoff_hz = lerpf(1100.0, 9000.0, near * near)  # muffled, but still plainly two people talking
	_stage.voice.volume_db = lerpf(-9.0, -2.0, near) - _lower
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
	_flower.carry(_eleanor)
	var out := _stage.reach(_eleanor, "Right", $Marks/StemHeld, $Marks/StemElbow, 0.8)
	await _stage.line(THIS_ONE)
	# her scissors on the stem: hold E and pull
	_shot(_stage.mark(&"StemHeld").global_position + Vector3(0.0, 0.25, 1.15), _stage.mark(&"StemHeld").global_position + Vector3(0, -0.05, 0), 32.0)
	_scissors.global_position = _flower.global_position + Vector3(0, 0.03, 0)
	_scissors.visible = true
	_gesture.start()
	_hud.show_prompt(true, "Hold and pull: cut the stem")
	var cut := 0.0
	while cut < 1.0:
		await get_tree().process_frame
		cut = clampf(_gesture.pull.length() / 0.25, 0.0, 1.0) if _gesture.held else 0.0
		_scissors.get_node("BladeA").rotation.y = 0.4 * (1.0 - cut)
		_scissors.get_node("BladeB").rotation.y = -0.4 * (1.0 - cut)
	$Sounds/Snip.play()
	_gesture.stop()
	_hud.show_prompt(false)
	await _stage.wait(0.5)
	_scissors.visible = false
	_stage.release(out, 0.6)
	_flower.carry(_body)
	_shot_end()
	_cutscene(false)
	beat = Beat.JAR
	$Garden/Jar/Take.enabled = true
	_garden()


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
	_shot(_note.global_position + Vector3(0, 0.5, 0.0), _note.global_position, 36.0, Vector3.FORWARD)
	_pencil.visible = true
	_gesture.start(Vector2(0.2, 0.2))
	_gesture.stretch.y = _ink.size.x / _ink.size.y  # the page is wider than deep: the pencil goes as far down as across
	var quick := _gesture.sensitivity
	_gesture.sensitivity = quick * 0.6  # a pencil is finer work than a spoon
	_hud.show_prompt(true, "Hold E or the mouse button: write over the words")
	var prompted := true
	_hand_ik = _stage.reach(_body, "Right", _hand, $Player/Body/ElbowRight, 0.4)
	var done := false
	while not done:
		await get_tree().process_frame
		_hand.global_position = _ink.point(_gesture.hand) + Vector3(0, 0.07, 0)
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
	_stage.release(_hand_ik, 0.4)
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
		if text.begins_with("Mom: All right"):
			_stage.play(_claire, &"Interact", &"Idle")  # she moves the morning's dishes aside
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
	_stage.face(_claire, _counter.global_position, 0.5)
	await _step_to(&"DannyStool")  # the counter is as high as his shoulders: up on his stool, he can reach the bowl
	beat = Beat.HAND
	_shot(_counter.global_position + Vector3(-0.24, 1.08, 0.1), _counter.global_position + Vector3(0, 0.05, 0.05), 44.0)  # over his head
	_cursor.visible = true
	_gesture.start(Vector2(0.4, 0.6))
	_hand_ik = _stage.reach(_body, "Right", _hand, $Player/Body/ElbowRight, 0.4)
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
	_hud.show_prompt(true, "Hand it to her")
	while true:
		var picked: Node3D = await _pick()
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
		_hand.global_position = at + Vector3(0, 0.1, 0)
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


func _put_back(item: Node3D) -> void:
	var home := item.position
	var t := create_tween()
	t.tween_property(item, "global_position", (item.global_position + _bowl.global_position) / 2.0 + Vector3(0, 0.12, 0), 0.4)
	t.tween_interval(0.3)
	t.tween_property(item, "position", home, 0.4)  # she puts it back
	_stage.play(_claire, &"Interact", &"Idle")
	await t.finished
	$Sounds/Plate.play()


func _pour(jar: Node3D) -> void:
	var home := jar.position
	var t := create_tween()
	t.tween_property(jar, "global_position", _bowl.global_position + Vector3(0, 0.3, -0.1), 0.5)
	t.tween_property(jar, "rotation:x", -1.9, 0.4)
	t.tween_callback($Sounds/Pour.play)
	t.tween_interval(0.8)
	t.tween_property(jar, "rotation:x", 0.0, 0.3)
	t.tween_property(jar, "position", home + Vector3(0, 0, -0.12), 0.5)  # set aside, at the back
	_stage.play(_claire, &"Interact", &"Idle")
	await t.finished
	_bowl.get_node("Batter").visible = true
	_bowl.get_node("Batter").position.y += 0.012


## The egg in his hand: hold E and flick down on the rim. Too gentle is only a tap; too hard and she fishes out shell.
func _crack(egg: Node3D) -> void:
	_egg = egg
	_hud.show_prompt(true, "Hold and flick down: crack it on the rim")
	while true:
		await get_tree().process_frame
		var at := _on_area(_counter, Vector2(0.95, 0.5))
		_hand.global_position = at + Vector3(0, 0.12, 0)
		egg.global_position = at + Vector3(0, 0.08, 0)
		if not _gesture.held and _gesture.peak > 0.0:
			var hit := _gesture.peak
			_gesture.reset()
			if hit < CRACK:
				continue
			$Sounds/Egg.play()
			egg.visible = false
			var yolks: Node3D = _bowl.get_node("Yolks")
			(yolks.get_child(1 if (yolks.get_child(0) as Node3D).visible else 0) as Node3D).visible = true
			if hit > HARD:
				var shell: Node3D = _bowl.get_node("Shell")
				shell.visible = true
				_stage.play(_claire, &"Interact", &"Idle")  # she fishes it out
				await _stage.wait(1.5)
				shell.visible = false
			break
	_egg = null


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
	_spoon.visible = true
	var lumps: Node3D = _bowl.get_node("Lumps")
	var holding := [_stage.reach(_claire, "Right", _bowl.get_node("RimNear"), $Marks/ClaireElbowRight, 0.8)]  # she steadies the bowl
	# his fist round the handle, reaching in from his side of the counter; her fingers over the rim, towards the middle
	var fist := Vector3(1.0, -0.1, -0.35).normalized()
	var palm := Vector3(0.0, 0.2, -1.0).normalized()
	var grips := [_grip_one(_body, "Right", palm, fist, 70.0), _grip_one(_claire, "Right", Vector3.DOWN, Vector3(0.83, -0.3, 0.56), 22.0)]
	var cover := Marker3D.new()  # where her wrist goes when her hand comes over his
	_hand.add_child(cover)
	cover.position = Vector3(0, 0.05, 0)
	_gesture.reset()
	var said := 0
	var next := TURNS_PER_LINE
	var total := TURNS_PER_LINE * (STIRRING.size() + 1)
	var over: TwoBoneIK3D
	var was_chatting := false
	while said < STIRRING.size() or _chatting or _gesture.turns < next:
		await get_tree().process_frame
		var a := _gesture.angle
		# the bowl of the spoon goes round wide, his hand round small above it: the handle leans back to him
		var ring := Vector3(cos(a), 0.0, sin(a))
		var low := ring * 0.065 + Vector3(0, 0.06, 0)
		var held := ring * 0.03 + Vector3(-0.09, 0.225, 0.02)
		_spoon.transform = Transform3D(Basis(Quaternion(Vector3.UP, (held - low).normalized())), low)
		# his wrist behind the handle, so the curled fingers close round it
		_hand.global_position = _bowl.to_global(held) - fist * 0.075 - palm * 0.025
		_loop($Sounds/Stir, _gesture.held and _gesture.speed > 0.15)
		lumps.scale = Vector3.ONE * (1.0 - clampf(_gesture.turns / total, 0.0, 1.0))
		if was_chatting and not _chatting:
			next = _gesture.turns + TURNS_PER_LINE  # the turns for the next line count from the end of this one
		was_chatting = _chatting
		if not _chatting and said < STIRRING.size() and _gesture.turns >= next:
			var text: String = STIRRING[said]
			said += 1
			if over:
				_stage.release(over, 0.8)
				over = null
			if text.ends_with("You don't have to make it right."):
				over = _stage.reach(_claire, "Right", cover, $Marks/ClaireElbowRight, 1.0)  # her hand over his
			_chatter([text])
			was_chatting = true
	_loop($Sounds/Stir, false)
	lumps.visible = false
	for ik: TwoBoneIK3D in holding:
		_stage.release(ik, 0.6)
	if over:
		_stage.release(over, 0.6)
	for grip: Grip in grips:
		grip.queue_free()
	cover.queue_free()
	_hud.set_objective("")
	_hud.show_prompt(false)


## One hand shaped round what it holds (see Grip): which way the palm faces and the fingers point, in the world, as
## the person stands now. Free it to let go.
func _grip_one(who: Node3D, side: String, palm: Vector3, fingers: Vector3, curl: float) -> Grip:
	var bones: Node3D = who.find_child("GeneralSkeleton", true, false)
	var grip := Grip.new()
	grip.sides = [side]
	grip.palm = bones.global_basis.inverse() * palm
	grip.fingers = bones.global_basis.inverse() * fingers
	if side == "Left":  # Grip's directions are the right hand's; it mirrors them for the left
		grip.palm.x = -grip.palm.x
		grip.fingers.x = -grip.fingers.x
	grip.curl = curl
	grip.influence = 0.0
	bones.add_child(grip)  # after the reaches: it runs last
	create_tween().tween_property(grip, "influence", 1.0, 0.5)
	return grip


## A step up onto his stool at the counter, or back down to the floor (he is in a cutscene: nothing pulls him down).
func _step_to(mark: StringName) -> void:
	var t := create_tween().set_trans(Tween.TRANS_SINE)
	t.tween_property(_player, "global_position", _stage.mark(mark).global_position, 0.6)
	await t.finished


## She pours it into the tin and sees to the oven: a short cut, no waiting.
func _bake() -> void:
	_gesture.stop()
	_cursor.visible = false
	_stage.release(_hand_ik, 0.4)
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
	_shot(_cake.global_position + Vector3(-0.12, 0.8, 0.0), _cake.global_position + Vector3(0.02, 0.05, 0), 42.0)  # as for the stirring
	_hud.set_objective("Spread the icing")
	_hud.show_prompt(true, "Hold and spread")
	_spatula.visible = true
	_gesture.start()
	_hand_ik = _stage.reach(_body, "Right", _hand, $Player/Body/ElbowRight, 0.4)
	while icing.coverage() < ICED:
		await get_tree().process_frame
		var at := icing.point(_gesture.hand)
		_spatula.global_position = at
		_hand.global_position = at + Vector3(0, 0.1, 0)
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
	var point := _stage.reach(_claire, "Right", $Marks/Missed, $Marks/ClaireElbowRight, 0.7)
	for text: String in MISSED:
		await _stage.line(text)
		if text == MISSED[0]:
			_stage.release(point, 0.8)  # she leaves the patch as it is
	_spatula.visible = false
	_stage.release(_hand_ik, 0.4)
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
	var toward := (_thomas.global_position - _player.global_position)
	toward.y = 0.0
	toward = toward.normalized()
	_stage.face(_player, _thomas.global_position, 0.2)
	_stage.face(_thomas, _player.global_position, 0.3)
	var arms := Hug.embrace(_stage, _body, _thomas, toward, "Hips", "Hips", 0.5)
	arms.append_array(Hug.embrace(_stage, _thomas, _body, -toward, "Chest", "Chest", 0.9))
	for text: String in DAD:
		await _stage.line(text)
	$House/Doors/KitchenDoor.set_open(1.0)
	await _stage.walk(_claire, [&"CounterEnd", &"NorthAisle", &"NearDoor", &"ClaireDoorway"], 0.9)
	await _stage.line(HELP[0])
	for ik in arms:
		_stage.release(ik, 0.7)
	for text: String in HELP.slice(1):
		await _stage.line(text)
	# to the table: he hangs up his coat and, instead of going back out, pulls out a chair
	_stage.walk(_claire, [&"InsideTurn", &"ChairAisle", &"ClaireTalk"], 0.9)
	_stage.walk(_player, [&"HallCorner", &"HallDoor", &"InsideTurn", &"ChairAisle", &"DannyTalk"], 1.2)
	await _stage.walk(_thomas, [&"HallCorner", &"HallDoor", &"InsideTurn", &"ChairAisle", &"PastChair", &"ThomasTalk"], 0.9)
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
	_stage.walk(_thomas, [&"HugDad"], 0.8)
	await _stage.walk(_claire, [&"HugMom"], 0.8)
	for who: Node3D in [_thomas, _claire]:
		_stage.face(who, _player.global_position, 0.4)
	await _family_hug()
	await _piece()


## Mom crouches beside Dad; Danny holds both of them for as long as E is held. His thoughts come while he holds on,
## and he lets go when he chooses. Letting go early loses nothing: he can hold on again.
func _family_hug() -> void:
	beat = Beat.HUG
	var parents: Array[Node3D] = [_thomas, _claire]
	for who in parents:
		create_tween().tween_property(SitPose.on(who), "influence", 0.7, 0.9)  # down to his height
	var mid := _player.global_position + Vector3(0, 0.85, 0)
	_shot(mid + Vector3(1.78, 0.32, -0.70), mid, 48.0)
	_hud.set_letterbox(true, 1.0)
	var arms := func() -> Array:
		var made: Array[TwoBoneIK3D] = []
		for who in parents:
			var toward := who.global_position - _player.global_position
			toward.y = 0.0
			made.append_array(Hug.embrace(_stage, who, _body, -toward.normalized(), "Chest", "Spine", 0.7))
		$Marks/HugLeft.global_position = Hug.bone_at(_thomas.find_child("GeneralSkeleton", true, false), "Spine")
		$Marks/HugRight.global_position = Hug.bone_at(_claire.find_child("GeneralSkeleton", true, false), "Spine")
		made.append(_stage.reach(_body, "Left", $Marks/HugLeft, $Player/Body/ElbowLeft, 0.6))
		made.append(_stage.reach(_body, "Right", $Marks/HugRight, $Player/Body/ElbowRight, 0.6))
		return made
	await Hug.hold_on(_stage, "Hold to hug Mom and Dad", arms, HOLDING, func(text: String) -> void: _chatter([text]))
	for who in parents:
		create_tween().tween_property(SitPose.on(who), "influence", 0.0, 0.9)
	_hud.set_letterbox(false, 0.8)
	await _stage.wait(0.9)
	_shot_end()


## They sit down; Mom cuts. He aims where her knife goes: his piece is as big as he makes it.
func _piece() -> void:
	beat = Beat.PIECE
	_stage.walk(_claire, [&"ChairAisle", &"ClaireCut"], 0.9)
	_stage.walk(_player, [&"ChairAisle", &"InsideTurn", &"TableEndAisle", &"DannyTable"], 1.0)
	await _stage.walk(_thomas, [&"ThomasBeforeSeat"], 0.9)
	await _stage.sit(_thomas, _stage.mark(&"ThomasSeat"), 1.2)
	_stage.face(_claire, _cake.global_position, 0.4)
	_stage.face(_player, _cake.global_position, 0.4)
	await _stage.line(CHOOSE)
	var knife: Node3D = $Kitchen/Knife
	knife.visible = true
	_shot(_cake.global_position + Vector3(0.0, 0.75, 0.42), _cake.global_position, 34.0)
	_gesture.start(Vector2(0.35, 0.5))
	_hud.show_prompt(true, "Move to choose your piece, then cut")
	var first := -2.4  # her first cut, already made: the mouse moves the second
	var angle := 0.0
	$Kitchen/FirstCut.global_transform = Transform3D(Basis(Vector3.UP, -first), _cake.global_position + Vector3(0, Cake.HEIGHT + 0.006, 0))
	$Kitchen/FirstCut.visible = true
	while not _gesture.just_pressed:
		await get_tree().process_frame
		angle = deg_to_rad(lerpf(25.0, 150.0, _gesture.hand.x))
		knife.global_transform = Transform3D(Basis(Vector3.UP, -(first + angle)), _cake.global_position + Vector3(0, Cake.HEIGHT + 0.01, 0))
	_gesture.stop()
	_hud.show_prompt(false)
	$Sounds/Knife.play()
	_stage.play(_claire, &"Interact", &"Idle")
	await _stage.wait(0.7)
	knife.visible = false
	$Kitchen/FirstCut.visible = false
	var slice := _cake.cut(first, first + angle)
	var plate: Vector3 = _stage.mark(&"DannyPlate").global_position
	var t := create_tween()
	t.tween_property(slice, "global_position", slice.global_position + Vector3(0, 0.1, 0), 0.4)
	t.tween_property(slice, "global_position", plate - slice.global_basis * (Vector3(cos(first + angle / 2.0), 0, sin(first + angle / 2.0)) * Cake.RADIUS * 0.5), 0.9)
	await t.finished
	$Sounds/Plate.play()
	_shot_end()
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


## Moves the hands-on view somewhere else, smoothly (in on the bowl for the stirring).
func _shot_to(from: Vector3, at: Vector3, fov: float, seconds: float) -> void:
	var start := _cam.global_transform
	var end := Transform3D(Basis.IDENTITY, from).looking_at(at, Vector3.UP)
	var t := create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t.tween_method(func(k: float) -> void: _cam.global_transform = start.interpolate_with(end, k), 0.0, 1.0, seconds)
	t.tween_property(_cam, "fov", fov, seconds)


func _shot_end() -> void:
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
