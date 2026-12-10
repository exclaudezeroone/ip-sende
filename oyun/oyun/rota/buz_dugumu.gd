@tool
class_name BuzDugumu
extends Node3D
## Düz, tutamaksız yüz. Yalnız görünüştür: buzda taş yoktur.

const MODEL := preload("res://varliklar/modeller/buz.glb")

@export var boyut := Vector2(2.0, 3.0):
	set(deger):
		boyut = deger
		if is_node_ready():
			_kur()


func _ready() -> void:
	_kur()


func _kur() -> void:
	for eski in get_children():
		eski.free()
	var yuz := DuzBoya.model(MODEL)
	yuz.scale = Vector3(boyut.x, boyut.y, 1.0)
	add_child(yuz)
