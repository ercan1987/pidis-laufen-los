# Messlatte: Knetwelt als gerenderte 3D-Modelle

Stand 27.12.2026, zweite Fassung. Ercan hat am 27.12.2026 Weg B aus `KNETWELT_ANALYSE.md` freigegeben („ja beides“): 3D-Modelle, zu Bildern gerendert, zuerst eine Messlatte.

**Ansehen:** https://ercan1987.github.io/pidis-laufen-los/?insel=1&knete=2
Bilder: `stil/messlatte/messlatte.jpg` (Tafel), `stil/messlatte/pidi_bewegungen.gif` (Vorschau der Bewegung). Entwurf der Bedienung: `bedienung/`.

## Ercans Urteil zur ersten Fassung (27.12.2026)

„Muss mehr Liebe zum Detail! Sieht ganz OK aus, aber noch lange nicht Weltklasse! Orientiere dich bei den Pidis stark auf das Concept Art. Sie sollen fröhlich und nicht böse aussehen. Zudem smoothere Animationen.“

Daraus die zweite Fassung (dieses Dokument). **Sein Urteil zur zweiten Fassung und zum Entwurf der Bedienung steht aus.**

## Was in der zweiten Fassung anders ist

- **Pidi nach dem Knet-Blatt** (`stil/blatt_a.jpg`), nur ohne Füße: rundlicher, kürzer, große runde Augen dicht beieinander, dünne hohe Brauen statt dicker dunkler Bögen, offenes Lachen, rote Bäckchen, kurze dicke Arme in Körperfarbe. Beim Tragen hängen die Arme locker und er schaut zum Turm hoch, wie in der Vorlage
- **Bewegung stufenlos:** Gerendert sind nur noch Haltungen (Arme in 5 Stellungen, Blinzeln halb und zu, Blick links und rechts, Tragen, alles auch von hinten: 17 Bilder mit Schatten). Hüpfen, Stauchen, Strecken, Neigen, Atmen, Anlaufen, Auslaufen und Umdrehen rechnet das Spiel in jedem Bild neu (`Insel._male_pidi_k4`, `Insel.pidi_form`). Vorher: 12 feste Bilder je Bewegung mit 15 Bildern je Sekunde
- Der Schatten ist ein eigenes Bild, wandert mit der Sprunghöhe weg und wird blasser. Der Turm auf dem Kopf schwankt, oben mehr als unten
- **Haus:** Feldsteinsockel, Fachwerk, dicke Dachziegel in wechselnden Tönen, Firstziegel, heller Ortgang, Moos, Schornstein mit Rauchwölkchen, Tür aus Brettern mit Riegeln und Knauf, Laterne, rundes Giebelfenster, Fenster mit Sprossen, Läden und Blumenkästen, Apfelkorb, Beerenbusch, Blumen, Gras, Trittsteine
- **Apfelbaum:** Rinde mit Rillen, Astloch, Aststummel, Wurzeln, Krone aus großen Polstern mit rund 90 kleinen Blattpolstern und einzelnen Blättern, am Fuß Gras, Blumen, Pilze, Steine
- **Landekapsel:** Plattennähte, rot-weiß gestreiftes Band, Bullauge mit acht Nieten, Tür mit Fenster und Griff, Leiter, Düse, dicke Beine mit roten Knien, Kappe, Fahnenstange mit Wimpel
- **Saubere Kanten:** Feldbilder entstehen in zwei Durchgängen (Gegenstand allein, dann nur sein Schatten) und werden übereinandergelegt. Der blasse Hof der ersten Fassung ist weg
- Kantenlicht von hinten rechts und etwas mehr Kontrast für alle Bilder

## So entsteht ein Bild

1. `pip install bpy` (Blender als Python-Modul, 5.3), dann `python tools/blender/knete3d.py haus baum kapsel apfel stamm brett stern hammer pidi`. Einzelne Pidi-Bilder: `PIDI_NUR=v_a0,schatten python tools/blender/knete3d.py pidi`. Schnell zum Ansehen: `--probe`
2. Kamera und Licht sind für alle gleich: Schrägsicht 30° von oben, 45° gedreht, ohne Fluchtpunkt. Eine Einheit ist ein Feld
3. Bausteine für Einzelheiten: `blume`, `gras`, `stein`, `busch`, `pilz`, `reif` (Ring), `stab`, `bogen` (Wurst entlang von Punkten), `halbkugel`
4. Größen: Feldbilder 896 × 1024 (Feldmitte bei 384 | 800), Pidi 320 × 384 (Standpunkt bei 160 | 330), Waren 288 × 288, alles vierfach
5. `python tools/atlas.py assets/roh_k4 assets/bilder/atlas_k4 16 4096`, dann `sh web/bauen.sh`. Der Atlas ist in Godot verlustbehaftet gepackt (`atlas_k4.png.import`: `compress/mode=1`, Güte 0,9)
6. Tafel und Vorschau: `python tools/blender/tafel.py ziel.jpg`, `python tools/blender/vorschau_pidi.py ziel.gif` (rechnet die Bewegung wie das Spiel)

## Gemessen

- Renderzeit auf 2 Prozessorkernen: Haus 1:53 Minuten plus Schatten, alles zusammen (3 Feldbilder, 5 Waren, 18 Pidi-Bilder) rund 12 Minuten
- Atlas 4096 × 928 Pixel, 25 Bilder (erste Fassung: 4096 × 1920 mit 80 Bildern). Spieldatei 4,0 MB (vor der Messlatte 3,5 MB). Im Grafikspeicher rund 20 MB (gerechnet, nicht gemessen)
- Testbrowser ohne Grafikkarte, 1280 × 720: 10,5 Bilder je Sekunde mit `?knete=2`, 11 mit `?knete=1`. Wie flüssig Pidi auf einem echten Gerät läuft, zeigt nur das echte Gerät
- Probespieler ohne Fenster und Minispiel-Rechner: 0 Fehler

## Einschätzung

- Pidi ist jetzt nah an der Vorlage und sieht fröhlich aus. Die Bewegung ist vom Verfahren her so flüssig wie der Bildschirm
- Haus, Baum und Kapsel haben deutlich mehr Einzelheiten als in der ersten Fassung
- Offen bleibt: Im Dorf stehen drei gerenderte Modelle zwischen 35 ausgeschnittenen Bildern. Hungrige Pidis sehen aus wie alle anderen, der Helm der Steinmetze fehlt. Weitere Bewegungen (pflücken, hämmern, jubeln, hungrig, schlafen, winken) gibt es noch nicht

## Was der volle Umbau bedeutet

- Rund 45 Modelle in dieser Güte. Renderzeit zusammen etwa 2 bis 3 Stunden, die Arbeit steckt im Modellieren
- Durch die gerechnete Bewegung bleibt Pidi klein im Atlas: jede weitere Bewegung braucht nur wenige Haltungen
- Für Handys trotzdem zwei Größen aus denselben Modellen rendern (vierfach und zweifach) und beim Start wählen. Noch nicht gebaut

## Entwurf der Bedienung

`bedienung/entwurf_1_spielbild.jpg` und `bedienung/entwurf_2_gebaeudekarte.jpg`, jeweils „heute“ über „Entwurf“ (Stand der ersten Fassung, Hintergrund noch mit den ersten Modellen). Quelle zum Ändern: `bedienung/quelle/`. Der Entwurf ist ein Bild, im Spiel ist davon nichts gebaut.

## Offen, für Ercan

1. Ist das die Güte, in der alle rund 45 Modelle entstehen sollen?
2. Passt Pidi jetzt (Gesicht, Form, Bewegung)?
3. Bedienung wie im Entwurf bauen?
