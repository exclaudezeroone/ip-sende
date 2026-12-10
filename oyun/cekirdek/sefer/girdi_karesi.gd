class_name GirdiKaresi
extends RefCounted
## Bir fizik adımının girdisi. Fare, kontrolcü, kayıt ve ağ aynı biçimi üretir.

var nisan := Vector2.ZERO
## Nişanın taş sayılacağı ek pay (metre).
var tolerans := 0.0
var basildi := false
var birakildi := false
var iptal := false
## Yakındaki halkaya ipi tak.
var etkilesim := false
## Makara kolunun istenen durumu: -1 istek yok, 0 ver, 1 fren.
var fren_hedefi := -1
