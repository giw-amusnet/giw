class_name Stage
extends Node
## Cutscene staging shared by the story scenes. People stand on and walk between Marker3Ds under `marks` (a
## marker's -Z is the way they face), turn, put a hand somewhere (two-bone IK) and play clips; lines of dialogue
## show as subtitles and wait until they've been read.
## "Who" is a character scene's root (scenes/characters/*.tscn, with an AnimationPlayer), or the Player: it is
## moved by setting cutscene_walk, and turns its Body in third person or itself in first person.

const WALK_SPEED := 1.2
const WALK_CLIP_SPEED := 1.4  # m/s the Mixamo "Walk" clip covers at normal speed, on an adult
const ADULT_HIPS := 0.95  # metres from the ground to an adult's hips
## Reading time for a line: this much, plus READ_PER_CHAR seconds per character.
const READ_BASE := 1.6
const READ_PER_CHAR := 0.055

## Where the Marker3Ds are.
@export var marks: Node
@export var hud: CanvasLayer


func mark(name: StringName) -> Node3D:
	return marks.get_node(NodePath(name))


## Waits `seconds` of game time; stops while the game is paused (Esc).
func wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, false).timeout


## Shows a sequence of Daniel's thoughts. A VoicedStage can also play their recordings.
func thoughts(lines: PackedStringArray, seconds_per_line := 2.8) -> void:
	await hud.say(lines, seconds_per_line)


## Shows one line of dialogue as a subtitle and waits until it has been up long enough to read, plus its fades.
func line(text: String) -> void:
	var read := READ_BASE + text.length() * READ_PER_CHAR
	hud.say([text], read - text.length() * 0.02)  # say() adds 0.02 s per character itself
	await wait(read + 0.9)


## A line from the guide girl, whom only Daniel sees: her voice goes through the echoing "Ghost" audio bus
## (default_bus_layout.tres), inside his head rather than from where she stands, and her subtitle echoes. A
## VoicedStage plays her recorded line; here `voice` is played if given.
func ghost_line(text: String, voice: AudioStream = null) -> void:
	if voice:
		var p := AudioStreamPlayer.new()
		p.stream = voice
		p.bus = &"Ghost"
		p.volume_db = -3.0
		add_child(p)
		p.play()
		p.finished.connect(p.queue_free)
	var read := READ_BASE + text.length() * READ_PER_CHAR
	hud.say([text], read - text.length() * 0.02, true)
	await wait(read + 0.9)


func stand(who: Node3D, at: StringName) -> void:
	who.global_position = mark(at).global_position
	facing(who).global_rotation.y = mark(at).global_rotation.y


## The node that turns when this person turns.
func facing(who: Node3D) -> Node3D:
	if who is CharacterBody3D and who.has_method(&"set_view_mode"):
		return who.get_node("Body") if who.view == 1 else who  # 1: third person
	return who


func turn(node: Node3D, yaw: float, seconds: float) -> Tween:
	var from := node.global_rotation.y
	var t := create_tween()
	t.tween_method(func(a: float) -> void: node.global_rotation.y = a, from, from + angle_difference(from, yaw), seconds)
	return t


## Turns someone to face a point.
func face(who: Node3D, point: Vector3, seconds := 0.6) -> Tween:
	var d := point - who.global_position
	return turn(facing(who), atan2(-d.x, -d.z), seconds)


## Puts a hand on `target` with the engine's two-bone IK, on top of whatever clip plays; `elbow` is where the elbow
## points. Returns the modifier: release() it to let the arm go back to the clip.
func reach(who: Node3D, side: String, target: Node3D, elbow: Node3D, ease_in := 0.0) -> TwoBoneIK3D:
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


func release(ik: TwoBoneIK3D, seconds: float) -> void:
	if not is_instance_valid(ik):
		return
	var out := create_tween()
	out.tween_property(ik, "influence", 0.0, seconds)
	out.tween_callback(ik.queue_free)


## Sits someone down (SitPose): they turn the way `seat` faces and lower onto it. `seat` marks where their feet go
## when standing, under the back of the seat (garden_bench.tscn's Seat1 / Seat2).
func sit(who: Node3D, seat: Node3D, seconds := 1.0) -> void:
	var pose := SitPose.on(who)
	turn(facing(who), seat.global_rotation.y, minf(0.5, seconds))
	var t := create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t.tween_property(who, "global_position", seat.global_position, seconds)
	t.tween_property(pose, "influence", 1.0, seconds)
	await t.finished


## Gets someone up from sitting, a short step forward from the seat.
func stand_up(who: Node3D, seconds := 1.0) -> void:
	var pose := SitPose.on(who)
	var ahead := -facing(who).global_basis.z
	ahead.y = 0.0
	var t := create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t.tween_property(who, "global_position", who.global_position + ahead.normalized() * 0.35, seconds)
	t.tween_property(pose, "influence", 0.0, seconds)
	await t.finished


## Plays a clip once, then goes back to `then` (or stays on it if `then` is empty).
func play(who: Node3D, clip: StringName, then := &"Idle", speed := 1.0) -> void:
	var anim: AnimationPlayer = who.get_node("AnimationPlayer")
	anim.play(clip, 0.3, speed)
	if then != &"":
		anim.queue(then)


## Walks someone through the marks, a straight line to each. Await it, or call it bare to let it run alongside.
func walk(who: Node3D, to: Array, speed := WALK_SPEED) -> void:
	_set_walking(who, true, speed)
	for m: StringName in to:
		if not is_instance_valid(who):
			return
		var at := mark(m).global_position
		var flat := Vector2(at.x - who.global_position.x, at.z - who.global_position.z)
		if flat.length() > 0.05:
			turn(facing(who), atan2(-flat.x, -flat.y), 0.3)
		var step := create_tween()
		step.tween_property(who, "global_position", at, who.global_position.distance_to(at) / speed)
		await step.finished
	if is_instance_valid(who):
		_set_walking(who, false, speed)


func _set_walking(who: Node3D, on: bool, speed: float) -> void:
	if who.has_method(&"set_view_mode"):
		who.cutscene_walk = 1.0 if on else 0.0
		return
	var anim: AnimationPlayer = who.get_node("AnimationPlayer")
	if on:
		anim.play(&"Walk", 0.3, speed / (WALK_CLIP_SPEED * _leg_scale(who)))
	else:
		anim.play(&"Idle", 0.3)


## How long someone's legs are next to an adult's (hip height / ADULT_HIPS): a child's stride is shorter, so the
## walk clip has to run faster for the same speed or the feet slide.
func _leg_scale(who: Node3D) -> float:
	if who.has_meta(&"leg_scale"):
		return who.get_meta(&"leg_scale")
	var k := 1.0
	var sk: Skeleton3D = who.find_child("GeneralSkeleton", true, false)
	var hips := sk.find_bone("Hips") if sk else -1
	if hips >= 0:
		var y := (sk.global_transform * sk.get_bone_global_rest(hips).origin).y - who.global_position.y
		k = clampf(y / ADULT_HIPS, 0.4, 1.3)
	who.set_meta(&"leg_scale", k)
	return k
