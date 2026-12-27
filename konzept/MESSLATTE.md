# Messlatte: Knetwelt als gerenderte 3D-Modelle

Stand 27.12.2026. Ercan hat am 27.12.2026 Weg B aus `KNETWELT_ANALYSE.md` freigegeben („ja beides“): 3D-Modelle, zu Bildern gerendert, zuerst eine Messlatte. Außerdem: Waren dürfen oben verschwinden, bis sie gebraucht werden.

**Ansehen:** https://ercan1987.github.io/pidis-laufen-los/?insel=1&knete=2
Bilder: `stil/messlatte/messlatte.jpg` (Tafel), `stil/messlatte/pidi_bewegungen.gif`. Entwurf der Bedienung: `bedienung/`.

Ercans Urteil zur Messlatte und zum Entwurf der Bedienung: **steht noch aus.**

## Was gebaut ist

- 8 Modelle als Blender-Skript `tools/blender/knete3d.py`: Haus (Stufe 1), Apfelbaum, Landekapsel, Apfel, Stamm, Brett, Stern, Hammer
- Pidi ohne Beine nach Ercans Vorlage (`stil/vorlage_pidi.png`): Knetbohne, große Augen, Brauen, Fäustlinge. Drei Bewegungen mit je 12 Bildern, von vorn und von hinten: stehen (atmet, blinzelt), hüpfen (staucht und streckt sich), tragen (Arme zur Seite). Links und rechts wird gespiegelt. Zusammen 72 Bilder
- Alles in vierfacher Auflösung: Feldbilder 896 × 1024 (Feldmitte bei 384 | 800), Pidi 320 × 384 (Standpunkt bei 128 | 320), Waren 288 × 288
- Im Spiel hinter `?knete=2` (`Mal.stil == "k4"`): dritter Atlas `assets/bilder/atlas_k4.png`, Suche zuerst dort, dann Knetwelt-Probe, dann altes Aussehen. Alles andere bleibt wie bei `?knete=1`
- Pidi im Spiel: `Insel._male_pidi_k4`. Hüpft beim Laufen und Arbeiten, trägt mit Turm auf dem Kopf, zeigt den Rücken, wenn er im Bild nach oben läuft (`Dorf.Pidi.hoch`)
- `?nackt=1` blendet die Bedienung aus (für Bilder und Entwürfe)

## So entsteht ein Bild

1. `pip install bpy` (Blender als Python-Modul, 5.3), dann `python tools/blender/knete3d.py haus baum kapsel apfel stamm brett stern hammer pidi`. Einzelne Bewegung: `PIDI_ART=tragen python tools/blender/knete3d.py pidi`. Schnell zum Ansehen: `--probe`
2. Kamera und Licht sind für alle gleich: Schrägsicht 30° von oben, 45° gedreht, ohne Fluchtpunkt. Eine Einheit ist ein Feld. Sonne von links vorn, Schatten fallen nach rechts hinten
3. Knete: jede Form mit runden Kanten, leichten Dellen und feiner Körnung (`knete()`, `weich()`)
4. Nacharbeit `sauber()`: außerhalb des Gegenstands bleibt nur der Schatten in einer festen Farbe, der helle Hof vom Streulicht fällt weg. Kein weißer Rand, weil der Hintergrund von Anfang an durchsichtig ist
5. `python tools/atlas.py assets/roh_k4 assets/bilder/atlas_k4 16 4096`, dann `sh web/bauen.sh`. Der Atlas ist in Godot verlustbehaftet gepackt (`atlas_k4.png.import`: `compress/mode=1`, Güte 0,9)

## Gemessen

- Renderzeit auf 2 Prozessorkernen, 96 Abtastungen: Haus 90 s, Baum 100 s, Kapsel 80 s, ein Pidi-Bild 13 s, alle 72 Pidi-Bilder 16 Minuten
- Atlas 4096 × 1920 Pixel, 80 Bilder. Spieldatei wächst von 3,5 auf 5,0 MB. Im Grafikspeicher rund 42 MB (gerechnet, nicht gemessen)
- Testbrowser (ohne Grafikkarte, 1280 × 720): 11 Bilder je Sekunde mit `?knete=2`, 10,5 im alten Aussehen. Also kein Unterschied durch den neuen Atlas
- Probespieler ohne Fenster und Minispiel-Rechner: 0 Fehler

## Einschätzung

Erreicht:
- scharf bis zur vollen Auflösung am Mac, kein weißer Rand, gleiche Kamera und gleiches Licht
- Pidi sieht aus wie die Vorlage und bewegt sich flüssig

Noch nicht auf dem Niveau von Clash of Clans:
- Die Modelle sind schlichter als die Konzeptbilder. Das ausgeschnittene Haus hat mehr Einzelheiten (Fensterläden, Blumen, krumme Balken). Das ist Modellierarbeit je Gebäude, keine Frage des Verfahrens
- Im Dorf mischen sich drei gerenderte Modelle mit 35 ausgeschnittenen Bildern. Das wirkt uneinheitlich, bis alle Modelle da sind
- Hungrige Pidis sehen im neuen Aussehen wie alle anderen aus (bisher: blass). Dafür braucht es eine eigene Bewegung. Der Helm der Steinmetze fehlt

## Was der volle Umbau bedeutet

- Rund 45 Modelle und 9 Pidi-Bewegungen. Renderzeit zusammen etwa 2 Stunden, die Arbeit steckt im Modellieren
- Alles in vierfacher Auflösung wären rund 34 Millionen Pixel, das ist für Handys zu viel Grafikspeicher. Lösung: zwei Größen aus denselben Modellen rendern (vierfach für große Bildschirme, zweifach fürs Handy) und beim Start wählen. Noch nicht gebaut

## Entwurf der Bedienung

`bedienung/entwurf_1_spielbild.jpg` und `bedienung/entwurf_2_gebaeudekarte.jpg`, jeweils „heute“ über „Entwurf“, mit Ercans echtem Dorf als Hintergrund. Quelle zum Ändern: `bedienung/quelle/` (HTML, `python foto.py blatt1.html ziel.jpg`).

- Spielbild: 6 feste Elemente statt bis zu 21. Wunsch-Band, freie Pidis, höchstens 3 Waren (nur was der Wunsch braucht, rot was fehlt), Sterne mit Menü, Bauen, Überblick. Hinweis nur als Sprechblase, wenn etwas klemmt
- Gebäude-Karte: hängt am Gebäude statt als Leiste über die ganze Breite. Bild, Name, Rezept in Bildern, höchstens eine Zeile Text, Zehnerkiste, drei Knöpfe mit Bild
- Der Entwurf ist ein Bild. Im Spiel ist davon nichts gebaut

## Offen, für Ercan

1. Reicht die Messlatte als Richtung, oder sollen die Modelle erst mehr Einzelheiten bekommen (dann zuerst das Haus als Muster)?
2. Passt Pidi so (Form, Gesicht, Größe im Dorf)?
3. Bedienung wie im Entwurf bauen?
