extends Node
## The last beat of S06 (Story_Script.md, "An Ordinary Visit", 3): once Daniel has sat with Grandma, Grandpa's grey
## figure in the portrait can be touched, and the touch takes him into the second visit, 9 June 2001
## (memory_grandpa.tscn). reunion.gd puts a first look in front of the portrait when that reunion is over
## ("AfterLook": "Grandpa's still grey."); once he has looked, the touch behind it is free.
## Its own node in main.tscn, after Reunion, so reunion.gd stays as it is.

const PAST_SCENE := "res://scenes/memory_grandpa.tscn"
const PULL_TIME := 1.6

@onready var _player: CharacterBody3D = $"../Player"
@onready var _camera: Camera3D = $"../Player/Camera3D"
@onready var _interactor: Interactor = $"../Player/Camera3D/Interactor"
@onready var _hud: CanvasLayer = $"../HUD"
var _portrait: FamilyPortrait


func _ready() -> void:
	# The stage root builds the house, its front door, and the portrait in _ready.
	await get_parent().ready
	_portrait = get_tree().get_first_node_in_group(&"family_portrait")
	_portrait.child_entered_tree.connect(_on_portrait_child)
	for c in _portrait.get_children():  # already there if the reunion was over when the scene loaded
		_on_portrait_child(c)


func _on_portrait_child(node: Node) -> void:
	if node.name != &"AfterLook":
		return
	(node as Thought).interacted.connect(func() -> void: node.set_deferred(&"enabled", false))
	_portrait.use.mode = Interactable.Mode.PRESS
	_portrait.use.prompt = "Touch Grandpa's photograph"
	_portrait.use.max_distance = 2.8
	_portrait.use.interacted.connect(_pull)
	_portrait.use.enabled = true


## As in intro.gd: the camera goes into the glass and the room fills with daylight.
func _pull() -> void:
	_portrait.use.enabled = false
	_player.input_locked = true
	_interactor.locked = true
	_hud.set_cutscene(true)
	$"../Intro/Swell".play()
	var from := _camera.global_transform
	var to := _portrait.focus_point.global_transform
	var pull := create_tween()
	pull.tween_method(func(k: float) -> void: _camera.global_transform = from.interpolate_with(to, k),
		0.0, 1.0, PULL_TIME).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	_hud.set_fade_colour(Color(1.0, 0.97, 0.9))
	_hud.fade_to_black(PULL_TIME + 0.4)
	await get_tree().create_timer(PULL_TIME + 0.8, false).timeout
	for n in get_tree().get_nodes_in_group(&"ambience"):
		if n.has_method("stop"):
			n.stop()
	Era.current = Era.Period.THEN
	get_tree().change_scene_to_file(PAST_SCENE)
