@tool
extends Node3D
## Standalone, walkable previews of the present-day house.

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

var _built_restorations := -1


func _ready() -> void:
	# The previews depict 2026 even when opened directly after a historical scene.
	if not Engine.is_editor_hint():
		Era.current = Era.Period.NOW
	_build_house()
	if not Engine.is_editor_hint():
		$HUD.watch($Player/Camera3D/Interactor)
		$HUD.fade_from_black(0.5)


func _build_house() -> void:
	if not is_inside_tree() or _built_restorations == restorations:
		return
	var previous := get_node_or_null("House")
	if previous:
		remove_child(previous)
		previous.queue_free()

	var house := HOUSE.instantiate() as Node3D
	house.name = "House"
	# All four previews can be explored from the lane, including the neglected interior.
	house.get_node("Doors/FrontDoor").set("locked", false)
	if restorations & Restoration.GARDEN:
		var garden_scene := LUNCH_GARDEN if restorations == Restoration.GARDEN else GARDEN
		var garden := garden_scene.instantiate()
		var furnishings := GARDEN_FURNISHINGS.instantiate()
		house.add_child(garden)
		house.add_child(furnishings)
		garden.apply_to(house, furnishings)
	if restorations & Restoration.EXTERIOR:
		EXTERIOR.apply(house)
	var interior_restored := bool(restorations & Restoration.INTERIOR)
	if interior_restored:
		var interior := INTERIOR.instantiate()
		house.add_child(interior)
		interior.apply_to(house)
	elif restorations & Restoration.EXTERIOR:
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

	add_child(house)
	_built_restorations = restorations
