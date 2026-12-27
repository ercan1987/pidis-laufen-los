"""Messlatte 2 als ein Bild: Vorlage aus dem Concept Art gegen Modell, Einzelheiten, Pidi-Haltungen, im Spiel"""
import json, sys
from PIL import Image, ImageDraw, ImageFont
R = 'assets/roh_k4/'
T = lambda g: ImageFont.truetype('/tmp/ml/titel.ttf', g)
N = lambda g: ImageFont.truetype('/tmp/ml/text.ttf', g)
gras, creme, tinte, braun, weiss = (153, 201, 74, 255), (255, 243, 214, 255), (42, 26, 46, 255), (122, 90, 58, 255), (255, 255, 255, 255)
B = 1400
bild = Image.new('RGBA', (B, 6000), creme); z = ImageDraw.Draw(bild)
y = 30
z.text((40, y), 'Pidi nach Ercans Zeichnung', font=T(58), fill=tinte); y += 90
def kachel(x, y, b, h, titel, farbe=gras):
    z.rounded_rectangle((x, y, x + b, y + h), 36, fill=farbe)
    z.text((x + 24, y + 14), titel, font=T(34), fill=weiss, stroke_width=4, stroke_fill=(60, 110, 30, 255) if farbe == gras else (150, 120, 80, 255))
def lade(n, mass):
    b = Image.open(R + n + '.png').convert('RGBA'); return b.resize((int(b.width * mass), int(b.height * mass)), Image.LANCZOS)
blatt = Image.open('konzept/stil/blatt_a.jpg').convert('RGBA')
kb = (B - 100) // 2
# 1. Pidi: Ercans Zeichnung, das Modell, und die Zeichnung über das Modell gelegt
import math
PM = json.load(open('assets/bilder/pidi_k4.json')); PV = json.load(open('tools/blender/pidi_vorlage.json'))
def pidi_ganz(name, mass=1.0, haende=True, hinten=False):
    """Körper mit Schatten und schwebenden Fäusten, Standpunkt bei (160 | 344) mal mass"""
    f = Image.new('RGBA', (320, 384), (0, 0, 0, 0)); f.alpha_composite(lade('pidi_schatten', 1.0))
    hand = lade('pidi_hand_h' if hinten else 'pidi_hand_v', 1.0)
    def h(ort, gr, spiegel=False):
        q = hand.resize((int(hand.width * gr), int(hand.height * gr)), Image.LANCZOS)
        if spiegel: q = q.transpose(Image.FLIP_LEFT_RIGHT)
        f.alpha_composite(q, (int(160 + ort[0] * 4 - q.width / 2), int(344 + ort[1] * 4 - q.height / 2)))
    nah, fern = (PM['nah'][0], PM['nah'][1]), (PM['fern'][0], PM['fern'][1])
    if hinten: nah = (-PM['fern'][0] - 1, PM['fern'][1])
    if haende and hinten: h(nah, .92, True)
    if haende: h(fern, .92)
    f.alpha_composite(lade(name, 1.0))
    if haende and not hinten: h(nah, 1.0)
    return f.resize((int(320 * mass), int(384 * mass)), Image.LANCZOS)
kz = PV['unten'] - PV['oben']; ks = .6 * math.sin(math.radians(76)) / kz * 256 * math.sqrt(2)      # Pixel der Zeichnung in Bildpixel
vx0 = sum((q[1] + q[2]) / 2 for q in PV['umriss'][-12:-2]) / 10
zeichnung = Image.open('konzept/stil/vorlage_pidi.png').convert('RGBA').crop((40, 40, 600, 640))
dritt = (B - 120) // 3
for i, titel in enumerate(('Ercans Zeichnung', 'Neu: in Knete', 'Übereinandergelegt')):
    kachel(40 + i * (dritt + 20), y, dritt, 560, titel, (250, 248, 242, 255) if i == 0 else gras)
m = 1.55
zg = zeichnung.resize((int(zeichnung.width * ks * m), int(zeichnung.height * ks * m)), Image.LANCZOS)
def stand(i): return 40 + i * (dritt + 20) + dritt // 2 - 6, y + 500
sx, sy = stand(0); bild.alpha_composite(zg, (int(sx - vx0 * ks * m), int(sy - PV['unten'] * ks * m)))
sx, sy = stand(1); bild.alpha_composite(pidi_ganz('pidi_v', m), (int(sx - 160 * m), int(sy - 344 * m)))
sx, sy = stand(2); bild.alpha_composite(pidi_ganz('pidi_v', m), (int(sx - 160 * m), int(sy - 344 * m)))
halb = zg.copy(); halb.putalpha(halb.getchannel('A').point(lambda v_: int(v_ * .5))); bild.alpha_composite(halb, (int(sx - vx0 * ks * m), int(sy - PV['unten'] * ks * m)))
y += 580
# 2. Haltungen
kachel(40, y, B - 80, 330, 'Blinzeln, Blick und von hinten: dieselbe Form')
for i, (n, hi) in enumerate((('pidi_v_zu1', 0), ('pidi_v_zu2', 0), ('pidi_v_l', 0), ('pidi_v_r', 0), ('pidi_v_hoch', 0), ('pidi_h', 1))):
    bild.alpha_composite(pidi_ganz(n, .62, hinten=bool(hi)), (60 + i * 215, y + 76))
y += 350
# 3. Haus groß
kachel(40, y, B - 80, 960, 'Haus: Fachwerk, Läden, Blumenkästen, Laterne, Moos, Rauch')
h = lade('b_haus1', 1.25); bild.alpha_composite(h, (40 + (B - 80) // 2 - int(430 * 1.25), y + 935 - int(960 * 1.25)))
y += 980
# 4. Baum und Kapsel
kachel(40, y, kb, 760, 'Apfelbaum'); kachel(60 + kb, y, kb, 760, 'Landekapsel')
t = lade('n_apfelbaum', .85); bild.alpha_composite(t.crop((0, 0, min(t.width, 100 + kb - 40), t.height)), (40 + kb // 2 - int(400 * .85), y + 740 - int(950 * .85)))
k = lade('b_landeplatz', .85); bild.alpha_composite(k.crop((0, 0, min(k.width, 100 + kb - 40), k.height)), (60 + kb + kb // 2 - int(390 * .85), y + 740 - int(930 * .85)))
y += 780
# 5. Im Spiel
for datei, name in (('/tmp/k4/neu5.jpg', 'Im Spiel (Bildschirm wie am Mac)'),):
    s_ = Image.open(datei).convert('RGBA').crop((1240, 300, 2860, 1250)); s_ = s_.resize((B - 80, int(s_.height * (B - 80) / s_.width)), Image.LANCZOS)
    maske = Image.new('L', s_.size, 0); ImageDraw.Draw(maske).rounded_rectangle((0, 0, s_.width, s_.height), 36, fill=255)
    bild.paste(s_, (40, y), maske)
    z.text((64, y + 14), name, font=T(34), fill=weiss, stroke_width=4, stroke_fill=(60, 110, 30, 255))
    y += s_.height + 20
bild.crop((0, 0, B, y + 10)).convert('RGB').save(sys.argv[1], quality=90); print(sys.argv[1], (B, y + 10))
