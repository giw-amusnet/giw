extends Node
## Renders the photographs used in the house from the character models (who plays whom: scripts/cast.gd), against a
## mottled studio backdrop. Everything goes to assets/textures/family_portrait/:
## - family_portrait.jpg: the family portrait (scenes/props/family_portrait.tscn) in colour, early 2001: Grandpa and
##   Grandma, Dad and Mom, and Danny at eight in front, his right hand blurred: he moved just before the shutter.
##   The portrait shader shows it black and white, section by section.
## - family_portrait_mask.png: who is where in it, blurred: red Grandma, green Grandpa, blue Mom and Dad, white Danny.
## - parents_photo.jpg: Mom and Dad, years later (the photo on the living-room nightstand).
## - maggie_photo.jpg: Grandma's sister Maggie in the summer hat she hated (on Grandma's garden table in 2001).
## It also prints where Grandma's face and Danny's hand are in the portrait (FamilyPortrait.FACE_UV, HAND_UV).
## Run it windowed (it needs a GPU), it saves and quits:
##   godot --path . res://scenes/debug/portrait_studio.tscn
## Pass `-- preview` to write the images to user:// instead.

const SIZE := Vector2i(1600, 1200)
const OUT := "res://assets/textures/family_portrait/"
## name: [scene, position, mask colour (see shaders/portrait.gdshader), where in the Idle clip they stand]
const FAMILY := {
	"Arthur": [Cast.ARTHUR, Vector3(-0.76, 0, -0.3), Color(0, 1, 0), 2.10],
	"Eleanor": [Cast.ELEANOR, Vector3(-0.28, 0, -0.14), Color(1, 0, 0), 0.6],
	"Claire": [Cast.CLAIRE, Vector3(0.28, 0, -0.14), Color(0, 0, 1), 3.3],
	"Thomas": [Cast.THOMAS, Vector3(0.76, 0, -0.3), Color(0, 0, 1), 1.35],
	"Danny": [Cast.DANNY, Vector3(0.0, 0, 0.14), Color(1, 1, 1), 0.2],
}
## Frames averaged for Danny's moving hand.
const BLUR_FRAMES := 16

var _view := SubViewport.new()
var _env := Environment.new()
var _world := Node3D.new()
var _cam := Camera3D.new()
var _people := {}
var _lights: Array[Light3D] = []
var _dir := OUT


func _ready() -> void:
	_view.msaa_3d = Viewport.MSAA_4X
	_view.own_world_3d = true
	_view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(_view)
	_view.add_child(_world)
	_studio()
	_dir = "user://" if "preview" in OS.get_cmdline_user_args() else OUT
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(_dir))
	await _parents()
	await _maggie()
	await _family()
	print("saved to ", ProjectSettings.globalize_path(_dir))
	get_tree().quit()


func _studio() -> void:
	var we := WorldEnvironment.new()
	_env.background_mode = Environment.BG_COLOR
	_env.background_color = Color(0.1, 0.1, 0.1)
	_env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	_env.ambient_light_color = Color(0.55, 0.55, 0.55)
	_env.ambient_light_energy = 0.55
	_env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	_env.tonemap_exposure = 1.1
	_env.ssao_enabled = true
	we.environment = _env
	_world.add_child(we)

	# the photographer's backdrop: mottled grey cloth, lighter behind the heads
	var cloth := NoiseTexture2D.new()
	cloth.width = 1024
	cloth.height = 1024
	cloth.noise = FastNoiseLite.new()
	cloth.noise.frequency = 0.004
	cloth.noise.fractal_octaves = 5
	cloth.color_ramp = Gradient.new()
	cloth.color_ramp.set_color(0, Color(0.42, 0.42, 0.42))
	cloth.color_ramp.set_color(1, Color(0.78, 0.78, 0.78))
	var back := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(7, 5)
	plane.orientation = PlaneMesh.FACE_Z
	back.mesh = plane
	var bm := StandardMaterial3D.new()
	bm.albedo_texture = cloth
	bm.albedo_color = Color(0.62, 0.6, 0.57)
	bm.roughness = 1.0
	back.material_override = bm
	back.position = Vector3(0, 2.0, -1.6)
	_world.add_child(back)
	var floor := MeshInstance3D.new()
	var fp := PlaneMesh.new()
	fp.size = Vector2(7, 5)
	floor.mesh = fp
	var fm := StandardMaterial3D.new()
	fm.albedo_color = Color(0.3, 0.28, 0.26)
	fm.roughness = 1.0
	floor.material_override = fm
	floor.position = Vector3(0, 0, 0.6)
	_world.add_child(floor)

	var key := DirectionalLight3D.new()
	key.light_energy = 1.6
	key.shadow_enabled = true
	key.light_angular_distance = 6.0
	_world.add_child(key)
	key.look_at_from_position(Vector3(-2.5, 3.2, 3.5), Vector3(0, 1.2, 0))
	var fill := OmniLight3D.new()
	fill.light_energy = 0.9
	fill.omni_range = 8.0
	fill.position = Vector3(2.6, 1.8, 3.0)
	_world.add_child(fill)
	var rim := SpotLight3D.new()
	rim.light_energy = 3.0
	rim.spot_range = 8.0
	rim.spot_angle = 40.0
	_world.add_child(rim)
	rim.look_at_from_position(Vector3(0.4, 3.6, -2.2), Vector3(0, 1.4, -0.2))
	_lights = [key, fill, rim]
	_world.add_child(_cam)
	_cam.make_current()


## Mom and Dad side by side, waist up, a few years before the accident.
func _parents() -> void:
	_view.size = Vector2i(900, 700)
	_spawn("Claire", Cast.CLAIRE, Vector3(-0.2, 0, 0.02), 1.2)
	_spawn("Thomas", Cast.THOMAS, Vector3(0.22, 0, -0.06), 2.4)
	_cam.fov = 30.0
	_cam.look_at_from_position(Vector3(0, 1.5, 2.7), Vector3(0, 1.38, 0))
	await _settle()
	_view.get_texture().get_image().save_jpg(_dir + "parents_photo.jpg", 0.9)
	_clear()


## Maggie in her summer hat.
func _maggie() -> void:
	_view.size = Vector2i(600, 800)
	var maggie := _spawn("Maggie", Cast.MAGGIE, Vector3.ZERO, 0.9)
	_hat(maggie)
	_cam.fov = 26.0
	_cam.look_at_from_position(Vector3(0.15, 1.5, 2.4), Vector3(0, 1.47, 0))
	await _settle()
	_view.get_texture().get_image().save_jpg(_dir + "maggie_photo.jpg", 0.9)
	_clear()


func _family() -> void:
	_view.size = SIZE
	for who: String in FAMILY:
		var p: Array = FAMILY[who]
		_spawn(who, p[0], p[1], p[3])
	# a hand on Danny's shoulders, from his grandmother and his mother
	var boy: Skeleton3D = (_people["Danny"] as Node).find_child("GeneralSkeleton", true, false)
	await get_tree().process_frame
	_hand_on(_people["Eleanor"], "Left", boy, "RightShoulder")  # facing the camera, her left is towards him
	_hand_on(_people["Claire"], "Right", boy, "LeftShoulder")
	_cam.fov = 21.0
	_cam.look_at_from_position(Vector3(0, 1.25, 5.2), Vector3(0, 1.0, 0))

	# Danny's right hand comes up just as the shutter opens: the photo is the average of the frames along the way
	var target := Marker3D.new()
	var elbow := Marker3D.new()
	_world.add_child(target)
	_world.add_child(elbow)
	var hand_rest := _bone_at(boy, "RightHand")
	elbow.global_position = _bone_at(boy, "RightLowerArm") + Vector3(-0.35, -0.1, -0.25)
	target.global_position = hand_rest
	var ik := _ik(_people["Danny"], "Right", target, elbow)
	var from := hand_rest + Vector3(0.0, 0.04, 0.04)
	var to := hand_rest + Vector3(0.02, 0.13, 0.09)
	var frames: Array[Image] = []
	var hand_at := Vector2.ZERO
	var box := Rect2()
	var box_set := false
	for i in BLUR_FRAMES:
		var k := float(i) / (BLUR_FRAMES - 1)
		target.global_position = from.lerp(to, k * k)  # speeding up
		await _settle(4 if i > 0 else 30)
		frames.append(_view.get_texture().get_image())
		for b in ["RightHand", "RightLowerArm"]:
			var p := _cam.unproject_position(_bone_at(boy, b))
			box = box.expand(p) if box_set else Rect2(p, Vector2.ZERO)
			box_set = true
		if i == BLUR_FRAMES / 2:
			hand_at = _cam.unproject_position(_bone_at(boy, "RightHand"))
	box = box.grow(70).intersection(Rect2(Vector2.ZERO, Vector2(SIZE)))
	var photo: Image = frames[0].duplicate()
	for y in range(int(box.position.y), int(box.end.y)):
		for x in range(int(box.position.x), int(box.end.x)):
			var sum := Color(0, 0, 0, 0)
			for f in frames:
				sum += f.get_pixel(x, y)
			photo.set_pixel(x, y, sum / frames.size())
	photo.save_jpg(_dir + "family_portrait.jpg", 0.92)
	var head: Skeleton3D = (_people["Eleanor"] as Node).find_child("GeneralSkeleton", true, false)
	var face := _cam.unproject_position(_bone_at(head, "Head") + Vector3(0, 0.09, 0.06))
	print("FACE_UV := Vector2(%.3f, %.3f)" % [face.x / SIZE.x, face.y / SIZE.y])
	print("HAND_UV := Vector2(%.3f, %.3f)" % [hand_at.x / SIZE.x, hand_at.y / SIZE.y])
	ik.influence = 0.35
	_mask_mode()
	await _settle(6)
	var mask := _view.get_texture().get_image()
	# soft edges, and a little wider than the person: the colour comes back as a glow around them
	mask.resize(SIZE.x / 32, SIZE.y / 32, Image.INTERPOLATE_BILINEAR)
	mask.resize(SIZE.x / 8, SIZE.y / 8, Image.INTERPOLATE_CUBIC)
	mask.save_png(_dir + "family_portrait_mask.png")


func _spawn(who: String, path: String, at: Vector3, idle_at: float) -> Node3D:
	var person := (load(path) as PackedScene).instantiate() as Node3D
	person.name = who
	_world.add_child(person)
	person.position = at
	person.rotation.y = PI  # character scenes face -Z; the camera looks at them from +Z
	person.find_child("GeneralSkeleton", true, false).add_child(PostureFix.new())
	Cast.dress(person)
	if who == "Eleanor":
		Cast.younger(person)
	var anim: AnimationPlayer = person.get_node("AnimationPlayer")
	anim.play(&"Idle")
	anim.seek(idle_at, true)
	anim.pause()
	_people[who] = person
	return person


func _clear() -> void:
	for who: String in _people:
		(_people[who] as Node).queue_free()
	_people.clear()
	for n in _world.get_children():
		if n is Marker3D:
			n.queue_free()


func _settle(frames := 30) -> void:
	for i in frames:
		await get_tree().process_frame


## A wide-brimmed straw hat on someone's head.
func _hat(who: Node3D) -> void:
	var sk: Skeleton3D = who.find_child("GeneralSkeleton", true, false)
	var at := BoneAttachment3D.new()
	at.bone_name = "Head"
	sk.add_child(at)
	var straw := StandardMaterial3D.new()
	straw.albedo_color = Color(0.86, 0.76, 0.52)
	straw.roughness = 0.95
	var band := StandardMaterial3D.new()
	band.albedo_color = Color(0.5, 0.18, 0.2)
	for part in [[0.095, 0.103, 0.075, 0.18, straw], [0.175, 0.175, 0.01, 0.146, straw], [0.106, 0.106, 0.022, 0.158, band]]:
		var m := MeshInstance3D.new()
		var c := CylinderMesh.new()
		c.top_radius = part[0]
		c.bottom_radius = part[1]
		c.height = part[2]
		c.radial_segments = 32
		m.mesh = c
		m.material_override = part[4]
		m.position = Vector3(0, part[3], -0.03)
		m.rotation.x = deg_to_rad(-10.0)
		at.add_child(m)


## A hand resting on a bone of someone else (two-bone IK, the elbow out to the side).
func _hand_on(who: Node3D, side: String, other: Skeleton3D, bone: String) -> void:
	var target := Marker3D.new()
	var elbow := Marker3D.new()
	_world.add_child(target)
	_world.add_child(elbow)
	target.global_position = _bone_at(other, bone) + Vector3(0, 0.05, 0)
	var out := 1.0 if side == "Left" else -1.0  # facing +Z, a person's left is +X
	elbow.global_position = who.global_position + Vector3(out * 0.45, 1.05, -0.35)  # out to the side and back
	_ik(who, side, target, elbow)


func _ik(who: Node3D, side: String, target: Node3D, elbow: Node3D) -> TwoBoneIK3D:
	var ik := TwoBoneIK3D.new()
	who.find_child("GeneralSkeleton", true, false).add_child(ik)
	ik.setting_count = 1
	ik.set_root_bone_name(0, side + "UpperArm")
	ik.set_middle_bone_name(0, side + "LowerArm")
	ik.set_end_bone_name(0, side + "Hand")
	ik.set_target_node(0, ik.get_path_to(target))
	ik.set_pole_node(0, ik.get_path_to(elbow))
	return ik


func _bone_at(sk: Skeleton3D, bone: String) -> Vector3:
	return sk.global_transform * sk.get_bone_global_pose(sk.find_bone(bone)).origin


## Everyone in a flat colour on black, nothing else: who is where.
func _mask_mode() -> void:
	_env.background_color = Color.BLACK
	_env.ambient_light_energy = 0.0
	_env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	_env.tonemap_exposure = 1.0
	_env.ssao_enabled = false
	for l in _lights:
		l.visible = false
	for n in _view.find_children("*", "MeshInstance3D", true, false):
		var m := n as MeshInstance3D
		var owner_person := _person_of(m)
		if owner_person == "":
			m.visible = false
			continue
		var flat := StandardMaterial3D.new()
		flat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		flat.albedo_color = FAMILY[owner_person][2]
		m.material_override = flat


func _person_of(n: Node) -> String:
	while n:
		if n.name in FAMILY and n.get_parent() == _world:
			return n.name
		n = n.get_parent()
	return ""
