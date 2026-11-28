class_name Cast
extends RefCounted
## Who plays whom (Story_Outline.md, "Cast"), and small changes to a character model for a role.
## Daniel is the heir; Danny, Daniel at eight, is Ansel's model; Grandma (Eleanor) the grandmother; Grandpa (Arthur)
## the ferryman without his cap; Mom (Claire) Sive; Dad (Thomas) Tovin; the girl Lily.

const ELEANOR := "res://scenes/characters/grandmother.tscn"
const ARTHUR := "res://scenes/characters/ferryman.tscn"
const CLAIRE := "res://scenes/characters/sive_venn.tscn"
const THOMAS := "res://scenes/characters/tovin_pell.tscn"
const DANNY := "res://scenes/characters/ansel.tscn"
const LILY := "res://scenes/characters/lily.tscn"
## Maggie, Eleanor's late sister, only in a photograph.
const MAGGIE := "res://scenes/characters/senna_venn.tscn"

## Hair darker than the grandmother model's grey: Eleanor at fifty-three, in 2001 and in the family portrait.
const YOUNGER_HAIR := Color(0.5, 0.38, 0.29)


## Hides the parts a role doesn't wear: Ansel's paper hat, the ferryman's cap. (Sive keeps her headscarf: there's
## no hair under it.)
static func dress(person: Node) -> void:
	for part in ["Ansel_paperhat_export", "Ferryman_cap_export"]:
		var n := person.find_child(part, true, false) as Node3D
		if n:
			n.visible = false


## Eleanor in 2001: her hair not yet grey.
static func younger(eleanor: Node) -> void:
	var hair := eleanor.find_child("Grandmother_short03_export", true, false) as MeshInstance3D
	if hair == null:
		return
	for s in hair.mesh.get_surface_count():
		var m := hair.mesh.surface_get_material(s)
		if m is BaseMaterial3D:
			var dark := (m as BaseMaterial3D).duplicate() as BaseMaterial3D
			dark.albedo_color = dark.albedo_color * YOUNGER_HAIR
			hair.set_surface_override_material(s, dark)
