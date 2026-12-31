#!/usr/bin/env python3
"""Die Stimme der Probe. Spricht alle Sätze aus scripts/sprache.gd und legt sie nach assets/stimme/.

    python3 tools/stimme.py --liste                     nur die Sätze zählen (geht mit jedem Python, braucht godot)
    python  tools/stimme.py <Modelle> [Vorbild.wav]     fehlende Sätze sprechen (Python mit qwen-tts, sherpa-onnx, speechmos, librosa)
    python  tools/stimme.py <Modelle> --abhoeren        alle Aufnahmen noch einmal abhören lassen und die Noten erneuern, ohne neu zu sprechen

Dieselbe Technik wie in Kunterpark (dort tools/theo.py): Qwen3-TTS 1.7B (Alibaba, Apache 2.0) rechnet auf dem eigenen Rechner, ohne Internet.
Das Vorbild (tools/stimme_vorbild.wav) hat dasselbe Modell nach einer Beschreibung erfunden, es gehört keinem echten Menschen.
Jeder Satz wird von der Spracherkennung (Whisper) abgehört; was sie schlecht versteht oder was aus dem Rahmen fällt (Tonlage, Tempo, Rauschen),
wird bis zu fünfmal neu gesprochen. Die Noten jedes Satzes stehen in tools/stimme_noten.json (ok: Anteil, den Whisper verstanden hat,
hoert: was Whisper gehört hat, mos: Sauberkeit, hz: Tonlage, long: Tempo). Das Skript spricht nur, was fehlt oder schwach ist und noch
keine sechs Versuche hatte: nach neuen oder geänderten Sätzen einfach noch einmal starten. NOCHMAL=1 davor gibt den schwachen sechs neue Versuche.
Ganz kurze Sätze (bis 12 Zeichen) versteht Whisper schlecht, für sie reicht 0.7. Mit WHISPER=small KURZ=0.9 davor gilt auch für sie 0.9.
<Modelle> enthält Qwen3-TTS-12Hz-1.7B-Base und sherpa-onnx-whisper-base (WHISPER=small davor nimmt das größere sherpa-onnx-whisper-small: hört genauer, braucht länger). Der Dateiname ist ein Kürzel des Satzes, siehe Sprache.datei().

Einrichten: python -m venv tts; tts/bin/pip install "setuptools<80" torch qwen-tts sherpa-onnx speechmos soundfile librosa
Starten mit: MALLOC_ARENA_MAX=1 MALLOC_TRIM_THRESHOLD_=100000 MALLOC_MMAP_THRESHOLD_=100000 ONEDNN_PRIMITIVE_CACHE_CAPACITY=16 (sonst läuft der Speicher voll)
"""
import sys, os, re, json, subprocess, difflib
HERE = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); OUT = HERE + '/assets/stimme'; NOTEN = HERE + '/tools/stimme_noten.json'
REF_TEXT = 'Hallo, schön, dass du da bist! Ich bin Theo. Komm, ich zeig dir unseren Park. Das wird richtig schön, versprochen!'
EINER = 'null eins zwei drei vier fünf sechs sieben acht neun zehn elf zwölf dreizehn vierzehn fünfzehn sechzehn siebzehn achtzehn neunzehn'.split()
ZEHNER = {2: 'zwanzig', 3: 'dreißig', 4: 'vierzig', 5: 'fünfzig', 6: 'sechzig', 7: 'siebzig', 8: 'achtzig', 9: 'neunzig'}
SAY = [('…', '...'), ('„', ''), ('“', '')]


def wort(n):
    n = int(n)
    if n < 20: return EINER[n]
    if n >= 100: return str(n)
    return ('' if n % 10 == 0 else ('ein' if n % 10 == 1 else EINER[n % 10]) + 'und') + ZEHNER[n // 10]


def sprechbar(s):
    """Ziffern als Wörter, damit die Stimme sie richtig liest: 7:30 → sieben Uhr dreißig, 10 Uhr → zehn Uhr"""
    for a, b in SAY: s = s.replace(a, b)
    s = re.sub(r'(\d+):00', lambda m: ('ein' if m[1] == '1' else wort(m[1])) + ' Uhr', s)
    s = re.sub(r'(\d+):(\d\d)', lambda m: ('ein' if m[1] == '1' else wort(m[1])) + ' Uhr ' + wort(m[2]), s)
    s = re.sub(r'\b1 Uhr', 'ein Uhr', s)
    return re.sub(r'\d+', lambda m: wort(m[0]), s).strip()


def schwach(s, q):
    """Diese Aufnahme sollte noch einmal gesprochen werden"""
    return q['ok'] < (.9 if len(s) > 12 else float(os.environ.get('KURZ', .7))) or q['mos'] < 2.9 or not .55 < q['long'] < 1.8 or not 165 < q['hz'] < 330


def lies_noten():
    return json.load(open(NOTEN, encoding='utf-8')) if os.path.exists(NOTEN) else {}


def schreib_noten(N):
    with open(NOTEN + '.neu', 'w', encoding='utf-8') as f: json.dump(dict(sorted(N.items(), key=lambda e: e[1]['satz'])), f, ensure_ascii=False, indent=0)
    os.replace(NOTEN + '.neu', NOTEN)


def saetze():
    """Die Sätze kommen aus dem Spiel selbst: Sprache.alle() über tools/stimme_liste.gd"""
    aus = subprocess.run(['godot', '--headless', '--path', HERE, '-s', 'tools/stimme_liste.gd'], capture_output=True, text=True, timeout=300).stdout
    zeile = [z for z in aus.splitlines() if z.startswith('STIMME ')]
    if not zeile: sys.exit('Godot hat keine Sätze geliefert:\n' + aus[-2000:])
    return json.loads(zeile[0][7:])


def main():
    W = saetze(); print(len(W), 'Sätze,', sum(map(len, W)), 'Zeichen', flush=True)
    N = {k: q for k, q in lies_noten().items() if k in W.values() and os.path.exists(f'{OUT}/{k}.ogg')}
    if os.environ.get('NOCHMAL'):                 # NOCHMAL=1 davor: schwache Aufnahmen bekommen noch einmal sechs Versuche
        for q in N.values(): q['runden'] = 0
    if '--liste' in sys.argv:
        da = [k for k in W.values() if os.path.exists(f'{OUT}/{k}.ogg')]; mau = [(q['satz'], q['ok'], q['hoert']) for k, q in N.items() if schwach(q['satz'], q)]
        print(len(da), 'Aufnahmen,', len(W) - len(da), 'fehlen,', len(N), 'mit Noten,', len(mau), 'schwach:', json.dumps(mau, ensure_ascii=False))
        return
    import time, torch, numpy as np, sherpa_onnx, librosa
    from speechmos import dnsmos
    from qwen_tts import Qwen3TTSModel
    ROOT = sys.argv[1]; REF = sys.argv[2] if len(sys.argv) > 2 and not sys.argv[2].startswith('--') else HERE + '/tools/stimme_vorbild.wav'
    WH = os.environ.get('WHISPER', 'base'); H = ROOT + '/sherpa-onnx-whisper-' + WH; torch.set_num_threads(2); JE = int(os.environ.get('BATCH', 4))
    R = sherpa_onnx.OfflineRecognizer.from_whisper(encoder=f'{H}/{WH}-encoder.int8.onnx', decoder=f'{H}/{WH}-decoder.int8.onnx', tokens=f'{H}/{WH}-tokens.txt', language='de', num_threads=2)
    norm = lambda s: re.sub(r'[^a-zäöüß0-9]', '', sprechbar(s).lower())
    if '--abhoeren' not in sys.argv:
        M = Qwen3TTSModel.from_pretrained(ROOT + '/Qwen3-TTS-12Hz-1.7B-Base', device_map='cpu', dtype=torch.bfloat16)
        P = M.create_voice_clone_prompt(ref_audio=REF, ref_text=REF_TEXT)

    def hear(x, sr):
        # hinten fünf Sekunden Stille: Die Erkennung darf nur sechs Wortteile je Sekunde Ton ausgeben, kurze dichte Sätze schnitt sie sonst mitten im Satz ab
        y = librosa.resample(np.pad(x, (4000, 4000 + 5 * sr)).astype(np.float32), orig_sr=sr, target_sr=16000); q = R.create_stream(); q.accept_waveform(16000, y); R.decode_stream(q); return q.result.text

    def rate(x, sr, s):
        """Note: verstanden, sauber, Tonlage und Tempo im Rahmen"""
        n = np.abs(x); on = np.nonzero(n > .02 * n.max())[0]; x = x[max(0, on[0] - int(.03 * sr)):on[-1] + int(.12 * sr)]
        y = librosa.resample(x.astype(np.float32), orig_sr=sr, target_sr=16000); y = np.clip(y / max(np.abs(y).max(), 1e-6) * .8, -1, 1)
        gehoert = hear(x / np.abs(x).max() * .8, sr)
        ok = difflib.SequenceMatcher(None, norm(s), norm(gehoert)).ratio()
        mos = float(dnsmos.run(np.pad(y, 2000), 16000)['ovrl_mos']); f0, v, _ = librosa.pyin(y, fmin=70, fmax=600, sr=16000); hz = float(np.nanmedian(f0)) if np.isfinite(f0).any() else 0
        long = len(x) / sr / (.45 + len(s) * .062)
        return x, dict(ok=round(ok, 2), mos=round(mos, 2), hz=round(hz), long=round(long, 2), hoert=gehoert.strip(),
                       note=round(min(ok, .96) * 2 + mos * .3 - .6 * abs(np.log2(max(hz, 60) / 228)) - .5 * max(0, abs(np.log2(long)) - .45), 3))

    offen = lambda s, k: k not in N or (schwach(s, N[k]) and N[k].get('runden', 6) < 6)
    if '--abhoeren' in sys.argv:
        # Alle vorhandenen Aufnahmen noch einmal von Whisper abhören lassen (ohne neu zu sprechen) und die Noten erneuern
        import soundfile as sf
        for i, (k, q) in enumerate(sorted(N.items())):
            x, sr = sf.read(f'{OUT}/{k}.ogg', dtype='float64'); gehoert = hear(x / max(np.abs(x).max(), 1e-6) * .8, sr)
            ok = round(difflib.SequenceMatcher(None, norm(q['satz']), norm(gehoert)).ratio(), 2)
            q['note'] = round(q['note'] + (min(ok, .96) - min(q['ok'], .96)) * 2, 3); q['ok'] = ok; q['hoert'] = gehoert.strip()
            if i % 50 == 49: print(i + 1, '/', len(N), flush=True)
        schreib_noten(N); mau = [(q['satz'], q['ok'], q['hoert']) for q in N.values() if schwach(q['satz'], q)]
        print('ABGEHOERT', len(N), 'schwach:', len(mau), json.dumps(mau, ensure_ascii=False)); return
    os.makedirs(OUT, exist_ok=True); todo = sorted([(s, k) for s, k in W.items() if not os.path.exists(f'{OUT}/{k}.ogg') or offen(s, k)], key=lambda e: len(e[0])); t0 = time.time()
    best = {k: (q['note'], q) for k, q in N.items()}
    log = open(os.environ.get('STIMME_LOG', '/tmp/pidi_stimme.log'), 'a')
    print('offen', len(todo), flush=True)
    for run in range(6):
        for i in range(0, len(todo), JE):
            B = todo[i:i + JE]; T = [sprechbar(s) for s, k in B]
            torch.manual_seed(run * 1000 + i)
            X, sr = M.generate_voice_clone(text=T, language=['German'] * len(B), voice_clone_prompt=P * len(B) if isinstance(P, list) else P, max_new_tokens=int(24 + max(map(len, T)) * 1.7))
            for (s, k), t, x in zip(B, T, X):
                x, q = rate(np.array(x, float), sr, t)
                if k not in best or q['note'] > best[k][0]:
                    best[k] = (q['note'], q); y = x / np.sqrt(np.mean(x ** 2)) * .12; y = np.tanh(y * 1.05) / 1.05; y[-600:] *= np.linspace(1, 0, 600); y[:120] *= np.linspace(0, 1, 120)
                    subprocess.run(['ffmpeg', '-y', '-v', 'error', '-f', 'f32le', '-ar', str(sr), '-ac', '1', '-i', '-', '-c:a', 'libvorbis', '-q:a', '3', f'{OUT}/{k}.ogg'], input=y.astype('<f4').tobytes(), check=True)
                N[k] = dict(best[k][1], satz=s, runden=N.get(k, {}).get('runden', 0) + 1)
                log.write(f'{run} {k} {json.dumps(q, ensure_ascii=False)} {s}\n'); log.flush()
            schreib_noten(N)
            print(run, i + len(B), '/', len(todo), round(time.time() - t0), 's', flush=True)
        todo = [(s, k) for s, k in todo if offen(s, k)]
        print('Runde', run, 'noch einmal:', len(todo), flush=True)
        if not todo: break
    print('schwach:', json.dumps([(q['satz'], q['ok'], q['hoert']) for q in N.values() if schwach(q['satz'], q)], ensure_ascii=False))
    for f in os.listdir(OUT):                 # Sätze, die es nicht mehr gibt
        if f.endswith('.ogg') and f[:-4] not in W.values():
            os.remove(f'{OUT}/{f}')
            if os.path.exists(f'{OUT}/{f}.import'): os.remove(f'{OUT}/{f}.import')
    schreib_noten({k: q for k, q in N.items() if k in W.values()})
    print('FERTIG', len([f for f in os.listdir(OUT) if f.endswith('.ogg')]), 'Aufnahmen', round(time.time() - t0), 's', flush=True)


if __name__ == '__main__': main()
