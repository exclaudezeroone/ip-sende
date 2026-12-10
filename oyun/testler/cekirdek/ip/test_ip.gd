extends TestKumesi

const AYARLAR := preload("res://cekirdek/fizik/hareket_ayarlari.tres")


## Zemin, yerden tutulan bir taş (0) ve onun yanında bir halka.
func _benzetim() -> TirmanisBenzetimi:
	var rota := RotaVerisi.new()
	rota.taslar = PackedVector2Array([Vector2(0.0, 2.3), Vector2(0.0, 3.4)])
	rota.halkalar = PackedVector2Array([Vector2(-0.5, 2.6)])
	rota.sahanliklar = [Sahanlik.new(-20.0, 20.0, -10.0)]
	rota.baslangic = Vector2(0.0, 1.0)
	rota.makara = Vector2(-1.0, 1.0)
	return TirmanisBenzetimi.new(rota, AYARLAR)


func _kare(fren := -1, basildi := false, etkilesim := false) -> GirdiKaresi:
	var kare := GirdiKaresi.new()
	kare.nisan = Vector2(0.0, 2.3)
	kare.basildi = basildi
	kare.fren_hedefi = fren
	kare.etkilesim = etkilesim
	return kare


func _dus(benzetim: TirmanisBenzetimi, adim: int) -> void:
	benzetim.durum = TirmanisBenzetimi.Durum.HAVADA
	benzetim.tas = -1
	for i in adim:
		benzetim.adim(_kare())


func test_ayni_istek_kolu_ters_cevirmez() -> void:
	var ip := Ip.new(Vector2.ZERO)
	ip.kolu_ayarla(true, Vector2(0.0, 2.0), false)
	var boy := ip.boy
	ip.kolu_ayarla(true, Vector2(0.0, 5.0), false)
	dogru_mu(ip.frende and ip.boy == boy, "ikinci istek bir şey değiştirmemeli")


func test_frende_dusus_ipte_biter() -> void:
	var b := _benzetim()
	b.adim(_kare(-1, true))
	b.adim(_kare(1))
	_dus(b, 600)
	esit_mi(b.durum, TirmanisBenzetimi.Durum.ASKIDA, "ipte kalmalı")
	dogru_mu(b.ip.yeter(b.konum), "ip boyu aşılmamalı")


func test_ver_konumunda_dusus_sahanlikta_biter() -> void:
	var b := _benzetim()
	b.adim(_kare(-1, true))
	_dus(b, 600)
	esit_mi(b.durum, TirmanisBenzetimi.Durum.AYAKTA, "ip tutmamalı")


func test_ipteyken_kol_verilince_dusme_surer() -> void:
	var b := _benzetim()
	b.adim(_kare(-1, true))
	b.adim(_kare(1))
	_dus(b, 120)
	b.adim(_kare(0))
	for i in 600:
		b.adim(_kare())
	esit_mi(b.durum, TirmanisBenzetimi.Durum.AYAKTA, "kol açılınca inmeli")


func test_halka_takilinca_ip_oradan_tutar() -> void:
	var b := _benzetim()
	b.adim(_kare(-1, true))
	b.adim(_kare(-1, false, true))
	esit_mi(b.ip.son_nokta(), b.rota.halkalar[0], "son nokta halka olmalı")
	b.adim(_kare(1))
	_dus(b, 600)
	dogru_mu(b.konum.distance_to(b.rota.halkalar[0]) <= b.ip.menzil() + Ip.PAY, "halkadan tutmalı")


func test_uzaktaki_halka_takilmaz() -> void:
	var b := _benzetim()
	b.konum = Vector2(8.0, 1.0)
	b.adim(_kare(-1, false, true))
	esit_mi(b.ip.noktalar.size(), 1, "yalnız makara")


func test_frende_ip_otesindeki_tas_tutulamaz() -> void:
	var b := _benzetim()
	b.adim(_kare(-1, true))
	b.adim(_kare(1))
	b.ip.boy = b.ip.uzunluk(b.konum)
	dogru_mu(not b.el_yetisir(1), "ip yetmiyorken tutulmamalı")
	b.adim(_kare(0))
	dogru_mu(b.el_yetisir(1), "kol verilince tutulmalı")


func test_bosluk_havada_toplanmaz() -> void:
	var ip := Ip.new(Vector2.ZERO)
	ip.kolu_ayarla(true, Vector2(0.0, 5.0), false)
	var boy := ip.boy
	ip.guncelle(Vector2(0.0, 1.0), false)
	esit_mi(ip.boy, boy, "havada boy sabit")
	ip.guncelle(Vector2(0.0, 1.0), true)
	dogru_mu(ip.boy < boy, "güvendeyken toplanmalı")
