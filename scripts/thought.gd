class_name Thought
extends Interactable
## Something that only gives Daniel a thought when used: press E and its lines show as subtitles.
## Needs a HUD (scenes/hud.tscn, group "hud") in the scene.

@export_multiline var lines: PackedStringArray = []
@export var voiced := false


func _ready() -> void:
	super()
	interacted.connect(_think)


func _think() -> void:
	var hud := get_tree().get_first_node_in_group(&"hud")
	if hud and not lines.is_empty():
		if voiced:
			var stage := hud.get_parent().get_node_or_null("Stage") as VoicedStage
			if stage:
				stage.thoughts(lines)
				return
		hud.say(lines)
