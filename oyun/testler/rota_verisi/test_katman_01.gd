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


func test_hicbir_asilis_duvarin_icinde_degil() -> void:
	var rota := _rota()
	for tas in rota.taslar.size():
		var yer := RotaTarayici.hazirla(rota, tas).konum
		for duvar in rota.duvarlar:
			dogru_mu(not duvar.has_point(yer), "%d. taş duvara gömülü" % tas)


func test_buz_araligi_sicrama_ister() -> void:
	var rota := _rota()
	var b := RotaTarayici.hazirla(rota, ARALIK_ONCESI)
	dogru_mu(not b.el_yetisir(ARALIK_SONRASI), "aralık elle geçilmemeli")
	var ulasilan := RotaTarayici.sicramayla_ulasilanlar(rota, ARALIK_ONCESI)
	dogru_mu(ulasilan.get(ARALIK_SONRASI, 0) >= 10, "ilk aralık hoşgörülü olmalı")
