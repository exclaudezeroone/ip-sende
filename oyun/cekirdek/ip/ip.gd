class_name Ip
extends RefCounted
## Makaradan son halkaya sabit duran, oradan tırmanıcıya uzanan emniyet ipi.
## Sarkma yalnız görünüştür; burada izin verilen boy tutulur.

## Kol "ver"deyken makaranın son güvenlik sınırı (metre).
const EN_COK_BOY := 30.0
## Güvenli duran tırmanıcıya frende bırakılan pay.
const FREN_BOSLUGU := 1.5
## Havada frene basınca ipin durana kadar verdiği boy.
const DURDURMA_ESNEMESI := 0.3
const PAY := 0.001

## İlk nokta makara, sonrakiler ipin takıldığı halkalar.
var noktalar := PackedVector2Array()
var frende := false
var boy := 0.0


func _init(makara: Vector2) -> void:
	noktalar.append(makara)


func son_nokta() -> Vector2:
	return noktalar[noktalar.size() - 1]


## Makaradan son halkaya kadar harcanan boy.
func sabit_boy() -> float:
	var toplam := 0.0
	for i in range(1, noktalar.size()):
		toplam += noktalar[i - 1].distance_to(noktalar[i])
	return toplam


func uzunluk(konum: Vector2) -> float:
	return sabit_boy() + son_nokta().distance_to(konum)


## Tırmanıcının son halkadan en çok uzaklaşabileceği mesafe.
func menzil() -> float:
	var verilen := boy if frende else EN_COK_BOY
	return maxf(verilen - sabit_boy(), 0.0)


func yeter(konum: Vector2) -> bool:
	return son_nokta().distance_to(konum) <= menzil() + PAY


## Hedef durum verilir; aynı istek iki kez gelirse kol ters dönmez.
func kolu_ayarla(yeni_frende: bool, konum: Vector2, havada: bool) -> void:
	if yeni_frende == frende:
		return
	frende = yeni_frende
	if frende:
		boy = uzunluk(konum) + (DURDURMA_ESNEMESI if havada else FREN_BOSLUGU)


## Makara boşluğu yalnız tırmanıcı güvendeyken toplar.
func guncelle(konum: Vector2, guvende: bool) -> void:
	if not frende:
		boy = uzunluk(konum)
	elif guvende:
		boy = minf(boy, uzunluk(konum) + FREN_BOSLUGU)


func tak(halka: Vector2, konum: Vector2) -> void:
	noktalar.append(halka)
	boy = uzunluk(konum) + (FREN_BOSLUGU if frende else 0.0)


## İp gergin kalmak zorundaysa [yeni konum, yeni hız], gevşekse boş dizi.
func kisitla(konum: Vector2, hiz: Vector2) -> PackedVector2Array:
	if yeter(konum):
		return PackedVector2Array()
	var dis := son_nokta().direction_to(konum)
	var yeni_hiz := hiz - dis * maxf(hiz.dot(dis), 0.0)
	return PackedVector2Array([son_nokta() + dis * menzil(), yeni_hiz])


## Yolun ipin izin verdiği ilk nokta sayısı.
func yol_siniri(yol: PackedVector2Array) -> int:
	for i in yol.size():
		if not yeter(yol[i]):
			return i
	return yol.size()
