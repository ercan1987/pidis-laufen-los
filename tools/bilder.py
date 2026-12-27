"""Zeichnet alles, was es im Original nicht gab: Höhle, Planeten, Wolke, Fallschirm, Blume, Stern, Ente, Icons."""
import cairocffi as c, math, random
Z = "assets/bilder/"
RAND = (.13, .08, .1)

def flaeche(w, h, s=1):
    f = c.ImageSurface(c.FORMAT_ARGB32, int(w * s), int(h * s)); x = c.Context(f); x.scale(s, s)
    x.set_line_join(c.LINE_JOIN_ROUND); x.set_line_cap(c.LINE_CAP_ROUND); return f, x
def fuellen(x, farbe, linie=5, rand=RAND):
    x.set_source_rgba(*farbe); x.fill_preserve(); x.set_source_rgb(*rand); x.set_line_width(linie); x.stroke()
def kreis(x, a, b, r): x.new_sub_path(); x.arc(a, b, r, 0, 2 * math.pi)
def oval(x, a, b, rx, ry): x.save(); x.translate(a, b); x.scale(rx, ry); x.new_sub_path(); x.arc(0, 0, 1, 0, 2 * math.pi); x.restore()
def linienzug(x, p, zu=True):
    """Weiche Kurve durch alle Punkte"""
    n = len(p); m = lambda a, b: ((a[0] + b[0]) / 2, (a[1] + b[1]) / 2)
    s = m(p[-1], p[0]); x.move_to(*s)
    for i in range(n):
        e = m(p[i], p[(i + 1) % n]); a = x.get_current_point(); q = p[i]
        x.curve_to(a[0] + 2 / 3 * (q[0] - a[0]), a[1] + 2 / 3 * (q[1] - a[1]), e[0] + 2 / 3 * (q[0] - e[0]), e[1] + 2 / 3 * (q[1] - e[1]), *e)
    x.close_path()
def augen(x, a, b, r, blick=(.25, .2), zu=False):
    for s in (-1, 1):
        if zu:
            x.new_sub_path(); x.arc(a + s * r * 1.02, b, r * .6, .15 * math.pi, .85 * math.pi); x.set_source_rgb(*RAND); x.set_line_width(5); x.stroke(); continue
        oval(x, a + s * r * .98, b, r * .92, r * 1.12); fuellen(x, (1, 1, 1, 1), 4)
        kreis(x, a + s * r * .98 + r * blick[0], b + r * blick[1], r * .5); x.set_source_rgb(.03, .02, .03); x.fill()
        kreis(x, a + s * r * .98 + r * blick[0] - r * .16, b + r * blick[1] - r * .18, r * .15); x.set_source_rgb(1, 1, 1); x.fill()

def hoehle():
    f, x = flaeche(300, 250)
    linienzug(x, [(20, 225), (18, 120), (75, 35), (150, 12), (232, 40), (284, 130), (282, 228), (150, 244)]); fuellen(x, (.68, .53, .37, 1), 6)
    x.save(); linienzug(x, [(150, 20), (230, 45), (276, 130), (276, 226), (215, 232), (250, 140)]); x.set_source_rgba(.5, .37, .25, 1); x.fill(); x.restore()
    linienzug(x, [(62, 98), (90, 52), (140, 32), (120, 60), (84, 90)]); x.set_source_rgba(.82, .68, .5, 1); x.fill()
    for a, b, d, e in [(40, 170, 58, 158), (228, 92, 244, 116), (246, 180, 238, 200)]:
        x.move_to(a, b); x.line_to(d, e); x.set_source_rgb(*RAND); x.set_line_width(4); x.stroke()
    x.move_to(82, 236); x.curve_to(76, 110, 110, 92, 146, 92); x.curve_to(190, 92, 214, 118, 208, 236); x.close_path(); fuellen(x, (.17, .1, .12, 1), 6)
    x.move_to(98, 233); x.curve_to(94, 130, 120, 112, 146, 112); x.curve_to(180, 112, 200, 134, 194, 233); x.close_path(); x.set_source_rgba(.09, .05, .07, 1); x.fill()
    # Augenpaare im Dunkeln
    for a, b, r in [(128, 168, 9), (166, 190, 10)]:
        for s in (-1, 1): kreis(x, a + s * r, b, r * .85); x.set_source_rgb(1, 1, 1); x.fill(); kreis(x, a + s * r + 2, b + 1, r * .4); x.set_source_rgb(0, 0, 0); x.fill()
    for a in range(24, 290, 22):
        if 80 < a < 212: continue
        x.move_to(a - 9, 244); x.line_to(a - 5, 222); x.line_to(a, 238); x.line_to(a + 6, 218); x.line_to(a + 10, 244); x.close_path(); fuellen(x, (.35, .75, .2, 1), 3)
    f.write_to_png(Z + "hoehle.png")

def planet(name, grund, dunkel, hell, art):
    f, x = flaeche(300, 260); m = (150, 130); r = 98
    if art == "ring":
        x.save(); x.translate(*m); x.rotate(-.25); x.scale(1, .28); x.arc(0, 0, 138, math.pi, 2 * math.pi); x.restore(); x.set_source_rgb(*RAND); x.set_line_width(24); x.stroke_preserve(); x.set_source_rgb(.98, .85, .5); x.set_line_width(14); x.stroke()
    kreis(x, *m, r); fuellen(x, (*grund, 1), 6)
    x.save(); kreis(x, *m, r - 3); x.clip()
    rnd = random.Random(name)
    if art in ("krater", "ring"):
        for a, b, q in [(-62, -48, 20), (58, -62, 13), (70, 28, 20), (-72, 40, 13), (-14, 74, 16), (12, -80, 9)]:
            oval(x, m[0] + a, m[1] + b, q, q * .8); x.set_source_rgb(*dunkel); x.fill()
            oval(x, m[0] + a + 2, m[1] + b + 4, q * .8, q * .6); x.set_source_rgb(*[(d + g) / 2 for d, g in zip(dunkel, grund)]); x.fill()
    if art == "streifen":
        for i, b in enumerate((-66, 58)):
            x.move_to(40, m[1] + b); x.curve_to(110, m[1] + b - 22, 190, m[1] + b + 22, 262, m[1] + b); x.set_source_rgb(*hell); x.set_line_width(20); x.stroke()
        oval(x, 202, 188, 22, 12); x.set_source_rgb(*dunkel); x.fill()
    if art == "guss":
        x.move_to(40, 20); x.line_to(260, 20); x.line_to(260, 92)
        for a, t in [(228, 108), (196, 84), (164, 104), (130, 80), (96, 106), (62, 84), (40, 100)]: x.curve_to(a + 16, t + 14, a + 10, t + 14, a, t)
        x.close_path(); x.set_source_rgb(*hell); x.fill()
        for i in range(16):
            a, b = 70 + rnd.random() * 160, 42 + rnd.random() * 34; x.move_to(a, b); x.line_to(a + rnd.uniform(-8, 8), b + 7); x.set_source_rgb(*rnd.choice([(1, .3, .3), (.2, .6, 1), (1, .85, .2), (.3, .8, .4)])); x.set_line_width(5); x.stroke()
    # Schatten unten rechts, Glanz oben links
    kreis(x, m[0], m[1], r + 10); kreis(x, m[0] - 26, m[1] - 24, r + 6); x.set_fill_rule(c.FILL_RULE_EVEN_ODD); x.set_source_rgba(.1, 0, .25, .22); x.fill(); x.restore()
    oval(x, m[0] - 52, m[1] - 62, 16, 9); x.set_source_rgba(1, 1, 1, .7); x.fill()
    if art == "ring": m = (150, 112)
    augen(x, m[0], m[1] - 6, 23, (.0, .28))
    x.move_to(m[0] - 20, m[1] + 36); x.curve_to(m[0] - 12, m[1] + 62, m[0] + 12, m[1] + 62, m[0] + 20, m[1] + 36); x.close_path(); fuellen(x, (.55, .12, .15, 1), 5)
    for s in (-1, 1): oval(x, m[0] + s * 52, m[1] + 30, 12, 8); x.set_source_rgba(1, .35, .4, .45); x.fill()
    if art == "ring":
        x.save(); x.translate(150, 130); x.rotate(-.25); x.scale(1, .28); x.arc(0, 0, 138, .02, math.pi - .02); x.restore(); x.set_source_rgb(*RAND); x.set_line_width(24); x.stroke_preserve(); x.set_source_rgb(.98, .85, .5); x.set_line_width(14); x.stroke()
    f.write_to_png(Z + name + ".png")

def kleines():
    f, x = flaeche(300, 150)
    for a, b, q in [(70, 100, 38), (120, 66, 48), (185, 62, 44), (232, 98, 36), (150, 104, 46)]: kreis(x, a, b, q)
    x.set_source_rgb(1, 1, 1); x.fill(); f.write_to_png(Z + "wolke.png")
    f, x = flaeche(220, 200)  # Fallschirm
    for a in (14, 62, 110, 158, 206): x.move_to(a, 104); x.line_to(110, 196); x.set_source_rgb(*RAND); x.set_line_width(3); x.stroke()
    x.move_to(8, 106); x.curve_to(8, -30, 212, -30, 212, 106)
    for a in (184, 133, 86, 36): x.curve_to(a + 20, 92, a, 92, a - 22 if a > 40 else 8, 106)
    x.close_path(); fuellen(x, (.95, .25, .25, 1), 5)
    x.move_to(62, 100); x.curve_to(60, 40, 90, 8, 110, 6); x.curve_to(130, 8, 160, 40, 158, 100); x.curve_to(130, 88, 90, 88, 62, 100); x.set_source_rgb(1, 1, 1); x.fill_preserve(); x.set_source_rgb(*RAND); x.set_line_width(4); x.stroke()
    f.write_to_png(Z + "schirm.png")
    f, x = flaeche(256, 256); kreis(x, 128, 128, 126); x.set_source_rgb(1, 1, 1); x.fill(); f.write_to_png(Z + "punkt.png")
    for n, farbe in [("stern", (1, .82, .15)), ("stern_leer", (.36, .4, .52))]:
        f, x = flaeche(120, 120)
        for i in range(10):
            w = -math.pi / 2 + i * math.pi / 5; q = 48 if i % 2 == 0 else 25; x.line_to(60 + q * math.cos(w), 63 + q * math.sin(w))
        x.close_path(); x.set_line_width(20); x.set_source_rgb(*RAND); x.stroke_preserve(); x.set_source_rgb(*farbe); x.set_line_width(10); x.stroke_preserve(); x.fill()
        if n == "stern": oval(x, 47, 48, 9, 6); x.set_source_rgba(1, 1, 1, .8); x.fill()
        f.write_to_png(Z + n + ".png")
    for n, farbe in [("blume1", (1, 1, 1)), ("blume2", (1, .55, .7)), ("blume3", (1, .85, .25))]:
        f, x = flaeche(48, 48)
        x.move_to(24, 26); x.curve_to(22, 36, 26, 40, 24, 47); x.set_source_rgb(.16, .5, .1); x.set_line_width(4); x.stroke()
        for i in range(5): w = i * math.tau / 5 - 1.57; kreis(x, 24 + 8 * math.cos(w), 18 + 8 * math.sin(w), 6.5)
        x.set_source_rgb(*RAND); x.set_line_width(4); x.stroke_preserve(); x.set_source_rgb(*farbe); x.fill(); kreis(x, 24, 18, 5); x.set_source_rgb(.95, .6, .1); x.fill(); f.write_to_png(Z + n + ".png")
    f, x = flaeche(260, 220)  # Weltraum-Ente: gegen die fliegt man, wenn es zu viele waren
    linienzug(x, [(30, 120), (14, 92), (60, 118), (120, 110), (150, 120), (226, 118), (232, 180), (150, 212), (62, 200)]); fuellen(x, (1, .85, .2, 1), 6)
    kreis(x, 178, 76, 56); fuellen(x, (1, .85, .2, 1), 6)
    linienzug(x, [(120, 130), (150, 150), (222, 140), (226, 172), (150, 200), (80, 190)]); x.set_source_rgb(1, .85, .2); x.fill()
    linienzug(x, [(70, 140), (120, 134), (150, 150), (120, 184), (78, 172)]); fuellen(x, (.95, .72, .12, 1), 5)
    linienzug(x, [(206, 82), (254, 84), (252, 104), (208, 106)]); fuellen(x, (1, .5, .1, 1), 5)
    augen(x, 188, 58, 14, (.3, .1)); f.write_to_png(Z + "ente.png")

hoehle(); kleines()
planet("planet_mond", (.86, .87, .92), (.66, .68, .78), (1, 1, 1), "krater")
planet("planet_minze", (.4, .85, .7), (.2, .62, .55), (.75, 1, .88), "streifen")
planet("planet_keks", (.86, .6, .34), (.6, .38, .2), (1, .72, .85), "guss")
planet("planet_ring", (.68, .5, .95), (.48, .32, .78), (.9, .8, 1), "ring")
planet("planet_rot", (.98, .42, .32), (.75, .22, .2), (1, .7, .5), "krater")
planet("planet_blau", (.35, .62, 1), (.2, .4, .85), (.7, .88, 1), "streifen")
# Icons
for g in (192, 512):
    f, x = flaeche(512, 512, g / 512); x.rectangle(0, 0, 512, 512); v = c.LinearGradient(0, 0, 0, 512); v.add_color_stop_rgb(0, .1, .3, .75); v.add_color_stop_rgb(1, .4, .8, 1); x.set_source(v); x.paint()
    for a, b in [(80, 90), (420, 70), (440, 250), (60, 260)]: kreis(x, a, b, 7); x.set_source_rgb(1, 1, 1); x.fill()
    kreis(x, 256, 700, 330); x.set_source_rgb(.33, .75, .2); x.fill()
    p = c.ImageSurface.create_from_png(Z + "pidi_all.png"); x.save(); s = 390 / p.get_height(); x.translate(256 - p.get_width() * s / 2, 70); x.scale(s, s); x.set_source_surface(p); x.paint(); x.restore()
    f.write_to_png(f"web/fest/icon-{g}.png")
