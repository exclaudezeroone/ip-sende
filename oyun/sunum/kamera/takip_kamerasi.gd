class_name TakipKamerasi
extends Camera3D
## Tırmanıcıyı yumuşakça izler; güç toplanırken kıpırdamaz.

const UZAKLIK := 15.0
const YUKARI_PAY := 1.2
const TAKIP_HIZI := 4.0
const ALT_SINIR := 3.6

var _sefer: Sefer


func bagla(sefer: Sefer) -> void:
	_sefer = sefer
	position = _hedef()
	reset_physics_interpolation()


func _physics_process(sure: float) -> void:
	if _sefer == null or _sefer.benzetim.hazirlaniyor:
		return
	position = position.lerp(_hedef(), 1.0 - exp(-TAKIP_HIZI * sure))


func _hedef() -> Vector3:
	var konum := _sefer.benzetim.konum
	return Vector3(konum.x * 0.5, maxf(konum.y + YUKARI_PAY, ALT_SINIR), UZAKLIK)
