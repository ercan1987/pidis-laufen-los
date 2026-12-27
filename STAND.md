# Stand

27.12.2026: **Planet 1 „Apfelrund“ und das Minispiel „Pidis laufen los“ (260 Level) sind gebaut und online.** Neuer Chat? Zuerst diese Datei lesen.

- Spielbar: https://ercan1987.github.io/pidis-laufen-los/ · direkt auf die Insel: `?insel=1`
- Repo `ercan1987/pidis-laufen-los` (öffentlich), GitHub Pages aus `docs/` auf `main`
- Original (Unity), Vorentwicklung: privates Repo `ercan1987/pidis-world`

## Worum es geht

Ercans Studienprojekt „Pidi's World“ neu gedacht: ein **Aufbauspiel in Schrägsicht**, das Kindern Freude an Mathe macht. 13 Planeten, einer je Klasse 1 bis 13, jeder ein eigenes Aufbauspiel auf einem gemeinsamen Kern. Leitsatz: Das Spiel stellt nie eine Aufgabe. Wer rechnet, baut besser.

- Gesamtkonzept: `konzept/PLANETEN.md` (Rahmen von Ercan am 27.12.2026 freigegeben: „Hört sich super an, lass es uns bauen“)
- Planet 1 im Detail, mit allen Zahlen: `konzept/PLANET1.md`
- Minispiel im Detail: `konzept/MINISPIEL.md`

## Was drin ist

- **Planetenkarte** mit 13 Planeten. Planet 1 ist spielbar, die anderen zeigen Klasse, Name und Spielart
- **Planet 1 „Apfelrund“ (Klasse 1):** Insel, 6 Vorkommen, 8 Sorten im Lager plus Wasser, 15 Gebäude, Pidis als Bewohner und Arbeitskräfte, Träger, Zehnerkisten, Baustellen, Häuser mit Korb in 3 Stufen, Wege, Tag und Nacht, 30 Wünsche bis zum Raketenstart, 5 Knobelziele, Mathe-Linse, Versetzen und Abreißen, Spielstand im Browser
- Hoch- und Querformat, Tippen, Ziehen, Mausrad, zwei Finger zum Zoomen
- **Bauen:** Das gewählte Gebäude steht sofort zur Probe auf der Insel, alle freien Felder leuchten. Verschieben mit dem Finger, bauen mit dem Haken oder Tipp aufs Gebäude (Ercans Wunsch vom 27.12.2026: sehen, wo man bauen kann, und vor dem Bauen verschieben)
- **Minispiel „Pidis laufen los“:** Das erste Spiel (der Prototyp) ist jetzt Teil dieses Spiels, Knopf „Minispiel“ auf der Planetenkarte. 13 Klassen mit je 20 Leveln, drei Sterne je Level, Maschinen von +2 bis Integral. Ercans Vorgabe vom 27.12.2026: Das alte Spiel darf nicht verloren gehen
- Der ursprüngliche Prototyp liegt unverändert im Branch `prototyp-laufen-los` und läuft weiter unter `/laufen-los/` (nicht mehr verlinkt)

## Entscheidungen

- 27.12.2026: Der Lauf-Prototyp war Ercan „immer noch viel zu langweilig“, der erste Insel-Entwurf „viel zu eindimensional“. Er will Rohstoffe wie in einem echten Aufbauspiel und je Klasse ein eigenständiges Spiel. Daraus entstand `konzept/PLANETEN.md`
- Angenommen, von Ercan nicht ausdrücklich bestätigt: Planet 1 zuerst, Gymnasium G9 als Maß ab Klasse 5, Name „Pidi's World“
- Klasse 1 heißt Zahlenraum bis 20: höchstens 20 von jeder Sorte und 20 Pidis. Nur die Sterne zählen weiter
- Keine Sackgassen: Holzhütte kostet nichts und bekommt immer einen Pidi, die Kapsel hat je Sorte eine Kiste

## Ercans Urteil zum Hauptspiel (27.12.2026)

Er verliert irgendwann die Übersicht, die Grafik wirkt uneinheitlich („alles sieht nach einem anderen Stil aus“), die Objekte stehen zu eng, und es fehlt die Motivation weiterzubauen: „teils sehr öde“.

Schon umgesetzt:
- Felder 25 % größer (halbe Feldbreite 80 statt 64, Bilder unverändert), dadurch Luft zwischen den Gebäuden
- Tanne und Felsen neu gezeichnet im Stil der übrigen Inselbilder (dunkle Umrisse, flache Farben). Ercans gemalte Tanne und sein Berg bleiben im Minispiel
- Weniger Schilder: Zehnerkisten an Hütten nur aus der Nähe, Kisten-Schild nur bei echtem Stau
- Überblick-Knopf (Häuschen) holt das ganze Dorf ins Bild

Fehler vom 27.12.2026 („Obwohl es genug Äpfel gibt, werden sie nicht geliefert“, Backstube ohne Apfel), behoben:
- Ursache nachgestellt: Bei knappen Äpfeln nahmen Häuser und die zuerst gebaute Werkstatt alles, die Backstube bekam nie einen Apfel (10 Minuten Test: 14 Saft, 0 Kuchen). Dazu zeigten die Hüttenbilder gemalte Äpfel, die es nicht gab
- Jetzt: Häuser bekommen zuerst nur, was für die nächste Mahlzeit fehlt, und nehmen die Frucht, von der mehr da ist. Werkstätten werden nach Füllstand bedient, die leerste zuerst. Apfelbäume wachsen schneller nach (9 statt 12 Sekunden). Gleicher Test: 18 Saft, 20 Kuchen
- Zugebaute Gebäude halten niemanden mehr auf, zeigen ein Schild und lassen sich nicht mehr versehentlich zubauen (`Dorf.sperrt`)
- Tipp unter dem Wunsch, wenn einer Werkstatt eine Zutat fehlt und im Dorf keine mehr liegt
- Gemalte Vorräte an den Hütten entfernt: Was an einer Hütte liegt, zeigt nur noch die Zehnerkiste

Entschieden von Ercan (27.12.2026): Alle Motivations-Bausteine bauen, nacheinander. Vor einer Stilrichtung braucht es ein Concept Art „mit allem Drum und Dran“.

Vorgeschlagen:
- Stil: ein fester Stil für alles. Offen ist, ob Pidi und Rakete (Ercans Zeichnungen, feinere Linien) an die dicken Umrisse angepasst werden oder umgekehrt
- Motivation, in dieser Reihenfolge: (1) Insel liegt unter Wolken und wird Stück für Stück aufgedeckt, (2) Aufträge von Besuchern am Steg mit Belohnung, (3) Dorfstufen mit Geschenken, (4) mehr Leben: Namen, Feste, Wetter, Igel, (5) weniger Wartezeit am Anfang

## Nächste Schritte

1. Ercans Urteil zu Planet 1 abwarten: Macht Bauen, Tragen und Versorgen Spaß? Stimmt das Tempo?
2. Mit einem Kind testen (noch nicht geschehen)
3. Offene Teile von Planet 1, siehe `konzept/PLANET1.md`: Gabelungen, Spiegelteich und Wippe, Muster, Turmuhr, Formenhäuser, sichtbare Pannen
4. Minispiel: Ercans Urteil abwarten. Offen sind negative Zahlen, eigene Bilder je Maschine, Verbindung zum Dorf (siehe `konzept/MINISPIEL.md`)
5. Feindesign Planet 2 „Krümel“ (Backen und Laden, Geld, Uhr, Einmaleins), dann bauen

## Geprüft am 27.12.2026

- Probespieler ohne Fenster: Geschichte dreimal bis zum Raketenstart (9, 19 und 76 Minuten Spielzeit), Regeln in jeder Sekunde, zwei wilde Spiele, Speichern und Laden mittendrin: 0 Fehler
- Echter Browser (Chrome, 1280 × 720 und 390 × 844): Karte, die ersten 6 Wünsche von Hand geklickt, Weg malen, Tafeln aller Gebäudearten, Raketenstart, Sternenliste, Mathe-Linse, zurück zur Karte, altes Spiel
- Minispiel im Browser: Levelwahl quer und hochkant, Klasse 8 Level 1 (2 → 5 → 24) und Klasse 10 Level 20 (2 → 4 → 16 → 80 → 6400) von Hand gebaut und bis zur Landung gespielt
- **Nicht geprüft:** echtes Handy, Zoomen mit zwei Fingern, Ton nach Gehör, ein Kind am Spiel. Im Minispiel sind nur 2 der 260 Level im Browser gespielt, die übrigen nur vom Rechner

## Aufbau

- `scripts/daten.gd`: alles, was Planet 1 ausmacht (Dinge, Vorkommen, Gebäude, Wünsche, Knobelziele). Neue Gebäude und Wünsche hier eintragen
- `scripts/dorf.gd`: die Wirtschaft ohne Bild (Karte, Träger, Lager, Werkstätten, Häuser, Wünsche, Speichern). Läuft im Test ohne Fenster
- `scripts/insel.gd`: Insel malen, Kamera, Zeiger. `scripts/anzeige.gd`: Leisten und Tafeln
- Minispiel: `scripts/level.gd` (Maschinen als Funktionen, Rechenregel), `horde.gd` (Lauf ohne Bild), `wiese.gd` (Bauen und Laufen), `flug.gd` (Rakete), `laufkarte.gd` (Levelwahl). Level in `assets/lauf.json`, erzeugt von `tools/lauf_level.gd`
- `scripts/karte.gd`: Planetenkarte. `schirm.gd` (Knöpfe), `main.gd` (Wechsel, Eingabe), `mal.gd` (Zeichenhilfen), `stand.gd` (Spielstand), `klang.gd`
- Bilder: `tools/iso.py` zeichnet Gebäude, Natur, Dinge nach `assets/roh/`. Dort liegen auch Ercans Figuren (Pidi, Rakete, Tanne, Felsen). `tools/atlas.py` packt alles in `assets/bilder/atlas.png`
- Ein Planet = eigene Daten und eigene Regeln auf demselben Kern. Für Planet 2 wird `dorf.gd` in Kern und Planet geteilt

## Testen und veröffentlichen

- `godot --headless --path . -s tests/dorf.gd`: spielt die Geschichte dreimal durch (sofort, eine Tat pro Minute, eine Tat alle 4 Minuten), prüft dabei jede Sekunde die Regeln, dazu Einzelregeln und zwei wilde Spiele mit 3000 zufälligen Taten. Muss mit `FEHLER: 0` enden
- `godot --headless --path . -s tests/lauf.gd`: Minispiel, alle 260 Level lösbar, 1040 Läufe der Horde gegen die Rechnung. Muss mit `FEHLER: 0` enden
- `godot --headless --path . -s tools/lauf_level.gd` würfelt die Level neu (gleiche Saat, gleiches Ergebnis). Danach den Test laufen lassen
- `PIDIS_STAND=/tmp/b` davor schreibt Spielstände, `python tests/web.py /tmp/b 1280x720 "warte 2;bild a" "?insel=1" /tmp/b/stand23.json` lädt einen davon im echten Browser und macht Bilder
- `godot --headless --path . -s tools/feindesign.gd` schreibt die Tabellen für `konzept/PLANET1.md` neu
- Nach neuen Bildern: `python tools/iso.py && python tools/atlas.py`
- `sh web/bauen.sh` baut mit Godot 4.8 nach `docs/`, danach committen und pushen. `docs/laufen-los/` nicht anfassen

## Regeln

- Nie falsche Mathe zeigen. Rechnungen nur als vollständige, richtige Gleichung (8 + 5 = 13), nie als Kette
- Kein „Falsch“, kein rotes Kreuz, kein Zeitdruck, wenig Text, jede Zahl gehört zu sichtbaren Dingen
- Pannen statt Strafen: nichts geht kaputt, niemand verschwindet
- Nur eigene oder frei nutzbare Inhalte. Myriad Pro, Bensound-Musik, die alten Klänge und das Hochschullogo bleiben draußen
- Kreise über `Mal.punkt` zeichnen, Bilder über den Atlas: sonst ruckelt es am Handy
