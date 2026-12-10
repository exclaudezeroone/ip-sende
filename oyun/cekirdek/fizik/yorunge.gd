class_name Yorunge
## Sıçrama yayı. Nişan önizlemesi ve benzetim aynı hesabı kullanır.

const ADIM := 1.0 / 60.0
## Oynanış düzleminde y yukarı artar (Vector2.UP ekran içindir, aşağıyı gösterir).
const YUKARI := Vector2(0.0, 1.0)


static func baslangic_hizi(
	yon: Vector2, guc_orani: float, yerden: bool, ayarlar: HareketAyarlari
) -> Vector2:
	var birim := yon.normalized() if not yon.is_zero_approx() else YUKARI
	if yerden and birim.y < ayarlar.yerden_en_az_dikey:
		var yatay := sqrt(1.0 - ayarlar.yerden_en_az_dikey * ayarlar.yerden_en_az_dikey)
		birim = Vector2(signf(birim.x) * yatay, ayarlar.yerden_en_az_dikey)
	return birim * lerpf(ayarlar.en_az_hiz, ayarlar.en_cok_hiz, clampf(guc_orani, 0.0, 1.0))


static func hizi_ilerlet(hiz: Vector2, ayarlar: HareketAyarlari) -> Vector2:
	return Vector2(hiz.x, hiz.y - ayarlar.yercekimi * ADIM)


## Duvar yanlarına çarpan gövde yatay hızını kaybeder.
static func hareket_et(konum: Vector2, hiz: Vector2, rota: RotaVerisi) -> PackedVector2Array:
	var yeni := konum + hiz * ADIM
	var sonuc_hizi := hiz
	if yeni.x < rota.sol_sinir or yeni.x > rota.sag_sinir:
		yeni.x = clampf(yeni.x, rota.sol_sinir, rota.sag_sinir)
		sonuc_hizi.x = 0.0
	return PackedVector2Array([yeni, sonuc_hizi])


## Bırakılırsa gövdenin izleyeceği noktalar; ilk sahanlıkta biter.
static func yol(
	konum: Vector2, hiz: Vector2, ayarlar: HareketAyarlari, rota: RotaVerisi, en_cok_adim: int
) -> PackedVector2Array:
	var noktalar := PackedVector2Array([konum])
	for i in en_cok_adim:
		hiz = hizi_ilerlet(hiz, ayarlar)
		var sonuc := hareket_et(konum, hiz, rota)
		var yeni := sonuc[0]
		hiz = sonuc[1]
		var sahanlik := rota.inilen_sahanlik(konum, yeni, ayarlar.yari_boy)
		if sahanlik != null:
			noktalar.append(Vector2(yeni.x, sahanlik.ust + ayarlar.yari_boy))
			break
		konum = yeni
		noktalar.append(konum)
	return noktalar
