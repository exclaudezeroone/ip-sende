class_name HedefSecici
## Nişanın hangi taşı gösterdiğini seçer. Eşit adaylarda küçük kimlik kazanır.

const YON_KONISI := deg_to_rad(25.0)


static func noktadaki_tas(rota: RotaVerisi, nokta: Vector2, yaricap: float, haric: int) -> int:
	var secilen := -1
	var en_yakin := yaricap
	for tas in rota.taslar.size():
		var uzaklik := nokta.distance_to(rota.taslar[tas])
		if tas != haric and uzaklik <= en_yakin and (secilen == -1 or uzaklik < en_yakin):
			secilen = tas
			en_yakin = uzaklik
	return secilen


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
