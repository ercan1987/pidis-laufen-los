"""Knetwelt, Probe des neuen Spielprinzips: die Teile der drei Spielzeuge (Apfelkorb, Wippe, Tisch), Igel, Händlerballon, Händlerplatz.
Aufruf aus dem Hauptordner:  python tools/blender/spiel3d.py korb zweig3 ...  |  alle   [--probe = klein und schnell]
Immer nur ein Blender zur selben Zeit (Speicher). Die Bilder landen in assets/roh_p0_k4/. Danach:
  python tools/halb.py assets/roh_p0_k4 assets/roh_p0_k2
  python tools/atlas.py assets/roh_p0_k4 assets/bilder/atlas_p0_k4 16 4096  und  python tools/atlas.py assets/roh_p0_k2 assets/bilder/atlas_p0_k2 8 2048

Die Teile der Spielzeuge sind flach zur Kamera gebaut und haben alle denselben Maßstab (PPU Bildpunkte je Einheit, Nullpunkt in der Bildmitte).
So kann das Spiel sie zusammensetzen: Äpfel in die Mulden legen, das Brett der Wippe drehen. Die Maße stehen in scripts/spielbild.gd noch einmal."""
import bpy, math, sys, os, random
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from mathutils import Vector
import knete3d as K
import dorf3d as D
from knete3d import kasten, kugel, walze, profil, reif, stab, blume, gras, stein, bogen, gruppe, STEIN, HOLZ, HOLZ_D, ROT, BLAU, GELB, WEISS, GRUEN_H, CREME
from dorf3d import ton, schau, bildchen, drumherum, pfosten

PPU = 480.0                    # Bildpunkte je Einheit im großen Bildsatz
WEIDE, WEIDE_D = (.78, .56, .28), (.5, .32, .14)
C, RAND = .17, .05             # Mulde und Rand des Korbs
QUER = (0, math.pi / 2, 0)     # dreht eine Walze oder einen Reif so, dass die runde Seite zur Kamera zeigt

def festbild(name, teile, breit, hoch):
    """Bild im festen Maßstab: breit und hoch in Einheiten, der Nullpunkt der Teile liegt in der Bildmitte"""
    def bauen(): schau(teile(), (0, 0, 0))
    K.raeume(); bauen(); boden = bpy.data.objects["boden"]; boden.hide_render = True
    b, h = int(round(breit * PPU / 2)) * 2, int(round(hoch * PPU / 2)) * 2
    K.kamera(b, h, b / 2, h / 2, ppu=PPU)
    K.male(K.ZIEL + name + ".png"); boden.hide_render = False

# ---------- Spielzeug 1: Korb, Zweige, Igel ----------
def korb():
    """Zehnerkorb aus Weide: 2 Reihen zu 5 Mulden. Die Äpfel legt das Spiel hinein"""
    b, h = 5 * C + 2 * RAND, 2 * C + 2 * RAND
    t = [kasten((.07, b, h), (0, 0, 0), WEIDE, rund=.06, wellig=.006)]
    for k in range(9): t.append(stab((.034, -b / 2 + .05, -h / 2 + .045 + k * (h - .09) / 8), (.034, b / 2 - .05, -h / 2 + .045 + k * (h - .09) / 8), .013, ton(WEIDE, 1.05 if k % 2 else .84)))
    for i in range(5):
        for j in range(2):
            y, z = (i - 2) * C, (j - .5) * C
            t.append(kugel((.028, C * .43, C * .43), (.036, y, z), ton(WEIDE_D, .78), teile=3, huckel=0))
            t.append(reif(C * .43, .013, (.05, y, z), ton(WEIDE, 1.12), dreh=QUER))
    for s_ in (-1, 1):
        t.append(stab((.045, -b / 2 + .03, s_ * (h / 2 - .012)), (.045, b / 2 - .03, s_ * (h / 2 - .012)), .032, WEIDE_D))
        t.append(stab((.045, s_ * (b / 2 - .012), -h / 2 + .03), (.045, s_ * (b / 2 - .012), h / 2 - .03), .032, WEIDE_D))
    t.append(stab((.05, -b / 2 + .05, 0), (.05, b / 2 - .05, 0), .012, WEIDE_D))      # Steg: fünf oben, fünf unten
    return t

def korb_voll():
    """Der volle Korb als Zeichen: zehn Äpfel in den Mulden"""
    t = korb()
    for i in range(5):
        for j in range(2):
            y, z = (i - 2) * C, (j - .5) * C
            t.append(kugel((.06, C * .4, C * .38), (.07, y, z), (.82, .06, .05), teile=3, glanz=.5, rau=.35, huckel=.15))
            t.append(kugel((.012, .012, .02), (.125, y + .004, z + .02), HOLZ_D, teile=2))
            t.append(kugel((.01, .03, .014), (.128, y + .03, z + .034), GRUEN_H, dreh=(.5, 0, 0), teile=2))
    return t

def laub():
    """Blattpolster für die Krone über dem Korb: Das Spiel setzt die Krone aus mehreren davon zusammen"""
    rng = random.Random(23)
    gruen = ((.07, .29, .03), (.11, .37, .04), (.17, .46, .05), (.24, .54, .07))
    polster = ((0, 0, 0, .3), (0, .3, .04, .25), (0, -.3, .02, .25), (0, .12, .19, .22), (0, -.16, .17, .21), (0, .14, -.16, .21), (0, -.12, -.17, .22), (0, .5, -.02, .17), (0, -.5, -.03, .17))
    t = []
    for i, (x, y, z, r) in enumerate(polster): t.append(kugel((r * .6, r, r), (x, y, z), gruen[1] if i % 2 else gruen[0], wellig=.03, groesse=.16, teile=4, huckel=.5))
    for i in range(120):
        x, y, z, r = polster[rng.randrange(len(polster))]
        d = Vector((abs(rng.gauss(.7, .6)), rng.gauss(0, 1), rng.gauss(.15, 1))).normalized()
        ort = Vector((x + d.x * r * .56, y + d.y * r * .95, z + d.z * r * .95))
        q = rng.uniform(.05, .085)
        farbe = gruen[3] if d.z > .5 else (gruen[2] if d.z > -.1 else gruen[1])
        k = kugel((q, q, q * .62), ort, tuple(c * rng.uniform(.9, 1.1) for c in farbe), teile=2, wellig=.008, groesse=.05, huckel=.5)
        k.rotation_euler = d.to_track_quat('Z', 'Y').to_euler(); t.append(k)
    return t

def zweig(n):
    """Zweig für n Äpfel: Die Äpfel hängt das Spiel darunter, im Abstand von 0,16"""
    def teile():
        l = .16 * n + .06; rng = random.Random(40 + n)
        t = bogen([(0, -l / 2 + i * l / 6, .035 * math.sin(i * 1.05 + n * .7)) for i in range(7)], .02, HOLZ)
        for i in range(n):
            y = (i - (n - 1) / 2) * .16
            t.append(stab((0, y, .0), (0, y, -.055), .008, HOLZ_D))
        for k in range(n + 2):
            y = -l / 2 + (k + .3) * l / (n + 2); oben = 1 if k % 2 else -1
            t.append(kugel((.012, .058, .028), (.012, y, .03 * math.sin(k * 1.05 + n) + oben * .034 + .012), ton(GRUEN_H, .85 + .3 * rng.random()), dreh=(oben * .5 + rng.uniform(-.3, .3), 0, 0), teile=2))
        t.append(kugel(.024, (0, -l / 2, .035 * math.sin(n * .7)), HOLZ_D, teile=2))
        return t
    return teile

def igel():
    """Igel: holt sich die Äpfel, die danebenkullern"""
    B, G, ST = (.62, .44, .28), (.93, .8, .62), (.32, .2, .12)
    kugel((.24, .3, .2), (0, .04, .2), B, teile=4, wellig=.01, groesse=.1)
    kugel((.15, .16, .13), (.06, -.24, .17), G, teile=3)
    kugel((.07, .09, .06), (.1, -.38, .15), G, teile=3); kugel(.03, (.12, -.455, .16), (.1, .07, .06), teile=2, glanz=.7, huckel=0)
    for dx in (-.045, .13): kugel(.026, (dx + .02, -.3, .25), (.06, .05, .05), teile=2, glanz=.8, huckel=0); kugel(.009, (dx + .03, -.322, .26), (1, 1, 1), teile=2, huckel=0)
    for dx in (-.07, .17): kugel((.04, .03, .05), (dx, -.2, .31), B, teile=2)
    kugel((.035, .02, .012), (.1, -.4, .1), (.8, .35, .35), teile=2)
    for i in range(84):
        a = i * 2.4; hh = (i + .5) / 84; zz = 1 - hh * 1.25; rr = math.sqrt(max(0.0, 1 - zz * zz))
        d = Vector((math.cos(a) * rr, math.sin(a) * rr * 1.0 + .25 * (1 - abs(zz)), max(zz, -.1) + .25)).normalized()
        if d.y < -.55 and d.z < .6: continue
        o = Vector((d.x * .22, .04 + d.y * .28, .2 + d.z * .18)); e = Vector((0, 0, 1)).rotation_difference(d).to_euler()
        walze(.026, 0, .11, o, ton(ST, .85 + .3 * ((i * 7) % 5) / 5), dreh=e, ecken=6, rund=0, wellig=0)
    for x, y in ((-.1, -.18), (.14, -.2), (-.12, .22), (.14, .22)): kugel((.05, .06, .035), (x, y, .03), G, teile=2)

# ---------- Weitere Spielzeuge: Blumen, Bretter, Hüpfstein, Seerose ----------
BLUMEN = ((.9, .16, .14), (1, .76, .1), (.28, .5, .95), (1, .96, .92))      # rot, gelb, blau, weiß

def blume_gross(nr):
    """Eine große Blume fürs Beet: Stiel, zwei Blätter, fünf runde Blütenblätter, dicke Mitte. Vier Farben"""
    def bauen():
        f = BLUMEN[nr]; mitte = (1, .8, .15) if nr != 1 else (.95, .5, .1)
        walze(.022, .018, .34, (0, 0, 0), (.2, .55, .12), ecken=8, rund=.004, wellig=.003)
        for s_ in (-1, 1): kugel((.1, .04, .014), (s_ * .085, 0, .12 + .03 * s_), GRUEN_H, dreh=(0, -s_ * .5, 0), teile=2)
        for i in range(5):
            a = i * math.tau / 5 + .3
            kugel((.085, .085, .03), (math.cos(a) * .1, math.sin(a) * .1, .36), f, teile=3, wellig=.004, groesse=.08)
        kugel((.07, .07, .045), (0, 0, .385), mitte, teile=3, huckel=.4)
    return bauen

def brett_lang(n):
    """Brett für die Brücke, n Einheiten lang (eine Einheit = 0,3), flach zur Kamera. Jedes Feld hat einen Nagel: So zählt man die Länge"""
    def teile():
        l = n * .3
        t = [kasten((.06, l - .012, .2), (0, 0, 0), ton(HOLZ, 1.0 + .06 * (n % 2)), rund=.03, wellig=.006)]
        for k in range(3): t.append(stab((.032, -l / 2 + .05, -.06 + k * .06), (.032, l / 2 - .05, -.058 + k * .06), .005, ton(HOLZ, .8)))
        for i in range(n): t.append(kugel(.022, (.034, -l / 2 + .15 + i * .3, 0), (.62, .64, .7), teile=2, glanz=.7, huckel=0))
        for i in range(1, n): t.append(stab((.033, -l / 2 + i * .3, -.085), (.033, -l / 2 + i * .3, .085), .006, HOLZ_D))
        return t
    return teile

def huepfstein():
    """Flacher runder Stein von schräg oben, darauf steht Pidi"""
    kugel((.3, .3, .1), (0, 0, .04), (.66, .68, .72), teile=4, wellig=.012, groesse=.2, huckel=.3)
    kugel((.2, .2, .03), (.02, -.02, .125), (.74, .76, .8), teile=3, wellig=.006)
    for a, r in ((.5, .26), (2.3, .25), (4.1, .27)): kugel((.05, .04, .02), (math.cos(a) * r, math.sin(a) * r, .1), (.4, .62, .3), teile=2)

def seerose(farbe):
    def bauen():
        kugel((.3, .3, .03), (0, 0, .02), (.2, .56, .2), teile=4, wellig=.008, groesse=.2)
        kasten((.1, .2, .08), (.24, -.24, .02), (.2, .56, .2), rund=.02) if False else None
        for i in range(7):
            a = i * math.tau / 7
            kugel((.085, .05, .03), (math.cos(a) * .1, math.sin(a) * .1, .08), farbe, dreh=(0, -.5, a), teile=3)
        for i in range(5):
            a = i * math.tau / 5 + .4
            kugel((.06, .04, .03), (math.cos(a) * .05, math.sin(a) * .05, .12), ton(farbe, 1.08), dreh=(0, -.9, a), teile=2)
        kugel(.04, (0, 0, .15), (1, .8, .2), teile=2, huckel=.4)
    return bauen

# ---------- Spielzeug 2: Wippe, Händler ----------
def brett():
    """Brett der Wippe mit zwei Schalen: 2,2 lang. Das Spiel dreht es um die Bildmitte"""
    t = [kasten((.12, 2.2, .075), (0, 0, 0), HOLZ, rund=.03, wellig=.006)]
    for k in range(5): t.append(stab((.062, -1.02 + k * .51, .0), (.062, -1.02 + k * .51 + .3, .004), .006, ton(HOLZ, .8)))
    for s_ in (-1, 1):
        t.append(kasten((.16, .78, .035), (.0, s_ * .7, .052), ton(WEIDE, .95), rund=.014, wellig=.004))
        for e in (-1, 1): t.append(kasten((.17, .03, .075), (.0, s_ * .7 + e * .39, .07), WEIDE_D, rund=.012))
    t.append(walze(.07, .07, .04, (.05, 0, 0), (.6, .62, .68), dreh=QUER, ecken=16, rund=.012, wellig=0, glanz=.6, rau=.35))
    t.append(kugel(.03, (.1, 0, 0), (.9, .75, .2), teile=2, glanz=.8))
    return t

def bock():
    """Bock unter der Wippe: ein Keil aus Holz, die Spitze liegt im Nullpunkt"""
    t = [profil([(-.26, -.42), (.26, -.42), (.05, 0), (-.05, 0)], .2, (-.1, 0, 0), ton(HOLZ, .85), rund=.03)]
    t.append(kasten((.24, .62, .06), (0, 0, -.44), HOLZ_D, rund=.02))
    for k in range(3): t.append(kugel(.022, (.11, (k - 1) * .09 * (1 + k % 2), -.14 - k * .09), (.6, .62, .68), teile=2, glanz=.6))
    return t

def ballon():
    """Händlerballon: rot mit cremefarbenen Streifen, Weidenkorb, Sandsäcke, Wimpel"""
    R_, C_ = (.9, .2, .16), (1, .93, .8)
    kugel((.43, .43, .5), (0, 0, 1.1), R_, teile=4, wellig=.006, groesse=.2)
    for k in range(4): kugel((.445, .11, .508), (0, 0, 1.1), C_, dreh=(0, 0, k * math.pi / 4 + .3), teile=4, wellig=.004, groesse=.2)
    walze(.2, .11, .16, (0, 0, .5), ton(R_, .85), ecken=16, rund=.02, wellig=.004); reif(.11, .02, (0, 0, .5), WEIDE_D)
    walze(.15, .18, .2, (0, 0, .1), WEIDE, ecken=14, rund=.02, wellig=.006); reif(.18, .022, (0, 0, .3), WEIDE_D); reif(.165, .014, (0, 0, .2), WEIDE_D)
    for k in range(4):
        a = k * math.pi / 2 + .6; stab((math.cos(a) * .17, math.sin(a) * .17, .3), (math.cos(a) * .12, math.sin(a) * .12, .52), .008, HOLZ_D)
    for a in (.2, 2.4): kugel((.05, .05, .065), (math.cos(a) * .22, math.sin(a) * .22 - .0, .18), (.86, .76, .56), teile=2); stab((math.cos(a) * .2, math.sin(a) * .2, .23), (math.cos(a) * .18, math.sin(a) * .18, .3), .006, HOLZ_D)
    kugel(.04, (0, 0, 1.62), (1, .78, .15), teile=2, glanz=.8)
    for k in range(5): kasten((.012, .06, .07), (.3 + .0, -.3 + k * .0, .0), (1, 1, 1), rund=.01) if False else None

def markt():
    """Händlerplatz: rundes Tuch als Landeplatz, kleine Wippe, Kisten, Schild mit Apfel"""
    rng = random.Random(61)
    kugel((.42, .42, .025), (0, 0, .012), (.92, .3, .22), teile=3, wellig=.006, groesse=.2)
    reif(.3, .03, (0, 0, .03), (1, .95, .84)); kugel((.1, .1, .012), (0, 0, .03), (1, .95, .84), teile=2)
    for k in range(6):
        a = k * math.pi / 3 + .3; walze(.02, .014, .09, (math.cos(a) * .43, math.sin(a) * .43, 0), HOLZ_D, ecken=8, rund=.004, wellig=0)
    # kleine Wippe am Rand
    o = Vector((-.08, -.34, 0))
    profil([(-.07, 0), (.07, 0), (0, .1)], .12, o + Vector((-.06, 0, 0)), ton(HOLZ, .85), rund=.012)
    kasten((.1, .5, .03), o + Vector((0, 0, .115)), HOLZ, rund=.012, dreh=(.14, 0, 0))
    D.kiste((.36, -.26, 0), .15); D.kiste((.33, -.08, 0), .12, (.7, .48, .22), .4); D.kiste((.36, -.24, .12), .1, (.82, .6, .3), .2)
    pfosten(.34, .3, .42, .05, HOLZ_D); D.schild((.37, .3, .44), 0, D.z_apfel, .085)
    for x, y in ((.3, .14), (.24, -.42)): K.apfel((x, y, 0), .42)
    drumherum(rng, ((.44, .1), (.0, -.46), (-.42, -.2), (-.3, .34)))

# ---------- Spielzeug 3: Tisch ----------
def tisch():
    """Tischplatte von oben: Holz mit einer cremefarbenen Decke, 1,5 breit"""
    t = [walze(.75, .75, .06, (-.03, 0, 0), HOLZ, dreh=QUER, ecken=48, rund=.02, wellig=.006)]
    t.append(reif(.72, .022, (.03, 0, 0), HOLZ_D, dreh=QUER))
    t.append(walze(.6, .6, .012, (.03, 0, 0), (1, .96, .86), dreh=QUER, ecken=48, rund=.005, wellig=.003))
    t.append(reif(.56, .016, (.045, 0, 0), (.92, .36, .3), dreh=QUER))
    for k in range(16):
        a = k * math.tau / 16; t.append(kugel(.016, (.047, math.cos(a) * .64, math.sin(a) * .64), (.92, .36, .3), teile=2))
    return t

def teller():
    t = [walze(.2, .2, .025, (0, 0, 0), (1, 1, 1), dreh=QUER, ecken=32, rund=.012, wellig=.002, glanz=.6, rau=.3)]
    t.append(reif(.185, .014, (.026, 0, 0), (.45, .65, .95), dreh=QUER)); t.append(reif(.12, .006, (.026, 0, 0), (.85, .88, .95), dreh=QUER))
    return t

def schale():
    """Holzschale von oben, 0,6 breit: Hier liegen die Äpfel, bevor sie verteilt werden"""
    t = [walze(.3, .3, .04, (0, 0, 0), ton(HOLZ, .9), dreh=QUER, ecken=36, rund=.016, wellig=.004)]
    t.append(walze(.25, .25, .012, (.036, 0, 0), ton(HOLZ_D, .8), dreh=QUER, ecken=36, rund=.004, wellig=.002))
    t.append(reif(.285, .028, (.042, 0, 0), HOLZ, dreh=QUER))
    return t

# ---------- Zeichen ----------
def buch():
    """Notizbuch von Tüftel: blauer Einband, Ringe, ein Apfel auf dem Schild, ein Bleistift"""
    kasten((.34, .07, .46), (0, 0, .25), (.25, .45, .85), rund=.025, wellig=.004)
    kasten((.31, .06, .42), (.012, -.012, .25), (1, .98, .9), rund=.012)
    kasten((.34, .025, .46), (0, -.05, .25), (.3, .52, .92), rund=.02, wellig=.004)
    kasten((.22, .012, .2), (.02, -.066, .28), (1, .96, .84), rund=.025)
    for dx in (-.022, .022): kugel((.05, .014, .05), (.02 + dx, -.076, .27), (.85, .1, .08), teile=2, glanz=.5)
    kugel((.008, .008, .026), (.02, -.08, .33), HOLZ_D, teile=2); kugel((.034, .008, .016), (.052, -.082, .345), GRUEN_H, dreh=(0, -.5, 0), teile=2)
    for k in range(6): reif(.03, .008, (-.17, -.02, .07 + k * .072), (.75, .77, .82), dreh=(math.pi / 2, 0, 0), glanz=.7)
    stab((.26, -.1, .04), (.2, -.1, .44), .02, (1, .8, .15)); walze(.02, 0, .05, (.2, -.1, .44), (.9, .75, .55), dreh=(0, -.15, 0), ecken=8, rund=0, wellig=0); kugel(.022, (.262, -.1, .03), (.95, .5, .55), teile=2)

def paket():
    P = (.8, .62, .38)
    kasten((.34, .34, .28), (0, 0, .14), P, rund=.025, wellig=.006)
    kasten((.35, .07, .29), (0, 0, .14), (.9, .2, .18), rund=.012); kasten((.07, .35, .29), (0, 0, .14), (.9, .2, .18), rund=.012)
    for s_ in (-1, 1): kugel((.07, .035, .045), (s_ * .06, 0, .315), (.9, .2, .18), dreh=(0, s_ * .5, 0), teile=2)
    kugel(.03, (0, 0, .3), (.75, .14, .12), teile=2)

def glocke():
    G_ = (1, .78, .18)
    walze(.2, .2, .04, (0, 0, 0), HOLZ_D, ecken=20, rund=.014, wellig=.004)
    kugel((.17, .17, .19), (0, 0, .2), G_, teile=4, glanz=.85, rau=.2, huckel=0); reif(.175, .024, (0, 0, .09), ton(G_, .85), glanz=.85)
    kugel(.04, (0, 0, .4), ton(G_, .8), teile=2, glanz=.85); kugel(.035, (0, 0, .06), (.5, .38, .1), teile=2)

# ---------- Die sieben weiteren Minispiele: Kekse, Fisch, Bauklotz, Turmuhr ----------
HELL = (.97, .96, .93)      # weiße Knete: Das Spiel färbt diese Teile selbst ein

def keks(nr):
    """Flache Knetform von vorn: 0 Kreis, 1 Dreieck, 2 Viereck, 3 Stern, 4 Fünfeck, 5 Sechseck. Hell, damit das Spiel sie färben kann"""
    def vieleck(n, r, dreh=math.pi / 2, innen=0.0):
        p = []
        for i in range(n * (2 if innen else 1)):
            a = dreh + i * math.tau / (n * (2 if innen else 1)); rr = innen if innen and i % 2 else r
            p.append((math.cos(a) * rr, math.sin(a) * rr))
        return p
    def teile():
        umriss = [vieleck(28, .23), vieleck(3, .29), vieleck(4, .28, math.pi / 4), vieleck(5, .29, innen=.135), vieleck(5, .26), vieleck(6, .26, 0)][nr]
        return [D.platte(umriss, .09, HELL, rund=.035 if nr != 3 else .025)]
    return teile

def fisch(farbe):
    """Fisch von der Seite, schwimmt nach rechts"""
    def teile():
        d = ton(farbe, .82)
        t = [kugel((.1, .27, .17), (0, 0, 0), farbe, teile=4, wellig=.006, groesse=.2)]
        t.append(D.platte([(-.2, 0), (-.42, .16), (-.36, 0), (-.42, -.16)], .05, d, rund=.022))
        t.append(D.platte([(-.1, .12), (.07, .14), (-.03, .27)], .04, d, rund=.02))
        t.append(kugel((.03, .075, .045), (.09, -.03, -.04), d, teile=2))
        t.append(kugel(.05, (.065, .13, .05), (1, 1, 1), teile=2, glanz=.6)); t.append(kugel(.024, (.105, .145, .05), (.08, .06, .1), teile=2, glanz=.8))
        return t
    return teile

def klotz():
    kasten((.3, .3, .3), (0, 0, .15), HELL, rund=.05, wellig=.004)

def uhrturm():
    """Kleiner Uhrturm: heller Putz, Eckbalken, rotes Spitzdach, an jeder Seite ein Zifferblatt"""
    rng = random.Random(77)
    kasten((.52, .52, .1), (0, 0, .05), STEIN, rund=.03)
    kasten((.4, .4, .95), (0, 0, .57), (.96, .9, .78), rund=.03, wellig=.006)
    for sx in (-1, 1):
        for sy in (-1, 1): kasten((.055, .055, .95), (sx * .2, sy * .2, .57), HOLZ_D, rund=.014)
    walze(.37, .03, .36, (0, 0, 1.04), ROT, dreh=(0, 0, math.pi / 4), ecken=4, rund=.02)
    kugel(.05, (0, 0, 1.43), GELB, teile=2, glanz=.8)
    for a in range(4):
        w = a * math.pi / 2; n = Vector((math.cos(w), math.sin(w), 0)); q = Vector((-math.sin(w), math.cos(w), 0))
        o = n * .205 + Vector((0, 0, .78))
        walze(.155, .155, .03, o, (1, .98, .9), dreh=(0, math.pi / 2, w), ecken=24, rund=.006, wellig=0)
        reif(.155, .022, o + n * .02, HOLZ_D, dreh=(0, math.pi / 2, w))
        z = o + n * .04
        stab(z, z + Vector((0, 0, .11)), .012, (.14, .1, .1)); stab(z, z + q * .075 + Vector((0, 0, .025)), .015, (.14, .1, .1))
        kugel(.02, z, (.14, .1, .1), teile=2)
    kasten((.03, .15, .26), (.2, 0, .23), HOLZ_D, rund=.02); kasten((.15, .03, .26), (0, -.2, .23), HOLZ_D, rund=.02)
    drumherum(rng, ((.38, .32), (-.38, -.3), (.3, -.4)))

FEST = dict(korb=("s_korb", korb, 5 * C + 2 * RAND + .1, 2 * C + 2 * RAND + .1), korb_voll=("s_korb_voll", korb_voll, 5 * C + 2 * RAND + .1, 2 * C + 2 * RAND + .1), laub=("s_laub", laub, 1.5, .9), brett=("s_brett", brett, 2.3, .34), bock=("s_bock", bock, .74, 1.0),
            tisch=("s_tisch", tisch, 1.6, 1.6), teller=("s_teller", teller, .46, .46), schale=("s_schale", schale, .68, .68))
for _n in range(1, 6): FEST["zweig%d" % _n] = ("s_zweig%d" % _n, zweig(_n), .16 * _n + .2, .24)
for _n in range(1, 6): FEST["planke%d" % _n] = ("s_planke%d" % _n, brett_lang(_n), .3 * _n + .06, .28)
ZEICHEN = dict(blume0=("s_blume0", blume_gross(0), 288, 288), blume1=("s_blume1", blume_gross(1), 288, 288), blume2=("s_blume2", blume_gross(2), 288, 288), blume3=("s_blume3", blume_gross(3), 288, 288),
               stein=("s_stein", huepfstein, 288, 288), seerose=("s_seerose", seerose((1, .55, .75)), 288, 288), seerose2=("s_seerose2", seerose((1, .97, .9)), 288, 288),
               igel=("s_igel", igel, 384, 384), ballon=("s_ballon", ballon, 448, 672), buch=("s_buch", buch, 288, 288), paket=("s_paket", paket, 288, 288), glocke=("s_glocke", glocke, 288, 288))
for _n in range(6): FEST["keks%d" % _n] = ("s_keks%d" % _n, keks(_n), .68, .68)
for _n, _f in enumerate(((.98, .5, .16), (1, .8, .2), (.3, .62, .95), (.45, .8, .4))): FEST["fisch%d" % _n] = ("s_fisch%d" % _n, fisch(_f), .84, .62)
ZEICHEN["klotz"] = ("s_klotz", klotz, 288, 288)
FELDER = dict(markt=("b_markt", markt, 1.05), uhr=("b_uhr", uhrturm, 1.0))

if __name__ == "__main__":
    K.ZIEL = os.environ.get("ZIEL", "assets/roh_p0_k4/")
    os.makedirs(K.ZIEL, exist_ok=True)
    K.neu()
    was = [a for a in sys.argv[1:] if not a.startswith("--")]
    if "alle" in was: was = list(FEST) + list(ZEICHEN) + list(FELDER)
    for w in was:
        if w in FEST: festbild(*FEST[w]); print("fertig:", FEST[w][0], flush=True)
        if w in ZEICHEN: n, f, b, h = ZEICHEN[w]; bildchen(n, f, 16, b, h); print("fertig:", n, flush=True)
        if w in FELDER: n, f, m = FELDER[w]; K.feldbild(n, f, mass=m); print("fertig:", n, flush=True)
