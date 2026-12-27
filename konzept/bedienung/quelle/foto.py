"""Entwurfsblatt als Bild: python foto.py blatt1.html ziel.jpg [Schärfe, z. B. 1.5]. Im Ordner dieser Datei aufrufen."""
import sys, pathlib
from playwright.sync_api import sync_playwright
hier = pathlib.Path(__file__).resolve().parent
with sync_playwright() as p:
    br = p.chromium.launch(executable_path="/usr/bin/google-chrome", args=["--allow-file-access-from-files"])
    pg = br.new_page(viewport={"width": 1280, "height": 800}, device_scale_factor=float(sys.argv[3]) if len(sys.argv) > 3 else 1.5)
    pg.goto((hier / sys.argv[1]).as_uri()); pg.wait_for_timeout(600)
    pg.screenshot(path=sys.argv[2], full_page=True, type="jpeg", quality=88)
    br.close()
