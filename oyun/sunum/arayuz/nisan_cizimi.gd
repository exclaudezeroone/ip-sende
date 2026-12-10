class_name NisanCizimi
extends Control
## Aday taşın çerçevesi ve sıçrama yayı. Renk yanında biçimle de ayrılır:
## kapalı çerçeve "basarsan tutarsın", kesik çerçeve "havada tutulabilir".

const HALKA_RENGI := Color("fff1ce")
const YAY_RENGI := Color("ffc168")
const GOLGE_RENGI := Color("202b42")
## Çerçevenin taştan uzaklığı ve kapanırken eklenen pay.
const CERCEVE_BOSLUGU := 4.0
const KAPANMA_PIKSEL := 14.0
const KAPANMA_HIZI := 10.0
const KALINLIK := 3.0
const KESIK_BOYU := 6.0
const YAY_ADIMI := 90
const NOKTA_ARASI := 3

var _sefer: Sefer
var _kamera: Camera3D
var _aday := -1
var _kapanma := 0.0


func bagla(sefer: Sefer, kamera: Camera3D) -> void:
	_sefer = sefer
	_kamera = kamera


func _process(sure: float) -> void:
	var benzetim := _sefer.benzetim
	var aday := benzetim.hedef_tas()
	if not benzetim.el_yetisir(aday) or benzetim.hazirlaniyor:
		aday = -1
	if aday != _aday:
		_aday = aday
		_kapanma = 0.0
	_kapanma = move_toward(_kapanma, 1.0, sure * KAPANMA_HIZI)
	queue_redraw()


func _draw() -> void:
	var benzetim := _sefer.benzetim
	if benzetim.durum == TirmanisBenzetimi.Durum.HAVADA:
		_tutulabilirleri_ciz()
	if benzetim.hazirlaniyor:
		_yayi_ciz()
	if _aday >= 0:
		var cerceve := _cerceve(_aday).grow(KAPANMA_PIKSEL * (1.0 - _kapanma))
		draw_rect(cerceve, HALKA_RENGI, false, KALINLIK)


func _tutulabilirleri_ciz() -> void:
	var benzetim := _sefer.benzetim
	for tas in benzetim.rota.taslar.size():
		if tas == _aday or not benzetim.el_yetisir(tas):
			continue
		var kutu := _cerceve(tas)
		var koseler: Array[Vector2] = [
			kutu.position,
			Vector2(kutu.end.x, kutu.position.y),
			kutu.end,
			Vector2(kutu.position.x, kutu.end.y)
		]
		for i in koseler.size():
			var sonraki := koseler[(i + 1) % koseler.size()]
			draw_dashed_line(koseler[i], sonraki, HALKA_RENGI, KALINLIK, KESIK_BOYU)


## Taşın ekranda kapladığı alanın çevresi.
func _cerceve(tas: int) -> Rect2:
	var ayarlar := _sefer.benzetim.ayarlar
	var nokta := _sefer.benzetim.rota.taslar[tas]
	var sol_ust := _ekranda(nokta + Vector2(-ayarlar.tas_yarim_genislik, ayarlar.tas_ust))
	var sag_alt := _ekranda(nokta + Vector2(ayarlar.tas_yarim_genislik, -ayarlar.tas_alt))
	return Rect2(sol_ust, sag_alt - sol_ust).grow(CERCEVE_BOSLUGU)


func _yayi_ciz() -> void:
	var noktalar := _sefer.benzetim.nisan_yolu(YAY_ADIMI)
	for i in range(NOKTA_ARASI, noktalar.size(), NOKTA_ARASI):
		var yer := _ekranda(noktalar[i])
		draw_circle(yer, 5.0, GOLGE_RENGI)
		draw_circle(yer, 3.0, YAY_RENGI)


func _ekranda(nokta: Vector2) -> Vector2:
	return _kamera.unproject_position(Vector3(nokta.x, nokta.y, TasDugumu.ON_YUZ))
