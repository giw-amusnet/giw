extends Node3D
## Hinged door (scenes/props/front_door.tscn, room_door.tscn). Used through its own Interactable
## (LeafBody/Interactable, which swings with the leaf), or through another one set in `use_interactable`.

## 0 = shut, 1 = fully open. Leave some doors ajar for atmosphere.
@export_range(0.0, 1.0) var start_open := 0.0
@export var open_degrees := 100.0
## 1 or -1: which side of the wall the door swings to.
@export var swing := 1.0
@export var locked := false
## Stain/darken this door's wood (white = as downloaded).
@export var tint := Color.WHITE
## The paint's grime texture only belongs to the present: in the past it is dropped, so the paint looks fresh.
@export var paint_ages := false
## Reveal the imported worn timber and hardware on the neglected entrance.
@export var weathered_wood := false
@export var swing_time := 0.9
## The node that swings; its origin must sit on the hinge line.
@export var leaf: Node3D
## Hinge axis in the leaf's own space (the vertical axis of that node).
@export var hinge_axis := Vector3.UP
## Use this Interactable instead of the door's own (the front door uses the intro's "intro_door" one).
@export var use_interactable: Interactable

@onready var _body: Node3D = $LeafBody  # collision + Interactable; laid out in the leaf's own space
@onready var _own_interactable: Interactable = $LeafBody/Interactable
@onready var _rest := leaf.basis
@onready var _creak: AudioStreamPlayer3D = get_node_or_null(^"Hinge/Creak")  # optional: plays as it swings
@onready var _shut: AudioStreamPlayer3D = get_node_or_null(^"Shut")  # optional: plays when it closes
var _open := 0.0
var _tween: Tween


func _ready() -> void:
	set_open(start_open)
	if weathered_wood and Era.is_now():
		(leaf as MeshInstance3D).material_override = null
		(leaf.get_parent() as MeshInstance3D).material_override = null
	if use_interactable:
		_own_interactable.enabled = false
		use_interactable.interacted.connect(interact)
	else:
		_own_interactable.interacted.connect(interact)
	var fresh := paint_ages and not Era.is_now()
	if tint != Color.WHITE or fresh:  # tints every MeshInstance3D (fittings are CSG, so they keep their colour)
		for m: MeshInstance3D in find_children("*", "MeshInstance3D", true, false):
			var src := m.material_override if m.material_override else m.mesh.surface_get_material(0)
			if src:
				var mat := src.duplicate() as BaseMaterial3D
				mat.albedo_color = mat.albedo_color * tint
				if fresh:
					mat.albedo_texture = null
				m.material_override = mat
	if fresh:  # the frame is CSG; copies, because the material is shared with the present-day doors
		for c: CSGPrimitive3D in find_children("*", "CSGPrimitive3D", true, false):
			var paint := c.material as BaseMaterial3D
			if paint and paint.albedo_texture:
				paint = paint.duplicate()
				paint.albedo_texture = null
				c.material = paint


func interact() -> void:
	if _tween and _tween.is_running():
		return
	_tween = create_tween()
	if locked:
		var from := _open
		for to in [0.012, -0.006, 0.008, 0.0]:  # rattles against the lock
			_tween.tween_method(set_open, from, to, 0.05)
			from = to
		return
	var target := 0.0 if _open > 0.5 else 1.0
	_tween.tween_method(set_open, _open, target, swing_time).set_trans(Tween.TRANS_SINE)
	if _creak:
		_creak.play()
	if _shut and target == 0.0:
		_tween.tween_callback(_shut.play)


## 0 = shut, 1 = fully open, without the swing (cutscenes use it to stage doors).
func set_open(v: float) -> void:
	_open = v
	leaf.basis = _rest * Basis(hinge_axis, deg_to_rad(open_degrees) * v * swing)
	_body.global_transform = leaf.global_transform
