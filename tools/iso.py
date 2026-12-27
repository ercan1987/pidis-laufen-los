"""Zeichnet alle Bilder für Planet 1: Dinge, Natur, Gebäude, Zeichen. Aufruf aus dem Hauptordner: python tools/iso.py
Ein Feld ist eine Raute von 128 x 64. Bilder für 1 Feld sind 192 x 256 groß, die Feldmitte liegt bei (96 | 200).
Bilder für 2 x 2 Felder sind 384 x 512 groß, die Mitte der vier Felder liegt bei (192 | 380)."""
import cairocffi as c, math, random

Z = "assets/roh/"
T = (.12, .08, .13)
HOLZ, HOLZ_D, HOLZ_H = (.74, .52, .3), (.56, .37, .2), (.87, .68, .42)
CREME = (1, .93, .8)


def neu(g=1):
    f = c.ImageSurface(c.FORMAT_ARGB32, 192 * g, 256 * g)
    x = c.Context(f)
    x.translate(96 * g, 200 if g == 1 else 380)
    x.set_line_join(c.LINE_JOIN_ROUND); x.set_line_cap(c.LINE_CAP_ROUND)
    return f, x

def zeichen(gr=72):
    f = c.ImageSurface(c.FORMAT_ARGB32, gr, gr)
    x = c.Context(f)
    x.translate(gr / 2, gr / 2)
    x.set_line_join(c.LINE_JOIN_ROUND); x.set_line_cap(c.LINE_CAP_ROUND)
    return f, x

def P(u, v, z=0, g=1): return ((u - v) * 64, (u + v - g) * 32 - z)

def farbe(x, f): x.set_source_rgba(*f) if len(f) == 4 else x.set_source_rgb(*f)

def fuellen(x, f, rand=4):
    farbe(x, f)
    if rand:
        x.fill_preserve(); x.set_source_rgb(*T); x.set_line_width(rand); x.stroke()
    else: x.fill()

def viel(x, p, f, rand=4):
    x.new_path()
    for q in p: x.line_to(*q)
    x.close_path(); fuellen(x, f, rand)

def kreis(x, a, b, r, f, rand=4):
    x.new_path(); x.arc(a, b, r, 0, 7); fuellen(x, f, rand)

def oval(x, a, b, rx, ry, f, rand=4):
    x.save(); x.translate(a, b); x.scale(rx, ry); x.new_path(); x.arc(0, 0, 1, 0, 7); x.restore(); fuellen(x, f, rand)

def linie(x, p, f, breit, rand=0):
    for w, col in ((breit + rand * 2, T), (breit, f)) if rand else ((breit, f),):
        x.new_path()
        for q in p: x.line_to(*q)
        farbe(x, col); x.set_line_width(w); x.stroke()

def schatten(x, a, b, breit):
    oval(x, a, b, breit, breit * .42, (.05, .15, .02, .22), 0)

def hell(f, k): return tuple(min(1, v * k) for v in f)


# ---------- Dinge (Mitte bei a|b, s = 1 ist etwa 44 breit) ----------
def apfel(x, a, b, s=1.0):
    linie(x, [(a, b - 15 * s), (a + 5 * s, b - 25 * s)], (.35, .2, .1), 5 * s)
    oval(x, a + 11 * s, b - 22 * s, 8 * s, 4.5 * s, (.3, .72, .2), 2.5 * s)
    kreis(x, a, b, 19 * s, (.93, .16, .18), 3.5 * s)
    kreis(x, a - 7 * s, b - 7 * s, 5 * s, (1, 1, 1, .75), 0)

def beere(x, a, b, s=1.0):
    oval(x, a + 3 * s, b - 20 * s, 10 * s, 5 * s, (.3, .72, .2), 2.5 * s)
    for da, db in ((-10, 2), (10, 2), (0, -11), (0, 13)):
        kreis(x, a + da * s, b + db * s, 11 * s, (.45, .25, .8), 3 * s)
        kreis(x, a + (da - 4) * s, b + (db - 4) * s, 3 * s, (1, 1, 1, .7), 0)

def blume(x, a, b, s=1.0):
    for i in range(5):
        w = i * math.tau / 5 - 1.57
        kreis(x, a + 13 * s * math.cos(w), b + 13 * s * math.sin(w), 10 * s, (1, .5, .72), 3 * s)
    kreis(x, a, b, 8.5 * s, (1, .82, .2), 3 * s)

def stamm(x, a, b, s=1.0):
    x.save(); x.translate(a, b); x.rotate(-.22); x.scale(s, s)
    x.new_path(); x.rectangle(-24, -11, 40, 22); fuellen(x, HOLZ_D, 3.5)
    oval(x, -24, 0, 6, 11, HOLZ_D, 3.5)
    oval(x, 16, 0, 7, 11, HOLZ_H, 3.5); oval(x, 16, 0, 3, 5, HOLZ, 2)
    linie(x, [(-14, -4), (2, -4)], (.42, .27, .14), 2.5)
    x.restore()

def stein(x, a, b, s=1.0):
    viel(x, [(a + da * s, b + db * s) for da, db in ((-21, 8), (-15, -11), (-2, -18), (15, -13), (22, 3), (13, 16), (-10, 17))], (.68, .7, .76), 3.5 * s)
    viel(x, [(a + da * s, b + db * s) for da, db in ((-13, -6), (-2, -13), (9, -9), (-3, -3))], (.86, .88, .92), 0)

def wasser(x, a, b, s=1.0):
    x.new_path(); x.arc(a, b - 9 * s, 17 * s, math.pi, 0); x.set_source_rgb(*T); x.set_line_width(3.5 * s); x.stroke()
    viel(x, [(a - 19 * s, b - 9 * s), (a + 19 * s, b - 9 * s), (a + 14 * s, b + 19 * s), (a - 14 * s, b + 19 * s)], (.62, .66, .72), 3.5 * s)
    oval(x, a, b - 9 * s, 19 * s, 7 * s, (.25, .62, .96), 3.5 * s)
    oval(x, a - 6 * s, b - 10 * s, 6 * s, 2.2 * s, (1, 1, 1, .7), 0)

def brett(x, a, b, s=1.0):
    x.save(); x.translate(a, b); x.rotate(-.3); x.scale(s, s)
    for db, f in ((7, HOLZ), (-7, HOLZ_H)):
        x.new_path(); x.rectangle(-24, db - 7, 48, 13); fuellen(x, f, 3.5)
        linie(x, [(-14, db - 1), (6, db - 1)], HOLZ_D, 2)
    x.restore()

def saft(x, a, b, s=1.0):
    viel(x, [(a - 5 * s, b - 22 * s), (a + 5 * s, b - 22 * s), (a + 5 * s, b - 11 * s), (a + 14 * s, b - 2 * s), (a + 14 * s, b + 21 * s), (a - 14 * s, b + 21 * s), (a - 14 * s, b - 2 * s), (a - 5 * s, b - 11 * s)], (1, .72, .15), 3.5 * s)
    x.new_path(); x.rectangle(a - 6 * s, b - 27 * s, 12 * s, 6 * s); fuellen(x, HOLZ, 3 * s)
    x.new_path(); x.rectangle(a - 13 * s, b + 2 * s, 26 * s, 12 * s); fuellen(x, (1, .97, .88), 2.5 * s)
    kreis(x, a, b + 8 * s, 4 * s, (.93, .16, .18), 0)

def kuchen(x, a, b, s=1.0):
    viel(x, [(a - 16 * s, b + 2 * s), (a + 16 * s, b + 2 * s), (a + 11 * s, b + 21 * s), (a - 11 * s, b + 21 * s)], (.8, .55, .3), 3.5 * s)
    for da in (-8, 0, 8): linie(x, [(a + da * s, b + 6 * s), (a + da * .7 * s, b + 18 * s)], HOLZ_D, 2 * s)
    x.new_path()
    x.move_to(a - 19 * s, b + 3 * s); x.curve_to(a - 24 * s, b - 12 * s, a - 8 * s, b - 20 * s, a, b - 19 * s)
    x.curve_to(a + 8 * s, b - 20 * s, a + 24 * s, b - 12 * s, a + 19 * s, b + 3 * s); x.close_path(); fuellen(x, (1, .62, .78), 3.5 * s)
    kreis(x, a, b - 20 * s, 6.5 * s, (.45, .25, .8), 3 * s)

DINGE = dict(apfel=apfel, beere=beere, blume=blume, stamm=stamm, stein=stein, wasser=wasser, brett=brett, saft=saft, kuchen=kuchen)


# ---------- Bausteine ----------
def quader(x, u, v, du, dv, z0, z1, oben, links, rechts, g=1, rand=4):
    q = lambda a, b, h: P(a, b, h, g)
    viel(x, [q(u, v + dv, z1), q(u + du, v + dv, z1), q(u + du, v + dv, z0), q(u, v + dv, z0)], links, rand)
    viel(x, [q(u + du, v, z1), q(u + du, v + dv, z1), q(u + du, v + dv, z0), q(u + du, v, z0)], rechts, rand)
    viel(x, [q(u, v, z1), q(u + du, v, z1), q(u + du, v + dv, z1), q(u, v + dv, z1)], oben, rand)

def kiste(x, u, v, z0=0, gr=.26, g=1):
    quader(x, u, v, gr, gr, z0, z0 + gr * 60, HOLZ_H, HOLZ, HOLZ_D, g, 3)

def haus(x, dach, wand=CREME, a=.16, e=.84, z=54, gh=96, emblem=None, g=1, o=(0, 0), h0=0, tuer=True, fenster=0, schatt=True):
    """Häuschen über dem Quadrat a..e (in Feldern), um o verschoben, Boden auf Höhe h0. Der First läuft in u-Richtung."""
    q = lambda u, v, h=0: P(o[0] + u, o[1] + v, h + h0, g)
    m = (a + e) / 2
    if schatt: schatten(x, *q(m + .14, m + .14), 62 * (e - a) / .68)
    viel(x, [q(a, e, z), q(e, e, z), q(e, e), q(a, e)], hell(wand, .97))
    viel(x, [q(e, a, z), q(e, m, gh), q(e, e, z), q(e, e), q(e, a)], hell(wand, .8))
    if tuer: viel(x, [q(m - .1, e, min(38, z * .8)), q(m + .1, e, min(38, z * .8)), q(m + .1, e), q(m - .1, e)], (.5, .3, .16), 3)
    for k in range(fenster):
        h = z * .4 + k * 34 - 6
        viel(x, [q(e, m - .12, h + 22), q(e, m + .12, h + 22), q(e, m + .12, h), q(e, m - .12, h)], (.55, .85, 1), 3)
        if k > 0: viel(x, [q(a + .1, e, h + 22), q(a + .3, e, h + 22), q(a + .3, e, h), q(a + .1, e, h)], (.55, .85, 1), 3)
    viel(x, [q(a - .07, m, gh + 4), q(e + .07, m, gh + 4), q(e + .07, e + .09, z - 6), q(a - .07, e + .09, z - 6)], dach)
    viel(x, [q(a + .05, m + .06, gh - 8), q(e - .1, m + .06, gh - 8), q(e - .1, m + .12, gh - 17), q(a + .05, m + .12, gh - 17)], hell(dach, 1.25), 0)
    if emblem:
        ex, ey = q(e, m, z * .5 + (0 if fenster else 6))
        kreis(x, ex, ey, 19, (1, .97, .88), 3.5)
        emblem(x, ex, ey, .6)


# ---------- Dinge und Zeichen als einzelne Bilder ----------
def bilder_dinge():
    for n, fn in DINGE.items():
        f, x = zeichen(); fn(x, 0, 2, 1.12); f.write_to_png(Z + "d_" + n + ".png")
    f, x = zeichen(); x.new_path()   # Herz
    x.move_to(0, 24); x.curve_to(-38, -4, -20, -34, 0, -12); x.curve_to(20, -34, 38, -4, 0, 24); fuellen(x, (1, .35, .45), 4)
    kreis(x, -10, -10, 4.5, (1, 1, 1, .7), 0); f.write_to_png(Z + "z_herz.png")
    f, x = zeichen(); x.rotate(-.6)   # Hammer
    x.new_path(); x.rectangle(-4, -8, 8, 36); fuellen(x, HOLZ, 3.5)
    x.new_path(); x.rectangle(-18, -24, 36, 18); fuellen(x, (.62, .66, .72), 3.5); f.write_to_png(Z + "z_hammer.png")
    f, x = zeichen(); x.rotate(.6)    # Schaufel
    x.new_path(); x.rectangle(-3.5, -28, 7, 34); fuellen(x, HOLZ, 3.5)
    x.new_path(); x.move_to(-13, 4); x.line_to(13, 4); x.line_to(13, 18); x.curve_to(10, 30, -10, 30, -13, 18); x.close_path(); fuellen(x, (.62, .66, .72), 3.5)
    x.new_path(); x.rectangle(-9, -32, 18, 7); fuellen(x, HOLZ_D, 3.5); f.write_to_png(Z + "z_schaufel.png")
    f, x = zeichen()                  # Schloss
    x.new_path(); x.arc(0, -8, 13, math.pi, 0); x.set_source_rgb(*T); x.set_line_width(11); x.stroke_preserve(); x.set_source_rgb(.75, .78, .84); x.set_line_width(5); x.stroke()
    x.new_path(); x.rectangle(-20, -8, 40, 32); fuellen(x, (1, .78, .2), 4); kreis(x, 0, 6, 5, T, 0); f.write_to_png(Z + "z_schloss.png")
    f, x = zeichen()                  # Lupe
    linie(x, [(10, 10), (26, 26)], HOLZ, 8, 3); kreis(x, -6, -6, 20, (.75, .92, 1), 5); kreis(x, -12, -12, 5, (1, 1, 1, .8), 0); f.write_to_png(Z + "z_lupe.png")
    f, x = zeichen()                  # Sonne
    for i in range(8):
        w = i * math.tau / 8; linie(x, [(22 * math.cos(w), 22 * math.sin(w)), (31 * math.cos(w), 31 * math.sin(w))], (1, .75, .1), 6, 2.5)
    kreis(x, 0, 0, 19, (1, .85, .2), 4); f.write_to_png(Z + "z_sonne.png")
    f, x = zeichen()                  # Mond
    kreis(x, 0, 0, 24, (.95, .95, .8), 4); kreis(x, 10, -8, 20, (0, 0, 0, 0), 0)
    x.set_operator(c.OPERATOR_CLEAR); x.new_path(); x.arc(13, -9, 21, 0, 7); x.fill(); x.set_operator(c.OPERATOR_OVER); f.write_to_png(Z + "z_mond.png")
    f, x = zeichen()                  # Kiste von vorn
    x.new_path(); x.rectangle(-26, -24, 52, 48); fuellen(x, HOLZ_H, 4)
    for b in (-8, 8): linie(x, [(-26, b), (26, b)], HOLZ_D, 3)
    x.new_path(); x.rectangle(-26, -24, 52, 48); x.set_source_rgb(*T); x.set_line_width(4); x.stroke(); f.write_to_png(Z + "z_kiste.png")
    # Weg und weiße Raute
    f = c.ImageSurface(c.FORMAT_ARGB32, 152, 88); x = c.Context(f); x.translate(76, 44)
    viel(x, [(0, -36), (72, 0), (0, 36), (-72, 0)], (.8, .62, .38), 0)
    viel(x, [(0, -32), (64, -1), (0, 30), (-64, -1)], (.97, .84, .58), 0)
    rnd = random.Random(3)
    for i in range(9):
        a, b = rnd.uniform(-34, 34), rnd.uniform(-13, 13); oval(x, a, b, rnd.uniform(2, 4), 1.8, (.84, .68, .44), 0)
    f.write_to_png(Z + "weg.png")
    f = c.ImageSurface(c.FORMAT_ARGB32, 132, 68); x = c.Context(f); x.translate(66, 34)
    viel(x, [(0, -32), (64, 0), (0, 32), (-64, 0)], (1, 1, 1), 0); f.write_to_png(Z + "raute.png")


# ---------- Natur ----------
def einfuegen(x, name, mx, fuss, hoch):
    s = c.ImageSurface.create_from_png(Z + name + ".png"); k = hoch / s.get_height()
    x.save(); x.translate(mx, fuss); x.scale(k, k); x.translate(-s.get_width() / 2, -s.get_height())
    x.set_source_surface(s); x.get_source().set_filter(c.FILTER_BEST); x.paint(); x.restore()

def bilder_natur():
    f, x = neu(); schatten(x, 6, 4, 46)   # Apfelbaum: runde Krone
    viel(x, [(-9, 4), (-6, -52), (6, -52), (9, 4)], HOLZ_D)
    x.new_path()
    for a, b, r in ((-30, -78, 34), (28, -76, 36), (0, -110, 40), (-4, -66, 34)): x.new_sub_path(); x.arc(a, b, r, 0, 7)
    x.set_source_rgb(*T); x.set_line_width(8); x.stroke()
    for a, b, r, col in ((-30, -78, 34, (.3, .68, .22)), (28, -76, 36, (.27, .62, .2)), (0, -110, 40, (.36, .76, .26)), (-4, -66, 34, (.3, .68, .22))): kreis(x, a, b, r, col, 0)
    kreis(x, -14, -124, 12, (.5, .86, .36), 0); f.write_to_png(Z + "n_apfelbaum.png")
    f, x = neu(); schatten(x, 4, 4, 44)   # Beerenbusch
    x.new_path()
    for a, b, r in ((-26, -18, 24), (24, -18, 25), (0, -34, 28)): x.new_sub_path(); x.arc(a, b, r, 0, 7)
    x.set_source_rgb(*T); x.set_line_width(8); x.stroke()
    for a, b, r, col in ((-26, -18, 24, (.2, .52, .24)), (24, -18, 25, (.18, .48, .22)), (0, -34, 28, (.25, .6, .28))): kreis(x, a, b, r, col, 0)
    f.write_to_png(Z + "n_busch.png")
    f, x = neu()                          # Blumenwiese
    oval(x, 0, 0, 44, 19, (.62, .9, .36), 0)
    rnd = random.Random(5)
    for i in range(16):
        a, b = rnd.uniform(-36, 36), rnd.uniform(-10, 12); linie(x, [(a, b), (a + rnd.uniform(-5, 5), b - rnd.uniform(12, 22))], (.2, .6, .16), 4)
    f.write_to_png(Z + "n_wiese.png")
    f, x = neu(); schatten(x, 6, 4, 42)   # Tanne: drei Stufen
    viel(x, [(-8, 6), (-6, -34), (6, -34), (8, 6)], HOLZ_D)
    for b, y0, y1, col in ((46, -24, -86, (.17, .47, .25)), (38, -58, -116, (.2, .54, .28)), (28, -92, -148, (.25, .62, .32))):
        viel(x, [(-b, y0), (-b * .3, y0 - 30), (0, y1), (b * .3, y0 - 30), (b, y0), (0, y0 + 10)], col)
        viel(x, [(-b * .62, y0 - 6), (-b * .2, y0 - 32), (-3, y1 + 16), (-5, y0)], hell(col, 1.22), 0)
    f.write_to_png(Z + "n_tanne.png")
    f, x = neu(); schatten(x, 2, 8, 54)   # Felsen: ein großer und ein kleiner Brocken
    viel(x, [(-46, 10), (-40, -26), (-14, -56), (16, -48), (42, -22), (48, 10), (12, 20), (-22, 18)], (.64, .66, .73))
    viel(x, [(-34, -26), (-14, -50), (14, -43), (0, -22)], (.84, .86, .9), 0)
    viel(x, [(16, -46), (40, -22), (45, 8), (20, -6)], (.5, .52, .6), 0)
    linie(x, [(-22, 4), (-8, -8), (4, 6)], (.5, .52, .6), 3)
    viel(x, [(-58, 16), (-56, -4), (-42, -14), (-28, -6), (-26, 16), (-42, 22)], (.7, .72, .78))
    viel(x, [(-52, -4), (-42, -11), (-33, -5), (-42, 0)], (.86, .88, .92), 0)
    f.write_to_png(Z + "n_fels.png")
    f, x = neu()                          # Teich
    oval(x, 0, 2, 56, 27, (.97, .87, .6), 4); oval(x, 0, 2, 47, 21, (.2, .56, .92), 0); oval(x, -4, 0, 34, 13, (.36, .7, .98), 0)
    for a in (34, 42):
        linie(x, [(a, 10), (a + 2, -26)], (.25, .6, .2), 4); oval(x, a + 2, -30, 4.5, 9, HOLZ_D, 2.5)
    x.new_path(); x.arc(-14, 2, 9, math.pi * 1.15, math.pi * 1.85); x.set_source_rgba(1, 1, 1, .7); x.set_line_width(3); x.stroke()
    f.write_to_png(Z + "n_teich.png")
    f, x = neu(); schatten(x, 4, 6, 40)   # Geschenk: Kiste mit Schleife
    quader(x, .22, .22, .56, .56, 0, 44, (1, .86, .3), (1, .74, .2), (.93, .6, .14))
    q = lambda a, b, h: P(a, b, h)
    viel(x, [q(.44, .78, 44), q(.56, .78, 44), q(.56, .78, 0), q(.44, .78, 0)], (.93, .2, .25), 3)      # Band links herunter
    viel(x, [q(.78, .44, 44), q(.78, .56, 44), q(.78, .56, 0), q(.78, .44, 0)], (.8, .14, .2), 3)       # Band rechts herunter
    viel(x, [q(.44, .22, 44), q(.56, .22, 44), q(.56, .78, 44), q(.44, .78, 44)], (.98, .3, .32), 3)    # Band über den Deckel
    viel(x, [q(.22, .44, 44), q(.78, .44, 44), q(.78, .56, 44), q(.22, .56, 44)], (.98, .3, .32), 3)
    mx, my = q(.5, .5, 46)
    for v in (-1, 1): viel(x, [(mx, my), (mx + v * 26, my - 24), (mx + v * 30, my - 2)], (.98, .3, .32), 3.5)   # Schleife
    kreis(x, mx, my - 3, 7, (.8, .14, .2), 3)
    f.write_to_png(Z + "n_geschenk.png")
    f, x = zeichen(160)                   # Wolkenbausch: weiß, unten bläulich, zarter Rand. Viele davon ergeben die Wolkendecke
    x.new_path(); x.arc(0, 0, 78, 0, 7); x.set_source_rgb(.8, .88, .97); x.fill()
    x.new_path(); x.arc(0, 0, 78, 0, 7); x.clip()
    x.new_path(); x.arc(-3, -9, 76, 0, 7); x.set_source_rgb(1, 1, 1); x.fill()
    x.reset_clip(); x.new_path(); x.arc(0, 0, 77, 0, 7); x.set_source_rgba(.62, .74, .9, .9); x.set_line_width(3); x.stroke()
    f.write_to_png(Z + "nebel.png")


# ---------- Gebäude ----------
def bilder_bauten():
    rot, gruen, braun, grau, orange, lila, rosa = (.93, .25, .22), (.3, .7, .28), (.62, .42, .24), (.5, .56, .68), (1, .62, .15), (.62, .42, .9), (1, .5, .7)
    # Häuser in drei Stufen
    f, x = neu(); haus(x, rot, a=.22, e=.8, z=42, gh=76, fenster=1); f.write_to_png(Z + "b_haus1.png")
    f, x = neu(); haus(x, rot, a=.15, e=.85, z=54, gh=96, fenster=1)
    quader(x, .3, .3, .12, .12, 78, 112, (.6, .4, .3), (.75, .5, .4), (.6, .4, .3), 1, 3); f.write_to_png(Z + "b_haus2.png")
    f, x = neu(); haus(x, rot, a=.1, e=.9, z=84, gh=128, fenster=2)
    quader(x, .28, .3, .12, .12, 108, 146, (.6, .4, .3), (.75, .5, .4), (.6, .4, .3), 1, 3)
    linie(x, [P(.9, .5, 128), P(.9, .5, 166)], HOLZ_D, 4, 2); viel(x, [P(.9, .5, 166), (P(.9, .5, 166)[0] + 26, P(.9, .5, 166)[1] + 9), P(.9, .5, 148)], (1, .82, .18), 3)
    f.write_to_png(Z + "b_haus3.png")
    # Sammelhütten
    f, x = neu(); haus(x, gruen, a=.24, e=.8, z=40, gh=72, emblem=apfel)
    f.write_to_png(Z + "b_sammler.png")
    f, x = neu(); haus(x, braun, a=.24, e=.8, z=40, gh=72, emblem=stamm)
    f.write_to_png(Z + "b_holz.png")
    f, x = neu(); haus(x, grau, wand=(.9, .9, .92), a=.24, e=.8, z=40, gh=72, emblem=stein)
    f.write_to_png(Z + "b_stein.png")
    # Brunnen
    f, x = neu(); schatten(x, 6, 6, 44)
    x.new_path(); x.rectangle(-32, -30, 64, 30); fuellen(x, (.68, .7, .76), 0); oval(x, 0, 0, 32, 15, (.68, .7, .76))
    linie(x, [(-32, -30), (-32, 0)], T, 4); linie(x, [(32, -30), (32, 0)], T, 4)
    oval(x, 0, -30, 32, 15, (.82, .84, .88)); oval(x, 0, -30, 22, 9.5, (.25, .62, .96), 3)
    for a in (-30, 30): linie(x, [(a, -30), (a, -92)], HOLZ, 7, 3)
    viel(x, [(-46, -88), (0, -118), (46, -88), (40, -80), (-40, -80)], (.25, .55, .9))
    linie(x, [(0, -84), (0, -52)], HOLZ_D, 3); wasser(x, 0, -44, .55); f.write_to_png(Z + "b_brunnen.png")
    # Lager
    f, x = neu(); schatten(x, 4, 6, 60)
    viel(x, [P(.08, .08), P(.92, .08), P(.92, .92), P(.08, .92)], HOLZ_H, 3)
    for u, v in ((.12, .12),): quader(x, u, v, .06, .06, 0, 70, HOLZ, HOLZ, HOLZ_D, 1, 3)
    kiste(x, .2, .2); kiste(x, .5, .2); kiste(x, .2, .5); kiste(x, .34, .3, 16); kiste(x, .52, .54)
    for u, v in ((.12, .84), (.84, .12), (.84, .84)): quader(x, u, v, .06, .06, 0, 70, HOLZ, HOLZ, HOLZ_D, 1, 3)
    quader(x, .04, .04, .92, .92, 70, 80, (1, .8, .3), (.95, .7, .2), (.8, .58, .15)); f.write_to_png(Z + "b_lager.png")
    # Werkstätten
    f, x = neu(); haus(x, orange, a=.16, e=.84, z=50, gh=90, emblem=brett)
    kreis(x, -30, -4, 17, (.8, .82, .86), 3.5); kreis(x, -30, -4, 5, T, 0)
    for i in range(10):
        w = i * math.tau / 10; linie(x, [(-30 + 17 * math.cos(w), -4 + 17 * math.sin(w)), (-30 + 22 * math.cos(w + .25), -4 + 22 * math.sin(w + .25))], T, 3)
    f.write_to_png(Z + "b_saege.png")
    f, x = neu(); haus(x, lila, a=.16, e=.84, z=50, gh=90, emblem=saft)
    x.new_path(); x.rectangle(-48, -6, 26, 30); fuellen(x, HOLZ, 3.5); oval(x, -35, -6, 13, 6, HOLZ_H, 3.5)
    for b in (4, 16): linie(x, [(-48, b), (-22, b)], (.4, .42, .5), 3)
    f.write_to_png(Z + "b_saft.png")
    f, x = neu(); haus(x, rosa, a=.16, e=.84, z=50, gh=90, emblem=kuchen)
    quader(x, .3, .3, .14, .14, 76, 116, (.6, .4, .3), (.75, .5, .4), (.6, .4, .3), 1, 3)
    for a, b, r in ((-2, -130, 9), (6, -146, 12), (-4, -164, 14)): kreis(x, a, b, r, (1, 1, 1, .8), 0)
    f.write_to_png(Z + "b_back.png")
    # Landeplatz: die Kapsel, mit der die Pidis ankamen
    f, x = neu(); schatten(x, 4, 8, 58)
    for a in (-34, 34, 0): linie(x, [(a * .7, -22), (a, 12 if a else 20)], (.5, .54, .62), 7, 3)
    oval(x, 0, -66, 52, 58, (.9, .92, .96)); x.save(); x.new_path(); x.arc(0, -66, 1, 0, 7); x.restore()
    x.save(); x.translate(0, -66); x.scale(52, 58); x.new_path(); x.arc(0, 0, 1, 0, 7); x.restore(); x.save(); x.clip()
    x.rectangle(-60, -52, 120, 16); x.set_source_rgb(.93, .2, .2); x.fill(); x.rectangle(-60, -22, 120, 5); x.set_source_rgb(*T); x.fill(); x.rectangle(-60, -55, 120, 4); x.fill(); x.restore()
    kreis(x, -4, -76, 17, (.45, .8, 1), 4); kreis(x, -10, -82, 5, (1, 1, 1, .8), 0)
    viel(x, [(18, -48), (36, -52), (36, -18), (18, -12)], (.6, .64, .72), 3.5)
    linie(x, [(0, -124), (0, -156)], (.5, .54, .62), 4, 2); viel(x, [(0, -156), (28, -148), (0, -138)], (1, .82, .18), 3)
    f.write_to_png(Z + "b_landeplatz.png")
    # Baustelle
    for g, name in ((1, "b_baustelle"), (2, "b_baustelle2")):
        f, x = neu(g); q = lambda u, v, h=0: P(u * g, v * g, h * g, g)
        viel(x, [q(.1, .1), q(.9, .1), q(.9, .9), q(.1, .9)], (.82, .66, .44), 3)
        for u, v in ((.14, .14), (.86, .14)): linie(x, [q(u, v), q(u, v, 62)], HOLZ, 7 * g, 3)
        linie(x, [q(.14, .14, 62), q(.86, .14, 62)], HOLZ, 6 * g, 3)
        brett(x, *q(.42, .5, 6), 1.0 * g); stein(x, *q(.66, .62, 6), .6 * g)
        for u, v in ((.14, .86), (.86, .86)): linie(x, [q(u, v), q(u, v, 62)], HOLZ, 7 * g, 3)
        linie(x, [q(.14, .86, 62), q(.86, .86, 62)], HOLZ, 6 * g, 3); linie(x, [q(.14, .14, 62), q(.14, .86, 62)], HOLZ, 6 * g, 3); linie(x, [q(.86, .14, 62), q(.86, .86, 62)], HOLZ, 6 * g, 3)
        linie(x, [q(.14, .86, 4), q(.86, .86, 58)], HOLZ_H, 5 * g, 3)
        f.write_to_png(Z + name + ".png")
    # Schmuck
    f, x = neu(); quader(x, .16, .16, .68, .68, 0, 10, (.42, .28, .16), HOLZ, HOLZ_D, 1, 3)
    for u, v, fn in ((.3, .3, blume), (.6, .34, blume), (.44, .52, blume), (.3, .68, blume), (.66, .64, blume)):
        a, b = P(u, v, 12); linie(x, [(a, b + 4), (a, b - 12)], (.2, .6, .16), 4); fn(x, a, b - 16, .42)
    f.write_to_png(Z + "b_beet.png")
    f, x = neu(); schatten(x, 2, 6, 40)
    quader(x, .22, .4, .56, .2, 14, 20, HOLZ_H, HOLZ, HOLZ_D, 1, 3)
    for u in (.24, .7): quader(x, u, .42, .06, .16, 0, 14, HOLZ, HOLZ, HOLZ_D, 1, 3)
    quader(x, .22, .38, .56, .05, 20, 44, HOLZ_H, HOLZ, HOLZ_D, 1, 3); f.write_to_png(Z + "b_bank.png")
    f, x = neu(); schatten(x, 2, 4, 18); linie(x, [(0, 4), (0, -78)], (.3, .32, .4), 7, 3)
    kreis(x, 0, -92, 30, (1, .9, .4, .3), 0); viel(x, [(-13, -78), (13, -78), (17, -106), (-17, -106)], (1, .9, .45), 3.5)
    viel(x, [(-21, -106), (21, -106), (0, -122)], (.3, .32, .4), 3.5); f.write_to_png(Z + "b_laterne.png")
    # Baumhaus in drei Stufen (2 x 2 Felder)
    for stufe in (1, 2, 3):
        f, x = neu(2); schatten(x, 10, 14, 110)
        viel(x, [(-30, 26), (-20, -140), (20, -140), (30, 26), (10, 18), (-10, 18)], HOLZ_D, 5)
        for b in (-20, -60, -100): linie(x, [(-8, b), (6, b - 14)], (.42, .27, .14), 4)
        kr = ((-74, -212, 52), (72, -216, 54), (0, -268, 64), (-38, -248, 50), (42, -250, 52), (0, -208, 58))
        x.new_path()
        for a, b, r in kr: x.new_sub_path(); x.arc(a, b, r, 0, 7)
        x.set_source_rgb(*T); x.set_line_width(10); x.stroke()
        for i, (a, b, r) in enumerate(kr): kreis(x, a, b, r, [(.27, .62, .2), (.25, .58, .2), (.36, .76, .26), (.3, .68, .22), (.3, .68, .22), (.33, .72, .24)][i], 0)
        for a, b in ((-58, -230), (34, -282), (74, -196), (-10, -240), (-92, -196), (16, -200)): apfel(x, a, b, .5)
        # Plattform mit Leiter
        quader(x, .5, .5, 1.0, 1.0, 92, 102, HOLZ_H, HOLZ, HOLZ_D, 2)
        for k in range(8): linie(x, [(-72, 20 - k * 16), (-52, 24 - k * 16)], HOLZ_H, 5, 2)
        linie(x, [(-72, 30), (-72, -98)], HOLZ, 5, 2); linie(x, [(-52, 34), (-52, -94)], HOLZ, 5, 2)
        if stufe >= 2: haus(x, (.93, .25, .22), a=.62, e=1.22, z=40, gh=70, g=2, h0=102, fenster=1, schatt=False)
        else:
            for u, v in ((.5, 1.5), (1.5, 1.5), (1.5, .5)): linie(x, [P(u, v, 102, 2), P(u, v, 126, 2)], HOLZ, 5, 2)
            linie(x, [P(.5, 1.5, 126, 2), P(1.5, 1.5, 126, 2), P(1.5, .5, 126, 2)], HOLZ, 5, 2)
        if stufe >= 3:
            # Ausguck weiter oben, Fahne und Lichterkette
            quader(x, .95, .25, .5, .5, 186, 194, HOLZ_H, HOLZ, HOLZ_D, 2)
            haus(x, (.2, .55, .92), a=.3, e=.7, z=26, gh=48, g=2, o=(.7, 0), h0=194, tuer=False, fenster=1, schatt=False)
            linie(x, [(-4, -326), (-4, -372)], HOLZ_D, 5, 2); viel(x, [(-4, -372), (34, -360), (-4, -348)], (1, .82, .18), 4)
            for k in range(9):
                t = k / 8; a = -104 + 208 * t; b = -138 - 34 * math.sin(t * math.pi)
                kreis(x, a, b, 7, [(1, .85, .2), (1, .4, .5), (.4, .8, 1)][k % 3], 2.5)
        f.write_to_png(Z + "b_baumhaus%d.png" % stufe)
    # Startrampe
    f, x = neu(2); oval(x, 0, 0, 118, 59, (.55, .58, .66), 5); oval(x, 0, -6, 112, 55, (.82, .84, .9), 4)
    oval(x, 0, -6, 84, 41, (.93, .25, .22), 0); oval(x, 0, -6, 64, 31, (.82, .84, .9), 0)
    quader(x, .1, 1.0, .16, .16, 0, 150, (.6, .64, .72), (.7, .74, .82), (.5, .54, .62), 2, 4)
    for b in (40, 80, 120): linie(x, [P(.26, 1.08, b, 2), P(.6, 1.08, b, 2)], (.6, .64, .72), 6, 3)
    f.write_to_png(Z + "b_rampe.png")


def blatt():
    """Alle Bilder auf einem Blatt zum Ansehen"""
    import glob, os
    namen = sorted(glob.glob(Z + "b_*.png")) + sorted(glob.glob(Z + "n_*.png")) + sorted(glob.glob(Z + "d_*.png")) + sorted(glob.glob(Z + "z_*.png")) + [Z + "weg.png"]
    f = c.ImageSurface(c.FORMAT_ARGB32, 1920, 1100); x = c.Context(f); x.set_source_rgb(.5, .84, .3); x.paint()
    a, b, zeile = 0, 0, 0
    for n in namen:
        s = c.ImageSurface.create_from_png(n); k = min(1, 256 / s.get_height())
        if a + s.get_width() * k > 1920: a = 0; b += zeile; zeile = 0
        x.save(); x.translate(a, b); x.scale(k, k); x.set_source_surface(s); x.paint(); x.restore()
        a += s.get_width() * k; zeile = max(zeile, s.get_height() * k)
    f.write_to_png("/tmp/b/blatt.png")


if __name__ == "__main__":
    bilder_dinge(); bilder_natur(); bilder_bauten()
    import os
    os.makedirs("/tmp/b", exist_ok=True); blatt()
