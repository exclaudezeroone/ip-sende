class_name HedefSecici
## Nişanın hangi taşı gösterdiğini seçer. Eşit adaylarda küçük kimlik kazanır.
## Alan taşın kendisidir; yalnız tolerans kadar taşar.

const YON_KONISI := deg_to_rad(25.0)


static func noktadaki_tas(
	rota: RotaVerisi, nokta: Vector2, ayarlar: HareketAyarlari, tolerans: float, haric: int
) -> int:
	var secilen := -1
	var en_yakin := INF
	for tas in rota.taslar.size():
		var uzaklik := tasa_uzaklik(nokta - rota.taslar[tas], ayarlar)
		if tas != haric and uzaklik <= tolerans and uzaklik < en_yakin:
			secilen = tas
			en_yakin = uzaklik
	return secilen


## Tutulan noktaya göre verilen yerin taşın biçimine uzaklığı; üstündeyse sıfır.
static func tasa_uzaklik(fark: Vector2, ayarlar: HareketAyarlari) -> float:
	var yarim := ayarlar.tas_yarim_genislik
	var en_yakin := Vector2(
		clampf(fark.x, -yarim, yarim), clampf(fark.y, -ayarlar.tas_alt, ayarlar.tas_ust)
	)
	return fark.distance_to(en_yakin)


## Kontrolcü için: verilen yöndeki, menzil içindeki en uygun taş.
static func yondeki_tas(
	rota: RotaVerisi, omuz: Vector2, yon: Vector2, menzil: float, haric: int
) -> int:
	var secilen := -1
	var en_iyi_aci := YON_KONISI
	for tas in rota.taslar.size():
		var fark := rota.taslar[tas] - omuz
		var aci := absf(yon.angle_to(fark))
		if tas != haric and fark.length() <= menzil and aci < en_iyi_aci:
			secilen = tas
			en_iyi_aci = aci
	return secilen
