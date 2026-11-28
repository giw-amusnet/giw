extends Node3D
## Brinport, outside Daniel's flat, after he leaves it (prologue.gd): a terraced street of brick houses on a grey,
## rainy November morning, streetlamps still on. Seen from across the road, he comes out of his front door, walks
## along the wet pavement to his car and gets in; the door shuts, the engine starts, the lights come on and the car
## pulls away down the street. Then Bellwash (main.tscn), where arrival.gd has it pull up at the house.
## The street is built here in code (boxes, the saloon, lamps, rain); the scene only holds the HUD and the player,
## who walks as himself in third person.

const NEXT_SCENE := "res://scenes/main.tscn"
const SALOON := preload("res://scenes/props/saloon.tscn")
const BRICK := preload("res://assets/textures/brick_wall_10/brick_wall_10_diff.jpg")
const RAIN := preload("res://assets/audio/rain_window_loop/rain_window_loop.wav")
const DOOR_SHUT := preload("res://assets/audio/door_shut/door_shut.ogg")

## Where Daniel walks: out of his door, down the step, along the pavement to the car.
const MARKS := {
	&"Door": Vector3(0.0, 0.15, -6.1), &"Step": Vector3(0.6, 0.15, -4.9), &"CarDoor": Vector3(3.9, 0.15, -3.75),
}
const CAR_AT := Vector3(4.6, 0.0, -2.45)
const ROUTE: Array[Vector3] = [
	Vector3(4.6, 0.0, -2.45), Vector3(8.0, 0.0, -1.7), Vector3(12.0, 0.0, -1.25), Vector3(30.0, 0.0, -1.25),
	Vector3(52.0, 0.0, -1.25),
]
## The shots: [camera position, what it looks at].
const WIDE := [Vector3(-3.2, 1.6, 4.2), Vector3(1.5, 1.3, -5.0)]
const AT_CAR := [Vector3(9.0, 1.05, -0.6), Vector3(4.0, 1.1, -3.4)]
const DOWN_THE_STREET := [Vector3(21.0, 1.25, 2.4), Vector3(6.0, 0.8, -2.2)]

@onready var _hud: CanvasLayer = $HUD
@onready var _player: CharacterBody3D = $Player

var _cam := Camera3D.new()
var _stage := Stage.new()
var _car: Node3D
var _follow: Node3D


func _ready() -> void:
	Era.current = Era.Period.NOW
	_build()
	_cam.fov = 55.0
	add_child(_cam)
	var marks := Node3D.new()
	marks.name = "Marks"
	add_child(marks)
	for m: StringName in MARKS:
		var marker := Marker3D.new()
		marker.name = m
		marks.add_child(marker)
		marker.position = MARKS[m]
		marker.rotation.y = PI  # facing the road (+Z)
	_stage.marks = marks
	_stage.hud = _hud
	add_child(_stage)
	_run()


func _process(_delta: float) -> void:
	_cam.make_current()
	if is_instance_valid(_follow):
		var look := _cam.global_transform.looking_at(_follow.global_position + Vector3(0.0, 0.9, 0.0), Vector3.UP)
		_cam.global_basis = _cam.global_basis.slerp(look.basis, 0.1).orthonormalized()


func _run() -> void:
	_player.input_locked = true
	_player.set_view_mode(1)
	_hud.set_cutscene(true)
	_stage.stand(_player, &"Door")
	_shot(WIDE)
	_hud.fade_from_black(1.6)
	await _stage.wait(1.0)
	_sound(DOOR_SHUT, MARKS[&"Door"] + Vector3(0.0, 1.0, -0.3))
	await _stage.wait(0.5)
	await _stage.walk(_player, [&"Step"], 1.2)
	_follow = _player
	await _stage.walk(_player, [&"CarDoor"], 1.25)
	_follow = null
	_shot(AT_CAR)
	await _stage.face(_player, CAR_AT + Vector3(0.0, 0.0, 0.4), 0.4).finished
	await _stage.wait(0.5)
	_player.visible = false  # in the car
	_sound(DOOR_SHUT, CAR_AT + Vector3(0.0, 1.0, -0.9))
	await _stage.wait(1.0)
	_car.engine(true)
	await _stage.wait(1.6)
	_car.lights(true)
	await _stage.wait(1.0)
	_shot(DOWN_THE_STREET)
	_follow = _car
	_car.drive(PackedVector3Array(ROUTE), 8.0)
	await _stage.wait(5.5)
	_hud.fade_to_black(1.8)
	await _stage.wait(2.2)
	Story.arriving = true
	Transition.travel(NEXT_SCENE)


func _shot(shot: Array) -> void:
	_cam.look_at_from_position(shot[0], shot[1])


func _sound(stream: AudioStream, at: Vector3) -> void:
	var p := AudioStreamPlayer3D.new()
	p.stream = stream
	add_child(p)
	p.global_position = at
	p.play()


## The street: road, kerbs and pavements, a terrace of brick houses on each side with windows (a few lit), Daniel's
## front door and step, streetlamps, parked cars, rain, and the sound of it.
func _build() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.2, 0.22, 0.25)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.5, 0.55, 0.6)
	env.ambient_light_energy = 0.55
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.fog_enabled = true
	env.fog_light_color = Color(0.32, 0.35, 0.39)
	env.fog_density = 0.035
	env.glow_enabled = true
	env.glow_bloom = 0.08
	env.ssr_enabled = true
	var world := WorldEnvironment.new()
	world.environment = env
	add_child(world)
	var sky := DirectionalLight3D.new()
	sky.rotation_degrees = Vector3(-60.0, 30.0, 0.0)
	sky.light_energy = 0.35
	sky.light_color = Color(0.8, 0.86, 0.95)
	add_child(sky)

	var asphalt := _mat(Color(0.07, 0.07, 0.08), 0.08)
	var paving := _mat(Color(0.32, 0.32, 0.33), 0.35)
	_box(Vector3(0.0, -0.1, 0.0), Vector3(90.0, 0.2, 7.0), asphalt)
	for side in [-1.0, 1.0]:
		_box(Vector3(0.0, 0.075, side * 5.0), Vector3(90.0, 0.15, 3.0), paving)
		_box(Vector3(0.0, 0.075, side * 3.55), Vector3(90.0, 0.16, 0.12), _mat(Color(0.45, 0.45, 0.45), 0.5))
		for i in range(-5, 7):
			_house(Vector3(i * 7.5, 0.0, side * 9.5), side, i)
		for x in [-14.0, 3.0, 19.0, 35.0]:
			_lamp(Vector3(x if side < 0.0 else x + 8.0, 0.15, side * 3.85))
	# His front door, a step up from the pavement.
	_box(Vector3(0.0, 0.25, -6.25), Vector3(1.6, 0.2, 0.5), paving)
	_box(Vector3(0.0, 1.35, -6.47), Vector3(1.05, 2.2, 0.08), _mat(Color(0.1, 0.2, 0.16), 0.4))

	_car = SALOON.instantiate()
	add_child(_car)
	_car.global_position = CAR_AT
	var colours := [Color(0.45, 0.08, 0.07), Color(0.6, 0.62, 0.6), Color(0.12, 0.14, 0.12)]
	for k in 3:
		var parked: Node3D = SALOON.instantiate()
		add_child(parked)
		parked.global_position = Vector3([-7.0, 13.5, 24.0][k], 0.0, -2.45 if k != 1 else 2.45)
		parked.rotation.y = 0.0 if k != 1 else PI
		for body in parked.find_children("Body", "MeshInstance3D", true, false):
			var paint := (body as MeshInstance3D).get_active_material(0).duplicate() as BaseMaterial3D
			paint.albedo_color = colours[k]
			(body as MeshInstance3D).set_surface_override_material(0, paint)

	var rain := GPUParticles3D.new()
	var process := ParticleProcessMaterial.new()
	process.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	process.emission_box_extents = Vector3(22.0, 0.5, 9.0)
	process.direction = Vector3(0.08, -1.0, 0.0)
	process.spread = 2.0
	process.initial_velocity_min = 13.0
	process.initial_velocity_max = 16.0
	process.gravity = Vector3(0.0, -9.8, 0.0)
	rain.process_material = process
	var drop := QuadMesh.new()
	drop.size = Vector2(0.012, 0.5)
	var water := StandardMaterial3D.new()
	water.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	water.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	water.albedo_color = Color(0.78, 0.82, 0.88, 0.32)
	water.billboard_mode = BaseMaterial3D.BILLBOARD_FIXED_Y
	drop.material = water
	rain.draw_pass_1 = drop
	rain.amount = 7000
	rain.lifetime = 0.75
	rain.visibility_aabb = AABB(Vector3(-24.0, -12.0, -11.0), Vector3(48.0, 14.0, 22.0))
	rain.position = Vector3(10.0, 9.0, 0.0)
	add_child(rain)
	var hiss := AudioStreamPlayer.new()
	hiss.stream = RAIN
	hiss.volume_db = -3.0
	add_child(hiss)
	hiss.play()


## One terraced house: brick front, three floors of windows (some lit), facing the road.
func _house(at: Vector3, side: float, i: int) -> void:
	var height := 9.0 + float(posmod(i, 3)) * 0.8
	var brick := StandardMaterial3D.new()
	brick.albedo_texture = BRICK
	brick.albedo_color = [Color(0.75, 0.6, 0.55), Color(0.62, 0.52, 0.48), Color(0.7, 0.66, 0.6)][posmod(i, 3)]
	brick.uv1_triplanar = true
	brick.uv1_scale = Vector3(0.45, 0.45, 0.45)
	brick.roughness = 0.9
	_box(at + Vector3(0.0, height * 0.5, 0.0), Vector3(7.4, height, 6.0), brick)
	_box(at + Vector3(0.0, height + 0.15, 0.0), Vector3(7.6, 0.3, 6.2), _mat(Color(0.18, 0.18, 0.2), 0.7))
	var face := at.z - side * 3.02
	var dark := _mat(Color(0.03, 0.035, 0.04), 0.05)
	var lit := _mat(Color(0.9, 0.7, 0.45), 0.4)
	lit.emission_enabled = true
	lit.emission = Color(1.0, 0.72, 0.42)
	lit.emission_energy_multiplier = 1.4
	for storey in 3:
		for w in 3:
			if storey == 0 and w == 1:
				continue  # the front door's place
			var x := at.x - 2.3 + w * 2.3
			var glass := lit if hash(Vector3i(i, storey, w) + Vector3i(int(side), 0, 0)) % 5 == 0 else dark
			_box(Vector3(x, 1.7 + storey * 2.9, face), Vector3(1.1, 1.5, 0.08), glass)
	if not (i == 0 and side < 0.0):
		_box(Vector3(at.x, 1.35, face), Vector3(1.05, 2.2, 0.08), _mat(Color(0.16, 0.12, 0.1), 0.5))


func _lamp(at: Vector3) -> void:
	var pole := CSGCylinder3D.new()
	pole.radius = 0.07
	pole.height = 5.0
	pole.material = _mat(Color(0.12, 0.13, 0.13), 0.6)
	add_child(pole)
	pole.position = at + Vector3(0.0, 2.5, 0.0)
	var head := _mat(Color(1.0, 0.85, 0.6), 0.3)
	head.emission_enabled = true
	head.emission = Color(1.0, 0.78, 0.5)
	head.emission_energy_multiplier = 3.0
	_box(at + Vector3(0.0, 5.0, 0.0), Vector3(0.35, 0.15, 0.35), head)
	var light := OmniLight3D.new()
	light.light_color = Color(1.0, 0.78, 0.5)
	light.light_energy = 2.2
	light.omni_range = 10.0
	add_child(light)
	light.position = at + Vector3(0.0, 4.8, 0.0)


func _box(at: Vector3, size: Vector3, material: Material) -> void:
	var b := CSGBox3D.new()
	b.size = size
	b.material = material
	b.use_collision = true
	add_child(b)
	b.position = at


func _mat(colour: Color, roughness: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = colour
	m.roughness = roughness
	return m
