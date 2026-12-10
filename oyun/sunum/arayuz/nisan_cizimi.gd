class_name NisanCizimi
extends Control
## Güç toplanırken sıçrama yayını çizer: ileri akan, uca doğru solan noktalar,
## elin bir taşa yetiştiği bölümde parlayan noktalar ve iniş yerinde bir halka.

const YAY_RENGI := Color("ffc168")
const YAKALAMA_RENGI := Color("fff1ce")
const GOLGE_RENGI := Color("202b42")
## İki katmanın en yüksek duvarından düşüşü de sonuna kadar gösterir.
const YAY_ADIMI := 300
## Ölçüler 720p ekran pikseli.
const NOKTA_ARALIGI := 18.0
const NOKTA_YARICAPI := 2.6
const YAKALAMA_YARICAPI := 3.6
const HALE_YARICAPI := 8.0
## Gövdenin üstüne nokta gelmesin.
const BASLANGIC_BOSLUGU := 22.0
const AKIS_HIZI := 36.0
const BELIRME_HIZI := 8.0
const BAS_SAYDAMLIK := 0.9
const SON_SAYDAMLIK := 0.3
const HALE_SAYDAMLIGI := 0.18
## İniş halkası (metre ve oran).
const INIS_YARICAPI := 0.34
const INIS_BASIKLIGI := 0.32
const INIS_NABIZ_HIZI := 5.0
const INIS_NABIZ_PAYI := 0.1

var _sefer: Sefer
var _kamera: Camera3D
var _gorunurluk := 0.0
var _zaman := 0.0


func bagla(sefer: Sefer, kamera: Camera3D) -> void:
	_sefer = sefer
	_kamera = kamera


func _process(sure: float) -> void:
	var hazirlaniyor := _sefer.benzetim.hazirlaniyor
	_gorunurluk = move_toward(_gorunurluk, 1.0, sure * BELIRME_HIZI) if hazirlaniyor else 0.0
	_zaman += sure
	queue_redraw()


func _draw() -> void:
	var benzetim := _sefer.benzetim
	if not benzetim.hazirlaniyor:
		return
	var yol := benzetim.nisan_yolu(YAY_ADIMI)
	_noktalari_ciz(yol)
	# Yay adım sınırından önce bittiyse bir yüzeye inmiştir.
	if yol.size() <= YAY_ADIMI:
		_inisi_ciz(yol[yol.size() - 1])


## Noktalar ekranda eşit aralıklıdır ve zamanla ileri kayar.
func _noktalari_ciz(yol: PackedVector2Array) -> void:
	var siradaki := BASLANGIC_BOSLUGU + fposmod(_zaman * AKIS_HIZI, NOKTA_ARALIGI)
	var gidilen := 0.0
	var onceki := _ekranda(yol[0])
	for i in range(1, yol.size()):
		var simdiki := _ekranda(yol[i])
		var boy := onceki.distance_to(simdiki)
		while siradaki <= gidilen + boy:
			var yer := onceki.lerp(simdiki, (siradaki - gidilen) / boy)
			var oran := float(i) / yol.size()
			_noktayi_ciz(yer, oran, _sefer.benzetim.yolda_yakalanir(yol[i], i))
			siradaki += NOKTA_ARALIGI
		gidilen += boy
		onceki = simdiki


func _noktayi_ciz(yer: Vector2, oran: float, yakalanir: bool) -> void:
	var saydamlik := lerpf(BAS_SAYDAMLIK, SON_SAYDAMLIK, oran) * _gorunurluk
	var renk := YAY_RENGI
	var yaricap := NOKTA_YARICAPI
	if yakalanir:
		renk = YAKALAMA_RENGI
		yaricap = YAKALAMA_YARICAPI
		draw_circle(
			yer, HALE_YARICAPI, Color(renk, HALE_SAYDAMLIGI * _gorunurluk), true, -1.0, true
		)
	draw_circle(yer, yaricap + 1.2, Color(GOLGE_RENGI, saydamlik * 0.6), true, -1.0, true)
	draw_circle(yer, yaricap, Color(renk, saydamlik), true, -1.0, true)


## Ayakların basacağı yerde yassı, hafif atan bir halka.
func _inisi_ciz(merkez: Vector2) -> void:
	var ayak := merkez - Vector2(0.0, _sefer.benzetim.ayarlar.yari_boy)
	var orta := _ekranda(ayak)
	var yaricap := orta.distance_to(_ekranda(ayak + Vector2(INIS_YARICAPI, 0.0)))
	yaricap *= 1.0 + sin(_zaman * INIS_NABIZ_HIZI) * INIS_NABIZ_PAYI
	draw_set_transform(orta, 0.0, Vector2(1.0, INIS_BASIKLIGI))
	draw_circle(Vector2.ZERO, yaricap, Color(YAKALAMA_RENGI, HALE_SAYDAMLIGI * _gorunurluk))
	var renk := Color(YAKALAMA_RENGI, BAS_SAYDAMLIK * _gorunurluk)
	draw_arc(Vector2.ZERO, yaricap, 0.0, TAU, 32, renk, 2.0, true)
	draw_set_transform(Vector2.ZERO)


## Yay, tırmanıcının çizildiği derinliktedir.
func _ekranda(nokta: Vector2) -> Vector2:
	return _kamera.unproject_position(Vector3(nokta.x, nokta.y, TirmaniciGorunumu.DERINLIK))
