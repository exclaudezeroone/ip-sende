extends SceneTree
## godot --headless --path oyun -s res://testler/calistir.gd

const TESTLER: Array[String] = [
	"res://testler/cekirdek/fizik/test_yorunge.gd",
	"res://testler/cekirdek/fizik/test_hedef_secici.gd",
	"res://testler/cekirdek/fizik/test_duvar.gd",
	"res://testler/cekirdek/sefer/test_tirmanis.gd",
	"res://testler/cekirdek/ip/test_ip.gd",
	"res://testler/rota_verisi/test_katman_01.gd",
]


func _init() -> void:
	var toplam := 0
	var kalan := 0
	for yol in TESTLER:
		var betik := load(yol) as GDScript
		if betik == null or not betik.can_instantiate():
			printerr("YÜKLENEMEDİ ", yol)
			kalan += 1
			continue
		for yontem in betik.get_script_method_list():
			var ad: String = yontem["name"]
			if not ad.begins_with("test_"):
				continue
			var kume := betik.new() as TestKumesi
			kume.call(ad)
			toplam += 1
			if not kume.hatalar.is_empty():
				kalan += 1
				printerr("KALDI %s/%s %s" % [yol.get_file(), ad, kume.hatalar])
	print("%d test, %d kaldı" % [toplam, kalan])
	quit(1 if kalan > 0 else 0)
