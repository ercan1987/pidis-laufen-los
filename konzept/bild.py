"""Konzeptbild für das Aufbauspiel (kein Spielcode). Aufruf aus dem Hauptordner: python konzept/bild.py"""
import cairocffi as c, math, random, os
from fontTools.ttLib import TTFont
for n in ("titel", "text"):
    f = TTFont(f"assets/schrift/{n}.woff2"); f.flavor = None; f.save(os.path.expanduser(f"~/.fonts/pidi-{n}.ttf")); print(f["name"].getDebugName(1))
os.system("fc-cache -f")
W, H = 1800, 1120; R = random.Random(4); T = (.12, .08, .13)
F = c.ImageSurface(c.FORMAT_ARGB32, W, H); x = c.Context(F); x.set_line_join(c.LINE_JOIN_ROUND); x.set_line_cap(c.LINE_CAP_ROUND)
TW, TH, NI, NJ, OX, OY = 116, 58, 13, 12, 880, 170
def iso(i, j, z=0): return OX + (i - j) * TW / 2, OY + (i + j) * TH / 2 - z
def viel(p, farbe, rand=4, tinte=T):
    x.new_path(); [x.line_to(*q) for q in p]; x.close_path(); x.set_source_rgba(*farbe); x.fill_preserve()
    if rand: x.set_source_rgb(*tinte); x.set_line_width(rand); x.stroke()
    x.new_path()
def verlauf(a, b, y0, y1):
    v = c.LinearGradient(0, y0, 0, y1); v.add_color_stop_rgb(0, *a); v.add_color_stop_rgb(1, *b); x.set_source(v)
_b = {}
def bild(n, mx, fuss, hoch, spiegel=False, dreh=0):
    s = _b.setdefault(n, c.ImageSurface.create_from_png(f"assets/bilder/{n}.png")); k = hoch / s.get_height()
    x.save(); x.translate(mx, fuss); x.rotate(dreh); x.scale(-k if spiegel else k, k); x.translate(-s.get_width() / 2, -s.get_height()); x.set_source_surface(s); x.get_source().set_filter(c.FILTER_BEST); x.paint(); x.restore()
def text(t, mx, my, gr, farbe=(1, 1, 1), rand=0, art="Bowlby One"):
    x.select_font_face(art, c.FONT_SLANT_NORMAL, c.FONT_WEIGHT_BOLD if art == "Nunito" else c.FONT_WEIGHT_NORMAL); x.set_font_size(gr)
    e = x.text_extents(t); x.move_to(mx - e[2] / 2 - e[0], my - e[3] / 2 - e[1]); x.text_path(t)
    if rand: x.set_source_rgb(*T); x.set_line_width(rand); x.stroke_preserve()
    x.set_source_rgb(*farbe); x.fill()
def rund(a, b, w, h, r, farbe, rand=5, tief=6):
    def p(dy):
        x.new_path()
        for q, s in ((( a+w-r, b+r+dy), -90), ((a+w-r, b+h-r+dy), 0), ((a+r, b+h-r+dy), 90), ((a+r, b+r+dy), 180)): x.arc(*q, r, math.radians(s), math.radians(s + 90))
        x.close_path()
    if tief: p(tief); x.set_source_rgb(*T); x.fill()
    p(0); x.set_source_rgba(*farbe); x.fill_preserve(); x.set_source_rgb(*T); x.set_line_width(rand); x.stroke()
def schatten(mx, my, b):
    x.save(); x.translate(mx, my); x.scale(1, .42); x.arc(0, 0, b, 0, 7); x.restore(); x.set_source_rgba(.05, .15, .02, .25); x.fill()
def blase(t, mx, my, gr=36, farbe=(1, .97, .88, 1), symbol=None):
    x.select_font_face("Bowlby One"); x.set_font_size(gr); b = x.text_extents(t)[4] + 34 + (gr * 1.15 if symbol else 0); h = gr * 1.6
    rund(mx - b / 2, my - h / 2, b, h, 18, farbe, 5, 0)
    viel([(mx - 13, my + h / 2 - 3), (mx + 13, my + h / 2 - 3), (mx, my + h / 2 + 18)], farbe, 5); x.rectangle(mx - 11, my + h / 2 - 9, 22, 8); x.set_source_rgba(*farbe); x.fill()
    text(t, mx - (gr * .58 if symbol else 0), my, gr, T)
    if symbol: symbol(mx + b / 2 - gr * .85, my, gr * .42)
def apfel(a, b, r):
    x.move_to(a, b - r); x.line_to(a + r * .3, b - r * 1.6); x.set_source_rgb(.3, .18, .08); x.set_line_width(max(2, r * .25)); x.stroke()
    x.arc(a, b, r, 0, 7); x.set_source_rgb(.93, .16, .18); x.fill_preserve(); x.set_source_rgb(*T); x.set_line_width(max(1.6, r * .22)); x.stroke(); x.arc(a - r * .35, b - r * .35, r * .25, 0, 7); x.set_source_rgba(1, 1, 1, .8); x.fill()
def quader(i, j, di, dj, z0, z1, oben, links, rechts):
    A, B, C, D = iso(i, j, z1), iso(i + di, j, z1), iso(i + di, j + dj, z1), iso(i, j + dj, z1)
    b, u, d = iso(i + di, j, z0), iso(i + di, j + dj, z0), iso(i, j + dj, z0)
    viel([D, C, u, d], links); viel([B, C, u, b], rechts); viel([A, B, C, D], oben)
def haus(i, j, dach, wand=(1, .93, .8)):
    a, e, z, g = .12, .88, 58, 104; schatten(*iso(i + .62, j + .62), 62)
    L = (*[k * .97 for k in wand], 1); K = (*[k * .82 for k in wand], 1); d1 = (*dach, 1); d2 = (*[k * .78 for k in dach], 1)
    viel([iso(i+a, j+e, z), iso(i+e, j+e, z), iso(i+e, j+e), iso(i+a, j+e)], L)
    viel([iso(i+e, j+a, z), iso(i+e, j+.5, g), iso(i+e, j+e, z), iso(i+e, j+e), iso(i+e, j+a)], K)
    viel([iso(i+a-.08, j+.5, g + 4), iso(i+e+.08, j+.5, g + 4), iso(i+e+.08, j+e+.1, z - 6), iso(i+a-.08, j+e+.1, z - 6)], d1)
    viel([iso(i+a-.08, j+.5, g + 4), iso(i+e+.08, j+.5, g + 4), iso(i+e+.08, j+a-.1, z - 6), iso(i+a-.08, j+a-.1, z - 6)], d2) if False else None
    viel([iso(i+.38, j+e, 40), iso(i+.62, j+e, 40), iso(i+.62, j+e), iso(i+.38, j+e)], (.5, .3, .16, 1), 3)
    viel([iso(i+e, j+.36, 44), iso(i+e, j+.62, 44), iso(i+e, j+.62, 20), iso(i+e, j+.36, 20)], (.55, .85, 1, 1), 3)
def apfelbaum(i, j, h=112):
    a, b = iso(i + .5, j + .5); schatten(a + 6, b, 38); bild("baum", a, b + 10, h)
    for da, db in ((-18, -48), (12, -60), (20, -34), (-4, -34), (-2, -76)): apfel(a + da * h / 112, b + db * h / 112, 6.5)
def pidi(i, j, h=54, spiegel=False, art="pidi", last=None):
    a, b = iso(i, j); schatten(a, b, 19); bild(art, a, b + 4, h, spiegel)
    if last:
        x.rectangle(a - 21, b - h - 15, 42, 20); x.set_source_rgb(.8, .56, .3); x.fill_preserve(); x.set_source_rgb(*T); x.set_line_width(3.5); x.stroke()
        for k in range(last): apfel(a - 14 + (k % 4) * 9.5, b - h - 18 - (k // 4) * 9, 6)
# Meer
verlauf((.35, .78, .98), (.1, .42, .82), 0, H); x.paint()
for k in range(70):
    a, b = R.random() * W, R.random() * H; x.arc(a, b, 15, math.pi * 1.15, math.pi * 1.85); x.set_source_rgba(1, 1, 1, .28); x.set_line_width(4); x.stroke()
# Insel
def insel(g, z, farbe, rand=0):
    p = [iso(-g, -g), iso(NI + g, -g), iso(NI + g, NJ + g), iso(-g, NJ + g)]; viel([(a, b + z) for a, b in p], farbe, 54 if not rand else rand, farbe[:3] if not rand else T)
insel(.35, 74, (1, 1, 1, .35)); insel(.15, 60, (.55, .37, .2, 1)); insel(.1, 34, (.72, .5, .28, 1)); insel(.25, 0, (.98, .87, .6, 1)); insel(-.02, 0, (.47, .83, .26, 1))
WEG = {(i, 6) for i in range(0, 13)} | {(3, j) for j in range(6, 11)} | {(8, j) for j in range(1, 6)} | {(i, 1) for i in range(8, 11)} | {(1, 7), (1, 8)}
FELD = {(i, j) for i in range(4, 8) for j in range(8, 11)}
for i in range(NI):
    for j in range(NJ):
        p = [iso(i, j), iso(i + 1, j), iso(i + 1, j + 1), iso(i, j + 1)]
        if (i, j) in WEG: viel(p, (.96, .81, .54, 1), 1.5, (.84, .66, .4))
        elif (i, j) in FELD:
            viel(p, (.55, .36, .2, 1), 3, (.4, .25, .13))
        else: viel(p, (.52, .87, .29, 1) if (i + j) % 2 else (.47, .83, .26, 1), 1, (.42, .76, .23))
for k in range(46):
    i, j = R.random() * NI, R.random() * NJ
    if (int(i), int(j)) not in WEG | FELD: a, b = iso(i, j); bild(f"blume{1 + k % 3}", a, b, 24)
dinge = []
def dazu(t, f, *a, **k): dinge.append((t, len(dinge), f, a, k))
for i, j in ((0, 3), (1, 4), (0, 4)): dazu(i + j + 1, apfelbaum, i, j)
for i, j in ((0, 9), (0, 10), (1, 10), (1, 9)): dazu(i + j + 1, apfelbaum, i, j)
dazu(10.9, lambda: blase("3", *iso(.9, 3.6, 128), symbol=apfel)); dazu(12.2, lambda: blase("4", *iso(.9, 10.0, 128), symbol=apfel))
for i, j, d in ((5, 4, (.93, .25, .22)), (9, 4, (1, .7, .15)), (10, 4, (.35, .72, .3)), (9, 7, (.68, .42, .9)), (11, 7, (.93, .25, .22)), (9, 2, (.2, .55, .92))): dazu(i + j + 1, haus, i, j, d)
dazu(10.95, lambda: blase("7", *iso(5.5, 4.5, 158), 44, (1, .85, .25, 1), apfel))
def moehren():
    for i, j in sorted(FELD, key=sum):
        a, b = iso(i + .5, j + .5)
        for s in (-1, 0, 1): x.move_to(a, b - 4); x.curve_to(a + s * 6, b - 18, a + s * 12, b - 24, a + s * 13, b - 30); x.set_source_rgb(.2, .62, .15); x.set_line_width(6); x.stroke()
        viel([(a - 10, b - 6), (a + 10, b - 6), (a, b + 15)], (1, .55, .12, 1), 3)
    x.set_dash([18, 12]); x.new_path(); [x.line_to(*q) for q in (iso(4, 8), iso(8, 8), iso(8, 11), iso(4, 11))]; x.close_path(); x.set_source_rgb(1, 1, 1); x.set_line_width(8); x.stroke(); x.set_dash([])
    text("4", *iso(6, 7.72), 40, (1, .85, .2), 10); text("3", *iso(3.72, 9.5), 40, (1, .85, .2), 10)
dazu(13, moehren); dazu(19.6, lambda: blase("4 × 3 = 12", *iso(6, 9.4, 168), 38))
def turm():
    a, b = iso(11, 9.9); schatten(a, b + 4, 62)
    for s in (-40, 40, 0): x.move_to(a + s, b + (10 if s == 0 else 0)); x.line_to(a + s * .8, b - 92); x.set_source_rgb(*T); x.set_line_width(15); x.stroke_preserve(); x.set_source_rgb(.72, .5, .3); x.set_line_width(8); x.stroke()
    x.rectangle(a - 54, b - 196, 108, 108); x.set_source_rgba(.85, .95, 1, 1); x.fill(); x.rectangle(a - 54, b - 154, 108, 66); x.set_source_rgb(.2, .6, .95); x.fill()
    x.save(); x.translate(a, b - 88); x.scale(1, .3); x.arc(0, 0, 54, 0, math.pi); x.restore(); x.set_source_rgb(.2, .6, .95); x.fill_preserve(); x.set_source_rgb(*T); x.set_line_width(5); x.stroke()
    x.move_to(a - 54, b - 196); x.line_to(a - 54, b - 88); x.move_to(a + 54, b - 196); x.line_to(a + 54, b - 88); x.set_line_width(5); x.stroke()
    viel([(a - 68, b - 192), (a, b - 246), (a + 68, b - 192), (a, b - 172)], (.93, .25, .22, 1), 5)
dazu(21, turm)
def bahn():
    P = [(0.2 + t * 6.6, .55, 52 + 74 * math.sin(t * 6.6 - .5) * (1 - t * .35) + 34 * (1 - t)) for t in [k / 60 for k in range(61)]]
    for k in range(0, 61, 6):
        i, j, z = P[k]; x.move_to(*iso(i, j)); x.line_to(*iso(i, j, z)); x.set_source_rgb(*T); x.set_line_width(11); x.stroke_preserve(); x.set_source_rgb(.8, .56, .3); x.set_line_width(5); x.stroke()
    for f, w, dz in ((T, 24, 0), ((.93, .25, .22), 15, 0), ((1, .8, .75), 4, 3)):
        x.new_path(); [x.line_to(*iso(i, j, z + dz)) for i, j, z in P]; x.set_source_rgb(*f); x.set_line_width(w); x.stroke()
    for n, k in enumerate((25, 29, 33)):
        i, j, z = P[k]; a, b = iso(i, j, z); q, r = iso(*P[k + 1]); bild("pidi", a, b + 2, 46, dreh=math.atan2(r - b, q - a))
dazu(3, bahn)
def rampe():
    a, b = iso(11.6, 1.9); x.save(); x.translate(a, b); x.scale(1, .5); x.arc(0, 0, 104, 0, 7); x.restore(); x.set_source_rgb(.85, .85, .9); x.fill_preserve(); x.set_source_rgb(*T); x.set_line_width(5); x.stroke(); bild("rakete", a, b + 34, 212)
dazu(13.4, rampe)
for a in ((2.3, 6.5, 54, False, "pidi", 3), (3.5, 8.4, 54, True, "pidi", 4), (6.6, 6.5, 54, False, "pidi", 7), (8.5, 3.4, 54, True), (10.4, 6.6, 54, True), (8.4, 9.2, 54, True, "pidi_helm"), (3.45, 10.4, 52, False, "pidi_helm"), (12.3, 6.4, 54, True), (7.6, 5.5, 50)): dazu(a[0] + a[1] + .3, pidi, *a)
for i, j in ((10, 11), (12, 9), (2, 1.6), (12, 4), (6, 2.4), (4, 2.2), (2, 11)): dazu(i + j + 1, lambda i=i, j=j: (schatten(*iso(i + .5, j + .5), 36), bild("baum", iso(i + .5, j + .5)[0], iso(i + .5, j + .5)[1] + 10, 104)))
for t, _, f, a, k in sorted(dinge, key=lambda d: d[:2]): f(*a, **k)
# Graph-Blase für die Oberstufe
def graph(a, b, w, h, f, titel, farbe, ziel):
    rund(a, b, w, h, 20, (1, .97, .88, 1)); text(titel, a + w / 2, b + 28, 24, T)
    x.move_to(a + 28, b + 50); x.line_to(a + 28, b + h - 24); x.line_to(a + w - 20, b + h - 24); x.set_source_rgb(*T); x.set_line_width(4); x.stroke()
    x.new_path(); [x.line_to(a + 30 + t / 40 * (w - 56), b + h - 28 - f(t / 40) * (h - 92)) for t in range(41)]; x.set_source_rgb(*farbe); x.set_line_width(7); x.stroke()
    x.move_to(*ziel[0]); x.line_to(*ziel[1]); x.set_source_rgb(1, 1, 1); x.set_line_width(5); x.set_dash([4, 12]); x.stroke(); x.set_dash([])
graph(1130, 26, 262, 158, lambda t: .52 + .44 * math.sin(t * 6.6 - .5) * (1 - t * .35), "f(x) ohne Knick", (.93, .2, .2), ((1126, 130), (1064, 190)))
graph(1330, 790, 262, 158, lambda t: t * t * .9 + .05, "Zufluss f(t)", (.13, .45, .86), ((1326, 880), (1004, 700)))
# Leisten
rund(28, 24, 210, 66, 22, (1, .97, .88, 1)); bild("pidi", 68, 86, 56); text("26", 156, 57, 38, T)
rund(258, 24, 210, 66, 22, (1, .97, .88, 1)); bild("stern", 298, 82, 50); text("140", 388, 57, 38, T)
verlauf((.2, .42, .72), (.12, .27, .54), H - 150, H); x.rectangle(0, H - 142, W, 142); x.fill(); x.rectangle(0, H - 148, W, 7); x.set_source_rgb(*T); x.fill()
for k, (n, farbe) in enumerate((("Weg", (.96, .81, .54)), ("Haus", (1, .72, .66)), ("Baum", (.7, .93, .55)), ("Feld", (1, .84, .5)), ("Wasser", (.62, .87, 1)), ("Bahn", (.88, .76, 1)))):
    a = W / 2 - 3 * 190 + k * 190 + 10; rund(a, H - 128, 170, 106, 22, (*farbe, 1)); m = a + 85; b = H - 62
    if n == "Weg": viel([(m, b - 48), (m + 46, b - 25), (m, b - 2), (m - 46, b - 25)], (.98, .87, .62, 1))
    if n == "Haus": viel([(m - 26, b - 28), (m + 26, b - 28), (m + 26, b), (m - 26, b)], (1, .93, .8, 1)); viel([(m - 36, b - 26), (m, b - 54), (m + 36, b - 26)], (.93, .25, .22, 1))
    if n == "Baum": bild("baum", m, b + 4, 60)
    if n == "Feld": [viel([(m - 30 + q * 30 - 9, b - 32), (m - 30 + q * 30 + 9, b - 32), (m - 30 + q * 30, b)], (1, .55, .12, 1)) for q in range(3)]
    if n == "Wasser": x.move_to(m, b - 54); x.curve_to(m + 34, b - 14, m + 20, b + 2, m, b + 2); x.curve_to(m - 20, b + 2, m - 34, b - 14, m, b - 54); x.set_source_rgb(.2, .6, .95); x.fill_preserve(); x.set_source_rgb(*T); x.set_line_width(5); x.stroke()
    if n == "Bahn":
        x.move_to(m - 44, b - 34); x.curve_to(m - 18, b + 28, m + 4, b - 92, m + 44, b - 6)
        x.set_source_rgb(*T); x.set_line_width(16); x.stroke_preserve(); x.set_source_rgb(.93, .25, .22); x.set_line_width(8); x.stroke()
    text(n, m, H - 40, 24, T)
F.write_to_png("konzept/aufbauspiel.png")
