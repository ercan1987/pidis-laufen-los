"""Halbiert die vierfachen Bilder aus assets/roh_k4 nach assets/roh_k2: der Bildsatz für Handys (weniger Speicher, schneller geladen).
Danach: python tools/atlas.py assets/roh_k2 assets/bilder/atlas_k2 8 2048.   Aufruf: python tools/halb.py"""
import glob, os
import numpy as np
from PIL import Image
os.makedirs("assets/roh_k2", exist_ok=True); open("assets/roh_k2/.gdignore", "w").close()
for alt in glob.glob("assets/roh_k2/*.png"): os.remove(alt)
for pfad in sorted(glob.glob("assets/roh_k4/*.png")):
    a = np.array(Image.open(pfad).convert("RGBA")).astype(np.float32) / 255
    a[:, :, :3] *= a[:, :, 3:4]                                   # Farbe mit der Deckkraft gewichten: sonst dunkle Säume an den Kanten
    b = Image.fromarray((a * 255 + .5).astype(np.uint8), "RGBA")
    b = b.resize((max(1, b.width // 2), max(1, b.height // 2)), Image.LANCZOS)
    c = np.array(b).astype(np.float32) / 255; al = np.maximum(c[:, :, 3:4], 1e-4); c[:, :, :3] = np.clip(c[:, :, :3] / al, 0, 1)
    Image.fromarray((c * 255 + .5).astype(np.uint8), "RGBA").save(pfad.replace("roh_k4", "roh_k2"))
print(len(glob.glob("assets/roh_k2/*.png")), "Bilder halbiert")
