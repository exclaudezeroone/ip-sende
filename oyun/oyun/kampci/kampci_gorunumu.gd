class_name KampciGorunumu
extends Node3D
## Kamptaki kampçı ve makarası. Kolun duruşu fren durumunu gösterir.

## Frende kol çentiğine oturur, verirken yana yatar (radyan).
const FREN_ACISI := 0.0
const VER_ACISI := -1.2
const KOL_HIZI := 14.0

var _benzetim: TirmanisBenzetimi

@onready var _kol: Node3D = $Kol


func bagla(benzetim: TirmanisBenzetimi) -> void:
	_benzetim = benzetim
	position = Vector3(benzetim.rota.makara.x, benzetim.rota.makara.y, 0.0)
	_kol.rotation.z = VER_ACISI
	reset_physics_interpolation()


func guncelle(sure: float) -> void:
	var hedef := FREN_ACISI if _benzetim.ip.frende else VER_ACISI
	_kol.rotation.z = lerp_angle(_kol.rotation.z, hedef, 1.0 - exp(-KOL_HIZI * sure))
