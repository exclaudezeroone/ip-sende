class_name Sefer
extends Node3D
## Rotayı, benzetimi ve tırmanıcıyı bir araya getirip sabit adımda yürütür.

const AYARLAR := preload("res://cekirdek/fizik/hareket_ayarlari.tres")

var benzetim: TirmanisBenzetimi

@onready var girdi: GirdiKaynagi = $GirdiOkuyucu
@onready var tirmanici: TirmaniciGorunumu = $Tirmanici
@onready var _kampci: KampciGorunumu = $Kampci
@onready var _ip: IpGorunumu = $IpGorunumu
@onready var _katman: KatmanDugumu = $Katman01


func _ready() -> void:
	benzetim = TirmanisBenzetimi.new(_katman.rota_verisi(AYARLAR), AYARLAR)
	tirmanici.bagla(benzetim)
	_kampci.bagla(benzetim)
	_ip.bagla(benzetim)


func _physics_process(sure: float) -> void:
	benzetim.adim(girdi.oku(benzetim))
	tirmanici.guncelle(sure)
	_kampci.guncelle(sure)
	_ip.guncelle()
