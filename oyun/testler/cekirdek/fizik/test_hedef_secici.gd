extends TestKumesi

const AYARLAR := preload("res://cekirdek/fizik/hareket_ayarlari.tres")
const TAS := preload("res://oyun/rota/tas.tscn")
const PAY := 0.1


func _sec(nokta: Vector2, taslar := PackedVector2Array([Vector2.ZERO])) -> int:
	var rota := RotaVerisi.new()
	rota.taslar = taslar
	return HedefSecici.noktadaki_tas(rota, nokta, AYARLAR, PAY, -1)


func test_tasin_koseleri_tasi_secer() -> void:
	for x: float in [-AYARLAR.tas_yarim_genislik, AYARLAR.tas_yarim_genislik]:
		for y: float in [AYARLAR.tas_ust, -AYARLAR.tas_alt]:
			esit_mi(_sec(Vector2(x, y)), 0, "köşe %s,%s" % [x, y])


func test_tasin_disindaki_bosluk_secmez() -> void:
	esit_mi(_sec(Vector2(0.0, AYARLAR.tas_ust + PAY + 0.02)), -1, "üstteki boşluk")
	esit_mi(_sec(Vector2(0.0, -AYARLAR.tas_alt - PAY - 0.02)), -1, "alttaki boşluk")
	esit_mi(_sec(Vector2(AYARLAR.tas_yarim_genislik + PAY + 0.02, 0.0)), -1, "yandaki boşluk")


func test_ust_uste_adaylarda_secim_sabit() -> void:
	var taslar := PackedVector2Array([Vector2.ZERO, Vector2(0.1, 0.0)])
	esit_mi(_sec(Vector2(0.05, 0.0), taslar), 0, "küçük kimlik")


func test_nisan_alani_gorunen_tasla_ayni() -> void:
	var tas := TAS.instantiate() as Node3D
	var kutu := AABB()
	for ag: Node in tas.get_children():
		var parca := ag as MeshInstance3D
		var sinir := parca.transform * parca.get_aabb()
		kutu = sinir if kutu.size == Vector3.ZERO else kutu.merge(sinir)
	tas.free()
	dogru_mu(is_equal_approx(kutu.size.x * 0.5, AYARLAR.tas_yarim_genislik), "genişlik")
	dogru_mu(is_equal_approx(kutu.end.y, AYARLAR.tas_ust), "üst")
	dogru_mu(is_equal_approx(-kutu.position.y, AYARLAR.tas_alt), "alt")
	dogru_mu(is_equal_approx(kutu.end.z, TasDugumu.ON_YUZ), "ön yüz")


func test_kontrolcu_yone_en_yakin_tasi_secer() -> void:
	var rota := RotaVerisi.new()
	rota.taslar = PackedVector2Array([Vector2(1.0, 0.3), Vector2(1.0, 0.05), Vector2(-1.0, 0.0)])
	var sag := Vector2(1.0, 0.0)
	esit_mi(HedefSecici.yondeki_tas(rota, Vector2.ZERO, sag, 2.0, -1), 1, "açıca en yakın")
	esit_mi(HedefSecici.yondeki_tas(rota, Vector2.ZERO, sag, 2.0, 1), 0, "hariç tutulan")
	esit_mi(HedefSecici.yondeki_tas(rota, Vector2.ZERO, sag, 0.5, -1), -1, "menzil dışı")
	esit_mi(HedefSecici.yondeki_tas(rota, Vector2.ZERO, Vector2.ZERO, 2.0, -1), -1, "yön yok")
