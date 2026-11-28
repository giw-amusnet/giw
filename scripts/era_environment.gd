extends WorldEnvironment
## Uses `then_environment` in the past (a spring day in May 2001) and the scene's own in the present (a foggy morning).

@export var then_environment: Environment


func _ready() -> void:
	if not Era.is_now():
		environment = then_environment
