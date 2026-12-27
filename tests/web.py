"""Spielt die Webversion im echten Browser durch: python tests/web.py AUSGABE BREITExHOEHE skript [?frage] [stand.json]
Skript: Schritte mit ; getrennt: warte 2 | klick x y | zieh x1 y1 x2 y2 | bild name   (Koordinaten in Browserpixeln)"""
import sys, http.server, threading, functools, time, pathlib
from playwright.sync_api import sync_playwright
out, gr, skript = sys.argv[1:4]; frage = sys.argv[4] if len(sys.argv) > 4 else ""
stand = open(sys.argv[5]).read() if len(sys.argv) > 5 else ""
b, h = map(int, gr.split("x")); D = pathlib.Path(__file__).resolve().parent.parent / "docs"
class H(http.server.SimpleHTTPRequestHandler):
    def log_message(self, *a): pass
s = http.server.ThreadingHTTPServer(("127.0.0.1", 0), functools.partial(H, directory=str(D)))
threading.Thread(target=s.serve_forever, daemon=True).start()
with sync_playwright() as p:
    br = p.chromium.launch(executable_path="/usr/bin/google-chrome", args=["--use-gl=angle", "--use-angle=swiftshader", "--enable-unsafe-swiftshader", "--ignore-gpu-blocklist", "--autoplay-policy=no-user-gesture-required"])
    pg = br.new_page(viewport={"width": b, "height": h}, has_touch=b < h, device_scale_factor=float(__import__("os").environ.get("PIDIS_DPR", 1)))    # PIDIS_DPR=2: scharfer Bildschirm wie am Mac
    if stand: pg.add_init_script("window.pidisStand = %s" % __import__("json").dumps(stand))
    pg.on("console", lambda m: None if any(x in m.text for x in ("GL Driver", "Godot Engine", "OpenGL API", "GPU stall")) else print("KONSOLE", m.text[:300]))
    pg.on("pageerror", lambda e: print("ABSTURZ", str(e)[:300]))
    pg.goto(f"http://127.0.0.1:{s.server_port}/{frage}")
    pg.wait_for_function("!document.getElementById('l')", timeout=90000); time.sleep(1.2)
    for z in skript.split(";"):
        a = z.split()
        if not a: continue
        if a[0] == "warte": time.sleep(float(a[1]))
        elif a[0] == "klick": pg.mouse.move(*map(float, a[1:3])); pg.mouse.down(); time.sleep(.12); pg.mouse.up(); time.sleep(.15)
        elif a[0] == "zieh":
            x = list(map(float, a[1:])); pg.mouse.move(x[0], x[1]); pg.mouse.down(); time.sleep(.15); pg.mouse.move(x[2], x[3], steps=6); time.sleep(.2); pg.mouse.up(); time.sleep(.2)
        elif a[0] == "bild": pg.screenshot(path=f"{out}/{a[1]}.jpg", type="jpeg", quality=80)
    print("fps", pg.evaluate("new Promise(r=>{let n=0,t=performance.now();const f=()=>{n++;performance.now()-t<2000?requestAnimationFrame(f):r(n/2)};f()})"))
    br.close()
