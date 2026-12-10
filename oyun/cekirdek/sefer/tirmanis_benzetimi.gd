class_name TirmanisBenzetimi
extends RefCounted
## Tırmanıcının sabit adımlı benzetimi. Görüntüden ve girdi aygıtından habersizdir.

signal tutundu(tas: int)
signal sicradi
signal indi(dusus: float)

enum Durum { AYAKTA, ASILI, HAVADA }

var ayarlar: HareketAyarlari
var rota: RotaVerisi

var durum := Durum.AYAKTA
var konum: Vector2
var hiz := Vector2.ZERO
var tas := -1
var hazirlaniyor := false
var guc_adimi := 0
var nisan := Vector2.ZERO
var tolerans := 0.0

var _adim_no := 0
var _istek := -1
var _istek_kalan := 0
var _kilitli_tas := -1
var _kilit_kalan := 0
var _tepe := 0.0
## Taş kimliği -> en son menzilde görüldüğü adım.
var _menzilde: Dictionary[int, int] = {}


func _init(yeni_rota: RotaVerisi, yeni_ayarlar: HareketAyarlari) -> void:
	rota = yeni_rota
	ayarlar = yeni_ayarlar
	konum = rota.baslangic
	nisan = konum


func adim(girdi: GirdiKaresi) -> void:
	_adim_no += 1
	nisan = girdi.nisan
	tolerans = girdi.tolerans
	if girdi.iptal:
		hazirlaniyor = false
		_istek = -1
	elif girdi.basildi:
		_basildi()
	if hazirlaniyor:
		if girdi.birakildi:
			_sicra()
		elif not girdi.basildi:
			guc_adimi += 1
	if durum == Durum.HAVADA:
		_uc()


func omuz() -> Vector2:
	return konum + Vector2(0.0, ayarlar.omuz_yuksekligi)


func guc_orani() -> float:
	return clampf(float(guc_adimi) / ayarlar.tam_guc_adimi, 0.0, 1.0)


## Nişanın altındaki taş; asılı olunan taş sayılmaz.
func hedef_tas() -> int:
	return HedefSecici.noktadaki_tas(rota, nisan, ayarlar, tolerans, tas)


## Şimdi basılırsa doğrudan tutulacak taşlar için doğru döner.
func el_yetisir(aday: int) -> bool:
	if aday < 0 or aday == tas:
		return false
	var menzil := ayarlar.yakalama_menzili if durum == Durum.HAVADA else ayarlar.el_menzili
	var kilitli := aday == _kilitli_tas and _kilit_kalan > 0
	return not kilitli and omuz().distance_to(rota.taslar[aday]) <= menzil


## Bırakılırsa gövdenin izleyeceği yay.
func nisan_yolu(en_cok_adim: int) -> PackedVector2Array:
	return Yorunge.yol(konum, _sicrama_hizi(), ayarlar, rota, en_cok_adim)


## Nişan yayının verilen adımında basılırsa bir taş tutulur mu.
func yolda_yakalanir(nokta: Vector2, adim_sayisi: int) -> bool:
	var yer := nokta + Vector2(0.0, ayarlar.omuz_yuksekligi)
	for aday in rota.taslar.size():
		# Bırakılan taş, kilit süresi dolmadan yeniden tutulamaz.
		if aday == tas and adim_sayisi < ayarlar.onceki_tas_kilidi_adimi:
			continue
		if yer.distance_to(rota.taslar[aday]) <= ayarlar.yakalama_menzili:
			return true
	return false


func _basildi() -> void:
	var aday := hedef_tas()
	if durum == Durum.HAVADA:
		if aday < 0:
			return
		var son: int = _menzilde.get(aday, -1000)
		if el_yetisir(aday) or _adim_no - son <= ayarlar.yakalama_payi_adimi:
			_tutun(aday)
		else:
			_istek = aday
			_istek_kalan = ayarlar.yakalama_payi_adimi
	elif el_yetisir(aday):
		_tutun(aday)
	else:
		hazirlaniyor = true
		guc_adimi = 0


func _sicrama_hizi() -> Vector2:
	return Yorunge.baslangic_hizi(nisan - konum, guc_orani(), durum == Durum.AYAKTA, ayarlar)


func _sicra() -> void:
	hiz = _sicrama_hizi()
	hazirlaniyor = false
	_kilitli_tas = tas
	_kilit_kalan = ayarlar.onceki_tas_kilidi_adimi
	tas = -1
	durum = Durum.HAVADA
	_tepe = konum.y
	_menzilde.clear()
	sicradi.emit()


func _uc() -> void:
	hiz = Yorunge.hizi_ilerlet(hiz, ayarlar)
	var sonuc := Yorunge.hareket_et(konum, hiz, rota)
	var yeni := sonuc[0]
	hiz = sonuc[1]
	_kilit_kalan = maxi(_kilit_kalan - 1, 0)
	var sahanlik := rota.inilen_sahanlik(konum, yeni, ayarlar.yari_boy)
	if sahanlik != null:
		konum = Vector2(yeni.x, sahanlik.ust + ayarlar.yari_boy)
		_in()
		return
	konum = yeni
	_tepe = maxf(_tepe, konum.y)
	for aday in rota.taslar.size():
		if el_yetisir(aday):
			_menzilde[aday] = _adim_no
	_istegi_isle()


func _istegi_isle() -> void:
	if _istek < 0:
		return
	if el_yetisir(_istek):
		_tutun(_istek)
		return
	_istek_kalan -= 1
	if _istek_kalan < 0:
		_istek = -1


func _in() -> void:
	durum = Durum.AYAKTA
	hiz = Vector2.ZERO
	_istek = -1
	_kilitli_tas = -1
	indi.emit(_tepe - konum.y)


func _tutun(aday: int) -> void:
	tas = aday
	durum = Durum.ASILI
	konum = rota.taslar[aday] - Vector2(0.0, ayarlar.asili_mesafesi)
	hiz = Vector2.ZERO
	hazirlaniyor = false
	_istek = -1
	_kilitli_tas = -1
	tutundu.emit(aday)
