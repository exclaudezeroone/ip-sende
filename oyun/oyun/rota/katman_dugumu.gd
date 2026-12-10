class_name KatmanDugumu
extends Node3D
## Bir katmanın sahnesini okuyup çekirdeğin rota verisine çevirir.


func rota_verisi(ayarlar: HareketAyarlari) -> RotaVerisi:
	var rota := RotaVerisi.new()
	for dugum in find_children("*", "Node3D", true, false):
		var yer := _duzlemdeki_yer(dugum as Node3D)
		if dugum is TasDugumu:
			rota.taslar.append(yer)
		elif dugum is SahanlikDugumu:
			var yari: float = (dugum as SahanlikDugumu).genislik * 0.5
			rota.sahanliklar.append(Sahanlik.new(yer.x - yari, yer.x + yari, yer.y))
		elif dugum is DuvarDugumu:
			_duvar_ekle(rota, yer, (dugum as DuvarDugumu).boyut, ayarlar)
	var baslangic := get_node("Baslangic") as Node3D
	rota.baslangic = _duzlemdeki_yer(baslangic)
	return rota


## Duvar, gövde payı kadar büyütülmüş engel ve üstünde durulan bir yüzdür.
func _duvar_ekle(
	rota: RotaVerisi, taban: Vector2, boyut: Vector2, ayarlar: HareketAyarlari
) -> void:
	var sol := taban.x - boyut.x * 0.5 - ayarlar.yari_en
	var sag := taban.x + boyut.x * 0.5 + ayarlar.yari_en
	var alt := taban.y - ayarlar.yari_boy
	var ust := taban.y + boyut.y
	rota.duvarlar.append(Rect2(sol, alt, sag - sol, ust + ayarlar.yari_boy - alt))
	rota.sahanliklar.append(Sahanlik.new(sol, sag, ust))


## Sahne ağacına eklenmeden de çalışsın diye dönüşümler elle birleştirilir.
func _duzlemdeki_yer(dugum: Node3D) -> Vector2:
	var donusum := dugum.transform
	var ust := dugum.get_parent()
	while ust != self:
		donusum = (ust as Node3D).transform * donusum
		ust = ust.get_parent()
	return Vector2(donusum.origin.x, donusum.origin.y)
