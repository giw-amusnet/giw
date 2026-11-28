extends CharacterBody3D
## First-person walker. Esc frees the mouse, click captures it again.
## E uses whatever the camera looks at: any node with interact() (and optionally prompt()) above the hit collider.

@export var speed := 2.0  # slow on purpose: this is a walk through memories, not a shooter
@export var mouse_sensitivity := 0.002

@onready var camera: Camera3D = $Camera3D
@onready var _ray: RayCast3D = $Camera3D/InteractRay
@onready var _prompt: Label = $HUD/Prompt


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_ray.add_exception(self)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rotate_y(-event.relative.x * mouse_sensitivity)
		camera.rotate_x(-event.relative.y * mouse_sensitivity)
		camera.rotation.x = clampf(camera.rotation.x, -1.4, 1.4)
	elif event.is_action_pressed("interact"):
		var target := _interactable()
		if target:
			target.interact()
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
	var dir := transform.basis * Vector3(input.x, 0.0, input.y)
	velocity.x = dir.x * speed
	velocity.z = dir.z * speed
	move_and_slide()


func _interactable() -> Node:
	var n: Node = _ray.get_collider() if _ray.is_colliding() else null
	while n and not n.has_method("interact"):
		n = n.get_parent()
	return n
