@tool
class_name SahanlikDugumu
extends Node3D
## Üstünde durulan çıkıntı. Kökü üst yüzün ortasıdır.

const MODEL := preload("res://varliklar/modeller/raf_dilimi.glb")
const KALINLIK := 0.35

@export var genislik := 4.0:
	set(deger):
		genislik = deger
		if is_node_ready():
			_kur()


func _ready() -> void:
	_kur()


## Bir metrelik dilimler yan yana dizilir.
func _kur() -> void:
	for eski in get_children():
		eski.free()
	var adet := maxi(roundi(genislik), 1)
	var en := genislik / adet
	var olcek := Basis.from_scale(Vector3(en, 1.0, 1.0))
	for i in adet:
		var yer := Vector3(-genislik * 0.5 + en * (i + 0.5), 0.0, 0.0)
		DuzBoya.golgeli_ekle(self, MODEL, Transform3D(olcek, yer))
