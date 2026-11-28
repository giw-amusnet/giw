extends "res://scripts/house_map.gd"
## Saturday 12 May 2001 (Story_Script.md, S03 "The Name on the Packet" and S04 "One Pot"). Daniel is eight again,
## Danny, played in third person (Ansel's model), and comes to in front of the portrait at a child's height. Grandma
## sits out in the front garden by her untended pots, talking to her sister Maggie, who died this spring. He talks to
## her (Talk), looks in her seed tin (Maggie's packet, "Cosmos"), finds the cosmos in her gardening magazine (a
## full-screen reader: A / D turn, E keeps it open there) and puts the open page on her table. She chooses one pot;
## he holds it steady while she fills it and sows the seeds, and she sets it by the front door. Once she has thanked
## him, touching the portrait takes him back to the present, changed (Story.grandma_saved); before that the glass
## stays solid ("I'm not ready to go.").

const ARRIVE: PackedStringArray = ["Grandma?"]
const HANDS: PackedStringArray = ["These are my hands. When I was little."]
const CALLING := "Grandma: I nearly phoned you this morning, Maggie."
const TALK := [
	"\"Grandma?\"",
	"Grandma: Hello, Danny.",
	"Her voice. She's been gone since 2009.",
	"\"Are you all right?\"",
	"Grandma: Not very, today.",
	"\"Because of Aunt Maggie?\"",
	"Grandma: Yes.",
]
const STAY := "Grandma: You can stay, if you like."
const PACKET := [
	"\"Did she send you these?\"",
	"Grandma: Every spring. Always more than I had room for.",
	"\"Did she grow them too?\"",
	"Grandma: All along her path. You could hardly get to the door.",
]
const SAME: PackedStringArray = ["The same flowers."]
const PAGE_LINES := {0: ["Our path never looked that tidy."], 1: ["Grandma's bench is still under the window."]}
const SHOW := ["\"These are the ones, aren't they?\"", "Grandma: Yes. That's them."]
const ONE_POT := "Grandma: One pot. I could manage one."
const HOLD_IT := "Grandma: Would you hold this steady, Danny?"
const LET_GO := "Grandma: There. That's enough. You can let go."
const BY_THE_DOOR := ["\"Does it go by the door?\"", "Grandma: For now. I'll see it when I make the tea."]
const WISH := "Grandma: I wish I could tell her."
const THANKS := "Grandma: Thank you for holding that."
const LOOK_AGAIN: PackedStringArray = ["The photograph. I need to look at it again."]
const NOT_READY: PackedStringArray = ["I'm not ready to go."]
const LATER: PackedStringArray = ["Grandma: I'm going to sit out here a little longer."]
const HINT_MAGAZINE: PackedStringArray = ["Cosmos. There was a picture of them in the magazine."]
const HINT_HOLD: PackedStringArray = ["Grandma: Just hold the sides for me."]
const HINT_AFTER := 45.0

enum Beat { ARRIVED, TALKED, PACKET_SEEN, KEPT, SHOWN, HOLDING, PLANTED, THANKED, LEAVING }
var beat := Beat.ARRIVED

@onready var _player: CharacterBody3D = $Player
@onready var _body: Node3D = $Player/Body/Heir
@onready var _interactor: Interactor = $Player.find_child("Interactor", true, false)
@onready var _hud: CanvasLayer = $HUD
@onready var _stage: Stage = $Stage
@onready var _eleanor: Node3D = $Eleanor
@onready var _talk: Interactable = $Eleanor/Talk
@onready var _tin: Node3D = $Garden/SeedTin
@onready var _packet: Node3D = $Garden/SeedTin/Packet
@onready var _photo: Node3D = $Garden/MaggiePhoto
@onready var _magazine: Node3D = $Garden/Magazine
@onready var _open: Node3D = $OpenMagazine
@onready var _reader: Magazine = $Reader
@onready var _place: Interactable = $Garden/PlaceSpot
@onready var _chosen: Node3D = $Garden/ChosenPot  # carried.gd: she carries it to the door
@onready var _pot: FlowerPot = $Garden/ChosenPot/Pot
@onready var _steady: Interactable = $Garden/ChosenPot/Steady
@onready var _portrait: FamilyPortrait = get_tree().get_first_node_in_group(&"family_portrait")
@onready var _front: Node3D = $House/Doors/FrontDoor

var _idle := 0.0
var _hinted := false
var _called := false
var _look_again_said := false
var _holding: Array[TwoBoneIK3D] = []  # his hands on the open magazine


func _ready() -> void:
	# The May porch has clear spring light while the present keeps its own atmosphere.
	var world: WorldEnvironment = $House/WorldEnvironment
	var spring := world.environment.duplicate() as Environment
	spring.fog_enabled = false
	spring.volumetric_fog_enabled = false
	world.environment = spring
	Cast.dress(_player)
	Cast.younger(_eleanor)
	$Player/CameraPivot.position.y = 1.0  # an eight-year-old: the camera lower and closer
	$Player/CameraPivot/SpringArm3D.spring_length = 1.8
	_hud.watch(_interactor)
	_portrait.set_dust(0.0)  # new, and on the wall where it'll hang for twenty-five years
	_portrait.use.mode = Interactable.Mode.PRESS
	_portrait.use.prompt = "Touch the glass"
	_portrait.use.one_shot = false
	_portrait.use.max_distance = 3.2
	_portrait.use.enabled = true
	_portrait.use.interacted.connect(_on_portrait)
	_front.locked = false
	_front.set_open(1.0)
	$House/Doors/LivingRoomDoor.set_open(1.0)
	_talk.interacted.connect(_on_talk)
	_tin.get_node("Look").enabled = false
	_tin.get_node("Look").interacted.connect(_on_packet)
	_magazine.get_node("Take").enabled = false
	_magazine.get_node("Take").prompt = "Open the magazine"
	_magazine.get_node("Take").one_shot = false
	_magazine.get_node("Take").interacted.connect(_on_magazine)
	_reader.inspected.connect(func(page: int) -> void: _hud.say(PAGE_LINES[page]))
	_reader.kept.connect(_on_kept)
	_reader.closed.connect(func() -> void: if beat != Beat.KEPT: _lock(false))
	_place.enabled = false
	_place.interacted.connect(_on_place)
	_steady.enabled = false
	_steady.interacted.connect(_on_steady)
	for t: Thought in [$Search/Photo, $Search/Pot, $Search/Can]:
		t.enabled = t.name == "Can"
	_open.visible = false
	# Grandma on the bench, Maggie's photo in her hand
	_photo.carry(_eleanor)
	_stage.stand(_eleanor, &"EleanorSeat")
	SitPose.on(_eleanor).influence = 1.0
	_stage.play(_eleanor, &"Sad_Idle", &"")
	_stage.stand(_player, &"ChildStart")
	_hud.set_fade_colour(Color(1.0, 0.97, 0.9))
	_hud.fade_from_black(2.4)
	await _stage.wait(1.2)
	_hud.set_fade_colour(Color.BLACK)
	_hud.say(ARRIVE, 2.0)
	await _stage.wait(2.6)
	_hud.caption("12 May 2001", 3.0)
	await _stage.wait(1.0)
	_hud.say(HANDS)
	await _stage.wait(6.0)
	_call_maggie()


func _process(delta: float) -> void:
	if not _called and _player.global_position.x > -1.9:
		_call_maggie()
	if beat == Beat.THANKED and not _look_again_said and _player.global_position.z < 6.0:
		_look_again_said = true
		_hud.say(LOOK_AGAIN)
	# a nudge if he's stuck
	if beat in [Beat.PACKET_SEEN, Beat.HOLDING] and not _player.input_locked and not _reader.is_open:
		_idle += delta
		if _idle > HINT_AFTER and not _hinted:
			_hinted = true
			_hud.say(HINT_MAGAZINE if beat == Beat.PACKET_SEEN else HINT_HOLD)
			if beat == Beat.PACKET_SEEN:
				Highlight.set_on(_magazine, 0.45)


## Through the open front door: she's talking to her sister. Then she puts the photograph down on her table.
func _call_maggie() -> void:
	if _called:
		return
	_called = true
	_hud.say([CALLING], 3.4)
	await _stage.wait(4.0)
	_photo.drop()
	_photo.global_transform = $Marks/PhotoOnTable.global_transform
	_talk.enabled = true


func _on_talk() -> void:
	if beat != Beat.ARRIVED:
		if beat == Beat.THANKED:
			_hud.say(LATER)
		return
	_talk.enabled = false
	_lock(true)
	_hud.set_cutscene(true)
	_stage.face(_player, _eleanor.global_position, 0.4)
	_called = true
	for line: String in TALK:
		await _stage.line(line)
	# she makes room on the bench beside her
	var shift := create_tween()
	shift.tween_property(_eleanor, "global_position", _stage.mark(&"EleanorMadeRoom").global_position, 1.0)
	await _stage.line(STAY)
	beat = Beat.TALKED
	_tin.get_node("Look").enabled = true
	$Search/Photo.enabled = true
	_hud.set_cutscene(false)
	_lock(false)


## The packet, close: "Cosmos — Maggie", in her sister's hand.
func _on_packet() -> void:
	if beat != Beat.TALKED:
		return
	_tin.get_node("Look").enabled = false
	_lock(true)
	_hud.set_cutscene(true)
	$Cameras/Packet.make_current()
	await _stage.wait(2.8)
	(_player.find_child("ThirdPersonCamera", true, false) as Camera3D).make_current()
	for line: String in PACKET:
		await _stage.line(line)
	beat = Beat.PACKET_SEEN
	_idle = 0.0
	_magazine.get_node("Take").enabled = true
	_hud.set_cutscene(false)
	_lock(false)


func _on_magazine() -> void:
	_lock(true)
	$Sounds/Paper.play()
	_reader.open()


## He keeps it open at the cosmos and carries it, open, to her table.
func _on_kept() -> void:
	beat = Beat.KEPT
	Highlight.set_on(_magazine, 0.0)
	_magazine.visible = false
	_magazine.get_node("Take").enabled = false
	_open.visible = true
	_open.carry(_body)
	for side in ["Left", "Right"]:
		_holding.append(_stage.reach(_body, side, _open.edge(side), get_node("Player/Body/Elbow" + side), 0.4))
	$Sounds/Paper.play()
	_lock(false)
	await _stage.wait(0.3)
	_hud.say(SAME)
	_place.enabled = true


func _on_place() -> void:
	_place.enabled = false
	_lock(true)
	_hud.set_cutscene(true)
	for ik in _holding:
		_stage.release(ik, 0.3)
	_holding.clear()
	_open.drop()
	_open.global_transform = $Marks/MagazineOpen.global_transform
	$Sounds/Paper.play()
	await _stage.line(SHOW[0])
	_stage.face(_eleanor, _open.global_position, 0.6)
	var touch := _stage.reach(_eleanor, "Right", $Marks/PacketReach, $Marks/PacketElbow, 0.8)
	await _stage.line(SHOW[1])
	await _stage.wait(2.4)  # she reads a moment
	_stage.release(touch, 0.5)
	_packet.bone = &"LeftHand"
	_packet.carry(_eleanor)
	await _stage.stand_up(_eleanor, 1.2)
	await _stage.walk(_eleanor, [&"EleanorBeforeSeat", &"EleanorBench"], 0.8)
	_stage.face(_eleanor, _pot.global_position, 0.4)
	_stage.play(_eleanor, &"Interact", &"Idle")
	await _stage.wait(1.6)
	await _stage.line(ONE_POT)
	_stage.face(_eleanor, _player.global_position, 0.6)
	await _stage.line(HOLD_IT)
	beat = Beat.SHOWN
	_hud.set_cutscene(false)
	_lock(false)
	beat = Beat.HOLDING
	_idle = 0.0
	_hinted = false
	_steady.enabled = true


## Both hands on the pot while she fills it and sows Maggie's seeds.
func _on_steady() -> void:
	_steady.enabled = false
	_lock(true)
	_hud.set_cutscene(true)
	await _stage.walk(_player, [&"DannyPot"], 1.0)
	await _stage.face(_player, _pot.global_position, 0.4).finished
	var hands := [_stage.reach(_body, "Left", $Garden/ChosenPot/LeftSide, $Marks/DannyElbowLeft, 0.6),
		_stage.reach(_body, "Right", $Garden/ChosenPot/RightSide, $Marks/DannyElbowRight, 0.6)]
	await _stage.wait(0.8)
	_stage.face(_eleanor, _pot.global_position, 0.4)
	for i in 2:  # two scoops of compost
		_stage.play(_eleanor, &"Interact", &"Idle")
		create_tween().tween_property(_pot, "soil", 0.5 * (i + 1), 1.6).set_delay(1.0)
		await _stage.wait(2.8)
	_stage.play(_eleanor, &"Interact", &"Idle")  # the seeds, from Maggie's packet
	await _stage.wait(3.0)
	await _stage.line(LET_GO)
	for ik: TwoBoneIK3D in hands:
		_stage.release(ik, 0.5)
	beat = Beat.PLANTED
	_hud.set_cutscene(false)
	await _stage.line(BY_THE_DOOR[0])
	await _stage.line(BY_THE_DOOR[1])
	_tuck_packet()
	# she takes it to the front door, then back past the table
	_chosen.carry(_eleanor)
	await _stage.walk(_eleanor, [&"EleanorPath", &"EleanorDoor"], 0.8)
	_stage.play(_eleanor, &"Interact", &"Idle")
	await _stage.wait(1.0)
	_chosen.drop()
	_chosen.global_transform = $Marks/PotByDoor.global_transform
	$Search/Pot.global_position = _pot.global_position + Vector3(0, 0.15, 0)
	$Search/Pot.enabled = true
	await _stage.wait(0.8)
	await _stage.walk(_eleanor, [&"EleanorPath", &"EleanorTable"], 0.8)
	_stage.face(_eleanor, _photo.global_position, 0.6)
	_stage.play(_eleanor, &"Sad_Idle", &"")
	await _stage.line(WISH)
	await _stage.wait(3.5)
	_stage.face(_eleanor, _player.global_position, 0.8)
	_stage.play(_eleanor, &"Idle", &"")
	await _stage.line(THANKS)
	await _stage.walk(_eleanor, [&"EleanorBeforeSeat"], 0.8)
	await _stage.sit(_eleanor, _stage.mark(&"EleanorSeat"), 1.2)
	beat = Beat.THANKED
	_talk.enabled = true
	_lock(false)


## The packet goes back in the tin.
func _tuck_packet() -> void:
	_packet.drop()
	_packet.global_transform = $Marks/PacketBack.global_transform


func _on_portrait() -> void:
	if beat != Beat.THANKED:
		_hud.say(NOT_READY)
		return
	beat = Beat.LEAVING
	_portrait.use.enabled = false
	_lock(true)
	_hud.set_cutscene(true)
	await _stage.face(_player, _portrait.global_position, 0.3).finished
	_stage.reach(_body, "Right", $Marks/GlassTouch, $Marks/GlassElbow, 0.6)
	$Sounds/Swell.play()
	var focus := create_tween()
	focus.tween_method(_hud.set_focus, 0.0, 1.0, 2.0)
	await _stage.wait(1.6)
	_hud.fade_to_black(1.2)
	for n in get_tree().get_nodes_in_group(&"ambience"):
		if n is AudioStreamPlayer or n is AudioStreamPlayer3D:
			create_tween().tween_property(n, "volume_db", -60.0, 1.2)
	await _stage.wait(1.6)
	_hud.set_focus(0.0)
	Story.grandma_saved = true
	Story.back_from_past = true
	Era.current = Era.Period.NOW
	get_tree().change_scene_to_file(Story.present_house_scene())


func _lock(on: bool) -> void:
	_player.input_locked = on
	_interactor.locked = on
