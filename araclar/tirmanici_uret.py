"""Tırmanıcı: yumuşak kumaştan pansiyon çalışanı; uzun botlu, üçgen atkılı.

Çalıştırma: blender -b --python araclar/tirmanici_uret.py
"""
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
from boya import KONTUR, Parca  # noqa: E402


def beden():
    p = Parca()
    for x in (-0.14, 0.14):
        p.govde([(-0.89, 0.12, 0.17), (-0.79, 0.12, 0.17), (-0.7, 0.095, 0.11), (-0.34, 0.11, 0.12)], "#2E3C5E", (x, 0.0))
        p.govde([(-0.5, 0.125, 0.135), (-0.42, 0.125, 0.135)], "#FFC168", (x, 0.0))
    p.govde([(-0.42, 0.2, 0.17), (-0.15, 0.27, 0.22), (0.2, 0.25, 0.2), (0.4, 0.17, 0.15)], "#FFF1CE")
    p.govde([(-0.34, 0.235, 0.2), (-0.26, 0.255, 0.215)], "#734553", kontur=0.012)
    p.govde([(0.4, 0.14, 0.13), (0.48, 0.21, 0.19), (0.66, 0.22, 0.2), (0.79, 0.17, 0.16)], "#FFC9A0")
    p.govde([(0.68, 0.235, 0.215), (0.8, 0.2, 0.19), (0.9, 0.08, 0.08)], "#F27861")
    for x in (-0.075, 0.075):
        p.govde([(0.56, 0.022, 0.012), (0.62, 0.022, 0.012)], KONTUR, (x, 0.205), dilim=6, kontur=0.0)
    p.govde([(0.37, 0.19, 0.18), (0.46, 0.18, 0.17)], "#FF8870")
    p.prizma([(0.0, 0.06), (0.17, 0.4), (-0.17, 0.4)], 0.2, 0.25, "#FF8870")
    p.yaz("tirmanici_beden")


def kol():
    p = Parca()
    p.govde([(-0.5, 0.062, 0.062), (0.0, 0.07, 0.07), (0.5, 0.058, 0.058)], "#FFF1CE", dilim=8, kontur=0.02)
    p.yaz("tirmanici_kol")


def el():
    p = Parca()
    p.govde([(-0.1, 0.06, 0.06), (-0.03, 0.105, 0.09), (0.06, 0.1, 0.085), (0.1, 0.055, 0.05)], "#FFE177", dilim=8)
    p.yaz("tirmanici_el")


for uret in (beden, kol, el):
    uret()
