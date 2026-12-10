class_name NisanCizimi
extends Control
## Güç toplanırken sıçrama yayını çizer.

const YAY_RENGI := Color("ffc168")
const GOLGE_RENGI := Color("202b42")
const YAY_ADIMI := 90
const NOKTA_ARASI := 3

var _sefer: Sefer
var _kamera: Camera3D


func bagla(sefer: Sefer, kamera: Camera3D) -> void:
	_sefer = sefer
	_kamera = kamera


func _process(_sure: float) -> void:
	queue_redraw()


func _draw() -> void:
	if not _sefer.benzetim.hazirlaniyor:
		return
	var noktalar := _sefer.benzetim.nisan_yolu(YAY_ADIMI)
	for i in range(NOKTA_ARASI, noktalar.size(), NOKTA_ARASI):
		var yer := _ekranda(noktalar[i])
		draw_circle(yer, 5.0, GOLGE_RENGI)
		draw_circle(yer, 3.0, YAY_RENGI)


func _ekranda(nokta: Vector2) -> Vector2:
	return _kamera.unproject_position(Vector3(nokta.x, nokta.y, TasDugumu.ON_YUZ))
