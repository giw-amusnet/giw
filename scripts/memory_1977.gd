extends Node3D
## Senna's memory, 3 February 1977 (docs/story.md, "Packing and departure"): the tableau in the living room,
## a minute of packing upstairs, the departure, the keys at the front door, then back to 2008.
## Load it with Era.current already set to THEN (the intro does), or the 1977 dressing is missing.
## Every position it uses is a Marker3D under Marks; a marker's -Z is the way the person stands facing.

const PRESENT_SCENE := "res://scenes/main.tscn"
## What Davor tells Senna by the open suitcases (docs/story.md: what to fetch, who has what), then his last word at
## the window. Each line stays up long enough to read (_line).
const BRIEFING: PackedStringArray = [
	"Davor: There. Room for Leda's things.",
	"Davor: The car is outside. We have to make the ferry.",
	"Senna: What else does she need?",
	"Davor: Her schoolbooks, from her room.",
	"Davor: The application. It's in the suitcase in the box room.",
	"Davor: And the spare blanket on the sewing table. The crossing will be cold.",
	"Senna: The papers?",
	"Davor: I have them. Leda has her exercise book.",
]
const LAST_WORD := "Davor: A minute, Senna. Anything we don't take stays here."
## Reading time for a line: this much, plus READ_PER_CHAR seconds per character.
const READ_BASE := 1.6
const READ_PER_CHAR := 0.055
## Real seconds the key prompt stays up at the front door (the scene runs slowed down meanwhile).
const KEY_WINDOW := 3.0
## How slow the world runs while the key prompt is up.
const KEY_SLOWMO := 0.35
## How close Senna has to be to take something (metres, along the floor).
const PICK_RANGE := 1.6
const OBJECTIVE := "Pack Leda's things before the car goes"
## Objective line for each pickup (by its node name, lowercased); also what's said when it's taken.
const ITEMS := {
	&"schoolbooks": ["Leda's schoolbooks (her room)", "Take the schoolbooks"],
	&"application": ["Her application, in the box-room suitcase", "Take the suitcase with the application"],
	&"blanket": ["A spare blanket (sewing-room table)", "Take the blanket"],
}
const GO_DOWN := "Go downstairs when you're ready"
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
var _packing_on := false  # the minute upstairs is running
var _near: Node3D  # the pickup in reach, if any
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
		(item.get_node("Interactable") as Interactable).enabled = false  # taken by walking up to them, see _physics_process
	Story.items.clear()
	# the application is in one of the box-room suitcases: the pickup is a copy of that one, so the house's goes
	for part: Node3D in $Pickups/Application/Suitcase.find_children("vintage_suitcase_01_*", "", true, false):
		part.visible = false
	for part: Node3D in $House/Upstairs/BoxRoom/vintage_suitcase.find_children("vintage_suitcase_02_*", "", true, false):
		part.visible = false
	$StairTrigger.body_entered.connect(_on_stairs)
	_tableau()


func _process(delta: float) -> void:
	_packing.tick(delta)
	if not _packing.expired:
		_hud.show_timer(_packing.time_left)


## While packing, the nearest thing within reach on her floor is the one E takes.
func _physics_process(_delta: float) -> void:
	if not _packing_on:
		return
	var best: Node3D = null
	var best_d := PICK_RANGE
	for item: Node3D in $Pickups.get_children():
		if item.is_queued_for_deletion() or absf(item.global_position.y - _player.global_position.y) > 1.6:
			continue
		var d := Vector2(item.global_position.x - _player.global_position.x, item.global_position.z - _player.global_position.z).length()
		if d < best_d:
			best = item
			best_d = d
	if best != _near:
		if is_instance_valid(_near):
			Highlight.set_on(_near, 0.5)
		_near = best
		if _near:
			Highlight.set_on(_near, 1.3)
			_hud.show_prompt(true, ITEMS[_id(_near)][1])
		else:
			_hud.show_prompt(false)


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("interact"):
		return
	if _key_open:
		_key_hit = true
	elif _packing_on and _near:
		_take(_near)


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
	await _wait(1.2)
	for line: String in BRIEFING:
		await _line(line)
	_walk(_player, [&"SennaAside"])
	await _walk(_davor, [&"DavorWindow"])
	var thumb := _reach(_davor, "Right", $Marks/Catch, $Marks/CatchElbow, 0.6)  # he tests the window catch
	await _wait(1.2)
	await _line(LAST_WORD)
	_release(thumb, 0.6)
	await _wait(0.8)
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
	# the pickups are found by distance (_physics_process), so the look ray stays off: no doors to fiddle with
	_packing = Packing.new()
	_packing.ran_out.connect(_on_time_up)
	_set_pickups(true)
	_update_objective()
	set_process(true)


func _take(item: Node3D) -> void:
	if not _packing.take(_id(item)):
		return
	Story.items = _packing.items.duplicate()  # kept as it happens, so the present knows even if this is cut short
	_sound($Sounds/Pick)
	Highlight.set_on(item, 0.0)
	item.queue_free()
	_near = null
	_hud.show_prompt(false)
	_update_objective()


func _id(item: Node3D) -> StringName:
	return StringName(item.name.to_lower())


func _update_objective() -> void:
	var lines := PackedStringArray()
	var done := PackedStringArray()
	for id: StringName in ITEMS:
		lines.append(ITEMS[id][0])
		if id in _packing.items:
			done.append(ITEMS[id][0])
	lines.append("Everything's packed. Go downstairs" if _packing.items.size() == ITEMS.size() else GO_DOWN)
	_hud.set_objective(OBJECTIVE, lines, done)


## Out of time: the car can't wait any longer, wherever she is.
func _on_time_up() -> void:
	if _departing:
		return
	_departing = true
	_set_pickups(false)
	_player.input_locked = true
	_hud.hide_timer()
	_hud.set_objective("")
	_hud.say(["No more time. The car's waiting."], 2.2)
	await _wait(1.6)
	_hud.fade_to_black(0.6)
	await _wait(0.8)
	_stand(_player, &"StairTop")  # out of whichever room she was in
	_hud.fade_from_black(0.6)
	_depart()


func _set_pickups(on: bool) -> void:
	_packing_on = on
	for item: Node3D in $Pickups.get_children():
		Highlight.set_on(item, 0.5 if on else 0.0)
	if not on:
		_near = null
		_hud.show_prompt(false)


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
	_hud.set_objective("")
	_set_pickups(false)
	Story.items = _packing.items.duplicate()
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
		var to_keys: Vector3 = $Props/Keys.global_position - _player.global_position
		_turn(_body, atan2(-to_keys.x, -to_keys.z), 0.25)  # to the table
		_player.get_node("Body/AnimationTree").set("parameters/interact/request", AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE)
		await _wait(0.7)
		$Props/Keys.visible = false
		_sound($Sounds/Keys)
		await _wait(0.6)
	await _walk(_player, [&"Door", &"Porch"])
	_front_door.interact()  # she pulls it shut
	await _wait(1.3)
	if took_keys:
		_sound($Sounds/Lock)  # and locks it
		_hud.caption("She locks the door and takes the keys with her.", 3.5)
	else:
		_hud.caption("The door is shut but not locked. The keys stay on the hall table.", 3.5)
	await _wait(2.4)
	Story.door_locked = took_keys
	_drive_away()


## At the front door the keys are still on the hall table. The moment slows down and the camera finds them:
## a few seconds, shown by the bar under the prompt, to take them and lock up. Whether she does decides how
## Orin gets in, 31 years later. True if E was pressed in time.
func _key_prompt() -> bool:
	var keys: Node3D = $Props/Keys
	var cam := Camera3D.new()
	cam.fov = 55.0
	add_child(cam)
	# from further into the hall, over the end of the table: the keys in front on the left, Senna by the door
	var chest := _player.global_position + Vector3(0, 1.2, 0)
	cam.look_at_from_position(Vector3(keys.global_position.x + 0.4, 1.4, keys.global_position.z - 1.0), keys.global_position.lerp(chest, 0.5))
	cam.make_current()
	Highlight.set_on(keys, 1.4)
	_hud.say(["The keys..."], 2.0)
	Engine.time_scale = KEY_SLOWMO
	_key_hit = false
	_key_open = true
	_hud.show_prompt(true, "Take the keys and lock the door")
	# real time: the slow motion doesn't stretch the window (but the pause menu stops it)
	var last := Time.get_ticks_msec()
	var waited := 0.0
	var left := 1.0
	while left > 0.0 and not _key_hit:
		_hud.set_prompt_bar(left)
		await get_tree().process_frame
		var now := Time.get_ticks_msec()
		if not get_tree().paused:
			waited += (now - last) / 1000.0
		last = now
		left = 1.0 - waited / KEY_WINDOW
	_key_open = false
	Engine.time_scale = 1.0
	_hud.show_prompt(false)
	Highlight.set_on(keys, 0.0)
	$Cameras/Hall.make_current()
	cam.queue_free()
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


## Shows one line of dialogue as a subtitle and waits until it has been up long enough to read, plus its fades.
func _line(text: String) -> void:
	var read := READ_BASE + text.length() * READ_PER_CHAR
	_hud.say([text], read - text.length() * 0.02)  # say() adds 0.02 s per character itself
	await _wait(read + 0.9)


func _mark(mark: StringName) -> Node3D:
	return $Marks.get_node(NodePath(mark))


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, false).timeout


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
