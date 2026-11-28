extends Node3D
## Senna's memory, 3 February 1977 (docs/story.md, "Packing and departure"): the tableau in the living room,
## 30 seconds of packing upstairs, the departure, the keys at the front door, then back to 2008.
## Load it with Era.current already set to THEN (the intro does), or the 1977 dressing is missing.
## Every position it uses is a Marker3D under Marks; a marker's -Z is the way the person stands facing.

const PRESENT_SCENE := "res://scenes/main.tscn"
## Seconds the key prompt stays up at the front door.
const KEY_WINDOW := 2.0
const WALK_SPEED := 1.2
const WALK_CLIP_SPEED := 1.4  # m/s the Mixamo "Walk" clip covers at normal speed

@onready var _player: CharacterBody3D = $Player
@onready var _body: Node3D = $Player/Body
@onready var _pivot: Node3D = $Player/CameraPivot
@onready var _interactor: Interactor = $Player.find_child("Interactor", true, false)
@onready var _hud: CanvasLayer = $HUD
@onready var _davor: Node3D = $Davor
@onready var _leda: Node3D = $Leda
@onready var _car: Node3D = $Car
@onready var _front_door: Node3D = $House/Doors/FrontDoor
@onready var _carried: Array[Node] = [$Props/SuitcaseL, $Props/SuitcaseR, $Props/ExerciseBook]

var _packing: Packing
var _departing := false
var _key_open := false
var _key_hit := false


func _ready() -> void:
	set_process(false)
	_player.input_locked = true
	_interactor.locked = true
	_hud.watch(_interactor)
	_hud.set_cutscene(true)
	# every room she needs is open: 30 seconds leave no time for doors
	for door: Node3D in [$House/Doors/LivingRoomDoor, $House/Upstairs/Doors/ChildsRoomDoor,
			$House/Upstairs/Doors/SewingRoomDoor, $House/Upstairs/Doors/BoxRoomDoor]:
		door.set_open(1.0)
	_front_door.locked = false
	for lid: Node3D in $Props/OpenSuitcases.find_children("*_top", "", true, false):
		lid.rotate_object_local(Vector3.RIGHT, deg_to_rad(-105.0))
	# the suitcase model is a pair: each carried one shows its own half
	for part: Node3D in $Props/SuitcaseL.find_children("vintage_suitcase_02_*", "", true, false):
		part.visible = false
	for part: Node3D in $Props/SuitcaseR.find_children("vintage_suitcase_01_*", "", true, false):
		part.visible = false
	for item: Node3D in $Pickups.get_children():
		var use: Interactable = item.get_node("Interactable")
		use.enabled = false
		use.interacted.connect(_take.bind(item))
	$StairTrigger.body_entered.connect(_on_stairs)
	_tableau()


func _process(delta: float) -> void:
	_packing.tick(delta)
	if not _packing.expired:
		_hud.show_timer(_packing.time_left)


func _unhandled_input(event: InputEvent) -> void:
	if _key_open and event.is_action_pressed("interact"):
		_key_hit = true


## Senna turns from the window to the clock; Davor steps into the lamplight by the open suitcases, then tries the catch.
func _tableau() -> void:
	$Cameras/Tableau.make_current()
	_stand(_player, &"SennaWindow")
	_stand(_davor, &"DavorDoor")
	_leda.visible = false
	_hud.fade_from_black(2.5)
	_hud.say(["3 February 1977"], 3.5)
	var hand := _reach(_player, "Right", $Marks/Catch, $Marks/CatchElbow)  # her hand rests on the window catch
	await _wait(3.0)
	_release(hand, 0.7)
	_turn(_body, _mark(&"SennaClock").global_rotation.y, 1.4)  # she checks the clock
	await _walk(_davor, [&"DavorSuitcases"])
	_play(_davor, &"Interact")  # he makes room for Leda's things
	await _wait(2.6)
	_hud.say(["The car is waiting.",
		"Leda's schoolbooks from her room. Her application from the box-room suitcase. A spare blanket from the sewing table."], 3.4)
	_walk(_player, [&"SennaAside"])
	await _walk(_davor, [&"DavorWindow"])
	var thumb := _reach(_davor, "Right", $Marks/Catch, $Marks/CatchElbow, 0.6)  # he tests the window catch
	await _wait(2.4)
	_release(thumb, 0.6)
	await _wait(4.0)
	_hud.fade_to_black(0.6)
	await _wait(1.2)
	_start_packing()


func _start_packing() -> void:
	_stand(_player, &"Landing")
	_pivot.rotation = Vector3(-0.15, _mark(&"Landing").global_rotation.y, 0.0)
	_davor.visible = false
	(_player.find_child("ThirdPersonCamera", true, false) as Camera3D).make_current()
	_hud.set_cutscene(false)
	_hud.fade_from_black(0.8)
	_player.input_locked = false
	_interactor.locked = false
	_set_pickups(true)
	_packing = Packing.new()
	_packing.ran_out.connect(_on_time_up)
	set_process(true)


func _take(item: Node3D) -> void:
	if _packing.take(StringName(item.name.to_lower())):
		item.queue_free()


func _on_time_up() -> void:
	_set_pickups(false)
	_hud.hide_timer()
	_hud.say(["No more time."])


func _set_pickups(on: bool) -> void:
	for item in $Pickups.get_children():
		(item.get_node("Interactable") as Interactable).enabled = on


## Her first step down the main staircase starts the departure.
func _on_stairs(body: Node3D) -> void:
	if body == _player and _packing and not _departing:
		_departing = true
		_depart()


func _depart() -> void:
	set_process(false)
	_player.input_locked = true
	_interactor.locked = true
	_hud.set_cutscene(true)
	_hud.hide_timer()
	_set_pickups(false)
	$Cameras/Hall.make_current()
	for prop: Node3D in $Props.find_children("OpenSuitcases") + $Props.find_children("Clothes*"):
		prop.visible = false
	$Props/SuitcaseL.visible = true
	$Props/SuitcaseR.visible = true
	$Props/ExerciseBook.visible = true
	$Props/ExerciseBook.carry(_leda)  # she holds it against her chest
	_reach(_leda, "Right", $Props/ExerciseBook/RightHold, $Props/ExerciseBook/RightElbow)
	_reach(_leda, "Left", $Props/ExerciseBook/LeftHold, $Props/ExerciseBook/LeftElbow)
	_davor.visible = true
	_leda.visible = true
	_stand(_davor, &"DavorHall")
	_stand(_leda, &"LedaHall")
	_front_door.set_open(1.0)
	await _walk(_player, [&"StairTop", &"StairFoot", &"SennaHall"])
	_play(_davor, &"Interact")  # he takes what she collected
	await _wait(2.2)
	await _walk(_davor, [&"DavorCases"])
	_play(_davor, &"Interact")
	await _wait(1.3)
	$Props/SuitcaseL.carry(_davor)
	$Props/SuitcaseR.carry(_davor)
	await _wait(1.3)
	await _walk(_davor, [&"DavorTable"])
	$Props/Keys.visible = true  # he leaves the house keys on the hall table for her
	_sound($Sounds/Keys)
	await _wait(0.9)
	_walk(_davor, [&"Door", &"Porch", &"Step", &"Path1", &"Path2", &"Gate", &"CarDavor"])
	await _wait(1.5)
	_walk(_leda, [&"Door", &"Porch", &"Step", &"Path1", &"Path2", &"Gate", &"CarLeda"])
	await _wait(1.0)
	await _walk(_player, [&"SennaDoor"])
	var took_keys := await _key_prompt()
	if took_keys:
		$Props/Keys.visible = false
		_sound($Sounds/Keys)
		await _wait(0.5)
	await _walk(_player, [&"Door", &"Porch"])
	_front_door.interact()  # she pulls it shut
	await _wait(1.3)
	if took_keys:
		_sound($Sounds/Lock)  # and locks it
		await _wait(0.8)
	Story.door_locked = took_keys
	_drive_away()


## The brief Interact prompt at the front door, while the keys are still in reach. True if it was pressed in time.
func _key_prompt() -> bool:
	_key_hit = false
	_key_open = true
	_hud.show_prompt(true)
	var left := KEY_WINDOW
	while left > 0.0 and not _key_hit:
		await get_tree().process_frame
		left -= get_process_delta_time()
	_key_open = false
	_hud.show_prompt(false)
	return _key_hit


func _drive_away() -> void:
	_hud.black()
	await _wait(0.6)
	$Cameras/Lane.make_current()
	_davor.visible = false
	_leda.visible = false
	for prop: Node3D in _carried:
		prop.visible = false
	# from the road, one warm square in the dark: only the living room is still lit
	for light: Node3D in $House.find_children("*", "OmniLight3D", true, false) + $House.find_children("*Glow", "MeshInstance3D", true, false):
		if not str(light.get_path()).contains("LivingRoom"):
			light.visible = false
	_stand(_player, &"Path2")
	_hud.fade_from_black(1.0)
	await _walk(_player, [&"Gate", &"CarSenna"])
	_body.visible = false
	_sound($Car/Engine)
	await _wait(1.4)
	var drive := create_tween()
	drive.tween_property(_car, "global_position", _mark(&"CarGone").global_position, 7.0).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await _wait(4.0)
	_hud.fade_to_black(2.5)
	await _wait(3.2)
	Story.items = _packing.items
	Story.memory_done = true
	Era.current = Era.Period.NOW
	get_tree().change_scene_to_file(PRESENT_SCENE)


func _mark(mark: StringName) -> Node3D:
	return $Marks.get_node(NodePath(mark))


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


func _sound(player: Node) -> void:
	if player.stream:
		player.play()


## The node that turns when this person turns: the player's body, or an NPC's own root.
func _facing(who: Node3D) -> Node3D:
	return _body if who == _player else who


func _stand(who: Node3D, mark: StringName) -> void:
	who.global_position = _mark(mark).global_position
	_facing(who).global_rotation.y = _mark(mark).global_rotation.y


func _turn(node: Node3D, yaw: float, seconds: float) -> void:
	var from := node.global_rotation.y
	create_tween().tween_method(func(a: float) -> void: node.global_rotation.y = a, from, from + angle_difference(from, yaw), seconds)


## Puts a hand on `target` with the engine's two-bone IK, on top of whatever clip plays; `elbow` is where the elbow
## points. Returns the modifier: _release() it to let the arm go back to the clip.
func _reach(who: Node3D, side: String, target: Node3D, elbow: Node3D, ease_in := 0.0) -> TwoBoneIK3D:
	var ik := TwoBoneIK3D.new()
	who.find_child("GeneralSkeleton", true, false).add_child(ik)
	ik.setting_count = 1
	ik.set_root_bone_name(0, side + "UpperArm")
	ik.set_middle_bone_name(0, side + "LowerArm")
	ik.set_end_bone_name(0, side + "Hand")
	ik.set_target_node(0, ik.get_path_to(target))
	ik.set_pole_node(0, ik.get_path_to(elbow))
	if ease_in > 0.0:
		ik.influence = 0.0
		create_tween().tween_property(ik, "influence", 1.0, ease_in)
	return ik


func _release(ik: TwoBoneIK3D, seconds: float) -> void:
	var out := create_tween()
	out.tween_property(ik, "influence", 0.0, seconds)
	out.tween_callback(ik.queue_free)


func _play(who: Node3D, clip: StringName) -> void:
	var anim: AnimationPlayer = who.get_node("AnimationPlayer")
	anim.play(clip, 0.25)
	anim.queue(&"Idle")


## Walks someone through the marks, a straight line to each. Await it, or call it bare to let it run alongside.
func _walk(who: Node3D, marks: Array, speed := WALK_SPEED) -> void:
	_set_walking(who, true, speed)
	for mark: StringName in marks:
		var to := _mark(mark).global_position
		var flat := Vector2(to.x - who.global_position.x, to.z - who.global_position.z)
		if flat.length() > 0.05:
			_turn(_facing(who), atan2(-flat.x, -flat.y), 0.3)
		var step := create_tween()
		step.tween_property(who, "global_position", to, who.global_position.distance_to(to) / speed)
		await step.finished
	_set_walking(who, false, speed)


func _set_walking(who: Node3D, on: bool, speed: float) -> void:
	if who == _player:
		_player.cutscene_walk = 1.0 if on else 0.0
		return
	var anim: AnimationPlayer = who.get_node("AnimationPlayer")
	if on:
		anim.play(&"Walk", 0.3, speed / WALK_CLIP_SPEED)
	else:
		anim.play(&"Idle", 0.3)
