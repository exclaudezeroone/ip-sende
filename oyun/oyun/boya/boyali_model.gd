@tool
class_name BoyaliModel
extends Node3D
## Sahneye yerleştirilen, düz boyalı tek model.

@export var model: PackedScene


func _ready() -> void:
	if model != null:
		add_child(DuzBoya.model(model))
