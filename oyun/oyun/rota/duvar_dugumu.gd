@tool
class_name DuvarDugumu
extends Node3D
## Yanlardan sınırlayan kaya kütlesi. Kökü alt yüzünün ortasıdır.

const DERINLIK := 0.9
const KAYA_RENGI := Color("202b42")

@export var boyut := Vector2(4.0, 8.0):
	set(deger):
		boyut = deger
		_kur()


func _ready() -> void:
	_kur()


func _kur() -> void:
	var yuz := get_node_or_null("Yuz") as MeshInstance3D
	if yuz == null:
		return
	var kutu := BoxMesh.new()
	kutu.size = Vector3(boyut.x, boyut.y, DERINLIK)
	var malzeme := StandardMaterial3D.new()
	malzeme.albedo_color = KAYA_RENGI
	kutu.material = malzeme
	yuz.mesh = kutu
	yuz.position = Vector3(0.0, boyut.y * 0.5, DERINLIK * 0.5)
