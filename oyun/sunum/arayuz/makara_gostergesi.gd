class_name MakaraGostergesi
extends Control
## Makara kolunun durumu ve erişilen halkanın etkileşim etiketi.
## Kilitli makara çentikli kapalı çember, serbest makara açık hilaldir.

const PANEL_RENGI := Color("202b42")
const YAZI_RENGI := Color("fff1ce")
const ODAK_RENGI := Color("ffc168")
const PANEL := Rect2(20.0, -84.0, 210.0, 64.0)
const SIMGE_YERI := Vector2(34.0, 32.0)
const SIMGE_YARICAPI := 17.0
const YAZI_BOYU := 24
const KUCUK_YAZI := 14

var _sefer: Sefer
var _kamera: Camera3D


func bagla(sefer: Sefer, kamera: Camera3D) -> void:
	_sefer = sefer
	_kamera = kamera


func _process(_sure: float) -> void:
	queue_redraw()


func _draw() -> void:
	_kolu_ciz()
	_etiketi_ciz()


func _kolu_ciz() -> void:
	var kose := Vector2(PANEL.position.x, size.y + PANEL.position.y)
	draw_rect(Rect2(kose, PANEL.size), PANEL_RENGI)
	var orta := kose + SIMGE_YERI
	var frende := _sefer.benzetim.ip.frende
	if frende:
		draw_arc(orta, SIMGE_YARICAPI, 0.0, TAU, 32, ODAK_RENGI, 5.0, true)
		draw_rect(Rect2(orta - Vector2(4.0, SIMGE_YARICAPI + 6.0), Vector2(8.0, 14.0)), ODAK_RENGI)
	else:
		draw_arc(orta, SIMGE_YARICAPI, PI * 0.25, PI * 1.5, 32, YAZI_RENGI, 5.0, true)
	var yazi := get_theme_default_font()
	var renk := ODAK_RENGI if frende else YAZI_RENGI
	draw_string(
		yazi, kose + Vector2(66.0, 34.0), "FREN" if frende else "VER", 0, -1, YAZI_BOYU, renk
	)
	draw_string(
		yazi, kose + Vector2(66.0, 54.0), "Space: kolu değiştir", 0, -1, KUCUK_YAZI, YAZI_RENGI
	)


func _etiketi_ciz() -> void:
	var halka := _sefer.benzetim.takilabilir_halka()
	if halka < 0:
		return
	var yer := _sefer.benzetim.rota.halkalar[halka]
	var ekran := _kamera.unproject_position(Vector3(yer.x, yer.y, TasDugumu.ON_YUZ))
	var kutu := Rect2(ekran + Vector2(14.0, -40.0), Vector2(78.0, 24.0))
	draw_rect(kutu, PANEL_RENGI)
	var yazi := get_theme_default_font()
	draw_string(
		yazi, kutu.position + Vector2(8.0, 17.0), "E: ipi tak", 0, -1, KUCUK_YAZI, YAZI_RENGI
	)
