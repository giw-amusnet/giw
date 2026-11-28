extends Node3D
## The present after Senna's memory (docs/story.md, "Packing and departure"). Orin comes out of it beside the
## living-room window. The front door is as she left it: unlocked, with the keys still on the hall table,
## or locked, and then he breaks the unboarded side window with the loose stone by the path
## (Exterior/Now/LooseStone, which lies there from the start but can only be picked up now).
## The suitcases Davor carried to the car are gone from the hall; whatever Senna left upstairs is still there
## (LeftBehind, each with a thought on E). The player gets only "Get into the house": the way in is theirs to find.
## Frees itself until the memory has been played.

const GET_IN := "Get into the house"
## LeftBehind child for each thing Senna could take (Story.items).
const LEFT_BEHIND := {&"schoolbooks": "Schoolbooks", &"application": "Application", &"blanket": "Blanket"}

@onready var _player: CharacterBody3D = $"../Player"
@onready var _hud: CanvasLayer = $"../HUD"
@onready var _interactor: Interactor = $"../Player/Camera3D/Interactor"
@onready var _stone: Interactable = $"../House/Exterior/Now/LooseStone"
@onready var _window: Interactable = $SideWindow
@onready var _front: Node3D = $"../House/Doors/FrontDoor"

var _has_stone := false
var _tried_door := false


func _ready() -> void:
	if not Story.memory_done:
		queue_free()
		return
	_player.global_transform = $Spawn.global_transform
	_hud.watch(_interactor)
	_hud.fade_from_black(2.5)
	$"../House/Hallway/vintage_suitcase".queue_free()  # Davor carried them out to the car in 1977
	for id: StringName in Story.items:  # what she took went with them
		$LeftBehind.get_node(LEFT_BEHIND[id]).queue_free()
	if &"application" in Story.items:  # its suitcase too
		for part: Node3D in $"../House/Upstairs/BoxRoom/vintage_suitcase".find_children("vintage_suitcase_02_*", "", true, false):
			part.visible = false
	# The front door now works from both sides: through its own Interactable, which swings with the leaf,
	# and through the one in the doorway (the opening's), for looking out through it when it's open.
	var own: Interactable = _front.get_node("LeafBody/Interactable")
	own.enabled = true
	own.interacted.connect(_on_front_door.bind(true))
	# door.gd already swings the door from the doorway one (its use_interactable): only the lines here
	(get_tree().get_first_node_in_group(&"intro_door") as Interactable).interacted.connect(_on_front_door.bind(false))
	if Story.door_locked:
		$Keys.queue_free()  # she took them
		_stone.enabled = true
		_stone.interacted.connect(_on_stone)
		_window.interacted.connect(_on_window)
		Highlight.set_on(_stone, 0.5)
		_hud.set_objective(GET_IN)
	else:
		_front.locked = false
		_window.enabled = false
		_hud.set_objective(GET_IN)


func _on_front_door(swing: bool) -> void:
	if swing:
		_front.interact()  # swings, or rattles if locked
	if _front.locked:
		(get_tree().get_first_node_in_group(&"intro_door") as Node).get_node("LockedSound").play()
		_hud.say(["Still locked." if _tried_door else "Locked. She took the keys with her."])
		_tried_door = true
	else:
		_hud.set_objective("")


func _on_stone() -> void:
	_has_stone = true
	_stone.queue_free()
	_hud.say(["This will do."])


func _on_window() -> void:
	if not _has_stone:
		_hud.say(["I need something to break the glass."])
		return
	_window.enabled = false
	_player.input_locked = true
	_interactor.locked = true
	_hud.set_objective("")
	$SideWindow/Break.play()
	$"../House/Structure/WindowGlass/Glass".queue_free()
	$"../House/Exterior/Now/WindowGrime/Glass".queue_free()  # and the grime on it
	_hud.fade_to_black(0.5)
	await get_tree().create_timer(1.8, false).timeout
	_player.global_transform = $InsideSpot.global_transform  # he climbs through
	_hud.fade_from_black(1.5)
	_player.input_locked = false
	_interactor.locked = false
