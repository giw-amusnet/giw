extends CharacterBody3D
## The player. First person in the present; third person in the past (call set_view_mode).
## Esc opens the pause menu (the "Pause" autoload, pause_menu.gd); a click captures the mouse again if it got
## loose. V toggles the view in debug builds.
## Interaction (E) is done by the Interactor under the active camera; in third person it moves to the third-person camera.

enum View { FIRST_PERSON, THIRD_PERSON }

const WALK_TRANSITION_TIME := 0.14

@export var speed := 2.0  # slow on purpose: this is a walk through memories, not a shooter
@export var mouse_sensitivity := 0.002
@export var view := View.FIRST_PERSON:
	set = set_view_mode
## How quickly the body turns towards the walking direction in third person.
@export var turn_speed := 10.0
## Walking speed in the past (third person). Slower than first person so the walk animation looks natural.
@export var third_person_speed := 1.2
## Character model for third person. Empty: the heir. The past sets Danny, Daniel at eight (Ansel's model).
@export var body_scene: PackedScene
## Standing eye level. Zero fits the camera to the current rig.
@export var eye_height := 0.0

## Walking speed of the imported stride in m/s. Zero measures it from the character's rig.
@export var walk_clip_speed := 0.0

## Metres walked between footstep sounds.
@export var stride := 0.8

## On during cutscenes: no walking or looking.
var input_locked := false
## Speed in m/s while a scene walks the player to a mark.
var cutscene_walk_speed := 0.0

@onready var camera: Camera3D = $Camera3D
@onready var _tp_camera: Camera3D = $CameraPivot/SpringArm3D/ThirdPersonCamera
@onready var _pivot: Node3D = $CameraPivot
@onready var _body: Node3D = $Body  # the character model (Body/Heir) and its animation nodes live here
@onready var _anim: AnimationTree = $Body/AnimationTree
@onready var _interactor: Interactor = $Camera3D/Interactor  # intro.gd and the HUD hold on to this node
@onready var _spring: SpringArm3D = $CameraPivot/SpringArm3D
@onready var _steps: AudioStreamPlayer = $Footsteps
var _walked := 0.0  # metres since the last footstep
var _walk_blend := 0.0
var _subject: Node3D
var _subject_height := 0.0
var _shot_offset := Vector3.ZERO
var _manual_look := false
## Third person: where the boom was before a framed shot moved it (frame_subject with an offset), to go back to.
var _shoulder_home := Vector3.ZERO
var _arm_length := 0.0
var _shoulder_side := 0.0
var _boom_moved := false
## How far the boom sits to the side in a framed shot: the shots were framed with it scaled to the body
## (0.21 m for Danny), which keeps it clear of the props beside the subject.
var _shot_side := 0.0


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_spring.add_excluded_object(get_rid())
	if body_scene:
		var old := _body.get_node("Heir")
		var adult_head := _head_height(old)
		var model := body_scene.instantiate() as Node3D
		model.transform = old.transform
		old.free()
		model.name = "Heir"  # the AnimationPlayer and AnimationTree are rooted at ../Heir
		_body.add_child(model)
		model.find_child("GeneralSkeleton", true, false).add_child(PostureFix.new())  # as on the heir
		if eye_height <= 0.0 and adult_head > 0.0:
			eye_height = camera.position.y * _head_height(model) / adult_head
	if eye_height <= 0.0:
		eye_height = camera.position.y
	if walk_clip_speed <= 0.0:
		walk_clip_speed = Stage.walk_clip_speed(_body)
	camera.position.y = eye_height
	# The third-person boom stays as the scene has it (CameraPivot, SpringArm3D): the past sets Danny's lower and closer.
	var stature := eye_height / 1.665
	_shot_side = _spring.position.x * stature
	var collider: CollisionShape3D = $CollisionShape3D
	var capsule := collider.shape as CapsuleShape3D
	capsule.radius = 0.3 * stature
	capsule.height = 1.75 * stature
	collider.position.y = capsule.height / 2.0
	set_view_mode(view)


## How high a body's head bone stands above the player's feet, at rest.
func _head_height(model: Node3D) -> float:
	var sk: Skeleton3D = model.find_child("GeneralSkeleton", true, false)
	var head := sk.find_bone("Head") if sk else -1
	if head < 0:
		return 0.0
	return (sk.global_transform * sk.get_bone_global_rest(head).origin).y - global_position.y


## Switch between first and third person. Keeps looking the same way across the switch.
func set_view_mode(v: View) -> void:
	view = v
	if not is_node_ready():
		return
	var third := v == View.THIRD_PERSON
	if third:
		_pivot.rotation = Vector3(clampf(camera.rotation.x, -1.2, 0.6), 0.0, 0.0)
		_body.rotation.y = 0.0
		_walk_blend = 0.0
		_anim.set("parameters/locomotion/blend_position", _walk_blend)
	else:
		rotate_y(_pivot.rotation.y)
		camera.rotation.x = _pivot.rotation.x
		_pivot.rotation = Vector3.ZERO
	camera.current = not third
	_tp_camera.current = third
	_body.visible = third
	_anim.active = third  # no point animating a hidden body
	# the one Interactor follows the active camera, so the HUD prompt keeps working in both views
	_interactor.reparent(_tp_camera if third else camera, false)
	_interactor.transform = Transform3D.IDENTITY
	_interactor.reach_offset = 0.0


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		if input_locked and not is_instance_valid(_subject):
			return
		var r: Vector2 = event.relative * mouse_sensitivity
		if r.is_zero_approx():
			return
		_manual_look = true
		if view == View.THIRD_PERSON:
			_pivot.rotation.y -= r.x
			_pivot.rotation.x = clampf(_pivot.rotation.x - r.y, -1.2, 0.6)
		else:
			rotate_y(-r.x)
			camera.rotation.x = clampf(camera.rotation.x - r.y, -1.4, 1.4)
	elif input_locked:
		return
	elif event.is_action_pressed("toggle_view") and OS.is_debug_build():
		set_view_mode(View.FIRST_PERSON if view == View.THIRD_PERSON else View.THIRD_PERSON)
	elif event is InputEventMouseButton and event.pressed:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _physics_process(delta: float) -> void:
	var input := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	if not input_locked and not input.is_zero_approx() and not _shot_offset.is_zero_approx():
		clear_focus()
	_update_camera(delta)
	if input_locked:
		if view == View.THIRD_PERSON:
			_update_locomotion(cutscene_walk_speed, delta, cutscene_walk_speed > 0.0)
			velocity.x = 0.0
			velocity.z = 0.0
		return
	if not is_on_floor():
		velocity += get_gravity() * delta
	# first person walks where the player faces; third person walks relative to the camera
	var yaw := _pivot.global_rotation.y if view == View.THIRD_PERSON else global_rotation.y
	var dir := Vector3(input.x, 0.0, input.y).rotated(Vector3.UP, yaw)
	var move_speed := third_person_speed if view == View.THIRD_PERSON else speed
	var horizontal := Vector2(dir.x, dir.z) * move_speed
	if view == View.THIRD_PERSON:
		horizontal = Vector2(velocity.x, velocity.z).move_toward(horizontal, move_speed * delta / WALK_TRANSITION_TIME)
	velocity.x = horizontal.x
	velocity.z = horizontal.y
	move_and_slide()
	_footsteps(delta)
	if view == View.THIRD_PERSON:
		if dir.length() > 0.1:
			var target_yaw := atan2(-dir.x, -dir.z)  # body's front is -Z
			_body.global_rotation.y = lerp_angle(_body.global_rotation.y, target_yaw, 1.0 - exp(-turn_speed * delta))
		var ground_speed := Vector2(get_real_velocity().x, get_real_velocity().z).length()
		_update_locomotion(ground_speed, delta)
		_interactor.reach_offset = _spring.get_hit_length()  # the camera is this far behind the player


## Guide the view to a speaker or prop. A third-person shot offset places the boom relative to the
## subject, so a moving actor can be followed. Mouse input always lets the player reframe the shot.
func frame_subject(subject: Node3D, height: float, shot_offset := Vector3.ZERO) -> void:
	if _subject != subject or _shot_offset != shot_offset:
		_manual_look = false
	_subject = subject
	_subject_height = height
	_shot_offset = shot_offset


func clear_focus() -> void:
	_subject = null
	_shot_offset = Vector3.ZERO
	_manual_look = false


func is_framing(subject: Node3D) -> bool:
	return _subject == subject and not _manual_look


func _update_camera(delta: float) -> void:
	var blend := 1.0 - exp(-5.0 * delta)
	var third := view == View.THIRD_PERSON
	var tracking := is_instance_valid(_subject)
	var dolly := third and tracking and not _shot_offset.is_zero_approx()
	var aim := Vector3.ZERO
	if tracking:
		aim = _subject.global_position + Vector3.UP * _subject_height
	if dolly or (third and _boom_moved):
		if not _boom_moved:
			_boom_moved = true
			_shoulder_home = _pivot.position
			_arm_length = _spring.spring_length
			_shoulder_side = _spring.position.x
		var centre := to_local(aim) if dolly else _shoulder_home
		_pivot.position = _pivot.position.lerp(centre, blend)
		_spring.spring_length = lerpf(_spring.spring_length, _shot_offset.length() if dolly else _arm_length, blend)
		_spring.position.x = lerpf(_spring.position.x, _shot_side if dolly else _shoulder_side, blend)
		if not dolly and _pivot.position.distance_to(_shoulder_home) < 0.005 and absf(_spring.spring_length - _arm_length) < 0.005:
			_pivot.position = _shoulder_home  # back on his shoulder: the ordinary camera again
			_spring.spring_length = _arm_length
			_spring.position.x = _shoulder_side
			_boom_moved = false
	if tracking and not _manual_look:
		var active_camera := _tp_camera if third else camera
		var direction := aim - active_camera.global_position
		if dolly:
			direction = -_shot_offset
		if direction.length_squared() > 0.0001:
			var yaw := atan2(-direction.x, -direction.z)
			var pitch := atan2(direction.y, Vector2(direction.x, direction.z).length())
			var swivel := _pivot if third else self
			swivel.global_rotation.y = lerp_angle(swivel.global_rotation.y, yaw, blend)
			var tilt: Node3D = _pivot if third else camera
			# third person orbits the shoulder, so it stays within the mouse's range (_unhandled_input)
			tilt.rotation.x = lerpf(tilt.rotation.x, clampf(pitch, -1.2, 0.6 if third else 1.25), blend)


func _update_locomotion(ground_speed: float, delta: float, full_stride := false) -> void:
	var target := 1.0 if full_stride else clampf(ground_speed / maxf(third_person_speed, 0.01), 0.0, 1.0)
	var transition_time := 0.15 if target > _walk_blend else 0.22
	_walk_blend = move_toward(_walk_blend, target, delta / transition_time)
	_anim.set("parameters/locomotion/blend_position", _walk_blend)
	# Let the trailing step finish during the blend back to idle.
	_anim.set("parameters/locomotion/walk/pace/scale", maxf(ground_speed / walk_clip_speed, 0.45))


func _footsteps(delta: float) -> void:
	var v := get_real_velocity()
	var ground_speed := Vector2(v.x, v.z).length()
	if not is_on_floor() or ground_speed < 0.1:
		_walked = stride * 0.7  # the first step lands soon after starting to walk
		return
	_walked += ground_speed * delta
	if _walked < stride:
		return
	_walked = 0.0
	var s := _floor_sound()
	if _steps.stream != s:
		_steps.stream = s
	_steps.play()


## The sound of the floor underfoot (StepSurface has the rule, shared with people walked by cutscenes).
func _floor_sound() -> AudioStream:
	return StepSurface.sound_at(self, global_position, [get_rid()])
