extends "res://scripts/house_map.gd"
## Saturday 12 May 2001 (Story_Script.md, S03 "The Name on the Packet" and S04 "One Pot"). Daniel is eight again,
## Danny, played in third person (Ansel's model), and comes to in front of the portrait at a child's height. Grandma
## sits on her garden bench, talking to her sister Maggie, who died this spring. He talks to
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
const HINT_MAGAZINE: PackedStringArray = ["The gardening magazine. I saw it on the coffee table in the sitting room."]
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
@onready var _tin: Node3D = $QuestProps/SeedTin
@onready var _packet: Node3D = $QuestProps/SeedTin/Packet
@onready var _photo: Node3D = $QuestProps/MaggiePhoto
@onready var _magazine: Node3D = $LivingRoom/Magazine
@onready var _open: Node3D = $OpenMagazine
@onready var _reader: Magazine = $Reader
@onready var _place: Interactable = $QuestProps/PlaceSpot
@onready var _chosen: Node3D = $QuestProps/ChosenPot
@onready var _pot: FlowerPot = $QuestProps/ChosenPot/Pot
@onready var _steady: Interactable = $QuestProps/ChosenPot/Steady
@onready var _portrait: FamilyPortrait = get_tree().get_first_node_in_group(&"family_portrait")
@onready var _front: Node3D = $House/Doors/FrontDoor

@onready var _socket: RemoteTransform3D = $Eleanor/PotSocket
@onready var _anim: AnimationPlayer = $Eleanor/AnimationPlayer
@onready var _planting_hand: Marker3D = $QuestProps/PlantingHand
var _stoop := PostureFix.new()
var _idle := 0.0
var _hinted := false
var _called := false
var _look_again_said := false
var _holding: Array[TwoBoneIK3D] = []  # his hands on the open magazine


func _ready() -> void:
	Cast.dress(_player)
	Cast.younger(_eleanor)
	$Player/CameraPivot.position.y = 1.0  # an eight-year-old: the camera lower and closer
	$Player/CameraPivot/SpringArm3D.spring_length = 1.8
	_hud.watch(_interactor)
	_portrait.set_dust(0.0)  # new, and on the wall where it'll hang for twenty-five years
	_portrait.use.mode = Interactable.Mode.PRESS
	_portrait.use.prompt = "Touch the glass"
	_portrait.use.one_shot = false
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
	_reader.inspected.connect(func(page: int) -> void: _stage.thoughts(PAGE_LINES[page]))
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
	_stoop.shoulder_amount = 0.0
	_stoop.waist_forward_deg = 30.0
	_stoop.neck_counterbalance = 0.15
	_stoop.influence = 0.0
	_eleanor.find_child("GeneralSkeleton", true, false).add_child(_stoop)
	_anim.add_animation_library(&"Garden", preload("res://assets/animations/ual/UAL1_Standard.glb"))
	_stage.play(_eleanor, &"Sad_Idle", &"")
	_stage.stand(_player, &"ChildStart")
	_hud.set_fade_colour(Color(1.0, 0.97, 0.9))
	_hud.fade_from_black(2.4)
	await _stage.wait(1.2)
	_hud.set_fade_colour(Color.BLACK)
	_stage.thoughts(ARRIVE, 2.0)
	await _stage.wait(2.6)
	_hud.caption("12 May 2001", 3.0)
	await _stage.wait(1.0)
	_stage.thoughts(HANDS)
	await _stage.wait(6.0)
	_call_maggie()


func _process(delta: float) -> void:
	if not _called and _player.global_position.x > -1.9:
		_call_maggie()
	if beat == Beat.THANKED and not _look_again_said and _portrait.near(_player.global_position):
		_look_again_said = true
		_stage.thoughts(LOOK_AGAIN)
	# a nudge if he's stuck
	if beat in [Beat.PACKET_SEEN, Beat.HOLDING] and not _player.input_locked and not _reader.is_open:
		_idle += delta
		if _idle > HINT_AFTER and not _hinted:
			_hinted = true
			_stage.thoughts(HINT_MAGAZINE if beat == Beat.PACKET_SEEN else HINT_HOLD)
			if beat == Beat.PACKET_SEEN:
				Highlight.set_on(_magazine, 0.45)


## Through the open front door: she's talking to her sister. Then she puts the photograph down on her table.
func _call_maggie() -> void:
	if _called:
		return
	_called = true
	_stage.thoughts([CALLING], 3.4)
	await _stage.wait(4.0)
	_photo.drop()
	_photo.global_transform = $Marks/PhotoOnTable.global_transform
	_talk.enabled = true


func _on_talk() -> void:
	if beat != Beat.ARRIVED:
		if beat == Beat.THANKED:
			_stage.thoughts(LATER)
		return
	_talk.enabled = false
	_lock(true)
	_hud.set_cutscene(true)
	_player.frame_subject(_eleanor, 1.0)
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
	(_player.find_child("ThirdPersonCamera" if _player.view == 1 else "Camera3D", true, false) as Camera3D).make_current()
	_player.frame_subject(_eleanor, 1.0)
	for line: String in PACKET:
		await _stage.line(line)
	beat = Beat.PACKET_SEEN
	_hud.set_objective("Find the gardening magazine on the coffee table in the sitting room.")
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
	_hud.set_objective("Show Grandma the cosmos page.")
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
	_stage.thoughts(SAME)
	_place.enabled = true


func _on_place() -> void:
	_place.enabled = false
	_lock(true)
	_hud.set_cutscene(true)
	_hud.set_objective("")
	var table := _stage.mark(&"MagazineOpen")
	if not await _walk_to_workspot(&"DannyPage"):
		_place.enabled = true
		_hud.set_objective("Show Grandma the cosmos page.")
		_hud.set_cutscene(false)
		_lock(false)
		return
	await _stage.face(_player, table.global_position, 0.24).finished
	_player.frame_subject(table, 0.16, Vector3(0.83, 0.74, -0.98))
	_open.drop()
	# Rotate the pages above the table, then lower them flat between the tin and the frame.
	var above := table.global_transform
	above.origin.y += 0.16
	var put_down := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	put_down.tween_property(_open, "global_transform", above, 0.38)
	put_down.parallel().tween_property(_open, "fold_degrees", 0.0, 0.38)
	var release_at := table.global_transform
	release_at.origin.y += 0.045
	put_down.tween_property(_open, "global_transform", release_at, 0.28)
	await put_down.finished
	# Slide his wrists back over the near edge as the pages settle.
	var toward_danny := (_player.global_position - table.global_position).slide(Vector3.UP).normalized()
	var settle := create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	for side in ["Left", "Right"]:
		var edge: Node3D = _open.edge(side)
		var clear := edge.global_position + Vector3.UP * 0.13 + toward_danny * 0.28
		settle.tween_property(edge, "position", edge.get_parent().to_local(clear), 0.26)
	settle.tween_property(_open, "global_transform", table.global_transform, 0.18).set_delay(0.09)
	await settle.finished
	$Sounds/Paper.play()
	for ik in _holding:
		_stage.release(ik, 0.24)
	_holding.clear()
	await _stage.wait(0.24)
	await _walk_to_workspot(&"DannyWatch")
	await _stage.face(_player, _eleanor.global_position, 0.24).finished
	_player.frame_subject(_eleanor, 0.89, Vector3(1.6, 0.38, 1.15))
	await _stage.line(SHOW[0])
	await _stage.line(SHOW[1])
	await _stage.wait(0.8)
	await _stage.stand_up(_eleanor, 1.1)
	_player.frame_subject(_eleanor, 0.95, Vector3(1.6, 0.38, 1.15))
	await _stage.walk(_eleanor, [&"EleanorTable"], 0.68)
	await _stage.face(_eleanor, _packet.global_position, 0.4).finished
	# She is beside the table before she leans across its edge for the packet.
	_planting_hand.global_position = _packet.global_position + Vector3(0.02, 0.04, 0.04)
	var touch := _stage.reach(_eleanor, "Left", _planting_hand, $Eleanor/ElbowLeft, 0.48)
	create_tween().tween_property(_stoop, "influence", 1.0, 0.48)
	await _stage.wait(0.56)
	_packet.bone = &"LeftHand"
	_packet.carry(_eleanor)
	_stage.release(touch, 0.5)
	create_tween().tween_property(_stoop, "influence", 0.0, 0.58)
	await _stage.walk(_eleanor, [&"TableAisle", &"BenchAisle", &"EleanorBench"], 0.8)
	await _stage.face(_eleanor, _chosen.global_position, 0.4).finished
	await _stage.line(ONE_POT)
	await _stage.line(HOLD_IT)
	beat = Beat.HOLDING
	_idle = 0.0
	_hinted = false
	_steady.enabled = true
	_hud.set_cutscene(false)
	_lock(false)
	_hud.set_objective("Steady the pot for Grandma.")


func _on_steady() -> void:
	_steady.enabled = false
	_lock(true)
	_hud.set_cutscene(true)
	_hud.set_objective("")
	_player.frame_subject(_chosen, 0.31, Vector3(1.15, 0.84, 0.32))
	if not await _walk_to_workspot(&"DannyReady"):
		_steady.enabled = true
		_hud.set_objective("Steady the pot for Grandma.")
		_hud.set_cutscene(false)
		_lock(false)
		return
	await _stage.face(_player, _chosen.global_position, 0.35).finished
	_chosen.global_rotation.y = _stage.facing(_player).global_rotation.y
	var hands := await _grasp(_body, $Player/Body)
	await _scoop_compost()
	await _sow_seeds()
	await _stage.line(LET_GO)
	await _release_grasp(hands, true)
	beat = Beat.PLANTED
	# Danny can follow her or walk away as soon as his hands are free.
	_player.input_locked = false
	_hud.set_cutscene(false)
	await _stage.line(BY_THE_DOOR[0])
	await _stage.line(BY_THE_DOOR[1])
	var free_arms := await _carry_pot()
	if _player.is_framing(_chosen):
		_player.frame_subject(_eleanor, 0.94, Vector3(1.6, 0.38, 1.15))
	$Search/Pot.global_position = _pot.global_position + Vector3(0, 0.15, 0)
	$Search/Pot.enabled = true
	await _stage.walk(_eleanor, [&"PorchTop", &"PorchStep", &"StepFoot", &"EleanorPath", &"TableAisle", &"EleanorTable"], 0.72, &"Sad_Walk", &"Sad_Idle")
	await _stage.face(_eleanor, _photo.global_position, 0.55).finished
	await _stage.line(WISH)
	await _stage.wait(1.2)
	await _stage.face(_eleanor, _player.global_position, 0.55).finished
	_stage.play(_eleanor, &"Idle", &"")
	await _stage.line(THANKS)
	await _stage.walk(_eleanor, [&"EleanorBeforeSeat"], 0.72)
	await _stage.sit(_eleanor, _stage.mark(&"EleanorSeat"), 1.2)
	free_arms.queue_free()
	beat = Beat.THANKED
	_talk.enabled = true
	_lock(false)


## The wrist crosses the bucket wall only above the rim. Inside the mouth both
## the descent into the earth and the lift out are vertical.
func _scoop_compost() -> void:
	var bucket: Node3D = $House/Garden/Compost
	var handful: MeshInstance3D = $QuestProps/PlantingHand/Handful
	var rig: Skeleton3D = _eleanor.find_child("GeneralSkeleton", true, false)
	var rest := rig.global_transform * rig.get_bone_global_pose(rig.find_bone("RightHand"))
	var socket := BoneAttachment3D.new()
	socket.bone_name = &"RightHand"
	rig.add_child(socket)
	handful.reparent(socket, false)
	var dip := _hand_frame(bucket.to_global(Vector3(0, 0.435, 0.095)), Vector3(-0.07, -0.92, -0.38))
	var above := dip
	above.origin.y += 0.16
	var pour := _hand_frame(_chosen.global_position + Vector3(0.10, 0.295, 0.045), Vector3(-0.78, -0.55, -0.30))
	var ready := above
	ready.origin = bucket.to_global(Vector3(-0.04, 0.32, 0.335))
	var near_rim := above
	near_rim.origin = bucket.to_global(Vector3(0.05, 0.55, 0.23))
	_planting_hand.global_transform = rest.orthonormalized()
	_stoop.waist_forward_deg = 38.0
	create_tween().tween_property(_stoop, "influence", 0.75, 0.45)
	var reach := _stage.reach(_eleanor, "Right", _planting_hand, $Eleanor/ScoopElbow, 0.42)
	var palm := HandGrip.on(_eleanor, "Right", _planting_hand)
	palm.influence = 0.0
	palm.wrist_limit = deg_to_rad(32.0)
	create_tween().tween_property(palm, "influence", 1.0, 0.42)
	var approach := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	approach.tween_property(_planting_hand, "global_transform", ready, 0.44)
	approach.tween_property(_planting_hand, "global_transform", near_rim, 0.54)
	approach.tween_property(_planting_hand, "global_transform", above, 0.38)
	await approach.finished
	for i in 2:
		var scoop := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		scoop.tween_property(_planting_hand, "global_transform", dip, 0.43)
		await scoop.finished
		handful.top_level = false
		handful.transform = Transform3D(Basis.IDENTITY, Vector3(0, 0.09, 0.02))
		handful.show()
		var across := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		across.tween_property(_planting_hand, "global_transform", above, 0.42)
		across.tween_method(_sweep_over_pot.bind(above, pour), 0.0, 1.0, 1.04)
		await across.finished
		var release := handful.global_transform
		handful.top_level = true
		handful.global_transform = release
		var empty := create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
		empty.tween_property(handful, "global_position", _chosen.global_position + Vector3.UP * 0.10, 0.25)
		empty.tween_property(handful, "scale", Vector3.ONE * 0.15, 0.25)
		empty.tween_property(_pot, "soil", (i + 1) * 0.5, 0.29)
		await empty.finished
		handful.hide()
		if i == 0:
			var back := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
			back.tween_method(_sweep_over_pot.bind(above, pour), 1.0, 0.0, 0.96)
			await back.finished
	var withdraw := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	var clear := near_rim
	clear.origin.y = above.origin.y
	withdraw.tween_method(_sweep_over_pot.bind(clear, pour), 1.0, 0.0, 0.94)
	withdraw.tween_property(_planting_hand, "global_transform", ready, 0.52)
	withdraw.tween_property(_planting_hand, "global_transform", rest.orthonormalized(), 0.40)
	await withdraw.finished
	_stage.release(reach, 0.32)
	_stage.release(palm, 0.32)
	await palm.tree_exited
	handful.top_level = false
	handful.reparent(_planting_hand, false)
	socket.queue_free()


func _sweep_over_pot(t: float, over_bucket: Transform3D, pour: Transform3D) -> void:
	# Carry the soil level past the wooden lip, then tip down over the clay in one arc.
	var across := over_bucket.origin.lerp(pour.origin, 0.55)
	across.y = over_bucket.origin.y
	var over_pot := Vector3(pour.origin.x, across.y, pour.origin.z)
	var wrist := over_bucket.interpolate_with(pour, t)
	wrist.origin = over_bucket.origin.bezier_interpolate(across, over_pot, pour.origin, t)
	_planting_hand.global_transform = wrist


func _hand_frame(at: Vector3, direction: Vector3) -> Transform3D:
	var fingers := direction.normalized()
	var palm := Vector3.LEFT.cross(fingers).normalized()
	return Transform3D(Basis(fingers.cross(palm), fingers, palm), at)


func _sow_seeds() -> void:
	var rig: Skeleton3D = _eleanor.find_child("GeneralSkeleton", true, false)
	var rest := rig.to_global(rig.get_bone_global_pose(rig.find_bone("LeftHand")).origin)
	var pot := _chosen.global_position + Vector3(0.025, 0.235, 0.06)
	var ready := pot + Vector3(0.0, 0.07, 0.19)
	_planting_hand.global_position = rest
	var hand := _stage.reach(_eleanor, "Left", _planting_hand, $Eleanor/ElbowLeft, 0.38)
	var reach := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	reach.tween_property(_planting_hand, "global_position", ready, 0.42)
	reach.tween_property(_planting_hand, "global_position", pot, 0.42)
	await reach.finished
	await _stage.wait(0.50)
	var packet_rest := _stage.mark(&"PacketOnBench")
	var set_down := packet_rest.global_position + Vector3(-0.035, 0.212, 0.105)
	var along_fingers := _eleanor.global_basis.inverse() * (packet_rest.global_position + Vector3.UP * 0.065 - set_down)
	var set_aside := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	set_aside.tween_property(_planting_hand, "global_position", set_down, 0.55)
	set_aside.parallel().tween_property(_packet, "offset", along_fingers, 0.55)
	await set_aside.finished
	_packet.drop()
	var flat := packet_rest.global_transform
	flat.origin.y = _packet.global_position.y
	var flatten := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	flatten.tween_property(_packet, "global_transform", flat, 0.16)
	flatten.tween_property(_packet, "global_transform", packet_rest.global_transform, 0.18)
	var withdraw := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	withdraw.tween_property(_planting_hand, "global_position", ready, 0.38)
	withdraw.tween_property(_planting_hand, "global_position", rest, 0.38)
	await withdraw.finished
	_stage.release(hand, 0.30)
	await hand.tree_exited


## Danny can approach the prompt from either side. Route his short staged walk around
## the furniture using the same physical boxes that block him during free movement.
func _walk_to_workspot(destination: StringName) -> bool:
	var goal := _stage.mark(destination).global_position
	var graph := AStar2D.new()
	graph.add_point(0, Vector2(_player.global_position.x, _player.global_position.z))
	graph.add_point(1, Vector2(goal.x, goal.z))
	var boxes: Array[AABB] = []
	var radius: float = $Player/CollisionShape3D.shape.radius
	for collider: CollisionShape3D in [$House/Garden/SideTable/CollisionShape3D, $House/Garden/Bench/Shape, $House/Garden/PottingBench/Shape]:
		var size: Vector3 = collider.shape.size
		var box: AABB = collider.global_transform * AABB(-size * 0.5, size)
		box = box.grow(radius - 0.015)
		box.position.y = -1.0
		box.size.y = 2.0
		boxes.append(box)
		var clear := box.grow(0.045)
		for x: float in [clear.position.x, clear.end.x]:
			for z: float in [clear.position.z, clear.end.z]:
				graph.add_point(graph.get_available_point_id(), Vector2(x, z))
	var points := graph.get_point_ids()
	for a in points:
		for b in range(a + 1, points.size()):
			var start := graph.get_point_position(a)
			var end := graph.get_point_position(b)
			var from := Vector3(start.x, 0, start.y)
			var to := Vector3(end.x, 0, end.y)
			if not boxes.any(func(box: AABB) -> bool: return box.intersects_segment(from, to) != null):
				graph.connect_points(a, b)
	var path := graph.get_point_path(0, 1)
	if path.is_empty():
		return false
	var steps: Array[Vector3] = []
	for i in range(1, path.size()):
		steps.append(Vector3(path[i].x, goal.y, path[i].y))
	await _stage.walk(_player, steps, 0.9)
	return true


func _grasp(who: Node3D, poles: Node3D) -> Array[SkeletonModifier3D]:
	var contact: Array[SkeletonModifier3D] = []
	for side in ["Left", "Right"]:
		var socket_name: String = "Steady" + side if who == _body else side + "Side"
		var wrist: Node3D = _chosen.get_node(socket_name)
		var guide := Marker3D.new()
		wrist.add_child(guide)
		guide.position = _open_hand_offset(wrist, true)
		contact.append(_stage.reach(who, side, guide, poles.get_node("Elbow" + side), 0.40))
		var palm := HandGrip.on(who, side, guide)
		palm.influence = 0.0
		palm.tree_exiting.connect(guide.queue_free)
		create_tween().tween_property(palm, "influence", 1.0, 0.40)
		contact.append(palm)
	await _stage.wait(0.42)
	if who == _body:
		# Start outside the short end so his idle fingers rise before crossing the worktop.
		await _stage.walk(_player, [&"DannyPot"], 0.48)
	else:
		# Let her knees take the weight while both hands stay clear of the low bench.
		_stoop.waist_forward_deg = 25.0
		create_tween().tween_property(_stoop, "influence", 0.85, 0.42)
		_anim.play(&"Garden/Fixing_Kneeling", 0.30, 0.6)
		await _stage.wait(0.45)
		_anim.pause()
	await _move_fingers(contact, false)
	await _move_fingers(contact, true)
	return contact


func _open_hand_offset(wrist: Node3D, above_bench := false) -> Vector3:
	if above_bench:
		return wrist.basis.inverse() * Vector3(signf(wrist.position.x) * 0.035, 0.17, 0.22)
	return wrist.basis.inverse() * Vector3(signf(wrist.position.x) * 0.09, 0.065, 0.075)


func _move_fingers(hands: Array[SkeletonModifier3D], close: bool, above_bench := false) -> void:
	var move := create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	for hand in hands:
		if hand is HandGrip:
			var guide: Node3D = hand.wrist_frame
			var offset := Vector3.ZERO if close else _open_hand_offset(guide.get_parent(), above_bench)
			move.tween_property(guide, "position", offset, 0.4)
	await move.finished


func _release_grasp(hands: Array[SkeletonModifier3D], above_bench := false) -> void:
	await _move_fingers(hands, false)
	if above_bench:
		await _move_fingers(hands, false, true)
		var step_back := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		step_back.tween_property(_player, "global_position", _stage.mark(&"DannyReady").global_position, 0.30)
		await step_back.finished
	for hand in hands:
		_stage.release(hand, 0.34)


func _carry_pot() -> SkirtClearance:
	# Both wrists meet the clay before the socket moves. Neither arm drives the other.
	await _stage.face(_eleanor, _chosen.global_position, 0.35).finished
	_chosen.global_rotation.y = _eleanor.global_rotation.y
	var hands := await _grasp(_eleanor, _eleanor)
	var carry_at := _socket.position
	_socket.global_transform = _chosen.global_transform
	_socket.remote_path = _socket.get_path_to(_chosen)
	_anim.play(&"Idle", 0.86)
	var lift := create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	lift.tween_property(_socket, "position", carry_at, 0.86)
	lift.tween_property(_stoop, "influence", 0.0, 0.86)
	await lift.finished
	if _player.is_framing(_chosen):
		_player.frame_subject(_chosen, 0.22, Vector3(-1.4, 0.58, 1.4))
	await _stage.walk(_eleanor, [&"EleanorPath", &"StepFoot", &"PorchStep", &"PorchTop", &"EleanorDoor"], 0.76)
	if _player.is_framing(_chosen):
		_player.frame_subject(_chosen, 0.24, Vector3(-1.27, 0.71, 0.59))
	var doorstep := _stage.mark(&"PotByDoor")
	await _stage.face(_eleanor, doorstep.global_position, 0.48).finished
	_anim.play(&"Garden/Fixing_Kneeling", 0.25)
	_stoop.waist_forward_deg = 56.0
	var lower := create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	lower.tween_property(_stoop, "influence", 1.0, 0.93)
	lower.tween_property(_socket, "global_position", doorstep.global_position, 1.0)
	await lower.finished
	await _stage.wait(0.20)
	_socket.remote_path = NodePath()
	# Leave room for the skirt as she gets up. The fading pot grip still drives her wrists.
	var rig: Skeleton3D = _eleanor.find_child("GeneralSkeleton", true, false)
	var free_arms := SkirtClearance.new()
	free_arms.seated = SitPose.on(_eleanor)
	rig.add_child(free_arms)
	rig.move_child(free_arms, _stoop.get_index() + 1)
	var kneel_time := _anim.current_animation_position
	_anim.speed_scale = -1.0
	create_tween().tween_property(_stoop, "influence", 0.0, kneel_time)
	await _release_grasp(hands)
	await _stage.wait(maxf(0.01, _anim.current_animation_position))
	_anim.speed_scale = 1.0
	_stage.play(_eleanor, &"Idle", &"")
	return free_arms


func _on_portrait() -> void:
	if beat != Beat.THANKED:
		_stage.thoughts(NOT_READY)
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
	if not on:
		_player.clear_focus()


class SkirtClearance extends SkeletonModifier3D:
	var seated: SitPose

	func _process_modification_with_delta(_delta: float) -> void:
		var rig := get_skeleton()
		var left := rig.get_bone_global_pose(rig.find_bone("LeftUpperLeg")).origin
		var right := rig.get_bone_global_pose(rig.find_bone("RightUpperLeg")).origin
		var axis := (left - right).slide(Vector3.UP).normalized()
		var centre := (left + right) * 0.5
		# The bent knee spreads the fabric further while she rises from the doorstep.
		var half_width := lerpf(0.35, 0.27, smoothstep(0.51, 0.74, centre.y))
		for side in ["Left", "Right"]:
			var upper := rig.find_bone(side + "UpperArm")
			var hand := rig.find_bone(side + "Hand")
			var wrist := rig.get_bone_global_pose(hand).origin
			var outward := axis if side == "Left" else -axis
			var inset := half_width - outward.dot(wrist - centre)
			if inset > 0.0:
				SitPose.aim_bone(rig, upper, hand, wrist + outward * inset * (1.0 - seated.influence))
