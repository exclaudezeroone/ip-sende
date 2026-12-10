class_name Sahanlik
extends RefCounted
## Üstünde durulan yatay çıkıntı.

var sol: float
var sag: float
var ust: float


func _init(sol_ucu: float, sag_ucu: float, ust_yuzu: float) -> void:
	sol = sol_ucu
	sag = sag_ucu
	ust = ust_yuzu
