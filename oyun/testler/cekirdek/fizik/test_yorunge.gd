extends TestKumesi

const AYARLAR := preload("res://cekirdek/fizik/hareket_ayarlari.tres")


func test_guc_hizi_sinirlar_arasinda() -> void:
	var az := Yorunge.baslangic_hizi(Yorunge.YUKARI, 0.0, false, AYARLAR)
	var cok := Yorunge.baslangic_hizi(Yorunge.YUKARI, 3.0, false, AYARLAR)
	esit_mi(az.y, AYARLAR.en_az_hiz, "en az güç")
	esit_mi(cok.y, AYARLAR.en_cok_hiz, "güç dolunca sabit")


func test_yerden_asagi_sicranmaz() -> void:
	var hiz := Yorunge.baslangic_hizi(Vector2(1.0, -1.0), 1.0, true, AYARLAR)
	dogru_mu(hiz.y > 0.0, "yerden yön yukarı bakmalı")
	dogru_mu(hiz.x > 0.0, "yatay yön korunmalı")


func test_guc_egrisi_hep_artar() -> void:
	var onceki := 0.0
	for adim in AYARLAR.tam_guc_adimi + 1:
		var oran := float(adim) / AYARLAR.tam_guc_adimi
		var hiz := Yorunge.baslangic_hizi(Yorunge.YUKARI, oran, false, AYARLAR).length()
		dogru_mu(hiz > onceki, "%d. adımda hız artmalı" % adim)
		onceki = hiz


func test_yerden_asagi_nisanda_yon_sicramadan_doner() -> void:
	var onceki := Vector2.ZERO
	for i in range(-90, 91):
		var yon := Vector2(i * 0.01, -1.0)
		var hiz := Yorunge.baslangic_hizi(yon, 1.0, true, AYARLAR)
		dogru_mu(is_equal_approx(hiz.length(), AYARLAR.en_cok_hiz), "hız büyüklüğü korunmalı")
		if i > -90:
			dogru_mu(hiz.distance_to(onceki) < 1.5, "yön aniden değişmemeli: %d" % i)
		onceki = hiz


func test_hava_direnci_yalniz_yatayi_yavaslatir() -> void:
	var hiz := Yorunge.hizi_ilerlet(Vector2(5.0, 5.0), AYARLAR)
	dogru_mu(hiz.x < 5.0 and hiz.x > 4.9, "yatay hız az azalmalı")
	esit_mi(hiz.y, Vector2(0.0, 5.0 - AYARLAR.yercekimi * Yorunge.ADIM).y, "dikey hız")
