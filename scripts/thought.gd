class_name Thought
extends Interactable
## Something that only gives Daniel a thought when used: press E and its lines show as subtitles. A one-line thought
## that has a recording in the scene's VoicedStage is spoken too.
## Needs a HUD (scenes/hud.tscn, group "hud") in the scene.

@export_multiline var lines: PackedStringArray = []


func _ready() -> void:
	super()
	interacted.connect(_think)


func _think() -> void:
	var stage := get_tree().get_first_node_in_group(&"voiced_stage") as VoicedStage
	# shortcut: multi-line thoughts stay subtitles only (none has a recording yet); speak them line by line when one does
	if stage and lines.size() == 1 and stage.has_voice(lines[0]):
		stage.say(lines[0])
		return
	var hud := get_tree().get_first_node_in_group(&"hud")
	if hud and not lines.is_empty():
		hud.say(lines)
