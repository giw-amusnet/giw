extends Node
## Autoload "Story": how far the story has got (Story_Outline.md). Survives scene changes; nothing is saved to disk yet.

## Daniel has unlocked the front door with the key that came with the estate letter.
var door_unlocked := false
## He has been into the past through the family portrait at least once.
var visited_past := false
## 12 May 2001: he showed Grandma the cosmos in her magazine and held the pot she planted. In 2026 she is alive, in
## her garden.
var grandma_saved := false
## Daniel brought Arthur and Henry together over the wooden bird.
var grandpa_saved := false
## After Thomas and Claire made peace, Daniel left his younger self the letter and notebook.
var parents_saved := false
## The reunion with Grandma in her garden has played (the hug, the bench).
var reunited := false
## Set by the drive from Brinport (brinport_street.gd): the house opens with the car pulling up (arrival.gd).
var arriving := false
## Set by the past just before it sends him back: the present starts at the portrait instead of the gate.
var back_from_past := false


## The completed memories select the authored present-day chapter for this return.
func present_house_scene() -> String:
	if parents_saved:
		return "res://scenes/present_final.tscn"
	if grandpa_saved:
		return "res://scenes/present_honey.tscn"
	if grandma_saved:
		return "res://scenes/present_garden.tscn"
	return "res://scenes/main.tscn"


## Back to how a new game starts (the main menu calls it on Play).
func reset() -> void:
	door_unlocked = false
	visited_past = false
	grandma_saved = false
	grandpa_saved = false
	parents_saved = false
	reunited = false
	arriving = false
	back_from_past = false
