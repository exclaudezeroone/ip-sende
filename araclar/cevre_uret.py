"""Duvar, taş, raf ve buz modelleri.

Çalıştırma: blender -b --python araclar/cevre_uret.py
Taşın dış ölçüsü hareket_ayarlari.gd içindeki tas_* değerleriyle aynı olmalı.
"""
import math
import pathlib
import random
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
from boya import Parca  # noqa: E402


def tas():
    p = Parca()
    govde = [(-0.14, -0.26), (0.08, -0.28), (0.22, -0.2), (0.28, -0.07), (-0.28, -0.07), (-0.24, -0.18)]
    p.prizma(govde, 0.0, 0.31, "#829AB5", kabarti=0.07)
    p.kutu(-0.28, 0.28, -0.07, 0.0, 0.0, 0.38, "#FFE177")
    for x in (-0.2, 0.0, 0.2):
        p.prizma([(x - 0.06, 0.0), (x + 0.06, 0.0), (x + 0.035, 0.055), (x - 0.035, 0.055)], 0.05, 0.38, "#FFE177")
    p.yaz("tas")


def raf_dilimi():
    """Bir metrelik ahşap raf; üst yüzü y = 0."""
    p = Parca()
    p.kutu(-0.5, 0.5, -0.08, 0.0, 0.0, 0.9, "#C97C49")
    p.kutu(-0.5, 0.5, -0.27, -0.08, 0.0, 0.84, "#734553")
    for x in (-0.25, 0.25):
        p.prizma([(x - 0.012, -0.27), (x + 0.012, -0.27), (x + 0.012, -0.08), (x - 0.012, -0.08)], 0.84, 0.85, "#202B42")
        p.prizma([(x - 0.09, -0.27), (x, -0.35), (x + 0.09, -0.27)], 0.0, 0.7, "#5A3441")
    p.yaz("raf_dilimi")


def arka_kaya():
    """Seyrek, alçak kabartmalı duvar; tutamak sanılacak çizgi taşımaz."""
    p = Parca()
    rastgele = random.Random(7)
    sutun, satir, adim = 16, 10, 2.6
    noktalar = {}
    for i in range(sutun + 1):
        for j in range(satir + 1):
            noktalar[i, j] = (
                -20.8 + i * adim + rastgele.uniform(-0.7, 0.7),
                -13.0 + j * adim + rastgele.uniform(-0.7, 0.7),
                rastgele.uniform(-0.12, 0.0),
            )
    for i in range(sutun):
        for j in range(satir):
            a, b = noktalar[i, j], noktalar[i + 1, j]
            c, d = noktalar[i + 1, j + 1], noktalar[i, j + 1]
            for ucgen in ((a, b, c), (a, c, d)):
                ton = rastgele.choice(["#334764", "#334764", "#364B69", "#30435F"])
                p.yuz(list(ucgen), ton, golge=False)
    p.yaz("arka_kaya")


def kaya_kenari():
    """Üç metrelik diş diş kenar; yüz x = 0'da, kütle sola doğru."""
    p = Parca()
    disler = [(0.0, 0.0), (-0.28, 0.55), (-0.05, 1.05), (-0.36, 1.7), (-0.1, 2.3), (-0.22, 2.65), (0.0, 3.0)]
    p.prizma([(-1.2, 0.0)] + disler + [(-1.2, 3.0)], 0.0, 0.9, "#202B42")
    for (ax, ay), (bx, by) in zip(disler[::2], disler[1::2]):
        p.yuz([(ax - 0.05, ay, 0.91), (bx - 0.05, by, 0.91), (bx - 0.4, by - 0.1, 0.91)], "#2A3756", golge=False)
    p.yaz("kaya_kenari")


def toprak():
    """Zeminin altı: koyudan koyuya inen katmanlar."""
    p = Parca()
    rastgele = random.Random(3)
    renkler = ["#5A3441", "#4A2F45", "#35294A", "#202B42"]
    ust = [(x * 1.0, 0.0) for x in range(-20, 21)]
    for sira, renk in enumerate(renkler):
        alt = [(x, -(sira + 1) * 0.75 + rastgele.uniform(-0.2, 0.2)) for x, _ in ust]
        for k in range(len(ust) - 1):
            p.yuz([(*alt[k], 0.9), (*alt[k + 1], 0.9), (*ust[k + 1], 0.9), (*ust[k], 0.9)], renk, golge=False)
        ust = alt
    p.kutu(-20.0, 20.0, -6.0, -3.0, 0.0, 0.89, "#202B42")
    p.yaz("toprak")


def buz():
    """Bir birimlik tek parça parlak yüz; boyut sahnede ölçeklenir."""
    p = Parca()
    kenar = [(-0.5, -0.46), (-0.2, -0.5), (0.46, -0.48), (0.5, 0.1), (0.44, 0.5), (-0.1, 0.46), (-0.48, 0.5), (-0.46, 0.0)]
    p.prizma(kenar, -0.04, 0.05, "#A4D7EA")
    for x, en in ((-0.22, 0.13), (0.06, 0.05)):
        p.yuz([(x, -0.38, 0.052), (x + en, -0.38, 0.052), (x + en + 0.28, 0.38, 0.052), (x + 0.28, 0.38, 0.052)], "#D9F2F8", golge=False)
    p.yaz("buz")


def halka():
    """Küçük, vidalı, yuvarlak emniyet halkası; kökü ipin geçtiği orta."""
    p = Parca()
    for i in range(10):
        a0, a1 = math.tau * i / 10, math.tau * (i + 1) / 10
        dis = [(r * math.cos(a), r * math.sin(a)) for r, a in ((0.11, a0), (0.2, a0), (0.2, a1), (0.11, a1))]
        p.prizma(dis, 0.3, 0.42, "#77DED2")
    p.kutu(-0.07, 0.07, 0.18, 0.3, 0.0, 0.36, "#334764")
    p.kutu(-0.03, 0.03, 0.21, 0.27, 0.36, 0.39, "#FFF1CE")
    p.yaz("halka")


def makara():
    """Ahşap tamburlu makara; kökü tamburun ortası, ayağı y = -1."""
    p = Parca()
    for x in (-0.34, 0.26):
        p.kutu(x, x + 0.08, -1.0, 0.1, 0.3, 0.5, "#734553")
    tambur = [(0.24 * math.cos(math.tau * i / 10), 0.24 * math.sin(math.tau * i / 10)) for i in range(10)]
    p.prizma(tambur, 0.25, 0.55, "#C97C49", kabarti=0.04)
    p.prizma([(x * 0.55, y * 0.55) for x, y in tambur], 0.55, 0.62, "#FFF1CE")
    p.yaz("makara")


def makara_kolu():
    """Makaranın kolu; kökü dönme ekseni, sapı yukarıda."""
    p = Parca()
    p.kutu(-0.035, 0.035, 0.0, 0.42, 0.62, 0.68, "#202B42")
    p.govde([(0.38, 0.07, 0.07), (0.52, 0.07, 0.07)], "#FFE177", (0.0, 0.65), dilim=8)
    p.yaz("makara_kolu")


for uret in (tas, raf_dilimi, arka_kaya, kaya_kenari, toprak, buz, halka, makara, makara_kolu):
    uret()
