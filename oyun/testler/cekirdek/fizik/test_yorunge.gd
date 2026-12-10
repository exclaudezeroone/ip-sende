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
