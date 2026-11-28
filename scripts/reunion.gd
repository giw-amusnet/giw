extends Node3D
## The present after the first visit (Story_Script.md, S05 "Green in the Glass" and S06 "An Ordinary Visit"). Grandma
## is alive: her garden is in front of the house (the team's front_garden.tscn, her bench, cosmos in pots), but the
## house itself is as worn as before; the repairs come later. Daniel comes back in front of the portrait and Grandma's
## part of it fills with colour. The girl crosses the hall with a cosmos ("Come and see."), takes his hand and leads
## him out, lets go at the garden and slips away round the house before Grandma looks up. Grandma thinks it's an
## ordinary visit: E hugs her, E lets go; then he sits with her on the bench a while, and goes back in to the portrait,
## where Grandpa is still grey. This chapter opens on the restored garden.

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
## Eye height sitting on the bench, from the ground.
const SEATED_EYE := 1.12

@onready var _player: CharacterBody3D = $"../Player"
@onready var _camera: Camera3D = $"../Player/Camera3D"
@onready var _interactor: Interactor = $"../Player/Camera3D/Interactor"
@onready var _hud: CanvasLayer = $"../HUD"
@onready var _stage: Stage = $"../Stage"
@onready var _girl: Node3D = $"../Girl"
@onready var _take: Interactable = $"../Girl/Talk"
@onready var _flower: Node3D = $"../Girl/Flower"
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
var _garden_id := 0  # bumped to stop the gardening loop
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
	_girl.visible = true
	_flower.carry(_girl)
	_stage.stand(_girl, &"GirlHall")
	_stage.walk(_girl, [&"HallTurn", &"GirlDoorway"], 1.2)
	await _stage.wait(0.6)
	await _turn_to(_girl.global_position + Vector3(0, 0.8, 0), 1.6)
	await _stage.wait(1.2)
	await _stage.line(FLOWER)
	_stage.face(_girl, _camera.global_position, 0.4)
	await _stage.ghost_line(COME)
	_girl.set_meta(&"hand", _stage.reach(_girl, "Left", $"../Player/Camera3D/HandHold", $"../Player/Camera3D/HandElbow", 0.8))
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
			if not _grandpa_said and _player.global_position.x < -1.75 and _player.global_position.z < 5.5 and _player.global_position.y < 1.0:
				_grandpa_said = true
				_hud.say(GRANDPA, 3.6)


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
	if dist > 0.05:
		_player.rotation.y = lerp_angle(_player.rotation.y, atan2(-to.x, -to.z), 1.0 - exp(-5.0 * delta))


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
	create_tween().tween_property(_camera, "rotation:x", -0.3, 1.0)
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
	await _stage.walk(_girl, [&"GirlBed", &"GirlBench", &"GirlCorner", &"GirlAround"], 1.9)
	_girl.visible = false


## He comes round the garden: she looks up from her pots.
func _met() -> void:
	beat = Beat.MET
	_garden_id += 1  # she stops work
	_put_can_down()
	_stage.play(_eleanor, &"Standing_Idle", &"")
	_stage.face(_eleanor, _player.global_position, 0.8)
	for line: String in THERE_YOU_ARE:
		await _stage.line(line)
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
	var dir := _eleanor.global_position - _player.global_position
	dir.y = 0.0
	dir = dir.normalized() if dir.length_squared() > 0.0001 else _eleanor.global_basis.z
	var mid := _eleanor.global_position - dir * 0.17
	_player.global_position = mid - dir * 0.17
	_player.rotation.y = atan2(-dir.x, -dir.z)
	_eleanor.global_rotation.y = atan2(dir.x, dir.z)
	_player.set_view_mode(1)  # his body shows; the camera is the one below
	var cam := Camera3D.new()
	cam.fov = 42.0
	add_child(cam)
	var side := dir.cross(Vector3.UP).normalized()
	cam.look_at_from_position(mid + side * 2.6 + Vector3(0, 1.55, 0) - dir * 0.6, mid + Vector3(0, 1.3, 0))
	cam.make_current()
	var orbit := create_tween()
	orbit.tween_method(func(a: float) -> void:
		var p := mid + (side * 2.6 - dir * 0.6).rotated(Vector3.UP, a) + Vector3(0, 1.55 - a * 0.3, 0)
		cam.look_at_from_position(p, mid + Vector3(0, 1.3, 0)), 0.0, 0.55, 16.0)
	var arms: Array[TwoBoneIK3D] = []
	arms.append_array(_embrace(_player.get_node("Body/Heir"), _eleanor, dir, "Chest", "Spine"))
	arms.append_array(_embrace(_eleanor, _player.get_node("Body/Heir"), -dir, "Chest", "Hips"))
	await _stage.wait(1.6)
	for line: String in IN_THE_HUG:
		await _stage.line(line)
	await _stage.wait(maxf(0.0, HUG_MIN - 2.0))
	await _press("Let go")
	for ik in arms:
		_stage.release(ik, 0.6)
	await _stage.wait(0.6)
	orbit.kill()
	cam.queue_free()
	_player.set_view_mode(0)
	# a step back
	var back := create_tween()
	back.tween_property(_player, "global_position", _player.global_position - dir * 0.6, 0.8)
	_camera.rotation.x = -0.05
	_hud.set_letterbox(false, 0.8)
	await back.finished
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
	var seat: Marker3D = $"../House/Garden/Bench/Seat2"
	var standing_eye := _camera.position
	# Daniel leans forward slightly to see her hand and the flower beside her.
	var eye := seat.to_global(Vector3(0, SEATED_EYE, -0.32))
	var look := _look_angles(eye, _stage.mark(&"BenchView").global_position)
	var seated_eye := (eye - seat.global_position).rotated(Vector3.UP, -look.x)
	var t := create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t.tween_property(_player, "global_position", seat.global_position, 1.2)
	t.tween_property(_camera, "position", seated_eye, 1.2)
	t.tween_method(func(a: float) -> void: _player.rotation.y = a, _player.rotation.y,
		_player.rotation.y + angle_difference(_player.rotation.y, look.x), 1.2)
	t.tween_property(_camera, "rotation:x", look.y, 1.2)
	await t.finished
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
	for line: String in ON_THE_BENCH:
		if line.begins_with("Grandma: I still see"):
			_stage.face(_eleanor, _stage.mark(&"Path").global_position, 1.0)  # she looks towards the path
		await _stage.line(line)
	await _stage.wait(1.5)
	await _press("Stand up")
	var up := create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	up.tween_property(_camera, "position", standing_eye, 1.0)
	up.tween_property(_player, "global_position", _stage.mark(&"StoodUp").global_position, 1.0)
	await up.finished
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


## Shows the key prompt with `label` and waits for E.
func _press(label: String) -> void:
	_hud.show_prompt(true, label)
	while not Input.is_action_just_pressed("interact"):
		await get_tree().process_frame
	_hud.show_prompt(false)


## Two arms round someone's back: the right hand up on the far shoulder blade, the left lower across the back,
## the elbows out to the sides. `high` and `low` are the other's bones the hands go to (Grandma is shorter: his go
## round her shoulders, hers round his middle).
func _embrace(who: Node3D, other: Node3D, toward: Vector3, high: String, low: String) -> Array[TwoBoneIK3D]:
	var their: Skeleton3D = other.find_child("GeneralSkeleton", true, false)
	var own: Skeleton3D = who.find_child("GeneralSkeleton", true, false)
	var chest := _bone_at(own, "UpperChest")
	var side := toward.cross(Vector3.UP).normalized()  # who's right
	var made: Array[TwoBoneIK3D] = []
	for s in [["Right", high, 1.0], ["Left", low, -1.0]]:
		var hand := Marker3D.new()
		var elbow := Marker3D.new()
		add_child(hand)
		add_child(elbow)
		# on the far side of the other's back, a little across: their left shoulder is on his right
		hand.global_position = _bone_at(their, s[1]) + toward * 0.05 + side * float(s[2]) * 0.09 + Vector3(0, -0.04, 0)
		elbow.global_position = chest + side * float(s[2]) * 0.55 + toward * 0.1 + Vector3(0, -0.25, 0)
		made.append(_stage.reach(who, s[0], hand, elbow, 1.2))
	return made


func _bone_at(sk: Skeleton3D, bone: String) -> Vector3:
	var i := sk.find_bone(bone)
	if i < 0:
		i = sk.find_bone("Chest")
	return sk.global_transform * sk.get_bone_global_pose(i).origin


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
		look.max_distance = 2.8
		var shape := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = Vector3(1.4, 1.1, 0.4)
		shape.shape = box
		look.add_child(shape)
		look.position.z = 0.2
		_portrait.add_child(look)


## Grandma at work by her pots: bends to them, straightens, a pause, again.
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


func _turn_to(point: Vector3, seconds: float) -> void:
	var look := _look_angles(_camera.global_position, point)
	var turn := create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	turn.tween_method(func(a: float) -> void: _player.rotation.y = a, _player.rotation.y,
		_player.rotation.y + angle_difference(_player.rotation.y, look.x), seconds)
	turn.tween_property(_camera, "rotation:x", look.y, seconds)
	await turn.finished


func _lock(on: bool) -> void:
	_player.input_locked = on
	_interactor.locked = on


static func _look_angles(eye: Vector3, target: Vector3) -> Vector2:
	var d := target - eye
	return Vector2(atan2(-d.x, -d.z), atan2(d.y, Vector2(d.x, d.z).length()))
