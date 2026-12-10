@tool
class_name DuvarDugumu
extends Node3D
## Yanlardan sınırlayan diş diş kaya. Kökü alt yüzünün ortasıdır.

const KENAR := preload("res://varliklar/modeller/kaya_kenari.glb")
const KENAR_BOYU := 3.0
const KENAR_ENI := 1.2
const DERINLIK := 0.9
const KAYA_RENGI := Color("202b42")

@export var boyut := Vector2(4.0, 8.0):
	set(deger):
		boyut = deger
		if is_node_ready():
			_kur()


func _ready() -> void:
	_kur()


func _kur() -> void:
	for eski in get_children():
		eski.free()
	_govde_kur()
	var y := 0.0
	while y < boyut.y:
		var oran := minf(boyut.y - y, KENAR_BOYU) / KENAR_BOYU
		# Model sağa bakar; sol yüz için aynalanır.
		for taraf: float in [-1.0, 1.0]:
			var kenar := DuzBoya.model(KENAR)
			kenar.scale = Vector3(taraf, oran, 1.0)
			kenar.position = Vector3(taraf * boyut.x * 0.5, y, 0.0)
			add_child(kenar)
		y += KENAR_BOYU


func _govde_kur() -> void:
	var kutu := BoxMesh.new()
	kutu.size = Vector3(maxf(boyut.x - KENAR_ENI * 2.0, 0.1), boyut.y, DERINLIK)
	var malzeme := StandardMaterial3D.new()
	malzeme.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	malzeme.albedo_color = KAYA_RENGI
	kutu.material = malzeme
	var govde := MeshInstance3D.new()
	govde.mesh = kutu
	govde.position = Vector3(0.0, boyut.y * 0.5, DERINLIK * 0.5)
	add_child(govde)
