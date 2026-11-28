@tool
extends Node3D
## Finishes and furnishes one fresh house instance.

const BATHROOM := preload("res://scripts/restored_bathroom.gd")

@export var paintings: Dictionary[NodePath, Texture2D]


func apply_to(house: Node3D) -> void:
	BATHROOM.apply(house)

	for path in [
		"Neglect", "Upstairs/Neglect", "Basement/Neglect", "LivingRoom/MantelCrack",
		"Bedroom/Furniture/CSGBox3D",
		"Study/cardboard_box_01", "Study/cardboard_box_02", "Study/cardboard_box_03",
		"Upstairs/BoxRoom/Pictures",
	]:
		house.get_node(path).free()

	var chair: Node3D = house.get_node("Kitchen/painted_wooden_chair_03")
	chair.transform = Transform3D(Basis.IDENTITY, Vector3(3.9, 0, 2.05))
	var print_by_desk: Node3D = house.get_node("Study/Pictures/LeaningPicture")
	print_by_desk.position = Vector3(-6.87, 1.55, -0.95)
	print_by_desk.rotation = Vector3(0, PI / 2, 0)
	house.get_node("Hallway/Pictures/HallPicture4").rotation = Vector3(0, -PI / 2, 0)

	var art: Node3D = house.get_node("LivingRoom/Pictures/LivingPicture")
	art.position = Vector3(-1.641, 1.68, 4.65)
	var frame: MeshInstance3D = art.get_node("Frame")
	var frame_box := frame.mesh.duplicate() as BoxMesh
	frame_box.size = Vector3(1.36, 0.98, 0.055)
	frame.mesh = frame_box
	var face: MeshInstance3D = art.get_node("Photo")
	var face_box := face.mesh.duplicate() as BoxMesh
	face_box.size = Vector3(1.28, 0.894, 0.019)
	face.mesh = face_box
	face.position.z = 0.032

	var mount := StandardMaterial3D.new()
	mount.albedo_color = Color("#dbd1b8")
	mount.roughness = 0.98
	var gilt := mount.duplicate() as StandardMaterial3D
	gilt.albedo_color = Color("#755032")
	for path: NodePath in paintings:
		var photo: MeshInstance3D = house.get_node(path).get_node("Photo")
		var box_size := photo.get_aabb().size
		photo.material_override = gilt if photo == face else mount
		var texture := paintings[path]
		var paper := StandardMaterial3D.new()
		paper.albedo_texture = texture
		paper.roughness = 0.94
		var print_mesh := QuadMesh.new()
		var pixels := texture.get_size()
		print_mesh.size = pixels * minf(box_size.x / pixels.x, box_size.y / pixels.y) * 0.96
		print_mesh.material = paper
		var artwork := MeshInstance3D.new()
		artwork.name = "FramedPrint"
		artwork.mesh = print_mesh
		artwork.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		artwork.position.z = box_size.z * 0.5 + 0.001
		photo.add_child(artwork)
