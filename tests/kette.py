"""Prüflauf im echten Browser: Ein Spielzeug der Probe spielt sich selbst durch seine ganze Leiter (?selbst=2).
python3 tests/kette.py AUSGABE SPIEL [quer|hoch] [ab_stufe] [bis_stufe]      SPIEL: 1 bis 10, Reihenfolge wie Aufgaben.SPIELE
Je Aufgabe zwei Bilder: a = kurz nach dem Öffnen, z = am Ende mit dem Zettel. Meldet Konsolenfehler, hängende Aufgaben und was wiederholt werden musste.
Endet mit einer Zeile "KETTE spiel: n Aufgaben, Fehler: m"."""
import sys, http.server, threading, functools, time, pathlib
from playwright.sync_api import sync_playwright
out, nr = sys.argv[1], int(sys.argv[2])
hoch = len(sys.argv) > 3 and sys.argv[3] == "hoch"
ab = int(sys.argv[4]) if len(sys.argv) > 4 else 0
bis = int(sys.argv[5]) if len(sys.argv) > 5 else 999
D = pathlib.Path(__file__).resolve().parent.parent / "docs"
class H(http.server.SimpleHTTPRequestHandler):
    def log_message(self, *a): pass
s = http.server.ThreadingHTTPServer(("127.0.0.1", 0), functools.partial(H, directory=str(D)))
threading.Thread(target=s.serve_forever, daemon=True).start()
zeilen, fehler, faellig = [], [], []
def konsole(m):
    t = m.text
    if any(x in t for x in ("GL Driver", "Godot Engine", "OpenGL API", "GPU stall", "Build configuration")): return
    if t.startswith("SELBST"):
        zeilen.append(t); a = t.split()
        if a[1] == "FERTIG": faellig.append((time.time() + 1.7, "%s_%02d_z" % (a[2], int(a[3]))))
        if a[1] == "ZU": faellig.append((time.time() + 1.6, "%s_%02d_a" % (a[2], int(a[3]))))
        if a[1] in ("HAENGT", "NOCHMAL"): fehler.append(t)
    else: fehler.append("KONSOLE " + t[:300])
with sync_playwright() as p:
    br = p.chromium.launch(executable_path="/usr/bin/google-chrome", args=["--use-gl=angle", "--use-angle=swiftshader", "--enable-unsafe-swiftshader", "--ignore-gpu-blocklist", "--autoplay-policy=no-user-gesture-required"])
    if hoch:
        ger = dict(p.devices["Pixel 7"]); ger.pop("default_browser_type", None); pg = br.new_context(**ger).new_page()
    else: pg = br.new_page(viewport={"width": 1280, "height": 720})
    pg.on("console", konsole)
    pg.on("pageerror", lambda e: fehler.append("ABSTURZ " + str(e)[:300]))
    pg.goto(f"http://127.0.0.1:{s.server_port}/?probe=1&spiel={nr}&stufe={ab}&selbst=2")
    pg.wait_for_function("!document.getElementById('l')", timeout=120000)
    faellig.append((time.time() + 2.6, "start_%02d_a" % ab))
    ende = time.time() + 1500; letzte = time.time(); n = 0
    while time.time() < ende:
        pg.wait_for_timeout(100)
        for f in [f for f in faellig if f[0] <= time.time()]:
            faellig.remove(f); pg.screenshot(path=f"{out}/{'h' if hoch else 'q'}_{f[1]}.jpg", type="jpeg", quality=70)
        if len(zeilen) > n: n = len(zeilen); letzte = time.time()
        zu = [z for z in zeilen if z.split()[1] == "ZU"]
        if any(z.split()[1] in ("ENDE", "HAENGT") for z in zeilen) or len(zu) >= bis - ab: break
        if time.time() - letzte > 120: fehler.append("STILLSTAND nach " + (zeilen[-1] if zeilen else "Start")); break
    time.sleep(.3)
    zu = [z for z in zeilen if z.split()[1] == "ZU"]
    for f in fehler: print("  ", f)
    print("KETTE %s %s: %d Aufgaben%s, Fehler: %d" % (nr, "hoch" if hoch else "quer", len(zu), (", Herzen " + zu[-1].split()[-1]) if zu else "", len(fehler)))
    br.close()
