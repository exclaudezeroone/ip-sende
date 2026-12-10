class_name RotaTarayici
extends RefCounted
## Bir taştan tek sıçrayışta ulaşılabilen taşları benzetimle dener.

const AYARLAR := preload("res://cekirdek/fizik/hareket_ayarlari.tres")
const ACI_SAYISI := 72
const GUC_ARASI := 3
const UCUS_ADIMI := 150


## kaynak -1 ise başlangıç zemininden denenir.
static func sicramayla_ulasilanlar(rota: RotaVerisi, kaynak: int) -> Dictionary[int, int]:
	## Taş kimliği -> o taşa varan deneme sayısı (hoşgörünün kaba ölçüsü).
	var sonuc: Dictionary[int, int] = {}
	for a in ACI_SAYISI:
		var yon := Vector2.from_angle(TAU * a / ACI_SAYISI)
		for guc in range(0, AYARLAR.tam_guc_adimi + 1, GUC_ARASI):
			for tas in _ucus(rota, kaynak, yon, guc):
				sonuc[tas] = sonuc.get(tas, 0) + 1
	return sonuc


static func hazirla(rota: RotaVerisi, kaynak: int) -> TirmanisBenzetimi:
	var benzetim := TirmanisBenzetimi.new(rota, AYARLAR)
	if kaynak >= 0:
		benzetim.durum = TirmanisBenzetimi.Durum.ASILI
		benzetim.tas = kaynak
		benzetim.konum = rota.taslar[kaynak] - Vector2(0.0, AYARLAR.asili_mesafesi)
	return benzetim


static func _ucus(rota: RotaVerisi, kaynak: int, yon: Vector2, guc: int) -> Array[int]:
	var benzetim := hazirla(rota, kaynak)
	benzetim.hazirlaniyor = true
	benzetim.guc_adimi = guc
	var kare := GirdiKaresi.new()
	kare.nisan = benzetim.konum + yon
	kare.birakildi = true
	var gorulen: Array[int] = []
	for i in UCUS_ADIMI:
		benzetim.adim(kare)
		kare.birakildi = false
		if benzetim.durum != TirmanisBenzetimi.Durum.HAVADA:
			break
		for tas in rota.taslar.size():
			if not gorulen.has(tas) and benzetim.el_yetisir(tas):
				gorulen.append(tas)
	return gorulen
