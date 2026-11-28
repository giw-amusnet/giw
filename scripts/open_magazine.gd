extends "res://scripts/carried.gd"
## The gardening magazine held open at the cosmos spread (Magazine.build_spread, drawn once into a SubViewport): two
## pages in a shallow V, the photo on the left. Carried like any prop (carried.gd); its origin is the spine. LeftEdge and
## RightEdge (edge()) are where hands hold it.

const PAGE := Vector2(0.21, 0.27)

@export var page := Magazine.COSMOS
var _hinges: Array[Node3D] = []
var fold_degrees := 12.0:
	set(value):
		fold_degrees = value
		for i in _hinges.size():
			_hinges[i].rotation.y = deg_to_rad(value if i == 0 else -value)


func _ready() -> void:
	super()
	var view := SubViewport.new()
	view.size = Vector2i(Magazine.SPREAD_SIZE)
	view.transparent_bg = false
	view.render_target_update_mode = SubViewport.UPDATE_ONCE
	view.add_child(Magazine.build_spread(page))
	add_child(view)
	var holder := Node3D.new()  # turned round: the pages face back along the carrier (towards whoever holds it)
	holder.rotation.y = PI
	add_child(holder)
	for side in [-1.0, 1.0]:
		var m := MeshInstance3D.new()
		var q := QuadMesh.new()
		q.size = PAGE
		m.mesh = q
		var mat := StandardMaterial3D.new()
		mat.albedo_texture = view.get_texture()
		mat.uv1_scale = Vector3(0.5, 1, 1)
		mat.uv1_offset = Vector3(0.0 if side < 0 else 0.5, 0, 0)
		mat.roughness = 0.8
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		m.material_override = mat
		var hinge := Node3D.new()
		hinge.rotation.y = side * deg_to_rad(-fold_degrees)
		_hinges.append(hinge)
		holder.add_child(hinge)
		m.position = Vector3(side * PAGE.x / 2.0, 0, 0)
		hinge.add_child(m)
		var hold := Marker3D.new()
		hold.name = "LeftEdge" if side < 0 else "RightEdge"
		hold.position = Vector3(side * PAGE.x * 0.94, -0.03, 0.01)
		hinge.add_child(hold)


## Where a hand holds it: "Left" or "Right".
func edge(side: String) -> Node3D:
	return find_child(side + "Edge", true, false)
