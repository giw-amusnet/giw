extends SceneTree
## Run: godot --headless --path . -s res://scripts/tests/test_packing.gd
## Prints OK and exits 0, or prints what failed and exits 1.

var _failed := false


func _init() -> void:
	var p := Packing.new()
	_check(p.time_left == 30.0 and not p.expired, "starts with 30 seconds")
	_check(p.take(&"schoolbooks"), "an item can be taken")
	_check(not p.take(&"schoolbooks"), "an item is taken once")
	p.tick(29.0)
	_check(not p.expired and p.take(&"application"), "still open at 1 second left")
	p.tick(1.5)
	_check(p.expired and p.time_left == 0.0, "expires at zero")
	_check(not p.take(&"blanket"), "nothing can be taken after time runs out")
	_check(p.items == [&"schoolbooks", &"application"], "keeps what was taken, in order")
	if not _failed:
		print("OK")
	quit(1 if _failed else 0)


func _check(ok: bool, what: String) -> void:
	if not ok:
		_failed = true
		print("FAIL: ", what)
