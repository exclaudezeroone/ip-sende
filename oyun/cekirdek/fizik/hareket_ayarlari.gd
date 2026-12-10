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
## 0: doğrusal güç; 1: yumuşak başlangıç ve bitiş. Uç değerler korunur.
@export_range(0.0, 1.0, 0.01) var guc_yumusatma := 0.35
## Aşağı nişanda sağ/sol yön geçişinin yumuşatıldığı birim yön bileşeni.
## 0 eski sert yön sınırını geri getirir; 0.18 yaklaşık 10 dereceye karşılık gelir.
@export_range(0.0, 0.5, 0.01) var yerden_yon_gecis_payi := 0.18
## Saniye başına yatay hava direnci. 0 eski balistik davranışı korur.
## Dikey hareket ve yerçekimi değiştirilmez; sıçrama yüksekliği korunur.
@export_range(0.0, 1.0, 0.005) var yatay_hava_direnci := 0.035

@export_group("Beden")
@export var yari_boy := 0.9
## Sahanlıkların yanında ve üstünde gövdenin yarı genişliği.
@export var yari_en := 0.26
## Yüksek duvara yaslanınca merkezin uzaklığı; kollar içeri girmesin.
@export var duvar_payi := 0.5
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
