# Stil: Concept Art in drei Richtungen, Probe der Knetwelt

Stand 27.12.2026. **Ercan hat sich für A, die Knetwelt, ausgesprochen** („Ich finde die Knetwelt richtig cool!“). Seitdem gibt es eine Probe im echten Spiel, zum Umschalten neben dem bisherigen Aussehen.

**Die Probe hat Ercan nicht überzeugt:** zu niedrig aufgelöst, weißer Rand, Messlatte ist Clash of Clans, Pidi ohne Beine und schön animiert, Bedienung überladen. Er will erst eine vollständige Analyse, bevor weitergebaut wird. Die steht in `KNETWELT_ANALYSE.md` (Ursachen gemessen, drei Wege, Empfehlung: 3D-Modelle zu Bildern rendern). Der Herstellweg unten (Ausschneiden aus erzeugten Blättern) ist damit überholt und nur noch für die Probe von Belang.

## Probe der Knetwelt im Spiel

- Ansehen: https://ercan1987.github.io/pidis-laufen-los/?insel=1&knete=1 (ohne `&knete=1` sieht alles aus wie bisher, der Spielstand ist derselbe)
- Vergleich als Bild: `stil/knete/probe_vorher_nachher.jpg`
- In Knete sind 38 Bilder: Pidi und Pidi im Raumanzug, Landekapsel, Haus in drei Stufen, Baustelle, Sammelhütte, Holzhütte, Steinhütte, Lager, Säge, Brunnen, Saftpresse, Backstube, Bank, Laterne, Blumenbeet, Apfelbaum, Tanne, Felsen, Beerenbusch, Blumenwiese, Teich, Geschenk, alle neun Waren, Stern und Hammer. Dazu Wiese ohne Schachbrett, Wege aus einem Stück, Wolken ohne Umriss
- Noch im alten Aussehen: Baumhaus, Startrampe, Rakete, große Baustelle, Pidi mit Helm (zeigt den normalen Knet-Pidi), Leisten, Tafeln und Knöpfe, Planetenkarte, Minispiel
- Die Stücke zum Zählen (Äpfel am Baum, Stämme an der Tanne) zeichnet weiter das Programm, jede Zahl stimmt
- Entschieden von Ercan (27.12.2026): Pidi hat keine Beine. Die Probe zeigt ihn noch mit Füßen
- Auf dem Blatt gibt es Pidi auch winkend, tragend, hämmernd und schlafend. Das Spiel nutzt bisher nur den laufenden Pidi

So entstehen die Knet-Bilder:

1. In Canva ein Blatt mit einzelnen Gegenständen auf hellem Grund erzeugen, als Vorlage das Knet-Blatt `MAHe8g1Fqlg` und das Inselbild `MAHe8qu76wI` mitgeben. Wichtig im Text: jeder Gegenstand einzeln mit Abstand, gleiche Schrägsicht, Bäume und Büsche ohne Früchte
2. Blatt in voller Größe als PNG nach `konzept/stil/knete/` legen (`blatt_a.png`, `bausatz_2.png`). Canva-Bild von Bausatz 2: `MAHe8y0WFwM`, Dokument `DAHe892nnF8`
3. `python tools/knete.py` schneidet aus (Liste `TEILE`: Name im Spiel, Blatt, Nummer des Gegenstands, Zielbreite, Fußpunkt) und macht aus dem grauen Blattschatten einen weichen dunklen Schatten. `python tools/knete_teile.py BLATT PRÜFBILD` zeigt die Nummern
4. `python tools/atlas.py assets/roh_knete assets/bilder/atlas_knete` packt den Atlas. Im Spiel schaltet `Mal.stil == "knete"` um (`scripts/mal.gd`, `scripts/insel.gd`)

## Die drei Richtungen vom 27.12.2026

Ercans Vorgabe vom 27.12.2026: „Bevor wir eine Stilrichtung vorgeben, brauchen wir ein Concept Art mit allem Drum und Dran.“ Sein Urteil davor: „Alles sieht nach einem anderen Stil aus.“

Jede Richtung zeigt dieselbe Insel (Planet 1 mit allen Gebäuden, Vorkommen, Pidis bei der Arbeit, einer Wolke mit Schild) und ein Blatt mit Pidi in sechs Haltungen, sechs Gebäuden, Natur, Zehnerkiste und allen Waren.

![Übersicht](stil/uebersicht.jpg)

| | A · Knetwelt | B · Comic | C · Bilderbuch |
| --- | --- | --- | --- |
| Kurz | Spielzeug zum Anfassen, weiche Formen, Licht und Schatten | Dicke Linie, flache Farben, wie Aufkleber | Von Hand gemalt, warm, ohne harte Linien |
| Insel | `stil/insel_a.jpg` | `stil/insel_b.jpg` | `stil/insel_c.jpg` |
| Blatt | `stil/blatt_a.jpg` | `stil/blatt_b.jpg` | `stil/blatt_c.jpg` |
| Canva-Bild Insel | `MAHe8qu76wI` | `MAHe8srTdHE` | `MAHe8tQ5XkE` |
| Canva-Bild Blatt | `MAHe8g1Fqlg` | `MAHe8gD_KaU` | `MAHe8o-KW8U` |
| Pidi | als Knetfigur, bekommt kleine Füße | genau Ercans Zeichnung | gemalt, bekommt kleine Füße |
| Zählen (Äpfel, Kisten) | gut lesbar, Stücke wirken wie Rechenmaterial | am besten lesbar, auch klein auf dem Handy | weich, kleine Stücke verschwimmen eher |
| Nähe zum Spiel heute | weit weg | nah: heutige Gebäude sind schon so gezeichnet | weit weg |
| Aufwand bis alles einheitlich ist | hoch: jedes Bild einzeln erzeugen und freistellen, Pidi neu | niedrig: Gebäude angleichen, Pidi und Rakete bleiben | hoch: jedes Bild einzeln erzeugen, Leisten und Tafeln neu malen |

Alle sechs Bilder liegen in Canva im Dokument „Pidi's World – Concept Art“ (Design `DAHe8q__TQo`, https://canva.link/9ut91zvscoc2sr9), je Bild eine Seite, dort in voller Größe.

## Was die Bilder nicht können

- Die Zahlen stimmen nicht: Am Apfelbaum hängen mal 3, mal 5 Äpfel, die Zehnerkiste hat mal 8 Fächer. Im Spiel zeichnet das Programm jedes Stück einzeln, dort stimmt jede Zahl. Die Bilder zeigen nur das Aussehen.
- In A und C hat Pidi kleine Füße bekommen, obwohl die Vorlage keine hat. Das ist ein Zufall der Bilderzeugung, keine Entscheidung.
- Leisten, Tafeln und Knöpfe fehlen. Ein Bild vom ganzen Spielbildschirm folgt für die gewählte Richtung.

## Einschätzung (von Claude, zur Entscheidung für Ercan)

- **B** passt am besten zu dem, was Pidi's World ist: Ercans eigener Pidi bleibt unverändert, jedes Stück ist auch klein klar zu zählen, und der Weg dorthin ist kurz.
- **A** hat den stärksten ersten Eindruck und passt gut zu Mathe zum Anfassen. Dafür muss Pidi neu entstehen, und jedes der rund 50 Bilder muss einzeln erzeugt werden.
- **C** ist stimmungsvoll, aber auf dem Handy am schlechtesten lesbar.
- Eine Mischung geht: B als Grundlage, dazu die runden, dicken Formen und das weiche Licht aus A.

## Nächste Schritte zur Knetwelt

Überholt durch `KNETWELT_ANALYSE.md`, Abschnitt 7. Die alte Liste zur Erinnerung:

1. Ercans Urteil zur Probe und zur Frage nach Pidis Füßen (liegt vor, siehe oben)
2. Fehlende Bilder: Baumhaus in drei Stufen, Startrampe, Rakete, große Baustelle, Pidi mit Helm
3. Leisten, Tafeln und Knöpfe in Knete, danach Planetenkarte und Minispiel
4. Pidi je nach Tätigkeit: hämmern, tragen, schlafen
5. Knetwelt zum Standard machen, das alte Aussehen entfernen

## Wie die Bilder entstanden sind

- Mit Canva erzeugt (6 Bilder). Vorlagen: Ercans Pidi in drei Kleidern und seine Rakete (`stil/vorlage_pidi.png`, Canva `MAHe8kXEZdU`) und ein Bild aus dem Spiel (`stil/vorlage_spielbild.jpg`, Canva `MAHe8lPIJcE`)
- Inselbilder: beide Vorlagen plus Beschreibung der Insel, am Ende die Stilbeschreibung (A: Spielzeug-Diorama aus Knete und Filz, B: Vektor-Comic mit dicker gleichmäßiger Linie und flachen Farben, C: Gouache-Bilderbuch ohne harte Linien)
- Blätter: jeweils das Inselbild der Richtung und Ercans Pidi als Vorlage, vier Reihen (Pidi, Gebäude, Natur und Zehnerkiste, Waren)
- Die Dateien im Repo sind aus dem Canva-Dokument exportiert (1920 × 1080 und 1440 × 1080). Der Arbeitsbereich von Claude erreicht die Canva-Downloads nicht direkt: Die Bilder wurden in Ercans Chrome angezeigt und dort in zwei Hälften abgenommen
