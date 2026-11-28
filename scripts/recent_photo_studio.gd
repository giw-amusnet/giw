extends "res://scripts/portrait_studio.gd"
## Renders the photograph the family portrait becomes at the end (Story_Script.md, S16): a recent picture, seven
## people: Grandpa and Grandma, Dad and Mom, Daniel and Audrey, and Lily in front. Same studio, backdrop and light
## as the portrait (portrait_studio.gd); saved as assets/textures/family_portrait/family_recent.jpg.
## Run it windowed (it needs a GPU), it saves and quits:
##   godot --path . res://scenes/debug/recent_photo_studio.tscn

const DANIEL := "res://scenes/characters/daniel.tscn"
const AUDREY := "res://scenes/characters/audrey.tscn"
## name: [scene, position, where in the Idle clip they stand]. "Grandma", not "Eleanor": her hair is grey now.
const RECENT := {
	"Arthur": [Cast.ARTHUR, Vector3(-1.12, 0, -0.34), 2.1],
	"Grandma": [Cast.ELEANOR, Vector3(-0.68, 0, -0.2), 0.6],
	"Audrey": [AUDREY, Vector3(-0.24, 0, -0.1), 1.7],
	"Daniel": [DANIEL, Vector3(0.2, 0, -0.1), 0.9],
	"Claire": [Cast.CLAIRE, Vector3(0.76, 0, -0.14), 3.3],
	"Thomas": [Cast.THOMAS, Vector3(1.22, 0, -0.3), 1.35],
	"Lily": [Cast.LILY, Vector3(0.0, 0, 0.3), 0.2],
}


func _ready() -> void:
	_view.msaa_3d = Viewport.MSAA_4X
	_view.own_world_3d = true
	_view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_view.size = SIZE
	add_child(_view)
	_view.add_child(_world)
	_studio()
	for who: String in RECENT:
		var person := (load(RECENT[who][0]) as PackedScene).instantiate() as Node3D
		_world.add_child(person)
		person.position = RECENT[who][1]
		person.rotation.y = PI  # character scenes face -Z; the camera looks at them from +Z
		Cast.dress(person)
		var anim: AnimationPlayer = person.get_node("AnimationPlayer")
		anim.play(&"Idle")
		anim.seek(RECENT[who][2], true)
		anim.pause()
	_cam.fov = 30.0
	_cam.look_at_from_position(Vector3(0, 1.3, 5.0), Vector3(0, 1.02, 0))
	await _settle()
	_view.get_texture().get_image().save_jpg(OUT + "family_recent.jpg", 0.92)
	print("saved ", OUT, "family_recent.jpg")
	get_tree().quit()
