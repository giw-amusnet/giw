extends Node3D
## The present after Senna's memory (docs/story.md, "Packing and departure"). Orin comes out of it beside the
## living-room window. The front door is as she left it: unlocked, with the keys still on the hall table,
## or locked, and then he breaks the unboarded side window with a loose stone from the path.
## Frees itself until the memory has been played.

@onready var _player: CharacterBody3D = $"../Player"
@onready var _hud: CanvasLayer = $"../HUD"
@onready var _interactor: Interactor = $"../Player/Camera3D/Interactor"
@onready var _stone: Interactable = $LooseStone
@onready var _window: Interactable = $SideWindow

var _has_stone := false


func _ready() -> void:
	if not Story.memory_done:
		queue_free()
		return
	_player.global_transform = $Spawn.global_transform
	_hud.watch(_interactor)
	_hud.fade_from_black(2.5)
	if Story.door_locked:
		$Keys.queue_free()  # she took them
		var door := get_tree().get_first_node_in_group(&"intro_door") as Interactable
		door.interacted.connect(_on_locked_door.bind(door))
		_stone.interacted.connect(_on_stone)
		_window.interacted.connect(_on_window)
	else:
		$"../House/Doors/FrontDoor".locked = false
		_stone.enabled = false  # just a stone by the path
		_window.enabled = false


func _on_locked_door(door: Interactable) -> void:
	door.get_node("LockedSound").play()
	_hud.say(["Still locked."])


func _on_stone() -> void:
	_has_stone = true
	_stone.queue_free()


func _on_window() -> void:
	if not _has_stone:
		_hud.say(["I need something to break the glass."])
		return
	_window.enabled = false
	_player.input_locked = true
	_interactor.locked = true
	$SideWindow/Break.play()
	$"../House/Structure/WindowGlass/Glass".queue_free()
	_hud.fade_to_black(0.5)
	await get_tree().create_timer(1.8).timeout
	_player.global_transform = $InsideSpot.global_transform  # he climbs through
	_hud.fade_from_black(1.5)
	_player.input_locked = false
	_interactor.locked = false
