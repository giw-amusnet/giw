extends Node
## Autoload "Story": what the memories decided. Survives scene changes; nothing is saved to disk yet.

## Senna's 1977 memory has been played.
var memory_done := false
## She took the keys and locked the front door (the key prompt was hit).
var door_locked := true
## What she carried downstairs: &"schoolbooks", &"application", &"blanket".
var items: Array[StringName] = []


## Back to how a new game starts (the main menu calls it on Play).
func reset() -> void:
	memory_done = false
	door_locked = true
	items.clear()
