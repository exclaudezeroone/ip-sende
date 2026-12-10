@tool
class_name HalkaDugumu
extends Node3D
## İpin takılabildiği normal emniyet halkası. Kökü ipin geçtiği yerdir.

const MODEL := preload("res://varliklar/modeller/halka.glb")


func _ready() -> void:
	DuzBoya.golgeli_ekle(self, MODEL)
