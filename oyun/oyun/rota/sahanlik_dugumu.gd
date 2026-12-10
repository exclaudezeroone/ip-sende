@tool
class_name SahanlikDugumu
extends Node3D
## Üstünde durulan çıkıntı. Kökü üst yüzün ortasıdır.

const KALINLIK := 0.35
const DERINLIK := 0.9
const TAS_RENGI := Color("734553")

@export var genislik := 4.0:
	set(deger):
		genislik = deger
		_kur()


func _ready() -> void:
	_kur()


func _kur() -> void:
	var yuz := get_node_or_null("Yuz") as MeshInstance3D
	if yuz == null:
		return
	var kutu := BoxMesh.new()
	kutu.size = Vector3(genislik, KALINLIK, DERINLIK)
	var malzeme := StandardMaterial3D.new()
	malzeme.albedo_color = TAS_RENGI
	kutu.material = malzeme
	yuz.mesh = kutu
	yuz.position = Vector3(0.0, -KALINLIK * 0.5, DERINLIK * 0.5)
