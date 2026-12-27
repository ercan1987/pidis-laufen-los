# Stand

27.12.2026: Prototyp mit fünf Leveln, online. **Neuer Chat? Zuerst diese Datei lesen.**

- Spielbar: https://ercan1987.github.io/pidis-laufen-los/ · Repo `ercan1987/pidis-laufen-los` (öffentlich), GitHub Pages aus `docs/` auf `main`
- Original (Unity), Vorentwicklung und Konzept: privates Repo `ercan1987/pidis-world`, dort `docs/GAMEDESIGN.md`

## Worum es geht

Ercans Studienprojekt „Pidi's World“ neu gedacht. Sein Urteil zum Original: hat „absolut keinen Spaß gemacht“. Ziel ist ein richtig gutes Spiel mit Mathe-Elementen, das Kindern Freude an Mathe macht. Leitsatz: Die Zahl ist das Spielzeug, das Spiel stellt nie eine Aufgabe.

## Was drin ist

- Titelbild, Levelkarte, fünf Level, Spielstand im Browser, Ton an/aus, Hoch- und Querformat
- Ablauf: Maschinen ziehen oder antippen → Start → Horde läuft → Rakete → Planet oder Bruchlandung → umbauen. Die Aufstellung bleibt dabei stehen
- **Drei Planeten je Level** statt einer Zielzahl. Jeder gibt einen Stern, einer genügt fürs nächste Level
- Pannen: Bauchlandung mit Fallschirmen, zu hoch (Ente, nur Level 2 mit 14), zu wenige für die Brücke
- Zahlen sichtbar an der Horde, als Kette unten, als Zehnerreihen an der Rakete und als Zahlenstrahl beim Flug

| Level | Pidis | Maschinen | Planeten |
| --- | --- | --- | --- |
| 1 | 3 | +2, +5 | 5, 8, 10 |
| 2 | 4 | +1, +3, +6 | 7, 10, 13 |
| 3 | 4 | +6, ×2 | 8, 14, 20 |
| 4 | 5 | ×2, +4, Brücke −3 | 7, 11, 12 |
| 5 | 4 | +5, ×2, ×3, Brücke −6 | 18, 23, 42 |

## Nächster Schritt

**Richtungswechsel (27.12.2026):** Ercan findet den Prototyp „immer noch viel zu langweilig“. Es soll ein **Aufbauspiel in Iso-Perspektive** werden, ultraleicht für Erstklässler, hochkomplex für die Oberstufe. Den Prototyp nicht weiter ausbauen.

Den ersten Insel-Entwurf (`konzept/AUFBAUSPIEL.md`) fand er „viel zu eindimensional“: zu wenig Möglichkeiten. Er will Rohstoffe wie in einem echten Aufbauspiel und für jede Klasse 1 bis 13 so viel Abwechslung, dass jede Klasse ein eigenständiges Spiel sein könnte. **Erst definieren und intensiv ausarbeiten, noch nicht bauen.**

**Aktuelles Konzept: `konzept/PLANETEN.md`** (13 Planeten, gemeinsamer Kern mit zwölf Systemen, Steckbrief je Klasse, Lehrplan NRW). Wartet auf Ercans Rückmeldung zu den vier offenen Entscheidungen am Ende. Danach: Feindesign für einen Planeten (alle Gebäude, Rezepte, Wünsche mit Zahlen), erst dann Bau.

## Aufbau

- `scripts/level.gd`: Level als Daten und die Rechenregel. Neues Level: Zeile in `ALLE`
- `scripts/horde.gd`: Lauf der Horde, reine Rechnung ohne Bild
- `scripts/wiese.gd` (Bauen und Laufen), `flug.gd` (Rakete), `karte.gd` (Titel, Karte). Alle erben Knöpfe und Größen von `schirm.gd`, `main.gd` wechselt
- `scripts/mal.gd`: Zeichenhilfen. `standbild.gd`: Hintergrund nur einmal zeichnen
- `tools/`: `ausschneiden.py` (Figuren aus den Originalbildern), `bilder.py`, `klaenge.py`

## Testen und veröffentlichen

- `godot --headless --path . --script tests/regeln.gd`: spielt alle Aufbauten jedes Levels durch (268 Läufe) und prüft, ob jeder Planet erreichbar ist
- `python tests/web.py /tmp 1280x720 "bild 1;klick 1130 650;warte 5;bild 2" "?level=3"`: echter Browser mit Bildern
- `?level=4` in der Adresse springt direkt in ein Level
- `sh web/bauen.sh` baut mit Godot 4.8 nach `docs/`, danach committen und pushen

## Regeln

- Nie falsche Mathe zeigen: keine Kette wie „3 + 2 = 5 + 5 = 10“, kein „4 − 6 = 0“. Kein Pluszeichen als Bediensymbol
- Kein „Falsch“, kein rotes Kreuz, kein Zeitdruck, wenig Text
- Nur eigene oder frei nutzbare Inhalte. Myriad Pro, Bensound-Musik, die alten Klänge und das Hochschullogo bleiben draußen
- Kreise über `Mal.punkt` zeichnen, nicht mit `draw_circle`: sonst ruckelt es am Handy
