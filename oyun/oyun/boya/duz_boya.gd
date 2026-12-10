class_name DuzBoya
## Blender modellerini düz mürekkep boyasıyla kurar.

const BOYA := preload("res://varliklar/dokular/duz_boya.tres")
const GOLGE := preload("res://varliklar/dokular/baski_golgesi.tres")
## Kaymış baskı gölgesinin yeri ve yassılığı.
const GOLGE_KAYMASI := Vector3(0.11, -0.13, 0.005)
const GOLGE_YASSILIGI := 0.01


static func model(sahne: PackedScene, malzeme: Material = BOYA) -> Node3D:
	var dugum := sahne.instantiate() as Node3D
	for ag: Node in dugum.find_children("*", "MeshInstance3D", true, false):
		(ag as MeshInstance3D).material_override = malzeme
	return dugum


## Modeli ve arkasına düşen gölgesini verilen düğüme ekler.
static func golgeli_ekle(ust: Node3D, sahne: PackedScene, donusum := Transform3D()) -> void:
	var asil := model(sahne)
	asil.transform = donusum
	ust.add_child(asil)
	var golge := model(sahne, GOLGE)
	var olcek := donusum.basis.get_scale()
	golge.scale = Vector3(olcek.x, olcek.y, olcek.z * GOLGE_YASSILIGI)
	golge.position = donusum.origin + GOLGE_KAYMASI
	ust.add_child(golge)
