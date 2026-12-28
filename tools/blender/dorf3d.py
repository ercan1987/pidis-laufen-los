"""Knetwelt, die übrigen Modelle von Planet 1 in der Güte von Haus, Apfelbaum und Kapsel (von Ercan freigegeben am 27.12.2026).
Aufruf aus dem Hauptordner:  python tools/blender/dorf3d.py haus2 holz tanne ...   oder  alle   [--probe = klein und schnell]
Bausteine und Kamera kommen aus knete3d.py. Das Haus dort bleibt unberührt, hier stehen dieselben Bauteile noch einmal mit Maßen zum Einstellen.
Blick der Kamera: Die Seite +x zeigt im Bild nach rechts vorn (Giebel mit Tür), die Seite -y nach links vorn (Traufe mit Fenstern)."""
import bpy, bmesh, math, sys, os, random
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from mathutils import Vector
import knete3d as K
from knete3d import (kasten, kugel, walze, profil, reif, stab, blume, gras, stein, busch, pilz, apfel, bogen, halbkugel, gruppe, weich,
                     STEIN, HOLZ, HOLZ_D, ROT, BLAU, GELB, WEISS, GRUEN, GRUEN_H, CREME)

WAND, BALKEN, LADEN, PUTZ = (.95, .82, .6), (.3, .15, .06), (.1, .42, .3), (.99, .93, .8)
ERDE, SAND = (.3, .17, .08), (.93, .74, .42)

def ton(farbe, f): return tuple(min(c * f, 1.0) for c in farbe)

# ---------- Bauteile ----------
def sockel(t, b, rng, hell=.8):
    """Sockel aus Feldsteinen an den beiden sichtbaren Seiten"""
    kasten((t + .05, b + .05, .1), (0, 0, .05), ton(STEIN, hell), rund=.03)
    n, m = max(4, round(b / .085)), max(4, round(t / .085))
    for i in range(n): stein((t / 2 + .035, -b / 2 + .05 + i * (b - .1) / (n - 1), 0), .042 + .014 * rng.random(), .8 + .4 * rng.random())
    for i in range(m): stein((-t / 2 + .05 + i * (t - .1) / (m - 1), -b / 2 - .035, 0), .042 + .014 * rng.random(), .8 + .4 * rng.random())

def wand(t, b, h, g, farbe=WAND, balken=BALKEN, fach=True, z0=.06):
    """Wände mit Giebel zur Seite +x, dazu Fachwerk: Eckpfosten, Schwellen, Balken unter Giebel und Traufe"""
    profil([(-b / 2, z0), (b / 2, z0), (b / 2, h), (0, h + g), (-b / 2, h)], t, (0, 0, 0), farbe, rund=.04)
    if not fach: return
    for x, y in ((t / 2, -b / 2), (t / 2, b / 2), (-t / 2, -b / 2)):
        kasten((.075, .075, h - z0), (x, y, z0 + .03 + (h - z0) / 2), balken, rund=.022, wellig=.007)
    kasten((.05, b + .03, .06), (t / 2 + .014, 0, h + .005), balken, rund=.02, wellig=.006)
    kasten((t + .03, .05, .06), (0, -b / 2 - .014, h - .012), balken, rund=.02, wellig=.006)
    kasten((t + .03, .05, .05), (0, -b / 2 - .014, z0 + .065), balken, rund=.018)
    kasten((.05, b + .03, .05), (t / 2 + .014, 0, z0 + .065), balken, rund=.018)
    if g > .15: kasten((.045, .05, g * .52), (t / 2 + .014, 0, h + g * .78), balken, rund=.018)

def dach(t, b, h, g, farbe, rng, art="ziegel", reihen=4, je=6, ortgang=PUTZ, ueber=.075, lang_ueber=.22, moos=()):
    """Satteldach, First entlang x. art: ziegel (dick und rund), schindel (dünne Holzbretter), schiefer (flach), laub (grüne Polster)"""
    neigung = math.atan2(g + .07, b / 2 + ueber); lang = math.hypot(g + .07, b / 2 + ueber) + .02
    dick = {"ziegel": .09, "schindel": .05, "schiefer": .055, "laub": .1}[art]
    for seite in (-1, 1):
        for reihe in range(reihen):
            a = (reihe + .5) / reihen
            y = seite * (a * (b / 2 + ueber)); z = h + g + .035 - a * (g + .07) + .014 * reihe * 4 / reihen
            for k in range(je):
                x = (k - (je - 1) / 2) * (t + lang_ueber) / je + (.035 if reihe % 2 else -.035)
                f = ton(farbe, 1 + .13 * (rng.random() - .5) * 2)
                if art == "laub":
                    kugel(((t + lang_ueber) / je * .68, lang / reihen * .72, dick * .62), (x, y, z), f, dreh=(seite * -neigung, 0, rng.uniform(-.3, .3)), wellig=.014, groesse=.07, teile=3, huckel=.5)
                else:
                    kasten(((t + lang_ueber) / je - .006, lang / reihen + .045, dick), (x, y, z), f, rund=.034 if art == "ziegel" else .016,
                           dreh=(seite * -neigung, 0, rng.uniform(-.04, .04)), wellig=.006)
        if ortgang: kasten((.04, lang + .02, .05), (t / 2 + lang_ueber / 2 + .015, seite * (b / 2 + ueber) / 2, h + g / 2 - .04), ortgang, rund=.016, dreh=(seite * -neigung, 0, 0))
    n = je + 1
    for k in range(n):     # First
        if art == "laub": kugel((.1, .09, .07), ((k - (n - 1) / 2) * (t + lang_ueber - .02) / n, 0, h + g + .07), ton(farbe, .8 + .25 * rng.random()), teile=3, wellig=.014, groesse=.07, huckel=.5)
        else: kugel((.085, .075, .055) if art == "ziegel" else (.08, .06, .04), ((k - (n - 1) / 2) * (t + lang_ueber - .02) / n, 0, h + g + .075), ton(farbe, .82 + .1 * (k % 2)), teile=3, wellig=.006, groesse=.1)
    for x, y in moos:      # Moospolster aus kleinen Klümpchen
        for dx, dy, r in ((0, 0, .032), (.04, .012, .024), (-.03, .03, .02), (.012, -.035, .018)):
            zz = h + g + .035 - (abs(y + dy) / (b / 2 + ueber)) * (g + .07) + dick * .75
            kugel((r, r, r * .6), (x + dx, y + dy, zz), (.13, .33, .06), teile=2, wellig=.008, groesse=.03, huckel=.6)

def tuer(t, ty, farbe=HOLZ, hoch=.34, breit=.25, balken=BALKEN, stufe=True):
    """Tür mit Bogen an der Seite +x: Rahmen, drei Bretter, Querriegel, Knauf, Stufe"""
    kasten((.05, breit, hoch), (t / 2 + .016, ty, .085 + hoch / 2), balken, rund=.075)
    for k in range(3): kasten((.04, breit * .24, hoch * .8), (t / 2 + .036, ty + (k - 1) * breit * .25, .1 + hoch * .4), ton(farbe, .9 + .14 * (k % 2)), rund=.022, wellig=.004)
    for z in (.1 + hoch * .62, .1 + hoch * .18): kasten((.03, breit * .8, .026), (t / 2 + .052, ty, z), balken, rund=.01)
    kugel(.018, (t / 2 + .066, ty + breit * .25, .1 + hoch * .4), GELB, glanz=.8, huckel=0)
    if stufe: kasten((.14, breit + .05, .055), (t / 2 + .09, ty, .035), STEIN, rund=.022)

def fenster(ort, quer, kiste=False, laden=LADEN, balken=BALKEN, gr=1.0):
    """quer 0: Seite +x, 1: Seite -y. Mit Sprossen, Läden und auf Wunsch Blumenkasten"""
    w = 0 if quer == 0 else math.radians(-90)
    def pu(dx, dy, dz): return Vector(ort) + (Vector((dx, dy * gr, dz * gr)) if quer == 0 else Vector((dy * gr, -dx, dz * gr)))
    kasten((.045, .2 * gr, .2 * gr), pu(0, 0, 0), balken, rund=.026, dreh=(0, 0, w))
    kasten((.03, .14 * gr, .14 * gr), pu(.016, 0, 0), BLAU, rund=.015, dreh=(0, 0, w), glanz=.9, rau=.2, huckel=0)
    kasten((.036, .016, .14 * gr), pu(.022, 0, 0), PUTZ, rund=.006, dreh=(0, 0, w)); kasten((.036, .14 * gr, .016), pu(.022, 0, 0), PUTZ, rund=.006, dreh=(0, 0, w))
    if laden:
        for s_ in (-1, 1):
            kasten((.026, .08 * gr, .2 * gr), pu(.022, s_ * .15, 0), laden, rund=.016, dreh=(0, 0, w - s_ * .3), wellig=.004)
            for dz in (.05, -.05): kasten((.012, .05 * gr, .016), pu(.04, s_ * .155, dz), ton(laden, .7), rund=.005, dreh=(0, 0, w - s_ * .3))
    if kiste:
        kasten((.075, .23 * gr, .055), pu(.05, 0, -.135), HOLZ, rund=.02, dreh=(0, 0, w), wellig=.004)
        for i, f in enumerate(((1, .3, .5), (1, .72, .08), (.95, .22, .28))):
            q = pu(.055, (i - 1) * .072, -.115)
            kugel((.036, .036, .028), q, (.14, .42, .05), teile=2, wellig=.012, groesse=.05, huckel=.5)
            blume((q.x, q.y, q.z), f, .72)

def schornstein(x, y, fuss, rng, hoch=.3, rauch=True):
    kasten((.13, .13, hoch), (x, y, fuss + hoch / 2 - .16), STEIN, rund=.025, wellig=.008)
    for dx, dy, dz in ((.066, -.03, .06), (.066, .03, -.03), (-.03, -.066, .0), (.03, -.066, .09)):
        kugel((.03, .035, .026) if abs(dx) > .05 else (.035, .03, .026), (x + dx, y + dy, fuss + hoch - .3 + dz), ton(STEIN, .75 + .5 * rng.random()), teile=2, wellig=.008, groesse=.05)
    kasten((.17, .17, .05), (x, y, fuss + hoch - .17), ton(STEIN, .75), rund=.022)
    if rauch:
        for dx, dz, r in ((.0, .23, .05), (-.03, .32, .065), (.02, .43, .05)):
            kugel(r, (x + dx, y + dx, fuss + hoch - .3 + dz), (.96, .96, .97), teile=3, wellig=.012, groesse=.06, rau=.7, huckel=.2)

def laterne(ort, quer=0):
    """kleine Wandlaterne, hängt an einem Arm aus der Wand"""
    o = Vector(ort); d = Vector((1, 0, 0)) if quer == 0 else Vector((0, -1, 0))
    kasten((.07, .025, .025) if quer == 0 else (.025, .07, .025), o + d * .026, BALKEN, rund=.008)
    kasten((.05, .05, .065), o + d * .061 + Vector((0, 0, -.045)), (1, .78, .2), rund=.016, glanz=.7, huckel=0, rau=.2)
    kasten((.072, .072, .02), o + d * .061 + Vector((0, 0, -.006)), BALKEN, rund=.008); kasten((.06, .06, .016), o + d * .061 + Vector((0, 0, -.082)), BALKEN, rund=.006)

def fass(ort, r=.09, hoch=.2, farbe=HOLZ, liegend=False):
    """Fass aus Dauben mit zwei dunklen Reifen"""
    x, y, z = ort
    t = [walze(r * .84, r, hoch / 2, (0, 0, 0), farbe, ecken=16, rund=.01, wellig=.004), walze(r, r * .84, hoch / 2, (0, 0, hoch / 2), farbe, ecken=16, rund=.01, wellig=.004),
         reif(r * .93, .012, (0, 0, hoch * .2), ton(STEIN, .55)), reif(r * .93, .012, (0, 0, hoch * .8), ton(STEIN, .55)),
         walze(r * .74, r * .74, .012, (0, 0, hoch - .004), ton(farbe, .75), ecken=16, rund=.004, wellig=0)]
    g = gruppe("fass", t, (x, y, z + (r if liegend else 0)))
    if liegend: g.rotation_euler = (math.pi / 2, 0, .5)
    return g

def kiste(ort, s=.14, farbe=(.78, .55, .26), dreh=0.0):
    """Lattenkiste: heller Kasten mit dunkleren Leisten an den Kanten"""
    x, y, z = ort
    t = [kasten((s, s, s * .8), (0, 0, s * .4), farbe, rund=.012, wellig=.004)]
    d = ton(farbe, .68)
    for a, b_ in ((1, 1), (1, -1), (-1, -1)): t.append(kasten((.022, .022, s * .82), (a * s / 2, b_ * s / 2, s * .4), d, rund=.008))
    for zz in (.02, s * .8 - .02):
        t.append(kasten((.02, s + .01, .024), (s / 2, 0, zz), d, rund=.008)); t.append(kasten((s + .01, .02, .024), (0, -s / 2, zz), d, rund=.008))
    t.append(kasten((s + .012, .02, .018), (0, 0, s * .8), d, rund=.006)); t.append(kasten((.02, s + .012, .018), (0, 0, s * .8), d, rund=.006))
    g = gruppe("kiste", t, (x, y, z)); g.rotation_euler = (0, 0, dreh); return g

def korb(ort, r=.07, inhalt=None, gr=.32):
    x, y, z = ort
    walze(r * .78, r, r * 1.1, (x, y, z), (.62, .38, .14), ecken=14, rund=.015, wellig=.006)
    reif(r, .013, (x, y, z + r * 1.1), (.45, .25, .09)); reif(r * .86, .009, (x, y, z + r * .5), (.45, .25, .09))
    if inhalt:
        for dx, dy, dz in ((0, 0, .09), (.04, .02, .08), (-.035, .025, .08), (.0, -.04, .08)): inhalt((x + dx * r / .08, y + dy * r / .08, z + r * 1.1 + (dz - .11) * r / .08), gr)

def pfosten(x, y, hoch, d=.07, farbe=BALKEN, z0=0.0):
    return kasten((d, d, hoch), (x, y, z0 + hoch / 2), farbe, rund=d * .3, wellig=.006)

def zaun(von, bis, farbe=HOLZ, hoch=.16):
    """Lattenzaun zwischen zwei Punkten am Boden"""
    a, b = Vector(von), Vector(bis); n = max(2, round((b - a).length / .16) + 1)
    for i in range(n):
        q = a + (b - a) * i / (n - 1)
        kasten((.04, .04, hoch), (q.x, q.y, hoch / 2), ton(farbe, .85 + .25 * (i % 2)), rund=.014, wellig=.004)
        kugel(.024, (q.x, q.y, hoch + .005), ton(farbe, .8), teile=2)
    for zz in (hoch * .38, hoch * .76): stab(a + Vector((0, 0, zz)), b + Vector((0, 0, zz)), .014, ton(farbe, 1.1))

def rundholz(ort, lang, r, entlang=0.0, farbe=(.36, .17, .07)):
    """liegender Stamm mit hellen Schnittflächen, entlang = Drehung um die Hochachse"""
    x, y, z = ort
    t = [walze(r, r, lang, (-lang / 2, 0, 0), farbe, dreh=(0, math.pi / 2, 0), ecken=14, rund=.012, wellig=.005)]
    for s_ in (-1, 1):
        t.append(walze(r * .84, r * .84, .01, (s_ * lang / 2 - .005, 0, 0), (.85, .6, .3), dreh=(0, math.pi / 2, 0), ecken=14, rund=.003, wellig=0))
        t.append(walze(r * .36, r * .36, .012, (s_ * lang / 2 - .006, 0, 0), (.6, .36, .16), dreh=(0, math.pi / 2, 0), ecken=10, rund=.003, wellig=0))
    g = gruppe("rundholz", t, (x, y, z + r)); g.rotation_euler = (0, 0, entlang); return g

def holzstapel(ort, lang=.3, r=.04, entlang=0.0, n=3):
    """Stapel aus Rundhölzern: unten n, darüber immer eins weniger"""
    x, y, z = ort; quer = Vector((-math.sin(entlang), math.cos(entlang), 0))
    for lage in range(n):
        for k in range(n - lage):
            q = Vector((x, y, z)) + quer * ((k - (n - lage - 1) / 2) * r * 2.05)
            rundholz((q.x, q.y, z + lage * r * 1.75), lang * (.92 + .08 * ((k + lage) % 2)), r, entlang, (.36 + .05 * ((k + lage) % 2), .17, .07))

def bretter(ort, n=4, lang=.34, breit=.12, entlang=0.0):
    x, y, z = ort
    for k in range(n):
        o = kasten((lang, breit, .028), (x, y, z + .016 + k * .03), (.8 + .08 * (k % 2), .52 + .1 * (k % 2), .22 + .08 * (k % 2)), rund=.01, wellig=.004)
        o.rotation_euler = (0, 0, entlang + (.08 if k % 2 else -.05))

def sack(ort, gr=1.0, farbe=(.78, .62, .38)):
    x, y, z = ort
    kugel((.075 * gr, .07 * gr, .085 * gr), (x, y, z + .075 * gr), farbe, wellig=.012, groesse=.06, teile=3, huckel=.5)
    kugel((.03 * gr, .03 * gr, .022 * gr), (x, y, z + .165 * gr), ton(farbe, .9), teile=2, huckel=.4); reif(.022 * gr, .007, (x, y, z + .148 * gr), (.45, .25, .09))

def schild(ort, quer, zeichen, r=.085):
    """rundes Holzschild an der Wand, darauf ein kleines Zeichen. quer 0: Seite +x, 1: Seite -y"""
    o = Vector(ort); d = Vector((1, 0, 0)) if quer == 0 else Vector((0, -1, 0)); dreh = (0, math.pi / 2, 0) if quer == 0 else (math.pi / 2, 0, 0)
    walze(r, r, .03, o, (.96, .86, .62), dreh=dreh, ecken=20, rund=.008, wellig=.003)
    ring = reif(r, .016, o + d * .016, ton(HOLZ, .8), dreh=dreh)
    kasten((.03, .03, .05), o + Vector((0, 0, r + .02)) + d * .012, BALKEN, rund=.008)
    zeichen(o + d * .034)

def z_apfel(o): kugel((.04, .04, .037), o, (.82, .06, .05), teile=2, glanz=.6, huckel=0); kugel((.018, .008, .012), o + Vector((0, 0, .042)), GRUEN_H, teile=2)
def z_stamm(o):
    g = rundholz((o.x, o.y, o.z - .03), .1, .03, 0); g.rotation_euler = (0, .5, math.radians(45))
def z_stein(o): kugel((.045, .045, .034), o, STEIN, teile=2, wellig=.01, groesse=.04)
def z_flasche(o):
    walze(.024, .024, .055, o + Vector((0, 0, -.04)), (1, .55, .05), ecken=10, rund=.01, wellig=0, glanz=.8, rau=.2, huckel=0)
    walze(.01, .01, .026, o + Vector((0, 0, .012)), (.9, .93, .95), ecken=8, rund=.003, wellig=0, glanz=.8); kugel(.012, o + Vector((0, 0, .042)), HOLZ, teile=2)
def z_kuchen(o):
    walze(.026, .034, .034, o + Vector((0, 0, -.04)), (.85, .6, .35), ecken=10, rund=.006, wellig=0)
    kugel((.04, .04, .03), o + Vector((0, 0, .004)), (1, .6, .72), teile=2, huckel=.2); kugel(.012, o + Vector((0, 0, .036)), (.85, .06, .1), teile=2, glanz=.7)

def drumherum(rng, punkte, blumen=True):
    """Gras, Blumen und Steinchen an den genannten Stellen: belebt den Fuß des Gebäudes"""
    farben = ((1, .3, .5), (1, 1, 1), (1, .72, .08), (.6, .4, .95))
    for i, (x, y) in enumerate(punkte):
        gras((x, y, 0), 3 + i % 3, .9 + .3 * rng.random())
        if blumen and i % 3 == 0: blume((x + .05, y + .03, 0), farben[i % 4], .8 + .2 * rng.random())
        if i % 4 == 1: stein((x - .05, y + .04, -.01), .03 + .02 * rng.random(), .9 + .3 * rng.random())

# ---------- Gebäude ----------
def haus2():
    """Wohnhaus Stufe 2: größer, mit Gaube im Dach, Vordach über der Tür, Holzstapel und Zaun"""
    b, t, h, g = .7, .72, .5, .44; rng = random.Random(7)
    sockel(t, b, rng); wand(t, b, h, g)
    kasten((.05, .05, h - .16), (.02, -b / 2 - .014, .1 + (h - .1) / 2), BALKEN, rund=.018)
    tuer(t, -.16)
    # Vordach auf zwei Streben
    kasten((.2, .36, .04), (t / 2 + .1, -.16, .5), ton(ROT, .9), rund=.016, dreh=(0, .35, 0))
    for s_ in (-1, 1): stab((t / 2 + .01, -.16 + s_ * .15, .36), (t / 2 + .17, -.16 + s_ * .15, .47), .014, BALKEN)
    laterne((t / 2 + .014, .06, .5))
    rund = reif(.058, .017, (t / 2 + .022, 0, h + g * .34), BALKEN, dreh=(0, math.pi / 2, 0))
    kugel((.012, .054, .054), (t / 2 + .014, 0, h + g * .34), BLAU, glanz=.9, rau=.2, huckel=0)
    kasten((.03, .012, .1), (t / 2 + .022, 0, h + g * .34), BALKEN, rund=.005); kasten((.03, .1, .012), (t / 2 + .022, 0, h + g * .34), BALKEN, rund=.005)
    fenster((t / 2 + .014, .19, .31), 0, True)
    fenster((-.2, -b / 2 - .014, .3), 1, True); fenster((.2, -b / 2 - .014, .3), 1, True)
    dach(t, b, h, g, ROT, rng, moos=((-.22, -.24), (.16, -.36)))
    # Gaube auf der Traufseite: kleines Häuschen mit eigenem Dach und Fenster
    gy, gz = -b / 2 * .5, h + g * .56
    kasten((.2, .16, .16), (0, gy - .04, gz), WAND, rund=.03)
    kasten((.16, .03, .1), (0, gy - .125, gz), BLAU, rund=.012, glanz=.9, rau=.2, huckel=0)
    kasten((.016, .034, .1), (0, gy - .127, gz), PUTZ, rund=.005); kasten((.19, .034, .03), (0, gy - .125, gz - .065), BALKEN, rund=.01)
    for s_ in (-1, 1):
        for k in range(2): kasten((.15, .12, .05), (s_ * .065, gy - .03 - k * .075, gz + .115 - abs(s_) * .0), ton(ROT, .92 + .12 * k), rund=.024, dreh=(0, s_ * .7, 0), wellig=.005)
    schornstein(-.2, .14, h + g + .13, rng)
    holzstapel((-t / 2 - .02, -b / 2 - .17, 0), .2, .032, 0, 3)
    zaun((t / 2 + .2, .12, 0), (t / 2 + .2, .44, 0)); zaun((t / 2 + .2, .44, 0), (t / 2 - .1, .44, 0))
    busch((t / 2 + .08, .34, 0), .085, (.85, .1, .2))
    drumherum(rng, ((t / 2 + .3, -.36), (t / 2 + .12, -.42), (.34, -b / 2 - .12), (-.02, -b / 2 - .2), (t / 2 + .3, .0), (.15, -b / 2 - .26)))
    stein((t / 2 + .24, -.19, -.01), .07, 1.15); stein((t / 2 + .38, -.12, -.012), .06, 1.0)

def haus3():
    """Wohnhaus Stufe 3: zwei Stockwerke, Balkon mit Blumen, Fahne auf dem First"""
    b, t, h, g = .68, .7, .82, .4; rng = random.Random(9)
    sockel(t, b, rng); wand(t, b, h, g)
    # Geschossbalken ringsum und Streben im Obergeschoss
    kasten((.05, b + .04, .06), (t / 2 + .014, 0, .47), BALKEN, rund=.02, wellig=.006); kasten((t + .04, .05, .06), (0, -b / 2 - .014, .47), BALKEN, rund=.02, wellig=.006)
    for y in (-.16, .16): kasten((.045, .045, h - .5), (t / 2 + .014, y, .47 + (h - .47) / 2), BALKEN, rund=.016)
    for x in (-.02,): kasten((.05, .05, h - .16), (x, -b / 2 - .014, .1 + (h - .1) / 2), BALKEN, rund=.018)
    tuer(t, -.15); laterne((t / 2 + .014, .06, .44))
    fenster((t / 2 + .014, .19, .29), 0, True)
    fenster((t / 2 + .014, -.0, .66), 0, False, gr=.9)
    for x in (-.19, .19):
        fenster((x, -b / 2 - .014, .28), 1, x < 0); fenster((x, -b / 2 - .014, .66), 1, False, gr=.9)
    # Balkon vor dem oberen Fenster am Giebel
    kasten((.14, .34, .035), (t / 2 + .08, 0, .535), HOLZ, rund=.012, wellig=.004)
    for k in range(5): kasten((.022, .022, .1), (t / 2 + .14, (k - 2) * .078, .59), ton(HOLZ, .8), rund=.008)
    kasten((.03, .36, .026), (t / 2 + .14, 0, .645), ton(HOLZ, .7), rund=.01)
    for s_ in (-1, 1):
        stab((t / 2 + .02, s_ * .15, .44), (t / 2 + .13, s_ * .15, .52), .014, BALKEN)
        blume((t / 2 + .13, s_ * .12, .64), ((1, .3, .5), (1, .72, .08))[s_ > 0], .7)
    kasten((.03, .012, .09), (t / 2 + .022, 0, h + g * .36), BALKEN, rund=.005); reif(.05, .015, (t / 2 + .022, 0, h + g * .36), BALKEN, dreh=(0, math.pi / 2, 0))
    kugel((.012, .046, .046), (t / 2 + .014, 0, h + g * .36), BLAU, glanz=.9, rau=.2, huckel=0)
    dach(t, b, h, g, ROT, rng, moos=((-.2, -.22),))
    schornstein(-.2, .13, h + g + .13, rng)
    # Fahne auf dem First
    walze(.011, .009, .34, (.22, 0, h + g + .08), ton(STEIN, 1.2), ecken=8, rund=0, wellig=0); kugel(.02, (.22, 0, h + g + .43), GELB, teile=2, glanz=.7, huckel=0)
    kasten((.012, .15, .09), (.22, -.08, h + g + .36), GELB, rund=.01, dreh=(0, 0, .25), wellig=.006)
    fass((-t / 2 + .02, -b / 2 - .16, 0), .075, .17)
    korb((.34, -b / 2 - .15, 0), .06, apfel)
    busch((t / 2 + .1, .36, 0), .09, (.2, .12, .6))
    drumherum(rng, ((t / 2 + .3, -.36), (t / 2 + .12, -.42), (.16, -b / 2 - .24), (-.2, -b / 2 - .22), (t / 2 + .28, .1), (t / 2 + .2, .3)))
    stein((t / 2 + .24, -.18, -.01), .07, 1.15); stein((t / 2 + .38, -.1, -.012), .06, 1.0)

def blockwand(t, b, h, g, rng, farbe=(.5, .28, .1)):
    """Blockhütte: liegende Rundhölzer, an den Ecken überstehend, Giebel aus Brettern"""
    profil([(-b / 2 + .03, .04), (b / 2 - .03, .04), (b / 2 - .03, h), (0, h + g), (-b / 2 + .03, h)], t - .06, (0, 0, 0), ton(farbe, .8), rund=.03)
    n = round(h / .085)
    for k in range(n):
        z = .05 + (k + .5) * (h - .05) / n; f = ton(farbe, .9 + .22 * rng.random())
        walze(.046, .046, b + .1, (t / 2 - .02, -b / 2 - .05, z), f, dreh=(-math.pi / 2, 0, 0), ecken=10, rund=.012, wellig=.005)
        walze(.046, .046, t + .1, (-t / 2 - .05, -b / 2 + .02, z + .02), ton(f, .95), dreh=(0, math.pi / 2, 0), ecken=10, rund=.012, wellig=.005)
        for (x, y, dreh) in ((t / 2 - .02, -b / 2 - .054, (-math.pi / 2, 0, 0)), (t / 2 - .02, b / 2 + .044, (-math.pi / 2, 0, 0)), (t / 2 + .044, -b / 2 + .02, (0, math.pi / 2, 0))):
            walze(.036, .036, .01, (x, y, z + (.02 if dreh[1] else 0)), (.85, .6, .3), dreh=dreh, ecken=10, rund=.003, wellig=0)
    for k in range(5): kasten((.03, (b - .1) / 5 - .008, g + .1), (t / 2 - .015, (k - 2) * (b - .1) / 5, h + g * .32), ton(farbe, 1.05 + .2 * (k % 2)), rund=.012, wellig=.004)

def holz():
    """Holzhütte: Blockhaus mit Schindeldach, Hackklotz mit Axt, Holzstapel, Schild mit Stamm"""
    b, t, h, g = .62, .64, .4, .36; rng = random.Random(11)
    blockwand(t, b, h, g, rng)
    dach(t, b, h, g, (.5, .3, .13), rng, art="schindel", reihen=5, ortgang=(.36, .2, .08), moos=((-.16, -.2), (.12, -.3)))
    tuer(t, -.12, (.62, .4, .18), hoch=.3, breit=.22)
    fenster((-.02, -b / 2 - .02, .27), 1, False, laden=None, balken=(.24, .12, .05))
    schild((t / 2 + .03, .14, .4), 0, z_stamm)
    # Hackklotz mit Axt
    walze(.075, .08, .11, (t / 2 + .26, .28, 0), (.45, .25, .1), ecken=14, rund=.012, wellig=.006); walze(.066, .066, .008, (t / 2 + .26, .28, .108), (.86, .62, .32), ecken=14, rund=.003, wellig=0)
    stab((t / 2 + .25, .27, .1), (t / 2 + .33, .19, .3), .013, HOLZ); kasten((.03, .09, .06), (t / 2 + .262, .262, .14), ton(STEIN, .9), rund=.012, dreh=(0, 0, .8), glanz=.4, rau=.3)
    holzstapel((-.02, -b / 2 - .2, 0), .34, .042, 0, 4)
    holzstapel((t / 2 + .2, -.34, 0), .22, .036, math.pi / 2, 3)
    for x, y in ((t / 2 + .34, .05), (t / 2 + .3, .4)): kugel((.03, .02, .008), (x, y, .006), (.86, .62, .32), teile=2, dreh=(0, 0, x * 9))
    drumherum(rng, ((t / 2 + .12, .42), (t / 2 + .38, -.14), (.36, -b / 2 - .12), (-t / 2 - .02, -b / 2 - .12), (t / 2 + .1, -.44)), blumen=False)
    pilz((-t / 2 + .02, -b / 2 - .4, 0), .9); pilz((-t / 2 + .09, -b / 2 - .36, 0), .6)

def offene_halle(t, b, h, rng, farbe=BALKEN, hinten=True):
    """vier Pfosten mit Kopfbändern und Rähm, hinten eine Bretterwand: Unterbau für Lager, Sägewerk und Stände"""
    for x, y in ((t / 2, -b / 2), (t / 2, b / 2), (-t / 2, -b / 2), (-t / 2, b / 2)):
        pfosten(x, y, h, .075, farbe); stein((x + .01, y - .01, -.02), .06, .9)
    kasten((.06, b + .1, .06), (t / 2, 0, h), farbe, rund=.02, wellig=.006); kasten((.06, b + .1, .06), (-t / 2, 0, h), farbe, rund=.02)
    kasten((t + .1, .06, .06), (0, -b / 2, h - .01), farbe, rund=.02, wellig=.006); kasten((t + .1, .06, .06), (0, b / 2, h - .01), farbe, rund=.02)
    for s_ in (-1, 1):
        stab((t / 2, s_ * (b / 2 - .02), h - .14), (t / 2, s_ * (b / 2 - .14), h - .02), .016, farbe)
        stab((s_ * (t / 2 - .02), -b / 2, h - .14), (s_ * (t / 2 - .14), -b / 2, h - .02), .016, farbe)
    if hinten:
        n = 6
        for k in range(n):
            kasten((.03, b / n - .006, h - .04), (-t / 2 + .01, (k - (n - 1) / 2) * b / n, h / 2), ton(HOLZ, .8 + .25 * rng.random()), rund=.012, wellig=.004)
            kasten((t / n - .006, .03, h - .04), ((k - (n - 1) / 2) * t / n, b / 2 - .01, h / 2), ton(HOLZ, .8 + .25 * rng.random()), rund=.012, wellig=.004)

def lager():
    """Lager: offene Halle mit Schindeldach, darunter Kisten, Säcke und Fässer, Laterne am Pfosten"""
    b, t, h, g = .68, .7, .42, .3; rng = random.Random(13)
    kasten((t + .12, b + .12, .04), (0, 0, .02), (.62, .42, .2), rund=.016, wellig=.006)
    for k in range(7): kasten((t + .13, .012, .012), (0, (k - 3) * (b + .1) / 7, .042), (.42, .26, .1), rund=.004, wellig=0)
    offene_halle(t, b, h, rng)
    profil([(-b / 2, h), (b / 2, h), (0, h + g)], .05, (-t / 2 + .02, 0, 0), ton(HOLZ, .9), rund=.02)
    profil([(-b / 2, h), (b / 2, h), (0, h + g)], .04, (t / 2 - .02, 0, 0), ton(HOLZ, .9), rund=.02)
    dach(t, b, h, g, (.56, .36, .16), rng, art="schindel", reihen=4, ortgang=(.4, .22, .09))
    kiste((.1, -.12, .04), .17, dreh=.1); kiste((.1, .11, .04), .16, (.7, .48, .22), -.08); kiste((.09, -.1, .176), .13, (.84, .6, .3), .3)
    kiste((-.12, -.14, .04), .15, (.72, .5, .24), .05)
    sack((.26, .16, .04), 1.0); sack((.27, .03, .04), .85, (.72, .56, .32)); sack((-.1, .14, .04), 1.1, (.82, .68, .44))
    fass((-.16, -.02, .04), .08, .19); fass((t / 2 + .2, .3, 0), .085, .2)
    laterne((t / 2 + .04, -b / 2, h - .08), 0)
    kiste((t / 2 + .22, -.3, 0), .15, dreh=.4); apfel((t / 2 + .2, -.31, .12), .3); apfel((t / 2 + .25, -.28, .12), .3)
    rundholz((.02, -b / 2 - .2, 0), .36, .045, .1); bretter((-.26, -b / 2 - .22, 0), 3, .3, .11, .1)
    drumherum(rng, ((t / 2 + .34, 0), (t / 2 + .1, .46), (.3, -b / 2 - .34), (-t / 2, -b / 2 - .12), (t / 2 + .32, -.46)))

def saege():
    """Sägewerk: rotes Dach auf Pfosten, darunter das große Sägeblatt im Sägebock mit einem Stamm, davor fertige Bretter"""
    b, t, h, g = .66, .7, .46, .34; rng = random.Random(17)
    offene_halle(t, b, h, rng, hinten=True)
    profil([(-b / 2, h), (b / 2, h), (0, h + g)], .04, (-t / 2 + .02, 0, 0), WAND, rund=.02)
    dach(t, b, h, g, ROT, rng, moos=((-.2, -.2),))
    # Sägebock vorn in der offenen Giebelseite, damit man das Blatt sieht: Tisch, Blatt mit Zähnen, Stamm, der gerade durchläuft
    sx = .24
    kasten((.5, .26, .05), (sx, -.04, .2), (.7, .46, .2), rund=.016, wellig=.005)
    for x, y in ((sx - .21, -.14), (sx + .21, -.14), (sx - .21, .06), (sx + .21, .06)): pfosten(x, y, .19, .05, BALKEN)
    blatt = walze(.17, .17, .014, (sx, -.047, .25), ton(STEIN, 1.25), dreh=(math.pi / 2, 0, 0), ecken=28, rund=.004, wellig=0, glanz=.6, rau=.25, huckel=0)
    for k in range(18):
        a = k * math.tau / 18
        kasten((.036, .014, .036), (sx + math.cos(a) * .175, -.04, .25 + math.sin(a) * .175), ton(STEIN, 1.15), rund=.006, dreh=(0, -a + .6, 0), glanz=.6, rau=.25, huckel=0)
    walze(.036, .036, .03, (sx, -.055, .25), ton(STEIN, .5), dreh=(math.pi / 2, 0, 0), ecken=12, rund=.006, wellig=0)
    rundholz((sx - .06, .06, .225), .44, .055, 0)
    bretter((t / 2 + .2, .3, 0), 5, .34, .12, math.pi / 2); bretter((t / 2 + .2, -.37, 0), 3, .26, .11, math.pi / 2 + .15)
    holzstapel((-.04, -b / 2 - .22, 0), .34, .042, 0, 3)
    for i in range(7): kugel((.028, .018, .007), (t / 2 + .14 + rng.random() * .12, -.24 + rng.random() * .4, .005), (.9, .7, .4), teile=2, dreh=(0, 0, i * 1.3))      # Späne
    kugel((.09, .07, .035), (sx + .1, -.24, .012), (.9, .72, .42), teile=3, wellig=.012, groesse=.05, huckel=.6)                                             # Sägemehl
    schild((t / 2 + .04, b / 2 - .12, h + .16), 0, z_stamm, .075)
    drumherum(rng, ((t / 2 + .36, .44), (t / 2 + .1, -.46), (.34, -b / 2 - .14), (-t / 2, -b / 2 - .14)), blumen=False)

def stand(t, b, h, rng, theke=(.7, .46, .2)):
    """Verkaufsstand: Rückwand und Seitenwand, vorn offen mit Theke auf der Seite +x und -y"""
    offene_halle(t, b, h, rng)
    kasten((.08, b - .02, .2), (t / 2 - .02, 0, .1), theke, rund=.02, wellig=.005); kasten((.13, b + .04, .035), (t / 2 - .01, 0, .215), ton(theke, 1.2), rund=.012, wellig=.004)
    kasten((t * .5, .08, .2), (t / 4, -b / 2 + .02, .1), theke, rund=.02, wellig=.005); kasten((t * .5 + .04, .13, .035), (t / 4, -b / 2 + .01, .215), ton(theke, 1.2), rund=.012, wellig=.004)

def sammler():
    """Sammelhütte: Stand mit Laubdach, Schild mit Apfel, Körbe und Kisten voller Äpfel"""
    b, t, h, g = .64, .66, .42, .32; rng = random.Random(19)
    stand(t, b, h, rng)
    profil([(-b / 2, h), (b / 2, h), (0, h + g)], .04, (-t / 2 + .02, 0, 0), WAND, rund=.02)
    dach(t, b, h, g, (.36, .62, .12), rng, art="laub", reihen=4, je=5, ortgang=None, ueber=.1)
    for i in range(6): kugel((.03, .016, .006), (rng.uniform(-.3, .3), -b / 2 - .12 + rng.uniform(-.02, .02), h + .02 + rng.random() * .06), (.3, .55, .1), teile=2, dreh=(.4, .3, i))
    schild((t / 2 + .05, 0, h + .17), 0, z_apfel, .09)
    for y in (-.16, .02, .2): korb((t / 2 + .0, y, .23), .05, apfel, .24)
    korb((t / 2 + .22, -.28, 0), .075, apfel); korb((t / 2 + .24, .2, 0), .065, apfel, .28)
    kiste((.1, -b / 2 - .16, 0), .16, dreh=.15)
    for dx, dy in ((0, 0), (.05, .03), (-.04, .04), (.02, -.05)): apfel((.1 + dx, -b / 2 - .16 + dy, .1), .3)
    kiste((-.2, -b / 2 - .18, 0), .14, (.7, .48, .22), -.1)
    for q in ((.2, -b / 2 + .02), (.34, -b / 2 + .0)): apfel((q[0], q[1], .23), .28)
    leiter_x = -t / 2 - .0
    drumherum(rng, ((t / 2 + .36, 0), (t / 2 + .12, .44), (.36, -b / 2 - .3), (-t / 2 - .04, -b / 2 - .1), (t / 2 + .34, -.46), (-.02, -b / 2 - .34)))

def saft():
    """Saftpresse: lila Dach, darunter die Presse mit großem Fass und Spindel, Flaschen auf der Theke, Schild mit Flasche"""
    b, t, h, g = .64, .66, .44, .32; rng = random.Random(23); LILA = (.5, .22, .72)
    stand(t, b, h, rng)
    profil([(-b / 2, h), (b / 2, h), (0, h + g)], .04, (-t / 2 + .02, 0, 0), WAND, rund=.02)
    dach(t, b, h, g, LILA, rng, moos=((-.18, -.22),))
    # Presse: Bottich, Spindel mit Querholz, Auslauf
    fass((-.04, .04, .0), .15, .26, (.62, .38, .16))
    walze(.022, .022, .26, (-.04, .04, .24), ton(STEIN, .7), ecken=10, rund=.004, wellig=0, glanz=.5, rau=.3)
    kasten((.3, .04, .04), (-.04, .04, .5), BALKEN, rund=.014, dreh=(0, 0, .5));
    for s_ in (-1, 1): kugel(.026, (-.04 + s_ * .13 * math.cos(.5), .04 + s_ * .13 * math.sin(.5), .5), BALKEN, teile=2)
    walze(.012, .012, .08, (.08, -.06, .07), ton(STEIN, .7), dreh=(0, math.pi / 2, -.6), ecken=8, rund=.003, wellig=0)
    for i, y in enumerate((-.2, -.08, .06, .2)):      # Flaschen auf der Theke
        walze(.026, .026, .075, (t / 2 - .0, y, .232), ((1, .55, .05), (1, .7, .1))[i % 2], ecken=10, rund=.01, wellig=0, glanz=.8, rau=.2, huckel=0)
        walze(.011, .011, .03, (t / 2 - .0, y, .307), (.9, .93, .95), ecken=8, rund=.003, wellig=0, glanz=.8); kugel(.013, (t / 2, y, .342), HOLZ, teile=2)
    schild((t / 2 + .05, 0, h + .17), 0, z_flasche, .09)
    korb((t / 2 + .24, -.26, 0), .07, apfel); fass((t / 2 + .22, .24, 0), .075, .17)
    kiste((.08, -b / 2 - .17, 0), .15, dreh=.1)
    for k in range(3): walze(.022, .022, .07, (.04 + k * .04, -b / 2 - .17, .12), (1, .6, .08), ecken=8, rund=.008, wellig=0, glanz=.8, rau=.2, huckel=0)
    drumherum(rng, ((t / 2 + .36, 0), (t / 2 + .1, .45), (.34, -b / 2 - .28), (-t / 2 - .02, -b / 2 - .1), (t / 2 + .34, -.46), (-.16, -b / 2 - .3)))

def steinhuette():
    """Steinhütte: Mauerwerk aus Bruchsteinen, Schieferdach, Schild mit Stein, davor Blöcke, Spitzhacke und Schubkarre"""
    b, t, h, g = .62, .64, .4, .34; rng = random.Random(29)
    wand(t, b, h, g, ton(STEIN, 1.05), fach=False, z0=0)
    for seite in (0, 1):      # Bruchsteine auf den sichtbaren Wänden
        for reihe in range(5):
            for k in range(6):
                u = (k + (.5 if reihe % 2 else 0)) / 6 - .46; z = .05 + reihe * .078
                if seite == 0 and abs(u * b + .12) < .13 and z < .34: continue
                q = (t / 2 + .012, u * b, z) if seite == 0 else (u * t, -b / 2 - .012, z)
                kugel((.03, .052, .036) if seite == 0 else (.052, .03, .036), q, ton(STEIN, .78 + .5 * rng.random()), teile=2, wellig=.01, groesse=.05)
    dach(t, b, h, g, (.34, .42, .56), rng, art="schiefer", reihen=5, ortgang=ton(STEIN, .7))
    tuer(t, -.12, (.5, .32, .16), hoch=.3, breit=.22, balken=ton(STEIN, .55))
    fenster((.0, -b / 2 - .02, .26), 1, False, laden=None, balken=ton(STEIN, .55))
    schild((t / 2 + .03, .15, .4), 0, z_stein)
    # Steinblöcke, Spitzhacke, Schubkarre
    for x, y, s_, f in ((t / 2 + .24, .26, .13, 1.1), (t / 2 + .3, .1, .1, .9), (t / 2 + .22, .2, .09, 1.25)):
        kasten((s_, s_ * 1.2, s_ * .8), (x, y, s_ * .4 + (.1 if f > 1.2 else 0)), ton(STEIN, f), rund=.02, dreh=(0, 0, x * 7), wellig=.008)
    stab((.1, -b / 2 - .1, 0), (.02, -b / 2 - .04, .3), .014, HOLZ); bogen([(-.06, -b / 2 - .03, .27), (.02, -b / 2 - .04, .31), (.1, -b / 2 - .06, .27)], .014, ton(STEIN, .55))
    kasten((.22, .16, .09), (-.2, -b / 2 - .2, .12), (.6, .36, .16), rund=.03, wellig=.005)
    walze(.05, .05, .03, (-.07, -b / 2 - .215, .05), ton(STEIN, .5), dreh=(math.pi / 2, 0, 0), ecken=14, rund=.008, wellig=0)
    for s_ in (-1, 1): stab((-.28, -b / 2 - .2 + s_ * .07, .13), (-.42, -b / 2 - .2 + s_ * .08, .17), .011, BALKEN)
    for dx, dy in ((0, 0), (.05, .03), (-.05, .02)): stein((-.2 + dx, -b / 2 - .2 + dy, .14), .04, .9 + .3 * rng.random())
    drumherum(rng, ((t / 2 + .36, -.2), (t / 2 + .1, .46), (.32, -b / 2 - .2), (t / 2 + .3, -.44)), blumen=False)
    stein((t / 2 + .12, -.4, 0), .06, .8); stein((t / 2 + .2, -.34, 0), .04, 1.1)

def back():
    """Bäckerei: rosa Dach, gestreifte Markise, Theke mit Törtchen, Schornstein mit Rauch, Schild mit Törtchen"""
    b, t, h, g = .66, .68, .46, .38; rng = random.Random(31); ROSA = (.95, .34, .5)
    sockel(t, b, rng); wand(t, b, h, g, (1, .9, .78))
    dach(t, b, h, g, ROSA, rng, moos=())
    schornstein(-.2, .14, h + g + .13, rng)
    tuer(t, .16, (.8, .5, .3), hoch=.3, breit=.2)
    # Verkaufsfenster zur Seite +x mit Markise und Auslage
    kasten((.04, .3, .2), (t / 2 + .01, -.14, .36), (.45, .25, .2), rund=.02); kasten((.03, .26, .16), (t / 2 + .02, -.14, .36), (.3, .16, .12), rund=.012)
    kasten((.13, .34, .04), (t / 2 + .07, -.14, .25), (.86, .62, .34), rund=.014, wellig=.004)
    for i in range(6):
        f = ROSA if i % 2 == 0 else (1, .97, .95)
        kasten((.2, .058, .03), (t / 2 + .1, -.14 + (i - 2.5) * .058, .5), f, rund=.012, dreh=(0, .42, 0), wellig=.003)
        kugel((.02, .028, .02), (t / 2 + .19, -.14 + (i - 2.5) * .058, .455), f, teile=2, huckel=0)
    for i, y in enumerate((-.25, -.14, -.03)):
        walze(.022, .028, .028, (t / 2 + .09, y, .27), (.86, .62, .36), ecken=10, rund=.006, wellig=0)
        kugel((.034, .034, .026), (t / 2 + .09, y, .31), ((1, .6, .72), (1, .95, .8), (.55, .3, .16))[i], teile=2, huckel=.2); kugel(.011, (t / 2 + .09, y, .338), (.85, .06, .1), teile=2, glanz=.7, huckel=0)
    # Auslage auf der Traufseite: Brote im Fenster, Markise
    fenster((-.02, -b / 2 - .014, .3), 1, True, laden=(.95, .5, .62))
    schild((t / 2 + .03, 0, h + g * .36), 0, z_kuchen, .08)
    fass((.3, -b / 2 - .15, 0), .07, .16); sack((-.3, -b / 2 - .15, 0), 1.0, (.92, .88, .8)); sack((-.19, -b / 2 - .19, 0), .8, (.9, .84, .72))
    drumherum(rng, ((t / 2 + .3, -.4), (t / 2 + .3, .36), (.1, -b / 2 - .26), (t / 2 + .12, .44), (-t / 2 - .02, -b / 2 - .08)))
    stein((t / 2 + .24, .18, -.01), .06, 1.15); stein((t / 2 + .36, .24, -.012), .05, 1.0)

def brunnen():
    """Brunnen: runder Rand aus Steinen, zwei Pfosten mit Welle und Kurbel, Eimer am Seil, kleines blaues Dach"""
    rng = random.Random(37); r = .26
    walze(r, r, .2, (0, 0, 0), ton(STEIN, .8), ecken=24, rund=.02, wellig=.006)
    for reihe in range(3):
        for k in range(12):
            a = (k + (.5 if reihe % 2 else 0)) * math.tau / 12
            kugel((.045, .07, .04), (math.cos(a) * r, math.sin(a) * r, .04 + reihe * .07), ton(STEIN, .8 + .5 * rng.random()), dreh=(0, 0, a), teile=2, wellig=.01, groesse=.05)
    reif(r - .01, .03, (0, 0, .225), ton(STEIN, 1.15))
    walze(r - .05, r - .05, .02, (0, 0, .15), (.1, .5, .85), ecken=24, rund=.004, wellig=0, glanz=1.0, rau=.12, huckel=0)
    for s_ in (-1, 1): pfosten(0, s_ * (r + .0), .62, .06, BALKEN)
    walze(.03, .03, 2 * r + .1, (0, -r - .05, .5), HOLZ, dreh=(-math.pi / 2, 0, 0), ecken=12, rund=.008, wellig=.003)
    stab((0, -r - .06, .5), (.0, -r - .13, .5), .012, ton(STEIN, .6)); stab((0, -r - .13, .5), (.08, -r - .13, .44), .012, ton(STEIN, .6)); kugel(.02, (.09, -r - .13, .43), HOLZ, teile=2)
    for k in range(4): reif(.034, .008, (0, -.04 + k * .025, .5), (.86, .76, .55), dreh=(math.pi / 2, 0, 0))
    stab((0, .0, .5), (0, .0, .36), .007, (.86, .76, .55))
    walze(.05, .06, .09, (0, 0, .27), (.62, .38, .16), ecken=12, rund=.01, wellig=.004); reif(.06, .008, (0, 0, .35), ton(STEIN, .55)); reif(.053, .008, (0, 0, .29), ton(STEIN, .55))
    # Dach
    b, t, h, g = 2 * r + .1, .44, .62, .2
    dach(t, b, h, g, (.16, .5, .86), rng, reihen=3, je=4, ortgang=None, ueber=.05, lang_ueber=.1)
    profil([(-b / 2, h), (b / 2, h), (0, h + g)], .04, (t / 2 - .03, 0, 0), HOLZ, rund=.02); profil([(-b / 2, h), (b / 2, h), (0, h + g)], .04, (-t / 2 + .03, 0, 0), HOLZ, rund=.02)
    walze(.06, .07, .1, (r + .16, -.12, 0), (.62, .38, .16), ecken=12, rund=.01, wellig=.004); reif(.07, .008, (r + .16, -.12, .1), ton(STEIN, .55))
    walze(.055, .055, .01, (r + .16, -.12, .08), (.1, .5, .85), ecken=12, rund=.003, wellig=0, glanz=1.0, rau=.12, huckel=0)
    for a in range(5): stein((math.cos(a * 1.3 + .4) * (r + .1), math.sin(a * 1.3 + .4) * (r + .1) - .02, -.01), .04 + .02 * rng.random(), .9 + .3 * rng.random())
    drumherum(rng, ((r + .2, .2), (.1, -r - .2), (r + .1, -.3), (-.1, -r - .16), (r + .26, .02)))

def bank():
    """Bank: Sitz und Lehne aus Brettern, geschwungene Wangen, daneben Blumen"""
    rng = random.Random(41)
    for s_ in (-1, 1):
        kasten((.07, .06, .2), (.06, s_ * .26, .1), HOLZ_D, rund=.02, wellig=.005); kasten((.07, .06, .4), (-.12, s_ * .26, .2), HOLZ_D, rund=.02, wellig=.005)
        kasten((.26, .05, .05), (-.03, s_ * .26, .205), HOLZ_D, rund=.02); kugel(.034, (-.12, s_ * .26, .41), HOLZ_D, teile=2)
    for k in range(3): kasten((.075, .62, .035), (.07 - k * .085, 0, .24), ton(HOLZ, 1.0 + .12 * (k % 2)), rund=.014, wellig=.005)
    for k in range(2): kasten((.035, .62, .08), (-.135, 0, .31 + k * .095), ton(HOLZ, 1.1 - .12 * k), rund=.014, dreh=(0, -.12, 0), wellig=.005)
    drumherum(rng, ((.2, .34), (.22, -.3), (-.2, -.38), (.26, .02)))
    blume((.02, -.42, 0), (1, .3, .5), 1.0); blume((-.06, .44, 0), (1, .72, .08), .9); stein((.24, -.16, -.01), .05, 1.1)

def laternenmast():
    """Laterne am Weg: dunkler Mast auf einem Stein, geschwungener Arm, leuchtende Laterne"""
    rng = random.Random(43); D = (.16, .13, .12)
    walze(.085, .07, .07, (0, 0, 0), STEIN, ecken=14, rund=.02, wellig=.006); walze(.05, .04, .06, (0, 0, .06), D, ecken=12, rund=.01, wellig=0)
    walze(.026, .022, .62, (0, 0, .1), D, ecken=12, rund=.006, wellig=.003); reif(.03, .01, (0, 0, .4), D); kugel(.034, (0, 0, .73), D, teile=2)
    bogen([(0, 0, .66), (.05, -.05, .72), (.11, -.11, .7), (.13, -.13, .64)], .013, D)
    q = Vector((.13, -.13, .53))
    kasten((.09, .09, .12), q, (1, .8, .25), rund=.02, glanz=.8, rau=.15, huckel=0)
    for dx, dy in ((1, 1), (1, -1), (-1, 1), (-1, -1)): kasten((.014, .014, .13), q + Vector((dx * .045, dy * .045, 0)), D, rund=.005)
    kasten((.13, .13, .025), q + Vector((0, 0, .07)), D, rund=.01); kugel((.05, .05, .035), q + Vector((0, 0, .09)), D, teile=2); kasten((.11, .11, .02), q + Vector((0, 0, -.066)), D, rund=.008)
    stab(q + Vector((0, 0, .11)), (.13, -.13, .64), .006, D)
    drumherum(rng, ((.12, .1), (-.08, -.14), (.14, -.02)))

def beet():
    """Blumenbeet: Rahmen aus Brettern, dunkle Erde, Reihen von Blumen in drei Farben"""
    rng = random.Random(47); s = .62
    for a, gr_, ort in ((0, (s, .05, .13), (0, -s / 2, .065)), (0, (s, .05, .13), (0, s / 2, .065)), (0, (.05, s, .13), (s / 2, 0, .065)), (0, (.05, s, .13), (-s / 2, 0, .065))):
        kasten(gr_, ort, ton(HOLZ, .95 + .15 * rng.random()), rund=.018, wellig=.006)
    for x, y in ((s / 2, s / 2), (s / 2, -s / 2), (-s / 2, -s / 2), (-s / 2, s / 2)): pfosten(x, y, .17, .065, HOLZ_D)
    kasten((s - .04, s - .04, .09), (0, 0, .055), ERDE, rund=.02, wellig=.014)
    for i in range(14): kugel((.04, .035, .02), (rng.uniform(-.24, .24), rng.uniform(-.24, .24), .1), ton(ERDE, .8 + .5 * rng.random()), teile=2, wellig=.008, groesse=.03)
    farben = ((1, .3, .5), (1, .45, .62), (1, .72, .08), (1, 1, 1))
    for i in range(4):
        for k in range(4):
            x, y = (i - 1.5) * .135 + rng.uniform(-.015, .015), (k - 1.5) * .135 + rng.uniform(-.015, .015)
            kugel((.04, .04, .03), (x, y, .115), (.14, .42, .05), teile=2, wellig=.012, groesse=.05, huckel=.5); blume((x, y, .1), farben[(i + k * 3) % 4], .95 + .25 * rng.random())
    walze(.04, .05, .09, (s / 2 + .14, -.2, 0), (.3, .5, .65), ecken=12, rund=.01, wellig=.003, glanz=.5); stab((s / 2 + .17, -.2, .07), (s / 2 + .25, -.2, .11), .012, (.3, .5, .65))
    drumherum(rng, ((s / 2 + .12, .2), (.1, -s / 2 - .12), (s / 2 + .1, -.36)))

def baustelle():
    """Baustelle für ein Feld: Gerüst aus Stangen, Bretterstapel, Sandhaufen, Steine, Eimer"""
    rng = random.Random(53); s = .56; H = (.72, .46, .2)
    for x, y in ((s / 2, s / 2), (s / 2, -s / 2), (-s / 2, -s / 2), (-s / 2, s / 2)): pfosten(x, y, .46, .05, ton(H, .9 + .2 * rng.random()))
    for z in (.2, .42):
        kasten((s + .08, .04, .04), (0, -s / 2, z), H, rund=.014, wellig=.005); kasten((s + .08, .04, .04), (0, s / 2, z), ton(H, .9), rund=.014)
        kasten((.04, s + .08, .04), (s / 2, 0, z + .01), H, rund=.014, wellig=.005); kasten((.04, s + .08, .04), (-s / 2, 0, z + .01), ton(H, .9), rund=.014)
    stab((s / 2, -s / 2, .04), (s / 2, s / 2, .4), .014, ton(H, .8)); stab((-s / 2, -s / 2, .4), (s / 2, -s / 2, .04), .014, ton(H, .8))
    for k in range(3): kasten((s * .9, .1, .028), (0, -.12 + k * .11, .245), ton(H, 1.1 + .1 * (k % 2)), rund=.01, wellig=.004)
    kugel((.16, .14, .09), (-.05, .1, .02), SAND, wellig=.02, groesse=.08, teile=3, huckel=.6)
    bretter((s / 2 + .2, .1, 0), 4, .34, .11, math.pi / 2 + .1)
    for x, y in ((s / 2 + .18, -.26), (s / 2 + .26, -.2), (s / 2 + .2, -.16)): kasten((.1, .08, .06), (x, y, .03 + (.06 if y > -.19 else 0)), ton(STEIN, .9 + .3 * rng.random()), rund=.016, dreh=(0, 0, x * 5), wellig=.006)
    walze(.045, .055, .09, (.12, -s / 2 - .18, 0), (.55, .58, .62), ecken=12, rund=.01, wellig=.003, glanz=.5, rau=.3)
    stab((-.2, -s / 2 - .12, 0), (-.26, -s / 2 - .05, .36), .014, HOLZ); kasten((.1, .02, .12), (-.2, -s / 2 - .13, .05), ton(STEIN, .7), rund=.01, dreh=(.25, 0, .3), glanz=.4, rau=.3)
    drumherum(rng, ((s / 2 + .1, .4), (-.1, -s / 2 - .26), (s / 2 + .3, -.4)), blumen=False)

# ---------- Natur ----------
def tanne():
    """Tanne: Stamm mit Wurzeln, vier Lagen dunkler Zweige aus einzelnen Polstern, Zapfen, am Fuß Gras und Pilze"""
    rng = random.Random(59); G1, G2 = (.05, .3, .12), (.08, .4, .16)
    walze(.085, .06, .3, (0, 0, 0), (.36, .17, .07), ecken=12, rund=.01, wellig=.008)
    for k in range(5):
        a = k * math.tau / 5 + .3
        kugel((.08, .04, .035), (math.cos(a) * .09, math.sin(a) * .09, .02), (.3, .14, .06), dreh=(0, 0, a), teile=2, wellig=.008, groesse=.05)
    for lage, (z, r, hh) in enumerate(((.2, .36, .34), (.42, .3, .32), (.64, .23, .3), (.86, .15, .3))):
        walze(r, .03, hh, (0, 0, z), G1, ecken=14, rund=.03, wellig=.012)
        n = 11 - lage * 2
        for k in range(n):
            a = k * math.tau / n + lage * .5
            kugel((r * .36, r * .22, .05), (math.cos(a) * r * .86, math.sin(a) * r * .86, z + .035), G2 if k % 2 else ton(G2, .8), dreh=(0, .35, a), teile=2, wellig=.012, groesse=.06, huckel=.5)
            kugel((r * .26, r * .17, .04), (math.cos(a + .3) * r * .55, math.sin(a + .3) * r * .55, z + hh * .4), ton(G2, 1.12), dreh=(0, .5, a + .3), teile=2, wellig=.01, groesse=.05, huckel=.5)
    kugel((.05, .05, .09), (0, 0, 1.2), ton(G2, 1.1), teile=3, wellig=.008, groesse=.04)
    for a, z, r in ((.6, .3, .3), (3.9, .52, .24), (5.2, .3, .31)): walze(.024, .014, .07, (math.cos(a) * r, math.sin(a) * r, z - .07), (.45, .25, .1), ecken=8, rund=.006, wellig=.003)
    drumherum(rng, ((.2, -.22), (.26, .1), (-.02, -.3), (.1, .3)), blumen=False)
    pilz((.24, -.1, 0), 1.0); pilz((.3, -.04, 0), .65); stein((-.1, -.26, -.01), .05, 1.0)

def fels():
    """Fels: großer Brocken aus mehreren Klumpen mit Rissen, kleine Steine, Moos und Gras"""
    rng = random.Random(61)
    for (x, y, z, r, f) in ((0, 0, .1, .3, 1.0), (.12, -.14, .06, .2, 1.15), (-.16, .08, .08, .21, .88), (.02, .16, .2, .18, 1.08), (.2, .1, .02, .14, .95)):
        kugel((r, r * .9, r * .85), (x, y, z + r * .5), ton(STEIN, f), dreh=(.2 * x, .3, x * 7 + y * 3), wellig=.03, groesse=.16, teile=4, huckel=.6)
    for pfad in ([(.3, -.06, .2), (.27, -.1, .32), (.2, -.12, .42)], [(.14, -.3, .1), (.2, -.27, .2)]): bogen(pfad, .006, ton(STEIN, .5))
    for x, y, r in ((.34, -.2, .06), (.26, -.32, .045), (-.02, -.36, .055), (.38, .14, .05), (-.3, -.14, .05)): stein((x, y, -.01), r, .85 + .4 * rng.random())
    for x, y, z in ((.08, -.1, .4), (-.1, .0, .42), (.16, .08, .44)):
        for dx, dy, r in ((0, 0, .04), (.045, .015, .03), (-.03, .035, .025)): kugel((r, r, r * .6), (x + dx, y + dy, z), (.13, .36, .06), teile=2, wellig=.008, groesse=.03, huckel=.6)
    drumherum(rng, ((.4, -.04), (.14, -.42), (.36, .3), (-.2, -.34)))

def beerenbusch():
    """Beerenbusch: dichter Busch aus vielen Blattpolstern, voller blauer Beeren"""
    rng = random.Random(67)
    for i, (dx, dy, dz, q) in enumerate(((0, 0, .26, .3), (.2, .04, .2, .22), (-.2, -.06, .2, .23), (.04, -.2, .18, .22), (-.04, .2, .2, .21), (.16, -.16, .12, .17), (-.16, .16, .12, .16))):
        kugel((q, q, q * .85), (dx, dy, dz), (.1, .36, .04) if i % 2 else (.15, .44, .05), wellig=.03, groesse=.12, teile=3, huckel=.5)
    for i in range(46):      # Blattpolster
        a, hh = rng.uniform(0, math.tau), rng.uniform(.1, 1); r = .34 * math.sqrt(1 - (hh * .8) ** 2)
        kugel((.06, .04, .02), (math.cos(a) * r, math.sin(a) * r, .1 + hh * .42), ton((.17, .5, .07), .8 + .5 * rng.random()), dreh=(rng.uniform(-.6, .6), rng.uniform(-.6, .6), a), teile=2)
    for i in range(16):      # Beeren in kleinen Trauben
        a = -math.pi * .25 + rng.uniform(-1.5, 1.5); hh = rng.uniform(.15, .85); r = .36 * math.sqrt(1 - (hh * .8) ** 2)
        for dx, dz in ((0, 0), (.03, .02), (-.02, .03)):
            kugel(.03, (math.cos(a) * r + dx, math.sin(a) * r - dx, .1 + hh * .42 + dz), (.22, .18, .7) if i % 3 else (.36, .2, .7), teile=2, glanz=.7, huckel=0)
    drumherum(rng, ((.36, -.1), (.1, -.38), (.34, .24)))

def wiese():
    """Blumenwiese: dichtes hohes Gras in Büscheln, dazwischen viele Blumen"""
    rng = random.Random(71)
    kugel((.42, .42, .05), (0, 0, .0), (.2, .5, .1), wellig=.02, groesse=.1, teile=3, huckel=.5)
    for i in range(34):
        a, r = rng.uniform(0, math.tau), .38 * math.sqrt(rng.random())
        gras((math.cos(a) * r, math.sin(a) * r, .02), 4 + i % 3, 1.3 + .7 * rng.random())
    farben = ((1, .3, .5), (1, .45, .62), (1, .72, .08), (1, 1, 1), (.6, .4, .95))
    for i in range(13):
        a, r = i * 2.4, .34 * math.sqrt((i + .5) / 13)
        blume((math.cos(a) * r, math.sin(a) * r, .02), farben[i % 5], 1.2 + .4 * rng.random())
    stein((.36, -.24, -.01), .045, 1.1); stein((-.3, -.3, -.01), .035, .9)

def teich():
    """Teich: Wasser in einem Ring aus Ufersteinen, Seerosen, Schilf mit Rohrkolben"""
    rng = random.Random(73)
    kugel((.4, .36, .03), (0, 0, .0), (.2, .5, .1), teile=3, wellig=.01, groesse=.1)
    walze(.33, .33, .03, (0, 0, .0), (.08, .5, .88), ecken=28, rund=.006, wellig=0, glanz=1.0, rau=.1, huckel=0)
    kugel((.2, .16, .004), (.04, -.05, .032), (.3, .72, .98), teile=3, glanz=1.0, rau=.1, huckel=0)
    for k in range(17):
        a = k * math.tau / 17; r = .345 + .02 * rng.random()
        stein((math.cos(a) * r, math.sin(a) * r * .95, -.005), .05 + .025 * rng.random(), .8 + .5 * rng.random())
    for x, y, s_ in ((.1, -.12, 1.0), (-.12, .04, .8), (.02, .14, .65)):
        kugel((.06 * s_, .06 * s_, .008), (x, y, .036), (.2, .56, .14), teile=2, huckel=.2)
        if s_ > .7:
            for i in range(5): kugel((.022, .012, .012), (x + math.cos(i * 1.26) * .018, y + math.sin(i * 1.26) * .018, .05), (1, .7, .82), dreh=(0, -.5, i * 1.26), teile=2)
            kugel(.01, (x, y, .056), GELB, teile=2)
    for a, n in ((2.2, 4), (3.6, 3), (.9, 3)):
        for k in range(n):
            x, y = math.cos(a + k * .12) * .36, math.sin(a + k * .12) * .34; hh = .26 + .1 * rng.random()
            walze(.008, .006, hh, (x, y, 0), (.3, .56, .12), dreh=(rng.uniform(-.1, .1), rng.uniform(-.1, .1), 0), ecken=6, rund=0, wellig=0)
            if k % 2 == 0: walze(.018, .018, .07, (x, y, hh - .03), (.4, .22, .1), ecken=8, rund=.008, wellig=0)
            kugel((.05, .012, .004), (x + .03, y, hh * .5), (.24, .5, .1), dreh=(0, -1.0, a), teile=2)
    drumherum(rng, ((.42, -.2), (.2, -.42), (-.1, -.44)))

def geschenk():
    """Geschenk: rote Schachtel mit Deckel, gelbes Band und Schleife"""
    kasten((.34, .34, .26), (0, 0, .13), (.86, .1, .12), rund=.03, wellig=.006); kasten((.38, .38, .08), (0, 0, .29), (.95, .16, .16), rund=.03, wellig=.005)
    kasten((.39, .07, .34), (0, 0, .17), GELB, rund=.02); kasten((.07, .39, .34), (0, 0, .17), GELB, rund=.02)
    for s_ in (-1, 1):
        kugel((.09, .05, .05), (s_ * .07, -s_ * .03, .37), GELB, dreh=(0, s_ * .5, -.5), teile=3, huckel=.2); kugel((.03, .06, .012), (s_ * .1, s_ * .08, .335), ton(GELB, .92), dreh=(.2, 0, s_ * .6), teile=2)
    kugel(.035, (0, 0, .36), ton(GELB, .9), teile=2)
    for x, y, f in ((.26, -.2, (1, 1, .6)), (-.2, -.28, (1, .9, .4)), (.3, .16, (1, 1, .7))): kugel(.016, (x, y, .02), f, teile=2, glanz=.8, huckel=0)

def weg():
    """Wegstück: festgetretener Sand als flache Platte mit runden Kanten, darin Kiesel und kleine Dellen"""
    rng = random.Random(79)
    kasten((.98, .98, .05), (0, 0, .0), SAND, rund=.06, wellig=.012)
    for i in range(22):
        x, y = rng.uniform(-.4, .4), rng.uniform(-.4, .4)
        kugel((.03 + .02 * rng.random(), .025 + .015 * rng.random(), .01), (x, y, .026), ton(SAND, .82 + .3 * rng.random()), dreh=(0, 0, i), teile=2)
    for i in range(7): kugel((.022, .018, .012), (rng.uniform(-.38, .38), rng.uniform(-.38, .38), .028), ton(STEIN, 1.1 + .3 * rng.random()), teile=2)

# ---------- Waren und Zeichen (kleine Bilder ohne Boden) ----------
from mathutils import Matrix
ZUR_KAMERA = Matrix((-K.D, K.R, K.U)).transposed()      # dreht ein Teil so, dass seine x-Achse zur Kamera des Spielbilds zeigt

def schau(teile, ort=(0, 0, .4), roll=0.0):
    """Gruppe aus Teilen, die in der Ebene y/z gebaut sind: dreht sie flach zur Kamera"""
    g = gruppe("zeichen", teile, ort); g.rotation_euler = (ZUR_KAMERA @ Matrix.Rotation(roll, 3, 'X')).to_euler(); return g

def platte(umriss, dick, farbe, rund=.04, **stoff):
    """Umriss in (y, z) als dickes, rundes Kissen"""
    return profil(umriss, dick, (0, 0, 0), farbe, rund=rund, **stoff)

def w_beere():
    for x, y, z, r in ((0, 0, .1, .1), (.15, -.03, .09, .09), (.06, -.11, .21, .085), (-.02, .13, .09, .08)):
        kugel(r, (x, y, z), (.22, .18, .7) if r > .082 else (.34, .2, .7), teile=3, glanz=.6, rau=.3, huckel=.1)
        kugel((r * .3, r * .3, r * .12), (x + r * .25, y - r * .25, z + r * .86), (.1, .08, .35), teile=2)
    kugel((.1, .05, .012), (-.1, -.02, .2), GRUEN_H, dreh=(0, -.5, .7), teile=2); kugel((.08, .04, .012), (.0, .08, .22), ton(GRUEN_H, .8), dreh=(0, -.4, 2.2), teile=2)

def w_blume():
    t = [kugel((.03, .1, .1), (0, math.cos(i * math.tau / 5) * .12, math.sin(i * math.tau / 5) * .12), (1, .36, .58) if i % 2 else (1, .45, .65), teile=3, huckel=.15) for i in range(5)]
    t.append(kugel((.04, .07, .07), (.03, 0, 0), (1, .75, .1), teile=3, huckel=.3))
    t.append(stab((-.02, 0, -.1), (-.02, .04, -.42), .02, (.16, .5, .08)))
    for s_ in (-1, 1): t.append(kugel((.015, .09, .04), (-.02, .03 + s_ * .08, -.28 - s_ * .03), (.2, .56, .1), dreh=(s_ * -.6, 0, 0), teile=2))
    schau(t, (0, 0, .5))

def w_kuchen():
    walze(.12, .17, .17, (0, 0, 0), (.86, .62, .36), ecken=16, rund=.012, wellig=.004)
    for k in range(12):
        a = k * math.tau / 12; stab((math.cos(a) * .123, math.sin(a) * .123, .005), (math.cos(a) * .168, math.sin(a) * .168, .165), .012, (.74, .5, .26))
    for z, r, f in ((.2, .18, (1, .55, .7)), (.27, .14, (1, .62, .76)), (.33, .095, (1, .7, .82))): kugel((r, r, .06), (0, 0, z), f, teile=3, wellig=.008, groesse=.08, huckel=.25)
    kugel(.05, (0, 0, .4), (.86, .05, .1), teile=3, glanz=.8, rau=.2, huckel=0)
    for i in range(9): kugel((.02, .007, .007), (math.cos(i * 2.4) * (.07 + .012 * (i % 5)), math.sin(i * 2.4) * (.07 + .012 * (i % 5)), .25 + .02 * (i % 3)), ((1, 1, 1), (1, .85, .2), (.4, .8, 1))[i % 3], dreh=(0, 0, i), teile=2)

def w_saft():
    walze(.1, .1, .25, (0, 0, 0), (1, .56, .04), ecken=16, rund=.03, wellig=0, glanz=.9, rau=.15, huckel=0)
    kugel((.1, .1, .07), (0, 0, .25), (1, .62, .1), teile=3, glanz=.9, rau=.15, huckel=0)
    walze(.042, .04, .1, (0, 0, .29), (.86, .93, .95), ecken=12, rund=.008, wellig=0, glanz=.9, rau=.15, huckel=0)
    reif(.046, .012, (0, 0, .385), (.8, .9, .93)); walze(.036, .03, .05, (0, 0, .385), (.62, .4, .2), ecken=10, rund=.01, wellig=.003)
    walze(.103, .103, .1, (0, 0, .07), (1, .95, .8), ecken=16, rund=.004, wellig=0); kugel((.02, .045, .045), (.096, -.02, .12), (1, .5, .05), teile=2)

def w_stein():
    for x, y, z, r, f in ((0, 0, .0, .2, 1.0), (.12, -.1, .0, .13, 1.15), (-.1, .1, .02, .14, .88)):
        kugel((r, r * .9, r * .75), (x, y, z + r * .6), ton(STEIN, f), dreh=(.2, .2, x * 9), wellig=.025, groesse=.12, teile=4, huckel=.6)

def w_wasser():
    walze(.14, .18, .22, (0, 0, 0), (.62, .38, .16), ecken=16, rund=.012, wellig=.005)
    for k in range(12):
        a = k * math.tau / 12; stab((math.cos(a) * .142, math.sin(a) * .142, .01), (math.cos(a) * .182, math.sin(a) * .182, .215), .008, (.42, .24, .1))
    reif(.158, .014, (0, 0, .07), ton(STEIN, .55)); reif(.176, .014, (0, 0, .18), ton(STEIN, .55))
    walze(.162, .162, .012, (0, 0, .215), (.12, .55, .9), ecken=16, rund=.003, wellig=0, glanz=1.0, rau=.1, huckel=0); kugel((.07, .05, .004), (.03, -.03, .229), (.5, .82, 1), teile=2, glanz=1.0, huckel=0)
    reif(.172, .02, (0, 0, .222), (.5, .3, .12))
    bogen([(0, -.18, .2), (0, -.16, .36), (0, 0, .43), (0, .16, .36), (0, .18, .2)], .012, ton(STEIN, .6))

def z_herz():
    u = [(16 * math.sin(a) ** 3 * .018, (13 * math.cos(a) - 5 * math.cos(2 * a) - 2 * math.cos(3 * a) - math.cos(4 * a)) * .018) for a in (k * math.tau / 28 for k in range(28))]
    schau([platte(u, .16, (.9, .08, .14), rund=.07, glanz=.6, rau=.3, huckel=.1)])

def z_kiste_bild(): kiste((0, 0, 0), .36, dreh=0.0)

def z_lupe():
    t = [reif(.17, .034, (0, 0, .08), (.3, .32, .38), dreh=(0, math.pi / 2, 0), glanz=.5, rau=.3), kugel((.02, .15, .15), (0, 0, .08), (.62, .86, 1), teile=3, glanz=1.0, rau=.08, huckel=0),
         kugel((.012, .05, .03), (.018, -.05, .14), (1, 1, 1), teile=2, huckel=0, dreh=(.6, 0, 0)), stab((0, .13, -.05), (0, .3, -.22), .04, (.6, .36, .16)), stab((0, .11, -.03), (0, .15, -.07), .046, (.3, .32, .38))]
    schau(t)

def z_mond():
    """Mondsichel: eine gebogene Wurst aus Knete, in der Mitte dick, an den Enden spitz"""
    t = []
    for i in range(49):
        k = i / 48 * 2 - 1; a = k * math.radians(118); r = .105 * (1 - abs(k) ** 1.7) + .012
        t.append(kugel((.055, r, r), (0, -math.cos(a) * .2 + .06, math.sin(a) * .2), (1, .82, .2), teile=2, glanz=.5, rau=.35, huckel=.1))
    schau(t, roll=-.3)

def z_schaufel():
    t = [stab((0, 0, -.02), (0, 0, .36), .026, (.62, .38, .16)), kasten((.05, .13, .045), (0, 0, .37), (.5, .3, .12), rund=.02),
         platte([(-.11, -.02), (.11, -.02), (.11, -.2), (0, -.32), (-.11, -.2)], .035, ton(STEIN, 1.15), rund=.016, glanz=.5, rau=.3, huckel=0),
         kasten((.045, .06, .08), (0, 0, -.03), ton(STEIN, .7), rund=.014)]
    schau(t, (0, 0, .42), roll=.6)

def z_schloss():
    t = [kasten((.15, .34, .26), (0, 0, -.08), (.95, .68, .1), rund=.05, glanz=.6, rau=.3, huckel=.1), kugel((.02, .045, .045), (.076, 0, -.05), (.2, .12, .04), teile=2, huckel=0),
         kasten((.02, .03, .09), (.076, 0, -.11), (.2, .12, .04), rund=.008)]
    t += bogen([(0, -.1, .04), (0, -.1, .17), (0, -.05, .25), (0, .05, .25), (0, .1, .17), (0, .1, .04)], .034, ton(STEIN, .8))
    schau(t, (0, 0, .42))

def z_sonne():
    t = [platte([(math.cos(k * math.tau / 24) * .19, math.sin(k * math.tau / 24) * .19) for k in range(24)], .13, (1, .8, .1), rund=.05, glanz=.5, rau=.35, huckel=.15)]
    for k in range(8):
        a = k * math.tau / 8
        t.append(kugel((.035, .04, .075), (0, math.cos(a) * .3, math.sin(a) * .3), (1, .68, .06), dreh=(a - math.pi / 2, 0, 0), teile=3, huckel=.15))
    schau(t)

def stern_leer():
    u = [(math.sin(i * math.pi / 5) * (.3 if i % 2 == 0 else .15), math.cos(i * math.pi / 5) * (.3 if i % 2 == 0 else .15)) for i in range(10)]
    schau([platte(u, .1, (.36, .42, .52), rund=.035, rau=.6, huckel=.3)])

def bildchen(name, bauen, rand=16, breit=288, hoch=None):
    """Ware oder Zeichen ohne Boden und Schatten. Der Ausschnitt richtet sich selbst ein: erst ein grobes Bild von weitem,
    daraus der Umriss, dann das richtige Bild so, dass der Gegenstand das Bild bis auf den Rand füllt"""
    import numpy as np
    from PIL import Image
    hoch = hoch or breit
    K.raeume(); bauen(); boden = bpy.data.objects["boden"]; boden.hide_render = True
    sz = bpy.context.scene; proben = sz.cycles.samples; entrauschen = sz.cycles.use_denoising
    sz.cycles.samples = 2; sz.cycles.use_denoising = False
    p0 = max(breit, hoch) / 7.0; K.kamera(breit, hoch, breit / 2, hoch / 2, ppu=p0)      # von weitem: 7 Einheiten passen ins Bild
    sz.render.filepath = "/tmp/bildchen_probe.png"; bpy.ops.render.render(write_still=True)
    al = np.array(Image.open("/tmp/bildchen_probe.png").convert("RGBA"))[:, :, 3] > 24; f0 = hoch / al.shape[0]
    ys, xs = np.where(al); x0, x1, y0, y1 = xs.min() * f0, (xs.max() + 1) * f0, ys.min() * f0, (ys.max() + 1) * f0
    f = min((breit - 2 * rand) / (x1 - x0), (hoch - 2 * rand) / (y1 - y0))
    sz.cycles.samples = proben; sz.cycles.use_denoising = entrauschen
    K.kamera(breit, hoch, breit / 2 - ((x0 + x1) / 2 - breit / 2) * f, hoch / 2 - ((y0 + y1) / 2 - hoch / 2) * f, ppu=p0 * f)
    K.male(K.ZIEL + name + ".png"); boden.hide_render = False

BILDCHEN = dict(beere=("d_beere", w_beere), blume=("d_blume", w_blume), kuchen=("d_kuchen", w_kuchen), saftware=("d_saft", w_saft), steinware=("d_stein", w_stein), wasser=("d_wasser", w_wasser),
                herz=("z_herz", z_herz), kiste=("z_kiste", z_kiste_bild), lupe=("z_lupe", z_lupe), mond=("z_mond", z_mond), schaufel=("z_schaufel", z_schaufel), schloss=("z_schloss", z_schloss),
                sonne=("z_sonne", z_sonne), stern_leer=("stern_leer", stern_leer))

# ---------- Große Gebäude (2 x 2 Felder), Rakete, Wolke ----------
def sammle(bauen, ort=(0, 0, 0), mass=1.0, dreh=0.0):
    """baut etwas und fasst alles Neue zu einer Gruppe zusammen, die sich versetzen, drehen und vergrößern lässt"""
    vorher = set(bpy.data.objects); bauen()
    g = gruppe("teil", [o for o in bpy.data.objects if o not in vorher and o.parent is None], ort)
    g.scale = (mass, mass, mass); g.rotation_euler = (0, 0, dreh); return g

def huette(farbe=ROT, seed=3):
    """kleine Hütte fürs Baumhaus: Bretterwände, Ziegeldach, Tür und Fenster"""
    b, t, h, g = .42, .42, .28, .22; rng = random.Random(seed)
    wand(t, b, h, g, WAND, fach=True, z0=0)
    dach(t, b, h, g, farbe, rng, reihen=3, je=4, ueber=.06, lang_ueber=.14)
    tuer(t, -.02, hoch=.2, breit=.15, stufe=False)
    fenster((0, -b / 2 - .014, .17), 1, False, gr=.62)

def grossbaum(aepfel=True):
    """Der große Baum fürs Baumhaus: hoher, dicker Stamm mit Rinde und Wurzeln, mächtige Krone aus Blattpolstern, Äpfel"""
    rng = random.Random(83); STAMM, RINDE = (.36, .17, .07), (.2, .09, .035)
    walze(.27, .17, 1.0, (0, 0, 0), STAMM, ecken=18, wellig=.02)
    for w in range(7):
        a = w * math.tau / 7 + .4
        kugel((.2, .09, .1), (math.cos(a) * .25, math.sin(a) * .25, .05), STAMM, dreh=(0, 0, a), wellig=.014, groesse=.12)
    for w in range(10):
        a = w * math.tau / 10 + .2
        bogen([(math.cos(a + d) * (.265 - z * .1), math.sin(a + d) * (.265 - z * .1), z) for z, d in ((.1, 0), (.34, .08), (.6, -.05), (.9, .04))], .011, RINDE)
    for a, z in ((-.5, .92), (.9, .98), (2.6, .9), (4.1, .96)): stab((math.cos(a) * .1, math.sin(a) * .1, z - .1), (math.cos(a) * .42, math.sin(a) * .42, z + .22), .06, STAMM)
    for i, (x, y, z, r) in enumerate(((0, 0, 1.62, .52), (.42, .1, 1.45, .4), (-.42, -.08, 1.45, .42), (.08, -.42, 1.4, .4), (-.08, .42, 1.48, .4), (.3, -.3, 1.78, .34), (-.28, .26, 1.82, .34), (.02, .02, 2.0, .36))):
        kugel((r, r, r * .86), (x, y, z), (.1, .38, .05) if i % 2 else (.14, .46, .06), wellig=.04, groesse=.2, teile=4, huckel=.5)
    for i in range(150):      # Blattpolster über der ganzen Krone
        a, hh = rng.uniform(0, math.tau), rng.uniform(-.55, 1); r = .78 * math.sqrt(max(1 - (hh * .86) ** 2, .05))
        kugel((.1, .065, .03), (math.cos(a) * r, math.sin(a) * r, 1.6 + hh * .62), ton((.18, .52, .08), .78 + .5 * rng.random()), dreh=(rng.uniform(-.7, .7), rng.uniform(-.7, .7), a), teile=2)
    if aepfel:
        for i in range(14):
            a = -math.pi * .25 + rng.uniform(-1.7, 1.7); hh = rng.uniform(-.4, .8); r = .8 * math.sqrt(1 - (hh * .86) ** 2)
            apfel((math.cos(a) * r, math.sin(a) * r, 1.52 + hh * .62), .42)
    drumherum(rng, ((.5, -.3), (.2, -.6), (.6, .2), (-.3, -.6), (.66, -.06), (-.56, -.36)))
    pilz((.44, -.44, 0), 1.2); pilz((.52, -.36, 0), .8); stein((-.1, -.62, -.01), .07, 1.0); stein((.7, .34, -.01), .06, 1.1)

def plattform(z=.66, s=1.05):
    """Deck aus Brettern rund um den Stamm, auf Streben, mit Geländer an den sichtbaren Seiten und Leiter"""
    n = 9
    for k in range(n): kasten((s, s / n - .008, .04), (0, (k - (n - 1) / 2) * s / n, z), ton(HOLZ, 1.05 + .2 * (k % 2)), rund=.014, wellig=.005)
    for q in ((s / 2, 0), (-s / 2, 0)): kasten((.06, s + .04, .07), (q[0], 0, z - .04), HOLZ_D, rund=.02)
    for q in (-s / 2, s / 2): kasten((s + .04, .06, .07), (0, q, z - .04), HOLZ_D, rund=.02)
    for a in range(4):
        w = a * math.pi / 2 + math.pi / 4; stab((math.cos(w) * .2, math.sin(w) * .2, z - .42), (math.cos(w) * s * .62, math.sin(w) * s * .62, z - .05), .034, HOLZ_D)
    for x, y in ((s / 2, -s / 2), (s / 2, s / 2), (-s / 2, -s / 2), (s / 2, 0), (0, -s / 2), (s / 2, -s / 4), (s / 2, s / 4), (-s / 4, -s / 2)): pfosten(x, y, .24, .045, HOLZ_D, z0=z)
    for zz in (z + .12, z + .23):
        stab((s / 2, -s / 2, zz), (s / 2, s / 2, zz), .017, ton(HOLZ, 1.1)); stab((-s / 2, -s / 2, zz), (s * .08, -s / 2, zz), .017, ton(HOLZ, 1.1))
    # Leiter an der Seite -y, dort ist das Geländer offen
    lx = s * .3
    for d in (-.09, .09): stab((lx + d, -s / 2 - .3, 0), (lx + d, -s / 2 - .02, z + .1), .02, HOLZ_D)
    for k in range(7):
        f = (k + .7) / 7.6; stab((lx - .09, -s / 2 - .3 + f * .28, f * (z + .1)), (lx + .09, -s / 2 - .3 + f * .28, f * (z + .1)), .015, HOLZ)

def baumhaus1():
    grossbaum(); plattform()
    fass((.36, -.36, .68), .07, .16); kiste((.34, .3, .68), .14, dreh=.2); laterne((.5, -.5, .93), 0)

def baumhaus2():
    grossbaum(); plattform()
    sammle(huette, (.2, -.16, .68), 1.0)
    fass((-.36, -.4, .68), .07, .16); laterne((.46, -.16, 1.0), 0)
    for i, f in enumerate(((1, .3, .5), (1, .72, .08))): blume((.47, .1 + i * .08, .68), f, .8)

def baumhaus3():
    """zum Fest geschmückt: zweite kleine Hütte oben in der Krone, Lichterkette, Wimpel, Fahne auf dem Wipfel"""
    grossbaum(); plattform()
    sammle(huette, (.2, -.16, .68), 1.0)
    # zweite Plattform mit blauer Hütte in der Krone
    for k in range(5): kasten((.5, .09, .035), (.42, -.5 + (k - 2) * .1, 1.42), ton(HOLZ, 1.05 + .2 * (k % 2)), rund=.012, wellig=.004)
    stab((.2, -.3, 1.2), (.5, -.6, 1.4), .03, HOLZ_D); stab((.1, -.2, 1.25), (.3, -.34, 1.4), .03, HOLZ_D)
    sammle(lambda: huette((.16, .5, .86), 5), (.42, -.5, 1.44), .72)
    # Lichterkette: Seil in zwei Bögen, daran bunte Kugeln
    farben = ((1, .3, .3), (1, .8, .1), (.3, .7, 1), (.5, .9, .3), (1, .5, .8))
    for (a, b_) in (((-.5, -.55, 1.0), (.2, -.72, 1.12)), ((.2, -.72, 1.12), (.72, -.1, 1.02)), ((.72, -.1, 1.02), (.6, .5, 1.1))):
        pk = [tuple(a[j] + (b_[j] - a[j]) * f - (.12 * math.sin(f * math.pi) if j == 2 else 0) for j in range(3)) for f in (0, .25, .5, .75, 1)]
        bogen(pk, .008, (.3, .2, .1))
        for i, q in enumerate(pk[1:-1] + [pk[0]]): kugel(.04, (q[0], q[1], q[2] - .045), farben[(i + int(a[0] * 10)) % 5], teile=2, glanz=.8, rau=.2, huckel=0)
    for i in range(6): kasten((.012, .06, .08), (.53, -.4 + i * .16, .86), farben[i % 5], rund=.008, dreh=(0, 0, .1 * (i % 3 - 1)))      # Wimpel am Geländer
    walze(.014, .011, .36, (0, 0, 2.3), ton(STEIN, 1.2), ecken=8, rund=0, wellig=0); kugel(.028, (0, 0, 2.68), GELB, teile=2, glanz=.7, huckel=0)
    kasten((.014, .24, .14), (0, -.13, 2.56), GELB, rund=.012, dreh=(0, 0, .25), wellig=.008)
    fass((-.36, -.4, .68), .07, .16); laterne((.46, -.16, 1.0), 0)
    for i, f in enumerate(((1, .3, .5), (1, .72, .08))): blume((.47, .1 + i * .08, .68), f, .8)

def rampe():
    """Startrampe: runde Plattform mit rotem Ring und Warnstreifen, Gerüstturm mit Armen und Lampe, Tank mit Schlauch"""
    rng = random.Random(89); GRAU, DUNKEL = (.62, .64, .7), (.2, .22, .28)
    walze(.86, .9, .12, (0, 0, 0), ton(STEIN, .9), ecken=40, rund=.03, wellig=.006)
    walze(.8, .8, .03, (0, 0, .11), GRAU, ecken=40, rund=.008, wellig=.003)
    walze(.58, .58, .02, (0, 0, .127), (.86, .12, .1), ecken=36, rund=.005, wellig=0); walze(.44, .44, .02, (0, 0, .134), ton(GRAU, 1.12), ecken=32, rund=.005, wellig=0)
    walze(.16, .16, .02, (0, 0, .14), DUNKEL, ecken=20, rund=.005, wellig=0)
    for k in range(24):      # Warnstreifen am Rand, gelb und dunkel
        a = k * math.tau / 24
        kasten((.1, .115, .05), (math.cos(a) * .835, math.sin(a) * .835, .1), GELB if k % 2 else DUNKEL, rund=.014, dreh=(0, 0, a))
    for k in range(8): stab((math.cos(k * math.tau / 8 + .2) * .46, math.sin(k * math.tau / 8 + .2) * .46, .144), (math.cos(k * math.tau / 8 + .2) * .78, math.sin(k * math.tau / 8 + .2) * .78, .14), .006, ton(GRAU, .7))
    for k in range(4):       # Halteklammern für die Rakete
        a = k * math.pi / 2 + math.pi / 4
        kasten((.14, .08, .1), (math.cos(a) * .36, math.sin(a) * .36, .18), DUNKEL, rund=.02, dreh=(0, 0, a)); kugel(.03, (math.cos(a) * .36, math.sin(a) * .36, .24), GELB, teile=2, glanz=.6)
    # Gerüstturm hinten links, damit er die Rakete nicht verdeckt
    tx, ty = -.52, .5
    for dx, dy in ((-.09, -.09), (.09, -.09), (-.09, .09), (.09, .09)): pfosten(tx + dx, ty + dy, 1.9, .04, DUNKEL, z0=.12)
    for k in range(7):
        z = .3 + k * .26
        for (a, b_) in (((-.09, -.09), (.09, -.09)), ((.09, -.09), (.09, .09))):
            stab((tx + a[0], ty + a[1], z), (tx + b_[0], ty + b_[1], z), .014, DUNKEL)
            if k < 6: stab((tx + a[0], ty + a[1], z), (tx + b_[0], ty + b_[1], z + .26), .011, ton(DUNKEL, 1.5))
    for z, lang in ((.9, .4), (1.4, .36), (1.9, .3)):
        stab((tx, ty, z), (tx + lang * .7, ty - lang * .7, z), .03, GRAU); kasten((.07, .07, .09), (tx + lang * .7, ty - lang * .7, z), (.86, .12, .1), rund=.02)
    kasten((.28, .28, .05), (tx, ty, 2.04), GRAU, rund=.016); kugel(.06, (tx, ty, 2.12), (1, .3, .2), teile=3, glanz=.9, rau=.15, huckel=0); walze(.012, .01, .3, (tx, ty, 2.15), DUNKEL, ecken=8, rund=0, wellig=0)
    # Tank mit Schlauch und Treppe
    walze(.17, .17, .42, (.7, .62, .0), (.9, .92, .95), ecken=20, rund=.04, wellig=.004, glanz=.5); kugel((.17, .17, .08), (.7, .62, .42), (.9, .92, .95), teile=3, glanz=.5)
    reif(.172, .016, (.7, .62, .14), (.2, .5, .9)); reif(.172, .016, (.7, .62, .3), (.2, .5, .9)); kugel((.02, .06, .06), (.83, .5, .22), (1, .6, .1), teile=2, dreh=(0, 0, -.8))
    bogen([(.62, .5, .3), (.5, .4, .36), (.4, .34, .2), (.3, .28, .16)], .022, DUNKEL)
    for k in range(3): kasten((.24, .16, .04 + k * .04), (.96 - k * .0, -.2 - k * .0, .02 + k * .02), ton(STEIN, 1.1), rund=.014) if k == 0 else kasten((.2, .14, .04), (.94 - k * .07, -.2, .02 + k * .04), ton(STEIN, 1.1), rund=.014)
    kiste((.86, -.62, 0), .17, dreh=.3); fass((-.84, -.7, 0), .09, .2)
    drumherum(rng, ((.98, .2), (.5, -.94), (-.4, -.98), (1.0, -.5), (.1, -1.02), (-.98, -.3)))

def baustelle2():
    """große Baustelle für 2 x 2 Felder: hohes Gerüst in zwei Lagen, Bretterboden, Kran mit Seil, Stapel, Sandhaufen"""
    rng = random.Random(97); s = 1.3; H = (.72, .46, .2)
    for x in (-s / 2, 0, s / 2):
        for y in (-s / 2, 0, s / 2):
            if x == 0 and y == 0: continue
            pfosten(x, y, 1.0, .06, ton(H, .88 + .22 * rng.random()))
    for z in (.34, .68, .98):
        for q in (-s / 2, s / 2):
            kasten((s + .1, .05, .05), (0, q, z), ton(H, .9 + .15 * rng.random()), rund=.016, wellig=.005); kasten((.05, s + .1, .05), (q, 0, z + .012), ton(H, .9 + .15 * rng.random()), rund=.016, wellig=.005)
    for (a, b_) in (((s / 2, -s / 2, .05), (s / 2, 0, .66)), ((s / 2, 0, .05), (s / 2, s / 2, .66)), ((-s / 2, -s / 2, .66), (0, -s / 2, .05)), ((0, -s / 2, .66), (s / 2, -s / 2, .05)), ((s / 2, -s / 2, .7), (s / 2, 0, .97))):
        stab(a, b_, .017, ton(H, .78))
    for k in range(5): kasten((s * .96, .12, .03), (0, -.3 + k * .13, .385), ton(H, 1.1 + .1 * (k % 2)), rund=.012, wellig=.004)
    for k in range(3): kasten((.12, s * .5, .03), (.3 + k * .13, .3, .725), ton(H, 1.12 + .1 * (k % 2)), rund=.012, wellig=.004)
    # Kranarm mit Seil und Balken am Haken
    stab((-s / 2, s / 2, .98), (-s / 2 + .1, s / 2 - .1, 1.5), .03, ton(H, .8)); stab((-s / 2 + .1, s / 2 - .1, 1.5), (.1, -.1, 1.38), .026, ton(H, .8))
    stab((.1, -.1, 1.38), (.1, -.1, .92), .008, (.86, .76, .55)); kasten((.36, .07, .07), (.1, -.1, .88), ton(H, 1.15), rund=.02, dreh=(0, 0, .5))
    kugel((.3, .26, .16), (-.2, .2, .03), SAND, wellig=.03, groesse=.12, teile=3, huckel=.6); stab((-.1, .1, .1), (-.02, -.04, .5), .016, HOLZ)
    bretter((s / 2 + .26, .2, 0), 6, .5, .14, math.pi / 2 + .1); holzstapel((.1, -s / 2 - .26, 0), .46, .05, 0, 3)
    for x, y, f in ((s / 2 + .2, -.4, 1.1), (s / 2 + .34, -.3, .9), (s / 2 + .24, -.26, 1.25), (s / 2 + .2, -.34, 1.0)):
        kasten((.15, .12, .09), (x, y, .045 + (.09 if f == 1.0 else 0)), ton(STEIN, f), rund=.02, dreh=(0, 0, x * 5), wellig=.006)
    walze(.06, .07, .12, (-.4, -s / 2 - .2, 0), (.55, .58, .62), ecken=12, rund=.012, wellig=.003, glanz=.5, rau=.3)
    drumherum(rng, ((s / 2 + .2, .6), (-.5, -s / 2 - .3), (s / 2 + .4, -.66), (.56, -s / 2 - .2)), blumen=False)

def rakete():
    """Rakete nach Ercans Zeichnung: grauer Rumpf mit Nähten, rote Spitze, drei rote Düsenkegel an blauen Bügeln, blaue Ringe"""
    GRAU, BLAU_R, R_ = (.72, .74, .8), (.16, .42, .78), (.86, .06, .1)
    walze(.3, .28, 1.25, (0, 0, .35), GRAU, ecken=28, rund=.02, wellig=.004, glanz=.5, rau=.3)
    for k in range(8): stab((math.cos(k * math.tau / 8) * .302, math.sin(k * math.tau / 8) * .302, .4), (math.cos(k * math.tau / 8) * .282, math.sin(k * math.tau / 8) * .282, 1.58), .008, ton(GRAU, .7))
    for z, r in ((.62, .3), (1.5, .286)): reif(r, .03, (0, 0, z), BLAU_R, glanz=.5)
    walze(.33, .2, .32, (0, 0, 1.58), R_, ecken=28, rund=.03, wellig=.004, glanz=.6, rau=.3); reif(.25, .03, (0, 0, 1.86), BLAU_R, glanz=.5)
    walze(.22, .05, .5, (0, 0, 1.88), R_, ecken=24, rund=.03, wellig=.004, glanz=.6, rau=.3); kugel(.075, (0, 0, 2.38), ton(R_, 1.15), teile=3, glanz=.7)
    blick = Vector((1, -1, 0)).normalized()
    reif(.1, .028, blick * .3 + Vector((0, 0, 1.2)), BLAU_R, dreh=blick.to_track_quat('Z', 'Y').to_euler(), glanz=.5)
    o = kugel((.085, .085, .03), blick * .29 + Vector((0, 0, 1.2)), (.6, .86, 1), teile=3, glanz=1.0, rau=.1, huckel=0); o.rotation_euler = blick.to_track_quat('Z', 'Y').to_euler()
    walze(.2, .26, .2, (0, 0, .16), ton(GRAU, .55), ecken=20, rund=.02, wellig=.003)
    for k in range(3):       # Düsenkegel
        a = k * math.tau / 3 - math.pi / 4; x, y = math.cos(a) * .5, math.sin(a) * .5
        walze(.3, .11, .8, (x, y, 0), R_, ecken=24, rund=.03, wellig=.004, glanz=.6, rau=.3); kugel(.11, (x, y, .8), ton(R_, 1.1), teile=3, glanz=.6)
        reif(.26, .028, (x, y, .14), BLAU_R, glanz=.5)
        bogen([(x * .5, y * .5, 1.0), (x * 1.3, y * 1.3, .9), (x * 1.42, y * 1.42, .5), (x * 1.28, y * 1.28, .2)], .034, BLAU_R)

def wolke():
    """Wolke aus weißen Knetkugeln, flach zur Kamera"""
    t = [kugel((.3, r, r * .92), (0, y, z), (.98, .98, 1) if i % 2 else (.93, .95, 1), teile=4, wellig=.02, groesse=.2, rau=.75, huckel=.2)
         for i, (y, z, r) in enumerate(((0, .08, .5), (-.55, -.02, .38), (.55, .0, .4), (-.95, -.12, .26), (.98, -.12, .28), (-.25, .3, .36), (.3, .28, .34), (0, -.18, .42), (-.5, -.2, .3), (.55, -.2, .3)))]
    schau(t, (0, 0, 1.0))

def nebel(art=0):
    """Ein Bausch der Wolkendecke über der Insel: ein von Hand gerollter Klumpen weißer Knete, in der Ebene y/z zur Kamera gebaut.
    Drei Arten, damit die Decke nicht gestempelt aussieht: eine Kugel, eine mit zwei kleinen Kugeln daran, eine mit Kuppe"""
    weiss = ((.98, .98, 1), (.95, .96, 1), (.97, .97, .99))[art]
    form = (((0, 0, 0, .5),),
            ((0, .04, -.03, .45), (.14, -.34, .2, .25), (.16, .37, -.21, .21)),
            ((0, -.03, -.04, .46), (.1, .27, .25, .29), (.2, -.36, -.25, .17)))[art]
    t = [kugel((r * .95, r, r * .93), (x, y, z), weiss if i == 0 else ton(weiss, .985), teile=4, wellig=.03 + .01 * art, groesse=.3, rau=.75, huckel=.22)
         for i, (x, y, z, r) in enumerate(form)]
    schau(t, (0, 0, 1.0))

# Maßstab so, dass das Modell seine vier Felder gut füllt (ein Feld ist 1,25 Einheiten breit)
GROSS = dict(baumhaus1=("b_baumhaus1", baumhaus1, 1.7), baumhaus2=("b_baumhaus2", baumhaus2, 1.7), baumhaus3=("b_baumhaus3", baumhaus3, 1.7), rampe=("b_rampe", rampe, 1.35),
             baustelle2=("b_baustelle2", baustelle2, 1.7))

def grossbild(name, bauen, mass):
    """Bild für 2 x 2 Felder: 4 x (384 x 512) und rechts Platz für den Schatten, die Mitte der vier Felder liegt bei (768 | 1520). Zwei Durchgänge wie beim Feldbild"""
    from PIL import Image
    K.raeume(); bauen(); fremd = ("sonne", "kante", "kamera", "boden")
    for o in bpy.data.objects:
        if o.parent is None and o.name not in fremd: o.location = Vector(o.location) * mass; o.scale = Vector(o.scale) * mass
    K.kamera(1792, 2048, 768, 1520)
    sz = bpy.context.scene; boden = bpy.data.objects["boden"]; ziel = K.ZIEL + name + ".png"
    boden.hide_render = True; sz.render.filepath = os.path.abspath(ziel); bpy.ops.render.render(write_still=True); boden.hide_render = False
    for o in bpy.data.objects:
        if o.name not in fremd: o.visible_camera = False
    proben = sz.cycles.samples; sz.cycles.samples = min(proben, 48); K.male(ziel[:-4] + "_schatten.png"); sz.cycles.samples = proben
    schatten = Image.open(ziel[:-4] + "_schatten.png").convert("RGBA"); schatten.alpha_composite(Image.open(ziel).convert("RGBA")); schatten.save(ziel); os.remove(ziel[:-4] + "_schatten.png")

FELDER = dict(haus2=("b_haus2", haus2, 1.1), haus3=("b_haus3", haus3, 1.02), holz=("b_holz", holz, 1.12), lager=("b_lager", lager, 1.08), saege=("b_saege", saege, 1.08),
              sammler=("b_sammler", sammler, 1.1), saft=("b_saft", saft, 1.1), stein=("b_stein", steinhuette, 1.12), back=("b_back", back, 1.1), brunnen=("b_brunnen", brunnen, 1.2),
              bank=("b_bank", bank, 1.1), laterne=("b_laterne", laternenmast, 1.1), beet=("b_beet", beet, 1.12), baustelle=("b_baustelle", baustelle, 1.15),
              tanne=("n_tanne", tanne, 1.0), fels=("n_fels", fels, 1.1), busch=("n_busch", beerenbusch, 1.1), wiese=("n_wiese", wiese, 1.05), teich=("n_teich", teich, 1.15),
              geschenk=("n_geschenk", geschenk, 1.0))

if __name__ == "__main__":
    os.makedirs(K.ZIEL, exist_ok=True)
    K.neu()
    was = [a for a in sys.argv[1:] if not a.startswith("--")]
    if "alle" in was: was = list(FELDER) + ["weg"] + list(BILDCHEN)
    if "bildchen" in was: was += list(BILDCHEN)
    if "gross" in was: was += list(GROSS) + ["rakete", "wolke", "nebel1", "nebel2", "nebel3"]
    for w in was:
        if w in FELDER:
            name, bauen, mass = FELDER[w]; K.feldbild(name, bauen, mass=mass); print("fertig:", name, flush=True)
        if w in BILDCHEN: bildchen(*BILDCHEN[w]); print("fertig:", BILDCHEN[w][0], flush=True)
        if w in GROSS: grossbild(*GROSS[w]); print("fertig:", GROSS[w][0], flush=True)
        if w == "rakete": bildchen("rakete", rakete, 20, 786, 1040); print("fertig: rakete", flush=True)
        if w == "wolke": bildchen("wolke", wolke, 24, 1200, 600); print("fertig: wolke", flush=True)
        if w in ("nebel1", "nebel2", "nebel3"):      # Bausch der Wolkendecke: 384 x 384, im Spiel bis 164 breit gezeichnet
            bildchen(w, lambda: nebel(int(w[-1]) - 1), 10, 384, 384); print("fertig:", w, flush=True)
    if "weg" in was:      # Wegstück, füllt sein Feld: 4 x (152 x 88), die Mitte der Oberseite liegt in der Bildmitte, ohne Schatten
        K.raeume(); weg(); bpy.data.objects["boden"].hide_render = True
        K.kamera(608, 352, 304, 186, ppu=436); K.male(K.ZIEL + "weg.png"); bpy.data.objects["boden"].hide_render = False; print("fertig: weg", flush=True)
