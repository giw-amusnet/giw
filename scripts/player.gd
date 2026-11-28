extends CharacterBody3D
## The player. First person in the house; third person inside memories (call set_view_mode).
## Esc frees the mouse, click captures it again. V toggles the view in debug builds.
## E uses whatever the active camera looks at: any node with interact() (and optionally prompt()) above the hit collider.

enum View { FIRST_PERSON, THIRD_PERSON }

@export var speed := 2.0  # slow on purpose: this is a walk through memories, not a shooter
@export var mouse_sensitivity := 0.002
@export var view := View.FIRST_PERSON:
	set = set_view_mode
## How quickly the body turns towards the walking direction in third person.
@export var turn_speed := 10.0
## Walking speed inside memories (third person). Slower than first person so the walk animation looks natural.
@export var third_person_speed := 1.2

const WALK_ANIM_SPEED := 0.97  # m/s the UAL "Walk" clip travels at normal speed (measured from its root-motion version)

@onready var camera: Camera3D = $Camera3D
@onready var _tp_camera: Camera3D = $CameraPivot/SpringArm3D/ThirdPersonCamera
@onready var _pivot: Node3D = $CameraPivot
@onready var _body: Node3D = $Body  # the character model (Body/Heir) and its animation nodes live here
@onready var _anim: AnimationTree = $Body/AnimationTree
@onready var _prompt: Label = $HUD/Prompt
@onready var _rays: Array[RayCast3D] = [$Camera3D/InteractRay, $CameraPivot/SpringArm3D/ThirdPersonCamera/InteractRay]


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	for r in _rays:
		r.add_exception(self)
	($CameraPivot/SpringArm3D as SpringArm3D).add_excluded_object(get_rid())
	set_view_mode(view)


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


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var r: Vector2 = event.relative * mouse_sensitivity
		if view == View.THIRD_PERSON:
			_pivot.rotation.y -= r.x
			_pivot.rotation.x = clampf(_pivot.rotation.x - r.y, -1.2, 0.6)
		else:
			rotate_y(-r.x)
			camera.rotation.x = clampf(camera.rotation.x - r.y, -1.4, 1.4)
	elif event.is_action_pressed("interact"):
		var target := _interactable()
		if target:
			target.interact()
			if view == View.THIRD_PERSON:
				_anim.set("parameters/interact/request", AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE)
	elif event.is_action_pressed("toggle_view") and OS.is_debug_build():
		set_view_mode(View.FIRST_PERSON if view == View.THIRD_PERSON else View.THIRD_PERSON)
	elif event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif event is InputEventMouseButton and event.pressed:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _process(_delta: float) -> void:
	var target := _interactable()
	_prompt.text = "[E] " + target.prompt() if target and target.has_method("prompt") else ""


func _physics_process(delta: float) -> void:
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
	if view == View.THIRD_PERSON:
		if dir.length() > 0.1:
			var target_yaw := atan2(-dir.x, -dir.z)  # body's front is -Z
			_body.global_rotation.y = lerp_angle(_body.global_rotation.y, target_yaw, 1.0 - exp(-turn_speed * delta))
		# idle <-> walk by actual ground speed; walk clip sped up to match so feet don't slide
		var ground_speed := Vector2(get_real_velocity().x, get_real_velocity().z).length()
		var blend := clampf(ground_speed / third_person_speed, 0.0, 1.0)
		_anim.set("parameters/locomotion/blend_position", blend)
		_anim.set("parameters/walk_speed/scale", lerpf(1.0, third_person_speed / WALK_ANIM_SPEED, blend))


func _interactable() -> Node:
	var ray := _rays[view]
	var n: Node = ray.get_collider() if ray.is_colliding() else null
	while n and not n.has_method("interact"):
		n = n.get_parent()
	return n
