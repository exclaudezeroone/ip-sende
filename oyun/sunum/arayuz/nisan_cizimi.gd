class_name NisanCizimi
extends Control
## Güç toplanırken sıçrama yayını sade biçimde çizer: soluk noktalar, elin bir
## taşa yetiştiği bölümde biraz daha belirgin noktalar ve iniş yerinde çarpı.

const YAY_RENGI := Color("fff1ce")
const GOLGE_RENGI := Color("202b42")
## İki katmanın en yüksek duvarından düşüşü de sonuna kadar gösterir.
const YAY_ADIMI := 300
## Ölçüler 720p ekran pikseli.
const NOKTA_ARALIGI := 20.0
const NOKTA_YARICAPI := 2.0
const YAKALAMA_YARICAPI := 3.0
## Açık zeminde (buz) kaybolmasın diye ince koyu kenar.
const KENAR_PAYI := 1.0
const KENAR_SAYDAMLIGI := 0.6
## Gövdenin üstüne nokta gelmesin.
const BASLANGIC_BOSLUGU := 24.0
const AKIS_HIZI := 24.0
const BELIRME_HIZI := 8.0
const BAS_SAYDAMLIK := 0.55
const SON_SAYDAMLIK := 0.2
const YAKALAMA_SAYDAMLIGI := 0.85
## Çarpının yarım kolu (metre) ve çizgisi.
const CARPI_KOLU := 0.17
const CARPI_BASIKLIGI := 0.6
const CARPI_KALINLIGI := 3.0
const CARPI_GOLGE_PAYI := 2.0
const CARPI_SAYDAMLIGI := 0.85
const CENTIK_YARIM_BOYU := 10.0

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
	var sinir := benzetim.ip.yol_siniri(yol)
	if sinir < yol.size():
		yol = yol.slice(0, maxi(sinir, 2))
		_noktalari_ciz(yol)
		_centik_ciz(yol[yol.size() - 2], yol[yol.size() - 1])
		return
	_noktalari_ciz(yol)
	# Yay adım sınırından önce bittiyse bir yüzeye inmiştir.
	if yol.size() <= YAY_ADIMI:
		_carpi_ciz(yol[yol.size() - 1])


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
	var saydamlik := lerpf(BAS_SAYDAMLIK, SON_SAYDAMLIK, oran)
	var yaricap := NOKTA_YARICAPI
	if yakalanir:
		saydamlik = YAKALAMA_SAYDAMLIGI
		yaricap = YAKALAMA_YARICAPI
	var kenar := Color(GOLGE_RENGI, saydamlik * KENAR_SAYDAMLIGI * _gorunurluk)
	draw_circle(yer, yaricap + KENAR_PAYI, kenar, true, -1.0, true)
	draw_circle(yer, yaricap, Color(YAY_RENGI, saydamlik * _gorunurluk), true, -1.0, true)


## İpin gergin kalacağı yerde yola dik kısa bir çizgi.
func _centik_ciz(onceki: Vector2, son: Vector2) -> void:
	var yer := _ekranda(son)
	var dik := _ekranda(onceki).direction_to(yer).orthogonal() * CENTIK_YARIM_BOYU
	var golge := Color(GOLGE_RENGI, CARPI_SAYDAMLIGI * _gorunurluk)
	draw_line(yer - dik, yer + dik, golge, CARPI_KALINLIGI + CARPI_GOLGE_PAYI, true)
	var renk := Color(YAY_RENGI, CARPI_SAYDAMLIGI * _gorunurluk)
	draw_line(yer - dik, yer + dik, renk, CARPI_KALINLIGI, true)


## Ayakların basacağı yerde küçük, yassı bir çarpı.
func _carpi_ciz(merkez: Vector2) -> void:
	var ayak := merkez - Vector2(0.0, _sefer.benzetim.ayarlar.yari_boy)
	var orta := _ekranda(ayak)
	var kol := orta.distance_to(_ekranda(ayak + Vector2(CARPI_KOLU, 0.0)))
	var saydamlik := CARPI_SAYDAMLIGI * _gorunurluk
	var renkler: Array[Color] = [Color(GOLGE_RENGI, saydamlik), Color(YAY_RENGI, saydamlik)]
	var kalinliklar: Array[float] = [CARPI_KALINLIGI + CARPI_GOLGE_PAYI, CARPI_KALINLIGI]
	for katman in renkler.size():
		for yon: float in [-1.0, 1.0]:
			var uc := Vector2(kol, kol * CARPI_BASIKLIGI * yon)
			draw_line(orta - uc, orta + uc, renkler[katman], kalinliklar[katman], true)


## Yay, tırmanıcının çizildiği derinliktedir.
func _ekranda(nokta: Vector2) -> Vector2:
	return _kamera.unproject_position(Vector3(nokta.x, nokta.y, TirmaniciGorunumu.DERINLIK))
