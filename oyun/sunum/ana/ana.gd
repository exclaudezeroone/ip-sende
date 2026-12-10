extends Node
## Oyunun giriş sahnesi: oynanışı sunuma bağlar.

@onready var _sefer: Sefer = $Sefer
@onready var _kamera: TakipKamerasi = $TakipKamerasi
@onready var _toz: TozEfekti = $TozEfekti
@onready var _gosterge: MakaraGostergesi = $Arayuz/MakaraGostergesi
@onready var _nisan: NisanCizimi = $Arayuz/NisanCizimi


func _ready() -> void:
	_kamera.bagla(_sefer)
	_nisan.bagla(_sefer, _kamera)
	_toz.bagla(_sefer.benzetim)
	_gosterge.bagla(_sefer, _kamera)
