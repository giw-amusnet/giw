extends Node
## The last present (Story_Script.md, S16 "Downstairs", S17 "The Girl at the Door", S18 "The Life in the Notebooks"
## and S19 "This Way"). Everyone is alive. Daniel comes back in front of the portrait: the colour reaches Mom, Dad
## and the boy, and the photograph becomes a recent one, seven people. He hears his parents in the kitchen, goes to
## them and holds on to them (hold E, as in August). Audrey arrives with the real Lily, who was at home until now.
## Grandpa gives him the box of notebooks his younger self kept: nine pages of the life he doesn't remember, the
## seventeenth of November 2024 and the day after it. Lily sets down the bird and touches the portrait and
## the glass shows the neglected house of the opening, Daniel alone in the hall: her echo goes in to him ("This
## way."), which is where the guide came from. Then they are called to dinner; he takes her hand and goes.
## past_august_2001.tscn loads it when Danny touches the portrait.
## The scene is origin's house map for this stage (scenes/stages/04_parents.tscn: house_map.gd builds the House with
## the garden, the repaired outside and the restored, furnished inside).
## The sitting room is origin's (sitting_room.tscn, in the living room): Grandpa's wingback by the fire, the box on
## the rug beside it, the bird on the mantel.
## The glass shows the arrival-stage house in its own SubViewport, built while he reads.
## Not staged: Audrey squeezing his hand, the montage of the echo's other appearances, credits beyond the title.
## Lines: "Name: ..." is spoken, Daniel's own words are in quotes, the rest is his inner voice; "" is a beat of
## silence. The Stage is a VoicedStage, so each line plays its clip.

const MENU_SCENE := "res://scenes/main_menu.tscn"
const HouseMap := preload("res://scripts/house_map.gd")
const LETTER_SCENE := preload("res://scenes/letter.tscn")
const RECENT_PHOTO := preload("res://assets/textures/family_portrait/family_recent.jpg")
const SPOON := ["Mom: Thomas, have you seen the serving spoon?", "Dad: Beside the plates.", "Mom: Of course it is.", "\"Mom?\""]
const THERE_YOU_ARE := ["Mom: There you are. Your grandma said you were upstairs.", "", "Dad: Everything all right?"]
## Said while he holds on to them: [seconds held before it, the line].
const HOLDING := [[1.5, "Mom: You're shaking."], [3.2, "\"Just give me a second.\""], [3.0, "Dad: Take your time."]]
const A_PLACE := ["Mom: We've saved you a place.", "\"Thank you.\""]
const THAT_DAY := "I don't remember that day. I want to hear about it."
const DANNY := "Mom: Danny?"
const WELL_BE_HERE := "Dad: We'll be here."
const WE_MADE_IT := "Audrey: Hello? We made it."
const DADDY := "Lily: Daddy!"
const SHOES := [
	"\"There you are.\"",
	"Lily: You went without me.",
	"\"Have you been here today? Before now?\"",
	"Lily: No. I was with Mom. We couldn't find my shoes.",
	"Audrey: They were in the toy box. Both of them, somehow.",
]
const SAME := "Same ribbon. Same voice."
const DRIVE_HOME := [
	"Audrey: You sounded strange on the phone. Are you all right?",
	"\"I think so. There's a lot I want to catch up on.\"",
	"Audrey: All right. We have the drive home.",
]
const THE_BIRD := ["Lily: Can I see the wooden bird?", "Grandpa: It's where you left it."]
const A_BOX := "Grandpa: Danny. I've got a box for you."
const IN_HERE := "Grandpa: In here. Before I forget again."
const A_HAND := "Audrey: I'll give your grandma a hand."
const THE_BOX := [
	"Grandpa: You left the last box here when you moved. I've been meaning to give it back.",
	"\"I kept all of these?\"",
	"Grandpa: You told me they were important. So I put them somewhere sensible.",
	"",
	"Grandpa: Took me a while to remember where.",
]
const HE_DID := "He did. He wrote it down."
## Story_Script.md, S18, word for word: [date, the entry].
const DIARY := [
	["26 August 2001", "I found a letter in my drawer. It looks like I wrote it, but I didn't. It says to write what happens.\n\nYesterday we made a cake. Dad stayed at the table. Mom let me do the icing.\n\nToday Grandma picked flowers from the first pot. She said Aunt Maggie would have liked them."],
	["2 September 2001", "Henry brought another chair. Grandpa says he must be breaking them on purpose.\n\nHenry brought Audrey too. She said my wooden bird looks like a potato.\n\nIt doesn't."],
	["9 October 2001", "Mom and Dad argued again. Dad went outside. Then he came back and asked if they could try that conversation again.\n\nThey made tea. I could still hear them, but they weren't shouting."],
	["23 March 2003", "Dad brought home an old computer. We got it working after dinner.\n\nI made it put “Hello, Mom” on the screen. Then I changed it to “Hello, Grandma.” She asked if it knew who she was.\n\nNot yet."],
	["11 June 2010", "Audrey stayed after Henry went home. We sat on the back step until Grandma switched the garden light on.\n\nI spent the whole evening trying to think of a reason for her to stay longer. She didn't seem in a hurry."],
	["8 September 2018", "Married Audrey today.\n\nGrandpa and Henry both took credit for introducing us. We decided to let them share it.\n\nAudrey said she liked the wooden bird, actually. Apparently I was meant to work that out seventeen years ago."],
	["4 July 2021", "Lily fell asleep with her whole hand around one of my fingers.\n\nAudrey told me to get some sleep. I said I would in a minute.\n\nI don't think either of us moved for an hour."],
	["17 November 2024", "Mom and Dad meant to leave before tea. Lily wanted to show them her cake, so they stayed.\n\nThen she wanted Grandpa Thomas to read the same book three times.\n\nBy the time we found their coats, it was late. Dad said they'd drive home in the morning. Mom went upstairs to find a blanket."],
	["18 November 2024", "Mom called to say they were home.\n\nDad wants the cake recipe. Mom says he mostly wants the icing.\n\nWe're having them over next Sunday."],
]
## Said as these pages come up (by index in DIARY).
const AT_PAGE := {7: "The seventeenth.", 8: "There's a next day."}
const EVERYTHING := ["Grandpa: Everything there?", "\"More than I thought.\""]
const NOTES: PackedStringArray = ["Things to fix in the little game: The door opens the wrong way. The bird gets stuck. Ask Dad about sound."]
const A_HOUSE := "I started with a house. Of course I did."
const WHOLE_BOX := "Grandpa: Take the whole box. It's yours."
const COME_AND_LOOK := "Lily: Daddy, come and look."
const SOONER := "\"I should have come sooner.\""
const ON_YOUR_OWN := ["Lily: Why are you on your own?", "\"I didn't know you were here yet.\""]
const THIS_WAY := "Lily: This way."
const DID_HE := ["Lily: Did he see me?", "\"He did.\"", "Lily: Good."]
const GETTING_COLD := ["Mom: Danny? It's getting cold.", "Audrey: That includes you, Lily.", "Lily: You're coming, aren't you?"]
const COMING := "\"Yes. I'm coming.\""
const COME_ON := "Lily: Come on, Daddy."
## Every line above, for the test that checks each has its clip.
const SPOKEN := [SPOON, THERE_YOU_ARE, A_PLACE, [THAT_DAY, DANNY, WELL_BE_HERE, WE_MADE_IT, DADDY], SHOES, [SAME], DRIVE_HOME,
	THE_BIRD, [A_BOX, IN_HERE, A_HAND], THE_BOX, [HE_DID], EVERYTHING, [A_HOUSE, WHOLE_BOX, COME_AND_LOOK, SOONER],
	ON_YOUR_OWN, [THIS_WAY], DID_HE, GETTING_COLD, [COMING, COME_ON]]

## Seconds without progress before a fallback hint (Story_Script.md, "Shared interaction rules").
const HINT_AFTER := 45.0
const HugKneel = preload("res://scripts/hug_kneel.gd")
## How far behind Lily he walks while she leads him by the hand.
const FOLLOW := 0.8

enum Beat { ARRIVED, PHOTO, KITCHEN, PARENTS, DOOR, LILY, BOX, NOTEBOOKS, READING, JOIN, CONNECTION, HAND, DINNER, END }
const KITCHEN_FLOOR := AABB(Vector3(1.8, -0.15, 0.2), Vector3(5.1, 1.15, 5.7))
var beat := Beat.ARRIVED

@onready var _player: CharacterBody3D = $"../Player"
@onready var _body: Node3D = $"../Player/Body/Heir"
@onready var _camera: Camera3D = $"../Player/Camera3D"
@onready var _interactor: Interactor = $"../Player/Camera3D/Interactor"
@onready var _hud: CanvasLayer = $"../HUD"
@onready var _stage: VoicedStage = $"../Stage"
@onready var _cam: Camera3D = $"../ActivityCamera"
var _front: Node3D
@onready var _eleanor: Node3D = $"../Eleanor"
@onready var _arthur: Node3D = $"../Arthur"
@onready var _claire: Node3D = $"../Claire"
@onready var _thomas: Node3D = $"../Thomas"
@onready var _audrey: Node3D = $"../Audrey"
@onready var _lily: Node3D = $"../Lily"
@onready var _bird: Node3D = $"../Bird"  # carried.gd
var _portrait: FamilyPortrait

var _recent: MeshInstance3D  # the seven of them, over the old photograph
var _glass: MeshInstance3D  # the old house, over that
var _past: SubViewport
var _echo: Node3D
var _reader: CanvasLayer
var _page := -1
var _read := false
var _leading := false
var _pending: Array = []
var _chatting := false
var _idle := 0.0
var _hinted := false
var _eye := 0.0
var _garden_id := 0  # bumped to stop Grandma's loop at the counter


func _ready() -> void:
	await get_parent().ready  # house_map.gd builds the House in its own _ready, after ours
	_front = $"../House/Doors/FrontDoor"
	_portrait = get_tree().get_first_node_in_group(&"family_portrait")
	Cast.dress(_arthur)
	_eye = _camera.position.y
	_portrait.set_dust(0.0)
	for part in [FamilyPortrait.Part.ELEANOR, FamilyPortrait.Part.ARTHUR]:
		_portrait.set_colour(part, 1.0)
	_portrait.use.mode = Interactable.Mode.PRESS
	_portrait.use.prompt = "Look at the photograph"
	_portrait.use.one_shot = false
	_portrait.use.enabled = false
	_portrait.use.interacted.connect(_on_portrait)
	var photo: MeshInstance3D = _portrait.get_node("Photo")
	_recent = _over_photo(photo, RECENT_PHOTO, 0.002)
	_glass = _over_photo(photo, null, 0.004)
	_front.locked = false
	$"../House/Doors/KitchenDoor".open_degrees = 165.0
	for door in ["LivingRoomDoor", "KitchenDoor"]:
		$"../House/Doors".get_node(door).set_open(1.0)
	(_bird.get_node("Wing") as Node3D).transform = (_bird.get_node("WingMended") as Node3D).transform
	for who: Node3D in [_arthur, _audrey, _lily]:
		who.visible = false
	_stage.stand(_claire, &"ClaireTable")
	_stage.stand(_thomas, &"ThomasTable")
	_stage.stand(_eleanor, &"EleanorCounter")
	_busy(_eleanor)
	_wire($"../Thomas/Talk", func() -> void: _stage.say(WELL_BE_HERE), false)
	_wire($"../Lily/Hug", _hug_lily, false)
	_wire($"../Lily/Hand", _take_hand, false)
	_wire($"../Audrey/Talk", func() -> void: _stage.say(A_HAND), false)
	_wire($"../Arthur/Talk", _on_arthur, false)
	_wire($"../Box/Open", _open_notebooks, false)
	_wire($"../Box/Notes", _look_at_notes, false)
	_stage.stand(_player, &"PortraitSpot")
	_camera.rotation.x = 0.22
	_lock(true)
	_hud.fade_from_black(2.5)
	await _stage.wait(1.6)
	# the colour reaches Mom and Dad and the boy; then it is a recent photograph, seven people
	_portrait.bloom(FamilyPortrait.Part.PARENTS, 4.0)
	await _portrait.bloom(FamilyPortrait.Part.DANNY, 4.5).finished
	await _stage.wait(1.6)
	await _fade(_recent, 1.0, 3.0)
	_lock(false)
	beat = Beat.PHOTO
	_portrait.use.enabled = true


func _wire(what: Interactable, to: Callable, on: bool) -> void:
	what.enabled = on
	what.interacted.connect(to)


## Another picture in the frame, over the photograph: starts clear, faded in with _fade().
func _over_photo(photo: MeshInstance3D, picture: Texture2D, lift: float) -> MeshInstance3D:
	var over := MeshInstance3D.new()
	over.mesh = photo.mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = picture
	mat.albedo_color = Color(1, 1, 1, 0)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED if picture == null else BaseMaterial3D.SHADING_MODE_PER_PIXEL
	mat.roughness = 0.6
	over.material_override = mat
	_portrait.add_child(over)
	over.transform = photo.transform.translated(Vector3(0, 0, lift))
	return over


func _fade(over: MeshInstance3D, to: float, seconds: float) -> void:
	var t := create_tween()
	t.tween_property(over.material_override, "albedo_color:a", to, seconds).set_trans(Tween.TRANS_SINE)
	await t.finished


func _process(delta: float) -> void:
	var p := _player.global_position
	if beat == Beat.KITCHEN and KITCHEN_FLOOR.has_point(p):
		_parents()
	if beat == Beat.JOIN and p.distance_to(_lily.global_position) < 1.4:
		_connection()
	if is_instance_valid(_reader) and _reader.is_open and _reader.get("_page") != _page:  # letter.gd keeps the page to itself
		_page = _reader.get("_page")
		if AT_PAGE.has(_page):
			_stage.say(AT_PAGE[_page])
	# a nudge if he's stuck
	var stuck: bool = beat in [Beat.KITCHEN, Beat.BOX, Beat.HAND] and not _player.input_locked
	_idle = _idle + delta if stuck else 0.0
	if _idle > HINT_AFTER and not _hinted:
		_hinted = true
		_stage.say({Beat.KITCHEN: DANNY, Beat.BOX: IN_HERE, Beat.HAND: COME_ON}[beat])


func _physics_process(delta: float) -> void:
	if not _leading:
		return
	# he follows a step behind her, his hand in hers (as in reunion.gd)
	var to := _lily.global_position - _player.global_position
	to.y = 0.0
	var dist := to.length()
	if dist > FOLLOW:
		_player.global_position += to.normalized() * (dist - FOLLOW) * minf(1.0, delta * 6.0)
	_player.global_position.y = _lily.global_position.y
	if dist > 0.05:
		_player.rotation.y = lerp_angle(_player.rotation.y, atan2(-to.x, -to.z), 1.0 - exp(-5.0 * delta))


# ---- S16: downstairs ----

func _on_portrait() -> void:
	if beat != Beat.PHOTO:
		if beat > Beat.PARENTS and beat < Beat.CONNECTION:
			_stage.say(THAT_DAY)
		return
	beat = Beat.KITCHEN
	_lock(true)
	_portrait.use.enabled = false
	var zoom := create_tween()
	zoom.tween_property(_camera, "fov", 38.0, 1.6).set_trans(Tween.TRANS_SINE)
	await _stage.wait(3.0)  # he looks, without a word
	for text: String in SPOON:  # a familiar voice, from the kitchen
		await _stage.line(text)
	create_tween().tween_property(_camera, "fov", 70.0, 1.0)
	_lock(false)
	_portrait.use.prompt = "Look again"
	_portrait.use.enabled = true
	_idle = 0.0
	_hud.set_objective("Go to the kitchen")


## Daniel can approach from either side. Join the first aisle his body can actually reach.
func _route_to_parents() -> Array:
	var from := _player.global_transform
	from.origin.y += 0.05 # Clear the floor while checking horizontal clearance.
	for path: Array in [
		[&"DanielHug"],
		[&"ChairAisle", &"DanielHug"],
		[&"CounterAisle", &"DanielHug"],
		[&"InsideTurn", &"ChairAisle", &"DanielHug"],
		[&"TableEndAisle", &"InsideTurn", &"ChairAisle", &"DanielHug"],
		[&"CounterEnd", &"CounterAisle", &"DanielHug"],
	]:
		var motion := _stage.mark(path[0]).global_position - _player.global_position
		motion.y = 0.0
		if not _player.test_move(from, motion):
			return path
	return []


## They are there. He goes to them and holds on (hold E); nothing interrupts it.
func _parents() -> void:
	var route := _route_to_parents()
	if route.is_empty():
		return
	beat = Beat.PARENTS
	_hud.set_objective("")
	_lock(true)
	_hud.set_cutscene(true)
	$"../House/Doors/KitchenDoor".set_open(1.0)
	_stage.face(_claire, _player.global_position, 0.8)
	_stage.face(_thomas, _player.global_position, 0.8)
	for text: String in THERE_YOU_ARE:
		await _stage.line(text)
	_stage.walk(_thomas, [&"HugDad"], 0.9)
	await _stage.walk(_claire, [&"CounterAisle", &"HugMom"], 0.9)
	await _stage.walk(_player, route, 1.2)
	while (_claire.global_position.distance_to(_stage.mark(&"HugMom").global_position) > 0.02
			or _thomas.global_position.distance_to(_stage.mark(&"HugDad").global_position) > 0.02):
		await get_tree().process_frame
	_player.rotation.y = _stage.mark(&"DanielHug").global_rotation.y
	for who: Node3D in [_claire, _thomas]:
		_stage.face(who, _player.global_position, 0.4)
	_player.set_view_mode(1)  # his body shows; the view is the one below
	var mid := _player.global_position + Vector3(0, 1.3, 0)
	_shot(mid + Vector3(1.85, 0.21, -0.70), mid, 50.0)
	_hud.set_letterbox(true, 1.0)
	await Hug.hold_on(_stage, "Hold to hug Mom and Dad", _hold_parents, HOLDING, func(text: String) -> void: _chatter([text]))
	while _chatting:
		await get_tree().process_frame
	var step := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	step.tween_property(_player, "global_position", _player.global_position - Vector3.RIGHT * 0.29, 0.65)
	await step.finished
	_hud.set_letterbox(false, 0.8)
	_shot_end()
	_player.set_view_mode(0)
	for text: String in A_PLACE:
		await _stage.line(text)
	_hud.set_cutscene(false)
	_lock(false)
	$"../Thomas/Talk".enabled = true
	_stage.walk(_claire, [&"CounterAisle", &"ClaireTable"], 0.9)
	_stage.walk(_thomas, [&"ThomasTable"], 0.9)
	await _stage.wait(3.0)
	_arrival()


func _hold_parents() -> Array[Hug.Arm]:
	var to_mom := (_claire.global_position - _player.global_position).normalized()
	var to_dad := (_thomas.global_position - _player.global_position).normalized()
	var back := _player.global_basis.z
	# His parents' outside arms meet at different heights on his jacket. Their
	# inside arms enclose the far side of the group across each other's backs.
	return [
		Hug.wrap_arm(_stage, _body, _claire, "Left", to_mom, "UpperChest", Vector3(0.085, -0.02, 0.066)),
		Hug.wrap_arm(_stage, _body, _thomas, "Right", to_dad, "Chest", Vector3(0.14, 0.03, 0.148)),
		Hug.wrap_arm(_stage, _claire, _body, "Right", back, "UpperChest", Vector3(0.13, 0.016, 0.146)),
		Hug.wrap_arm(_stage, _thomas, _body, "Left", back, "Chest", Vector3(0.13, 0.035, 0.145)),
		Hug.wrap_arm(_stage, _claire, _thomas, "Left", to_dad, "UpperChest", Vector3(0.105, 0.015, 0.138)),
		Hug.wrap_arm(_stage, _thomas, _claire, "Right", to_mom, "Chest", Vector3(0.087, -0.035, 0.067)),
	]


# ---- S17: the girl at the door ----

## A key in the front door: Audrey, and the real Lily, who runs to him.
func _arrival() -> void:
	beat = Beat.DOOR
	$Keys.play()
	await _stage.wait(1.4)
	_front.set_open(1.0)
	$Door.play()
	_audrey.visible = true
	_lily.visible = true
	_stage.stand(_audrey, &"AudreyDoor")
	_stage.stand(_lily, &"LilyDoor")
	# Grandpa has gone to his chair in the living room meanwhile
	_arthur.visible = true
	_stage.stand(_arthur, &"ArthurChair")
	await _stage.line(WE_MADE_IT)
	var to: Node3D = $"../Marks/LilyToDaddy"
	var from_door := _stage.mark(&"HallDoor").global_position - _player.global_position
	from_door.y = 0.0
	to.global_position = _player.global_position + from_door.normalized() * 0.9
	_stage.walk(_lily, [&"LilyHall", &"HallDoor", &"LilyToDaddy"], 2.4)
	await _stage.line(DADDY)
	while _lily.global_position.distance_to(to.global_position) > 0.1:
		await get_tree().process_frame
	_stage.face(_lily, _player.global_position, 0.3)
	beat = Beat.LILY
	$"../Lily/Hug".enabled = true


## He kneels; she throws her arms round his neck. She was at home until just now.
func _hug_lily() -> void:
	$"../Lily/Hug".enabled = false
	_lock(true)
	_hud.set_cutscene(true)
	_hud.set_letterbox(true, 1.0)
	var dir := (_lily.global_position - _player.global_position).slide(Vector3.UP).normalized()
	if dir.is_zero_approx():
		dir = -_player.global_basis.z
	var yaw := atan2(-dir.x, -dir.z)
	_player.rotation.y = yaw
	_stage.face(_lily, _player.global_position, 0.2)
	_player.set_view_mode(1)
	var kneel_at := _lily.global_position - dir * 0.60
	var contact := kneel_at + dir * 0.235 + dir.cross(Vector3.UP) * 0.02
	var mid := kneel_at.lerp(contact, 0.5) + Vector3.UP * 1.06
	var side := _beside(mid, dir, 1.90) - mid
	var frame_hug := func(weight: float) -> void:
		var aim := mid - Vector3.UP * 0.20 * weight
		var offset := side * lerpf(1.0, 0.83, weight) + Vector3.UP * lerpf(0.24, 0.38, weight)
		var half_height := lerpf(1.04, 0.57, weight)
		_cam.fov = clampf(rad_to_deg(2.0 * atan(half_height / offset.length())), 33.0, 95.0)
		_cam.look_at_from_position(aim + offset, aim)
	frame_hug.call(0.0)
	_cam.make_current()
	if _player.global_position.distance_to(kneel_at) > 0.10:
		await _stage.walk(_player, [kneel_at], 1.0)
	await _stage.turn(_stage.facing(_player), yaw, 0.25).finished
	var settle := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	settle.tween_method(frame_hug, 0.0, 1.0, 1.35)
	var posture := _body.find_child("PostureFix", true, false) as PostureFix
	var standing_lean := posture.waist_forward_deg
	var standing_neck := posture.neck_counterbalance
	var lean := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	lean.tween_property(posture, "waist_forward_deg", standing_lean + 20.0, 0.95)
	lean.parallel().tween_property(posture, "neck_counterbalance", 0.18, 0.95)
	await HugKneel.blend(_stage, _body, 1.0, 0.95, 0.455).finished
	# Open her arms in front of his jacket before she leans into the last part of the step.
	await _stage.walk(_lily, [contact + dir * 0.12], 1.12)
	await _stage.turn(_lily, yaw + PI, 0.18).finished
	var arms: Array[Hug.Arm] = [
		_lilys_arm("Right", -dir, Vector3(0.133, 0.126, -0.119), 0.70),
		_lilys_arm("Left", -dir, Vector3(0.132, 0.106, -0.151), 0.78),
		Hug.wrap_arm(_stage, _body, _lily, "Right", dir, "Head", Vector3(0.108, 0.020, 0.120), 0.5, 0.84, Vector3(1.18, 0.02, 0.75)),
		Hug.wrap_arm(_stage, _body, _lily, "Left", dir, "Spine", Vector3(0.084, 0.039, 0.096), 0.6, 0.91, Vector3(1.08, -0.34, 1.25)),
	]
	# His fingers follow the curve of her hair and cardigan back toward her body.
	for i in [2, 3]:
		var outward := dir.cross(Vector3.UP) * (1.0 if i == 2 else -1.0)
		var over_back := -0.14 if i == 2 else 0.07
		var fingers := (-outward + Vector3.UP * 0.51 + dir * over_back).normalized()
		var palm := (-dir - outward * 0.25).slide(fingers).normalized()
		arms[i].hand.global_basis = Basis(fingers.cross(palm), fingers, palm)
	var close := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	close.tween_interval(0.21)
	close.tween_property(_lily, "global_position", contact, 0.54)
	_stage.walk(_audrey, [&"LilyHall", &"AudreyKitchen"], 1.0)
	for text: String in SHOES:
		await _stage.line(text)
	# He opens the arm cradling her head before she steps through the gap.
	var open := create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	for i in 2:
		var arm := arms[i]
		open.tween_property(arm.hand, "position", arm.to_local(arm.hand.global_position + dir * 0.15), 0.4)
	for i in [2, 3]:
		var arm := arms[i]
		var side_out := dir.cross(Vector3.UP) * (1.0 if i == 2 else -1.0)
		var outside := arm.hand.global_position + side_out * 0.18
		open.tween_property(arm.hand, "position", arm.to_local(outside), 0.46)
	await open.finished
	var apart := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	apart.tween_property(_lily, "global_position", contact + dir * 0.28, 0.65)
	await Hug.release(_stage, arms, 0.68).finished
	var straighten := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	straighten.tween_property(posture, "waist_forward_deg", standing_lean, 0.9)
	straighten.parallel().tween_property(posture, "neck_counterbalance", standing_neck, 0.9)
	# Raise the frame with Daniel as he stands back up.
	var widen := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	widen.tween_method(frame_hug, 1.0, 0.0, 0.9)
	await HugKneel.blend(_stage, _body, 0.0, 0.9).finished
	_hud.set_letterbox(false, 0.8)
	_shot_end()
	_player.set_view_mode(0)
	await _stage.line(SAME)
	_stage.face(_audrey, _player.global_position, 0.5)
	for text: String in DRIVE_HOME:
		await _stage.line(text)
	for text: String in THE_BIRD:
		await _stage.line(text)
	_stage.walk(_lily, [&"HallDoor", &"HallMid", &"LivingDoor", &"RoomIn", &"RoomWest", &"LilyMantel"], 2.0)
	await _stage.line(A_BOX)
	_hud.set_cutscene(false)
	_lock(false)
	beat = Beat.BOX
	_idle = 0.0
	_hinted = false
	$"../Arthur/Talk".enabled = true
	$"../Audrey/Talk".enabled = true
	_stage.walk(_audrey, [&"AudreyCounter"], 0.9)
	# she plays with the bird while they talk
	while _lily.global_position.distance_to(_stage.mark(&"LilyMantel").global_position) > 0.1:
		await get_tree().process_frame
	_bird.carry(_lily)


## Her short arms reach up between his, then her palms settle on the front of
## his shoulders and her fingers hook gently over the jacket.
func _lilys_arm(side: String, toward: Vector3, contact: Vector3, seconds: float) -> Hug.Arm:
	var arm := Hug.wrap_arm(_stage, _lily, _body, side, toward, "UpperChest", contact,
		0.25, seconds, Vector3(0.55, -0.36, -0.17))
	var outward := toward.cross(Vector3.UP) * (1.0 if side == "Right" else -1.0)
	arm.hand.global_position = arm.global_position + outward * 0.14 + Vector3.UP * 0.08 - toward * 0.24
	var fingers := (Vector3.UP * 0.62 + toward * 0.76 + outward * 0.25).normalized()
	var palm := toward.slide(fingers).normalized()
	arm.hand.global_basis = Basis(fingers.cross(palm), fingers, palm)
	return arm


# ---- S18: the life in the notebooks ----

func _on_arthur() -> void:
	if beat != Beat.BOX:
		if beat > Beat.READING:
			_stage.say(WHOLE_BOX)
		return
	beat = Beat.NOTEBOOKS
	_lock(true)
	_hud.set_cutscene(true)
	_stage.face(_arthur, _player.global_position, 0.6)
	_stage.play(_arthur, &"Interact", &"Idle")  # he lifts the lid
	for text: String in THE_BOX:
		await _stage.line(text)
	_hud.set_cutscene(false)
	_lock(false)
	$"../Box/Open".enabled = true
	$"../Box/Notes".enabled = true


## The pages his younger self wrote: a chosen few, their dates plain, read at his own pace.
func _open_notebooks() -> void:
	if not is_instance_valid(_reader):
		_reader = LETTER_SCENE.instantiate()
		_reader.get_node("Pages/DeedPage").free()
		var first: Control = _reader.get_node("Pages/LetterPage")
		for i in DIARY.size():
			var page: Control = first if i == 0 else first.duplicate()
			if i > 0:
				_reader.get_node("Pages").add_child(page)
			var words := page.get_node("Text") as RichTextLabel
			var size := 30 - mini(i, 4) * 2  # a child's big hand, growing up
			words.text = "[font_size=%d][b]%s[/b]\n\n[i]%s[/i][/font_size]" % [size, DIARY[i][0], DIARY[i][1]]
			words.add_theme_font_size_override("italics_font_size", size)
		_reader.read_time = 1.5
		add_child(_reader)
		_reader.closed.connect(_close_notebooks)
	_lock(true)
	_page = -1
	_reader.open()
	if not _read:
		beat = Beat.READING
		_stage.say(HE_DID)
		_build_past.call_deferred()  # the old house for the glass, while he reads


func _close_notebooks() -> void:
	_lock(false)
	if _read:
		return
	_read = true
	_lock(true)
	_hud.set_cutscene(true)
	for text: String in EVERYTHING:
		await _stage.line(text)
	# The family gathers for dinner as Lily brings Daniel back to the portrait.
	_garden_id += 1
	await _stage.walk(_eleanor, [&"HallDoor", &"HallMid", &"EleanorDoorway"], 1.3)
	_bird.drop()
	_bird.global_transform = _stage.mark(&"BirdOnTable").global_transform  # Lily sets the bird down
	await _stage.walk(_lily, [&"RoomWest", &"LilyDoorway"], 1.2)
	_stage.face(_eleanor, _lily.global_position, 0.5)
	# everyone but the two of them drifts to the table
	_stage.walk(_eleanor, [&"HallMid", &"HallDoor", &"EleanorTable"], 1.0)
	_stage.walk(_arthur, [&"LivingDoor", &"HallMid", &"HallDoor", &"ArthurTable"], 1.0)
	await _stage.walk(_lily, [&"RoomWest", &"LilyFrame"], 1.2)
	_stage.face(_lily, _portrait.global_position, 0.4)
	await _stage.line(COME_AND_LOOK)
	_hud.set_cutscene(false)
	_lock(false)
	beat = Beat.JOIN
	_hud.set_objective("Join Lily at the portrait")


func _look_at_notes() -> void:
	_hud.say(NOTES, 4.5)
	await _stage.wait(6.0)
	_stage.say(A_HOUSE)


# ---- S19: this way ----

## The neglected house of the opening, in a world of its own for the glass to show: Daniel as he arrived, alone in
## the hall with the front door open behind him, and Lily's echo, who will go in to him.
func _build_past() -> void:
	if is_instance_valid(_past):
		return
	_past = SubViewport.new()
	_past.own_world_3d = true
	_past.size = Vector2i(960, 720)
	_past.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(_past)
	var house := HouseMap.make_house(0)
	_past.add_child(house)
	for n in house.find_children("*", "AudioStreamPlayer3D", true, false) + house.find_children("*", "AudioStreamPlayer", true, false):
		n.set("autoplay", false)
		n.call("stop")  # the old house is seen, not heard
	(house.get_node("Doors/FrontDoor") as Node3D).set("locked", false)
	house.get_node("Doors/FrontDoor").call("set_open", 1.0)
	house.get_node("Doors/LivingRoomDoor").call("set_open", 1.0)
	var alone: Node3D = load("res://scenes/characters/daniel.tscn").instantiate()
	_past.add_child(alone)
	alone.global_position = _stage.mark(&"PastDaniel").global_position
	(alone.get_node("AnimationPlayer") as AnimationPlayer).play(&"Sad_Idle")
	_echo = (load(Cast.LILY) as PackedScene).instantiate()
	_past.add_child(_echo)
	_echo.global_position = _stage.mark(&"PastPorch").global_position
	_echo.add_child(Ghost.new())
	var view := Camera3D.new()
	view.fov = 52.0
	_past.add_child(view)
	view.look_at_from_position(_stage.mark(&"PastView").global_position, _stage.mark(&"PastDaniel").global_position + Vector3(0, 1.25, 0))
	(_glass.material_override as StandardMaterial3D).albedo_texture = _past.get_texture()


## She touches the glass; it shows where her guide came from. The real Lily stays beside him throughout.
func _connection() -> void:
	beat = Beat.CONNECTION
	_portrait.use.enabled = false  # from here the photograph is only a photograph
	_hud.set_objective("")
	_lock(true)
	_hud.set_cutscene(true)
	_build_past()
	# he kneels beside her and looks up at the frame
	var spot := _stage.mark(&"DanielFrame")
	var look := _look_angles(spot.global_position + Vector3(0, 1.0, 0), _portrait.global_position)
	var t := create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t.tween_property(_player, "global_position", spot.global_position, 1.2)
	t.tween_property(_camera, "position:y", 1.0, 1.2)
	t.tween_method(func(a: float) -> void: _player.rotation.y = a, _player.rotation.y,
		_player.rotation.y + angle_difference(_player.rotation.y, look.x), 1.2)
	t.tween_property(_camera, "rotation:x", look.y, 1.2)
	t.tween_property(_camera, "fov", 55.0, 1.2)
	await t.finished
	var touch := _stage.reach(_lily, "Left", $"../Marks/GlassReach", $"../Marks/GlassElbow", 1.0)
	await _stage.wait(1.4)
	_past.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	await _fade(_glass, 1.0, 2.5)  # the glass darkens into the house as it was
	await _stage.line(SOONER)  # his own voice, as he arrived
	for text: String in ON_YOUR_OWN:
		await _stage.line(text)
	_stage.play(_lily, &"Interact", &"Idle")  # the same small beckoning
	_stage.walk(_echo, [&"PastDoor", &"PastHall", &"PastBeckon"], 1.5)  # her echo goes in to him, through the open door
	await _stage.line(THIS_WAY)
	while _echo.global_position.distance_to(_stage.mark(&"PastBeckon").global_position) > 0.1:
		await get_tree().process_frame
	_stage.face(_echo, _stage.mark(&"PastDaniel").global_position, 0.5)
	_stage.play(_echo, &"Interact", &"Idle")
	await _stage.wait(2.6)
	await _fade(_glass, 0.0, 2.5)  # the glass clears: the seven of them again
	_past.queue_free()
	_stage.release(touch, 0.8)
	_stage.face(_lily, _player.global_position, 0.6)
	for text: String in DID_HE:
		await _stage.line(text)
	await _stage.wait(1.2)
	# called to dinner; she offers him her hand
	for who: Node3D in [_audrey, _claire, _thomas]:
		_stage.stand(who, StringName(who.name + "Dinner"))
	await _stage.sit(_thomas, _stage.mark(&"ThomasSeat"), 0.1)
	for text: String in GETTING_COLD:
		await _stage.line(text)
	var up := create_tween().set_parallel()
	up.tween_property(_camera, "position:y", _eye, 1.0)
	up.tween_property(_camera, "fov", 70.0, 1.0)
	up.tween_property(_camera, "rotation:x", -0.2, 1.0)
	_lily.set_meta(&"hand", _stage.reach(_lily, "Left", $"../Player/Camera3D/HandHold", $"../Player/Camera3D/HandElbow", 0.8))
	_hud.set_cutscene(false)
	_lock(false)
	beat = Beat.HAND
	_idle = 0.0
	_hinted = false
	$"../Lily/Hand".enabled = true


## He takes her hand and goes to the table. The last thing the player does is leave the portrait.
func _take_hand() -> void:
	$"../Lily/Hand".enabled = false
	beat = Beat.DINNER
	_lock(true)
	_hud.set_cutscene(true)
	await _stage.line(COMING)
	_leading = true
	await _stage.walk(_lily, [&"RoomWest", &"RoomIn", &"LivingDoor", &"HallMid", &"HallDoor", &"TableEnd"], 1.0)
	_leading = false
	beat = Beat.END
	_stage.release(_lily.get_meta(&"hand"), 0.5)
	await _pull_back()
	var title: Label = $Title/Name
	await _stage.wait(3.5)
	await create_tween().tween_property(title, "modulate:a", 0.0, 1.8).finished
	Transition.travel(MENU_SCENE)


## Leave the family at dinner, back down the hall, then rise beyond the porch to reveal the house.
func _pull_back() -> void:
	const DURATION := 20.0
	var path: Path3D = $"../EndingDolly"
	var curve := path.curve.duplicate() as Curve3D
	curve.set_point_position(0, path.to_local(_camera.global_position))
	var length := curve.get_baked_length()
	var first_look := _camera.global_basis.orthonormalized()
	var first_fov := _camera.fov
	_front.set_open(1.0)
	_cam.global_transform = _camera.global_transform
	_cam.fov = first_fov
	_cam.make_current()
	_hud.set_fade_colour(Color.BLACK)
	var move_camera := func(distance: float) -> void:
		var at := path.to_global(curve.sample_baked(distance, true))
		var look := Vector3(4.3, 1.35, 3.3).lerp(Vector3(0, 1.5, 2.4), smoothstep(1.0, 4.2, distance))
		look = look.lerp(Vector3(0, 3.4, 2.0), smoothstep(6.0, length, distance))
		_cam.global_position = at
		_cam.global_basis = first_look.slerp(Basis.looking_at(look - at), smoothstep(0.0, 1.2, distance))
		_cam.fov = lerpf(first_fov, 57.0, smoothstep(0.0, 4.0, distance)) + 5.0 * smoothstep(7.0, length, distance)
	var shot := create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	shot.tween_method(move_camera, 0.0, length, DURATION)
	shot.tween_callback(func() -> void: _hud.fade_to_black(4.5)).set_delay(DURATION - 4.5)
	shot.tween_property($Title/Name, "modulate:a", 1.0, 2.8).set_delay(DURATION - 3.2)
	await shot.finished


# ---- shared ----

## Someone busy with their hands (Grandma at the counter): bends to it, straightens, again.
func _busy(who: Node3D) -> void:
	_garden_id += 1
	var id := _garden_id
	var anim: AnimationPlayer = who.get_node("AnimationPlayer")
	while id == _garden_id and is_inside_tree():
		anim.play(&"Interact", 0.4)
		await _stage.wait(anim.get_animation(&"Interact").length + randf_range(1.0, 2.5))
		if id == _garden_id:
			anim.play(&"Idle", 0.5)
			await _stage.wait(randf_range(0.8, 1.6))


## Lines waiting their turn (while he holds on).
func _chatter(lines: Array) -> void:
	_pending.append_array(lines)
	if _chatting:
		return
	_chatting = true
	while not _pending.is_empty():
		await _stage.line(_pending.pop_front())
	_chatting = false


func _shot(from: Vector3, at: Vector3, fov: float) -> void:
	_cam.fov = fov
	_cam.look_at_from_position(from, at)
	_cam.make_current()


## A three-quarter view from Lily's side shows her hand against his sleeve.
## Test both shoulders and both heights as the camera lowers with Daniel.
func _beside(mid: Vector3, along: Vector3, far: float) -> Vector3:
	var space := _player.get_world_3d().direct_space_state
	var best := mid
	for angle: float in [54, -54, 70, -70, 38, -38, 100, -100, 123, -123, 16, -16, 155]:
		var axis := along.rotated(Vector3.UP, deg_to_rad(angle))
		var across := axis.cross(Vector3.UP)
		var length := far
		for height: float in [-0.28, 0.04]:
			for width: float in [-0.23, 0.0, 0.23]:
				var from := mid + Vector3.UP * height + across * width
				var to := mid + Vector3.UP * (height + 0.30) + axis * far
				var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(from, to, 1, [_player.get_rid()]))
				if not hit.is_empty():
					length = minf(length, maxf(0.0, (hit.position - from).dot(axis) - 0.12))
		for person: Node3D in [_claire, _thomas, _audrey, _eleanor]:
			var offset := (person.global_position - mid).slide(Vector3.UP)
			var ahead := offset.dot(axis)
			if person.visible and ahead > 0.35 and (offset - axis * ahead).length() < 0.37:
				length = minf(length, maxf(0.0, ahead - 0.42))
		var at := mid + axis * length
		if at.distance_to(mid) > best.distance_to(mid):
			best = at
		if length >= 1.45:
			return at
	if best.is_equal_approx(mid):
		return mid + along * 0.30
	return best


func _shot_end() -> void:
	_camera.make_current()


func _lock(on: bool) -> void:
	_player.input_locked = on
	_interactor.locked = on


static func _look_angles(eye: Vector3, target: Vector3) -> Vector2:
	var d := target - eye
	return Vector2(atan2(-d.x, -d.z), atan2(d.y, Vector2(d.x, d.z).length()))
