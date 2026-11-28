class_name Interactor
extends RayCast3D
## Put under the player's camera. Finds the Interactable at the centre of the screen and
## passes "interact" presses and holds to it. Walls and window frames block it, glass doesn't.

signal target_changed(target: Interactable)

## Longest reach; each Interactable can be stricter with its own max_distance.
@export var reach := 3.0

var target: Interactable
## Distance between this ray's origin and the player, when the ray sits on a camera behind them (third person).
## Reach and each Interactable's max_distance are measured from the player, not from the camera.
var reach_offset := 0.0:
	set(value):
		reach_offset = value
		target_position = Vector3(0, 0, -(reach + reach_offset))
## While locked (during a cutscene) nothing is targeted.
var locked := false:
	set(value):
		locked = value
		if locked:
			_set_target(null)


func _ready() -> void:
	target_position = Vector3(0, 0, -reach)
	collision_mask = 1 | 2  # world blocks, interactables are found
	collide_with_areas = true
	collide_with_bodies = true
	var body := _find_body(self)
	if body:
		add_exception(body)


func _physics_process(_delta: float) -> void:
	if locked:
		return
	_set_target(_look_target())
	if target and target.mode == Interactable.Mode.HOLD:
		target.holding = Input.is_action_pressed("interact")


func _unhandled_input(event: InputEvent) -> void:
	if not locked and target and event.is_action_pressed("interact") and target.mode == Interactable.Mode.PRESS:
		target.press()


func _look_target() -> Interactable:
	var hit := get_collider()
	if hit is Interactable and hit.enabled:
		if global_position.distance_to(get_collision_point()) - reach_offset <= hit.max_distance:
			return hit
	return null


func _set_target(t: Interactable) -> void:
	if t == target:
		return
	if is_instance_valid(target):
		target.holding = false
	target = t
	target_changed.emit(target)


func _find_body(n: Node) -> CollisionObject3D:
	while n:
		if n is CollisionObject3D:
			return n
		n = n.get_parent()
	return null
