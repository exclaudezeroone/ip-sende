@tool
class_name BuzDugumu
extends MeshInstance3D
## Düz, tutamaksız yüz. Yalnız görünüştür: buzda taş yoktur.

const KALINLIK := 0.08
const RENK := Color("a4d7ea")

@export var boyut := Vector2(2.0, 3.0):
	set(deger):
		boyut = deger
		_kur()


func _ready() -> void:
	_kur()


func _kur() -> void:
	var kutu := BoxMesh.new()
	kutu.size = Vector3(boyut.x, boyut.y, KALINLIK)
	var malzeme := StandardMaterial3D.new()
	malzeme.albedo_color = RENK
	malzeme.roughness = 0.2
	kutu.material = malzeme
	mesh = kutu
