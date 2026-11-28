class_name Magazine
extends CanvasLayer
## Grandma's gardening magazine, read full screen (Story_Script.md, S03): three spreads, "Garden paths", "The potting
## bench" and "Cosmos". A / D turn the page, E reads a page or, on the cosmos spread, keeps the magazine open there,
## Esc puts it down. build_spread() is also what the open magazine in Danny's hands shows (open_magazine.gd).

signal inspected(page: int)
signal kept
signal closed

const SPREAD_SIZE := Vector2(1400, 900)
const COSMOS := 2
const SPREADS := [
	{
		"heading": "Garden paths",
		"caption": "Lead the eye, and the feet will follow.",
		"body": "A path is the first thing a visitor sees of your garden. Edge it with something soft (lavender, catmint, pinks) and let it spill over a little. Straight lines are for the vegetable plot; a gentle curve makes even a small front garden feel like a walk.",
	},
	{
		"heading": "The potting bench",
		"caption": "Somewhere to start things.",
		"body": "A sturdy bench at waist height saves your back and keeps everything to hand: pots stacked underneath, compost in a bin, a tin for seed packets. Put it where you pass every day. Seeds you can see are seeds you remember to water.",
	},
	{
		"heading": "COSMOS",
		"caption": "Pink, white, and deep rose.\nA pot beside the kitchen door.",
		"body": "Few flowers give so much for so little. Sow a pinch of seed in a pot of good compost in May, keep it moist and somewhere bright, and by midsummer there are feathery leaves and flowers until the first frost. The more you pick, the more they bloom.",
	},
]

var is_open := false
var _page := 0
var _spread: Control
var _holder: Control
var _prompt: Control
var _dim: ColorRect


func _ready() -> void:
	layer = 6
	visible = false
	_dim = ColorRect.new()
	_dim.color = Color(0, 0, 0, 0.72)
	_dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	_dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_dim)
	_holder = Control.new()
	_holder.set_anchors_preset(Control.PRESET_FULL_RECT)
	_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_holder)
	_prompt = (load("res://scripts/hud/key_prompt.gd") as GDScript).new()
	_prompt.custom_minimum_size = Vector2(64, 64)
	_prompt.size = Vector2(64, 64)
	_prompt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_prompt.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_prompt.position = Vector2(-32 + 330, -110)
	add_child(_prompt)
	var hint := Label.new()
	hint.text = "A / D   turn the page        Esc   put it down"
	hint.add_theme_font_size_override("font_size", 20)
	hint.add_theme_color_override("font_color", Color(1, 0.96, 0.88, 0.7))
	hint.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	hint.position = Vector2(-520, -92)
	add_child(hint)


func open(page := 0) -> void:
	is_open = true
	visible = true
	_show(page)


func _show(page: int) -> void:
	_page = clampi(page, 0, SPREADS.size() - 1)
	if _spread:
		_spread.queue_free()
	_spread = build_spread(_page)
	var view := get_viewport().get_visible_rect().size
	var k := minf(view.x * 0.86 / SPREAD_SIZE.x, view.y * 0.78 / SPREAD_SIZE.y)
	_spread.scale = Vector2(k, k)
	_spread.position = (view - SPREAD_SIZE * k) / 2.0 - Vector2(0, view.y * 0.03)
	_holder.add_child(_spread)
	_prompt.label = "Keep this page open" if _page == COSMOS else "Read it"


func _input(event: InputEvent) -> void:
	if not is_open:
		return
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		close()
	elif event.is_action_pressed("move_right") and _page < SPREADS.size() - 1:
		get_viewport().set_input_as_handled()
		_show(_page + 1)
	elif event.is_action_pressed("move_left") and _page > 0:
		get_viewport().set_input_as_handled()
		_show(_page - 1)
	elif event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		if _page == COSMOS:
			close()
			kept.emit()
		else:
			inspected.emit(_page)


func close() -> void:
	is_open = false
	visible = false
	closed.emit()


## One open spread, SPREAD_SIZE: the photo on the left page, the article on the right.
static func build_spread(page: int) -> Control:
	var data: Dictionary = SPREADS[page]
	var root := Control.new()
	root.size = SPREAD_SIZE
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var paper := Color(0.95, 0.93, 0.88)
	for side in 2:
		var p := ColorRect.new()
		p.color = paper.darkened(0.03 * side)
		p.position = Vector2(side * SPREAD_SIZE.x / 2.0, 0)
		p.size = Vector2(SPREAD_SIZE.x / 2.0, SPREAD_SIZE.y)
		root.add_child(p)
	var gutter := ColorRect.new()
	gutter.color = Color(0, 0, 0, 0.12)
	gutter.position = Vector2(SPREAD_SIZE.x / 2.0 - 6, 0)
	gutter.size = Vector2(12, SPREAD_SIZE.y)
	root.add_child(gutter)
	var pic := ColorRect.new()
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/magazine_picture.gdshader")
	m.set_shader_parameter("kind", page)
	pic.material = m
	pic.position = Vector2(48, 48)
	pic.size = Vector2(SPREAD_SIZE.x / 2.0 - 96, SPREAD_SIZE.y - 96)
	root.add_child(pic)
	var serif := SystemFont.new()
	serif.font_names = PackedStringArray(["Georgia", "Times New Roman", "Liberation Serif", "Serif"])
	var x0 := SPREAD_SIZE.x / 2.0 + 60
	var w := SPREAD_SIZE.x / 2.0 - 120
	_text(root, "THE HOME GARDEN  ·  MAY 2001  ·  %d" % (22 + page * 4), serif, 18, Color(0.45, 0.42, 0.38), Vector2(x0, 56), w)
	_text(root, data["heading"], serif, 76 if page == COSMOS else 58, Color(0.2, 0.3, 0.18), Vector2(x0, 120), w)
	_text(root, data["caption"], serif, 30, Color(0.55, 0.2, 0.32), Vector2(x0, 250), w, true)
	_text(root, data["body"], serif, 24, Color(0.18, 0.17, 0.16), Vector2(x0, 380), w)
	return root


static func _text(parent: Control, text: String, font: Font, size: int, color: Color, at: Vector2, width: float, italic := false) -> void:
	var l := Label.new()
	l.text = text
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.position = at
	l.size = Vector2(width, 0)
	var f := font
	if italic:
		var v := FontVariation.new()
		v.base_font = font
		v.variation_transform = Transform2D(Vector2(1, 0), Vector2(0.2, 1), Vector2.ZERO)
		f = v
	l.add_theme_font_override("font", f)
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(l)
