class_name Cast
extends RefCounted
## Who plays whom (Story_Outline.md, "Cast"), and small changes to a character model for a role.
## Daniel is the heir; Danny, Daniel at eight, is Ansel's model with his dad's short brown hair; Grandma (Eleanor)
## the grandmother; Grandpa (Arthur) the ferryman without his cap; Mom (Claire) Sive; Dad (Thomas) Bram; the girl
## Lily.

const ELEANOR := "res://scenes/characters/grandmother.tscn"
const ARTHUR := "res://scenes/characters/ferryman.tscn"
const CLAIRE := "res://scenes/characters/sive_venn.tscn"
const THOMAS := "res://scenes/characters/bram_venn.tscn"
const DANNY := "res://scenes/characters/ansel.tscn"
const LILY := "res://scenes/characters/lily.tscn"
## Maggie, Eleanor's late sister, only in a photograph.
const MAGGIE := "res://scenes/characters/senna_venn.tscn"

## Hair darker than the grandmother model's grey: Eleanor at fifty-three, in 2001 and in the family portrait.
const YOUNGER_HAIR := Color(0.5, 0.38, 0.29)
## Danny wears Thomas's haircut (Bram's short02) in place of Ansel's curls, fitted to a child's head.
const DANNY_HAIR := "res://assets/models/characters/bram_venn/bram_venn.glb"
const DANNY_HAIR_MESH := "Bram_short02_export"
const DANNY_HAIR_DONOR_BODY := "Bram_export"
## Hair a touch larger than the skull it's fitted to, so the scalp doesn't show through.
const HAIR_FIT := 1.04
## How much of the head, from the crown down towards the head bone, counts as the cranium the hair is fitted to.
const CRANIUM := 0.45


## Hides the parts a role doesn't wear (Ansel's paper hat, the ferryman's cap) and gives Danny his hair. (Sive
## keeps her headscarf: there's no hair under it.)
static func dress(person: Node) -> void:
	for part in ["Ansel_paperhat_export", "Ferryman_cap_export"]:
		var n := person.find_child(part, true, false) as Node3D
		if n:
			n.visible = false
	var curls := person.find_child("Ansel_afro01_export", true, false) as MeshInstance3D
	if curls and curls.visible:
		curls.visible = false
		var body := person.find_child("Ansel_export", true, false) as MeshInstance3D
		_give_hair(curls.get_parent() as Skeleton3D, body, DANNY_HAIR, DANNY_HAIR_MESH, DANNY_HAIR_DONOR_BODY)


## Puts another model's hair on this skeleton's head. The rigs' bones don't line up, so the hair isn't skinned: it
## is fitted at rest (the donor's skull, above its head bone, scaled and moved onto this one's) and then rides the
## head bone rigidly, which is all short hair needs.
static func _give_hair(sk: Skeleton3D, body: MeshInstance3D, model: String, hair_name: String, donor_body: String) -> void:
	var donor := (load(model) as PackedScene).instantiate()
	var src := donor.find_child(hair_name, true, false) as MeshInstance3D
	var donor_sk := src.get_parent() as Skeleton3D
	var from := _skull(donor_sk, donor.find_child(donor_body, true, false) as MeshInstance3D)
	var to := _skull(sk, body)
	var s := (to.size.x / from.size.x + to.size.z / from.size.z) * 0.5 * HAIR_FIT
	# donor skeleton space -> this skeleton's space: skull centres together, tops level
	var from_anchor := Vector3(from.get_center().x, from.end.y, from.get_center().z)
	var to_anchor := Vector3(to.get_center().x, to.end.y, to.get_center().z)
	var fit := Transform3D(Basis.from_scale(Vector3.ONE * s), to_anchor - from_anchor * s)
	# the body is skinned to its bind poses, not the (retargeted) skeleton's rest: ride the head as its vertices do
	var bind := Transform3D.IDENTITY
	for i in body.skin.get_bind_count():
		if body.skin.get_bind_name(i) == &"Head":
			bind = body.skin.get_bind_pose(i)
	var ride := BoneAttachment3D.new()
	ride.name = "HairOnHead"
	ride.bone_name = "Head"
	sk.add_child(ride)
	var hair := MeshInstance3D.new()
	hair.name = "Hair"
	hair.mesh = src.mesh
	ride.add_child(hair)
	hair.transform = bind * fit * src.transform
	donor.free()


## The box round the top of a body's skull at rest, in its skeleton's space: the vertices in the top part of the head
## (above the brow), so the face doesn't pull the box forward.
static func _skull(sk: Skeleton3D, body: MeshInstance3D) -> AABB:
	var head_y := sk.get_bone_global_rest(sk.find_bone("Head")).origin.y
	var verts: PackedVector3Array = body.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	var top := head_y
	for v in verts:
		top = maxf(top, (body.transform * v).y)
	var brow := top - (top - head_y) * CRANIUM
	var box := AABB()
	var first := true
	for v in verts:
		var p := body.transform * v
		if p.y < brow:
			continue
		if first:
			box = AABB(p, Vector3.ZERO)
			first = false
		else:
			box = box.expand(p)
	return box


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
