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
			var genislik := (dugum as SahanlikDugumu).genislik
			var kalinlik := SahanlikDugumu.KALINLIK
			var taban := yer - Vector2(0.0, kalinlik)
			_engel_ekle(rota, taban, Vector2(genislik, kalinlik), ayarlar.yari_en, ayarlar)
		elif dugum is HalkaDugumu:
			rota.halkalar.append(yer)
		elif dugum is DuvarDugumu:
			var boyut := (dugum as DuvarDugumu).boyut
			_engel_ekle(rota, yer, boyut, ayarlar.duvar_payi, ayarlar)
	var baslangic := get_node("Baslangic") as Node3D
	rota.baslangic = _duzlemdeki_yer(baslangic)
	rota.makara = _duzlemdeki_yer(get_node("Makara") as Node3D)
	return rota


## Katı cisim: gövde payı kadar büyütülmüş engel ve üstünde durulan yüzü.
func _engel_ekle(
	rota: RotaVerisi, taban: Vector2, boyut: Vector2, yan_pay: float, ayarlar: HareketAyarlari
) -> void:
	var sol := taban.x - boyut.x * 0.5 - yan_pay
	var sag := taban.x + boyut.x * 0.5 + yan_pay
	var alt := taban.y - ayarlar.yari_boy
	var ust := taban.y + boyut.y
	rota.engeller.append(Rect2(sol, alt, sag - sol, ust + ayarlar.yari_boy - alt))
	rota.sahanliklar.append(Sahanlik.new(sol, sag, ust))


## Sahne ağacına eklenmeden de çalışsın diye dönüşümler elle birleştirilir.
func _duzlemdeki_yer(dugum: Node3D) -> Vector2:
	var donusum := dugum.transform
	var ust := dugum.get_parent()
	while ust != self:
		donusum = (ust as Node3D).transform * donusum
		ust = ust.get_parent()
	return Vector2(donusum.origin.x, donusum.origin.y)
