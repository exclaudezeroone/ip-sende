class_name NisanCizimi
extends Control
## Güç toplanırken sıçrama yayını çizer: gövdenin izleyeceği yol, elin bir
## taşa yetiştiği bölüm (açık renk, kalın) ve inilecek yerde siluet.

const YAY_RENGI := Color("ffc168")
const YAKALAMA_RENGI := Color("fff1ce")
const GOLGE_RENGI := Color("202b42")
const SILUET_RENGI := Color(1.0, 0.945, 0.808, 0.75)
## İki katmanın en yüksek duvarından düşüşü de sonuna kadar gösterir.
const YAY_ADIMI := 300
const YAY_KALINLIGI := 3.0
const YAKALAMA_KALINLIGI := 6.0
const GOLGE_PAYI := 3.0
## Siluetin ölçüleri (metre), gövde merkezine göre.
const SILUET_BAS := Vector2(0.0, 0.62)
const SILUET_BAS_YARICAPI := 0.21
const SILUET_OMUZ := 0.36
const SILUET_KALCA := -0.36
const SILUET_YARIM_EN := 0.26
const SILUET_AYAK := 0.14

var _sefer: Sefer
var _kamera: Camera3D


func bagla(sefer: Sefer, kamera: Camera3D) -> void:
	_sefer = sefer
	_kamera = kamera


func _process(_sure: float) -> void:
	queue_redraw()


func _draw() -> void:
	var benzetim := _sefer.benzetim
	if not benzetim.hazirlaniyor:
		return
	var yol := benzetim.nisan_yolu(YAY_ADIMI)
	var ekran := PackedVector2Array()
	for nokta in yol:
		ekran.append(_ekranda(nokta))
	draw_polyline(ekran, GOLGE_RENGI, YAY_KALINLIGI + GOLGE_PAYI, true)
	draw_polyline(ekran, YAY_RENGI, YAY_KALINLIGI, true)
	for i in range(1, yol.size()):
		if benzetim.yolda_yakalanir(yol[i], i):
			draw_line(ekran[i - 1], ekran[i], YAKALAMA_RENGI, YAKALAMA_KALINLIGI, true)
	# Yay adım sınırından önce bittiyse bir yüzeye inmiştir.
	if yol.size() <= YAY_ADIMI:
		_siluet_ciz(yol[yol.size() - 1])


func _siluet_ciz(merkez: Vector2) -> void:
	var bas := _ekranda(merkez + SILUET_BAS)
	var yaricap := bas.distance_to(
		_ekranda(merkez + SILUET_BAS + Vector2(SILUET_BAS_YARICAPI, 0.0))
	)
	draw_arc(bas, yaricap, 0.0, TAU, 24, SILUET_RENGI, YAY_KALINLIGI, true)
	var sol_ust := _ekranda(merkez + Vector2(-SILUET_YARIM_EN, SILUET_OMUZ))
	var sag_alt := _ekranda(merkez + Vector2(SILUET_YARIM_EN, SILUET_KALCA))
	draw_rect(Rect2(sol_ust, sag_alt - sol_ust), SILUET_RENGI, false, YAY_KALINLIGI)
	var ayak_y := -_sefer.benzetim.ayarlar.yari_boy
	for taraf: float in [-SILUET_AYAK, SILUET_AYAK]:
		var ust := _ekranda(merkez + Vector2(taraf, SILUET_KALCA))
		var alt := _ekranda(merkez + Vector2(taraf, ayak_y))
		draw_line(ust, alt, SILUET_RENGI, YAY_KALINLIGI, true)


## Yay, tırmanıcının çizildiği derinliktedir.
func _ekranda(nokta: Vector2) -> Vector2:
	return _kamera.unproject_position(Vector3(nokta.x, nokta.y, TirmaniciGorunumu.DERINLIK))
