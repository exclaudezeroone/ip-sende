extends TestKumesi

const KATMAN := preload("res://rota_verisi/katman_01/katman_01.tscn")
## Buz aralığının iki yanındaki taşlar.
const ARALIK_ONCESI := 3
const ARALIK_SONRASI := 4


func _rota() -> RotaVerisi:
	var katman := KATMAN.instantiate() as KatmanDugumu
	var rota := katman.rota_verisi(RotaTarayici.AYARLAR)
	katman.free()
	return rota


func test_ilk_tas_baslangictan_tek_tutusla_alinir() -> void:
	var b := RotaTarayici.hazirla(_rota(), -1)
	dogru_mu(b.el_yetisir(0), "ilk taş yerden tutulmalı")


func test_buz_oncesi_yakin_taslar_elle_gecilir() -> void:
	var rota := _rota()
	for tas in ARALIK_ONCESI:
		var b := RotaTarayici.hazirla(rota, tas)
		dogru_mu(b.el_yetisir(tas + 1), "%d. taştan sonrakine el yetişmiyor" % tas)


func test_sirali_taslar_tutusla_ya_da_sicramayla_gecilir() -> void:
	var rota := _rota()
	for tas in rota.taslar.size() - 1:
		var b := RotaTarayici.hazirla(rota, tas)
		if b.el_yetisir(tas + 1):
			continue
		var ulasilan := RotaTarayici.sicramayla_ulasilanlar(rota, tas)
		dogru_mu(ulasilan.has(tas + 1), "%d. taştan sonrakine geçilemiyor" % tas)


func test_hicbir_asilis_engelin_icinde_degil() -> void:
	var rota := _rota()
	for tas in rota.taslar.size():
		var yer := RotaTarayici.hazirla(rota, tas).konum
		for engel in rota.engeller:
			dogru_mu(not engel.has_point(yer), "%d. taş engele gömülü" % tas)


func test_sahanligin_icinden_gecilmez() -> void:
	var rota := _rota()
	var b := RotaTarayici.hazirla(rota, -1)
	b.konum = Vector2(2.4, b.ayarlar.yari_boy)
	var hiz := Vector2(0.0, b.ayarlar.en_cok_hiz)
	var yol := Yorunge.yol(b.konum, hiz, b.ayarlar, rota, 120)
	var bas := 0.0
	for nokta in yol:
		bas = maxf(bas, nokta.y + b.ayarlar.yari_boy)
	var alt_yuz := 3.0 - SahanlikDugumu.KALINLIK
	dogru_mu(bas <= alt_yuz + 0.001, "baş sahanlığın altında kalmalı: %s" % bas)


func test_son_tastan_ust_sahanliga_cikilir() -> void:
	var rota := _rota()
	var b := RotaTarayici.hazirla(rota, rota.taslar.size() - 1)
	var ust: float = 11.1 + b.ayarlar.yari_boy
	var inis := 0
	for a in RotaTarayici.ACI_SAYISI:
		var yon := Vector2.from_angle(TAU * a / RotaTarayici.ACI_SAYISI)
		for guc in 16:
			var hiz := Yorunge.baslangic_hizi(yon, guc / 15.0, false, b.ayarlar)
			var yol := Yorunge.yol(b.konum, hiz, b.ayarlar, rota, 200)
			if is_equal_approx(yol[yol.size() - 1].y, ust):
				inis += 1
	dogru_mu(inis >= 10, "üst sahanlığa iniş hoşgörülü olmalı: %d" % inis)


func test_buz_araligi_sicrama_ister() -> void:
	var rota := _rota()
	var b := RotaTarayici.hazirla(rota, ARALIK_ONCESI)
	dogru_mu(not b.el_yetisir(ARALIK_SONRASI), "aralık elle geçilmemeli")
	var ulasilan := RotaTarayici.sicramayla_ulasilanlar(rota, ARALIK_ONCESI)
	dogru_mu(ulasilan.get(ARALIK_SONRASI, 0) >= 10, "ilk aralık hoşgörülü olmalı")
