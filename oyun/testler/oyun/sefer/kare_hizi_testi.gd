extends SceneTree
## Aynı kayıtlı girdi farklı görüntü hızlarında aynı taşı yakalamalı.
## godot --headless --path oyun --fixed-fps 30 -s res://testler/oyun/sefer/kare_hizi_testi.gd

const SEFER := preload("res://oyun/sefer/sefer.tscn")
const KAYITLI := preload("res://testler/oyun/sefer/kayitli_girdi.gd")
const SON_ADIM := 400

var _sefer: Sefer
var _kayit := KAYITLI.new()
var _bitti := false


func _initialize() -> void:
	_sefer = SEFER.instantiate() as Sefer
	_sefer.ready.connect(_sefer_hazir)
	root.add_child(_sefer)


func _process(_sure: float) -> bool:
	if not _bitti and _kayit.adim_no >= SON_ADIM:
		_bitti = true
		_bildir()
	return false


## Sahne hazır olunca kendi girdi kaynağının yerine kayıt konur.
func _sefer_hazir() -> void:
	_sefer.add_child(_kayit)
	_sefer.girdi = _kayit
	_hazirla()


## Dört taşı sırayla tutar, buz aralığına sıçrar ve havada yakalar.
func _hazirla() -> void:
	var taslar := _sefer.benzetim.rota.taslar
	for i in 4:
		_kare(10 + i * 20, taslar[i], true, false)
	_kare(100, taslar[4] + Vector2(0.0, 1.0), true, false)
	_kare(130, taslar[4] + Vector2(0.0, 1.0), false, true)
	for adim in range(140, 200, 4):
		_kare(adim, taslar[4], true, false)


func _kare(adim: int, nisan: Vector2, basildi: bool, birakildi: bool) -> void:
	var kare := GirdiKaresi.new()
	kare.nisan = nisan
	kare.basildi = basildi
	kare.birakildi = birakildi
	_kayit.kareler[adim] = kare


func _bildir() -> void:
	var benzetim := _sefer.benzetim
	print("taş=%d konum=%s" % [benzetim.tas, benzetim.konum])
	quit(0 if benzetim.tas == 4 else 1)
