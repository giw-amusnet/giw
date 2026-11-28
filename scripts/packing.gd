class_name Packing
extends RefCounted
## The packing rule in Senna's memory: 60 seconds to take things; what isn't taken stays behind.

signal ran_out

var time_left := 60.0
var items: Array[StringName] = []
var expired := false


func tick(delta: float) -> void:
	if expired:
		return
	time_left = maxf(time_left - delta, 0.0)
	if time_left == 0.0:
		expired = true
		ran_out.emit()


## False if time has run out or the item was already taken.
func take(item: StringName) -> bool:
	if expired or item in items:
		return false
	items.append(item)
	return true
