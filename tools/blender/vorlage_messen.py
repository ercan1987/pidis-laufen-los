"""Vermisst Ercans Zeichnung von Pidi (konzept/stil/vorlage_pidi.png, erste Figur): Umriss des Körpers, Augen, Pupillen, Lichtpunkte,
Brauen als Mittellinie mit Dicke, Mund, Hand. Schreibt tools/blender/pidi_vorlage.json. Alle Maße in Pixeln der Zeichnung.
Aufruf: python tools/blender/vorlage_messen.py [pruefbild.jpg]"""
import json, sys
import numpy as np, cv2
bild = cv2.imread('konzept/stil/vorlage_pidi.png')[40:640, 40:600]            # erste Figur
h, w = bild.shape[:2]
b, g, r = [bild[:, :, i].astype(int) for i in range(3)]
hell = (r + g + b) / 3
schwarz = (hell < 70).astype(np.uint8)
weiss = ((r > 235) & (g > 235) & (b > 235)).astype(np.uint8)
# Figur = alles, was nicht zum weißen Hintergrund gehört (vom Rand her geflutet)
maske = np.zeros((h + 2, w + 2), np.uint8); flut = weiss.copy()
cv2.floodFill(flut, maske, (2, 2), 2); figur = (flut != 2).astype(np.uint8)
haut = ((r > 215) & (g > 130) & (g < 185) & (b > 95) & (b < 150)).astype(np.uint8)         # Lachs
hand = ((r > 170) & (r <= 215) & (g > 95) & (g < 145) & (b > 70) & (b < 120)).astype(np.uint8)   # dunkler
mund = ((r > 110) & (r < 175) & (g > 40) & (g < 95) & (b > 30) & (b < 90)).astype(np.uint8)
def teile(m, mind=40):
    n, lab, st, mit = cv2.connectedComponentsWithStats(m, 8)
    return [dict(i=i, x=int(st[i, 0]), y=int(st[i, 1]), b=int(st[i, 2]), h=int(st[i, 3]), n=int(st[i, 4]), mx=float(mit[i, 0]), my=float(mit[i, 1])) for i in range(1, n) if st[i, 4] >= mind], lab
sw, sl = teile(schwarz); sw.sort(key=lambda t: -t['n'])
ww, wl = teile(weiss & figur, 20); ww.sort(key=lambda t: -t['n'])

hd, hl = teile(hand, 200); hd.sort(key=lambda t: -t['n'])
md, ml = teile(mund, 60); md.sort(key=lambda t: -t['n'])
# ---- Maße sammeln
M = dict(bild=[w, h])
umriss = sw[0]; oben, unten = umriss['y'], umriss['y'] + umriss['h']          # Körper von Scheitel bis Sohle
pup = sorted([t for t in sw[1:] if 2500 < t['n'] < 6000 and t['y'] > 200], key=lambda t: t['x'])
M['pupillen'] = [[t['x'] + t['b'] / 2, t['y'] + t['h'] / 2, t['b'] / 2, t['h'] / 2] for t in pup]
aw = sorted([t for t in ww if t['n'] > 3000], key=lambda t: t['x'])
l, r_ = aw[0], aw[1]
verh = (l['b'] / 2) / (l['h'] / 2)
M['augen'] = [[l['x'] + l['b'] / 2, l['y'] + l['h'] / 2, l['b'] / 2, l['h'] / 2],
              [r_['x'] + r_['b'] - r_['h'] / 2 * verh, r_['y'] + r_['h'] / 2, r_['h'] / 2 * verh, r_['h'] / 2]]     # das hintere Auge ist links verdeckt
li = sorted([t for t in ww if 150 < t['n'] < 1500], key=lambda t: t['x'])
M['lichter'] = [[t['mx'], t['my'], t['b'] / 2, t['h'] / 2] for t in li[:2]]
m0 = md[0]; M['mund'] = [m0['x'] + m0['b'] / 2, m0['y'] - 3, m0['b'] / 2 + 4, m0['h'] + 6]            # Mitte oben, halbe Breite, Höhe (mit Rand)
M['hand'] = [hd[0]['b'], hd[0]['h'], hd[0]['mx'], hd[0]['my']]; M['hand_fern'] = [hd[1]['mx'], hd[1]['my']]
M['farben'] = dict(haut=[int(v) for v in bild[haut > 0].mean(axis=0)[::-1]], hand=[int(v) for v in bild[hand > 0].mean(axis=0)[::-1]], mund=[int(v) for v in bild[mund > 0].mean(axis=0)[::-1]])
# Brauen: dünnen Umriss wegnehmen, dicke Striche bleiben. Je Braue Mittellinie und Dicke
dick = cv2.morphologyEx(schwarz, cv2.MORPH_OPEN, cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (9, 9)))
dick[150:, :] = 0
bt, bl = teile(dick, 150); bt.sort(key=lambda t: t['x'])
M['brauen'] = []
for t in bt[:2]:
    # wieder aufdicken bis an den echten Rand, aber nur in der Nähe
    nah = cv2.dilate((bl == t['i']).astype(np.uint8), np.ones((7, 7), np.uint8)) & schwarz
    if t is bt[1]:   # die rechte Braue hängt am Umriss: rechts von ihrer Spitze abschneiden
        nah[:, t['x'] + t['b'] + 3:] = 0
    punkte = []
    xs = np.where(nah.any(axis=0))[0]
    for x in np.linspace(xs.min(), xs.max(), 9).round().astype(int):
        ys_ = np.where(nah[:, x])[0]
        if len(ys_): punkte.append([int(x), float((ys_.min() + ys_.max()) / 2), float(ys_.max() - ys_.min() + 1)])
    M['brauen'].append(punkte)
# Umriss des Körpers ohne Hände: je Zeile linker und rechter Rand
hl_, hr_ = hd[0], hd[1]
zeilen = []
for y in range(oben + 2, unten - 1, 6):
    xs = np.where(figur[y])[0]
    zeilen.append([y, int(xs.min()), int(xs.max())])
def ersetze(seite, y0, y1):
    """Rand hinter einer Hand: weich zwischen den Zeilen davor und danach"""
    davor = [z for z in zeilen if z[0] < y0][-1]; danach = [z for z in zeilen if z[0] > y1]
    danach = danach[0] if danach else None
    for z in zeilen:
        if y0 <= z[0] <= y1:
            k = (z[0] - davor[0]) / ((danach[0] if danach else unten) - davor[0])
            ziel = danach[seite] if danach else (zeilen[-1][1] + zeilen[-1][2]) / 2
            aussen = (-1 if seite == 1 else 1) * 14 * np.sin(k * np.pi)            # der Bauch wölbt sich dort noch etwas nach außen
            z[seite] = int(davor[seite] + (ziel - davor[seite]) * k ** 2.2 + aussen)
ersetze(1, hl_['y'] - 4, hl_['y'] + hl_['h'] + 4); ersetze(2, hr_['y'] - 4, hr_['y'] + hr_['h'] + 4)
# Die Spitze der rechten Braue ragt in der Zeichnung über den Kopf hinaus: Sie gehört nicht zum Umriss des Körpers
by = [q[1] for q in M['brauen'][1]]; bd = max(q[2] for q in M['brauen'][1])
y0, y1 = min(by) - bd / 2 - 6, max(by) + bd / 2 + 6
davor = [z for z in zeilen if z[0] < y0][-1]; danach = [z for z in zeilen if z[0] > y1][0]
for z in zeilen:
    if y0 <= z[0] <= y1: z[2] = int(round(davor[2] + (danach[2] - davor[2]) * (z[0] - davor[0]) / (danach[0] - davor[0])))
# Rechter Rand ab Augenhöhe: keine Delle nach innen (Ercan, 28.12.2026: „Hier bitte abrunden“). In der Zeichnung setzt dort die hintere Hand an
punkte = [(z[0], z[2]) for z in zeilen if z[0] >= 230] + [(unten, (zeilen[-1][1] + zeilen[-1][2]) / 2)]
huelle = []
for q in punkte:
    while len(huelle) >= 2 and (huelle[-1][0] - huelle[-2][0]) * (q[1] - huelle[-2][1]) - (huelle[-1][1] - huelle[-2][1]) * (q[0] - huelle[-2][0]) >= 0: huelle.pop()
    huelle.append(q)
for z in zeilen:
    if z[0] >= 230: z[2] = int(round(np.interp(z[0], [q[0] for q in huelle], [q[1] for q in huelle])))
# Faust genau wie gezeichnet: Umriss der vorderen Hand (mit ihrem Strich) und die Falte am rechten Ende
hm = (hl == hd[0]['i']).astype(np.uint8)
hm = cv2.morphologyEx(cv2.dilate(hm, np.ones((9, 9), np.uint8)), cv2.MORPH_CLOSE, np.ones((9, 9), np.uint8))
hm = cv2.erode(hm, np.ones((3, 3), np.uint8))
kontur = max(cv2.findContours(hm, cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_NONE)[0], key=cv2.contourArea)[:, 0, :]
schritt = max(1, len(kontur) // 56)
M['hand_umriss'] = [[int(q[0]), int(q[1])] for q in kontur[::schritt]]
kx, ky, kb, kh = cv2.boundingRect(kontur); M['hand'] = [kb, kh, kx + kb / 2, ky + kh / 2]
innen = cv2.erode(hm, np.ones((15, 15), np.uint8)) & schwarz            # Strich im Inneren der Hand: die Falte
ft, fl = teile(innen, 12); ft.sort(key=lambda t: -t['n'])
M['hand_falte'] = []
if ft:
    fy, fx = np.where(fl == ft[0]['i'])
    for y in np.linspace(fy.min(), fy.max(), 6).round().astype(int):
        xs = fx[fy == y]
        if len(xs): M['hand_falte'].append([float(xs.mean()), int(y)])
M['hand_fern_rand'] = [hd[1]['x'] + hd[1]['b'], hd[1]['y'] + hd[1]['h'] / 2]      # hintere Hand: rechter Rand und Höhe ihrer Mitte
M['umriss'] = zeilen; M['oben'], M['unten'] = oben, unten
json.dump(M, open('tools/blender/pidi_vorlage.json', 'w'), indent=1)
for k in ('augen', 'pupillen', 'lichter', 'mund', 'hand', 'hand_fern', 'farben'): print(k, M[k])
for bqs in M['brauen']: print('braue', [[q[0], round(q[1]), round(q[2])] for q in bqs])
print('umriss', oben, unten, [z for z in zeilen[::8]])
if len(sys.argv) > 1:     # Prüfbild: Gemessenes über die Zeichnung gelegt
    pr = bild.copy()
    for z in zeilen: cv2.circle(pr, (z[1], z[0]), 2, (255, 0, 0), -1); cv2.circle(pr, (z[2], z[0]), 2, (255, 0, 0), -1)
    for a in M['augen']: cv2.ellipse(pr, (int(a[0]), int(a[1])), (int(a[2]), int(a[3])), 0, 0, 360, (0, 200, 0), 2)
    for a in M['pupillen']: cv2.ellipse(pr, (int(a[0]), int(a[1])), (int(a[2]), int(a[3])), 0, 0, 360, (0, 255, 255), 2)
    cv2.polylines(pr, [np.array(M['hand_umriss'], np.int32)], True, (255, 0, 255), 2)
    for q in M['hand_falte']: cv2.circle(pr, (int(q[0]), int(q[1])), 3, (0, 255, 0), -1)
    for bqs in M['brauen']:
        for q in bqs: cv2.line(pr, (q[0], int(q[1] - q[2] / 2)), (q[0], int(q[1] + q[2] / 2)), (0, 0, 255), 2)
    cv2.imwrite(sys.argv[1], pr)
