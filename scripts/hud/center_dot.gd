extends Control
## A small dot in the middle of the screen, so the player can aim through a window.


func _draw() -> void:
	draw_circle(size / 2.0, 2.0, Color(1, 1, 1, 0.5), true, -1.0, true)
