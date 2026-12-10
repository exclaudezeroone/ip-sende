class_name KatmanDugumu
extends Node3D
## Bir katmanın sahnesini okuyup çekirdeğin rota verisine çevirir.


func rota_verisi() -> RotaVerisi:
	var rota := RotaVerisi.new()
	for dugum in find_children("*", "Node3D", true, false):
		var yer := _duzlemdeki_yer(dugum as Node3D)
		if dugum is TasDugumu:
			rota.taslar.append(yer)
		elif dugum is SahanlikDugumu:
			var yari: float = (dugum as SahanlikDugumu).genislik * 0.5
			rota.sahanliklar.append(Sahanlik.new(yer.x - yari, yer.x + yari, yer.y))
	var baslangic := get_node("Baslangic") as Node3D
	rota.baslangic = _duzlemdeki_yer(baslangic)
	return rota


## Sahne ağacına eklenmeden de çalışsın diye dönüşümler elle birleştirilir.
func _duzlemdeki_yer(dugum: Node3D) -> Vector2:
	var donusum := dugum.transform
	var ust := dugum.get_parent()
	while ust != self:
		donusum = (ust as Node3D).transform * donusum
		ust = ust.get_parent()
	return Vector2(donusum.origin.x, donusum.origin.y)
