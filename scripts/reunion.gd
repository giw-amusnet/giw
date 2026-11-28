extends Node3D
## The present after the first visit (Story_Script.md, S05 "Green in the Glass" and S06 "An Ordinary Visit"). Grandma
## is alive: her garden is in front of the house (the team's front_garden.tscn, her bench, cosmos in pots), but the
## house itself is as worn as before; the repairs come later. Daniel comes back in front of the portrait and Grandma's
## part of it fills with colour. The girl crosses the hall with a cosmos ("Come and see."), takes his hand and leads
## him out, lets go at the garden and slips away round the house before Grandma looks up. Grandma thinks it's an
## ordinary visit: E hugs her, E lets go; then he sits with her on the bench a while, and goes back in to the portrait,
## where Grandpa is still grey. This chapter opens on the restored garden.

const FamilyPose = preload("res://scripts/present_family_pose.gd")
const BLOOM_LINES: PackedStringArray = ["Her blouse is plum. I'd forgotten that.", "I was there."]
const FLOWER := "\"Wait. Where did you get that flower?\""
const COME := "Girl: Come and see."
const THERE_YOU_ARE := ["Grandma: There you are, Danny.", "\"Grandma?\"", "Grandma: Have you been here long?"]
const IN_THE_HUG := ["Grandma: What's all this?", "\"I've missed you.\"", "Grandma: You were here on Sunday."]
const STAY := ["\"Can I stay a while?\"", "Grandma: Of course you can."]
const ON_THE_BENCH := [
	"\"You kept growing them.\"",
	"Grandma: Started with one pot. Couldn't face much else that year.",
	"\"Did it help?\"",
	"Grandma: Some days. Some days I just sat here.",
	"Grandma: I still see things Maggie would like. Catch myself thinking I must tell her.",
	"\"I remember her sending the seeds.\"",
	"Grandma: Always too many.",
]
const FINISHED := "Grandma: I'll be in when I've finished here."
const GRANDPA: PackedStringArray = ["Grandpa used to ask if I wanted to help in the workshop. I always had somewhere else to be."]
const PORTRAIT_AFTER: PackedStringArray = ["Grandpa's still grey.", "The photograph isn't finished changing."]
const LATER: PackedStringArray = ["Grandma: Take your time, love."]
## How far behind the girl Daniel walks while she leads him by the hand.
const FOLLOW := 0.8
## Seconds the hug lasts at least before he can let go.
const HUG_MIN := 4.0

@onready var _player: CharacterBody3D = $"../Player"
@onready var _camera: Camera3D = $"../Player/Camera3D"
@onready var _interactor: Interactor = $"../Player/Camera3D/Interactor"
@onready var _hud: CanvasLayer = $"../HUD"
@onready var _stage: Stage = $"../Stage"
@onready var _girl: Node3D = $"../Girl"
@onready var _take: Interactable = $"../Girl/Talk"
var _front: Node3D
var _door: Interactable
var _portrait: FamilyPortrait
@onready var _eleanor: Node3D = $Eleanor
@onready var _hug_her: Interactable = $Eleanor/Hug
@onready var _later: Thought = $Eleanor/Talk
@onready var _can: Node3D = $Can
@onready var _sit_spot: Interactable = $Garden/SitSpot

enum Beat { BLOOM, GIRL, LED, GARDEN, MET, HUGGED, SITTING, DONE }
var beat := Beat.BLOOM
var _leading := false
var _grandpa_said := false


func _ready() -> void:
	# The stage root builds the house, its front door, and the portrait in _ready.
	await get_parent().ready
	_front = $"../House/Doors/FrontDoor"
	_door = get_tree().get_first_node_in_group(&"intro_door")
	_portrait = get_tree().get_first_node_in_group(&"family_portrait")
	_girl.visible = false
	_front.locked = false
	_door.prompt = "Open"
	_door.interacted.connect(_on_door_used)
	_portrait.set_dust(1.0)
	_portrait.set_wiped(1.0)  # where he wiped her face
	_portrait.set_colour(FamilyPortrait.Part.ELEANOR, 1.0 if Story.reunited else 0.0)
	_portrait.use.enabled = false
	_hug_her.enabled = false
	_hug_her.interacted.connect(_hug)
	_later.enabled = false
	_sit_spot.enabled = false
	_sit_spot.interacted.connect(_sit)
	_stage.stand(_eleanor, &"EleanorPots")
	_stage.stand(_player, &"PortraitSpot")
	_camera.rotation.x = 0.22
	Story.back_from_past = false
	if Story.reunited:
		_hud.fade_from_black(0.5)
		beat = Beat.DONE
		_put_can_down()
		_after()
		return
	_can.carry(_eleanor)
	_garden()
	_take.enabled = false
	_take.interacted.connect(_on_take)
	_lock(true)
	_hud.fade_from_black(2.5)
	await _stage.wait(1.6)
	await _portrait.bloom(FamilyPortrait.Part.ELEANOR, 4.5).finished
	await _stage.wait(0.4)
	for line in BLOOM_LINES:
		await _stage.line(line)
	# a child crosses the hall, the same cardigan and ribbon, a cosmos in her hand
	beat = Beat.GIRL
	var flower := preload("res://scenes/props/lily_flower.tscn").instantiate()
	flower.name = "Flower"
	_girl.add_child(flower)
	_girl.visible = true
	_stage.stand(_girl, &"GirlHall")
	_player.frame_subject(_girl, 0.8)
	await _stage.walk(_girl, [&"LivingDoor", &"GirlDoorway"], 1.2)
	await _stage.wait(1.2)
	await _stage.line(FLOWER)
	_stage.face(_girl, _camera.global_position, 0.4)
	await _stage.ghost_line(COME)
	_girl.set_meta(&"hand", _stage.reach(_girl, "Right", $"../Girl/OfferHand", $"../Girl/OfferElbow", 0.8))
	_take.prompt = "Take her hand"
	_take.enabled = true
	_lock(false)


func _on_door_used() -> void:
	_door.prompt = "Open" if _front._open > 0.5 else "Close"


func _process(_delta: float) -> void:
	match beat:
		Beat.GARDEN:
			var to_her := _eleanor.global_position - _player.global_position
			if not _girl.visible and to_her.length() < 5.5:
				_met()
		Beat.DONE:
			if not _grandpa_said and _portrait.near(_player.global_position):
				_grandpa_said = true
				_stage.thoughts(GRANDPA, 3.6)


func _physics_process(delta: float) -> void:
	if not _leading:
		return
	# Daniel follows a step behind her, his hand in hers
	var to := _girl.global_position - _player.global_position
	to.y = 0.0
	var dist := to.length()
	if dist > FOLLOW:
		_player.global_position += to.normalized() * (dist - FOLLOW) * minf(1.0, delta * 6.0)
	_player.global_position.y = _girl.global_position.y


func _on_take() -> void:
	_take.enabled = false
	_lead()


## She walks him out through the hall and the front door, lets go at the garden, and runs on ahead.
func _lead() -> void:
	beat = Beat.LED
	_lock(true)
	_hud.set_cutscene(true)
	if _front.locked or _door.prompt == "Open":  # the door is shut: it opens ahead of them
		_front.locked = false
		_front.interact()
		_door.prompt = "Close"
	_player.frame_subject(_girl, 0.85)
	var offer: Node3D = $"../Girl/OfferHand"
	create_tween().tween_property(offer, "position", Vector3(0.19, 0.77, 0.17), 0.7)
	_stage.turn(_girl, _girl.global_rotation.y + PI, 0.6)
	await _stage.wait(0.5)
	_leading = true
	await _stage.walk(_girl, [&"LivingDoor", &"HallTurn", &"Door", &"Porch", &"Step", &"GardenTurn"], 0.95)
	_leading = false
	_stage.release(_girl.get_meta(&"hand"), 0.4)
	_hud.set_cutscene(false)
	_lock(false)
	beat = Beat.GARDEN
	# she runs on past the flower bed and round the corner of the house, out of sight
	await _stage.walk(_girl, [&"OutsidePorchPost", &"GirlBed", &"GirlBench", &"GirlCorner", &"GirlAround"], 1.9, &"Lily/Run")
	_girl.visible = false


## He comes round the garden: she looks up from her pots.
func _met() -> void:
	beat = Beat.MET
	_put_can_down()
	_stage.play(_eleanor, &"Standing_Idle", &"")
	_stage.face(_eleanor, _player.global_position, 0.8)
	_player.frame_subject(_eleanor, 1.32)
	for line: String in THERE_YOU_ARE:
		await _stage.line(line)
	_player.clear_focus()
	_hug_her.prompt = "Hug her"
	_hug_her.enabled = true


func _put_can_down() -> void:
	_can.drop()
	_can.global_transform = _stage.mark(&"CanDown").global_transform


## A long embrace, seen from the side: both turned to each other, arms round each other's backs (two-bone IK). She
## talks; he lets go when he's ready (E).
func _hug() -> void:
	_hug_her.enabled = false
	beat = Beat.HUGGED
	_lock(true)
	_hud.set_cutscene(true)
	_hud.set_letterbox(true, 1.2)
	var dir := (_eleanor.global_position - _player.global_position).slide(Vector3.UP).normalized()
	if dir.is_zero_approx():
		dir = -_player.global_basis.z
	var side := dir.cross(Vector3.UP)
	var yaw := atan2(-dir.x, -dir.z)
	# He steps slightly to one side so her cheek can rest against his shoulder.
	var contact := _eleanor.global_position - dir * 0.215 + side * 0.085
	_player.global_rotation.y = yaw
	_player.set_view_mode(1)
	_stage.face(_eleanor, _eleanor.global_position - dir, 0.45)
	var cam := Camera3D.new()
	cam.fov = 42.0
	add_child(cam)
	var frame_pair := func(angle: float) -> void:
		var mid := _player.global_position.lerp(_eleanor.global_position, 0.5)
		var boom := (-side * 2.5 - dir * 0.45).rotated(Vector3.UP, angle)
		cam.look_at_from_position(mid + boom + Vector3.UP * 1.42, mid + Vector3.UP * 1.23)
	frame_pair.call(0.0)
	cam.make_current()
	var orbit := create_tween()
	orbit.tween_method(frame_pair, 0.0, 0.24, 15.0)
	if _player.global_position.distance_to(contact) > 0.34:
		await _stage.walk(_player, [contact - dir * 0.31], 1.05)
	_stage.turn(_player.get_node("Body"), yaw, 0.3)
	var body: Node3D = _player.get_node("Body/Heir")
	var posture: PostureFix = body.find_child("PostureFix", true, false)
	var lean := posture.waist_forward_deg
	var neck := posture.neck_counterbalance
	var approach := create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	approach.tween_property(_player, "global_position", contact, 0.85)
	approach.tween_property(posture, "waist_forward_deg", lean + 11.0, 1.05)
	approach.tween_property(posture, "neck_counterbalance", 0.36, 1.05)
	var arms: Array[Hug.Arm] = [
		Hug.wrap_arm(_stage, body, _eleanor, "Right", dir, "UpperChest", Vector3(0.15, 0.073, 0.064), 0.14, 1.08),
		Hug.wrap_arm(_stage, body, _eleanor, "Left", dir, "UpperChest", Vector3(0.15, -0.038, 0.053), 0.14, 1.08),
		Hug.wrap_arm(_stage, _eleanor, body, "Right", -dir, "UpperChest", Vector3(0.142, -0.13, 0.13), 0.75, 1.22),
		Hug.wrap_arm(_stage, _eleanor, body, "Left", -dir, "UpperChest", Vector3(0.142, -0.21, 0.111), 0.75, 1.22),
	]
	await _stage.wait(1.6)
	for line: String in IN_THE_HUG:
		await _stage.line(line)
	await _stage.wait(maxf(0.0, HUG_MIN - 2.0))
	await _press("Let go")
	var open := create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	Hug.release(_stage, arms, 0.85)
	open.tween_property(posture, "waist_forward_deg", lean, 0.75)
	open.tween_property(posture, "neck_counterbalance", neck, 0.75)
	open.tween_property(_player, "global_position", contact - dir * 0.54, 0.88)
	await open.finished
	orbit.kill()
	cam.queue_free()
	_player.set_view_mode(0)
	_camera.rotation.x = -0.05
	_hud.set_letterbox(false, 0.8)
	for line: String in STAY:
		await _stage.line(line)
	_hud.set_cutscene(false)
	_lock(false)
	await _stage.walk(_eleanor, [&"EleanorClearPots", &"EleanorBeforeSeat"], 0.8)
	await _stage.sit(_eleanor, $"../House/Garden/Bench/Seat1", 1.2)
	_sit_spot.enabled = true


## On the bench beside her: she straightens a fallen cosmos, and they talk about Maggie.
func _sit() -> void:
	_sit_spot.enabled = false
	beat = Beat.SITTING
	_lock(true)
	_hud.set_cutscene(true)
	_hud.set_letterbox(true, 0.8)
	var previous_view: int = _player.view
	_player.clear_focus()
	_player.set_view_mode(1)
	_stage.stand(_player, &"StoodUp")
	var seat: Marker3D = $"../House/Garden/Bench/Seat2"
	var shot: Camera3D = $Garden/BenchCamera
	shot.global_transform = seat.get_parent_node_3d().global_transform * shot.transform
	var close := shot.position
	shot.position += shot.basis.z * 0.32
	shot.make_current()
	var push_in := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	push_in.tween_property(shot, "position", close, 2.4)
	await _stage.sit(_player, seat, 1.2)
	var daniel_look := _seated_look(_stage.facing(_player), _eleanor)
	var grandma_look := _seated_look(_eleanor, $"../House/Garden/BenchPot/Stem")
	await _stage.wait(0.8)
	# She shifts toward the table end and leans over the arm of the bench to reach the stem.
	var seated := _eleanor.global_transform
	var leaning := seated.translated_local(Vector3(-0.17, 0, -0.07)).rotated_local(Vector3.BACK, deg_to_rad(8))
	var lean := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	lean.tween_property(_eleanor, "global_transform", leaning, 0.9)
	var reach := _stage.reach(_eleanor, "Left", $"../House/Garden/BenchPot/Stem", $"../Marks/StemElbow", 0.9)
	await _stage.wait(2.0)
	_stage.release(reach, 0.8)
	var settle := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	settle.tween_property(_eleanor, "global_transform", seated, 0.8)
	grandma_look.face(_player.global_position)
	for line: String in ON_THE_BENCH:
		await _stage.line(line)
	await _stage.wait(1.5)
	await _press("Stand up")
	_stage.release(daniel_look, 0.6)
	_stage.release(grandma_look, 0.8)
	await _stage.stand_up(_player, 1.0, 0.68)
	_player.set_view_mode(previous_view)
	var look := _look_angles(_camera.global_position, _eleanor.global_position + Vector3.UP * 1.08)
	_player.rotation.y = look.x
	_camera.rotation.x = look.y
	_hud.set_letterbox(false, 0.8)
	await _stage.line(FINISHED)
	beat = Beat.DONE
	Story.reunited = true
	_hud.set_cutscene(false)
	_hud.caption("Grandma's garden", 3.5)
	_lock(false)
	await _stage.wait(6.0)
	await _stage.stand_up(_eleanor, 1.2)
	await _stage.walk(_eleanor, [&"EleanorBeforeSeat", &"EleanorClearPots", &"EleanorPots"], 0.7)
	await _stage.turn(_eleanor, _stage.mark(&"EleanorPots").global_rotation.y, 0.5).finished
	_after()


func _seated_look(actor: Node3D, toward: Node3D) -> FamilyPose:
	var pose := FamilyPose.new()
	pose.actor = actor
	pose.turn_body = false
	actor.find_child("GeneralSkeleton", true, false).add_child(pose)
	pose.face(toward.global_position)
	return pose


## Shows the key prompt with `label` and waits for E.
func _press(label: String) -> void:
	_hud.show_prompt(true, label)
	while not Input.is_action_just_pressed("interact"):
		await get_tree().process_frame
	_hud.show_prompt(false)


## Once they've sat together: Grandma back at her pots, a word from her on E, and the portrait has Grandpa to show.
func _after() -> void:
	_lock(false)
	_hud.set_cutscene(false)
	_garden()
	_later.lines = LATER
	_later.enabled = true
	var look: Thought = _portrait.get_node_or_null("AfterLook")
	if look == null:
		look = Thought.new()
		look.name = "AfterLook"
		look.lines = PORTRAIT_AFTER
		look.voiced = true
		look.max_distance = 2.8
		var shape := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = Vector3(1.4, 1.1, 0.4)
		shape.shape = box
		look.add_child(shape)
		look.position.z = 0.2
		_portrait.add_child(look)


func _garden() -> void:
	_stage.play(_eleanor, &"Idle", &"", 0.84)


func _lock(on: bool) -> void:
	_player.input_locked = on
	_interactor.locked = on
	if not on:
		_player.clear_focus()


static func _look_angles(eye: Vector3, target: Vector3) -> Vector2:
	var d := target - eye
	return Vector2(atan2(-d.x, -d.z), atan2(d.y, Vector2(d.x, d.z).length()))
