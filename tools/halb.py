"""Halbiert die vierfachen Bilder aus assets/roh_k4 nach assets/roh_k2: der Bildsatz für Handys (weniger Speicher, schneller geladen).
Danach: python tools/atlas.py assets/roh_k2 assets/bilder/atlas_k2 8 2048.   Aufruf: python tools/halb.py
Planet 2 hat eigene Ordner: python tools/halb.py assets/roh_p2_k4 assets/roh_p2_k2"""
import glob, os, sys
import numpy as np
from PIL import Image
VON = sys.argv[1].rstrip("/") if len(sys.argv) > 1 else "assets/roh_k4"
NACH = sys.argv[2].rstrip("/") if len(sys.argv) > 2 else "assets/roh_k2"
os.makedirs(NACH, exist_ok=True); open(NACH + "/.gdignore", "w").close()
for alt in glob.glob(NACH + "/*.png"): os.remove(alt)
for pfad in sorted(glob.glob(VON + "/*.png")):
    a = np.array(Image.open(pfad).convert("RGBA")).astype(np.float32) / 255
    a[:, :, :3] *= a[:, :, 3:4]                                   # Farbe mit der Deckkraft gewichten: sonst dunkle Säume an den Kanten
    b = Image.fromarray((a * 255 + .5).astype(np.uint8), "RGBA")
    b = b.resize((max(1, b.width // 2), max(1, b.height // 2)), Image.LANCZOS)
    c = np.array(b).astype(np.float32) / 255; al = np.maximum(c[:, :, 3:4], 1e-4); c[:, :, :3] = np.clip(c[:, :, :3] / al, 0, 1)
    Image.fromarray((c * 255 + .5).astype(np.uint8), "RGBA").save(NACH + "/" + os.path.basename(pfad))
print(len(glob.glob(NACH + "/*.png")), "Bilder halbiert")
