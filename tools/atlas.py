"""Packt alle Bilder aus assets/roh/ zugeschnitten in ein einziges Bild: assets/bilder/atlas.png mit atlas.json.
Für die Knetwelt: python tools/atlas.py assets/roh_knete assets/bilder/atlas_knete
Für die gerenderten Modelle (vierfach): python tools/atlas.py assets/roh_k4 assets/bilder/atlas_k4 16 4096
So zeichnet das Spiel die ganze Insel mit wenigen Aufrufen und ohne leere Ränder. Aufruf: python tools/atlas.py"""
import glob, json, os, sys
from PIL import Image

QUELLE = sys.argv[1] if len(sys.argv) > 1 else "assets/roh"
ZIEL = sys.argv[2] if len(sys.argv) > 2 else "assets/bilder/atlas"

RAND = int(sys.argv[3]) if len(sys.argv) > 3 else 4          # Abstand zwischen den Bildern: bei verkleinert gezeichneten Bildern mehr
BREIT = int(sys.argv[4]) if len(sys.argv) > 4 else 2048
teile = []
for pfad in sorted(glob.glob(QUELLE + "/*.png")):
    name = os.path.basename(pfad)[:-4]
    bild = Image.open(pfad).convert("RGBA")
    kasten = bild.getbbox()
    teile.append((name, bild.crop(kasten), kasten, bild.size))
teile.sort(key=lambda t: -t[1].height)
x = y = zeile = 0
orte = {}
for name, bild, kasten, ganz in teile:
    if x + bild.width + RAND > BREIT: x, y, zeile = 0, y + zeile + RAND, 0
    orte[name] = (x, y)
    x += bild.width + RAND
    zeile = max(zeile, bild.height)
hoch = 1
while hoch < y + zeile: hoch *= 2
if BREIT > 2048 or RAND >= 8: hoch = (y + zeile + 15) // 16 * 16      # gerenderte Bildsätze: nur so hoch wie nötig, das spart Speicher
atlas = Image.new("RGBA", (BREIT, hoch), (0, 0, 0, 0))
daten = {}
for name, bild, kasten, ganz in teile:
    atlas.paste(bild, orte[name])
    # [x, y, b, h im Atlas, Rand links, Rand oben, ganze Breite, ganze Höhe]
    daten[name] = [orte[name][0], orte[name][1], bild.width, bild.height, kasten[0], kasten[1], ganz[0], ganz[1]]
atlas.save(ZIEL + ".png")
json.dump(daten, open(ZIEL + ".json", "w"), separators=(",", ":"))
print(len(teile), "Bilder,", atlas.size, "genutzt bis Zeile", y + zeile)
