class_name Yorunge
## Sıçrama yayı. Nişan önizlemesi ve benzetim aynı hesabı kullanır.

const ADIM := 1.0 / 60.0
## Oynanış düzleminde y yukarı artar (Vector2.UP ekran içindir, aşağıyı gösterir).
const YUKARI := Vector2(0.0, 1.0)


static func baslangic_hizi(
	yon: Vector2, guc_orani: float, yerden: bool, ayarlar: HareketAyarlari
) -> Vector2:
	var birim := yon.normalized() if not yon.is_zero_approx() else YUKARI
	var en_az_dikey := clampf(ayarlar.yerden_en_az_dikey, 0.0, 1.0)
	if yerden and birim.y < en_az_dikey:
		birim = _yerden_yon(birim, en_az_dikey, ayarlar.yerden_yon_gecis_payi)
	var guc := clampf(guc_orani, 0.0, 1.0)
	# Kübik eğri, kısa ve tam güçlü sıçramalarda hassasiyeti artırır.
	# Doğrusal bileşen sayesinde orta güçte kontrol tepkisi korunur.
	var yumusak := guc * guc * (3.0 - 2.0 * guc)
	guc = lerpf(guc, yumusak, clampf(ayarlar.guc_yumusatma, 0.0, 1.0))
	return birim * lerpf(ayarlar.en_az_hiz, ayarlar.en_cok_hiz, guc)


static func hizi_ilerlet(hiz: Vector2, ayarlar: HareketAyarlari) -> Vector2:
	# Sabit adımlı, kararlı örtük sönüm; hızın işaretini tersine çevirmez.
	# Yalnız yatay bileşen: dikey balistik ve sahanlık hesabı korunur.
	var direnc := maxf(ayarlar.yatay_hava_direnci, 0.0)
	return Vector2(hiz.x / (1.0 + direnc * ADIM), hiz.y - ayarlar.yercekimi * ADIM)


## Duvara yandan çarpan yatay, alttan çarpan dikey hızını kaybeder.
## Üstten gelen iniş sahanlık olarak ayrıca ele alınır.
static func hareket_et(konum: Vector2, hiz: Vector2, rota: RotaVerisi) -> PackedVector2Array:
	var yeni := konum + hiz * ADIM
	var sonuc_hizi := hiz
	for duvar in rota.duvarlar:
		var icinde_x := yeni.x > duvar.position.x and yeni.x < duvar.end.x
		var icinde_y := yeni.y > duvar.position.y and yeni.y < duvar.end.y
		if not (icinde_x and icinde_y):
			continue
		if konum.x <= duvar.position.x or konum.x >= duvar.end.x:
			yeni.x = duvar.position.x if konum.x <= duvar.position.x else duvar.end.x
			sonuc_hizi.x = 0.0
		elif konum.y <= duvar.position.y:
			yeni.y = duvar.position.y
			sonuc_hizi.y = 0.0
	return PackedVector2Array([yeni, sonuc_hizi])


## Bırakılırsa gövdenin izleyeceği noktalar; ilk sahanlıkta biter.
static func yol(
	konum: Vector2, hiz: Vector2, ayarlar: HareketAyarlari, rota: RotaVerisi, en_cok_adim: int
) -> PackedVector2Array:
	var noktalar := PackedVector2Array([konum])
	for i in maxi(en_cok_adim, 0):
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


## Tam aşağı çevresinde sağ/sol sıçrama arasında aniden yön değiştirme.
## Yalnız yasak açı bölgesini düzenler; hız büyüklüğü her zaman korunur.
static func _yerden_yon(birim: Vector2, en_az_dikey: float, gecis: float) -> Vector2:
	var x := absf(birim.x)
	if is_zero_approx(x):
		return YUKARI
	var yatay := sqrt(maxf(0.0, 1.0 - en_az_dikey * en_az_dikey))
	# Geçiş bölgesini izin verilen açı sınırından uzak tut.
	var pay := minf(clampf(gecis, 0.0, 0.5), yatay)
	if birim.y < 0.0 and pay > 0.0 and x < pay:
		var t := x / pay
		var agirlik := t * t * (3.0 - 2.0 * t)
		# Açı uzayında geçiş: yatay ve dikey bileşenler birlikte değişir.
		var aci := acos(en_az_dikey) * agirlik
		return Vector2(signf(birim.x) * sin(aci), cos(aci))
	return Vector2(signf(birim.x) * yatay, en_az_dikey)
