extends Control
## The interact prompt: the key letter in a small circle, with an optional short label under it
## ("Go to Bellwash"). For hold interactions a ring around it fills clockwise with the hold progress.
## The letter comes from the "interact" input action.

@export var radius := 19.0
@export var ring_width := 3.0
@export var font_size := 17
@export var label_size := 18
@export var color := Color(1.0, 0.96, 0.88, 0.95)

var hold := false:
	set(v):
		hold = v
		queue_redraw()
var progress := 0.0:
	set(v):
		progress = v
		queue_redraw()
## Text under the key; empty for none.
var label := "":
	set(v):
		label = v
		queue_redraw()
## Time left for a quick press, 0..1, drawn as a bar under the label that empties. Below 0: no bar.
var bar := -1.0:
	set(v):
		bar = v
		queue_redraw()
## Width of that bar, in pixels.
@export var bar_width := 300.0

var _key := "E"


func _ready() -> void:
	_key = key_label(&"interact")


## Printable name of the first key bound to `action`.
static func key_label(action: StringName) -> String:
	for e in InputMap.action_get_events(action):
		if e is InputEventKey:
			return OS.get_keycode_string(e.physical_keycode if e.physical_keycode != KEY_NONE else e.keycode)
	return "?"


func _draw() -> void:
	var c := size / 2.0
	var ring_r := radius + ring_width * 0.5 + 1.0
	draw_circle(c, radius, Color(0.02, 0.02, 0.03, 0.55), true, -1.0, true)
	draw_arc(c, ring_r, 0.0, TAU, 64, Color(1, 1, 1, 0.22), ring_width, true)
	if hold and progress > 0.0:
		draw_arc(c, ring_r, -PI / 2.0, -PI / 2.0 + TAU * progress, 64, color, ring_width, true)
	var font := get_theme_default_font()
	var w := font.get_string_size(_key, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	var baseline := c.y + (font.get_ascent(font_size) - font.get_descent(font_size)) / 2.0
	draw_string(font, Vector2(c.x - w / 2.0, baseline), _key, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)
	if label != "":
		var lw := font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, label_size).x
		var at := Vector2(c.x - lw / 2.0, c.y + ring_r + 12.0 + font.get_ascent(label_size))
		draw_string_outline(font, at, label, HORIZONTAL_ALIGNMENT_LEFT, -1, label_size, 6, Color(0, 0, 0, 0.6))
		draw_string(font, at, label, HORIZONTAL_ALIGNMENT_LEFT, -1, label_size, color)
	if bar >= 0.0:
		var top := c.y + ring_r + (40.0 if label != "" else 14.0)
		var back := Rect2(c.x - bar_width / 2.0, top, bar_width, 6.0)
		draw_rect(back.grow(2.0), Color(0.02, 0.02, 0.03, 0.55))
		var fill := Color(1.0, 0.62, 0.38, 0.95).lerp(color, clampf(bar * 2.0, 0.0, 1.0))  # warms up as time runs out
		draw_rect(Rect2(back.position + Vector2(back.size.x * (1.0 - bar) / 2.0, 0.0), Vector2(back.size.x * bar, back.size.y)), fill)
