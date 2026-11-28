extends Node
## Autoload "Story": how far the story has got (Story_Outline.md). Survives scene changes; nothing is saved to disk yet.

## Daniel has unlocked the front door with the key that came with the estate letter.
var door_unlocked := false
## He has been into the past through the family portrait at least once.
var visited_past := false
## 12 May 2001: he showed Grandma the cosmos in her magazine and held the pot she planted. In 2026 she is alive, in
## her garden.
var grandma_saved := false
## The reunion with Grandma in her garden has played (the hug, the bench).
var reunited := false
## 9 June 2001: he helped Grandpa mend the bird and pass the clamp, and Henry is asked round. In 2026 Grandpa is alive
## and the house has been looked after (StoryHouse.Stage.GRANDPA).
var grandpa_saved := false
## Set by the drive from Brinport (brinport_street.gd): the house opens with the car pulling up (arrival.gd).
var arriving := false
## Set by the past just before it sends him back: the present starts at the portrait instead of the gate.
var back_from_past := false


## Back to how a new game starts (the main menu calls it on Play).
func reset() -> void:
	door_unlocked = false
	visited_past = false
	grandma_saved = false
	reunited = false
	grandpa_saved = false
	arriving = false
	back_from_past = false
