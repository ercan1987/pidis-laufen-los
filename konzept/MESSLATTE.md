# Messlatte: Knetwelt als gerenderte 3D-Modelle

Stand 27.12.2026, vierte Fassung von Pidi, zweite der Gebäude. Ercan hat am 27.12.2026 Weg B aus `KNETWELT_ANALYSE.md` freigegeben („ja beides“): 3D-Modelle, zu Bildern gerendert, zuerst eine Messlatte.

**Ansehen:** https://ercan1987.github.io/pidis-laufen-los/?insel=1&knete=2
Bilder: `stil/messlatte/messlatte.jpg` (Tafel), `stil/messlatte/pidi_bewegungen.gif` (Vorschau der Bewegung). Entwurf der Bedienung: `bedienung/`.

## Ercans Urteil zur ersten Fassung (27.12.2026)

„Muss mehr Liebe zum Detail! Sieht ganz OK aus, aber noch lange nicht Weltklasse! Orientiere dich bei den Pidis stark auf das Concept Art. Sie sollen fröhlich und nicht böse aussehen. Zudem smoothere Animationen.“

Daraus die zweite Fassung.

## Ercans Urteil zur zweiten Fassung (27.12.2026)

„Ok, Gebäude sind in diesem Format spitze. Pidis gefallen mir leider immer noch nicht. Immer noch weit weg vom Original.“

- **Gebäude: Güte und Format sind damit freigegeben.** Haus, Apfelbaum und Kapsel der zweiten Fassung sind das Muster für alle weiteren Modelle
- Pidi: dritte Fassung gebaut, von Ercan nicht angenommen (siehe unten). **Vierte Fassung online, sein Urteil dazu und zum Entwurf der Bedienung steht aus**

## Pidi, dritte Fassung

Was an der zweiten Fassung falsch war, am Knet-Blatt (`stil/blatt_a.jpg`) und an Ercans Zeichnung (`stil/vorlage_pidi.png`) nachgemessen: Körper zu flach und zu breit (ein Laib statt einer Bohne), Augen zu klein, Brauen dünne Striche statt kräftiger Bögen, Mund zu groß, Arme winzige Stummel, rote Bäckchen, die es in der Vorlage nicht gibt, und die Aufnahme von schräg oben, die ihn zusätzlich staucht.

Jetzt, mit W = Körperbreite:
- Körper 1,1 W hoch, oben fast so breit wie unten, unten eine Spur eingezogen, kleines Bäuchlein
- Augen je 0,4 W breit, berühren sich, auf 62 % der Höhe. Pupille gut halb so groß wie das Auge, zwei Lichtpunkte
- Brauen kurz und kräftig, gewölbt, hoch über den Augen auf 87 % der Höhe
- Mund klein, auf 41 % der Höhe, mit Zunge
- Arme dick ab halber Höhe, runde Hand, in Körperfarbe. Keine Bäckchen. Füße bleiben weg
- Knete lässt Licht ein Stück eindringen (weiche, warme Schatten statt brauner)
- **Flachere Aufnahme nur für Pidi:** Kamera 14° über der Waagerechten statt 30° (`PIDI_NEIG = 76`). So sieht man ihn von vorn wie in der Vorlage. Sein Schatten wird weiter in der Schrägsicht des Spiels gerendert und weich gezeichnet
- Im Spiel steht er mit `PIDI_K4 = .8`

Geblieben ist die stufenlos gerechnete Bewegung der zweiten Fassung.

## Ercans Urteil zur dritten Fassung von Pidi (27.12.2026)

Er hat seine Zeichnung geschickt (dieselbe wie `stil/vorlage_pidi.png`, erste Figur) und festgelegt:
- **Die Zeichnung ist die Ursprungsform.** Klassischer Körperbau, die Figuren können sich aber stark verformen, wie richtige Knete
- Die Hände kleben nicht am Körper, sie sind getrennt wie bei „Rayman“. Sie haben eine Faust wie im Concept Art
- Ein Auge ist leicht größer als das andere
- Die Augenbrauen müssen perfekt der Vorlage entsprechen

## Pidi, vierte Fassung (27.12.2026, online)

Die Zeichnung wird vermessen und in Knete nachgebaut, nichts mehr nach Augenmaß:
- `tools/blender/vorlage_messen.py` misst in der Zeichnung den Körperumriss Zeile für Zeile, beide Augen (vorn 128 × 177 Pixel, hinten rund 108 × 149), Pupillen, Lichtpunkte, die Brauen Spalte für Spalte mit ihrer Dicke, Mund, Hand und die Farben. Ergebnis: `tools/blender/pidi_vorlage.json`
- `knete3d.py` baut daraus den Körper: Quer zur Blickrichtung des Spielbilds folgt jede Schicht genau der Zeichnung (Breite und Mitte), in der Tiefe ist sie ruhig und rund. Augen, Pupillen, Lichter, Brauen und Mund werden aus Sicht der Kamera auf den Körper gesetzt (`auf_haut`). Im Bild liegt damit alles dort, wo es in der Zeichnung liegt
- Die Brauen sind Keile wie gezeichnet: innen dick, außen spitz, die vordere länger. Das vordere Auge ist größer
- Mund oben gerade, unten rund, mit Zunge. Farben aus der Zeichnung, Hände dunkler als der Körper
- **Hände:** eigene Bilder (`pidi_hand_v`, `pidi_hand_h`), zuerst Fäuste mit Fingerrillen, seit dem 28.12.2026 Fäustlinge nur mit Daumen (siehe unten). Im Spiel schweben sie frei neben dem Körper, Ruheplatz wie in der Zeichnung und ein Stück abgerückt. Sie ziehen dem Körper beim Hüpfen nach, pendeln, stützen beim Tragen den Turm, greifen beim Pflücken nach oben und halten beim Bauen den Hammer
- **Verformen wie Knete:** Stauchen bis 73 %, Strecken bis 115 %, stufenlos (`Insel.pidi_form`)
- Bilder: Körper in 7 Fassungen (offen, Blinzeln halb und zu, Blick links, rechts, hoch, von hinten), 2 Fäuste, Schatten
- Prüfbild: Zeichnung halb durchsichtig über das Modell gelegt (auf der Tafel `stil/messlatte/messlatte.jpg`, „Übereinandergelegt“). Umriss, Augen, Pupillen, Brauen und Mund decken sich. Unten ist das Modell etwas runder, weil die Kamera 14° von oben schaut

### Verlauf am 28.12.2026 und gültiger Stand

1. Zur vierten Fassung nannte Ercan vier Punkte (hinteres Auge nicht ganz rund, Wölbung nach innen rechts unten, Rückseite mit anderer Form, Hände merkwürdig). Die Umsetzung (Commit `3a0056d`) lehnte er ab: „Nein, lass uns wieder zurück auf diese Version“ (Bild der vierten Fassung), „nur mit den neueren Händen“
2. Danach, jeweils mit Bildausschnitt: **„Hier bitte abrunden“** (Delle am rechten Rand unten), **„von hinten gefällt er mir immer noch nicht, er verliert seine typische Form“**, und **„Die Faust wollen wir bitte auch genauso haben wie in der 2D-Ansicht. Zudem auch genauso eng anliegend und so groß“**

3. Zum Stand danach (Commit `08a5d7a`), mit zwei Bildausschnitten: **„Die rechte Hand sollte wohl logischerweise nicht hinter seinem Auge sein, sondern am Körper zum Zuschauer gerichtet“** (Rückansicht) und **„Du hast sein Gesicht wieder kaputt gemacht. Vorher sah der Augenbereich perfekt aus. Ich meinte mit Abrunden diesen unteren Bereich“** (rot eingekreist: der Rand rechts unten, unter der hinteren Hand bis zur Standfläche)

4. Zum Stand danach (Commit `5364644`): **„Fast perfekt. Mir gefällt nur noch nicht diese Beule am Auge von hinten“** (Bildausschnitt der Rückansicht am Auge. Ich bezog das zuerst auf das überstehende Auge, gemeint war die Wölbung des Kopfes daneben, siehe 5)

5. Zum Stand danach (Commit `b18cf4a`, Auge als bündige Sichel): **„Nein, das Auge sah schon ganz ok aus. Es ging mir um die Beule am Kopf. Das Auge kannst du wiederherstellen bzw. optimieren“** (rot eingekreist: die Haut des Kopfes links neben dem Auge). Die Sichel ist damit verworfen, nicht wieder bauen

**Was daraus zu lernen war:** Mit „Wölbung nach innen rechts unten“ und „hier abrunden“ meinte Ercan jedes Mal die Stelle **rechts unten am Bauch**, nicht die Kerbe am Auge. Die Kerbe auf Augenhöhe gehört zur typischen Form und bleibt. Der Fehler lag im Modell: Am breitesten Punkt hatte der Rand eine Ecke (wie in der Zeichnung, dort verdeckt sie die Hand), lief gerade weiter und knickte am Beginn der unteren Kuppel nach innen.

**Gültiger Stand von Pidi (online):**
- Körper, Augen, Brauen und Mund wie in der vierten Fassung, also nach der vermessenen Zeichnung. **Die Augenpartie ist wieder genau die, die Ercan „perfekt“ nannte** (Stand `bd4518a`): Der gemessene Umriss in `pidi_vorlage.json` ist derselbe, im Bild sind Augen, Brauen und Mund unverändert (nachgemessen: größter Unterschied 2 von 255 in den Augen, 1 in den Brauen, 8 im Mund, das ist Rauschen des Renderns). Nur der Körperrand neben dem untersten Stück des hinteren Auges weicht um wenige Pixel ab (ab Bildzeile 246, das Auge endet bei 255). Nicht mehr anfassen
- **Rechts unten rund:** Ab knapp unter der Wange (Zeile 346 der Zeichnung) folgt der rechte Rand einem runden Bauch: weich hinaus bis zum breitesten Punkt (Zeile 440), von dort als Ellipsenbogen bis zur Standfläche. Ohne Ecke, ohne Knick, nirgends nach innen gewölbt. Das formt das Modell selbst (`knete3d.py`, `_rechts_rund`), die Messung bleibt unberührt. Abweichung von der Zeichnung: höchstens rund 15 ihrer Pixel (im Spielbild gut ein Pixel)
- **Rückseite:** derselbe Körper in derselben Stellung, so bleibt die typische Form. Das Gesicht ist abgewandt. **Der Kopf hat von hinten keine Beule mehr:** In der Zeichnung gehört auf Augenhöhe das hintere Auge zum Umriss (bis zu 29 ihrer Pixel über den Kopf hinaus). Der Körper der Vorderseite folgt diesem Umriss, von hinten sah dieselbe Wölbung wie eine Beule am Kopf aus. In der Rückansicht läuft der rechte Rand dort deshalb glatt durch, vom Hinterkopf bis in die Taille (`_rechts_hinten`, Zeilen 172 bis 334). **Das Auge ist wieder ein eigenes Stück, das hinter dem Kopf hervorschaut**, an seinem gezeichneten Platz und mit seinem Strich (`AUGE_HINTEN_STRICH`). Kopf und Auge zusammen ergeben denselben Umriss wie von vorn (nachgemessen: höchstens 3 Pixel im 4-fach-Bild Unterschied). Darüber lugt die Spitze der Braue heraus. **Die rechte Hand liegt rechts vorn am Körper, zum Betrachter hin**, die linke schaut links hinter dem Körper heraus (`Insel._male_pidi_k4`: von hinten sind die Plätze der Hände gespiegelt)
- **Faust genau wie in der Zeichnung:** Ihr Umriss wird vermessen (`hand_umriss`, 166 × 133 Pixel der Zeichnung) und zu einem runden Kissen aus Knete, die Falte am rechten Ende sitzt wie gezeichnet (`hand_falte`). Die vordere Hand liegt am gezeichneten Platz eng am Körper, die hintere hinter dem Körper und schaut rund 36 Pixel der Zeichnung heraus
- Die Hände bleiben eigene Bilder ohne Arm: Sie pendeln beim Hüpfen nach, stützen den Turm, greifen beim Pflücken und halten den Hammer
- Nicht übernommen und nicht wieder bauen: das Auge ganz vor der Haut (`frei_vor_haut`), der Fäustling mit herausgewachsenem Daumen, **der geglättete rechte Rand auf Augenhöhe in der Vorderansicht** (Commit `08a5d7a`, hat die Augenpartie verändert), das Auge der Rückansicht als bündige Sichel (Commit `b18cf4a`)

Was vom Modell nicht aus der Zeichnung kommt: die Rückseite (die Zeichnung zeigt nur eine Ansicht) und der runde Bauch rechts unten (auf Ercans Wunsch).

## Was in der zweiten Fassung anders ist

- Pidi nach dem Knet-Blatt, aber noch nicht getroffen (siehe dritte Fassung oben). Beim Tragen hängen die Arme locker und er schaut zum Turm hoch, wie in der Vorlage
- **Bewegung stufenlos:** Gerendert sind nur noch Haltungen (Arme in 5 Stellungen, Blinzeln halb und zu, Blick links und rechts, Tragen, Arme und Tragen auch von hinten: 16 Bilder plus Schatten). Hüpfen, Stauchen, Strecken, Neigen, Atmen, Anlaufen, Auslaufen und Umdrehen rechnet das Spiel in jedem Bild neu (`Insel._male_pidi_k4`, `Insel.pidi_form`). Vorher: 12 feste Bilder je Bewegung mit 15 Bildern je Sekunde
- Der Schatten ist ein eigenes Bild, wandert mit der Sprunghöhe weg und wird blasser. Der Turm auf dem Kopf schwankt, oben mehr als unten
- **Haus:** Feldsteinsockel, Fachwerk, dicke Dachziegel in wechselnden Tönen, Firstziegel, heller Ortgang, Moos, Schornstein mit Rauchwölkchen, Tür aus Brettern mit Riegeln und Knauf, Laterne, rundes Giebelfenster, Fenster mit Sprossen, Läden und Blumenkästen, Apfelkorb, Beerenbusch, Blumen, Gras, Trittsteine
- **Apfelbaum:** Rinde mit Rillen, Astloch, Aststummel, Wurzeln, Krone aus großen Polstern mit rund 90 kleinen Blattpolstern und einzelnen Blättern, am Fuß Gras, Blumen, Pilze, Steine
- **Landekapsel:** Plattennähte, rot-weiß gestreiftes Band, Bullauge mit acht Nieten, Tür mit Fenster und Griff, Leiter, Düse, dicke Beine mit roten Knien, Kappe, Fahnenstange mit Wimpel
- **Saubere Kanten:** Feldbilder entstehen in zwei Durchgängen (Gegenstand allein, dann nur sein Schatten) und werden übereinandergelegt. Der blasse Hof der ersten Fassung ist weg
- Kantenlicht von hinten rechts und etwas mehr Kontrast für alle Bilder

## Alle Modelle von Planet 1 (28.12.2026)

Nach Ercans Go zu Pidi sind die übrigen Modelle in der Güte von Haus, Apfelbaum und Kapsel gebaut: `tools/blender/dorf3d.py`. Übersicht: `konzept/stil/messlatte/modelle.jpg`.

- Bauteile mit Maßen zum Einstellen (`sockel`, `wand`, `dach` in vier Arten: Ziegel, Schindel, Schiefer, Laub; `tuer`, `fenster`, `schornstein`, `laterne`, `fass`, `kiste`, `korb`, `zaun`, `rundholz`, `holzstapel`, `bretter`, `sack`, `schild` mit Zeichen, `offene_halle`, `stand`, `blockwand`, `drumherum`). Das freigegebene Haus in `knete3d.py` bleibt unberührt
- Aufruf: `python tools/blender/dorf3d.py haus2 holz tanne ...` für Feldbilder, `bildchen` für Waren und Zeichen (der Ausschnitt richtet sich selbst ein), `gross` für Baumhäuser, Rampe, große Baustelle, Rakete, Wolke. `--probe` rendert klein und schnell
- **Jedes Modell in einem eigenen Lauf rendern**, nie zwei Läufe gleichzeitig mit einem langen: Ein Lauf über viele Modelle wächst auf mehrere Gigabyte, zusammen mit einem zweiten bricht der Rechner ab (8 GB). Eine Schleife in der Shell genügt
- Renderzeit auf 2 Kernen: Feldbild rund 2 Minuten, großes Bild für 2 x 2 Felder rund 5 bis 10 Minuten, ein Bildchen rund 20 Sekunden
- Danach: `python tools/atlas.py assets/roh_k4 assets/bilder/atlas_k4 16 4096`, `python tools/halb.py`, `python tools/atlas.py assets/roh_k2 assets/bilder/atlas_k2 8 2048`, Import, `sh web/bauen.sh`

## So entsteht ein Bild

1. Pidi: zuerst `python tools/blender/vorlage_messen.py` (nur nötig, wenn sich die Zeichnung ändert). Dann `pip install bpy` (Blender als Python-Modul, 5.3) und `python tools/blender/knete3d.py haus baum kapsel apfel stamm brett stern hammer pidi`. Einzelne Pidi-Bilder: `PIDI_NUR=v_a0,schatten python tools/blender/knete3d.py pidi`. Schnell zum Ansehen: `--probe`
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

1. Passt Pidi jetzt? Wenn nicht: Was genau weicht noch ab (Form, Augen, Brauen, Mund, Arme, Farbe)?
2. Bedienung wie im Entwurf bauen?
3. Danach: alle übrigen Modelle in der Güte der Gebäude

## Wolkendecke aus Knete (28.12.2026)

- Ercan: „Die Wolken müssen noch in der Knet-Optik.“ Die Decke über den verdeckten Gebieten bestand aus gezeichneten weißen Kreisen
- Jetzt: drei gerollte Klumpen weißer Knete (`nebel(art)` in `tools/blender/dorf3d.py`: eine Kugel, eine mit zwei kleinen Kugeln daran, eine mit Kuppe), gebaut wie das Wolken-Zeichen, als Bild ohne Boden (`bildchen`, 384 x 384). Aufruf: `python tools/blender/dorf3d.py nebel1 nebel2 nebel3`, danach beide Bildsätze packen wie oben
- Im Spiel wählt jedes Wolkenfeld eine der drei Formen (`Insel._male_wolken`), der Schatten am Boden ist ein weicher Fleck (`Mal.weich`) statt einer Scheibe mit harter Kante
- Geprüft im Testbrowser: quer scharf (1440 x 800, doppelte Pixeldichte), 1280 x 720, hochkant 390 x 844 und als Android-Handy mit echtem Tippen. Sein Urteil steht aus
