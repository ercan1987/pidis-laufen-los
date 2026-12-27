"""Erzeugt alle Klänge und die Musik (nichts davon ist aufgenommen oder gekauft)."""
import numpy as np, subprocess, wave, os
HZ = 32000; Z = "assets/klang/"; R = np.random.default_rng(7)
def zeit(l): return np.arange(int(HZ * l)) / HZ
def schritt(f): return 2 * np.pi * np.cumsum(f) / HZ
def tief(x, k): 
    from scipy.signal import lfilter
    return lfilter([k], [1, k - 1], x)
def sichern(n, x, laut=.8):
    x = np.asarray(x); x = x / max(1e-9, np.abs(x).max()) * laut
    e = min(200, len(x)); x[-e:] *= np.linspace(1, 0, e)
    with wave.open(Z + n + ".wav", "wb") as w: w.setparams((1, 2, HZ, 0, "NONE", "")); w.writeframes((x * 32767).astype("<i2").tobytes())
def ton(f, l, art="marimba"):
    t = zeit(l)
    if art == "marimba": return (np.sin(2*np.pi*f*t) * np.exp(-t*7) + .35*np.sin(2*np.pi*f*3.93*t) * np.exp(-t*22) + .1*np.sin(2*np.pi*f*9.2*t)*np.exp(-t*50)) * np.minimum(1, t*400)
    if art == "bass": return (np.sin(2*np.pi*f*t) + .3*np.sin(4*np.pi*f*t)) * np.exp(-t*4.5) * np.minimum(1, t*200)
    if art == "pfeife": v = 1 + .006*np.sin(2*np.pi*5.5*t); return (np.sin(schritt(f*v)) + .12*np.sin(2*schritt(f*v)) + .03*tief(R.normal(size=len(t)), .4)) * np.minimum(1, t*30) * np.minimum(1, (l-t)*18)
t = zeit(.13); sichern("plopp", np.sin(schritt(380 + 900*(t/.13)**.6)) * np.exp(-t*22) * np.minimum(1, t*300), .7)
t = zeit(.2); sichern("huepf", (np.sin(schritt(520 + 700*np.sin(np.pi*t/.2)))) * np.sin(np.pi*t/.2)**.7, .35)
t = zeit(.22); sichern("quiek", (np.sin(schritt(900 + 650*np.sin(np.pi*np.minimum(1, t/.16))))+.35*np.sin(2*schritt(900 + 650*np.sin(np.pi*np.minimum(1, t/.16))))) * np.sin(np.pi*t/.22), .45)
t = zeit(.38); sichern("kanone", np.sin(schritt(190*np.exp(-t*9)+48)) * np.exp(-t*9) + tief(R.normal(size=len(t)), .25)*np.exp(-t*22)*.9 + .3*np.sin(schritt(300+900*t))*np.exp(-t*14), .75)
t = zeit(.09); sichern("klick", ton(1050, .09)*np.exp(-t*25), .5)
t = zeit(.25); sichern("setzen", np.sin(schritt(230*np.exp(-t*12)+90))*np.exp(-t*14) + .4*tief(R.normal(size=len(t)), .5)*np.exp(-t*60), .8)
t = zeit(.5); sichern("platsch", tief(R.normal(size=len(t)), .45)*np.exp(-t*9)*np.minimum(1, t*60) + .5*np.sin(schritt(500+500*t))*np.exp(-t*12), .6)
t = zeit(.6); sichern("boing", np.sin(schritt(150+260*t/.6+80*np.sin(t*60)*(1-t/.6)))*(1-t/.6)**1.3 + .3*np.sin(2*schritt(150+260*t/.6))*(1-t/.6)**2, .7)
t = zeit(.75); a = np.where(t < .32, 1, np.where(t > .4, 1, 0)); f = np.where(t < .35, 470-130*t, 430-160*(t-.4)); s = schritt(f); sichern("quak", tief(sum(np.sin(s*k)/k**.6 for k in range(1, 9)), .55)*a*np.abs(np.sin(np.pi*np.where(t<.35, t/.35, (t-.35)/.4)))**.5, .55)
t = zeit(1.1); f = 520*np.exp(-t*1.4)+50; sichern("pfft", (tief(R.normal(size=len(t)), .35)*(.55+.45*np.sign(np.sin(schritt(26*np.exp(-t)+5)))) + .5*np.sin(schritt(f)))*np.exp(-t*1.6), .6)
t = zeit(1.2); sichern("fallen", np.sin(schritt(1500*np.exp(-t*1.5)+20*np.sin(t*50)))*np.minimum(1, t*20), .3)
t = zeit(.7); sichern("rums", np.sin(schritt(130*np.exp(-t*7)+38))*np.exp(-t*6) + tief(R.normal(size=len(t)), .15)*np.exp(-t*8)*2, .85)
t = zeit(6); r = tief(tief(R.normal(size=len(t)), .12), .3); sichern("schub", r*np.minimum(1, t*3)*(1+.25*np.sin(2*np.pi*23*t)), .55)
x = np.zeros(int(HZ*1.7))
for i, f in enumerate([523, 659, 784, 1047, 1319]):
    for art, g in (("marimba", 1), ("pfeife", .35)):
        y = ton(f, .8 if i == 4 else .35, art)*g; p = int(HZ*i*.11); x[p:p+len(y)] += y
sichern("sieg", x, .75)
x = np.zeros(int(HZ*.8))
for i, f in enumerate([1319, 1760, 2093]): y = ton(f, .5); p = int(HZ*i*.07); x[p:p+len(y)] += y
sichern("stern", x, .55)
# Musik: 16 Takte, 116 Schläge, fröhlich und leise; Melodie pfeift nur in der zweiten Hälfte
TAKT = 60/116; N = 64; x = np.zeros(int(HZ*TAKT*N)); h = lambda n: 440*2**((n-69)/12)
def dazu(b, y, g):
    p = int(HZ*TAKT*b); k = np.arange(p, p+len(y)) % len(x); np.add.at(x, k, y*g)
akk = [(60,64,67),(57,60,64),(65,69,72),(67,71,74)]*2 + [(60,64,67),(64,67,71),(65,69,72),(67,71,74),(57,60,64),(62,65,69),(67,71,74),(60,64,67)]
for m, a in enumerate(akk):
    b = m*4; dazu(b, ton(h(a[0]-24), .7, "bass"), .5); dazu(b+2, ton(h(a[2]-24), .6, "bass"), .4); dazu(b+3.5, ton(h(a[0]-24), .3, "bass"), .25)
    for i, q in enumerate([0, 1, 2, 1, 2, 1, 0, 2]):
        s = .06 if i % 2 else 0
        dazu(b+i*.5+s, ton(h(a[q]+12), .5), .22 if i % 2 else .3)
    for i in range(4):
        z = zeit(.05); dazu(b+i+.5, tief(R.normal(size=len(z)), .9)*np.exp(-z*90), .035)
    z = zeit(.12); dazu(b+1, tief(R.normal(size=len(z)), .5)*np.exp(-z*40), .09); dazu(b+3, tief(R.normal(size=len(z)), .5)*np.exp(-z*40), .09)
mel = [(32,76,1),(33,79,.5),(33.5,76,.5),(34,74,1),(35,72,1),(36,71,1.5),(37.5,74,.5),(38,79,2),(40,77,1),(41,81,.5),(41.5,77,.5),(42,76,1),(43,74,1),(44,74,2.5),(47,71,.5),(47.5,74,.5),
       (48,76,1),(49,72,.5),(49.5,76,.5),(50,81,1.5),(51.5,79,.5),(52,77,1),(53,74,1),(54,69,1),(55,77,1),(56,76,.5),(56.5,74,.5),(57,71,1),(58,74,1),(59,79,1),(60,76,1),(61,74,.5),(61.5,71,.5),(62,72,1.6)]
for b, n, l in mel: dazu(b, ton(h(n), l*TAKT*.95, "pfeife"), .13)
sichern("musik", x, .7)
subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", Z+"musik.wav", "-c:a", "libvorbis", "-q:a", "3", Z+"musik.ogg"], check=True); os.remove(Z+"musik.wav")
