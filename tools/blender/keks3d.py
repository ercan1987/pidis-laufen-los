"""Knetwelt, Planet 2 „Krümel“ (Keksplanet): Vorkommen, Gebäude, Waren und das Lebkuchenschloss in der Güte von Planet 1.
Aufruf aus dem Hauptordner:  python tools/blender/keks3d.py kuh muehle ...  |  natur  |  bauten  |  waren  |  gross   [--probe = klein und schnell]
Immer nur ein Modell je Aufruf rendern lassen, wenn noch etwas anderes läuft (Speicher), siehe konzept/MESSLATTE.md.
Die Bilder landen in assets/roh_p2_k4/. Danach:  python tools/halb.py assets/roh_p2_k4 assets/roh_p2_k2
  python tools/atlas.py assets/roh_p2_k4 assets/bilder/atlas_p2_k4 16 4096  und  python tools/atlas.py assets/roh_p2_k2 assets/bilder/atlas_p2_k2 8 2048
Bausteine und Kamera kommen aus knete3d.py und dorf3d.py. Blick der Kamera: +x zeigt im Bild nach rechts vorn, -y nach links vorn."""
import bpy, math, sys, os, random
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from mathutils import Vector
import knete3d as K
import dorf3d as D
from knete3d import kasten, kugel, walze, profil, reif, stab, blume, gras, stein, bogen, halbkugel, gruppe, STEIN, HOLZ, ROT, BLAU, GELB, WEISS, GRUEN_H
from dorf3d import ton, wand, dach, tuer, fenster, schornstein, drumherum, pfosten, zaun, sack, fass, schau, bildchen

LEBK, GUSS, WAFFEL, STROH = (.58, .32, .13), (1, .98, .95), (.93, .68, .33), (.93, .76, .34)
ROSA, MINT, SCHOKO, ZUCKER, GOLD, KIRSCH = (.98, .46, .64), (.45, .84, .7), (.3, .16, .08), (.95, .97, 1), (1, .76, .12), (.88, .08, .12)
BUNT = (KIRSCH, (1, .8, .15), MINT, ROSA, (.45, .6, 1), (1, .55, .15))

# ---------- Bauteile ----------
def bonbon(ort, farbe, r=.035): return kugel((r, r, r * .82), ort, farbe, teile=2, glanz=.7, rau=.25, huckel=0)

def gusskante(t, b, h, g, n=7, ueber=.075, lang_ueber=.22):
    """Zuckerguss, der vom Dach tropft: an der Traufe (-y) und am Giebel (+x)"""
    for k in range(n):
        x = (k - (n - 1) / 2) * (t + lang_ueber) / n
        kugel((.05, .035, .034 + .022 * (k % 2)), (x, -b / 2 - ueber - .01, h - .05 - .012 * (k % 2)), GUSS, teile=2, huckel=.15)
    for s_ in (-1, 1):
        for k in range(5):
            a = (k + .6) / 5
            kugel((.034, .05, .034 + .02 * (k % 2)), (t / 2 + lang_ueber / 2 + .02, s_ * a * (b / 2 + ueber), h + g - a * (g + .07) - .02), GUSS, teile=2, huckel=.15)

def bonbonsockel(t, b, rng):
    """Sockel aus dunklem Lebkuchen, davor bunte Gummidrops statt Feldsteinen"""
    kasten((t + .05, b + .05, .1), (0, 0, .05), ton(LEBK, .7), rund=.03)
    n, m = max(4, round(b / .1)), max(4, round(t / .1))
    for i in range(n): bonbon((t / 2 + .04, -b / 2 + .05 + i * (b - .1) / (n - 1), .03), BUNT[i % 6], .036 + .008 * rng.random())
    for i in range(m): bonbon((-t / 2 + .05 + i * (t - .1) / (m - 1), -b / 2 - .04, .03), BUNT[(i + 3) % 6], .036 + .008 * rng.random())

def zuckerstange(ort, hoch=.5, r=.028, richtung=0.0, haken=.085):
    """rot-weiß gestreifte Stange mit Haken, aus kurzen Stücken"""
    o = Vector(ort); d = Vector((math.cos(richtung), math.sin(richtung), 0)); p = [o + Vector((0, 0, k * (hoch - haken) / 6)) for k in range(7)]
    m = o + Vector((0, 0, hoch - haken)) + d * haken
    for k in range(1, 8): a = math.pi * (1 - k / 7 * 1.05); p.append(m + Vector((0, 0, math.sin(a) * haken)) + d * math.cos(a) * haken)
    for k in range(len(p) - 1): stab(p[k], p[k + 1] + (p[k + 1] - p[k]) * .15, r, KIRSCH if k % 2 else GUSS, glanz=.5, rau=.3)

def herz(o, r, farbe, dick=.03, rand=None):
    """Herz in der Ebene y/z, zeigt nach +x (für Schilder am Giebel und als Ware)"""
    o = Vector(o); t = []
    for s_ in (-1, 1): t.append(kugel((dick, r * .56, r * .56), o + Vector((0, s_ * r * .46, r * .28)), farbe, teile=3))
    t.append(kasten((dick * 1.7, r * .98, r * .98), o + Vector((0, 0, -r * .12)), farbe, rund=.02, dreh=(math.pi / 4, 0, 0)))
    if rand:
        for k in range(14):
            a = k / 14 * math.tau; rr = r * (.86 + .1 * math.cos(a * 2))
            t.append(kugel(r * .075, o + Vector((dick * .9, math.sin(a) * rr * .9, math.cos(a) * rr * .78 + r * .02)), rand, teile=2))
    return t

def uhrblatt(ort, quer, r=.15, stunde=3.0):
    """Zifferblatt: quer 0 an der Seite +x, 1 an der Seite -y. Zeiger zeigen eine volle Stunde"""
    o = Vector(ort); n = Vector((1, 0, 0)) if quer == 0 else Vector((0, -1, 0)); u = Vector((0, 1, 0)) if quer == 0 else Vector((1, 0, 0))
    dreh = (0, math.pi / 2, 0) if quer == 0 else (math.pi / 2, 0, 0)
    walze(r, r, .04, o, GUSS, dreh=dreh, ecken=24, rund=.01, wellig=.002); reif(r, .022, o + n * .02, GOLD, dreh=dreh, glanz=.6)
    for k in range(12):
        a = k / 12 * math.tau
        kugel(.012 if k % 3 else .02, o + n * .042 + u * math.sin(a) * r * .78 + Vector((0, 0, math.cos(a) * r * .78)), SCHOKO, teile=2)
    for lang, a, d in ((r * .46, stunde / 12 * math.tau, .016), (r * .7, 0.0, .012)):
        e = o + n * .05 + u * math.sin(a) * lang + Vector((0, 0, math.cos(a) * lang)); stab(o + n * .05, e, d, SCHOKO)
    kugel(.022, o + n * .055, KIRSCH, teile=2, glanz=.6)

def waffel(ort, r, dreh, dick=.045):
    """runde Waffel mit Gitter, als Gruppe gedreht"""
    t = [walze(r, r, dick, (0, 0, -dick / 2), WAFFEL, ecken=18, rund=.012, wellig=.004)]
    for k in (-1, 0, 1):
        l = 2 * math.sqrt(max(.01, r * r - (k * r * .5) ** 2)) * .92
        t.append(kasten((l, .014, .012), (0, k * r * .5, dick / 2), ton(WAFFEL, .68), rund=.005, wellig=0))
        t.append(kasten((.014, l, .012), (k * r * .5, 0, dick / 2), ton(WAFFEL, .68), rund=.005, wellig=0))
    g = gruppe("waffel", t, ort); g.rotation_euler = dreh; return g

def keks(ort, r=.06, dreh=(0, 0, 0)):
    t = [walze(r, r * .94, r * .34, (0, 0, 0), (.86, .6, .3), ecken=14, rund=.012, wellig=.004)]
    for k in range(5):
        a = k * 2.4 + .4
        t.append(kugel(r * .15, (math.cos(a) * r * .55, math.sin(a) * r * .55, r * .34), SCHOKO, teile=2))
    g = gruppe("keks", t, ort); g.rotation_euler = dreh; return g

def lebkuchenhaus_teile(t, b, h, g, rng, dachfarbe=SCHOKO, tuerfarbe=ROSA, fensterladen=MINT, kamin=True):
    bonbonsockel(t, b, rng); wand(t, b, h, g, LEBK, balken=GUSS)
    dach(t, b, h, g, dachfarbe, rng, ortgang=GUSS); gusskante(t, b, h, g)
    for i in range(9):      # Smarties auf dem Dach, auf der sichtbaren Seite -y
        a = rng.uniform(.2, .85); x = rng.uniform(-t / 2, t / 2)
        bonbon((x, -a * (b / 2 + .075), h + g + .09 - a * (g + .07)), BUNT[i % 6], .034)
    tuer(t, .0 if t < .64 else .14, tuerfarbe, hoch=.3, breit=.2, balken=GUSS)
    if kamin: schornstein(-.18, .12, h + g + .12, rng)

# ---------- Vorkommen ----------
def waffelbaum():
    """Waffelbaum: Stamm aus einem Waffelröllchen, die Krone aus runden Waffeln mit Gitter"""
    rng = random.Random(81)
    walze(.08, .062, .46, (0, 0, 0), (.8, .54, .25), ecken=12, rund=.01, wellig=.006)
    for k in range(5): reif(.079 - k * .0035, .011, (0, 0, .06 + k * .085), (.6, .36, .15))
    kugel((.22, .22, .2), (0, 0, .78), ton(WAFFEL, .72), teile=3, wellig=.02, groesse=.12)
    for i in range(11):      # Waffeln wie Blätter: jede zeigt mit ihrer Fläche nach außen
        hh = (i + .5) / 11; a = i * 2.4; zz = 1 - 1.7 * hh; rr = math.sqrt(max(0.0, 1 - zz * zz))
        d = Vector((math.cos(a) * rr, math.sin(a) * rr, zz * .9 + .12)).normalized()
        e = Vector((0, 0, 1)).rotation_difference(d).to_euler(); e.rotate_axis('Z', rng.uniform(0, 1.5))
        waffel(Vector((0, 0, .8)) + d * (.24 + .03 * rng.random()), .2 + .03 * rng.random(), e, .055)
    waffel((.3, -.26, .03), .1, (.1, 0, .5), .035); waffel((.38, -.14, .05), .08, (.5, .2, 1.2), .03)
    drumherum(rng, ((.2, -.22), (.26, .12), (-.04, -.3), (.1, .32)), blumen=False)

def kornfeld():
    """Kornfeld: ein Stück Acker voller goldener Ähren"""
    rng = random.Random(83)
    kugel((.47, .47, .05), (0, 0, 0), (.48, .3, .13), wellig=.02, groesse=.1, teile=3, huckel=.5)
    for i in range(52):
        a, r = rng.uniform(0, math.tau), .41 * math.sqrt((i + .5) / 52); x, y = math.cos(a) * r, math.sin(a) * r
        hh = .32 + .16 * rng.random(); nx, ny = rng.uniform(-.045, .045), rng.uniform(-.045, .045)
        stab((x, y, .02), (x + nx, y + ny, hh), .008, (.78, .64, .2))
        kugel((.024, .024, .065), (x + nx * 1.2, y + ny * 1.2, hh + .05), ton((1, .78, .2), .85 + .3 * rng.random()), dreh=(ny * 5, -nx * 5, 0), teile=2, wellig=.006, groesse=.02, huckel=.5)
        if i % 3 == 0: kugel((.034, .01, .004), (x + .02, y, hh * .5), (.7, .62, .2), dreh=(0, -.7, a), teile=2)
    stein((.4, -.24, -.01), .045, 1.1); stein((-.34, -.3, -.01), .035, .9)
    drumherum(rng, ((.42, .1), (.1, -.44), (-.4, -.1)), blumen=True)

def zuckerfels():
    """Zuckerfels: ein Haufen großer weißer Zuckerwürfel"""
    rng = random.Random(85)
    for (x, y, z, s, f) in ((0, .02, 0, .36, 1.0), (.24, -.18, 0, .24, .97), (-.22, .12, 0, .26, .95), (.04, .16, .3, .22, 1.0), (-.04, -.1, .36, .2, .98), (.26, .14, 0, .18, .96), (.1, -.02, .56, .13, 1.0)):
        kasten((s, s, s), (x, y, z + s / 2), ton(ZUCKER, f), rund=.04, dreh=(rng.uniform(-.14, .14), rng.uniform(-.14, .14), rng.uniform(0, 1.5)), wellig=.008, glanz=.45, rau=.45)
    for i in range(10):
        a = -math.pi / 4 + rng.uniform(-1.6, 1.6); r = rng.uniform(.4, .5); s = rng.uniform(.04, .075)
        kasten((s, s, s), (math.cos(a) * r, math.sin(a) * r, s / 2), ZUCKER, rund=.012, dreh=(0, 0, rng.uniform(0, 1.5)), wellig=.003, glanz=.45)
    for i in range(14):
        a = rng.uniform(0, math.tau); r = rng.uniform(.05, .3); kugel(.012, (math.cos(a) * r, math.sin(a) * r - .12, rng.uniform(.2, .62)), (1, 1, 1), teile=2, glanz=.9, rau=.1, huckel=0)
    drumherum(rng, ((.44, .0), (.14, -.46), (-.3, -.36)), blumen=False)

def kuh():
    """Milchkuh: weiß mit braunen Flecken, rosa Maul, Hörner, Glocke, daneben eine Milchkanne"""
    rng = random.Random(87); W, F, RS = (.98, .97, .94), (.3, .17, .1), (1, .7, .7)
    kugel((.44, .44, .04), (0, 0, 0), (.3, .6, .15), wellig=.02, groesse=.1, teile=3, huckel=.5)
    kugel((.3, .2, .19), (-.04, .04, .38), W, teile=4, wellig=.012, groesse=.12)
    for x, y in ((.14, -.07), (.14, .15), (-.22, -.07), (-.22, .15)):
        walze(.05, .042, .22, (x, y, .03), W, ecken=10, rund=.012, wellig=.004); walze(.05, .05, .045, (x, y, .02), F, ecken=10, rund=.012, wellig=0)
    kugel((.075, .075, .05), (-.1, .04, .21), RS, teile=3)
    kugel((.14, .125, .135), (.27, -.03, .54), W, teile=3, wellig=.008, groesse=.08)
    kugel((.09, .105, .075), (.36, -.07, .485), RS, teile=3, wellig=.004, groesse=.05)
    for dy in (-.045, .035): kugel((.014, .016, .02), (.435, -.085 + dy, .5), (.5, .25, .25), teile=2)
    for y, z in ((-.135, .59), (.035, .61)):
        kugel(.03, (.365, y, z), (1, 1, 1), teile=2, glanz=.6, huckel=0); kugel(.017, (.39, y - .008, z), (.05, .04, .04), teile=2, glanz=.8, huckel=0)
    for y, w in ((-.16, -.5), (.1, .5)):
        kugel((.035, .07, .04), (.24, y, .62), W, dreh=(w, 0, 0), teile=2); kugel((.02, .045, .024), (.255, y * 1.02, .62), RS, dreh=(w, 0, 0), teile=2)
    for y in (-.085, .03): kugel((.022, .022, .06), (.25, y, .69), (.98, .93, .78), dreh=(0, .2, 0), teile=2, glanz=.3)
    for x, y, z, rx, ry in ((-.06, -.14, .44, .11, .05), (-.26, -.1, .36, .08, .05), (.0, .02, .56, .1, .09), (-.2, .1, .52, .08, .08), (.24, -.1, .64, .05, .06)):
        kugel((rx, ry, .05), (x, y, z), F, teile=3)
    stab((-.33, .04, .46), (-.4, .06, .22), .014, W); kugel((.03, .03, .045), (-.4, .06, .2), F, teile=2)
    reif(.11, .016, (.19, -.02, .44), KIRSCH, dreh=(0, 1.3, 0)); kugel((.04, .04, .045), (.25, -.05, .36), GOLD, teile=2, glanz=.8, rau=.2)
    walze(.07, .07, .16, (.3, -.34, 0), (.8, .84, .88), ecken=14, rund=.012, wellig=.003, glanz=.7, rau=.25); walze(.045, .05, .06, (.3, -.34, .16), (.72, .76, .8), ecken=12, rund=.01, wellig=0, glanz=.7, rau=.25)
    walze(.038, .038, .012, (.3, -.34, .215), (1, 1, 1), ecken=12, rund=.004, wellig=0)
    drumherum(rng, ((.42, .12), (.06, -.42), (-.36, -.26), (-.3, .3)))

def nest():
    """Hühnernest: Strohnest (die Eier malt das Spiel), daneben eine weiße Henne"""
    rng = random.Random(89)
    kugel((.44, .44, .04), (0, 0, 0), (.3, .6, .15), wellig=.02, groesse=.1, teile=3, huckel=.5)
    kugel((.2, .2, .05), (-.08, .06, .05), ton(STROH, .7), teile=2)
    for k in range(3): reif(.21 - k * .02, .05 - k * .006, (-.08, .06, .06 + k * .045), ton(STROH, .88 + .1 * k))
    for i in range(30):
        a = rng.uniform(0, math.tau); r = rng.uniform(.17, .25); x, y = -.08 + math.cos(a) * r, .06 + math.sin(a) * r
        stab((x, y, .04 + rng.random() * .1), (x + math.cos(a + 1.2) * .1, y + math.sin(a + 1.2) * .1, .08 + rng.random() * .12), .007, ton(STROH, .8 + .35 * rng.random()))
    kugel((.15, .15, .04), (-.08, .06, .13), ton(STROH, .62), teile=2)      # Mulde: Die Eier legt das Spiel hinein, so viele wie gerade da sind
    o = Vector((.24, -.2, 0)); HW = (.99, .98, .96)
    kugel((.14, .115, .12), o + Vector((0, 0, .17)), HW, teile=3, wellig=.008, groesse=.08)
    kugel(.07, o + Vector((.1, -.03, .31)), HW, teile=3)
    for k, dz in enumerate((.0, .02, .0)): kugel((.022, .018, .03), o + Vector((.075 + k * .03, -.03, .385 + dz)), KIRSCH, teile=2)
    walze(.024, 0, .055, o + Vector((.16, -.045, .3)), (1, .6, .1), dreh=(0, math.pi / 2, -.35), ecken=8, rund=0, wellig=0)
    kugel((.016, .016, .03), o + Vector((.15, -.05, .255)), KIRSCH, teile=2)
    for y in (-.085, .02): kugel(.013, o + Vector((.14, y, .33)), (.05, .04, .04), teile=2, glanz=.8, huckel=0)
    kugel((.09, .03, .07), o + Vector((-.01, -.11, .18)), ton(HW, .93), dreh=(0, -.3, .1), teile=2)
    for k in range(3): kugel((.03, .05, .09), o + Vector((-.13, (k - 1) * .045, .26 + (1 - abs(k - 1)) * .03)), HW, dreh=(0, -.6, (k - 1) * .4), teile=2)
    for y in (-.05, .03):
        stab(o + Vector((.03, y, .0)), o + Vector((.03, y, .08)), .01, (1, .6, .1)); kugel((.03, .02, .008), o + Vector((.05, y, .01)), (1, .6, .1), teile=2)
    drumherum(rng, ((.42, .12), (.0, -.42), (-.38, -.2), (.2, .36)))

def biene(o):
    o = Vector(o); kugel((.04, .03, .03), o, (1, .8, .1), teile=2)
    for dx in (-.012, .014): kugel((.008, .031, .031), o + Vector((dx, 0, 0)), (.12, .08, .04), teile=2)
    kugel(.02, o + Vector((.04, 0, .004)), (.12, .08, .04), teile=2)
    for s_ in (-1, 1): kugel((.022, .014, .004), o + Vector((-.004, s_ * .02, .032)), (1, 1, 1), dreh=(s_ * .5, 0, s_ * .4), teile=2, glanz=.8)

def bienenkorb():
    """Bienenkorb aus Strohringen auf einem Holzbock, Bienen und Blumen"""
    rng = random.Random(91)
    kugel((.44, .44, .04), (0, 0, 0), (.3, .6, .15), wellig=.02, groesse=.1, teile=3, huckel=.5)
    kasten((.44, .44, .045), (0, 0, .16), HOLZ, rund=.014, wellig=.005)
    for x, y in ((.16, -.16), (.16, .16), (-.16, -.16), (-.16, .16)): pfosten(x, y, .15, .06, ton(HOLZ, .8))
    for k, r in enumerate((.19, .205, .2, .185, .16, .125, .08)): kugel((r, r, .048), (0, 0, .225 + k * .064), ton(STROH, .9 + .12 * (k % 2)), teile=3, wellig=.005, groesse=.06)
    kugel(.034, (0, 0, .225 + 7 * .064 - .01), ton(STROH, .75), teile=2)
    kugel((.04, .04, .034), (.142, -.142, .26), (.14, .08, .03), teile=2); kasten((.1, .1, .014), (.2, -.2, .2), ton(HOLZ, 1.1), rund=.005, dreh=(0, 0, math.pi / 4))
    for p in ((.34, -.22, .46), (.2, -.4, .34), (.4, .06, .6), (-.06, -.34, .66), (.28, -.3, .2)): biene(p)
    farben = ((1, .3, .5), (1, .72, .08), (1, 1, 1), (.6, .4, .95))
    for i, (x, y) in enumerate(((.4, -.1), (.36, .2), (.1, -.42), (-.3, -.34), (-.38, -.06), (.26, .36))):
        gras((x, y, .02), 4, 1.1); blume((x + .03, y + .02, .02), farben[i % 4], 1.1 + .3 * rng.random())

# ---------- Gebäude ----------
def k_haus1():
    """Lebkuchenhaus, Stufe 1: Lebkuchenwände mit Zuckergussbalken, Schokodach mit Smarties, Gummidrops am Sockel"""
    b, t, h, g = .6, .62, .4, .34; rng = random.Random(101)
    lebkuchenhaus_teile(t, b, h, g, rng, kamin=False)
    fenster((0, -b / 2 - .014, .28), 1, False, laden=MINT, balken=GUSS)
    herz((t / 2 + .03, 0, h + g * .4), .07, KIRSCH, .02)
    zuckerstange((t / 2 + .16, -.2, 0), .32, .022, math.pi / 2)
    drumherum(rng, ((t / 2 + .3, -.36), (t / 2 + .3, .3), (.0, -b / 2 - .26), (-t / 2 - .02, -b / 2 - .1)))

def k_haus2():
    """Stufe 2: größer, Schornstein, zwei Zuckerstangen an der Tür, Lutscher im Garten, rosa Dach"""
    b, t, h, g = .66, .7, .5, .4; rng = random.Random(103)
    lebkuchenhaus_teile(t, b, h, g, rng, dachfarbe=ROSA, tuerfarbe=MINT, fensterladen=ROSA)
    for x in (-.17, .17): fenster((x, -b / 2 - .014, .32), 1, x > 0, laden=ROSA, balken=GUSS, gr=.9)
    fenster((t / 2 + .014, -.17, .34), 0, False, laden=None, balken=GUSS, gr=.8)
    herz((t / 2 + .03, 0, h + g * .42), .075, KIRSCH, .02, GUSS)
    for y in (.0, .28): zuckerstange((t / 2 + .15, y, 0), .36, .024, math.pi / 2)
    lutscher((t / 2 + .28, -.34, 0), .26, ROSA); lutscher((-.36, -b / 2 - .2, 0), .22, MINT)
    drumherum(rng, ((t / 2 + .32, .36), (.1, -b / 2 - .28), (-t / 2 - .02, -b / 2 - .1)))

def k_haus3():
    """Stufe 3: zwei Stockwerke, Balkon mit Zuckergussgeländer, Laterne, Zuckerwatte-Rauch, mintgrünes Dach"""
    b, t, h, g = .7, .74, .66, .42; rng = random.Random(105)
    lebkuchenhaus_teile(t, b, h, g, rng, dachfarbe=MINT, tuerfarbe=KIRSCH, fensterladen=ROSA)
    kasten((t + .03, .05, .05), (0, -b / 2 - .014, .37), GUSS, rund=.018); kasten((.05, b + .03, .05), (t / 2 + .014, 0, .37), GUSS, rund=.018)
    for x in (-.2, .18): fenster((x, -b / 2 - .014, .22), 1, x > 0, laden=ROSA, balken=GUSS, gr=.8)
    for x in (-.2, .18): fenster((x, -b / 2 - .014, .52), 1, False, laden=ROSA, balken=GUSS, gr=.8)
    fenster((t / 2 + .014, -.19, .22), 0, False, laden=None, balken=GUSS, gr=.75)
    kasten((.14, .34, .03), (t / 2 + .08, .1, .42), ton(LEBK, .8), rund=.01)      # Balkon
    for k in range(5): pfosten(t / 2 + .14, -.05 + k * .075, .12, .022, GUSS, z0=.43)
    kasten((.03, .36, .025), (t / 2 + .14, .1, .56), GUSS, rund=.01)
    kasten((.03, .16, .2), (t / 2 + .014, .1, .53), ROSA, rund=.03)
    herz((t / 2 + .03, 0, h + g * .45), .075, KIRSCH, .02, GUSS)
    for y in (-.02, .3): zuckerstange((t / 2 + .15, y, 0), .34, .024, math.pi / 2)
    D.laterne((t / 2 + .02, -.33, .3), 0)
    lutscher((t / 2 + .3, -.36, 0), .3, (1, .8, .15)); lutscher((-.4, -b / 2 - .2, 0), .24, ROSA); lutscher((-.22, -b / 2 - .26, 0), .18, (.45, .6, 1))
    drumherum(rng, ((t / 2 + .34, .38), (.14, -b / 2 - .3)))

def lutscher(ort, hoch, farbe):
    o = Vector(ort); stab(o, o + Vector((0, 0, hoch)), .012, GUSS)
    t = [walze(.085, .085, .04, (0, 0, -.02), farbe, ecken=16, rund=.012, wellig=.003, glanz=.6, rau=.3)]
    t.append(reif(.05, .012, (0, 0, .022), GUSS)); t.append(kugel(.018, (0, 0, .024), GUSS, teile=2))
    g = gruppe("lutscher", t, o + Vector((0, 0, hoch + .06))); g.rotation_euler = D.ZUR_KAMERA.to_euler(); g.rotation_euler.rotate_axis('Y', math.pi / 2)

def k_waffel():
    """Waffelhütte: Wände aus liegenden Waffelröllchen, Schokodach, Waffelstapel und Korb"""
    b, t, h, g = .6, .62, .36, .3; rng = random.Random(107)
    D.blockwand(t, b, h, g, rng, (.82, .56, .26))
    dach(t, b, h, g, SCHOKO, rng, art="schindel", reihen=5, je=7, ortgang=GUSS); gusskante(t, b, h, g)
    tuer(t, .0, WAFFEL, hoch=.26, breit=.2, balken=SCHOKO)
    fenster((-.02, -b / 2 - .06, .22), 1, False, laden=None, balken=SCHOKO, gr=.75)
    D.schild((t / 2 + .05, 0, h + g * .4), 0, lambda o: waffel(o, .05, (0, math.pi / 2, 0), .02), .08)
    for k in range(4): waffel((t / 2 + .26, -.3, .03 + k * .05), .11, (rng.uniform(-.05, .05), rng.uniform(-.05, .05), k * .7))
    waffel((.3, -b / 2 - .2, .1), .1, (1.2, 0, .6)); waffel((.18, -b / 2 - .24, .09), .09, (1.25, 0, .2))
    D.korb((-.26, -b / 2 - .2, 0), .09); stab((t / 2 + .1, .26, 0), (t / 2 + .05, .3, .42), .014, HOLZ); kasten((.03, .1, .12), (t / 2 + .05, .3, .44), (.7, .72, .76), rund=.01, glanz=.6)
    drumherum(rng, ((t / 2 + .3, .34), (.0, -b / 2 - .32), (-t / 2 - .04, -b / 2 - .12)))

def garbe(ort, gr=1.0):
    """zusammengebundenes Bündel Ähren"""
    o = Vector(ort)
    for k in range(9):
        a = k * .7; r = .035 * gr * (0 if k == 0 else 1)
        p = o + Vector((math.cos(a) * r, math.sin(a) * r, 0)); q = o + Vector((math.cos(a) * r * 2.6, math.sin(a) * r * 2.6, .3 * gr))
        stab(p, q, .012 * gr, (.82, .68, .22)); kugel((.022 * gr, .022 * gr, .055 * gr), q + Vector((0, 0, .04 * gr)), (1, .78, .2), teile=2, huckel=.4)
    reif(.05 * gr, .012 * gr, o + Vector((0, 0, .15 * gr)), KIRSCH)

def k_ernte():
    """Erntehütte: offene Scheune mit Strohdach, Garben, Säcke, Heugabel"""
    b, t, h, g = .62, .64, .36, .3; rng = random.Random(109)
    D.offene_halle(t, b, h, rng)
    dach(t, b, h, g, STROH, rng, art="laub", reihen=5, je=6, ortgang=None)
    profil([(-b / 2, h), (b / 2, h), (0, h + g)], .03, (-t / 2 + .02, 0, 0), ton(HOLZ, .9), rund=.01)
    for x, y, s in ((.1, .08, 1.0), (-.08, -.06, .9), (.18, -.16, .85)): garbe((x, y, .02), s)
    sack((t / 2 + .2, .24, 0), 1.1, (.86, .72, .46)); sack((t / 2 + .28, .1, 0), .9, (.8, .66, .42)); garbe((t / 2 + .22, -.26, 0), 1.0)
    D.schild((t / 2 + .04, 0, h + g * .45), 0, lambda o: kugel((.02, .03, .06), o, (1, .78, .2), teile=2), .08)
    stab((-.3, -b / 2 - .2, 0), (-.27, -b / 2 - .1, .3), .013, HOLZ)
    for dx in (-.03, 0, .03): stab((-.27 + dx, -b / 2 - .1, .3), (-.27 + dx * 1.4, -b / 2 - .08, .4), .008, (.6, .62, .66))
    drumherum(rng, ((t / 2 + .34, -.06), (.06, -b / 2 - .3), (-t / 2 - .04, -b / 2 - .14)))

def k_zuckerh():
    """Zuckerhütte: weiß verputzt, rosa Dach, Zuckerwürfel in Kisten und Stapeln, Spitzhacke"""
    b, t, h, g = .6, .62, .38, .32; rng = random.Random(111)
    bonbonsockel(t, b, rng); wand(t, b, h, g, (.97, .96, .98), balken=(.62, .7, .9))
    dach(t, b, h, g, (.6, .72, .98), rng, ortgang=GUSS); gusskante(t, b, h, g)
    tuer(t, .0, (.62, .7, .9), hoch=.28, breit=.2, balken=GUSS)
    fenster((0, -b / 2 - .014, .26), 1, False, laden=(.62, .7, .9), balken=GUSS)
    D.schild((t / 2 + .03, 0, h + g * .4), 0, lambda o: kasten((.04, .05, .05), o, ZUCKER, rund=.01, glanz=.5), .08)
    D.kiste((t / 2 + .24, -.28, 0), .18)
    for i, (x, y, z) in enumerate(((t / 2 + .21, -.31, .2), (t / 2 + .28, -.25, .2), (t / 2 + .24, -.28, .27), (t / 2 + .24, .26, .0), (t / 2 + .32, .2, .0), (t / 2 + .28, .24, .075), (-.3, -b / 2 - .18, 0), (-.2, -b / 2 - .22, 0))):
        kasten((.075, .075, .075), (x, y, z + .04), ZUCKER, rund=.014, dreh=(0, 0, i * .5), wellig=.003, glanz=.45)
    stab((.26, -b / 2 - .06, 0), (.2, -b / 2 - .02, .4), .013, HOLZ); bogen([(.11, -b / 2 - .02, .36), (.2, -b / 2 - .02, .42), (.29, -b / 2 - .02, .36)], .014, (.6, .62, .66))
    drumherum(rng, ((t / 2 + .34, .0), (.02, -b / 2 - .3)), blumen=False)

def k_muehle():
    """Windmühle: runder heller Turm, rote Haube, vier Flügel mit Segeln zur Seite +x, Mehlsäcke"""
    rng = random.Random(113); t = .56
    for k in range(9):
        a = -math.pi / 4 + (k - 4) * .42; stein((math.cos(a) * .33, math.sin(a) * .33, 0), .05 + .015 * rng.random(), .8 + .4 * rng.random())
    walze(.31, .22, .66, (0, 0, .04), (1, .93, .8), ecken=20, rund=.02, wellig=.008)
    for z, r in ((.3, .283), (.52, .25)): reif(r, .016, (0, 0, z), ton(LEBK, 1.1))
    walze(.27, .02, .32, (0, 0, .7), KIRSCH, ecken=20, rund=.02, wellig=.008); reif(.27, .03, (0, 0, .71), GUSS); kugel(.035, (0, 0, 1.03), GOLD, teile=2, glanz=.8)
    tuer(t, .0, (.5, .3, .14), hoch=.26, breit=.18, balken=ton(LEBK, .8))
    kugel((.03, .06, .06), (.2, -.19, .42), (.2, .3, .5), teile=2, glanz=.8); reif(.06, .014, (.205, -.195, .42), GUSS, dreh=(math.pi / 2, 0, math.pi / 4))
    nabe = Vector((.3, 0, .66)); stab((.16, 0, .66), nabe + Vector((.05, 0, 0)), .03, ton(HOLZ, .8)); kugel(.05, nabe + Vector((.05, 0, 0)), GOLD, teile=2, glanz=.7)
    for k in range(4):
        a = k * math.pi / 2 + .5; d = Vector((0, -math.sin(a), math.cos(a))); p = Vector((0, math.cos(a), math.sin(a))); lang = .5
        kasten((.03, .03, lang), nabe + Vector((.02, 0, 0)) + d * lang / 2, ton(HOLZ, .85), rund=.01, dreh=(a, 0, 0), wellig=.003)
        kasten((.014, .15, lang * .7), nabe + Vector((.03, 0, 0)) + d * lang * .6 + p * .085, (1, .97, .9), rund=.01, dreh=(a, 0, 0), wellig=.006)
        for j in range(3): kasten((.02, .15, .014), nabe + Vector((.035, 0, 0)) + d * lang * (.34 + j * .26) + p * .085, ton(HOLZ, .85), rund=.004, dreh=(a, 0, 0), wellig=0)
    sack((.3, -.36, 0), 1.1, (.96, .93, .86)); sack((.42, -.24, 0), .9, (.92, .88, .8)); sack((.36, .3, 0), 1.0, (.96, .93, .86))
    drumherum(rng, ((.46, .1), (.06, -.46), (-.34, -.3)))

def k_regal():
    """Hunderterregal: hohes offenes Regal mit Dach, zehn Reihen voller bunter Kisten und Gläser"""
    b, t, h, g = .66, .5, .74, .2; rng = random.Random(115)
    kasten((t + .06, b + .06, .06), (0, 0, .03), ton(LEBK, .7), rund=.02)
    for y in (-b / 2, b / 2): kasten((t, .05, h), (0, y, h / 2 + .04), ton(HOLZ, .9), rund=.015, wellig=.005)
    kasten((.04, b, h), (-t / 2 + .02, 0, h / 2 + .04), ton(HOLZ, .7), rund=.012)
    for r in range(6): kasten((t, b, .03), (0, 0, .06 + r * (h - .04) / 5), ton(HOLZ, 1.05), rund=.01, wellig=.004)
    for r in range(5):
        z = .09 + r * (h - .04) / 5
        for k in range(5):
            y = (k - 2) * (b - .12) / 5; f = BUNT[(r * 2 + k) % 6]
            if (r + k) % 3 == 0: walze(.045, .045, .09, (t / 2 - .08, y, z), (.9, .95, 1), ecken=10, rund=.01, wellig=0, glanz=.8, rau=.15); kugel((.04, .04, .03), (t / 2 - .08, y, z + .045), f, teile=2, glanz=.5)
            else: kasten((.11, .1, .09), (t / 2 - .08, y, z + .045), f, rund=.016, wellig=.003)
    dach(t, b, h + .04, g, MINT, rng, reihen=3, je=5, ortgang=GUSS, ueber=.09, lang_ueber=.2); gusskante(t, b, h + .04, g, n=5, ueber=.09, lang_ueber=.2)
    D.kiste((t / 2 + .22, -.3, 0), .16, ROSA); D.kiste((t / 2 + .2, .3, 0), .14, (1, .8, .15)); stab((.1, -b / 2 - .1, 0), (.02, -b / 2 - .04, .5), .014, HOLZ); stab((.24, -b / 2 - .1, 0), (.16, -b / 2 - .04, .5), .014, HOLZ)
    for k in range(4): stab((.1 - k * .02, -b / 2 - .1 + k * .015, k * .125 + .06), (.24 - k * .02, -b / 2 - .1 + k * .015, k * .125 + .06), .01, HOLZ)
    drumherum(rng, ((t / 2 + .36, .0), (-.1, -b / 2 - .3)), blumen=False)

def k_laden():
    """Laden: großes Verkaufsfenster mit mint-weißer Markise, Theke voller Kekse, Kasse, Talerschild, Wimpel"""
    b, t, h, g = .68, .7, .46, .36; rng = random.Random(117)
    bonbonsockel(t, b, rng); wand(t, b, h, g, (1, .92, .8), balken=LEBK)
    dach(t, b, h, g, MINT, rng, ortgang=GUSS); gusskante(t, b, h, g)
    kasten((.04, .46, .24), (t / 2 + .01, -.04, .36), ton(LEBK, .8), rund=.02); kasten((.03, .42, .2), (t / 2 + .02, -.04, .36), (.32, .18, .12), rund=.012)
    kasten((.16, .52, .05), (t / 2 + .09, -.04, .23), (.9, .66, .36), rund=.016, wellig=.004); kasten((.12, .5, .14), (t / 2 + .07, -.04, .13), ton(LEBK, .9), rund=.016)
    for i in range(8):
        f = MINT if i % 2 == 0 else GUSS
        kasten((.24, .064, .03), (t / 2 + .13, -.04 + (i - 3.5) * .064, .54), f, rund=.012, dreh=(0, .44, 0), wellig=.003); kugel((.022, .03, .022), (t / 2 + .24, -.04 + (i - 3.5) * .064, .485), f, teile=2, huckel=0)
    for i, y in enumerate((-.22, -.1, .02)): keks((t / 2 + .1, y, .26), .05, (0, 0, i)); keks((t / 2 + .1, y, .28), .045, (.1, 0, i * 2)) if i != 1 else None
    kasten((.08, .1, .08), (t / 2 + .09, .14, .3), KIRSCH, rund=.016); kasten((.05, .09, .05), (t / 2 + .07, .14, .36), ton(KIRSCH, .8), rund=.012); kugel(.016, (t / 2 + .13, .14, .31), GOLD, teile=2, glanz=.8)
    tuer(t, .26, MINT, hoch=.28, breit=.16, balken=GUSS, stufe=True)
    D.schild((t / 2 + .03, 0, h + g * .42), 0, lambda o: (walze(.045, .045, .016, o, GOLD, dreh=(0, math.pi / 2, 0), ecken=14, rund=.004, wellig=0, glanz=.8, rau=.2), kugel(.014, o + Vector((.016, 0, 0)), ton(GOLD, .75), teile=2)), .09)
    fenster((-.04, -b / 2 - .014, .3), 1, True, laden=MINT, balken=GUSS)
    for k in range(7):      # Wimpelkette an der Traufe
        x = -t / 2 + .04 + k * (t - .04) / 6; kasten((.05, .012, .06), (x, -b / 2 - .1, h - .1 + .02 * abs(k - 3)), BUNT[k % 6], rund=.01, dreh=(0, math.pi / 4, 0))
    fass((.34, -b / 2 - .16, 0), .07, .16); lutscher((t / 2 + .3, -.42, 0), .28, KIRSCH)
    drumherum(rng, ((t / 2 + .34, .4), (.06, -b / 2 - .3), (-t / 2 - .02, -b / 2 - .1)))

def k_uhr():
    """Turmuhr: schlanker Lebkuchenturm mit zwei Zifferblättern, spitzes rotes Dach, goldene Kugel, Glocke"""
    rng = random.Random(119); s = .34
    for k in range(4): bonbon((s / 2 + .04, -s / 2 + .04 + k * .09, .03), BUNT[k], .04); bonbon((-s / 2 + .04 + k * .09, -s / 2 - .04, .03), BUNT[k + 2], .04)
    kasten((s + .08, s + .08, .12), (0, 0, .06), ton(LEBK, .7), rund=.03)
    kasten((s, s, .86), (0, 0, .5), LEBK, rund=.035, wellig=.008)
    for z in (.36, .93): kasten((s + .05, s + .05, .05), (0, 0, z), GUSS, rund=.022)
    for x, y in ((s / 2, -s / 2), (s / 2, s / 2), (-s / 2, -s / 2)): kasten((.05, .05, .52), (x, y, .65), GUSS, rund=.02)
    uhrblatt((s / 2 + .005, 0, .68), 0, .13, 3.0); uhrblatt((0, -s / 2 - .005, .68), 1, .13, 3.0)
    kasten((.03, .12, .16), (s / 2 + .01, 0, .22), KIRSCH, rund=.05); kugel(.012, (s / 2 + .03, .03, .22), GOLD, teile=2)
    walze(.3, .0, .42, (0, 0, .95), KIRSCH, ecken=4, rund=.02, wellig=.008, dreh=(0, 0, math.pi / 4)); gusskante(s, s, .99, .0, n=4, ueber=.04, lang_ueber=.1)
    kugel(.04, (0, 0, 1.38), GOLD, teile=2, glanz=.8, rau=.2); stab((0, 0, 1.3), (0, 0, 1.5), .008, GOLD)
    kugel((.05, .05, .055), (s / 2 + .1, -.2, .08), GOLD, teile=2, glanz=.7); zuckerstange((s / 2 + .1, .22, 0), .34, .024, math.pi / 2)
    drumherum(rng, ((s / 2 + .26, 0), (.0, -s / 2 - .26), (-s / 2 - .1, -s / 2 - .1)))

def k_hof():
    """Hof: rote Scheune mit weißem Kreuz am Tor, Heuballen, Milchkannen, Zaun, ein Huhn"""
    b, t, h, g = .66, .68, .46, .36; rng = random.Random(121); SR = (.8, .16, .12)
    D.sockel(t, b, rng); wand(t, b, h, g, SR, balken=GUSS)
    dach(t, b, h, g, (.36, .28, .26), rng, art="schindel", reihen=5, je=7, ortgang=GUSS)
    kasten((.04, .34, .34), (t / 2 + .012, 0, .25), ton(SR, .8), rund=.02); kasten((.03, .36, .03), (t / 2 + .03, 0, .42), GUSS, rund=.01); kasten((.03, .36, .03), (t / 2 + .03, 0, .09), GUSS, rund=.01)
    for s_ in (-1, 1):
        kasten((.03, .03, .34), (t / 2 + .03, s_ * .17, .25), GUSS, rund=.01); stab((t / 2 + .035, -.16 * s_, .1), (t / 2 + .035, .16 * s_, .41), .012, GUSS)
    kasten((.03, .14, .12), (t / 2 + .014, 0, h + g * .42), (.3, .18, .12), rund=.02); kasten((.035, .16, .02), (t / 2 + .02, 0, h + g * .42 - .07), GUSS, rund=.008)
    fenster((0, -b / 2 - .014, .3), 1, False, laden=None, balken=GUSS, gr=.85)
    for x, y in ((t / 2 + .26, -.3), (t / 2 + .18, -.42)): walze(.11, .11, .14, (x, y, 0), STROH, ecken=14, rund=.02, wellig=.008); reif(.11, .012, (x, y, .07), ton(STROH, .7))
    for i, (x, y) in enumerate(((t / 2 + .2, .3), (t / 2 + .32, .22))):
        walze(.055, .055, .13, (x, y, 0), (.8, .84, .88), ecken=12, rund=.01, wellig=0, glanz=.7, rau=.25); walze(.035, .04, .05, (x, y, .13), (.72, .76, .8), ecken=10, rund=.008, wellig=0, glanz=.7)
    zaun((-.34, -b / 2 - .22, 0), (.24, -b / 2 - .22, 0))
    drumherum(rng, ((t / 2 + .36, .0), (-.04, -b / 2 - .34), (-t / 2 - .02, -b / 2 - .1)))

def k_imker():
    """Imkerei: kleine Hütte mit Strohdach, Honiggläser im Regal, zwei Bienenkörbe, Bienen"""
    b, t, h, g = .56, .58, .36, .34; rng = random.Random(123); HON = (1, .66, .1)
    D.sockel(t, b, rng); wand(t, b, h, g, (1, .9, .62), balken=ton(HOLZ, .8))
    dach(t, b, h, g, STROH, rng, art="laub", reihen=5, je=6, ortgang=None)
    tuer(t, .08, (.75, .5, .2), hoch=.26, breit=.18)
    kasten((.06, .26, .03), (t / 2 + .04, -.16, .3), HOLZ, rund=.008); kasten((.06, .26, .03), (t / 2 + .04, -.16, .16), HOLZ, rund=.008)
    for z in (.18, .32):
        for y in (-.24, -.16, -.08): walze(.03, .03, .06, (t / 2 + .05, y, z), HON, ecken=10, rund=.008, wellig=0, glanz=.8, rau=.15); walze(.032, .032, .014, (t / 2 + .05, y, z + .06), GUSS, ecken=10, rund=.004, wellig=0)
    D.schild((t / 2 + .03, 0, h + g * .42), 0, lambda o: (kugel((.02, .034, .04), o, HON, teile=2, glanz=.8), walze(.016, 0, .04, o + Vector((0, 0, .03)), HON, ecken=8, rund=0, wellig=0, glanz=.8)), .08)
    fenster((0, -b / 2 - .014, .26), 1, True, laden=(1, .66, .1), balken=ton(HOLZ, .8), gr=.85)
    for x, y, m in ((t / 2 + .24, .28, .7), (-.3, -b / 2 - .22, .6)):
        for k, r in enumerate((.19, .2, .185, .155, .11)): kugel((r * m, r * m, .05 * m), (x, y, .04 + k * .066 * m), ton(STROH, .9 + .12 * (k % 2)), teile=3, wellig=.004, groesse=.06)
        kugel((.03, .03, .026), (x + .1 * m, y - .1 * m, .07), (.14, .08, .03), teile=2)
    for p in ((t / 2 + .3, -.1, .46), (t / 2 + .1, -.42, .4), (.1, -b / 2 - .3, .5), (t / 2 + .4, .2, .5)): biene(p)
    drumherum(rng, ((t / 2 + .34, -.3), (.1, -b / 2 - .3)))

def lebkuchenmann(ort, gr=1.0, dreh=0.0):
    t = [kugel((.02, .05, .06), (0, 0, .1), LEBK, teile=2), kugel((.02, .04, .04), (0, 0, .2), LEBK, teile=2)]
    for s_ in (-1, 1): t.append(kugel((.018, .045, .02), (0, s_ * .07, .13), LEBK, dreh=(s_ * .4, 0, 0), teile=2)); t.append(kugel((.018, .024, .05), (0, s_ * .03, .02), LEBK, dreh=(s_ * -.2, 0, 0), teile=2))
    for z in (.09, .13): t.append(kugel(.009, (.02, 0, z), GUSS, teile=2))
    g = gruppe("mann", t, ort); g.scale = (gr, gr, gr); g.rotation_euler = (0, 0, dreh); return g

def k_lebk():
    """Lebkuchenbäckerei: Lebkuchenhaus mit großem Herz am Giebel, gemauerter Backofen mit Glut, Tisch mit Lebkuchenmännern"""
    b, t, h, g = .66, .68, .46, .38; rng = random.Random(125)
    lebkuchenhaus_teile(t, b, h, g, rng, dachfarbe=KIRSCH, tuerfarbe=(1, .8, .15))
    herz((t / 2 + .04, 0, h + g * .42), .11, KIRSCH, .025, GUSS)
    fenster((-.12, -b / 2 - .014, .3), 1, True, laden=KIRSCH, balken=GUSS)
    o = Vector((t / 2 + .2, -.36, 0))      # Backofen: Kuppel aus Ziegeln, vorn die Öffnung mit Glut
    halbkugel((.17, .17, .2), o + Vector((0, 0, .1)), (.72, .36, .22), 0.0, dreh=(math.pi, 0, 0)); walze(.18, .18, .1, o, ton(STEIN, .85), ecken=14, rund=.02, wellig=.006)
    kugel((.05, .075, .07), o + Vector((.14, -.02, .16)), (.12, .06, .04), teile=2); kugel((.03, .05, .035), o + Vector((.15, -.02, .14)), (1, .5, .08), teile=2, glanz=.9)
    walze(.035, .03, .16, o + Vector((-.06, .04, .26)), ton(STEIN, .8), ecken=8, rund=.008)
    kasten((.2, .34, .03), (t / 2 + .2, .22, .18), ton(HOLZ, 1.1), rund=.01)
    for x, y in ((t / 2 + .12, .08), (t / 2 + .28, .08), (t / 2 + .12, .36), (t / 2 + .28, .36)): pfosten(x, y, .17, .03, HOLZ)
    for i, y in enumerate((.1, .22, .34)): lebkuchenmann((t / 2 + .2, y, .2), .9, 0)
    sack((-.3, -b / 2 - .16, 0), 1.0, (.96, .93, .86)); walze(.05, .05, .1, (-.14, -b / 2 - .2, 0), (1, .66, .1), ecken=10, rund=.01, wellig=0, glanz=.8, rau=.15)
    drumherum(rng, ((t / 2 + .36, .0), (.14, -b / 2 - .3), (-t / 2 - .02, -b / 2 - .1)))

def k_back():
    """Backstube: Lebkuchenhaus mit großem Keks am Giebel, gemauertem Schornstein, davor ein Blech mit 2 Reihen zu 5 Keksen und Mehlsäcke"""
    b, t, h, g = .68, .7, .46, .38; rng = random.Random(133)
    lebkuchenhaus_teile(t, b, h, g, rng, dachfarbe=(1, .72, .3), tuerfarbe=SCHOKO)
    gk = keks((t / 2 + .05, 0, h + g * .42), .1, (0, math.pi / 2, 0)); reif(.1, .016, (t / 2 + .04, 0, h + g * .42), GUSS, dreh=(0, math.pi / 2, 0))
    fenster((-.12, -b / 2 - .014, .3), 1, True, laden=(1, .72, .3), balken=GUSS)
    # Blech auf einem Bock: 2 Reihen zu 5
    kasten((.24, .5, .02), (t / 2 + .22, .2, .2), (.5, .52, .58), rund=.008, glanz=.5, rau=.4)
    for x, y in ((t / 2 + .13, -.02), (t / 2 + .31, -.02), (t / 2 + .13, .42), (t / 2 + .31, .42)): pfosten(x, y, .19, .03, HOLZ)
    for r in range(2):
        for sp in range(5): keks((t / 2 + .16 + r * .12, .02 + sp * .09, .215), .04, (0, 0, r + sp))
    sack((t / 2 + .24, -.34, 0), 1.1, (.96, .93, .86)); sack((t / 2 + .34, -.22, 0), .9, (.92, .88, .8))
    sack((-.3, -b / 2 - .16, 0), 1.0, (.96, .93, .86)); kasten((.09, .09, .09), (-.14, -b / 2 - .2, .045), ZUCKER, rund=.016, glanz=.45)
    drumherum(rng, ((t / 2 + .38, .5), (.14, -b / 2 - .3), (-t / 2 - .02, -b / 2 - .1)))

def k_stange():
    """Zuckerstange als Schmuck: hoch, mit Schleife, am Fuß Bonbons"""
    rng = random.Random(127)
    kugel((.24, .24, .04), (0, 0, 0), (.3, .6, .15), wellig=.02, groesse=.1, teile=3, huckel=.5)
    zuckerstange((0, .02, 0), .9, .05, math.pi / 4, .16)
    for s_ in (-1, 1): kugel((.03, .08, .05), (.03, .02 + s_ * .07, .5), MINT, dreh=(s_ * .5, 0, 0), teile=2)
    kugel(.035, (.05, .02, .5), ton(MINT, .85), teile=2)
    for i in range(7):
        a = i * .9 - .6; bonbon((math.cos(a) * .17, math.sin(a) * .17, .03), BUNT[i % 6], .042)
    drumherum(rng, ((.24, -.1), (-.1, -.24), (.1, .24)))

def k_bonbon():
    """Bonbonbeet: Holzkasten voller bunter Lutscher und Bonbons"""
    rng = random.Random(129)
    kasten((.62, .62, .12), (0, 0, .06), ton(HOLZ, 1.1), rund=.03, wellig=.008); kasten((.52, .52, .06), (0, 0, .11), (.36, .2, .1), rund=.02)
    for x, y in ((.31, -.31), (.31, .31), (-.31, -.31), (-.31, .31)): pfosten(x, y, .16, .07, ton(HOLZ, .8))
    k = 0
    for x in (-.17, 0, .17):
        for y in (-.17, 0, .17):
            if (k + 1) % 2: lutscher((x, y, .1), .16 + .1 * rng.random(), BUNT[k % 6])
            else:
                for dx, dy in ((0, 0), (.05, .03), (-.03, .05)): bonbon((x + dx, y + dy, .16), BUNT[(k + int(dx * 100)) % 6], .04)
            k += 1
    drumherum(rng, ((.42, .0), (.0, -.42), (-.38, -.3)))

# ---------- Lebkuchenschloss (2 x 2 Felder, drei Stufen) ----------
def zinnen(t, b, z, n=5):
    for k in range(n):
        kasten((.09, .09, .1), (t / 2 - .02, (k - (n - 1) / 2) * (b - .1) / (n - 1), z + .05), LEBK, rund=.022); kugel((.05, .05, .03), (t / 2 - .02, (k - (n - 1) / 2) * (b - .1) / (n - 1), z + .11), GUSS, teile=2)
        kasten((.09, .09, .1), ((k - (n - 1) / 2) * (t - .1) / (n - 1), -b / 2 + .02, z + .05), LEBK, rund=.022); kugel((.05, .05, .03), ((k - (n - 1) / 2) * (t - .1) / (n - 1), -b / 2 + .02, z + .11), GUSS, teile=2)

def turm(x, y, r, h, farbe, fahne=KIRSCH):
    walze(r, r * .94, h, (x, y, 0), LEBK, ecken=18, rund=.02, wellig=.008); reif(r * .97, .03, (x, y, h * .62), GUSS); reif(r + .02, .04, (x, y, h), GUSS)
    walze(r + .05, .0, r * 2.1, (x, y, h + .01), farbe, ecken=18, rund=.02, wellig=.008)
    for k in range(8):
        a = k / 8 * math.tau; kugel((.035, .035, .045), (x + math.cos(a) * (r + .03), y + math.sin(a) * (r + .03), h - .03), GUSS, teile=2)
    kugel((.03, .05, .06), (x + r * .72, y - r * .72, h * .78), (.2, .3, .5), dreh=(0, 0, -math.pi / 4), teile=2, glanz=.8); reif(.05, .012, (x + r * .73, y - r * .73, h * .78), GUSS, dreh=(math.pi / 2, 0, math.pi / 4))
    s = Vector((x, y, h + r * 2.1)); stab(s, s + Vector((0, 0, .22)), .01, GOLD); kasten((.012, .14, .08), s + Vector((0, -.07, .17)), fahne, rund=.01, wellig=.008)

def schloss(stufe):
    """Stufe 1: Burg aus Lebkuchen mit Zinnen und Tor. Stufe 2: zwei Türme mit bunten Dächern und Fahnen. Stufe 3: Festschmuck, hoher Mittelturm mit Stern"""
    rng = random.Random(131 + stufe); t, b, h = 1.0, 1.0, .56
    kasten((t + .12, b + .12, .1), (0, 0, .05), ton(LEBK, .7), rund=.03)
    for i in range(9): bonbon((t / 2 + .09, -b / 2 + .06 + i * (b - .12) / 8, .04), BUNT[i % 6], .05); bonbon((-t / 2 + .06 + i * (t - .12) / 8, -b / 2 - .09, .04), BUNT[(i + 3) % 6], .05)
    kasten((t, b, h), (0, 0, h / 2 + .08), LEBK, rund=.04, wellig=.01)
    for z in (h * .56, h + .06): kasten((t + .04, b + .04, .045), (0, 0, z), GUSS, rund=.02, wellig=.004)
    zinnen(t, b, h + .09, 6)
    kasten((.05, .34, .4), (t / 2 + .012, 0, .28), GUSS, rund=.14); kasten((.05, .27, .34), (t / 2 + .03, 0, .26), (.36, .2, .1), rund=.11)      # Tor
    for k in range(3): kasten((.02, .02, .3), (t / 2 + .06, (k - 1) * .08, .25), ton(HOLZ, .7), rund=.006)
    kasten((.16, .44, .06), (t / 2 + .1, 0, .06), ton(STEIN, .9), rund=.02)
    for y in (-.33, .33): fenster((t / 2 + .014, y, .36), 0, False, laden=None, balken=GUSS, gr=.8)
    for x in (-.3, 0, .3): fenster((x, -b / 2 - .014, .34), 1, False, laden=ROSA if stufe > 1 else None, balken=GUSS, gr=.85)
    herz((t / 2 + .04, 0, h * .9), .09, KIRSCH, .022, GUSS)
    if stufe == 1:      # noch ohne Türme: eine große Fahne auf dem Dach und Bonbons im Zuckerguss
        f0 = Vector((-.05, .05, h + .08)); walze(.07, .05, .08, f0, GUSS, ecken=12, rund=.02); stab(f0, f0 + Vector((0, 0, .62)), .016, GOLD); kugel(.03, f0 + Vector((0, 0, .64)), GOLD, teile=2, glanz=.8)
        kasten((.016, .3, .17), f0 + Vector((0, -.16, .5)), ROSA, rund=.012, wellig=.012); herz(f0 + Vector((.012, -.16, .5)), .05, GUSS, .01)      # rosa Fahne mit weißem Herz
        for i in range(10):
            a_ = i * 2.4; r_ = .16 + .028 * i; bonbon((math.cos(a_) * r_ - .02, math.sin(a_) * r_ + .02, h + .09), BUNT[i % 6], .034)
    if stufe >= 2:
        turm(t / 2 - .04, -b / 2 + .04, .2, .92, ROSA); turm(-t / 2 + .06, -b / 2 + .04, .18, .8, MINT, (1, .8, .15)); turm(t / 2 - .04, b / 2 - .06, .18, .8, (.6, .72, .98), ROSA)
    if stufe >= 3:
        walze(.24, .22, .5, (-.1, .1, h + .08), LEBK, ecken=18, rund=.02, wellig=.008); reif(.25, .04, (-.1, .1, h + .58), GUSS)
        walze(.3, .0, .6, (-.1, .1, h + .59), KIRSCH, ecken=18, rund=.02, wellig=.008)
        for k in range(10):
            a = k / 10 * math.tau; kugel((.035, .035, .045), (-.1 + math.cos(a) * .26, .1 + math.sin(a) * .26, h + .55), GUSS, teile=2)
        s = Vector((-.1, .1, h + 1.19)); stab(s, s + Vector((0, 0, .16)), .012, GOLD)
        g = gruppe("stern", [kugel((.03, .07, .07), (0, 0, 0), GOLD, teile=2, glanz=.8)] + [kugel((.02, .03, .06), (0, math.sin(a) * .09, math.cos(a) * .09), GOLD, dreh=(-a, 0, 0), teile=2, glanz=.8) for a in [k * math.tau / 5 for k in range(5)]], s + Vector((0, 0, .24)))
        g.rotation_euler = (0, 0, -math.pi / 4)
        for k in range(11):      # Wimpel zwischen den Türmen
            a = k / 10; x = t / 2 - .04 - a * (t - .1); kasten((.07, .014, .08), (x, -b / 2 - .02, .86 - math.sin(a * math.pi) * .16), BUNT[k % 6], rund=.012, dreh=(0, math.pi / 4, 0))
        for y in (-.3, .3): zuckerstange((t / 2 + .2, y, 0), .5, .034, math.pi / 2, .1)
        lutscher((t / 2 + .34, -.52, 0), .4, ROSA); lutscher((t / 2 + .3, .56, 0), .36, (1, .8, .15)); lutscher((-.56, -b / 2 - .3, 0), .36, MINT); lutscher((.2, -b / 2 - .34, 0), .3, (.45, .6, 1))
    drumherum(rng, ((t / 2 + .4, -.3), (t / 2 + .4, .4), (.0, -b / 2 - .4), (-.4, -b / 2 - .36)))

# ---------- Waren (Bildchen ohne Boden) ----------
def w_keks():
    t = [walze(.2, .19, .07, (-.035, 0, 0), (.86, .6, .3), dreh=(0, math.pi / 2, 0), ecken=20, rund=.02, wellig=.01)]
    for k in range(7):
        a = k * 2.4 + .3; r = .13 * math.sqrt((k + .6) / 7)
        t.append(kugel((.022, .03, .03), (.04, math.sin(a) * r, math.cos(a) * r), SCHOKO, teile=2, wellig=.004, groesse=.02))
    schau(t, (0, 0, .4), .2)

def w_waffel():
    t = [kasten((.07, .36, .36), (0, 0, 0), WAFFEL, rund=.04, wellig=.008)]
    for k in (-1, 0, 1):
        t.append(kasten((.03, .34, .026), (.03, 0, k * .1), ton(WAFFEL, .66), rund=.01, wellig=0)); t.append(kasten((.03, .026, .34), (.03, k * .1, 0), ton(WAFFEL, .66), rund=.01, wellig=0))
    schau(t, (0, 0, .4), .15)

def w_lebkuchen():
    schau(herz((0, 0, 0), .2, LEBK, .05, GUSS), (0, 0, .4), 0.0)

def w_taler():
    t = [walze(.2, .2, .05, (-.025, 0, 0), GOLD, dreh=(0, math.pi / 2, 0), ecken=24, rund=.014, wellig=.004, glanz=.8, rau=.25), reif(.165, .022, (.026, 0, 0), ton(GOLD, .8), dreh=(0, math.pi / 2, 0), glanz=.8)]
    t += [kugel((.014, .04, .1), (.03, 0, 0), ton(GOLD, .72), dreh=(k * math.tau / 5, 0, 0), teile=2, glanz=.8) for k in range(5)]
    schau(t, (0, 0, .4), 0.0)

def w_milch():
    walze(.1, .1, .22, (0, 0, 0), (1, 1, 1), ecken=16, rund=.03, wellig=.004, glanz=.7, rau=.2, huckel=0); walze(.1, .05, .1, (0, 0, .21), (1, 1, 1), ecken=16, rund=.02, wellig=.004, glanz=.7, rau=.2, huckel=0)
    walze(.05, .05, .07, (0, 0, .3), (1, 1, 1), ecken=14, rund=.01, wellig=0, glanz=.7, rau=.2, huckel=0); walze(.06, .06, .035, (0, 0, .36), (.3, .5, .95), ecken=14, rund=.012, wellig=0, glanz=.5)
    kasten((.03, .13, .1), (.085, -.02, .12), (.3, .5, .95), rund=.014, dreh=(0, 0, -math.pi / 4 + .78))

def w_honig():
    HON = (1, .62, .06)
    walze(.12, .13, .2, (0, 0, 0), HON, ecken=18, rund=.03, wellig=.004, glanz=.85, rau=.12, huckel=0)
    walze(.135, .135, .05, (0, 0, .2), GUSS, ecken=18, rund=.016, wellig=.004); reif(.13, .012, (0, 0, .2), KIRSCH)
    for k in range(8):
        a = k / 8 * math.tau; kugel((.03, .03, .04), (math.cos(a) * .14, math.sin(a) * .14, .19), GUSS, teile=2)
    kugel((.04, .03, .07), (.09, -.09, .12), ton(HON, 1.15), teile=2, glanz=.9)

def w_ei():
    kugel((.11, .11, .145), (0, 0, .14), (1, .95, .86), dreh=(.2, .25, 0), teile=4, glanz=.4, rau=.4)
    kugel((.085, .085, .11), (.13, -.12, .105), (.93, .8, .64), dreh=(-.3, .2, .4), teile=4, glanz=.4, rau=.4)

def w_zucker():
    for (x, y, z, s, w) in ((0, 0, 0, .17, .2), (.16, -.12, 0, .14, .9), (.04, -.03, .17, .13, .5)): kasten((s, s, s), (x, y, z + s / 2), ZUCKER, rund=.03, dreh=(0, 0, w), wellig=.006, glanz=.45, rau=.45)

def w_korn():
    for k in range(5):
        a = (k - 2) * .24; p = Vector((0, 0, 0)); q = Vector((math.sin(a) * .16, -math.sin(a) * .16, .34))
        stab(p, q, .014, (.82, .68, .22))
        for j in range(4):
            for s_ in (-1, 1): kugel((.03, .03, .045), q + Vector((s_ * .022, s_ * .022, .02 + j * .05)), (1, .78, .2), dreh=(0, s_ * .5, 0), teile=2, huckel=.4)
        kugel((.026, .026, .04), q + Vector((0, 0, .23)), (1, .78, .2), teile=2)
    reif(.035, .014, (0, 0, .12), KIRSCH)

def w_mehl():
    """Mehltüte: Papiertüte mit gefaltetem Rand, blauem Band und einer goldenen Ähre"""
    P = (1, .97, .9)
    kasten((.24, .2, .32), (0, 0, .16), P, rund=.03, wellig=.006)
    profil([(-.1, .3), (.1, .3), (.03, .4), (-.03, .4)], .22, (0, 0, 0), P, rund=.012)
    kasten((.25, .21, .07), (0, 0, .1), (.3, .5, .95), rund=.02, wellig=.003)
    for s_ in (0, 1):      # Ähre auf beiden sichtbaren Seiten
        o = Vector((.125, 0, .23)) if s_ == 0 else Vector((0, -.105, .23)); u = Vector((0, 1, 0)) if s_ == 0 else Vector((1, 0, 0)); n = Vector((1, 0, 0)) if s_ == 0 else Vector((0, -1, 0))
        for j in range(3):
            for k in (-1, 1): kugel((.022, .022, .03), o + u * k * .022 + Vector((0, 0, (j - 1) * .045)) + n * .004, (1, .74, .15), teile=2, huckel=.3)
        kugel((.018, .018, .028), o + Vector((0, 0, .085)) + n * .004, (1, .74, .15), teile=2)

FELDER = dict(waffelbaum=("n_waffelbaum", waffelbaum, 1.0), kornfeld=("n_kornfeld", kornfeld, 1.05), zuckerfels=("n_zuckerfels", zuckerfels, 1.05), kuh=("n_kuh", kuh, 1.2),
              nest=("n_nest", nest, 1.15), bienenkorb=("n_bienenkorb", bienenkorb, 1.15),
              haus1=("k_haus1", k_haus1, 1.12), haus2=("k_haus2", k_haus2, 1.08), haus3=("k_haus3", k_haus3, 1.0), waffel=("k_waffel", k_waffel, 1.1), ernte=("k_ernte", k_ernte, 1.1),
              zuckerh=("k_zuckerh", k_zuckerh, 1.1), muehle=("k_muehle", k_muehle, 1.05), regal=("k_regal", k_regal, 1.08), laden=("k_laden", k_laden, 1.08), uhr=("k_uhr", k_uhr, 1.0),
              hof=("k_hof", k_hof, 1.08), imker=("k_imker", k_imker, 1.12), lebk=("k_lebk", k_lebk, 1.05), back=("k_back", k_back, 1.05), stange=("k_stange", k_stange, 1.1), bonbon=("k_bonbon", k_bonbon, 1.1))
NATUR = ["waffelbaum", "kornfeld", "zuckerfels", "kuh", "nest", "bienenkorb"]
WAREN = dict(keks=("d_keks", w_keks), waffelware=("d_waffel", w_waffel), lebkuchen=("d_lebkuchen", w_lebkuchen), taler=("d_taler", w_taler), milch=("d_milch", w_milch), honig=("d_honig", w_honig),
             ei=("d_ei", w_ei), zucker=("d_zucker", w_zucker), korn=("d_korn", w_korn), mehl=("d_mehl", w_mehl))
GROSS = dict(schloss1=("k_schloss1", lambda: schloss(1), 1.45), schloss2=("k_schloss2", lambda: schloss(2), 1.45), schloss3=("k_schloss3", lambda: schloss(3), 1.4))

if __name__ == "__main__":
    K.ZIEL = os.environ.get("ZIEL", "assets/roh_p2_k4/")      # eigener Ordner und eigener Bildsatz für Planet 2. Proben: ZIEL=/tmp/probe/ davor
    os.makedirs(K.ZIEL, exist_ok=True)
    K.neu()
    was = [a for a in sys.argv[1:] if not a.startswith("--")]
    if "natur" in was: was += NATUR
    if "bauten" in was: was += [n for n in FELDER if n not in NATUR]
    if "waren" in was: was += list(WAREN)
    if "gross" in was: was += list(GROSS)
    for w in was:
        if w in FELDER:
            name, bauen, mass = FELDER[w]; K.feldbild(name, bauen, mass=mass); print("fertig:", name, flush=True)
        if w in WAREN: bildchen(*WAREN[w]); print("fertig:", WAREN[w][0], flush=True)
        if w in GROSS: D.grossbild(*GROSS[w]); print("fertig:", GROSS[w][0], flush=True)
