class_name HedefSecici
## Nişanın hangi taşı gösterdiğini seçer. Eşit adaylarda küçük kimlik kazanır.
## Alan taşın kendisidir; yalnız tolerans kadar taşar.

const YON_KONISI := deg_to_rad(25.0)


static func noktadaki_tas(
	rota: RotaVerisi, nokta: Vector2, ayarlar: HareketAyarlari, tolerans: float, haric: int
) -> int:
	if not nokta.is_finite() or not is_finite(tolerans) or tolerans < 0.0:
		return -1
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
	var dx := maxf(absf(fark.x) - ayarlar.tas_yarim_genislik, 0.0)
	var dy := maxf(maxf(fark.y - ayarlar.tas_ust, -ayarlar.tas_alt - fark.y), 0.0)
	return sqrt(dx * dx + dy * dy)


## Kontrolcü için: verilen yöndeki, menzil içindeki en uygun taş.
static func yondeki_tas(
	rota: RotaVerisi, omuz: Vector2, yon: Vector2, menzil: float, haric: int
) -> int:
	# Sıfır nişan yönü, rastgele bir taş seçmek anlamına gelmez.
	if not (yon.is_finite() and omuz.is_finite() and is_finite(menzil)):
		return -1
	if yon.is_zero_approx() or menzil < 0.0:
		return -1
	var secilen := -1
	var en_iyi_yanal := tan(YON_KONISI)
	var en_iyi_ileri := 1.0
	var menzil_kare := menzil * menzil
	var birim := yon.normalized()
	for tas in rota.taslar.size():
		if tas == haric:
			continue
		var fark := rota.taslar[tas] - omuz
		if fark.length_squared() > menzil_kare:
			continue
		var ileri := birim.dot(fark)
		if ileri <= 0.0:
			continue
		# 25 derecelik ön konide tan(açı) monoton artar.
		# Çapraz çarpım ile oranları bölme yapmadan karşılaştır.
		# Kesin eşitlikte ilk (küçük kimlikli) aday korunur.
		var yanal := absf(birim.cross(fark))
		if yanal * en_iyi_ileri >= en_iyi_yanal * ileri:
			continue
		secilen = tas
		en_iyi_yanal = yanal
		en_iyi_ileri = ileri
		if yanal == 0.0:
			break
	return secilen
