class_name IpGorunumu
extends Node3D
## Kalın emniyet ipini çizer: makara, halkalar, tırmanıcı. Gevşek son parça
## sarkar; sarkma yalnız görünüştür.

const IP_RENGI := Color("fff1ce")
const KONTUR_RENGI := Color("202b42")
const KALINLIK := 0.055
const KONTUR_KALINLIGI := 0.095
## Gövdenin (z = 0.55) arkasında kalır.
const DERINLIK := 0.45
const SARKMA_DILIMI := 10
const SARKMA_ORANI := 0.45
const EN_COK_SARKMA := 1.2

var _benzetim: TirmanisBenzetimi
var _parcalar: Array[MeshInstance3D] = []
var _konturlar: Array[MeshInstance3D] = []
var _ip_agi := _kutu(KALINLIK, IP_RENGI)
var _kontur_agi := _kutu(KONTUR_KALINLIGI, KONTUR_RENGI)


func bagla(benzetim: TirmanisBenzetimi) -> void:
	_benzetim = benzetim


func guncelle() -> void:
	var noktalar := _benzetim.ip.noktalar.duplicate()
	_son_parcayi_ekle(noktalar)
	for i in noktalar.size() - 1:
		_parcayi_yerlestir(i, noktalar[i], noktalar[i + 1])
	for i in range(noktalar.size() - 1, _parcalar.size()):
		_parcalar[i].visible = false
		_konturlar[i].visible = false


## Son halkadan tırmanıcıya; verilmiş fazla boy kadar sarkar.
func _son_parcayi_ekle(noktalar: PackedVector2Array) -> void:
	var bas := _benzetim.ip.son_nokta()
	var uc := _benzetim.konum
	var bosluk := maxf(_benzetim.ip.menzil() - bas.distance_to(uc), 0.0)
	if not _benzetim.ip.frende:
		bosluk = EN_COK_SARKMA
	var sarkma := minf(bosluk * SARKMA_ORANI, EN_COK_SARKMA)
	for i in range(1, SARKMA_DILIMI + 1):
		var t := float(i) / SARKMA_DILIMI
		noktalar.append(bas.lerp(uc, t) - Vector2(0.0, sarkma * 4.0 * t * (1.0 - t)))


func _parcayi_yerlestir(sira: int, bas: Vector2, uc: Vector2) -> void:
	if sira == _parcalar.size():
		_parcalar.append(_yeni_parca(_ip_agi))
		_konturlar.append(_yeni_parca(_kontur_agi))
	var fark := uc - bas
	var orta := bas + fark * 0.5
	var donus := Basis(Vector3.BACK, Yorunge.YUKARI.angle_to(fark))
	var olcek := donus * Basis.from_scale(Vector3(1.0, maxf(fark.length(), 0.001), 1.0))
	_parcalar[sira].transform = Transform3D(olcek, Vector3(orta.x, orta.y, DERINLIK))
	_konturlar[sira].transform = Transform3D(olcek, Vector3(orta.x, orta.y, DERINLIK - KALINLIK))
	_parcalar[sira].visible = true
	_konturlar[sira].visible = true


func _yeni_parca(ag: Mesh) -> MeshInstance3D:
	var parca := MeshInstance3D.new()
	parca.mesh = ag
	add_child(parca)
	return parca


static func _kutu(kalinlik: float, renk: Color) -> BoxMesh:
	var kutu := BoxMesh.new()
	kutu.size = Vector3(kalinlik, 1.0, kalinlik * 0.5)
	var malzeme := StandardMaterial3D.new()
	malzeme.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	malzeme.albedo_color = renk
	kutu.material = malzeme
	return kutu
