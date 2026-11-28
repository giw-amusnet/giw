@tool
extends Node3D
## Builds the present-day house for the story chapters and standalone stage previews.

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

var _built_restorations := -1


func _ready() -> void:
	if not Engine.is_editor_hint():
		Era.current = Era.Period.NOW
		if story_chapter:
			if Story.grandma_saved:
				restorations |= Restoration.GARDEN
			if Story.grandpa_saved:
				restorations |= Restoration.EXTERIOR
			if Story.parents_saved:
				restorations |= Restoration.INTERIOR
	_build_house()
	if not Engine.is_editor_hint():
		$HUD.watch($Player/Camera3D/Interactor)
		if not story_chapter:
			$HUD.fade_from_black(0.5)


func _build_house() -> void:
	if not is_inside_tree() or _built_restorations == restorations:
		return
	var previous := get_node_or_null("House")
	if previous:
		remove_child(previous)
		previous.queue_free()

	var house := make_house(restorations)
	if not story_chapter:
		house.get_node("Doors/FrontDoor").locked = false
	add_child(house)
	_built_restorations = restorations


## Assemble before entering the tree, while both eras' window and roof pieces still exist.
static func make_house(mask: int) -> Node3D:
	var house := HOUSE.instantiate() as Node3D
	house.name = "House"
	if mask & Restoration.GARDEN:
		var garden_scene := LUNCH_GARDEN if mask == Restoration.GARDEN else GARDEN
		var garden := garden_scene.instantiate()
		var furnishings := GARDEN_FURNISHINGS.instantiate()
		house.add_child(garden)
		house.add_child(furnishings)
		garden.apply_to(house, furnishings)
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
	if Engine.is_editor_hint():
		# During play Era handles these. The editor preview uses the present-day dressing.
		var nodes := house.find_children("*", "", true, false)
		nodes.reverse()
		for node in nodes:
			if node.is_in_group(&"era_then"):
				node.free()

	return house
