"""Findet die einzelnen Gegenstände auf einem Konzeptblatt (heller Grund) und malt ein Prüfbild mit Nummern.
Aufruf: python tools/knete_teile.py BLATT.png PRUEFBILD.jpg  -> gibt die Kästen als Liste aus"""
import sys, cv2, numpy as np

def maske(bild):
    lab = cv2.cvtColor(bild, cv2.COLOR_BGR2LAB).astype(np.float32)
    rand = np.concatenate([lab[:12].reshape(-1, 3), lab[-12:].reshape(-1, 3), lab[:, :12].reshape(-1, 3), lab[:, -12:].reshape(-1, 3)])
    grund = np.median(rand, axis=0)
    d = np.sqrt(((lab - grund) ** 2 * np.array([1.0, 2.0, 2.0])).sum(axis=2))
    return (d > 11).astype(np.uint8)

def kaesten(bild, kleb=13, mindest=900):
    m = maske(bild)
    dick = cv2.dilate(m, cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (kleb, kleb)))
    n, marken, werte, _ = cv2.connectedComponentsWithStats(dick, 8)
    l = []
    for i in range(1, n):
        x, y, b, h, f = werte[i]
        if f >= mindest: l.append([int(x), int(y), int(b), int(h)])
    # Reihen: nach der Mitte in y gruppieren
    l.sort(key=lambda k: k[1] + k[3])
    reihen = []
    for k in l:
        fuss = k[1] + k[3]
        if reihen and abs(reihen[-1][0] - fuss) < 110: reihen[-1][1].append(k); reihen[-1][0] = max(reihen[-1][0], fuss)
        else: reihen.append([fuss, [k]])
    aus = []
    for _, r in reihen: aus += sorted(r, key=lambda k: k[0])
    return aus

if __name__ == "__main__":
    bild = cv2.imread(sys.argv[1])
    k = kaesten(bild)
    pruef = bild.copy()
    for i, (x, y, b, h) in enumerate(k):
        cv2.rectangle(pruef, (x, y), (x + b, y + h), (0, 0, 255), 3)
        cv2.putText(pruef, str(i), (x + 4, y + 30), cv2.FONT_HERSHEY_SIMPLEX, 1.1, (255, 0, 0), 3)
    cv2.imwrite(sys.argv[2], cv2.resize(pruef, None, fx=.6, fy=.6, interpolation=cv2.INTER_AREA), [cv2.IMWRITE_JPEG_QUALITY, 70])
    print(len(k), k)
