extends GirdiKaynagi
## Fizik adımı numarasına göre önceden yazılmış girdileri verir.

var kareler: Dictionary[int, GirdiKaresi] = {}
var nisan := Vector2.ZERO
var adim_no := 0


func oku(_benzetim: TirmanisBenzetimi) -> GirdiKaresi:
	adim_no += 1
	var kare: GirdiKaresi = kareler.get(adim_no, GirdiKaresi.new())
	if kareler.has(adim_no):
		nisan = kare.nisan
	kare.nisan = nisan
	return kare
