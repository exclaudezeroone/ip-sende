extends TestKumesi

const AYARLAR := preload("res://cekirdek/fizik/hareket_ayarlari.tres")


## Yerden yetişilen bir taş (0) ve yalnız sıçrayarak varılan bir taş (1).
func _benzetim() -> TirmanisBenzetimi:
	var rota := RotaVerisi.new()
	rota.taslar = PackedVector2Array([Vector2(0.0, 2.3), Vector2(3.0, 3.0)])
	rota.sahanliklar = [Sahanlik.new(-8.0, 8.0, 0.0)]
	rota.baslangic = Vector2(0.0, AYARLAR.yari_boy)
	return TirmanisBenzetimi.new(rota, AYARLAR)


func _kare(nisan: Vector2, basildi := false, birakildi := false, iptal := false) -> GirdiKaresi:
	var kare := GirdiKaresi.new()
	kare.nisan = nisan
	kare.basildi = basildi
	kare.birakildi = birakildi
	kare.iptal = iptal
	return kare


func _sicra(benzetim: TirmanisBenzetimi, nisan: Vector2, adim: int) -> void:
	benzetim.adim(_kare(nisan, true))
	for i in adim:
		benzetim.adim(_kare(nisan))
	benzetim.adim(_kare(nisan, false, true))


func test_menzildeki_tasa_basinca_tutunur() -> void:
	var b := _benzetim()
	b.adim(_kare(b.rota.taslar[0], true))
	esit_mi(b.durum, TirmanisBenzetimi.Durum.ASILI, "durum")
	esit_mi(b.tas, 0, "taş")


func test_menzil_disindaki_tas_sicrama_hazirlar() -> void:
	var b := _benzetim()
	b.adim(_kare(b.rota.taslar[1], true))
	dogru_mu(b.hazirlaniyor, "uzak taşa basmak güç toplamalı")


func test_basiliyken_imlec_tasa_gitse_de_niyet_degismez() -> void:
	var b := _benzetim()
	b.adim(_kare(Vector2(3.0, 0.5), true))
	b.adim(_kare(b.rota.taslar[0]))
	dogru_mu(b.hazirlaniyor and b.tas == -1, "niyet basışta kesinleşmeli")


func test_iptal_sicramayi_siler() -> void:
	var b := _benzetim()
	b.adim(_kare(Vector2(2.0, 2.0), true))
	b.adim(_kare(Vector2(2.0, 2.0), false, false, true))
	b.adim(_kare(Vector2(2.0, 2.0), false, true))
	esit_mi(b.durum, TirmanisBenzetimi.Durum.AYAKTA, "iptalden sonra durum")


func test_ayni_adimda_basip_birakmak_kisa_sicratir() -> void:
	var b := _benzetim()
	b.adim(_kare(Vector2(0.0, 5.0), true, true))
	esit_mi(b.durum, TirmanisBenzetimi.Durum.HAVADA, "durum")
	esit_mi(b.guc_adimi, 0, "güç")


func test_onizleme_gercek_ucusla_ayni_yerde_biter() -> void:
	var b := _benzetim()
	var nisan := Vector2(3.0, 4.0)
	b.adim(_kare(nisan, true))
	for i in 20:
		b.adim(_kare(nisan))
	# Bırakılan adımda güç artmaz; yay aynı güçle hesaplanır.
	var yol := b.nisan_yolu(300)
	b.adim(_kare(nisan, false, true))
	for i in 300:
		b.adim(_kare(nisan))
	dogru_mu(b.konum.is_equal_approx(yol[yol.size() - 1]), "önizleme sapmamalı")


func test_dusus_sahanlikta_biter_ve_yuksekligi_bildirir() -> void:
	var b := _benzetim()
	var dususler: Array[float] = []
	b.indi.connect(func(dusus: float) -> void: dususler.append(dusus))
	b.adim(_kare(b.rota.taslar[0], true))
	_sicra(b, Vector2(0.0, -5.0), 0)
	for i in 120:
		b.adim(_kare(Vector2.ZERO))
	esit_mi(b.durum, TirmanisBenzetimi.Durum.AYAKTA, "durum")
	esit_mi(dususler.size(), 1, "iniş sayısı")


func test_sicrayinca_onceki_tasa_aninda_yapisilmaz() -> void:
	var b := _benzetim()
	var tas := b.rota.taslar[0]
	b.adim(_kare(tas, true))
	_sicra(b, tas + Vector2(0.0, 3.0), 0)
	b.adim(_kare(tas, true))
	esit_mi(b.durum, TirmanisBenzetimi.Durum.HAVADA, "kilit süresinde tutmamalı")


func test_erken_basis_pay_icinde_yakalar() -> void:
	var b := _benzetim()
	var hedef := b.rota.taslar[1]
	var guc := 30
	# Menzile ilk girilen adımı bul.
	var deneme := _benzetim()
	_sicra(deneme, hedef + Vector2(0.0, 1.0), guc)
	var ilk := -1
	for i in 120:
		if deneme.el_yetisir(1):
			ilk = i
			break
		deneme.adim(_kare(hedef))
	dogru_mu(ilk > AYARLAR.yakalama_payi_adimi, "sıçrama taşın menziline girmeli")
	_sicra(b, hedef + Vector2(0.0, 1.0), guc)
	for i in ilk - 3:
		b.adim(_kare(hedef))
	b.adim(_kare(hedef, true))
	for i in 6:
		b.adim(_kare(hedef))
	esit_mi(b.tas, 1, "erken basış yakalamalı")


func test_onizlemenin_her_noktasi_ucusla_ayni() -> void:
	var b := _benzetim()
	var nisan := Vector2(2.0, 4.0)
	b.adim(_kare(nisan, true))
	for i in 25:
		b.adim(_kare(nisan))
	var yol := b.nisan_yolu(300)
	b.adim(_kare(nisan, false, true))
	for i in range(1, yol.size()):
		dogru_mu(b.konum.is_equal_approx(yol[i]), "%d. adımda sapma" % i)
		b.adim(_kare(nisan))


func test_yayda_isaretlenen_adimlar_ucusta_yakalanir() -> void:
	var b := _benzetim()
	var nisan := b.rota.taslar[1] + Vector2(0.0, 1.0)
	b.adim(_kare(b.rota.taslar[0], true))
	b.adim(_kare(nisan, true))
	for i in 30:
		b.adim(_kare(nisan))
	var yol := b.nisan_yolu(300)
	var beklenen: Array[bool] = []
	for i in range(1, yol.size()):
		beklenen.append(b.yolda_yakalanir(yol[i], i))
	dogru_mu(beklenen.has(true), "yayda yakalanabilir bölüm olmalı")
	b.adim(_kare(nisan, false, true))
	for i in beklenen.size():
		if b.durum != TirmanisBenzetimi.Durum.HAVADA:
			break
		var yakalanir := b.el_yetisir(0) or b.el_yetisir(1)
		esit_mi(yakalanir, beklenen[i], "%d. adım" % (i + 1))
		b.adim(_kare(nisan))
