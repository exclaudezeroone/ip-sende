@tool
class_name TasDugumu
extends Node3D
## Rotaya elle yerleştirilen tutamak. Kökü elin tuttuğu noktadır.

const MODEL := preload("res://varliklar/modeller/tas.glb")
## Görünen yüzün derinliği; nişan bu düzlemde hesaplanır.
const ON_YUZ := 0.38


func _ready() -> void:
	DuzBoya.golgeli_ekle(self, MODEL)
