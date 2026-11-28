class_name StoryHouse
extends Node3D
## The present-day house as far as the story has restored it. Put on the house instance (scenes/house_dark.tscn) of a
## present-day scene. Each visit to the past puts a part of it right, and it gets lighter and cleaner each time:
##   ARRIVAL  first visit: grey fog, bare dead trees, filthy walls and doors, cobwebs and dust in the air.
##   GRANDMA  after 12 May 2001: her garden is planted and the trees are in leaf (the team's lunchtime garden,
##            restored_garden.gd); the cobwebs and the dust are gone, the walls are less grimy.
##   GRANDPA  after 9 June 2001: he and Henry mended the outside: siding, trim, the porch rail and lantern, the roof,
##            the chimney, whole windows, lamps that work (restored_exterior.gd), in the evening garden.
##   PARENTS  after the parents' visit: the inside done up: clean paint, furniture, paintings, food, the bathroom
##            (restored_interior.tscn, sitting_room.tscn).
## It all happens in _enter_tree, before the house's children enter the tree, so the Era switch hasn't removed the
## past-only parts the repairs keep (the intact window bars and glass, the porch rail).

enum Stage { ARRIVAL, GRANDMA, GRANDPA, PARENTS }

## The team's restorations, loaded only when a stage needs them (not preloaded: the first visit, loaded in the
## background after the drive, shouldn't pull them all in).
const LUNCH_GARDEN := "res://scenes/props/grandmother_lunchtime.tscn"
const GARDEN := "res://scenes/props/restored_garden.tscn"
const EXTERIOR := "res://scripts/restored_exterior.gd"
const INTERIOR := "res://scenes/props/restored_interior.tscn"
const SITTING_ROOM := "res://scenes/props/sitting_room.tscn"
## How worn the inside is at each stage (HouseWear).
const WEAR := {Stage.ARRIVAL: 1.0, Stage.GRANDMA: 0.85, Stage.GRANDPA: 0.6, Stage.PARENTS: 0.0}

## Indoor ambient on the first visit, with the team's oil lamp put out (their preview: 0.035 and the lamp).
const ARRIVAL_DAYLIGHT := 0.14

## -1: from how far the story has got (Story); otherwise this stage.
@export var stage := -1

var _built := false


func _enter_tree() -> void:
	if _built:
		return
	_built = true
	if stage < 0:
		stage = current_stage()
	var own := get_children()  # the house's own parts; the repairs below add theirs
	if stage < Stage.GRANDPA:
		var shell := get_node("Exterior/Shell")
		HouseWear.cover_trim(shell, shell.get_node("Porch/CSGBox3D2").material, WEAR[stage])
		HouseWear.cover_trim(shell, shell.get_node("Cladding/CSGBox3D85").material, WEAR[stage])  # the front door's surround
	if stage == Stage.ARRIVAL:
		# Nobody lives here: the team's preview lights one oil lamp, the story's house has nothing lit.
		get_node("LivingRoom/vintage_oil_lamp/DimLamplight").free()
		# ...so only the grey morning seeping in through grimy windows and gaps lights the rooms.
		(get_node("Neglect/IndoorAmbient") as ReflectionProbe).ambient_color_energy = ARRIVAL_DAYLIGHT
	if stage >= Stage.GRANDMA:
		_garden()
		_sweep()
	if stage >= Stage.GRANDPA:
		load(EXTERIOR).apply(self)
		if stage < Stage.PARENTS:
			load(EXTERIOR).light_fixtures(self)
	if stage >= Stage.PARENTS:
		var interior: Node = load(INTERIOR).instantiate()
		add_child(interior)
		interior.apply_to(self)
		var sitting_room: Node = load(SITTING_ROOM).instantiate()
		sitting_room.apply_to(self, true)
		get_node("LivingRoom").add_child(sitting_room)
	# Last, so the repairs above find the house's original materials (the bulbs' glass they light, the trim they
	# repaint) and their own new ones aren't dirtied.
	HouseWear.cover(own.filter(is_instance_valid), WEAR[stage])


## The stage the story has reached.
static func current_stage() -> int:
	if Story.grandpa_saved:
		return Stage.GRANDPA
	if Story.grandma_saved:
		return Stage.GRANDMA
	return Stage.ARRIVAL


## Grandma's garden (restored_garden.gd): in leaf at lunchtime after her visit, the evening garden after that. Its
## furniture is the scene's own (main.tscn's Reunion/Garden), so this house stands in for the team's furnishings.
func _garden() -> void:
	var garden: Node = load(LUNCH_GARDEN if stage == Stage.GRANDMA else GARDEN).instantiate()
	add_child(garden)
	garden.apply_to(self, self)


## No cobwebs and no dust in the air from her visit on.
func _sweep() -> void:
	for path in ["Neglect/Cobwebs", "Neglect/DustMotes", "Upstairs/Neglect/Cobwebs", "Upstairs/Neglect/DustMotes"]:
		var n := get_node_or_null(path)
		if n:
			n.free()
	for n in find_children("*", "", true, false):
		if is_instance_valid(n) and n.scene_file_path.ends_with("cobweb.tscn"):
			n.free()
	var indoor_dust := find_child("IndoorDust", true, false)
	if indoor_dust:
		indoor_dust.free()


## restored_garden.gd asks the garden's furnishings to join its window reflections; the story's garden has none to add.
func apply_garden_reflections(_reflection_layer: int) -> void:
	pass
