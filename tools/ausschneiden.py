"""Schneidet Figuren, Rakete, Kanone, Baum und Berg aus Ercans Originalbildern (privates Repo pidis-world) aus.
Aufruf: python tools/ausschneiden.py PFAD_ZU_PIDIS_WORLD"""
import sys, cv2, numpy as np
from scipy import ndimage as nd

Q = sys.argv[1]
G, K, Z = Q + "/unity/Assets/Grafik/", Q + "/docs/konzept/final/", "assets/bilder/"

def beschneiden(i, rand=4):
    ys, xs = np.where(i[..., 3] > 8)
    i = i[ys.min():ys.max() + 1, xs.min():xs.max() + 1]
    return cv2.copyMakeBorder(i, rand, rand, rand, rand, cv2.BORDER_CONSTANT, value=(0, 0, 0, 0))

def speichern(name, i, hoehe):
    i = beschneiden(i).astype(np.float32)
    a = i[..., 3:] / 255
    f = hoehe / i.shape[0]
    n = cv2.resize(np.dstack([i[..., :3] * a, i[..., 3]]), None, fx=f, fy=f, interpolation=cv2.INTER_AREA)
    n[..., :3] = np.where(n[..., 3:] > 0, n[..., :3] / np.maximum(n[..., 3:] / 255, 1e-3), 0)
    cv2.imwrite(Z + name + ".png", np.clip(n, 0, 255).astype(np.uint8))
    print(name, n.shape)

def aus_umriss(bild, dunkel=70):
    """Alles, was von außen nicht erreichbar ist, wenn die schwarze Kontur als Zaun gilt."""
    grau = bild[..., :3].max(2)
    zaun = nd.binary_dilation(grau < dunkel, iterations=1)
    lab, _ = nd.label(~zaun)
    aussen = np.isin(lab, np.unique(np.r_[lab[0], lab[-1], lab[:, 0], lab[:, -1]])[1:] if lab[0, 0] == 0 else np.unique(np.r_[lab[0], lab[-1], lab[:, 0], lab[:, -1]]))
    aussen &= lab > 0
    innen = ~nd.binary_dilation(aussen, iterations=2)
    lab, n = nd.label(nd.binary_opening(innen, iterations=3))
    groesste = 1 + np.argmax(nd.sum(np.ones_like(lab), lab, range(1, n + 1)))
    m = nd.binary_fill_holes(nd.binary_dilation(lab == groesste, iterations=1))
    a = cv2.GaussianBlur((m * 255).astype(np.uint8), (0, 0), .8)
    return np.dstack([bild[..., :3], a])

if __name__ == "__main__":
    t = cv2.imread(G + "Titelbild.png", -1)
    speichern("pidi", aus_umriss(t[1760:2120, 1150:1490]), 200)
    speichern("pidi_helm", aus_umriss(t[1325:1645, 660:930]), 200)
    speichern("pidi_all", cv2.imread(G + "Pidis.png", -1), 260)
    k = cv2.imread(G + "GebaeudeTiles2.png", -1)
    speichern("rakete", k[0:258, 0:210], 252)
    def gruen_weg(b):
        i = b[..., :3].astype(int)
        weg = np.abs(i - i[5, 5]).sum(2) < 40
        a = nd.binary_erosion(~weg, iterations=2)
        return np.dstack([b[..., :3], cv2.GaussianBlur((a * 255).astype(np.uint8), (0, 0), 1)])
    speichern("rakete", gruen_weg(cv2.imread(K + "Gebaeude_Rakete.png", -1)), 520)
    speichern("kanone", gruen_weg(cv2.imread(K + "Gebaeude_Generator.png", -1)), 300)
    c = cv2.imread(K + "4_Baum_Berg.png", -1)
    if c.shape[2] == 4:
        al = c[..., 3:] / 255.; c = (c[..., :3] * al + 255 * (1 - al)).astype(np.uint8)
    def toenen(b, tief, hell):
        g = cv2.cvtColor(b[..., :3], cv2.COLOR_BGR2GRAY).astype(np.float32)
        x = np.clip((g - 130) / 100, 0, 1)[..., None]
        farbe = np.array(tief) * (1 - x) + np.array(hell) * x
        farbe *= np.clip(g / 130, 0, 1)[..., None]
        return np.dstack([farbe, b[..., 3]])
    def nicht_weiss(b):
        m = nd.binary_opening(b[..., :3].min(2) < 243, iterations=2)
        lab, n = nd.label(nd.binary_fill_holes(m))
        m = lab == 1 + np.argmax(nd.sum(m, lab, range(1, n + 1)))
        return np.dstack([b[..., :3], cv2.GaussianBlur((m * 255).astype(np.uint8), (0, 0), 1)])
    baum = nicht_weiss(c[400:1980, 350:1480])
    krone = toenen(baum, (52, 112, 34), (104, 200, 92)); stamm = toenen(baum, (36, 60, 94), (76, 122, 166))
    # Der Stamm ist die Fläche unterhalb der gezeichneten Kronenkante
    zaun = nd.binary_dilation(cv2.cvtColor(baum[..., :3], cv2.COLOR_BGR2GRAY) < 125, iterations=2)
    lab, _ = nd.label(~zaun & (baum[..., 3] > 128))
    ids = np.unique(lab[1300:, 330:820]); teil = nd.binary_dilation(np.isin(lab, ids[ids > 0]), iterations=3)
    teil[:1180] = False
    speichern("baum", np.where(teil[..., None], stamm, krone), 420)
    speichern("berg", toenen(aus_umriss(c[550:1980, 1730:3220], 110), (82, 124, 168), (150, 190, 222)), 620)
    l = cv2.imread(K + "Logo.png", -1); speichern("logo", l, 560)
