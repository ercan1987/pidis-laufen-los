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
z.text((40, y), 'Messlatte 3: Pidi nach der Vorlage', font=T(58), fill=tinte); y += 90
def kachel(x, y, b, h, titel, farbe=gras):
    z.rounded_rectangle((x, y, x + b, y + h), 36, fill=farbe)
    z.text((x + 24, y + 14), titel, font=T(34), fill=weiss, stroke_width=4, stroke_fill=(60, 110, 30, 255) if farbe == gras else (150, 120, 80, 255))
def lade(n, mass):
    b = Image.open(R + n + '.png').convert('RGBA'); return b.resize((int(b.width * mass), int(b.height * mass)), Image.LANCZOS)
blatt = Image.open('konzept/stil/blatt_a.jpg').convert('RGBA')
kb = (B - 100) // 2
# 1. Pidi: beide Vorlagen und das Modell
kachel(40, y, B - 80, 520, 'Vorlagen: Knet-Blatt und Ercans Zeichnung', (250, 248, 242, 255))
v = blatt.crop((24, 112, 440, 336)); v = v.resize((int(v.width * 420 / v.height), 420), Image.LANCZOS); bild.alpha_composite(v, (70, y + 80))
o = Image.open('konzept/stil/vorlage_pidi.png').convert('RGBA').crop((60, 60, 580, 620)); o = o.resize((int(o.width * 400 / o.height), 400), Image.LANCZOS); bild.alpha_composite(o, (900, y + 95))
y += 540
kachel(40, y, B - 80, 470, 'Neu: Pidi in Knete, ohne Beine')
for i, n in enumerate(('pidi_v_a0', 'pidi_v_a4', 'pidi_v_trag', 'pidi_h_a1')):
    bild.alpha_composite(lade('pidi_schatten', 1.0), (60 + i * 325, y + 80)); bild.alpha_composite(lade(n, 1.0), (60 + i * 325, y + 80))
y += 490
# 2. Haltungen
kachel(40, y, B - 80, 330, 'Haltungen: Arme, Blinzeln, Blick')
for i, n in enumerate(('pidi_v_a1', 'pidi_v_a2', 'pidi_v_a3', 'pidi_v_zu1', 'pidi_v_zu2', 'pidi_v_l', 'pidi_v_r')):
    bild.alpha_composite(lade('pidi_schatten', .6), (50 + i * 186, y + 78)); bild.alpha_composite(lade(n, .6), (50 + i * 186, y + 78))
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
