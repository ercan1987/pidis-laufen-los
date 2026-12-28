"""Setzt aus dem gerenderten Körper und den beiden Fäusten ein ganzes Bild von Pidi zusammen: assets/roh_k4/pidi.png.
Die Leiste, die Karten der Gebäude und das Minispiel zeigen damit dieselbe freigegebene Figur wie die Insel.
pidi_helm und pidi_all sind vorerst dasselbe Bild, bis die Kleidung freigegeben ist. Aufruf: python tools/pidi_ganz.py"""
import json
from PIL import Image
R = "assets/roh_k4/"; M = json.load(open("assets/bilder/pidi_k4.json"))
f = Image.new("RGBA", (320, 384), (0, 0, 0, 0)); hand = Image.open(R + "pidi_hand_v.png").convert("RGBA")
def setze(ort, gr):
    q = hand.resize((int(128 * gr), int(128 * gr)), Image.LANCZOS)
    f.alpha_composite(q, (int(160 + ort[0] * 4 - q.width / 2), int(344 + ort[1] * 4 - q.height / 2)))
setze(M["fern"], .92); f.alpha_composite(Image.open(R + "pidi_v.png").convert("RGBA")); setze(M["nah"], 1.0)
f = f.crop(f.getbbox())          # knapp zugeschnitten wie das alte Bild: Leiste und Minispiel geben die Höhe der Figur vor
for name in ("pidi", "pidi_helm", "pidi_all"): f.save(R + name + ".png")
print("pidi, pidi_helm, pidi_all geschrieben")
