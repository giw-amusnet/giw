extends Light3D
## Makes a light waver like a dying bulb or embers.

@export_range(0.0, 1.0) var strength := 0.4
@export var speed := 6.0

var _base_energy: float
var _noise := FastNoiseLite.new()
var _t := 0.0


func _ready() -> void:
	_base_energy = light_energy
	_noise.seed = randi()


func _process(delta: float) -> void:
	_t += delta * speed
	light_energy = _base_energy * (1.0 - strength * (0.5 + 0.5 * _noise.get_noise_1d(_t * 10.0)))
