class_name HareketAyarlari
extends Resource
## Hareket hissinin başlangıç sayıları. Uzunluklar metre, süreler 60 Hz fizik adımı.

@export_group("Sıçrama")
@export var yercekimi := 18.0
@export var en_az_hiz := 4.0
@export var en_cok_hiz := 10.0
@export var tam_guc_adimi := 45
## Yerden sıçrarken yönün en küçük dikey bileşeni.
@export var yerden_en_az_dikey := 0.25

@export_group("Beden")
@export var yari_boy := 0.9
@export var omuz_yuksekligi := 0.45
## Asılıyken tutulan noktanın gövde merkezine uzaklığı.
@export var asili_mesafesi := 0.9

@export_group("Tutuş")
@export var el_menzili := 1.75
@export var yakalama_menzili := 1.25
## Taşın görünen biçimi, tutulan noktaya göre. Nişan alanı budur.
@export var tas_yarim_genislik := 0.28
@export var tas_ust := 0.055
@export var tas_alt := 0.28
@export var yakalama_payi_adimi := 6
@export var onceki_tas_kilidi_adimi := 15
