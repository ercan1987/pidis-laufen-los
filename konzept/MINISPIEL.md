# Minispiel „Pidis laufen los“

Stand 27.12.2026. Das ist das erste Spiel dieses Projekts (der Prototyp mit fünf Leveln). Ercan am 27.12.2026: Es darf nicht verloren gehen und soll als Minispiel ins Aufbauspiel, mit Sternsystem und hunderten Leveln bis zu komplizierten Formeln in Klasse 13.

## Spielidee

Eine Horde Pidis läuft einen Weg entlang zur Rakete. Auf dem Weg stehen Plätze für Maschinen. Jede Maschine ist eine Funktion: x Pidis laufen hinein, f(x) kommen heraus. Die Zahl der Pidis in der Rakete ist die Flughöhe. Jedes Level hat drei Planeten auf drei Zahlen, also drei Lösungen und drei Sterne.

Mathematisch ist das Verkettung von Funktionen. In Klasse 1 heißt das „erst +2, dann +5“, in Klasse 12 „erst ableiten, dann integrieren“.

## Umfang

- **260 Level:** 13 Klassen mit je 20 Leveln, 780 Sterne
- Jede Klasse ist von Anfang an offen. In einer Klasse öffnet ein Stern das nächste Level
- Die fünf Level des Prototyps sind erhalten: Klasse 1 Level 1 und 2, Klasse 2 Level 1 bis 3
- Einstieg: Knopf „Minispiel“ auf der Planetenkarte. Direkt: `?lauf=8` (Levelwahl Klasse 8), `?level=141` (Level 141 von 260)

## Maschinen je Klasse

| Klasse | Zahlen bis | Maschinen |
| --- | --- | --- |
| 1 | 20 | +, Brücke (−) |
| 2 | 100 | +, ×2, ×5, ×10, Brücke |
| 3 | 1000 | +, × (Einmaleins), : |
| 4 | 9999 | + bis 500, ×, ×10, ×100, : |
| 5 | 2000 | Klammern (x + 2) · 3, x², ×, :, + |
| 6 | 1000 | Brüche · ½, · ¾, · ⅔, · 3/2, dazu ×, :, + |
| 7 | 2000 | Prozent: 25 % davon, +20 %, −25 %, dazu ×, + |
| 8 | 3000 | lineare Terme 2x + 3, (x + 2) · 3, (x + 1)² |
| 9 | 5000 | x², √x, x² − 4x + 5, √(x² + 9), lineare Terme |
| 10 | 9999 | 2ˣ, 3ˣ, log₂ x, log₃ x, lg x, x² |
| 11 | 9999 | Ableitung (x³)′, quadratische Terme, Betrag \|x − 12\| |
| 12 | 9999 | Integral ∫₀ˣ 3t² dt, Ableitung, 2ˣ, log₂ x, (x über 2) |
| 13 | 9999 | (x über 2), (x über 3), 1 + 2 + … + x, x!, Rest beim Teilen, alles aus 10 bis 12 gemischt |

Geht eine Rechnung nicht auf (17 : 4, √50, log₂ 48), gibt es eine Panne: Die Maschine qualmt, niemand wird bestraft, man baut um.

## Wie die Level entstehen

`tools/lauf_level.gd` würfelt je Level Startzahl und Maschinen aus der Liste der Klasse und probiert alle Aufbauten durch. Ein Level gilt nur, wenn:

- drei verschiedene Zahlen erreichbar sind: eine mit einem einzigen Teil (leicht), eine mittlere und eine, die alle Plätze braucht und nur auf einem Weg zu erreichen ist (schwer)
- kein Teil überflüssig ist (ab Level 16 darf eines in die Irre führen)
- höchstens 60 % der Aufbauten in einer Panne enden
- keine Zahl den Zahlenraum der Klasse verlässt

Innerhalb einer Klasse wachsen die Level: 2 Plätze und 2 Teile am Anfang, 4 Plätze und 4 Teile am Ende, ab Level 9 manchmal ein festes Hindernis auf dem Weg.

## Was man sieht

- Bis 30 Pidis läuft jeder einzeln, bei +, − und × sieht man jedem zu (Höhle, Brücke, Kanone)
- Bei Formeln und großen Zahlen springt die ganze Horde in die Maschine und das Ergebnis kommt heraus. Mehr als 30 Pidis laufen nie gleichzeitig, die Zahl darüber stimmt trotzdem
- Unten läuft der Rechenweg mit: Zahl, Maschine, Zahl. Bewusst ohne Gleichheitszeichen
- Beim Flug passt sich der Zahlenstrahl an: bis 46 in Einerschritten, darüber in 2er-, 5er-, 10er-Schritten und so weiter

## Noch nicht drin

- Negative Zahlen (Klasse 7), Brüche und Kommazahlen als Ergebnis, Trigonometrie, Vektoren, Stochastik
- Eigene Bilder je Maschine: Alles außer Höhle und Brücke sieht aus wie die Kanone, nur das Schild unterscheidet sich
- Die Level sind erzeugt und per Rechner geprüft, aber nicht von Hand durchgespielt. Ob jedes einzelne Spaß macht, ist offen
- Verbindung zum Aufbauspiel (zum Beispiel Sterne als Belohnung im Dorf)

## Prüfung

`godot --headless --path . -s tests/lauf.gd`: Rechenregel an 44 von Hand gerechneten Beispielen, jedes der 260 Level auf drei erreichbare Planeten, jedes Schriftzeichen jeder Aufschrift, und 1040 echte Läufe der Horde, die auf dieselbe Zahl kommen müssen wie die Rechnung.

## Erklärung nach dem Flug (28.12.2026)

Ercan: „Beim Minispiel brauchen wir vielleicht, nachdem die Rakete hochgeflogen ist und es entweder geschafft hat oder abgestürzt ist, noch die genaue Erklärung. Ich habe keine Ahnung, was bei Klasse 13 abgeht.“

- Auf der Ergebnistafel steht jetzt immer der **Rechenweg dieses Laufs** in einer Zeile: Zahl, Maschine, Zahl, Maschine, Zahl (`Flug._male_kette`)
- Das **Fragezeichen** daneben öffnet „So wurde gerechnet“ (`Flug._male_erklaerung`): je Maschine ihr Schild, ein Satz in einfachen Worten und die Rechnung mit den Zahlen dieses Laufs. „Alles klar“ schließt
- Die Sätze stehen in `Level.erklaere(teil, x)` für alle 23 Maschinenarten, von „2 kommen dazu“ bis Ableitung („Hochzahl nach vorn, um 1 kleiner“) und Integral („Fläche unter der Kurve, Ableitung rückwärts“). Für Pannen gibt es den Grund statt eines Ergebnisses („lässt sich nicht ohne Rest teilen“, „mehr als 9999 passen nicht auf die Wiese“)
- Regel „nie falsche Mathe“ ist geprüft (`tests/lauf.gd`): Für jede der Maschinen aus allen 260 Leveln und jede Zahl von 1 bis 150 endet die Rechnung genau mit dem Ergebnis, und bei einer Panne steht nie ein Ergebnis da
- Hochzahlen und Wurzeln der Rechnung stehen in der Formelschrift (die Titelschrift setzt Hochzahlen falsch)
- Offen: Die Erklärung gibt es nach dem Flug, noch nicht nach einer Panne auf der Wiese (dort steht nur der kurze Spruch). Im Testbrowser geprüft: Klasse 13 Level 1 (Treffer und zu hoch) und Klasse 12 Level 8 (x über 2, Ableitung, Integral), quer 1280 x 720. Hochkant und echtes Gerät nicht geprüft
