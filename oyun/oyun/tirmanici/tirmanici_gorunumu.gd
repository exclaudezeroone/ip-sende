class_name TirmaniciGorunumu
extends Node3D
## Benzetimi okuyup gövdeyi yerleştirir; fiziği değiştirmez.

## Tutuştan sonra gövdenin yerine oturma süresi.
const YERLESME_SURESI := 0.15
const DERINLIK := 0.55
const KOL_DERINLIGI := 0.15
const EL_DERINLIGI := 0.32
const OMUZ_ARALIGI := 0.22
const EL_ARALIGI := 0.12
const SALLANAN_EL := Vector2(0.38, 0.05)
const HAVADAKI_EL := Vector2(0.4, 0.75)

var _benzetim: TirmanisBenzetimi
var _kayma := Vector2.ZERO

@onready var _beden: BedenYaylanmasi = $Beden
@onready var _kollar: Array[MeshInstance3D] = [$KolSol, $KolSag]
@onready var _eller: Array[MeshInstance3D] = [$ElSol, $ElSag]


func bagla(benzetim: TirmanisBenzetimi) -> void:
	_benzetim = benzetim
	_benzetim.tutundu.connect(_tutununca)
	_beden.bagla(benzetim)
	_yerlestir()
	reset_physics_interpolation()


## Her fizik adımında benzetimden sonra çağrılır.
func guncelle(sure: float) -> void:
	_kayma = _kayma.move_toward(Vector2.ZERO, _kayma.length() * sure / YERLESME_SURESI + sure)
	_yerlestir()
	_beden.guncelle(sure)


func _tutununca(_tas: int) -> void:
	_kayma = Vector2(position.x, position.y) - _benzetim.konum


func _yerlestir() -> void:
	var yer := _benzetim.konum + _kayma
	position = Vector3(yer.x, yer.y, DERINLIK)
	for i in 2:
		_kolu_yerlestir(i, -1.0 if i == 0 else 1.0)


func _kolu_yerlestir(sira: int, taraf: float) -> void:
	var omuz := Vector2(taraf * OMUZ_ARALIGI, _benzetim.ayarlar.omuz_yuksekligi)
	var el := Vector2(taraf * SALLANAN_EL.x, SALLANAN_EL.y)
	if _benzetim.durum == TirmanisBenzetimi.Durum.ASILI:
		var tas := _benzetim.rota.taslar[_benzetim.tas]
		el = tas + Vector2(taraf * EL_ARALIGI, 0.0) - Vector2(position.x, position.y)
	elif _benzetim.durum == TirmanisBenzetimi.Durum.HAVADA:
		el = Vector2(taraf * HAVADAKI_EL.x, HAVADAKI_EL.y)
	var fark := el - omuz
	var orta := omuz + fark * 0.5
	var donus := Basis(Vector3.BACK, Yorunge.YUKARI.angle_to(fark))
	_kollar[sira].transform = Transform3D(
		donus * Basis.from_scale(Vector3(1.0, fark.length(), 1.0)),
		Vector3(orta.x, orta.y, KOL_DERINLIGI)
	)
	_eller[sira].position = Vector3(el.x, el.y, EL_DERINLIGI - DERINLIK + KOL_DERINLIGI)
