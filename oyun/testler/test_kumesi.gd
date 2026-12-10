class_name TestKumesi
extends RefCounted
## Testlerin ortak yardımcıları. Her "test_" fonksiyonu ayrı bir durumdur.

var hatalar: Array[String] = []


func esit_mi(gelen: Variant, beklenen: Variant, ne: String) -> void:
	if gelen != beklenen:
		hatalar.append("%s: beklenen %s, gelen %s" % [ne, beklenen, gelen])


func dogru_mu(kosul: bool, ne: String) -> void:
	if not kosul:
		hatalar.append(ne)
