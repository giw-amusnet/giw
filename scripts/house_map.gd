@tool
extends Node3D
## Builds the authored estate for present-day chapters, childhood memories and previews.

enum Restoration { GARDEN = 1, EXTERIOR = 2, INTERIOR = 4 }

const HOUSE := preload("res://scenes/house_dark.tscn")
const GARDEN := preload("res://scenes/props/restored_garden.tscn")
const LUNCH_GARDEN := preload("res://scenes/props/grandmother_lunchtime.tscn")
const GARDEN_FURNISHINGS := preload("res://scenes/props/grandmother_garden.tscn")
const EXTERIOR := preload("res://scripts/restored_exterior.gd")
const INTERIOR := preload("res://scenes/props/restored_interior.tscn")
const SITTING_ROOM := preload("res://scenes/props/sitting_room.tscn")

## Each family restores a different part of the same map. Combine these in any order.
@export_flags("Grandmother's garden", "Grandfather's exterior", "Parents' interior")
var restorations: int = 0:
	set(value):
		restorations = value
		if is_node_ready():
			_build_house.call_deferred()

## Story chapters keep their own door interactions and cinematic fades.
@export var story_chapter := false

## Memory scripts own their player, dialogue and HUD on the inherited estate.
@export var childhood_memory := false

## Show flowers in the beds, lawn and pots once Eleanor has planted the seeds.
@export var garden_in_bloom := true:
	set(value):
		garden_in_bloom = value
		if is_node_ready():
			_build_house.call_deferred()

## Keep the original overcast weather on the estate.
@export var arrival_weather := false:
	set(value):
		arrival_weather = value
		if is_node_ready():
			_build_house.call_deferred()

var _built_restorations := -1
var _built_arrival_weather := false
var _built_garden_in_bloom := true


func _enter_tree() -> void:
	if Engine.is_editor_hint():
		return
	Era.current = Era.Period.THEN if childhood_memory else Era.Period.NOW
	if childhood_memory:
		_build_house()


func _ready() -> void:
	_build_house()
	if not Engine.is_editor_hint() and not childhood_memory:
		$HUD.watch($Player/Camera3D/Interactor)
		if not story_chapter:
			$HUD.fade_from_black(0.5)


func _build_house() -> void:
	if not is_inside_tree() or (_built_restorations == restorations and _built_arrival_weather == arrival_weather
			and _built_garden_in_bloom == garden_in_bloom):
		return
	var previous := get_node_or_null("House")
	if previous:
		remove_child(previous)
		previous.queue_free()

	var house := make_house(restorations, childhood_memory, arrival_weather)
	if not garden_in_bloom and restorations & Restoration.GARDEN:
		house.get_node("Garden").prepare_for_planting()
	if not story_chapter:
		house.get_node("Doors/FrontDoor").locked = false
	add_child(house)
	_built_restorations = restorations
	_built_arrival_weather = arrival_weather
	_built_garden_in_bloom = garden_in_bloom


## Assemble before entering the tree, while both eras' window and roof pieces still exist.
static func make_house(mask: int, childhood := false, keep_arrival_weather := false) -> Node3D:
	var house := HOUSE.instantiate() as Node3D
	house.name = "House"
	if mask & Restoration.GARDEN:
		var garden_scene := LUNCH_GARDEN if mask == Restoration.GARDEN else GARDEN
		var garden := garden_scene.instantiate()
		var furnishings := GARDEN_FURNISHINGS.instantiate()
		house.add_child(garden)
		house.add_child(furnishings)
		garden.apply_to(house, furnishings, keep_arrival_weather)
	if mask & Restoration.EXTERIOR:
		EXTERIOR.apply(house)
	var interior_restored := bool(mask & Restoration.INTERIOR)
	if interior_restored:
		var interior := INTERIOR.instantiate()
		house.add_child(interior)
		interior.apply_to(house)
	elif mask & Restoration.EXTERIOR:
		EXTERIOR.light_fixtures(house)
	var sitting_room := SITTING_ROOM.instantiate()
	sitting_room.apply_to(house, interior_restored)
	house.get_node("LivingRoom").add_child(sitting_room)
	if childhood:
		# Visits to Eleanor’s garden share the complete grounds with her present-day reunion.
		if mask != Restoration.GARDEN:
			house.get_node("Exterior/Now/Car").free()
		# The memory uses this stage's sky, fog and sun until the portrait returns us to the present.
		var world := house.get_node("WorldEnvironment") as WorldEnvironment
		world.set("then_environment", world.environment)
	if childhood or Engine.is_editor_hint():
		# Keep this stage's damage and lighting even when the quest itself takes place in 2001.
		var nodes := house.find_children("*", "", true, false)
		nodes.reverse()
		for node in nodes:
			if node.is_in_group(&"era_then"):
				node.free()
			elif childhood and node.is_in_group(&"era_now"):
				node.remove_from_group(&"era_now")

	return house
