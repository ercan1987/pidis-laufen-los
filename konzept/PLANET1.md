# Planet 1 „Apfelrund“: Feindesign und Stand

Stand 27.12.2026. Das ist der erste gebaute Planet (Klasse 1). Die Tabellen unten kommen direkt aus den Spieldaten, sie stimmen also immer mit dem Spiel überein.

## Was gebaut ist

Ein Aufbauspiel in Schrägsicht auf einer Insel mit 376 Feldern.

- **Vorkommen** zeigen ihre Stücke: 5 Äpfel am Baum, 4 Stämme an der Tanne. Gepflückte Stücke wachsen nach.
- **Sammelhütten** arbeiten nur in ihrem Umkreis. Wo man sie hinstellt, entscheidet, was sie finden.
- **Pidis sind Bewohner und Arbeitskräfte.** Jede Hütte und Werkstatt braucht einen Pidi. Wer frei ist, trägt und baut. Ein Pidi bleibt immer frei.
- **Tragen:** Ein Pidi trägt höchstens 5 Dinge, als Turm auf dem Kopf.
- **Zehnerkiste:** Alles lagert in Kisten mit 2 × 5 Fächern. Die Kapsel hat je Sorte eine Kiste, ein Lager 4 Kisten.
- **Baustellen** zeigen jedes Stück, das noch fehlt, als blasses Bild.
- **Häuser** haben einen Korb. Jeder Pidi isst am Morgen 1 Frucht. Ab Stufe 2 will das Haus dazu 1 Saft, ab Stufe 3 noch 1 Kuchen. Ist der Korb gefüllt, zieht ein neuer Pidi ein.
- **Werkstätten** mit Rezepten, **Wege** (Pidis laufen fast doppelt so schnell), **Tag und Nacht** (80 Sekunden).
- **Wolken:** Am Anfang sieht man nur die Lichtung am Landeplatz mit Apfelbäumen und Tannen. Sechs Wolken decken den Rest zu. Wegpusten kostet Waren aus dem Lager. Darunter liegen neue Vorkommen (Felsen, Beeren, Blumen) und je ein Geschenk mit Waren der nächsten Stufe. Schilder über den Wolken zeigen, was darunter wächst und was es kostet: Volle Stücke liegen schon im Lager, blasse fehlen noch.
- **Geschichte** mit 33 Wünschen bis zum Raketenstart, danach freies Bauen. Dazu 6 Knobelziele.
- **Mathe-Linse** (Lupe): zeigt an jedem Vorkommen die Zahl und bei jeder Lagerbewegung die Rechnung, zum Beispiel 8 + 5 = 13.
- **Versetzen** jedes Gebäudes ohne Kosten. Abreißen gibt das Material zurück, solange im Lager Platz ist.

## Regeln für Klasse 1

- **Zahlenraum bis 20.** Mehr als 20 von einer Sorte passt nicht ins Dorf, mehr als 20 Pidis ziehen nicht ein, die teuersten Bauten kosten 20 von einer Sorte. Einzige Ausnahme: Die Sterne zählen weiter (33 Wünsche und 6 Knobelziele).
- **Jede Zahl ist ein Haufen Dinge.** Kosten, Vorrat und Bedarf erscheinen als Stücke in Fünfer- und Zehnergruppen.
- **Das Spiel fragt nie etwas ab.** Wer zählt und rechnet, baut schneller.
- **Pannen statt Strafen:** Hungrige Pidis laufen langsamer, niemand verschwindet. Ein Schild zeigt, was fehlt.
- **Keine Sackgasse:** Die Holzhütte kostet nichts und bekommt immer einen Pidi. Die Kapsel hat für jede Sorte Platz.

## Mathe, die darin steckt

| Lehrplan Klasse 1 | Wo im Spiel |
| --- | --- |
| Mengen bis 20 erfassen | Stücke an Vorkommen, im Korb, auf der Baustelle |
| Zehnerbündelung | Zehnerkiste: 12 Äpfel sind eine volle Kiste und 2 |
| Plus und Minus | Träger bringen und holen: 8 + 5 = 13, 13 − 2 = 11 (Mathe-Linse) |
| Ergänzen | Baustelle: 6 von 10 Stämmen liegen da, 4 fehlen. Wolke: 7 von 10 Steinen sind im Lager, 3 fehlen |
| Verdoppeln | Säge: aus 1 Stamm werden 2 Bretter |
| Zerlegen | 5 tragen, wenn 8 gebraucht werden: 5 und 3 |
| Mehr, weniger, gleich | Reicht der Korb für alle im Haus? |

## Noch nicht gebaut (aus dem Steckbrief in PLANETEN.md)

- Gabelungen, an denen man Mengen auf zwei Häuser verteilt
- Spiegelteich (verdoppeln) und Wippe (gerecht teilen)
- Muster bei Zäunen und Beeten
- Turmuhr mit Öffnungszeiten
- Formenhäuser aus Dreieck, Quadrat, Kreis
- Igel und kullernde Äpfel als sichtbare Pannen
- Sammelhütte auf eine Sorte einstellen

## Zahlen aus den Probespielen

Der Probespieler in `tests/dorf.gd` spielt die ganze Geschichte durch:

| Tempo des Spielers | Spielzeit bis zum Raketenstart |
| --- | --- |
| handelt sofort | 8 Minuten |
| eine Tat pro Minute | 20 Minuten |
| eine Tat alle 4 Minuten | 80 Minuten |

Am Ende stehen 13 Pidis und rund 21 Gebäude. Ein Kind wird länger brauchen, das ist noch nicht gemessen.

## Tabellen


<!-- Erzeugt mit tools/feindesign.gd aus scripts/daten.gd. Nicht von Hand ändern. -->

### Vorkommen

| Vorkommen | gibt | Stücke höchstens | ein Stück wächst nach in |
| --- | --- | --- | --- |
| Apfelbaum | Äpfel | 5 | 9 s |
| Beerenbusch | Beeren | 3 | 14 s |
| Blumenwiese | Blumen | 2 | 18 s |
| Tanne | Stämme | 4 | 11 s |
| Felsen | Steine | 6 | 11 s |
| Teich | nichts (Schmuck der Insel) | – | – |

### Gebäude

| Gebäude | Kosten | braucht Pidi | Was es tut |
| --- | --- | --- | --- |
| Landekapsel | nichts | nein | Start: Wohnung für 3 Pidis, Lager mit einer Zehnerkiste je Sorte |
| Weg | nichts | nein | Pidis laufen darauf fast doppelt so schnell |
| Haus | 4 Stämme | nein | Wohnung für 2, 3, 4 Pidis (Stufe 1, 2, 3) |
| Sammelhütte | 3 Stämme | ja | sammelt Äpfel, Beeren, Blumen im Umkreis von 3 Feldern, je Sorte eine Zehnerkiste |
| Holzhütte | nichts | ja | sammelt Stämme im Umkreis von 3 Feldern, je Sorte eine Zehnerkiste |
| Steinhütte | 4 Stämme | ja | sammelt Steine im Umkreis von 3 Feldern, je Sorte eine Zehnerkiste |
| Lager | 6 Stämme + 4 Steine | nein | 4 Zehnerkisten, je Kiste eine Sorte |
| Säge | 5 Stämme + 3 Steine | ja | 1 Stamm → 2 Bretter in 4 s |
| Brunnen | 6 Steine | nein | 1 Wasser alle 6 s, hält 5 |
| Saftpresse | 6 Bretter + 4 Steine | ja | 2 Äpfel + 1 Wasser → 1 Saft in 6 s |
| Backstube | 8 Bretter + 6 Steine | ja | 3 Beeren + 1 Apfel → 1 Kuchen in 8 s |
| Blumenbeet | 3 Blumen + 1 Brett | nein | Schmuck: Ein Haus braucht Schmuck in der Nähe für Stufe 3 |
| Bank | 2 Bretter | nein | Schmuck: Ein Haus braucht Schmuck in der Nähe für Stufe 3 |
| Laterne | 2 Steine + 1 Brett | nein | Schmuck: Ein Haus braucht Schmuck in der Nähe für Stufe 3 |
| Baumhaus | 10 Stämme + 6 Steine | nein | Wahrzeichen in 3 Stufen (2 x 2 Felder) |
| Startrampe | 20 Steine + 20 Bretter | nein | Rakete, Proviant: 10 Saft + 10 Kuchen (2 x 2 Felder) |

### Ausbau

| Gebäude | auf Stufe 2 | auf Stufe 3 |
| --- | --- | --- |
| Haus | 4 Bretter + 2 Steine | 6 Bretter + 4 Steine und Schmuck in der Nähe |
| Baumhaus | 12 Bretter + 8 Steine + 4 Saft | 20 Bretter + 10 Blumen + 5 Kuchen |

### Wolken

Am Anfang liegt alles außer der Lichtung am Landeplatz (133 von 376 Feldern) unter sechs Wolken.

| Wolke | Wegpusten kostet | darunter wächst | im Geschenk |
| --- | --- | --- | --- |
| 1 | 5 Äpfel | Steine, Teich | 5 Steine |
| 2 | 10 Stämme | Stämme | 5 Bretter |
| 3 | 10 Steine | Beeren | 3 Saft |
| 4 | 10 Bretter | Blumen, Äpfel | 3 Kuchen |
| 5 | 5 Saft | Äpfel, Blumen, Teich | 10 Steine |
| 6 | 5 Kuchen | Beeren, Steine | 10 Bretter |

### Die Geschichte: 33 Wünsche

| Nr. | Wunsch | schaltet frei |
| --- | --- | --- |
| 1 | Baue eine Sammelhütte bei den Apfelbäumen | Sammelhütte |
| 2 | Sammle 5 Äpfel |  |
| 3 | Baue eine Holzhütte am Wald | Holzhütte |
| 4 | Baue ein Haus für neue Pidis | Haus |
| 5 | 5 Pidis sollen hier wohnen |  |
| 6 | Lege 5 Felder Weg | Weg |
| 7 | Puste die Wolke mit dem Stein weg | Wolken wegpusten |
| 8 | Baue eine Steinhütte am Felsen | Steinhütte |
| 9 | Sammle 6 Steine |  |
| 10 | Baue ein Lager | Lager |
| 11 | Sammle 12 Äpfel: eine volle Kiste und 2 |  |
| 12 | Baue ein zweites Haus |  |
| 13 | Baue eine Säge | Säge |
| 14 | Säge 6 Bretter |  |
| 15 | Baue einen Brunnen | Brunnen |
| 16 | Baue eine Saftpresse | Saftpresse |
| 17 | Presse 4 Saft |  |
| 18 | Mach ein Haus größer | Haus Stufe 2 |
| 19 | 8 Pidis im Dorf |  |
| 20 | Baue das große Baumhaus | Baumhaus |
| 21 | Puste die Wolke mit den Beeren weg |  |
| 22 | Sammle 9 Beeren |  |
| 23 | Baue eine Backstube | Backstube |
| 24 | Backe 3 Kuchen |  |
| 25 | Puste die Wolke mit den Blumen weg |  |
| 26 | Mach das Dorf schön: ein Blumenbeet | Blumenbeet, Bank, Laterne |
| 27 | Ein Haus für 4 Pidis | Haus Stufe 3 |
| 28 | Baue eine Hütte ins Baumhaus | Baumhaus Stufe 2 |
| 29 | 12 Pidis im Dorf |  |
| 30 | Schmücke das Baumhaus zum Fest | Baumhaus Stufe 3 |
| 31 | Baue die Startrampe | Startrampe |
| 32 | Pack ein: 10 Saft und 10 Kuchen |  |
| 33 | Starte die Rakete! |  |

### Knobelziele

- Zwei volle Kisten: 20 Äpfel
- 3 Tage lang alle satt
- Eine lange Straße: 20 Felder Weg
- 3 Häuser für 4 Pidis
- 20 Pidis im Dorf
- Alle 6 Wolken weg
