"""Düz mürekkep boyalı model yapımının ortak araçları.

Koordinatlar Godot düzenindedir: x sağ, y yukarı, z izleyiciye doğru.
Gölge ışıktan değil, yüzün yönüne göre köşe rengine işlenir.
"""
import math
import pathlib

import bpy
from mathutils import Vector

HEDEF = pathlib.Path(__file__).resolve().parent.parent / "oyun/varliklar/modeller"
ISIK = Vector((-0.35, 0.7, 0.62)).normalized()
KONTUR = "#202B42"


def _renk(onaltilik, carpan):
    """Godot köşe rengini dönüştürmeden gösterir; palet değeri olduğu gibi yazılır."""
    kanallar = [int(onaltilik[i : i + 2], 16) / 255 for i in (1, 3, 5)]
    return [min(1.0, k * carpan) for k in kanallar] + [1.0]


class Parca:
    def __init__(self):
        self.kosele = []
        self.yuzler = []
        self.renkler = []

    def yuz(self, noktalar, renk, golge=True):
        carpan = 1.0
        if golge:
            a, b, c = (Vector(n) for n in noktalar[:3])
            yon = (b - a).cross(c - a).normalized()
            carpan = 0.7 + 0.5 * max(0.0, yon.dot(ISIK))
        ilk = len(self.kosele)
        self.kosele.extend((x, -z, y) for x, y, z in noktalar)
        self.yuzler.append(list(range(ilk, ilk + len(noktalar))))
        self.renkler.append(_renk(renk, carpan))

    def prizma(self, cokgen, z0, z1, renk, kabarti=0.0):
        """Saat yönünün tersine verilen çokgeni derinliğe uzatır."""
        n = len(cokgen)
        on = [(x, y, z1) for x, y in cokgen]
        if kabarti:
            orta = (
                sum(x for x, _ in cokgen) / n,
                sum(y for _, y in cokgen) / n,
                z1 + kabarti,
            )
            for i in range(n):
                self.yuz([on[i], on[(i + 1) % n], orta], renk)
        else:
            self.yuz(on, renk)
        for i in range(n):
            (ax, ay), (bx, by) = cokgen[i], cokgen[(i + 1) % n]
            self.yuz([(ax, ay, z1), (ax, ay, z0), (bx, by, z0), (bx, by, z1)], renk)

    def kutu(self, x0, x1, y0, y1, z0, z1, renk):
        self.prizma([(x0, y0), (x1, y0), (x1, y1), (x0, y1)], z0, z1, renk)

    def govde(self, halkalar, renk, merkez=(0.0, 0.0), dilim=10, kontur=0.025):
        """(y, yarı en, yarı derinlik) halkalarından yumuşak, konturlu bir hacim."""
        self._halkalar(halkalar, renk, merkez, dilim, 0.0, False)
        if kontur:
            self._halkalar(halkalar, KONTUR, merkez, dilim, kontur, True)

    def _halkalar(self, halkalar, renk, merkez, dilim, pay, ters):
        cx, cz = merkez
        dizi = []
        for sira, (y, rx, rz) in enumerate(halkalar):
            kayma = -pay if sira == 0 else pay if sira == len(halkalar) - 1 else 0.0
            acilar = [math.tau * k / dilim for k in range(dilim)]
            dizi.append(
                [
                    (cx + (rx + pay) * math.cos(a), y + kayma, cz + (rz + pay) * math.sin(a))
                    for a in acilar
                ]
            )
        yuzler = [list(reversed(dizi[-1])), dizi[0]]
        for alt, ust in zip(dizi, dizi[1:]):
            for k in range(dilim):
                s = (k + 1) % dilim
                yuzler.append([alt[k], ust[k], ust[s], alt[s]])
        for yuz in yuzler:
            self.yuz(list(reversed(yuz)) if ters else yuz, renk, golge=not ters)

    def yaz(self, ad):
        bpy.ops.wm.read_factory_settings(use_empty=True)
        ag = bpy.data.meshes.new(ad)
        ag.from_pydata(self.kosele, [], self.yuzler)
        boya = ag.color_attributes.new("Col", "FLOAT_COLOR", "CORNER")
        sira = 0
        for yuz, renk in zip(self.yuzler, self.renkler):
            for _ in yuz:
                boya.data[sira].color = renk
                sira += 1
        ag.color_attributes.active_color = boya
        nesne = bpy.data.objects.new(ad, ag)
        bpy.context.collection.objects.link(nesne)
        bpy.ops.export_scene.gltf(
            filepath=str(HEDEF / f"{ad}.glb"),
            export_format="GLB",
            export_vertex_color="ACTIVE",
            export_materials="NONE",
        )
