@tool
extends Node3D

const FLOWER_MATERIAL := preload("res://assets/models/daylight_garden/nature_flower_material.res")


func _ready() -> void:
	var petals := FLOWER_MATERIAL.duplicate() as StandardMaterial3D
	petals.backlight_enabled = true
	petals.backlight = Color(0.49, 0.45, 0.41)
	for bed in [$LeftBed, $RightBed]:
		for plant in bed.get_children():
			if plant is MeshInstance3D and plant.get_active_material(0) == FLOWER_MATERIAL:
				plant.material_override = petals
