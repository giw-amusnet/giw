extends SceneTree
## Generates res://scenes/house.tscn from code.
## Run: Godot --headless --path . --script tools/build_house.gd
## shortcut: re-running overwrites hand edits to house.tscn; delete this once the house is edited in the editor.
##
## Layout (one floor, metres, -z = north, front door on the south side):
##   x -7..-1.5 | -1.5..1.5 | 1.5..7
##   Study      | Hallway   | Bedroom   (z -6..0)
##   Living     | Hallway   | Kitchen   (z  0..6)

const H := 2.8  # ceiling height
const FLICKER := preload("res://scripts/flicker_light.gd")
const WARM := Color(1.0, 0.62, 0.32)

var house: Node3D
var M := {}  # materials by name
var rng := RandomNumberGenerator.new()


func _init() -> void:
	rng.seed = 1987
	house = (load("res://scenes/house.tscn") as PackedScene).instantiate()
	for c in house.get_children():
		house.remove_child(c)
		c.free()
	house.name = "House"
	_materials()
	_environment()
	_structure()
	_hallway()
	_living_room()
	_study()
	_kitchen()
	_bedroom()
	_exterior()
	_own(house)
	var packed := PackedScene.new()
	var err := packed.pack(house)
	if err == OK:
		err = ResourceSaver.save(packed, "res://scenes/house.tscn")
	print("house.tscn saved: ", error_string(err))
	house.free()
	quit(err)


func _own(n: Node) -> void:
	for c in n.get_children():
		if c.owner == null:  # nodes inside instanced models already belong to their own scene
			c.owner = house
		_own(c)


# ---------- helpers ----------

func _mat(color: Color, rough := 0.9, noise_freq := 0.0, uv_scale := Vector3.ONE) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = rough
	if noise_freq > 0.0:
		# blotchy grime instead of real textures
		var n := FastNoiseLite.new()
		n.frequency = noise_freq
		n.fractal_octaves = 4
		var g := Gradient.new()
		g.set_color(0, Color(0.78, 0.78, 0.78))
		g.set_color(1, Color.WHITE)
		var t := NoiseTexture2D.new()
		t.noise = n
		t.seamless = true
		t.color_ramp = g
		m.albedo_texture = t
		m.uv1_triplanar = true
		m.uv1_scale = uv_scale
	return m


## PBR material from res://assets/textures/<tex>/<tex>_{diff,nor,rough}.jpg, projected triplanar so CSG UVs don't matter.
func _tex(tex: String, tile_m := 1.0, tint := Color.WHITE) -> StandardMaterial3D:
	var dir := "res://assets/textures/%s/%s_" % [tex, tex]
	var m := StandardMaterial3D.new()
	m.albedo_color = tint
	m.albedo_texture = load(dir + "diff.jpg")
	m.normal_enabled = true
	m.normal_texture = load(dir + "nor.jpg")
	m.roughness_texture = load(dir + "rough.jpg")
	m.uv1_triplanar = true
	m.uv1_scale = Vector3.ONE / tile_m
	return m


func _glow(color: Color, energy: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.emission_enabled = true
	m.emission = color
	m.emission_energy_multiplier = energy
	return m


func _node(parent: Node, name: String, pos := Vector3.ZERO) -> Node3D:
	var n := Node3D.new()
	n.name = name
	n.position = pos
	parent.add_child(n, true)
	return n


func _group(parent: Node, name: String, pos := Vector3.ZERO, rot_y := 0.0, collide := true) -> CSGCombiner3D:
	var c := CSGCombiner3D.new()
	c.name = name
	c.position = pos
	c.rotation_degrees.y = rot_y
	c.use_collision = collide
	parent.add_child(c, true)
	return c


func _box(parent: Node, pos: Vector3, size: Vector3, mat: Material, subtract := false, rot := Vector3.ZERO) -> CSGBox3D:
	var b := CSGBox3D.new()
	b.position = pos
	b.size = size
	b.material = mat
	b.rotation_degrees = rot
	if subtract:
		b.operation = CSGShape3D.OPERATION_SUBTRACTION
	parent.add_child(b, true)
	return b


func _light(parent: Node, pos: Vector3, color: Color, energy: float, range_m: float, flicker := 0.0) -> OmniLight3D:
	var l := OmniLight3D.new()
	l.position = pos
	l.light_color = color
	l.light_energy = energy
	l.omni_range = range_m
	l.shadow_enabled = true
	l.light_volumetric_fog_energy = 0.6
	if flicker > 0.0:
		l.set_script(FLICKER)
		l.set("strength", flicker)
	parent.add_child(l, true)
	return l


## Instances a downloaded model (res://assets/models/<model>/<model>.gltf). Front faces local +z.
## `collide` adds a box collider fitted to the model's bounds.
func _prop(parent: Node, model: String, pos: Vector3, rot_y := 0.0, collide := true) -> Node3D:
	var inst := (load("res://assets/models/%s/%s.gltf" % [model, model]) as PackedScene).instantiate() as Node3D
	inst.name = model
	inst.position = pos
	inst.rotation_degrees.y = rot_y
	parent.add_child(inst, true)
	if collide:
		var bounds := _bounds(inst, Transform3D())
		var body := StaticBody3D.new()
		body.name = "Collision"
		var shape := CollisionShape3D.new()
		shape.name = "Shape"
		var box := BoxShape3D.new()
		box.size = bounds.size
		shape.shape = box
		shape.position = bounds.get_center()
		body.add_child(shape)
		inst.add_child(body)
	return inst


func _bounds(n: Node, xf: Transform3D) -> AABB:
	var out := AABB()
	var first := true
	if n is MeshInstance3D:
		out = xf * n.mesh.get_aabb()
		first = false
	for c in n.get_children():
		if c is Node3D:
			var a: AABB = _bounds(c, xf * c.transform)
			if a.size != Vector3.ZERO:
				out = a if first else out.merge(a)
				first = false
	return out


func _no_shadows(n: Node) -> void:
	if n is GeometryInstance3D:
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for c in n.get_children():
		_no_shadows(c)


## Oil lamp standing at `pos` (top of the surface it sits on), with its flame light.
func _lamp(room: Node3D, pos: Vector3, energy: float, flicker := 0.15) -> void:
	_no_shadows(_prop(room, "vintage_oil_lamp", pos, 0.0, false))  # light sits inside the glass
	_light(room, pos + Vector3(0, 0.38, 0), WARM, energy, 5.0, flicker)


## Picture whose front faces local +z. Grouped as "memory_pictures" for the photo-travel mechanic later.
func _picture(parent: Node, name: String, pos: Vector3, rot_y: float, size: Vector2, tilt := Vector2.ZERO) -> Node3D:
	var p := _node(parent, name, pos)
	p.rotation_degrees = Vector3(tilt.x, rot_y, tilt.y)
	p.add_to_group("memory_pictures", true)
	var frame := MeshInstance3D.new()
	var fm := BoxMesh.new()
	fm.size = Vector3(size.x + 0.1, size.y + 0.1, 0.04)
	frame.mesh = fm
	frame.material_override = M.frame
	frame.name = "Frame"
	p.add_child(frame, true)
	var photo := MeshInstance3D.new()
	var pm := BoxMesh.new()
	pm.size = Vector3(size.x, size.y, 0.01)
	photo.mesh = pm
	photo.position.z = 0.017
	photo.material_override = _photo_material()
	photo.name = "Photo"
	p.add_child(photo, true)
	return p


## Faded sepia blur that stands in for a real photo.
func _photo_material() -> StandardMaterial3D:
	var n := FastNoiseLite.new()
	n.seed = rng.randi()
	n.frequency = 0.008
	var g := Gradient.new()
	g.set_color(0, Color(0.12, 0.09, 0.07))
	g.set_color(1, Color(0.78, 0.68, 0.52))
	var t := NoiseTexture2D.new()
	t.width = 128
	t.height = 128
	t.noise = n
	t.color_ramp = g
	var m := StandardMaterial3D.new()
	m.albedo_texture = t
	m.roughness = 0.4
	return m


## Wallpaper: thin panels on the inner faces of a room, cut by the doors/windows added later.
func _lining(walls: Node, x0: float, x1: float, z0: float, z1: float, mat: Material) -> void:
	var cx := (x0 + x1) / 2.0
	var cz := (z0 + z1) / 2.0
	_box(walls, Vector3(cx, H / 2, z0 + 0.105), Vector3(x1 - x0 - 0.2, H, 0.01), mat)
	_box(walls, Vector3(cx, H / 2, z1 - 0.105), Vector3(x1 - x0 - 0.2, H, 0.01), mat)
	_box(walls, Vector3(x0 + 0.105, H / 2, cz), Vector3(0.01, H, z1 - z0 - 0.2), mat)
	_box(walls, Vector3(x1 - 0.105, H / 2, cz), Vector3(0.01, H, z1 - z0 - 0.2), mat)


func _window(frames: Node, glass_parent: Node, c: Vector3, along_x: bool) -> void:
	var w := 1.4
	var h := 1.2
	var b := 0.06
	var ax := Vector3.RIGHT if along_x else Vector3.BACK
	var sz := func(across: float, up: float, depth: float) -> Vector3:
		return Vector3(across, up, depth) if along_x else Vector3(depth, up, across)
	_box(frames, c + Vector3(0, h / 2 - b / 2, 0), sz.call(w, b, 0.12), M.dark_wood)
	_box(frames, c - Vector3(0, h / 2 - b / 2, 0), sz.call(w + 0.1, b, 0.3), M.dark_wood)  # sill
	_box(frames, c + ax * (w / 2 - b / 2), sz.call(b, h, 0.12), M.dark_wood)
	_box(frames, c - ax * (w / 2 - b / 2), sz.call(b, h, 0.12), M.dark_wood)
	_box(frames, c, sz.call(0.04, h, 0.12), M.dark_wood)
	_box(frames, c, sz.call(w, 0.04, 0.12), M.dark_wood)
	var glass := MeshInstance3D.new()
	var gm := BoxMesh.new()
	gm.size = sz.call(w, h, 0.01)
	glass.mesh = gm
	glass.material_override = M.glass
	glass.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	glass.position = c
	glass.name = "Glass"
	glass_parent.add_child(glass, true)


# ---------- house ----------

func _materials() -> void:
	M.wall = _tex("decrepit_wallpaper", 2.0, Color(0.7, 0.72, 0.68))
	M.wall_patch = _tex("decrepit_wallpaper", 2.0, Color(0.9, 0.92, 0.88))  # unfaded wall where a picture used to hang
	M.paper_living = _tex("Wallpaper001A", 0.6, Color(0.42, 0.52, 0.45))
	M.paper_bedroom = _tex("Wallpaper002A", 1.0, Color(0.8, 0.68, 0.68))
	M.paper_study = _tex("Wallpaper001B", 1.0, Color(0.75, 0.68, 0.55))
	M.paper_kitchen = _tex("Wallpaper001C", 1.0, Color(0.8, 0.78, 0.7))
	M.ceiling = _tex("ceiling_interior", 2.0, Color(0.6, 0.58, 0.55))
	M.floor = _tex("old_wooden_floor_01", 2.0, Color(0.7, 0.62, 0.55))
	M.tile = _tex("dirty_tiles", 1.5, Color(0.75, 0.75, 0.72))
	M.dark_wood = _mat(Color(0.15, 0.09, 0.06), 0.65, 0.05, Vector3(0.3, 2.0, 0.3))
	M.stone = _tex("brick_wall_10", 1.2, Color(0.7, 0.66, 0.62))
	M.soot = _mat(Color(0.03, 0.03, 0.03), 1.0)
	M.ember = _glow(Color(1.0, 0.3, 0.05), 2.5)
	M.rug = _tex("floral_jacquard", 0.8, Color(0.75, 0.55, 0.55))
	M.sheet = _tex("cotton_jersey", 0.6, Color(0.95, 0.93, 0.88))
	M.paper = _mat(Color(0.80, 0.77, 0.68), 1.0)
	M.metal = _mat(Color(0.55, 0.55, 0.52), 0.45)
	M.metal.metallic = 0.5
	M.brass = _mat(Color(0.45, 0.34, 0.17), 0.45)
	M.brass.metallic = 0.8
	M.frame = _mat(Color(0.30, 0.22, 0.12), 0.5)
	M.frame.metallic = 0.4
	M.bulb = _glow(Color(1.0, 0.8, 0.55), 3.0)
	M.dead_bulb = _mat(Color(0.3, 0.28, 0.25), 0.3)
	M.ground = _mat(Color(0.05, 0.06, 0.05), 1.0, 0.05)
	M.bark = _mat(Color(0.07, 0.06, 0.05), 1.0)
	M.glass = StandardMaterial3D.new()
	M.glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	M.glass.albedo_color = Color(0.55, 0.65, 0.75, 0.12)
	M.glass.roughness = 0.15
	M.books = [
		_mat(Color(0.28, 0.08, 0.07), 0.8), _mat(Color(0.10, 0.17, 0.12), 0.8),
		_mat(Color(0.12, 0.13, 0.22), 0.8), _mat(Color(0.35, 0.28, 0.16), 0.8),
		_mat(Color(0.18, 0.12, 0.09), 0.8),
	]


func _environment() -> void:
	var we := WorldEnvironment.new()
	we.name = "WorldEnvironment"
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.012, 0.016, 0.03)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.3, 0.35, 0.45)
	e.ambient_light_energy = 0.2
	e.tonemap_mode = Environment.TONE_MAPPER_AGX
	e.tonemap_exposure = 4.0
	e.ssao_enabled = true
	e.ssao_intensity = 2.5
	e.glow_enabled = true
	e.glow_intensity = 0.6
	e.volumetric_fog_enabled = true
	e.volumetric_fog_density = 0.02
	e.volumetric_fog_albedo = Color(0.7, 0.72, 0.8)
	e.adjustment_enabled = true
	e.adjustment_saturation = 0.65  # faded, like an old photo
	e.adjustment_contrast = 1.1
	we.environment = e
	house.add_child(we, true)

	var moon := DirectionalLight3D.new()
	moon.name = "Moonlight"
	moon.light_color = Color(0.55, 0.65, 0.95)
	moon.light_energy = 0.9
	moon.shadow_enabled = true
	moon.light_volumetric_fog_energy = 1.0  # visible shafts through the windows
	moon.transform = Transform3D(Basis.looking_at(Vector3(-0.6, -0.5, -0.6).normalized()), Vector3(0, 10, 0))
	house.add_child(moon, true)


const DOORWAYS := [
	[Vector3(-1.5, 1.05, 3), Vector3(0.4, 2.1, 1.0)],   # hall -> living
	[Vector3(-1.5, 1.05, -3), Vector3(0.4, 2.1, 1.0)],  # hall -> study
	[Vector3(1.5, 1.05, 3), Vector3(0.4, 2.1, 1.0)],    # hall -> kitchen
	[Vector3(1.5, 1.05, -3), Vector3(0.4, 2.1, 1.0)],   # hall -> bedroom
	[Vector3(0, 1.05, 6), Vector3(1.1, 2.1, 0.4)],      # front door
]

const WINDOWS := [
	[Vector3(-7, 1.5, 3), false],     # living, west
	[Vector3(-4.25, 1.5, 6), true],   # living, south
	[Vector3(-4.25, 1.5, -6), true],  # study, north
	[Vector3(4.25, 1.5, -6), true],   # bedroom, north
	[Vector3(7, 1.5, -1.3), false],   # bedroom, east
	[Vector3(7, 1.5, 3), false],      # kitchen, east (over the sink)
	[Vector3(4.25, 1.5, 6), true],    # kitchen, south
]


func _structure() -> void:
	var s := _node(house, "Structure")
	var floor := _group(s, "Floor")
	_box(floor, Vector3(0, -0.1, 0), Vector3(14.2, 0.2, 12.2), M.floor)
	_box(floor, Vector3(4.25, 0.002, 3), Vector3(5.4, 0.004, 5.8), M.tile)
	var ceiling := _group(s, "Ceiling")
	_box(ceiling, Vector3(0, H + 0.1, 0), Vector3(14.2, 0.2, 12.2), M.ceiling)

	var walls := _group(s, "Walls")
	_box(walls, Vector3(0, H / 2, -6), Vector3(14.2, H, 0.2), M.wall)
	_box(walls, Vector3(0, H / 2, 6), Vector3(14.2, H, 0.2), M.wall)
	_box(walls, Vector3(-7, H / 2, 0), Vector3(0.2, H, 12), M.wall)
	_box(walls, Vector3(7, H / 2, 0), Vector3(0.2, H, 12), M.wall)
	_box(walls, Vector3(-1.5, H / 2, 0), Vector3(0.2, H, 12), M.wall)
	_box(walls, Vector3(1.5, H / 2, 0), Vector3(0.2, H, 12), M.wall)
	_box(walls, Vector3(-4.25, H / 2, 0), Vector3(5.5, H, 0.2), M.wall)
	_box(walls, Vector3(4.25, H / 2, 0), Vector3(5.5, H, 0.2), M.wall)
	_lining(walls, -7, -1.5, 0, 6, M.paper_living)
	_lining(walls, -7, -1.5, -6, 0, M.paper_study)
	_lining(walls, 1.5, 7, 0, 6, M.paper_kitchen)
	_lining(walls, 1.5, 7, -6, 0, M.paper_bedroom)
	# subtractions must come after every wall piece they cut
	for d in DOORWAYS:
		_box(walls, d[0], d[1], M.dark_wood, true)
	var frames := _group(s, "WindowFrames")
	var glass := _node(s, "WindowGlass")
	for w in WINDOWS:
		var size: Vector3 = Vector3(1.4, 1.2, 0.4) if w[1] else Vector3(0.4, 1.2, 1.4)
		_box(walls, w[0], size, M.dark_wood, true)
		_window(frames, glass, w[0], w[1])


func _hallway() -> void:
	var r := _node(house, "Hallway")
	var f := _group(r, "Furniture")
	_box(f, Vector3(0, 0.005, -0.2), Vector3(0.9, 0.01, 10.6), M.rug)  # runner rug
	# front door, shut
	_box(f, Vector3(0, 1.03, 5.92), Vector3(1.1, 2.06, 0.06), M.dark_wood)
	_box(f, Vector3(0.4, 1.0, 5.86), Vector3(0.06, 0.06, 0.06), M.brass)
	# side table by the door with unopened letters, packed suitcases waiting
	_prop(r, "side_table_tall_01", Vector3(-1.15, 0, 4.7))
	_box(f, Vector3(-1.15, 0.77, 4.7), Vector3(0.22, 0.02, 0.3), M.paper)
	_prop(r, "vintage_suitcase", Vector3(1.26, 0, 4.4), -90)
	# grandfather clock at the end of the hall
	_prop(r, "vintage_grandfather_clock_01", Vector3(0, 0, -5.68))
	# pendant lamps: one dying, one barely alive
	_box(f, Vector3(0, 2.6, 2.0), Vector3(0.01, 0.4, 0.01), M.bark)
	var bulb := _group(r, "Bulb", Vector3(0, 2.35, 2.0), 0.0, false)
	bulb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_box(bulb, Vector3.ZERO, Vector3(0.08, 0.1, 0.08), M.bulb)
	_light(r, Vector3(0, 2.25, 2.0), WARM, 1.2, 6.0, 0.7)
	_box(f, Vector3(0, 2.6, -3.0), Vector3(0.01, 0.4, 0.01), M.bark)
	_box(f, Vector3(0, 2.35, -3.0), Vector3(0.08, 0.1, 0.08), M.dead_bulb)
	_light(r, Vector3(0, 2.25, -3.0), WARM, 0.5, 5.0, 0.9)
	# gallery of family pictures
	var p := _node(r, "Pictures")
	_picture(p, "HallPicture1", Vector3(-1.37, 1.6, 1.0), 90, Vector2(0.45, 0.6))
	_picture(p, "HallPicture2", Vector3(-1.37, 1.5, -1.1), 90, Vector2(0.6, 0.45))
	_picture(p, "HallPicture3", Vector3(-1.37, 1.7, 4.7), 90, Vector2(0.35, 0.45))
	_picture(p, "HallPicture4", Vector3(1.37, 1.6, 0.0), -90, Vector2(0.5, 0.5), Vector2(0, 5))  # crooked
	_picture(p, "HallPicture5", Vector3(1.37, 1.6, -4.6), -90, Vector2(0.45, 0.6))
	_picture(p, "HallPicture6", Vector3(1.37, 1.55, 4.6), -90, Vector2(0.6, 0.45))
	_box(f, Vector3(1.398, 1.6, 1.6), Vector3(0.005, 0.6, 0.5), M.wall_patch)  # a missing picture


func _living_room() -> void:
	var r := _node(house, "LivingRoom")
	var f := _group(r, "Furniture")
	# fireplace on the north wall
	var fp := _group(f, "Fireplace", Vector3(-4.25, 0, 0))
	_box(fp, Vector3(0, 0.55, 0.35), Vector3(1.8, 1.1, 0.5), M.stone)
	_box(fp, Vector3(0, 0.35, 0.5), Vector3(0.9, 0.7, 0.4), M.soot, true)
	_box(fp, Vector3(0, 1.14, 0.36), Vector3(2.1, 0.08, 0.6), M.dark_wood)
	_box(fp, Vector3(0, 2.01, 0.3), Vector3(1.4, 1.66, 0.4), M.stone)
	_box(fp, Vector3(0, 0.05, 0.45), Vector3(0.6, 0.1, 0.25), M.ember)
	_box(fp, Vector3(0.05, 0.12, 0.45), Vector3(0.55, 0.08, 0.08), M.bark, false, Vector3(0, 0, 8))
	_light(r, Vector3(-4.25, 0.35, 0.75), Color(1.0, 0.4, 0.12), 1.6, 5.0, 0.6)
	# mantel: a stopped clock between two candlesticks
	_prop(r, "mantel_clock_01", Vector3(-4.25, 1.18, 0.5), 0.0, false)
	_prop(r, "wooden_candlestick", Vector3(-4.95, 1.18, 0.5), 0.0, false)
	_prop(r, "wooden_candlestick", Vector3(-3.55, 1.18, 0.5), 0.0, false)
	# rug, the old armchair facing the fire, side table with a lamp
	_box(f, Vector3(-4.25, 0.005, 2.3), Vector3(2.8, 0.01, 2.2), M.rug)
	_prop(r, "ArmChair_01", Vector3(-4.7, 0, 2.2), 165)
	_prop(r, "ClassicNightstand_01", Vector3(-3.5, 0, 2.6), 180)
	_lamp(r, Vector3(-3.5, 0.7, 2.6), 0.9)
	_prop(r, "WoodenTable_01", Vector3(-5.5, 0, 4.4), 90)  # low table by the covered sofa
	# sofa under a dust sheet against the west wall
	var sofa := _group(f, "CoveredSofa", Vector3(-6.45, 0, 4.4), 90)
	_box(sofa, Vector3(0, 0.25, 0), Vector3(2.0, 0.5, 0.85), M.sheet)
	_box(sofa, Vector3(0, 0.65, -0.32), Vector3(2.0, 0.5, 0.25), M.sheet, false, Vector3(-6, 0, 0))
	_box(sofa, Vector3(-0.95, 0.4, 0.02), Vector3(0.2, 0.35, 0.85), M.sheet)
	_box(sofa, Vector3(0.95, 0.4, 0.02), Vector3(0.2, 0.35, 0.85), M.sheet)
	var p := _node(r, "Pictures")
	_picture(p, "MantelPicture", Vector3(-4.25, 2.1, 0.53), 0, Vector2(0.7, 0.5))
	_picture(p, "LivingPicture", Vector3(-1.64, 1.6, 4.9), -90, Vector2(0.5, 0.65))


func _study() -> void:
	var r := _node(house, "Study")
	var f := _group(r, "Furniture")
	# writing desk under the north window, papers and glasses left behind
	_prop(r, "ClassicConsole_01", Vector3(-4.25, 0, -5.55))
	for i in 5:
		_box(f, Vector3(-4.5 + rng.randf() * 0.6, 0.955 + i * 0.004, -5.5 + rng.randf() * 0.15),
			Vector3(0.21, 0.003, 0.3), M.paper, false, Vector3(0, rng.randf_range(-25, 25), 0))
	_prop(r, "round_spectacles", Vector3(-4.75, 0.97, -5.35), 20, false)
	_lamp(r, Vector3(-3.7, 0.95, -5.6), 1.2, 0.35)
	_prop(r, "painted_wooden_chair_02", Vector3(-4.3, 0, -4.7), 170)
	# bookshelf on the west wall
	var bs := _group(f, "Bookshelf", Vector3(-6.71, 0, -3.0), 90)
	_box(bs, Vector3(0, 1.1, -0.165), Vector3(2.4, 2.2, 0.02), M.dark_wood)
	_box(bs, Vector3(-1.18, 1.1, 0), Vector3(0.04, 2.2, 0.35), M.dark_wood)
	_box(bs, Vector3(1.18, 1.1, 0), Vector3(0.04, 2.2, 0.35), M.dark_wood)
	var shelves := [0.05, 0.5, 0.95, 1.4, 1.85, 2.18]
	for y in shelves:
		_box(bs, Vector3(0, y, 0), Vector3(2.36, 0.03, 0.35), M.dark_wood)
	for i in 5:
		var x := -1.14
		while x < 1.1:
			var w := rng.randf_range(0.03, 0.07)
			if rng.randf() < 0.08:
				x += rng.randf_range(0.1, 0.3)  # gaps where books were taken
				continue
			var h := rng.randf_range(0.22, 0.34)
			_box(bs, Vector3(x + w / 2, shelves[i] + 0.015 + h / 2, 0.02), Vector3(w, h, rng.randf_range(0.2, 0.27)), M.books[rng.randi() % M.books.size()])
			x += w + 0.003
	# moving boxes: someone started packing
	_prop(r, "cardboard_box_01", Vector3(-2.3, 0.01, -0.75), 5)
	_prop(r, "cardboard_box_01", Vector3(-2.35, 0.35, -0.8), 18)
	_prop(r, "cardboard_box_01", Vector3(-2.9, 0.01, -0.6), -25)
	var p := _node(r, "Pictures")
	_picture(p, "StudyPicture", Vector3(-1.64, 1.6, -4.6), -90, Vector2(0.5, 0.6))
	_picture(p, "LeaningPicture", Vector3(-6.8, 0.4, -0.9), 90, Vector2(0.55, 0.7), Vector2(-12, 0))


func _kitchen() -> void:
	var r := _node(house, "Kitchen")
	var f := _group(r, "Furniture")
	# counter + sink along the east wall
	var counter := _group(f, "Counter", Vector3(6.59, 0, 3.35))
	_box(counter, Vector3(0, 0.44, 0), Vector3(0.6, 0.88, 4.6), M.dark_wood)
	_box(counter, Vector3(-0.02, 0.9, 0), Vector3(0.64, 0.04, 4.6), M.stone)
	_box(counter, Vector3(0, 0.85, -0.35), Vector3(0.4, 0.15, 0.5), M.metal, true)
	_box(f, Vector3(6.71, 1.95, 1.6), Vector3(0.35, 0.7, 1.0), M.dark_wood)
	_box(f, Vector3(6.71, 1.95, 4.6), Vector3(0.35, 0.7, 1.0), M.dark_wood)
	_box(f, Vector3(6.5, 0.9, 0.5), Vector3(0.75, 1.8, 0.7), M.metal)  # fridge
	_prop(r, "pot_enamel_01", Vector3(6.55, 0.92, 4.6), 30, false)
	_prop(r, "painted_wooden_cabinet", Vector3(2.6, 0, 5.57), 180)
	# table with an untouched tea set, a chair knocked over
	_prop(r, "painted_wooden_table", Vector3(3.9, 0, 3.0))
	_prop(r, "tea_set_01", Vector3(3.9, 0.96, 3.05), 0.0, false)
	_prop(r, "painted_wooden_chair_02", Vector3(3.9, 0, 3.95), 180)
	var tipped := _prop(r, "painted_wooden_chair_02", Vector3(3.2, 0.36, 1.6), 30)
	tipped.rotation_degrees.x = -90
	# a single candle on the table
	_prop(r, "wooden_candlestick", Vector3(3.2, 0.96, 2.8), 0.0, false)
	_light(r, Vector3(3.2, 1.25, 2.8), Color(1.0, 0.55, 0.25), 1.2, 5.0, 0.5)
	var p := _node(r, "Pictures")
	_picture(p, "KitchenPicture", Vector3(1.64, 1.6, 1.2), 90, Vector2(0.4, 0.55))


func _bedroom() -> void:
	var r := _node(house, "Bedroom")
	var f := _group(r, "Furniture")
	# bed, head against the east wall
	_prop(r, "GothicBed_01", Vector3(5.84, 0, -4.3), -90)
	_prop(r, "ClassicNightstand_01", Vector3(6.65, 0, -3.1), -90)
	_lamp(r, Vector3(6.65, 0.7, -3.1), 0.8)
	# wardrobe by the door, a rocking chair turned towards the bed
	_prop(r, "GothicCabinet_01", Vector3(2.07, 0, -4.6), 90)
	_prop(r, "Rockingchair_01", Vector3(3.2, 0, -1.3), -120)
	# dresser with a mirror covered by a cloth (mourning custom)
	_prop(r, "GothicCommode_01", Vector3(4.6, 0, -0.4), 180)
	_box(f, Vector3(4.6, 1.9, -0.14), Vector3(0.8, 1.0, 0.03), M.sheet)
	var p := _node(r, "Pictures")
	_picture(p, "DresserPicture", Vector3(4.3, 1.33, -0.35), 180, Vector2(0.18, 0.24), Vector2(-10, 0))
	_picture(p, "BedPicture", Vector3(6.86, 2.05, -4.3), -90, Vector2(0.6, 0.45))


func _exterior() -> void:
	var r := _node(house, "Exterior")
	var g := _group(r, "Ground", Vector3.ZERO, 0.0, false)
	_box(g, Vector3(0, -0.25, 0), Vector3(80, 0.2, 80), M.ground)
	var trees := _group(r, "DeadTrees", Vector3.ZERO, 0.0, false)
	for pos in [Vector3(12, 0, 8), Vector3(-11, 0, 6), Vector3(9, 0, -12), Vector3(-8, 0, -13), Vector3(14, 0, -3), Vector3(3, 0, 14), Vector3(-5, 0, 12)]:
		var t := _group(trees, "Tree", pos, rng.randf() * 360)
		var h := rng.randf_range(5, 8)
		_box(t, Vector3(0, h / 2, 0), Vector3(0.35, h, 0.35), M.bark)
		for i in 3:
			_box(t, Vector3(0, h * rng.randf_range(0.5, 0.9), 0.6), Vector3(0.12, 2.2, 0.12), M.bark,
				false, Vector3(rng.randf_range(35, 60), i * 120, 0))
