class_name NisanCizimi
extends Control
## Aday taşın halkası ve sıçrama yayı. Renk yanında biçimle de ayrılır:
## kapalı halka "basarsan tutarsın", kesik halka "havada tutulabilir".

const HALKA_RENGI := Color("fff1ce")
const YAY_RENGI := Color("ffc168")
const GOLGE_RENGI := Color("202b42")
const HALKA_PIKSEL := 24.0
const KAPANMA_PIKSEL := 14.0
const KAPANMA_HIZI := 10.0
const KALINLIK := 3.0
const KESIK_SAYISI := 6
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
		var yaricap := HALKA_PIKSEL + KAPANMA_PIKSEL * (1.0 - _kapanma)
		draw_arc(
			_ekranda(benzetim.rota.taslar[_aday]),
			yaricap,
			0.0,
			TAU,
			40,
			HALKA_RENGI,
			KALINLIK,
			true
		)


func _tutulabilirleri_ciz() -> void:
	var benzetim := _sefer.benzetim
	var dilim := TAU / KESIK_SAYISI
	for tas in benzetim.rota.taslar.size():
		if tas == _aday or not benzetim.el_yetisir(tas):
			continue
		var orta := _ekranda(benzetim.rota.taslar[tas])
		for i in KESIK_SAYISI:
			draw_arc(
				orta, HALKA_PIKSEL, i * dilim, (i + 0.5) * dilim, 8, HALKA_RENGI, KALINLIK, true
			)


func _yayi_ciz() -> void:
	var noktalar := _sefer.benzetim.nisan_yolu(YAY_ADIMI)
	for i in range(NOKTA_ARASI, noktalar.size(), NOKTA_ARASI):
		var yer := _ekranda(noktalar[i])
		draw_circle(yer, 5.0, GOLGE_RENGI)
		draw_circle(yer, 3.0, YAY_RENGI)


func _ekranda(nokta: Vector2) -> Vector2:
	return _kamera.unproject_position(Vector3(nokta.x, nokta.y, TirmaniciGorunumu.DERINLIK * 0.5))
