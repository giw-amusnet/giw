class_name PaintSurface
extends MeshInstance3D
## A flat patch the player paints on with the hand (see Gesture): icing on a cake, pencil on a note. It lies in its
## own XZ plane, `size` metres; (0, 0) in its coordinates is the far left corner, like Gesture.hand. What is painted
## stays: `texture` is the player's own marks, and other meshes can wear it (cake.gd's pieces, the note when it
## moves). coverage(), columns() and barest() tell the scene how much is done; nothing is ever wrong.

## Metres across (x) and deep (z).
@export var size := Vector2(0.24, 0.24)
## Pixels across.
@export var resolution := 128
@export var colour := Color.WHITE
## Brush radius, as a fraction of the width.
@export var brush := 0.08
## Only the circle that fits the patch can be painted (a cake top).
@export var round := false

const GRID := 32  # coverage is counted on a GRID x GRID raster, not on the pixels

var texture: ImageTexture
var _image: Image
var _cells := PackedByteArray()
var _dirty := false
var _last := Vector2(-1.0, -1.0)


func _ready() -> void:
	_image = Image.create(resolution, maxi(1, roundi(resolution * size.y / size.x)), false, Image.FORMAT_RGBA8)
	_image.fill(Color(colour, 0.0))
	texture = ImageTexture.create_from_image(_image)
	_cells.resize(GRID * GRID)
	var plane := PlaneMesh.new()
	plane.size = size
	mesh = plane
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = texture
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.roughness = 0.55
	material_override = mat


func _process(_delta: float) -> void:
	if _dirty:
		_dirty = false
		texture.update(_image)


## Paints from where the last stroke() left off to `uv`. Call lift() when the hand comes off.
func stroke(uv: Vector2) -> void:
	var from := uv if _last.x < 0.0 else _last
	var steps := maxi(1, ceili(from.distance_to(uv) / (brush * 0.5)))
	for i in steps:
		_dab(from.lerp(uv, float(i + 1) / steps))
	_last = uv


func lift() -> void:
	_last = Vector2(-1.0, -1.0)


func _dab(uv: Vector2) -> void:
	var w := _image.get_width()
	var h := _image.get_height()
	var r := brush * w
	var c := Vector2(uv.x * w, uv.y * h)
	for y in range(maxi(0, int(c.y - r)), mini(h, int(c.y + r) + 1)):
		for x in range(maxi(0, int(c.x - r)), mini(w, int(c.x + r) + 1)):
			if Vector2(x + 0.5, y + 0.5).distance_to(c) <= r and _paintable(Vector2((x + 0.5) / w, (y + 0.5) / h)):
				_image.set_pixel(x, y, colour)
	_cells[clampi(int(uv.y * GRID), 0, GRID - 1) * GRID + clampi(int(uv.x * GRID), 0, GRID - 1)] = 1  # a thin line too
	var reach := brush * GRID * Vector2(1.0, size.x / size.y)
	for gy in range(maxi(0, int(uv.y * GRID - reach.y)), mini(GRID, int(uv.y * GRID + reach.y) + 1)):
		for gx in range(maxi(0, int(uv.x * GRID - reach.x)), mini(GRID, int(uv.x * GRID + reach.x) + 1)):
			var cell := Vector2((gx + 0.5) / GRID, (gy + 0.5) / GRID)
			if ((cell - uv) * Vector2(1.0, size.y / size.x)).length() <= brush:
				_cells[gy * GRID + gx] = 1
	_dirty = true


func _paintable(uv: Vector2) -> bool:
	return not round or uv.distance_to(Vector2(0.5, 0.5)) <= 0.5


## How much of `rect` (in 0..1 coordinates; the whole patch by default) is painted, 0..1.
func coverage(rect := Rect2(0, 0, 1, 1)) -> float:
	var painted := 0
	var total := 0
	for gy in GRID:
		for gx in GRID:
			var cell := Vector2((gx + 0.5) / GRID, (gy + 0.5) / GRID)
			if rect.has_point(cell) and _paintable(cell):
				total += 1
				painted += _cells[gy * GRID + gx]
	return float(painted) / maxi(1, total)


## How much of the width of `rect` has something drawn in it, 0..1: a traced word is covered left to right, however
## shaky the line.
func columns(rect: Rect2) -> float:
	var marked := 0
	var total := 0
	for gx in GRID:
		var u := (gx + 0.5) / GRID
		if u < rect.position.x or u > rect.end.x:
			continue
		total += 1
		for gy in GRID:
			var v := (gy + 0.5) / GRID
			if v >= rect.position.y and v <= rect.end.y and _cells[gy * GRID + gx] == 1:
				marked += 1
				break
	return float(marked) / maxi(1, total)


## The middle of the emptiest part of the patch ("You missed a bit.").
func barest(blocks := 5) -> Vector2:
	var best := Vector2(0.5, 0.5)
	var least := 2.0
	for by in blocks:
		for bx in blocks:
			var rect := Rect2(float(bx) / blocks, float(by) / blocks, 1.0 / blocks, 1.0 / blocks)
			var mid := rect.get_center()
			if round and mid.distance_to(Vector2(0.5, 0.5)) > 0.4:
				continue
			var c := coverage(rect)
			if c < least:
				least = c
				best = mid
	return best


## A point of the patch, in the world.
func point(uv: Vector2) -> Vector3:
	return to_global(Vector3((uv.x - 0.5) * size.x, 0.004, (uv.y - 0.5) * size.y))
