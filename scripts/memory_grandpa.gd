extends "res://scripts/house_map.gd"
## Saturday 9 June 2001: the second visit (Story_Script.md, S07 "The Wooden Bird" and S08 "Someone to Hold the Other
## End"). Danny again, in third person as on 12 May (past_may_2001.gd). Grandma has kept planting: more pots by the
## front door. Grandpa sits idle on his stool in the shed. Danny takes the broken wooden bird from the bench's bottom
## shelf, asks him how to mend it, fits its wing over the peg and steadies the joint while Grandpa secures it.
## Henry rings the workshop about a wobbly chair. He and his granddaughter Audrey will bring it tomorrow.
## Danny sets out Grandpa's clamp for that visit. After that the portrait takes him back to the present, changed again
## (present_honey.tscn); before it, it only gives a line. Load it with Era.current already at THEN (to_grandpa.gd does).
## Lines: "Grandpa: ..." and "Henry: ..." are spoken, Danny's own words are in quotes, the rest is Daniel's inner
## voice; "" is a beat of silence. The Stage is a VoicedStage, so each line plays its clip.

signal wing_fitted

const Kneel = preload("res://scripts/hug_kneel.gd")
const PLANTING := "She kept planting."
const GREETING := ["\"Grandpa?\"", "Grandpa: In here, Danny. Mind the box by your feet."]
const CALENDAR := "Only a few weeks after the flowers."
const TAKE_BIRD := "He made this for me. I remember the broken wing."
const SHOW_BIRD := [
	"\"Did you make this?\"",
	"Grandpa: Every crooked inch.",
	"\"Can you fix it?\"",
	"Grandpa: I suppose I could.",
	"\"Could you show me?\"",
	"",
	"Grandpa: You want to mend it?",
	"\"Yes.\"",
	"Grandpa: All right. Bring it here. Assistants do the sweeping, though.",
	"\"Even if it's your mess?\"",
	"Grandpa: Especially then.",
]
const HOLD_IT := "Grandpa: Line these edges up. That's it. Hold it there."
const LINE_UP := "Grandpa: Line these edges up."
const FITTED := "Grandpa: That's it. Hold it there."
const WING_CUE_BREAK := 1.45  # The pause in S07_016 spans 1.15–1.70 s.
const LET_GO := "Grandpa: Good. Let go slowly."
const MENDED := [
	"\"We fixed it.\"",
	"Grandpa: We did. Leave it flat while the glue sets.",
	"I remember this bench. I don't remember standing beside him.",
]
const PHONE_CALL := [
	"Henry: Arthur? Have you got a minute?",
	"Grandpa: Depends what you've broken.",
	"Henry: A chair. I thought I'd start small.",
	"Henry: It wobbles whenever anyone sits down.",
	"Grandpa: And you've tried sitting somewhere else?",
	"Henry: I was trying to get the garden ready before my granddaughter comes round.",
	"Grandpa: What's her name?",
	"Henry: Audrey. She's seven. She'll want to know who broke her chair.",
	"Grandpa: Tell her the truth. Furniture leads a difficult life.",
	"Grandpa: Bring Audrey over tomorrow. Danny's here. They can paint this bird while we sort out the rest of that chair.",
	"Henry: You don't mind?",
	"Grandpa: Wouldn't have asked if I did.",
	"\"She can paint the wings.\"",
	"Henry: She'll like that.",
	"Grandpa: After lunch?",
	"Henry: After lunch. I'll bring something for tea.",
	"Grandpa: Then we're agreed.",
]
const CLAMP_TAKE := "Grandpa: A little higher. There. Danny, pass us that clamp."
const ASK_CLAMP := "Grandpa: Danny, pass us that clamp."
const CLAMPED := [
	"Grandpa: You were a help today, Danny.",
	"\"Can we make something else?\"",
	"Grandpa: We can. Let's finish one thing at a time.",
]
const TOMORROW := "Tomorrow. He had something planned for tomorrow."
const LOOK_AROUND := "Grandpa: Have a look around, Danny. Just mind the bench."
const HINT_BIRD := "Grandpa: There's a little wooden bird on that bottom shelf. I wondered where its wing had gone."
const HINT_CLAMP := "Grandpa: The clamp's on the lower shelf, Danny. Red handle."
const GLUE_DRY := "Grandpa: We'll let the glue dry now. Thank you, lad."
const TOO_EARLY := "There's something I can do with him first."
## Seconds without progress before the one fallback hint (Story_Script.md, "Shared interaction rules").
const HINT_AFTER := 45.0
const WING_TRAVEL := Vector2(0.26, 0.15)  # Width and depth of the clear space on the bench, in metres.
const FIT_DISTANCE := 0.012

enum Beat { FIND, SHOW, PLACE, HOLD, PHONE, CLAMP, PASS, RETURN, LEAVING }
var beat := Beat.FIND

@onready var _player: CharacterBody3D = $Player
@onready var _body: Node3D = $Player/Body/Heir
@onready var _interactor: Interactor = $Player.find_child("Interactor", true, false)
@onready var _hud: CanvasLayer = $HUD
@onready var _stage: VoicedStage = $Stage
@onready var _arthur: Node3D = $Arthur
@onready var _talk: Interactable = $Arthur/Talk
@onready var _workshop: Node3D = $Workshop
@onready var _bird: Node3D = $Workshop/Bird  # carried.gd
@onready var _bird_take: Interactable = $Workshop/Bird/Take
@onready var _place: Interactable = $Workshop/Place
@onready var _hold: Interactable = $Workshop/Hold
@onready var _wing: Node3D = $Workshop/Bird/Wing
@onready var _joint: Marker3D = $Workshop/Bird/WingMended
@onready var _peg: Node3D = $Workshop/Bird/WingMended/Peg
@onready var _repair_cam: Camera3D = $Workshop/RepairCamera
@onready var _gesture: Gesture = $Gesture
@onready var _fit_meter: ProgressBar = $HUD/FitMeter
@onready var _clamp: Node3D = $Workshop/Clamp  # carried.gd
@onready var _clamp_take: Interactable = $Workshop/Clamp/Take
@onready var _phone: Node3D = $Workshop/Phone
@onready var _answer: Interactable = $Workshop/Phone/Answer
@onready var _ring: AudioStreamPlayer3D = $Workshop/Phone/Ring
@onready var _portrait: FamilyPortrait = get_tree().get_first_node_in_group(&"family_portrait")

var _busy := false  # lines playing: Grandpa and the portrait don't answer
var _greeted := false
var _planting_seen := false
var _idle := 0.0
var _hinted := false
var _loose_wing: Transform3D
var _return_camera: Camera3D
var _body_was_visible: bool
@onready var _hand: Marker3D = $Workshop/BenchHand
var _reach: TwoBoneIK3D
var _palm: HandGrip
var _lean: PostureFix
var _wrist_to_grip := Vector3.ZERO
var _stool_footing: StoolFooting


## After the sit/stand blend, support Arthur's weight on the lower of his two boots.
## The heel and toe offsets are measured from the joints to the soles on his mesh.
class StoolFooting extends SkeletonModifier3D:
	func _process_modification_with_delta(_delta: float) -> void:
		var sk := get_skeleton()
		var sole := 0.0
		for side in ["Left", "Right"]:
			var heel := sk.get_bone_global_pose(sk.find_bone(side + "Foot")).origin.y
			var toe := sk.get_bone_global_pose(sk.find_bone(side + "Toes")).origin.y
			sole = minf(sole, minf(heel - 0.097, toe - 0.058))
		var hips := sk.find_bone("Hips")
		# Hips is the root of Arthur's rig, so this correction is in skeleton space.
		sk.set_bone_pose_position(hips, sk.get_bone_pose_position(hips) + Vector3.DOWN * sole)


func _ready() -> void:
	Cast.dress(_player)
	Cast.dress(_arthur)
	$Player/CameraPivot.position.y = 1.0  # an eight-year-old: the camera lower and closer
	$Player/CameraPivot/SpringArm3D.spring_length = 1.8
	_hud.watch(_interactor)
	_portrait.set_dust(0.0)
	_portrait.set_colour(FamilyPortrait.Part.ELEANOR, 1.0)  # the first visit; Grandpa is still grey
	_portrait.use.mode = Interactable.Mode.PRESS
	_portrait.use.prompt = "Touch family portrait"
	_portrait.use.one_shot = false
	_portrait.use.enabled = true
	_portrait.use.interacted.connect(_on_portrait)
	$House/Doors/FrontDoor.locked = false
	$House/Doors/FrontDoor.set_open(1.0)
	$House/Doors/LivingRoomDoor.set_open(1.0)
	var shed: Node3D = $House/Exterior/Shed
	# The actors, shelf pickups and both hands use coordinates local to the workshop floor.
	_workshop.global_transform = shed.global_transform
	shed.get_node("DoorLeft").set_open(1.0)  # the workshop door stands open
	shed.get_node("DoorRight").set_open(1.0)
	# Arthur has set the long sawhorse outside for the day. Danny can now get
	# alongside him at the bench. The stool faces across the open aisle.
	shed.get_node("Sawhorse").position = Vector3(1.47, 0, 2.70)
	shed.get_node("Sawhorse").rotation.y = PI * 0.5
	shed.get_node("Stool").position = _stage.mark(&"ArthurStool").position + Vector3.DOWN * 0.024
	_player.set_collision_mask_value(3, true)  # Arthur blocks feet without blocking the interaction ray.
	shed.get_node("Workbench/UnfinishedBird").visible = false  # in 2001 it's the bird on the shelf, its wing off
	$Workshop/Calendar/Month.text = "JUNE"
	$Workshop/Calendar/Day.text = "9"
	$Workshop/Calendar/Look.interacted.connect(func() -> void: _stage.say(CALENDAR))
	_answer.interacted.connect(_answer_phone)
	_ring.finished.connect(func() -> void:
		if beat == Beat.PHONE and _answer.enabled:
			_ring.play()
	)
	for i: Interactable in [_place, _hold, _clamp_take]:
		i.enabled = false
	_talk.interacted.connect(_on_talk)
	_bird_take.interacted.connect(_on_bird_taken)
	_place.interacted.connect(_on_bird_placed)
	_hold.progress_changed.connect(_on_hold_progress)
	_hold.interacted.connect(_finish_steadying)
	_clamp_take.interacted.connect(_on_clamp_taken)
	# Grandpa on his stool, not making anything
	_stage.stand(_arthur, &"ArthurStool")
	var seated := SitPose.on(_arthur)
	seated.seat_height = 0.413  # top of the stool above the plank floor
	seated.clothing_clearance = -0.007  # trousers meet the wood once his boots are supported
	seated.influence = 1.0
	_stool_footing = StoolFooting.new()
	seated.get_skeleton().add_child(_stool_footing)
	_stage.play(_arthur, &"Sad_Idle", &"")
	_hud.set_fade_colour(Color(1.0, 0.97, 0.9))
	_hud.fade_from_black(2.4)
	await _stage.wait(1.2)
	_hud.set_fade_colour(Color.BLACK)
	_hud.caption("9 June 2001", 3.0)
	_hud.set_objective("Find Grandpa.")


func _process(delta: float) -> void:
	if _gesture.active:
		_fit_wing(delta)
		return
	var p := _player.global_position
	if not _planting_seen and p.z > 6.3 and p.y < 1.0:  # out of the front door, past the pots by the step
		_planting_seen = true
		_stage.say(PLANTING)
	if not _busy and not _greeted and p.distance_to(_arthur.global_position) < 2.6:  # in the workshop doorway
		_greeted = true
		_greet()
	# a nudge from Grandpa if he's stuck
	if _greeted and beat in [Beat.FIND, Beat.CLAMP] and not _busy and not _hinted:
		_idle += delta
		if _idle > HINT_AFTER:
			_hinted = true
			_stage.say(HINT_BIRD if beat == Beat.FIND else HINT_CLAMP)


func _greet() -> void:
	_busy = true
	_interactor.locked = true
	if beat == Beat.FIND:
		_hud.set_objective("")
	_stage.play(_arthur, &"Idle", &"")  # he looks up and sets his tools aside
	_player.frame_subject(_arthur, 1.03)
	await _lines(GREETING)
	_interactor.locked = false
	_player.clear_focus()
	_busy = false


func _on_talk() -> void:
	if _busy:
		return
	match beat:
		Beat.FIND:
			_stage.say(LOOK_AROUND)
		Beat.SHOW:
			_show_bird()
		Beat.CLAMP:
			_stage.say(HINT_CLAMP)
		Beat.PASS:
			_pass_clamp()
		Beat.RETURN:
			_stage.say(GLUE_DRY)


func _on_bird_taken() -> void:
	if _busy or not await _take_from_shelf(_bird, &"BirdShelf"):
		return
	_bird_take.enabled = false
	beat = Beat.SHOW
	_hud.set_objective("Ask Grandpa about the bird.")
	_talk.prompt = "Show Grandpa the bird"
	_stage.say(TAKE_BIRD)


func _show_bird() -> void:
	_cutscene(true)
	if not await _walk_to_bench_mark(&"DannyShow"):
		return
	beat = Beat.PLACE
	_talk.prompt = "Speak to Grandpa"
	_hud.set_objective("")
	_stage.face(_player, _arthur.global_position, 0.4)
	await _lines(SHOW_BIRD)
	# he gets up and clears a place at the bench
	await _stage.stand_up(_arthur, 1.2)
	_stage.release(_stool_footing, 0.30)  # transfer his weight into the first walking step
	$Arthur/Solid/Shape.position.z = 0
	await _stage.walk(_arthur, [&"ArthurBench"], 0.8)
	await _stage.face(_arthur, _stage.mark(&"BirdOnBench").global_position, 0.4).finished
	_cutscene(false)
	_place.enabled = true


func _on_bird_placed() -> void:
	_cutscene(true)
	if not await _walk_to_bench_mark(&"DannyBench"):
		return
	_place.enabled = false
	beat = Beat.HOLD
	await _lay_on_bench(_bird, _stage.mark(&"BirdOnBench"))
	_wing.position.x = 0.059
	_loose_wing = _wing.transform
	_player.frame_subject(_bird, 0.07)
	await _stage.wait(0.4)
	_return_camera = get_viewport().get_camera_3d()
	_repair_cam.look_at_from_position(_bird.to_global(Vector3(-0.01, 0.455, 0.365)), _bird.to_global(Vector3(-0.01, 0.025, 0.079)))
	_repair_cam.make_current()
	$Workshop/RepairCamera/BenchLight.visible = true
	_body_was_visible = _body.visible
	_body.hide()
	_player.clear_focus()
	_peg.show()
	var gap := _wing.position - _joint.position
	_gesture.start(Vector2(0.5 + gap.x / WING_TRAVEL.x, gap.z / WING_TRAVEL.y))
	_hud.set_objective("Fit the loose wing", ["Move it onto the wooden peg with the mouse or arrow keys."])
	await _stage.line_part(HOLD_IT, LINE_UP, 0.0, WING_CUE_BREAK)
	if _gesture.active and not _hold.enabled:
		await wing_fitted
	await _stage.line_part(HOLD_IT, FITTED, WING_CUE_BREAK)
	if _gesture.active:
		await _hold.interacted
	_on_wing_held()


## The mouse and keyboard move the same piece across the bench. It tips up to
## meet the sloping joint as the edges approach. Once seated it stays aligned.
func _fit_wing(delta: float) -> void:
	if _hold.enabled:
		_hold.holding = _gesture.held
		return
	var keys := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	_gesture.hand = (_gesture.hand + keys * delta * 0.75).clamp(Vector2.ZERO, Vector2.ONE)
	var offset := (_gesture.hand - Vector2(0.5, 0.0)) * WING_TRAVEL
	var distance := offset.length()
	var fit := 1.0 - smoothstep(FIT_DISTANCE, 0.105, distance)
	_wing.transform = _loose_wing.interpolate_with(_joint.transform, fit)
	_wing.position.x = _joint.position.x + offset.x
	_wing.position.z = _joint.position.z + offset.y
	if distance <= FIT_DISTANCE:
		_wing.transform = _joint.transform
		_hold.enabled = true
		_fit_meter.show()
		_hud.set_objective("Hold the wing steady", ["Hold E or the left mouse button while Grandpa seats the peg."])
		wing_fitted.emit()


func _on_hold_progress(progress: float) -> void:
	_fit_meter.value = progress
	_peg.position.y = minf(_peg.position.y, lerpf(0.010, 0.0005, progress))


func _finish_steadying() -> void:
	_gesture.stop()
	_fit_meter.hide()
	_hud.set_objective("")


func _on_wing_held() -> void:
	await _lines([LET_GO])
	$Workshop/RepairCamera/BenchLight.visible = false
	_body.visible = _body_was_visible
	_return_camera.make_current()
	_cutscene(true)
	_stage.face(_arthur, _player.global_position, 0.6)
	await _lines(MENDED)
	beat = Beat.PHONE
	_talk.enabled = false
	_cutscene(false)
	_stage.face(_arthur, _phone.global_position, 0.45)
	_player.frame_subject(_phone, 0.05)
	_hud.set_objective("Answer the workshop phone.")
	_answer.enabled = true
	_ring.play()


func _answer_phone() -> void:
	_answer.enabled = false
	_ring.stop()
	_hud.set_objective("")
	_cutscene(true)
	$Workshop/Phone/Panel/SpeakerLight.show()
	var play_camera := get_viewport().get_camera_3d()
	var body_visible := _body.visible
	_body.hide()
	_repair_cam.look_at_from_position(_phone.to_global(Vector3(0.02, 0.31, 0.33)), _phone.to_global(Vector3(0, 0.045, 0)))
	_repair_cam.make_current()
	for i in PHONE_CALL.size():
		var text: String = PHONE_CALL[i]
		_stage.bus = &"Telephone" if text.begins_with("Henry:") else &"Dialogue"
		await _stage.line(text)
		if i == 0:
			_body.visible = body_visible
			play_camera.make_current()
	_stage.bus = &"Dialogue"
	$Workshop/Phone/Panel/SpeakerLight.hide()
	_stage.face(_arthur, _player.global_position, 0.45)
	await _stage.line_part(CLAMP_TAKE, ASK_CLAMP, 1.84)
	beat = Beat.CLAMP
	_talk.enabled = true
	_cutscene(false)
	_idle = 0.0
	_hinted = false
	_clamp_take.enabled = true
	Highlight.set_on(_clamp, 0.5)  # he's asked for it: show where it is
	_hud.set_objective("Set out the red-handled clamp for tomorrow.")


func _on_clamp_taken() -> void:
	if _busy or not await _take_from_shelf(_clamp, &"ClampShelf"):
		return
	_clamp_take.enabled = false
	Highlight.set_on(_clamp, 0.0)
	beat = Beat.PASS
	_talk.prompt = "Set the clamp on Grandpa's bench"


func _pass_clamp() -> void:
	_cutscene(true)
	if not await _walk_to_bench_mark(&"DannyClamp"):
		return
	beat = Beat.RETURN
	_talk.prompt = "Speak to Grandpa"
	_hud.set_objective("")
	await _lay_on_bench(_clamp, _stage.mark(&"ClampOnBench"))
	await _stage.face(_arthur, _player.global_position, 0.45).finished
	await _lines(CLAMPED)
	_cutscene(false)
	_hud.set_objective("Return to the family portrait.")
	_portrait.use.prompt = "Touch Grandpa's face in the portrait"


## A third-person prompt can be reached from either side of the open doors.
## Sweep Danny's actual capsule through each candidate stretch of aisle.
func _walk_to_bench_mark(destination: StringName) -> bool:
	var goal := _stage.mark(destination).global_position
	var start := _player.global_position
	start.y = goal.y
	var graph := AStar3D.new()
	graph.add_point(0, start)
	graph.add_point(1, goal)
	for marker: Marker3D in _stage.marks.get_node("Aisle").get_children():
		graph.add_point(graph.get_available_point_id(), marker.global_position)
	var collider: CollisionShape3D = $Player/CollisionShape3D
	var sweep := PhysicsShapeQueryParameters3D.new()
	sweep.shape = collider.shape
	sweep.exclude = [_player.get_rid()]
	sweep.collision_mask = _player.collision_mask
	var space := get_world_3d().direct_space_state
	for a in graph.get_point_count():
		for b in range(a + 1, graph.get_point_count()):
			sweep.transform.origin = graph.get_point_position(a) + collider.position + Vector3.UP * 0.04
			sweep.motion = graph.get_point_position(b) - graph.get_point_position(a)
			if is_equal_approx(space.cast_motion(sweep)[0], 1.0):
				graph.connect_points(a, b)
	var path := graph.get_point_path(0, 1)
	if path.is_empty():
		_cutscene(false)
		_hud.say(["I can get closer through the workshop aisle."])
		return false
	await _stage.walk(_player, Array(path.slice(1)), 1.0)
	return true


## Turn the right palm toward the tool, with bent fingers and an elbow outside
## Danny's ribs. The grip marker touches his middle knuckle.
func _begin_reach(at_shelf := false) -> void:
	var rig := _body.find_child("GeneralSkeleton", true, false) as Skeleton3D
	var wrist := rig.find_bone("RightHand")
	var finger := rig.find_bone("RightMiddleProximal")
	var facing := _stage.facing(_player).global_basis.orthonormalized()
	var fingers := facing * Vector3(-0.10, -0.50, -0.86).normalized()
	var palm := (facing.x.cross(fingers)).normalized()
	_hand.global_transform = Transform3D(Basis(fingers.cross(palm), fingers, palm),
		rig.to_global(rig.get_bone_global_pose(wrist).origin))
	var knuckle := rig.get_bone_global_rest(wrist).affine_inverse() * rig.get_bone_global_rest(finger).origin
	_wrist_to_grip = _hand.global_basis * knuckle * rig.global_basis.y.length()
	$Workshop/Elbow.global_position = _player.global_position + _workshop.global_basis * Vector3(0.30, 0.46 if at_shelf else 0.80, 0.34)
	_lean = PostureFix.new()
	_lean.shoulder_amount = 0.0
	_lean.waist_forward_deg = 20.0
	_lean.neck_counterbalance = 0.2
	_lean.influence = 0.0
	rig.add_child(_lean)
	_reach = _stage.reach(_body, "Right", _hand, $Workshop/Elbow, 0.3)
	_palm = HandGrip.on(_body, "Right", _hand, false, Vector3(30, 42, 18))
	_palm.wrist_limit = deg_to_rad(48.0)
	_palm.influence = 0.0
	var settle := create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	settle.tween_property(_palm, "influence", 1.0, 0.30)
	settle.tween_property(_lean, "influence", 1.0, 0.32)


func _release_reach() -> void:
	for pose: SkeletonModifier3D in [_reach, _palm, _lean]:
		_stage.release(pose, 0.36)
	await _palm.tree_exited


## Ease the last few millimetres to the real knuckle after the wrist has bent.
func _settle_grip(target: Vector3) -> void:
	var rig := _reach.get_skeleton()
	var finger := rig.find_bone("RightMiddleProximal")
	var elapsed := 0.0
	while elapsed < 0.22:
		await rig.skeleton_updated
		var gap := target - rig.to_global(rig.get_bone_global_pose(finger).origin)
		if gap.length() < 0.002:
			break
		var delta := get_process_delta_time()
		_hand.global_position += gap.limit_length(0.34 * delta)
		elapsed += delta


func _take_from_shelf(prop: Node3D, spot: StringName) -> bool:
	_cutscene(true)
	if not await _walk_to_bench_mark(spot):
		return false
	_player.frame_subject(prop, 0.27, _workshop.global_basis * Vector3(0.95, 0.48, 1.08))
	await _stage.face(_player, prop.grip.global_position, 0.30).finished
	await Kneel.blend(_stage, _body, 1.0, 0.62, 0.34).finished
	_begin_reach(true)
	var grasp: Vector3 = prop.grip.global_position - _wrist_to_grip
	var approach := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	approach.tween_property(_hand, "global_position", grasp + _workshop.global_basis * Vector3(0, 0.025, 0.12), 0.40)
	approach.tween_property(_hand, "global_position", grasp, 0.32)
	await approach.finished
	await _settle_grip(prop.grip.global_position)
	grasp = _hand.global_position
	prop.carry(_body)
	var withdraw := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	withdraw.tween_property(_hand, "global_position", grasp + Vector3(0, 0.038, 0), 0.18)
	withdraw.tween_property(_hand, "global_position", grasp + _workshop.global_basis * Vector3(0, 0.06, 0.34), 0.45)
	await withdraw.finished
	if prop == _clamp:
		# Turn the long bar along his leg once it is clear of the lower shelf.
		var upright := _body.global_basis.orthonormalized().inverse() * _workshop.global_basis * Basis(Vector3.RIGHT, PI / 2.0)
		create_tween().set_trans(Tween.TRANS_SINE).tween_method(
			func(turn: Quaternion) -> void: prop.grip_rotation = Basis(turn),
			prop.grip_rotation.get_rotation_quaternion(), upright.get_rotation_quaternion(), 0.42)
	Kneel.blend(_stage, _body, 0.0, 0.65)
	await _release_reach()
	await _stage.wait(0.30)
	_cutscene(false)
	return true


## The actual finger carries the prop over the lip, even while the elbow bends.
func _lay_on_bench(prop: Node3D, place: Marker3D) -> void:
	_player.frame_subject(place, 0.02, _workshop.global_basis * Vector3(0.92, 0.52, 1.02))
	await _stage.face(_player, place.global_position, 0.35).finished
	_begin_reach()
	var grip_at_rest: Vector3 = place.global_transform * prop.grip.position
	var wrist_at_rest := grip_at_rest - _wrist_to_grip
	var clearance := _hand.position
	clearance.z = maxf(clearance.z, -0.22)  # clearance for the projecting jaws as the clamp turns flat
	var outside := _workshop.to_global(clearance)
	var lift := outside
	lift.y = wrist_at_rest.y + 0.030
	var move := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	move.tween_property(_hand, "global_position", outside, 0.32)
	move.tween_property(_hand, "global_position", lift, 0.52)
	var flat := _body.global_basis.orthonormalized().inverse() * place.global_basis
	move.parallel().tween_method(func(turn: Quaternion) -> void: prop.grip_rotation = Basis(turn),
		prop.grip_rotation.get_rotation_quaternion(), flat.get_rotation_quaternion(), 0.52)
	move.tween_property(_hand, "global_position", wrist_at_rest + Vector3.UP * 0.022, 0.50)
	move.tween_property(_hand, "global_position", wrist_at_rest, 0.30)
	await move.finished
	await _settle_grip(grip_at_rest)
	wrist_at_rest = _hand.global_position
	prop.drop()
	prop.global_transform = place.global_transform
	var out := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	out.tween_property(_hand, "global_position", wrist_at_rest + _workshop.global_basis * Vector3(0, 0.05, 0.13), 0.30)
	await out.finished
	await _release_reach()


func _on_portrait() -> void:
	if _busy or beat == Beat.LEAVING:
		return
	if beat < Beat.RETURN:
		_stage.say(TOO_EARLY)
		return
	beat = Beat.LEAVING
	_portrait.use.enabled = false
	_hud.set_objective("")
	_cutscene(true)
	_player.frame_subject(_portrait, 0.0)
	await _stage.face(_player, _portrait.global_position, 0.3).finished
	await _stage.line(TOMORROW)
	_stage.reach(_body, "Right", $Marks/GlassTouch, $Marks/GlassElbow, 0.6)
	$Sounds/Swell.play()
	create_tween().tween_method(_hud.set_focus, 0.0, 1.0, 2.0)
	await _stage.wait(1.6)
	_hud.fade_to_black(1.2)
	for n in get_tree().get_nodes_in_group(&"ambience"):
		if n is AudioStreamPlayer or n is AudioStreamPlayer3D:
			create_tween().tween_property(n, "volume_db", -60.0, 1.2)
	await _stage.wait(1.6)
	_hud.set_focus(0.0)
	Story.grandpa_saved = true
	Era.current = Era.Period.NOW
	get_tree().change_scene_to_file(Story.present_house_scene())


func _lines(lines: Array) -> void:
	for text: String in lines:
		await _stage.line(text)


## A staged moment: Danny stands still, nothing can be used, and Grandpa doesn't answer E.
func _cutscene(on: bool) -> void:
	_busy = on
	_player.input_locked = on
	_interactor.locked = on
	_hud.set_cutscene(on)
	if on:
		_player.frame_subject(_arthur, 1.04 if SitPose.on(_arthur).influence > 0.5 else 1.39)
	else:
		_player.clear_focus()
