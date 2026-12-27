"""Schneidet die Knetwelt-Bilder aus den Konzeptblättern aus und legt sie als Spielbilder nach assets/roh_knete/.
Aufruf aus dem Hauptordner: python tools/knete.py   (danach: python tools/atlas.py assets/roh_knete assets/bilder/atlas_knete)
Jeder Eintrag: Name im Spiel -> (Blatt, Nummer des Gegenstands, Art, Zielmaß)
Art: "feld" = Bild 192 x 256, Feldmitte bei (96 | 200), Maß = Breite, dazu wie tief die Unterkante unter der Feldmitte liegt
     "ding" = Zeichen 72 x 72, "figur" = eng zugeschnitten mit Höhe 200"""
import sys, os, cv2, numpy as np
sys.path.insert(0, os.path.dirname(__file__))
import knete_teile as kt

BLATT = {"a": "konzept/stil/knete/blatt_a.png", "b": "konzept/stil/knete/bausatz_2.png"}
ZIEL = "assets/roh_knete/"
TEILE = {
    # Blatt A: Pidi, Gebäude, Natur, Waren
    "pidi": ("a", 1, "figur", 200), "pidi_helm": ("a", 1, "figur", 200), "pidi_all": ("a", 5, "figur", 260),
    "b_landeplatz": ("a", 6, "feld", 116, 30), "b_saege": ("a", 7, "feld", 132, 34), "b_sammler": ("a", 8, "feld", 126, 32),
    "b_lager": ("a", 9, "feld", 132, 34), "b_back": ("a", 10, "feld", 128, 34),
    "n_tanne": ("a", 13, "feld", 104, 14), "n_fels": ("a", 14, "feld", 112, 22), "n_teich": ("a", 16, "feld", 132, 30),
    "d_apfel": ("a", 18, "ding", 62), "d_beere": ("a", 19, "ding", 64), "d_blume": ("a", 20, "ding", 62), "d_stamm": ("a", 21, "ding", 68),
    "d_stein": ("a", 22, "ding", 60), "d_wasser": ("a", 23, "ding", 62), "d_brett": ("a", 24, "ding", 68), "d_saft": ("a", 25, "ding", 64),
    "d_kuchen": ("a", 26, "ding", 64), "stern": ("a", 27, "ding", 68), "z_hammer": ("a", 28, "ding", 64),
    # Bausatz 2: Häuser, Hütten, Natur ohne Früchte, Schmuck
    "b_haus1": ("b", 0, "feld", 118, 32), "b_haus2": ("b", 1, "feld", 126, 34), "b_haus3": ("b", 2, "feld", 126, 34), "b_baustelle": ("b", 3, "feld", 126, 34),
    "b_holz": ("b", 4, "feld", 126, 32), "b_stein": ("b", 5, "feld", 126, 32), "b_brunnen": ("b", 6, "feld", 104, 26), "b_saft": ("b", 7, "feld", 128, 34),
    "n_apfelbaum": ("b", 8, "feld", 132, 12), "n_busch": ("b", 9, "feld", 108, 20), "n_wiese": ("b", 10, "feld", 104, 22), "weg": ("b", 11, "weg", 152),
    "n_geschenk": ("b", 12, "feld", 66, 18), "b_bank": ("b", 13, "feld", 92, 22), "b_laterne": ("b", 14, "feld", 40, 8), "b_beet": ("b", 15, "feld", 108, 28),
}

def schneide(bild, kasten, rand=10, hell=False):
    """Gegenstand mit weichem Rand ausschneiden: GrabCut zwischen sicherem Vordergrund und Bildrand"""
    x, y, b, h = kasten
    x0, y0 = max(0, x - rand), max(0, y - rand)
    stueck = bild[y0:min(bild.shape[0], y + h + rand), x0:min(bild.shape[1], x + b + rand)].copy()
    lab = cv2.cvtColor(stueck, cv2.COLOR_BGR2LAB).astype(np.float32)
    kante = np.concatenate([lab[:4].reshape(-1, 3), lab[-4:].reshape(-1, 3), lab[:, :4].reshape(-1, 3), lab[:, -4:].reshape(-1, 3)])
    d = np.sqrt(((lab - np.median(kante, axis=0)) ** 2 * np.array([1.0, 2.0, 2.0])).sum(axis=2))
    m = np.full(d.shape, cv2.GC_PR_BGD, np.uint8)
    m[d > 9] = cv2.GC_PR_FGD
    m[d > 26] = cv2.GC_FGD
    m[:3] = cv2.GC_BGD; m[-3:] = cv2.GC_BGD; m[:, :3] = cv2.GC_BGD; m[:, -3:] = cv2.GC_BGD
    cv2.grabCut(stueck, m, None, np.zeros((1, 65), np.float64), np.zeros((1, 65), np.float64), 4, cv2.GC_INIT_WITH_MASK)
    vorn = ((m == cv2.GC_FGD) | (m == cv2.GC_PR_FGD)).astype(np.uint8)
    # Löcher im Inneren füllen (helle Flächen wie die weiße Kapsel), kleine Krümel entfernen
    zu = cv2.morphologyEx(vorn, cv2.MORPH_CLOSE, cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (5, 5)))
    flut = zu.copy(); h2, w2 = flut.shape
    rahmen = np.zeros((h2 + 2, w2 + 2), np.uint8)
    cv2.floodFill(flut, rahmen, (0, 0), 2)
    voll = (flut != 2).astype(np.uint8)
    n, marken, werte, _ = cv2.connectedComponentsWithStats(voll, 8)
    gross = max(werte[1:, 4]) if n > 1 else 0
    for i in range(1, n):
        if werte[i, 4] < gross * .02: voll[marken == i] = 0
    alpha = cv2.GaussianBlur(voll.astype(np.float32), (0, 0), 1.1)
    alpha = np.clip((alpha - .35) / .45, 0, 1)
    # Der Schatten vom Blatt (grau auf hellem Grund) wird zu einem weichen dunklen Schatten: farblos, heller als der Gegenstand,
    # unten gelegen und vom Rand aus erreichbar. Sonst läge um jedes Bild ein heller Hof auf der Wiese.
    # Graue Gegenstände (Felsen, Brunnen, Kapsel) vorsichtig behandeln, sonst verschwinden ihre Steine
    grund = np.median(kante, axis=0)
    grundL = float(grund[0])
    bunt = np.sqrt((lab[:, :, 1] - grund[1]) ** 2 + (lab[:, :, 2] - grund[2]) ** 2)
    ys, xs = np.where(voll > 0)
    blass = ((bunt < 7) & (lab[:, :, 0] > (205 if hell else 150)) & (voll > 0)).astype(np.uint8)
    blass[:int(ys.min() + (ys.max() - ys.min()) * (.6 if hell else .45))] = 0
    aussen = cv2.dilate((voll == 0).astype(np.uint8), np.ones((3, 3), np.uint8))
    keim = (blass & aussen).astype(np.uint8)
    for _ in range(80):
        neu = cv2.dilate(keim, np.ones((3, 3), np.uint8)) & blass
        if (neu == keim).all(): break
        keim = neu
    schatten = keim.astype(bool)
    farbe = stueck.copy()
    staerke = np.clip((grundL - lab[:, :, 0]) / 150.0, 0, .45)
    alpha = np.where(schatten, np.minimum(alpha, cv2.GaussianBlur(staerke.astype(np.float32), (0, 0), 1.2)), alpha)
    farbe[schatten] = (22, 46, 14)
    ys, xs = np.where(alpha > .12)
    aus = np.dstack([farbe, (alpha * 255).astype(np.uint8)])
    return aus[ys.min():ys.max() + 1, xs.min():xs.max() + 1]

def lege(teil, art, mass, tief=0):
    h, b = teil.shape[:2]
    if art == "figur":
        k = mass / h
        return cv2.resize(teil, (max(1, round(b * k)), mass), interpolation=cv2.INTER_AREA)
    if art == "ding":
        k = mass / max(h, b)
        klein = cv2.resize(teil, (max(1, round(b * k)), max(1, round(h * k))), interpolation=cv2.INTER_AREA)
        blatt = np.zeros((72, 72, 4), np.uint8)
        y, x = (72 - klein.shape[0]) // 2, (72 - klein.shape[1]) // 2
        blatt[y:y + klein.shape[0], x:x + klein.shape[1]] = klein
        return blatt
    if art == "weg":
        # flaches Wegstück: genau auf die Raute 152 x 88 strecken
        return cv2.resize(teil, (152, 88), interpolation=cv2.INTER_AREA)
    k = mass / b
    klein = cv2.resize(teil, (mass, max(1, round(h * k))), interpolation=cv2.INTER_AREA)
    blatt = np.zeros((256, 192, 4), np.uint8)
    unten = 200 + tief
    oben = unten - klein.shape[0]
    if oben < 0:
        klein = klein[-oben:]; oben = 0
    x = 96 - klein.shape[1] // 2
    blatt[oben:oben + klein.shape[0], x:x + klein.shape[1]] = klein
    return blatt

if __name__ == "__main__":
    os.makedirs(ZIEL, exist_ok=True)
    open(ZIEL + ".gdignore", "w").close()
    blaetter, kaesten = {}, {}
    for k, pfad in BLATT.items():
        if not os.path.exists(pfad): continue
        blaetter[k] = cv2.imread(pfad)
        kaesten[k] = kt.kaesten(blaetter[k], kleb=7, mindest=1500)
        print(k, len(kaesten[k]), "Gegenstände")
    for name, e in TEILE.items():
        if e[0] not in blaetter: continue
        teil = schneide(blaetter[e[0]], kaesten[e[0]][e[1]], hell=name in ("b_landeplatz", "pidi_all", "n_fels", "b_brunnen", "b_stein", "b_laterne", "b_baustelle", "n_teich", "d_stein", "z_hammer", "b_saege", "b_haus1", "b_haus2", "b_haus3"))
        cv2.imwrite(ZIEL + name + ".png", lege(teil, *e[2:]))
    print(len(os.listdir(ZIEL)) - 1, "Bilder in", ZIEL)
