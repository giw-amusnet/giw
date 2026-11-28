extends WorldEnvironment
## Uses `then_environment` in the past (a winter night in 1977) and the scene's own in the present.

@export var then_environment: Environment


func _ready() -> void:
	if not Era.is_now():
		environment = then_environment
