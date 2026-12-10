class_name TozEfekti
extends Node3D
## Sıçrama, tutunma ve inişte küçük toz bulutu. Yalnız görünüştür.

const RENK := Color("fff1ce")
const DERINLIK := 0.8
const OMUR := 0.45
const SICRAMA_ADEDI := 8
const TUTUNMA_ADEDI := 6
const INIS_ADEDI := 18
const EN_AZ_HIZ := 0.8
const EN_COK_HIZ := 2.4
const TANE := 0.07

var _benzetim: TirmanisBenzetimi


func bagla(benzetim: TirmanisBenzetimi) -> void:
	_benzetim = benzetim
	benzetim.sicradi.connect(func() -> void: _puskur(_ayak(), SICRAMA_ADEDI))
	benzetim.tutundu.connect(_tutununca)
	benzetim.indi.connect(func(_dusus: float) -> void: _puskur(_ayak(), INIS_ADEDI))


func _ayak() -> Vector2:
	return _benzetim.konum - Vector2(0.0, _benzetim.ayarlar.yari_boy)


func _tutununca(tas: int) -> void:
	_puskur(_benzetim.rota.taslar[tas], TUTUNMA_ADEDI)


func _puskur(yer: Vector2, adet: int) -> void:
	var toz := CPUParticles3D.new()
	toz.one_shot = true
	toz.explosiveness = 1.0
	toz.amount = adet
	toz.lifetime = OMUR
	toz.mesh = _tane_agi()
	toz.direction = Vector3.UP
	toz.spread = 85.0
	toz.flatness = 0.8
	toz.initial_velocity_min = EN_AZ_HIZ
	toz.initial_velocity_max = EN_COK_HIZ
	toz.gravity = Vector3(0.0, -4.0, 0.0)
	var egri := Curve.new()
	egri.add_point(Vector2(0.0, 1.0))
	egri.add_point(Vector2(1.0, 0.0))
	toz.scale_amount_curve = egri
	toz.position = Vector3(yer.x, yer.y, DERINLIK)
	toz.finished.connect(toz.queue_free)
	add_child(toz)
	toz.emitting = true


func _tane_agi() -> Mesh:
	var top := SphereMesh.new()
	top.radius = TANE
	top.height = TANE * 2.0
	top.radial_segments = 6
	top.rings = 3
	var malzeme := StandardMaterial3D.new()
	malzeme.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	malzeme.albedo_color = RENK
	top.material = malzeme
	return top
