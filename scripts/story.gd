extends Node
## Autoload "Story": how far the story has got (Story_Outline.md). Survives scene changes; nothing is saved to disk yet.

## Daniel has unlocked the front door with the key that came with the estate letter.
var door_unlocked := false
## 12 May 2001: he showed Grandma the cosmos in her magazine and held the pot she planted. In 2026 she is alive, in
## her garden.
var grandma_saved := false
## The reunion with Grandma in her garden has played (the hug, the bench).
var reunited := false


## Back to how a new game starts (the main menu calls it on Play).
func reset() -> void:
	door_unlocked = false
	grandma_saved = false
	reunited = false
