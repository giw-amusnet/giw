extends CharacterBody3D
## The player. First person in the present; third person in the past (call set_view_mode).
## Esc opens the pause menu (the "Pause" autoload, pause_menu.gd); a click captures the mouse again if it got
## loose. V toggles the view in debug builds.
## Interaction (E) is done by the Interactor under the active camera; in third person it moves to the third-person camera.

enum View { FIRST_PERSON, THIRD_PERSON }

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

## m/s the "Walk" clip covers at normal speed on this body (measured from planted-foot travel): 1.4 for an adult;
## a child's shorter legs cover less, so the clip is sped up more to keep the feet from sliding.
@export var walk_clip_speed := 1.4

## Metres walked between footstep sounds.
@export var stride := 0.8

## On during cutscenes: no walking or looking.
var input_locked := false
## 0..1 idle-to-walk blend while input_locked, for cutscenes that move the player themselves.
var cutscene_walk := 0.0

@onready var camera: Camera3D = $Camera3D
@onready var _tp_camera: Camera3D = $CameraPivot/SpringArm3D/ThirdPersonCamera
@onready var _pivot: Node3D = $CameraPivot
@onready var _body: Node3D = $Body  # the character model (Body/Heir) and its animation nodes live here
@onready var _anim: AnimationTree = $Body/AnimationTree
@onready var _interactor: Interactor = $Camera3D/Interactor  # intro.gd and the HUD hold on to this node
@onready var _spring: SpringArm3D = $CameraPivot/SpringArm3D
@onready var _steps: AudioStreamPlayer = $Footsteps
var _walked := 0.0  # metres since the last footstep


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
		# first person sees from this body's eyes: a child's are much lower than the heir's
		if adult_head > 0.0:
			camera.position.y *= _head_height(model) / adult_head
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
	if input_locked:
		return
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var r: Vector2 = event.relative * mouse_sensitivity
		if view == View.THIRD_PERSON:
			_pivot.rotation.y -= r.x
			_pivot.rotation.x = clampf(_pivot.rotation.x - r.y, -1.2, 0.6)
		else:
			rotate_y(-r.x)
			camera.rotation.x = clampf(camera.rotation.x - r.y, -1.4, 1.4)
	elif event.is_action_pressed("interact") and view == View.THIRD_PERSON and _interactor.target:
		_anim.set("parameters/interact/request", AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE)  # the Interactor does the using
	elif event.is_action_pressed("toggle_view") and OS.is_debug_build():
		set_view_mode(View.FIRST_PERSON if view == View.THIRD_PERSON else View.THIRD_PERSON)
	elif event is InputEventMouseButton and event.pressed:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _physics_process(delta: float) -> void:
	if input_locked:
		if view == View.THIRD_PERSON:
			_anim.set("parameters/locomotion/blend_position", cutscene_walk)  # 0: stand still
		return
	if not is_on_floor():
		velocity += get_gravity() * delta
	var input := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	# first person walks where the player faces; third person walks relative to the camera
	var yaw := _pivot.global_rotation.y if view == View.THIRD_PERSON else global_rotation.y
	var dir := Vector3(input.x, 0.0, input.y).rotated(Vector3.UP, yaw)
	var move_speed := third_person_speed if view == View.THIRD_PERSON else speed
	velocity.x = dir.x * move_speed
	velocity.z = dir.z * move_speed
	move_and_slide()
	_footsteps(delta)
	if view == View.THIRD_PERSON:
		if dir.length() > 0.1:
			var target_yaw := atan2(-dir.x, -dir.z)  # body's front is -Z
			_body.global_rotation.y = lerp_angle(_body.global_rotation.y, target_yaw, 1.0 - exp(-turn_speed * delta))
		# idle <-> walk by actual ground speed; walk clip sped up to match so feet don't slide
		var ground_speed := Vector2(get_real_velocity().x, get_real_velocity().z).length()
		var blend := clampf(ground_speed / third_person_speed, 0.0, 1.0)
		_anim.set("parameters/locomotion/blend_position", blend)
		_anim.set("parameters/walk_speed/scale", lerpf(1.0, third_person_speed / walk_clip_speed, blend))
		_interactor.reach_offset = _spring.get_hit_length()  # the camera is this far behind the player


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
