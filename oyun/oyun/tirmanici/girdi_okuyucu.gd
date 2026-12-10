class_name GirdiOkuyucu
extends GirdiKaynagi
## Fare ve kontrolcüyü aynı girdi karesine çevirir.

## Hedef toleransı, 720p görüntüde ekran pikseli.
const TOLERANS_PIKSEL := 8.0
const TABAN_YUKSEKLIK := 720.0
const CUBUK_OLU_BOLGE := 0.35
## Kontrolcüde boş yöne nişan alırken imlecin omuzdan uzaklığı.
const CUBUK_NISAN_UZAKLIGI := 3.0

var _kontrolcu := false
var _yon := Yorunge.YUKARI
## Son fare olayının ekran konumu.
var _fare := Vector2.ZERO


func _input(olay: InputEvent) -> void:
	if olay is InputEventMouse:
		_kontrolcu = false
		_fare = (olay as InputEventMouse).position
	elif olay is InputEventJoypadButton:
		_kontrolcu = true
	elif olay is InputEventJoypadMotion:
		if absf((olay as InputEventJoypadMotion).axis_value) > CUBUK_OLU_BOLGE:
			_kontrolcu = true


func oku(benzetim: TirmanisBenzetimi) -> GirdiKaresi:
	var kare := GirdiKaresi.new()
	kare.basildi = Input.is_action_just_pressed("eylem")
	kare.birakildi = Input.is_action_just_released("eylem")
	kare.iptal = Input.is_action_just_pressed("iptal")
	kare.etkilesim = Input.is_action_just_pressed("etkilesim")
	if Input.is_action_just_pressed("fren"):
		kare.fren_hedefi = 0 if benzetim.ip.frende else 1
	if _kontrolcu:
		kare.nisan = _cubuk_nisani(benzetim)
	else:
		_fare_nisani(kare)
	return kare


func _cubuk_nisani(benzetim: TirmanisBenzetimi) -> Vector2:
	var cubuk := Input.get_vector("nisan_sol", "nisan_sag", "nisan_asagi", "nisan_yukari")
	if cubuk.length() > CUBUK_OLU_BOLGE:
		_yon = cubuk.normalized()
	var menzil := benzetim.ayarlar.el_menzili
	if benzetim.durum == TirmanisBenzetimi.Durum.HAVADA:
		menzil = benzetim.ayarlar.yakalama_menzili
	var aday := HedefSecici.yondeki_tas(benzetim.rota, benzetim.omuz(), _yon, menzil, benzetim.tas)
	if aday >= 0:
		return benzetim.rota.taslar[aday]
	return benzetim.omuz() + _yon * CUBUK_NISAN_UZAKLIGI


func _fare_nisani(kare: GirdiKaresi) -> void:
	var gorunum := get_viewport()
	var pay := TOLERANS_PIKSEL * gorunum.get_visible_rect().size.y / TABAN_YUKSEKLIK
	kare.nisan = _duzleme_dusur(_fare)
	kare.tolerans = kare.nisan.distance_to(_duzleme_dusur(_fare + Vector2(pay, 0.0)))


## Ekran noktasının taşların görünen yüzü düzlemindeki karşılığı.
func _duzleme_dusur(ekran: Vector2) -> Vector2:
	var kamera := get_viewport().get_camera_3d()
	var isin_basi := kamera.project_ray_origin(ekran)
	var isin_yonu := kamera.project_ray_normal(ekran)
	var uzaklik := (TasDugumu.ON_YUZ - isin_basi.z) / isin_yonu.z
	var nokta := isin_basi + isin_yonu * uzaklik
	return Vector2(nokta.x, nokta.y)
