class_name BedenYaylanmasi
extends Node3D
## Gövdenin çömelip uzaması. Yalnız görünüştür; kollar ve fizik etkilenmez.

const SERTLIK := 320.0
const SONUM := 18.0
## Tam güçte bedenin boyundan eksilen oran.
const COMELME := 0.16
const SICRAMA_UZAMASI := 1.16
const TUTUNMA_EZILMESI := 0.86
const INIS_EZILMESI := 0.74
## Bu yükseklikten (metre) düşüşte iniş ezilmesi tam olur.
const TAM_INIS_YUKSEKLIGI := 3.0
const GENISLEME_ORANI := 0.6

var _boy := 1.0
var _hiz := 0.0
var _benzetim: TirmanisBenzetimi


func bagla(benzetim: TirmanisBenzetimi) -> void:
	_benzetim = benzetim
	benzetim.sicradi.connect(func() -> void: _it(SICRAMA_UZAMASI))
	benzetim.tutundu.connect(func(_tas: int) -> void: _it(TUTUNMA_EZILMESI))
	benzetim.indi.connect(_ininca)
	benzetim.ipte_kaldi.connect(func() -> void: _it(TUTUNMA_EZILMESI))


func guncelle(sure: float) -> void:
	var hedef := 1.0
	if _benzetim.hazirlaniyor:
		hedef -= COMELME * _benzetim.guc_orani()
	_hiz += ((hedef - _boy) * SERTLIK - _hiz * SONUM) * sure
	_boy += _hiz * sure
	var en := 1.0 + (1.0 - _boy) * GENISLEME_ORANI
	scale = Vector3(en, _boy, en)
	# Yerde ayaklar, asılıyken omuzlar yerinde kalır.
	var sabit := 0.0
	if _benzetim.durum == TirmanisBenzetimi.Durum.AYAKTA:
		sabit = -_benzetim.ayarlar.yari_boy
	elif _benzetim.durum == TirmanisBenzetimi.Durum.ASILI:
		sabit = _benzetim.ayarlar.omuz_yuksekligi
	position.y = sabit * (1.0 - _boy)


func _ininca(dusus: float) -> void:
	_it(lerpf(1.0, INIS_EZILMESI, clampf(dusus / TAM_INIS_YUKSEKLIGI, 0.0, 1.0)))


func _it(boy: float) -> void:
	_boy = boy
	_hiz = 0.0
