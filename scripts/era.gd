extends Node
## Autoload "Era": which time the game is in, the present (late autumn 2026) or the past (Daniel's childhood, 2001).
##
## Tag a node with the group "era_now" if it only exists in the present (dust, debris, broken glass,
## the boarded window, the dead garden) or "era_then" if it only exists in the past (lamps that are lit,
## flowers). Untagged nodes exist in both. Tagging a node covers all of its children.
## Nodes of the other era are freed as they enter the tree: hiding them is not enough, because
## hidden CSG and physics bodies still collide.
## To change era: set Era.current, then change scene.

enum Period { NOW, THEN }

const NOW_GROUP := &"era_now"
const THEN_GROUP := &"era_then"

var current: Period = Period.NOW


func _ready() -> void:
	get_tree().node_added.connect(_on_node_added)


func is_now() -> bool:
	return current == Period.NOW


## The group whose nodes are removed in the current era.
func other_group() -> StringName:
	return THEN_GROUP if is_now() else NOW_GROUP


func _on_node_added(node: Node) -> void:
	if node.is_in_group(other_group()):
		# Deferred: freeing a node while its parent is still adding children isn't allowed.
		node.queue_free()
