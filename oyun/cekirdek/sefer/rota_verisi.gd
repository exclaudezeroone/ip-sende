class_name RotaVerisi
extends RefCounted
## Bir rotanın oynanışa giren verisi. Taşın kimliği dizideki sırasıdır.

var taslar := PackedVector2Array()
var sahanliklar: Array[Sahanlik] = []
var baslangic := Vector2.ZERO
## Kamptaki makaranın yeri ve ipin takılabildiği halkalar.
var makara := Vector2.ZERO
var halkalar := PackedVector2Array()
## Gövde merkezinin giremeyeceği alanlar. Yatayda başka sınır yoktur.
var engeller: Array[Rect2] = []


## Ayaklar bu adımda bir sahanlığın üstünden geçiyorsa onu verir.
func inilen_sahanlik(onceki: Vector2, yeni: Vector2, yari_boy: float) -> Sahanlik:
	if yeni.y > onceki.y:
		return null
	var onceki_ayak := onceki.y - yari_boy
	var yeni_ayak := yeni.y - yari_boy
	for sahanlik in sahanliklar:
		var geciyor := onceki_ayak >= sahanlik.ust and yeni_ayak <= sahanlik.ust
		if geciyor and yeni.x >= sahanlik.sol and yeni.x <= sahanlik.sag:
			return sahanlik
	return null
