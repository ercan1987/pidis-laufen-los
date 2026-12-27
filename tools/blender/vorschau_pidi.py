"""Vorschau der Pidi-Bewegung, gerechnet wie im Spiel (Insel._male_pidi_k4, pidi_form): stufenlos, 33 Bilder je Sekunde"""
import json, math, os, subprocess, sys
from PIL import Image, ImageDraw, ImageFont
R = 'assets/roh_k4/'
M = json.load(open('assets/bilder/pidi_k4.json'))
F = ImageFont.truetype('/tmp/ml/titel.ttf', 30)
bilder = {}
def b(n):
    if n not in bilder: bilder[n] = Image.open(R + n + '.png').convert('RGBA')
    return bilder[n]
def form(t, schwung, trag):
    BODEN = .28
    ph = (t / (.5 if trag else .46)) % 1.0
    hoch, s, neig = 0.0, 1.0, 0.0
    if ph < BODEN:
        k = ph / BODEN; s = 1.15 - .42 * math.sin(k * math.pi); kk = k * k * (3 - 2 * k); neig = -.07 + .14 * kk
    else:
        u = (ph - BODEN) / (1 - BODEN); hoch = 4 * u * (1 - u); s = 1 + .15 * abs(1 - 2 * u); neig = .07 * (1 - 2 * u)
    return hoch, (1 + .022 * math.sin(t * 2.3)) * (1 - schwung) + s * schwung, .025 * math.sin(t * 1.1) * (1 - schwung) + neig * schwung
K = 3.0                      # Vergrößerung gegenüber dem Spiel (1 Spielpunkt = 3 Pixel)
SX, SY = M['stand']; BW, BH = M['bild']
def setze(ziel, bild, fx, fy, sx, sy, dreh, alpha=1.0):
    """Bild mit Standpunkt auf (fx | fy), um den Standpunkt gestreckt und gedreht"""
    w, h = max(1, int(BW * K * abs(sx))), max(1, int(BH * K * sy))
    q = bild.resize((w, h), Image.LANCZOS)
    if sx < 0: q = q.transpose(Image.FLIP_LEFT_RIGHT)
    ax = (SX * K * abs(sx)) if sx > 0 else w - SX * K * abs(sx); ay = SY * K * sy
    gross = Image.new('RGBA', (w * 2, h * 2), (0, 0, 0, 0)); gross.alpha_composite(q, (w // 2, h // 2))
    gross = gross.rotate(-math.degrees(dreh), resample=Image.BICUBIC, center=(w // 2 + ax, h // 2 + ay))
    if alpha < 1: gross.putalpha(gross.getchannel('A').point(lambda v: int(v * alpha)))
    ziel.alpha_composite(gross, (int(fx - w // 2 - ax), int(fy - h // 2 - ay)))
apfel = Image.open(R + 'd_apfel.png').convert('RGBA').resize((int(22 * K), int(22 * K)), Image.LANCZOS)
ZB, ZH, KOPF = 300, 360, 50
FPS, DAUER = 100 / 3, 4.6
spalten = (('Steht', 0, False, 'v', 0.0), ('Hüpft', 1, False, 'v', .1), ('Von hinten', 1, False, 'h', .25), ('Trägt', 1, True, 'v', .05))
os.makedirs('/tmp/ml/g', exist_ok=True)
n_bilder = int(DAUER * FPS)
for i in range(n_bilder):
    zeit = i / FPS
    bild = Image.new('RGBA', (ZB * 4, KOPF + ZH), (153, 201, 74, 255)); z = ImageDraw.Draw(bild)
    z.rectangle((0, 0, ZB * 4, KOPF), fill=(255, 243, 214, 255))
    for sp, (name, schwung, trag, seite, versatz) in enumerate(spalten):
        w = z.textlength(name, font=F); z.text((sp * ZB + (ZB - w) / 2, 6), name, font=F, fill=(42, 26, 46, 255))
        t = zeit + versatz
        hoch, s, neig = form(t, schwung, trag)
        hub = 9 if trag else 15
        sprung = hoch * hub * schwung * K
        nach = form(t - .085, schwung, trag)[0] * hub * schwung * 1.25 * K
        n = 'pidi_h' if seite == 'h' else 'pidi_v'
        if seite == 'v':
            if trag: n = 'pidi_v_hoch'
            elif schwung < .05:
                tb = t % 3.1; tg = t % 7.3
                if tb < .05 or .11 <= tb < .16: n = 'pidi_v_zu1'
                elif tb < .11: n = 'pidi_v_zu2'
                elif 1.2 < tg < 2.0: n = 'pidi_v_l'
                elif 3.6 < tg < 4.3: n = 'pidi_v_r'
        fx, fy = sp * ZB + ZB / 2 - 10, KOPF + ZH - 50
        setze(bild, b('pidi_schatten'), fx + sprung * .55, fy - sprung * .2, 1 - .2 * hoch * schwung, 1 - .2 * hoch * schwung, 0, 1 - .35 * hoch * schwung)
        schweb = math.sin(t * 2.3) * 1.3 * (1 - schwung); pendel = math.sin(t * math.tau / (.5 if trag else .46)) * 2.5 * schwung
        nah = ((M['nah'][0] + pendel) * K, (M['nah'][1] + schweb) * K - nach); fern = ((M['fern'][0] - pendel) * K, (M['fern'][1] - schweb) * K - nach)
        if seite == 'h': nah = ((-M['fern'][0] - 1) * K, (M['fern'][1] + schweb) * K - nach); fern = (M['fern'][0] * K, (M['fern'][1] - schweb) * K - nach)
        kopf = M['kopf'] * s * K + sprung
        if trag: nah = (-13 * K, -kopf - 5 * K); fern = (13 * K, -kopf - 7 * K)
        hand = b('pidi_hand_h' if seite == 'h' else 'pidi_hand_v')
        def male_hand(ort, gr, spiegel=False):
            g = int(M['hand'] * K * gr); q = hand.resize((g, g), Image.LANCZOS)
            if spiegel: q = q.transpose(Image.FLIP_LEFT_RIGHT)
            bild.alpha_composite(q, (int(fx + ort[0] - g / 2), int(fy + ort[1] - g / 2)))
        if seite == 'h': male_hand(nah, .92, True)
        male_hand(fern, .92)
        setze(bild, b(n), fx, fy - sprung, 1 / math.sqrt(s), s, neig)
        if trag:
            for k in range(3):
                wack = math.sin(t * 9 - k * .7) * .9 * (k + 1) * K
                bild.alpha_composite(apfel, (int(fx - 11 * K + wack), int(fy - kopf - 19 * K - k * 13 * K)))
        if seite == 'v': male_hand(nah, 1.0)
    bild.convert('RGB').save('/tmp/ml/g/%03d.png' % i)
aus = sys.argv[1]
subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', '-framerate', '100/3', '-i', '/tmp/ml/g/%03d.png', '-filter_complex', '[0:v]scale=900:-1:flags=lanczos,split[a][b];[a]palettegen=max_colors=160[p];[b][p]paletteuse=dither=bayer:bayer_scale=5', '-loop', '0', aus], check=True)
print(aus, os.path.getsize(aus) // 1024, 'KB', n_bilder, 'Bilder')
