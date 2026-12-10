class_name NisanCizimi
extends Control
## Güç toplanırken sıçrama yayını çizer: uca doğru incelip renk değiştiren
## akan boncuklar, elin bir taşa yetiştiği bölümde ışıklı halkalar ve iniş
## yerinde yayılan bir dalga.

const BAS_RENGI := Color("ffc168")
const SON_RENGI := Color("ff8870")
const YAKALAMA_RENGI := Color("fff1ce")
const GOLGE_RENGI := Color("202b42")
## İki katmanın en yüksek duvarından düşüşü de sonuna kadar gösterir.
const YAY_ADIMI := 300
## Ölçüler 720p ekran pikseli.
const NOKTA_ARALIGI := 16.0
const BAS_YARICAPI := 4.2
const SON_YARICAPI := 2.0
const KENAR_PAYI := 1.4
const HALE_YARICAPI := 9.0
const HALE_KATMANI := 3
const HALE_SAYDAMLIGI := 0.09
const HALKA_PAYI := 1.8
## Gövdenin üstüne boncuk gelmesin.
const BASLANGIC_BOSLUGU := 22.0
const AKIS_HIZI := 34.0
const BELIRME_HIZI := 6.0
const BAS_SAYDAMLIK := 0.95
const SON_SAYDAMLIK := 0.4
## Yay boyunca ilerleyen parıltı: boyuna oranla büyüme, dalga boyu ve hızı.
const DALGA_PAYI := 0.22
const DALGA_BOYU := 110.0
const DALGA_HIZI := 7.0
## İniş halkası (metre ve oran).
const INIS_YARICAPI := 0.32
const INIS_BASIKLIGI := 0.32
const DALGA_SAYISI := 2
const DALGA_YAYILMASI := 0.9
const DALGA_SURATI := 0.9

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


## Boncuklar ekranda eşit aralıklıdır, zamanla ileri kayar; güç toplanmaya
## başlayınca yay gövdeden uca doğru açılır.
func _noktalari_ciz(yol: PackedVector2Array) -> void:
	var siradaki := BASLANGIC_BOSLUGU + fposmod(_zaman * AKIS_HIZI, NOKTA_ARALIGI)
	var gidilen := 0.0
	var onceki := _ekranda(yol[0])
	for i in range(1, ceili(yol.size() * _gorunurluk)):
		var simdiki := _ekranda(yol[i])
		var boy := onceki.distance_to(simdiki)
		while siradaki <= gidilen + boy:
			var yer := onceki.lerp(simdiki, (siradaki - gidilen) / boy)
			var oran := float(i) / yol.size()
			var dalga := sin(siradaki * TAU / DALGA_BOYU - _zaman * DALGA_HIZI)
			var olcek := 1.0 + DALGA_PAYI * maxf(dalga, 0.0)
			_boncuk_ciz(yer, oran, olcek, _sefer.benzetim.yolda_yakalanir(yol[i], i))
			siradaki += NOKTA_ARALIGI
		gidilen += boy
		onceki = simdiki


func _boncuk_ciz(yer: Vector2, oran: float, olcek: float, yakalanir: bool) -> void:
	var saydamlik := lerpf(BAS_SAYDAMLIK, SON_SAYDAMLIK, oran)
	var yaricap := lerpf(BAS_YARICAPI, SON_YARICAPI, oran) * olcek
	var renk := BAS_RENGI.lerp(SON_RENGI, oran)
	if yakalanir:
		renk = YAKALAMA_RENGI
		saydamlik = BAS_SAYDAMLIK
		yaricap = BAS_YARICAPI * olcek
		_hale_ciz(yer, HALE_YARICAPI * olcek)
		var halka := Color(renk, saydamlik * 0.55)
		draw_arc(yer, yaricap + KENAR_PAYI + HALKA_PAYI, 0.0, TAU, 20, halka, 1.2, true)
	draw_circle(yer, yaricap + KENAR_PAYI, Color(GOLGE_RENGI, saydamlik * 0.7), true, -1.0, true)
	draw_circle(yer, yaricap, Color(renk, saydamlik), true, -1.0, true)


## Üst üste binen saydam daireler yumuşak bir ışık verir.
func _hale_ciz(yer: Vector2, yaricap: float) -> void:
	for katman in range(1, HALE_KATMANI + 1):
		var boy := yaricap * (1.0 + 0.35 * katman)
		draw_circle(yer, boy, Color(YAKALAMA_RENGI, HALE_SAYDAMLIGI / katman), true, -1.0, true)


## Ayakların basacağı yerde yassı bir halka ve ondan yayılan dalgalar.
func _inisi_ciz(merkez: Vector2) -> void:
	var ayak := merkez - Vector2(0.0, _sefer.benzetim.ayarlar.yari_boy)
	var orta := _ekranda(ayak)
	var yaricap := orta.distance_to(_ekranda(ayak + Vector2(INIS_YARICAPI, 0.0)))
	draw_set_transform(orta, 0.0, Vector2(1.0, INIS_BASIKLIGI))
	draw_circle(Vector2.ZERO, yaricap, Color(BAS_RENGI, 0.28 * _gorunurluk))
	var cember := Color(YAKALAMA_RENGI, BAS_SAYDAMLIK * _gorunurluk)
	draw_arc(Vector2.ZERO, yaricap, 0.0, TAU, 32, cember, 2.5, true)
	for i in DALGA_SAYISI:
		var evre := fposmod(_zaman * DALGA_SURATI + float(i) / DALGA_SAYISI, 1.0)
		var renk := Color(YAKALAMA_RENGI, (1.0 - evre) * 0.7 * _gorunurluk)
		var cap := yaricap * (1.0 + DALGA_YAYILMASI * evre)
		draw_arc(Vector2.ZERO, cap, 0.0, TAU, 32, renk, 1.5, true)
	draw_set_transform(Vector2.ZERO)


## Yay, tırmanıcının çizildiği derinliktedir.
func _ekranda(nokta: Vector2) -> Vector2:
	return _kamera.unproject_position(Vector3(nokta.x, nokta.y, TirmaniciGorunumu.DERINLIK))
