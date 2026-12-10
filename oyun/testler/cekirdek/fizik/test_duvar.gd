extends TestKumesi

const AYARLAR := preload("res://cekirdek/fizik/hareket_ayarlari.tres")


func _rota(duvar := Rect2()) -> RotaVerisi:
	var rota := RotaVerisi.new()
	if duvar.has_area():
		rota.duvarlar = [duvar]
	return rota


func test_duvar_yoksa_yatayda_sinir_yok() -> void:
	var sonuc := Yorunge.hareket_et(Vector2(500.0, 5.0), Vector2(6.0, 0.0), _rota())
	dogru_mu(sonuc[0].x > 500.0 and sonuc[1].x == 6.0, "gövde serbestçe ilerlemeli")


func test_yandan_carpan_durur() -> void:
	var rota := _rota(Rect2(2.0, 0.0, 4.0, 10.0))
	var sonuc := Yorunge.hareket_et(Vector2(1.95, 5.0), Vector2(6.0, 1.0), rota)
	esit_mi(sonuc[0].x, 2.0, "yüzde durmalı")
	esit_mi(sonuc[1], Vector2(0.0, 1.0), "yalnız yatay hız kesilmeli")


func test_alttan_carpan_yukselemez() -> void:
	var rota := _rota(Rect2(0.0, 6.0, 4.0, 2.0))
	var sonuc := Yorunge.hareket_et(Vector2(2.0, 5.95), Vector2(1.0, 6.0), rota)
	esit_mi(sonuc[0].y, 6.0, "alt yüzde durmalı")
	esit_mi(sonuc[1], Vector2(1.0, 0.0), "yalnız dikey hız kesilmeli")
