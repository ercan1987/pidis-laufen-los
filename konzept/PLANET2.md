# Planet 2 · Keksplanet „Krümel“ (Klasse 2)

Feindesign der ersten Fassung, gebaut ab dem 28.12.2026 auf Ercans „ok lass uns nun Level 2 bauen“. Rahmen: `PLANETEN.md`, Steckbrief Planet 2. Tabellen im Spiel: `scripts/planet2.gd`. Probespieler und Regeln: `tests/dorf2.gd`.

## Was neu ist gegenüber Planet 1

| System | Im Spiel | Mathe darin (Klasse 2) |
| --- | --- | --- |
| **Backbleche** | In der Backstube wählt man die Blechform. 2 Reihen zu 5, 3 zu 4, 4 zu 6 | Malaufgabe als Bild: Reihen mal Spalten. 10, 12 und 24 Kekse |
| **Laden und Kasse** | Gäste kaufen 1 bis 5 Kekse zu je 2 Talern, zahlen mit der kleinsten passenden Münze (1, 2, 5, 10), der Rest kommt zurück | Einmaleins mit 2, Minus mit Übergang (10 − 6 = 4), Geld |
| **Taler** | Die größeren Gebäude kosten Taler. Die Kasse zahlt Baustellen von selbst, auch in Raten. Höchstens 100 Taler | Zahlen bis 100, sparen und ausgeben |
| **Hunderterregal** | Das Lager hat 10 Reihen zu 10. Von jeder Sorte gibt es höchstens 100 | Zehner und Einer, volle Reihen |
| **Uhr** | Der Tag läuft von 7 bis 19 Uhr (10 Sekunden je Stunde). Laden offen von 9 bis 17 Uhr. Jede volle Stunde ein Gast, um halb 3 die Ausflugsrakete mit 4 Gästen | Volle und halbe Stunden, Öffnungszeiten |
| **Handkarren** | Träger tragen 10 statt 5 | eine volle Reihe |

Geblieben ist der Kern von Planet 1: Vorkommen, Sammelhütten, Träger, Werkstätten, Häuser mit Korb, Wolken mit Geschenken, Wünsche, Knobelziele, Wahrzeichen, Rakete. Die Regeln vom 28.12.2026 gelten auch hier (volle Hütten schicken ihren Pidi tragen, freie Pidis pflücken für Baustellen, nichts lässt sich zubauen).

## Welt

Eine Keksinsel im Kakaomeer: Boden aus mintgrünem Zuckerguss, Ufer aus Keksrand. Auf der Lichtung stehen Waffelbäume und Kornfelder, unter den sechs Wolken liegen Zuckerfelsen, Kühe, Hühnernester und Bienenkörbe. Gäste sind Pidis von anderen Planeten (andere Farbe), sie landen an der Kapsel.

## Vorkommen

| Vorkommen | gibt | voll | wächst nach |
| --- | --- | --- | --- |
| Waffelbaum | Waffeln (Baustoff) | 6 | 9 s |
| Kornfeld | Korn | 8 | 6 s |
| Zuckerfels | Zucker (Baustoff, Backen) | 6 | 10 s |
| Milchkuh | Milch | 4 | 11 s |
| Hühnernest | Eier | 3 | 13 s |
| Bienenkorb | Honig | 3 | 14 s |

## Gebäude

| Gebäude | Kosten | Was es tut |
| --- | --- | --- |
| Landekapsel | – | 3 Pidis, eine Reihe je Sorte. Start: 12 Kekse, 8 Waffeln |
| Waffelhütte | nichts | sammelt Waffeln |
| Erntehütte | 3 Waffeln | sammelt Korn |
| Zuckerhütte | 4 Waffeln | sammelt Zucker |
| Lebkuchenhaus | 4 Waffeln · Stufe 2: 4 Lebkuchen, 6 Zucker · Stufe 3: 8 Lebkuchen, 20 Taler | 2, 3, 4 Pidis. Korb: Kekse, ab Stufe 2 Milch, ab Stufe 3 Honig |
| Mühle | 6 Waffeln, 4 Zucker | 1 Korn → 2 Mehl, 4 s |
| Backstube | 8 Waffeln, 6 Zucker | Bleche, fasst 30 Kekse |
| Hunderterregal | 10 Waffeln, 6 Zucker | 10 Reihen zu 10 |
| Laden | 10 Waffeln, 8 Zucker | verkauft Kekse zu 2 Talern, hält 20 vor |
| Turmuhr | 8 Waffeln, 8 Zucker, 10 Taler | Schmuck, zeigt die Uhr in der Leiste |
| Hof | 6 Waffeln, 6 Mehl | sammelt Milch und Eier |
| Imkerei | 6 Waffeln, 10 Taler | sammelt Honig |
| Lebkuchenbäckerei | 8 Waffeln, 8 Zucker, 15 Taler | 2 Mehl + 1 Honig → 2 Lebkuchen, 8 s |
| Zuckerstange, Bonbonbeet, Bank | 3 Zucker · 2 Zucker, 1 Honig · 2 Waffeln | Schmuck |
| Lebkuchenschloss (2 × 2) | 10 Lebkuchen, 10 Zucker · Stufe 2: 20 Lebkuchen, 30 Taler · Stufe 3: 30 Lebkuchen, 10 Honig, 50 Taler | Wahrzeichen |
| Startrampe (2 × 2) | 30 Waffeln, 30 Zucker, 40 Taler | Proviant: 50 Kekse, 20 Milch |

### Bleche

| Blech | Zutaten | Dauer | Kekse | Kekse je Mehl |
| --- | --- | --- | --- | --- |
| 2 Reihen zu 5 | 2 Mehl, 1 Zucker | 6 s | 10 | 5 |
| 3 Reihen zu 4 (Wunsch 17) | 3 Mehl, 1 Zucker | 7 s | 12 | 4 |
| 4 Reihen zu 6 (Wunsch 23) | 4 Mehl, 2 Zucker, 1 Ei | 12 s | 24 | 6 |

Das mittlere Blech ist schneller, aber braucht mehr Mehl je Keks. Das ist Stoff zum Tüfteln.

## Wolken

Preise: 10 Waffeln · 10 Zucker · 20 Kekse · 20 Mehl · 30 Kekse · 10 Lebkuchen. Geschenke: 10 Zucker · 10 Mehl · 5 Milch · 5 Honig · 5 Lebkuchen · 20 Kekse.

## Geschichte und Knobelziele

39 Wünsche, von „Baue eine Waffelhütte“ über Mühle, Backstube, Regal, Laden, „Verdiene 20 Taler“, die drei Bleche, Turmuhr, Hof, Imkerei, Lebkuchen, Schloss in 3 Stufen bis zur Rakete zu Planet 3. Knobelziele: 100 Kekse im Regal, 3 Tage alle satt, 100 Taler, 3 Häuser für 4, 30 Pidis, alle 6 Wolken weg. Wortlaut in `scripts/planet2.gd`.

## Im Spiel (gebaut am 28.12.2026)

Spielbar über die Planetenkarte („Klasse 2: Krümel“) oder direkt mit `?insel=2`. Eigener Spielstand (`dorf2`), Planet 1 bleibt unberührt.

- **Modelle:** `tools/blender/keks3d.py`, Bilder in `assets/roh_p2_k4/`, eigener Bildsatz `assets/bilder/atlas_p2_k4` und `atlas_p2_k2`. Er wird erst geladen, wenn man Planet 2 betritt (`Mal._lade_planet`). Sechs Vorkommen, 16 Gebäude (Haus in 3 Stufen), Lebkuchenschloss in 3 Stufen, 10 Waren. Von Planet 1 geliehen: Bank, Startrampe, Landekapsel, Baustellen, Rakete
- **Welt:** Farben in `P2.FARBEN` (mintgrüner Boden, Keksufer, Kakaomeer, Wege aus Waffel, Wolken aus Zuckerwatte), Zuckerstreusel statt Gras
- **Backstube:** Auf der Karte am Gebäude stehen die drei Bleche als Felder aus Keksen, darunter die Malaufgabe („2 · 5“, mit Mathe-Linse „2 · 5 = 10“). Noch gesperrte Bleche tragen ein Schloss
- **Laden:** Schild „Offen“ oder „Zu“ am Gebäude, Gäste in anderen Farben mit einer Blase voller Kekse (so viele wollen sie). Beim Verkauf schwebt „+6“ mit Taler, mit Mathe-Linse die Rechnung „3 · 2 = 6“ und das Rückgeld „10 − 6 = 4“. Die Karte am Laden zeigt Auslage, Kasse und die letzte Rechnung
- **Regal und Kapsel:** je Sorte ein Hunderterfeld (10 Reihen zu 10)
- **Leiste:** Taler-Schild, sobald der Laden frei ist. Uhr mit Zeigern, sobald die Turmuhr steht (grüner Rand = Laden offen, mit Mathe-Linse auch die Uhrzeit in Ziffern)
- **Offen:** Am Anfang reichen die 15 Kekse etwa 4 Spieltage (8 Minuten). Wer länger bis zur Backstube braucht, sieht Hunger (langsamere Pidis, kein Zuzug), bis die ersten Kekse gebacken sind. Mit einem Kind beobachten, sonst mehr Startkekse

## Zahlen aus den Probespielen (28.12.2026)

- Eine Tat je Sekunde: Raketenstart nach 847 Sekunden (8 Spieltage), 17 Pidis, 35 Gebäude, 69 Gäste, 137 Kekse verkauft
- Eine Tat alle 45 Sekunden: Start nach 1531 Sekunden (13 Tage)
- Die Kasse steht ab Tag 3 oft bei 99 oder 100 Talern. Geld ist also reichlich. Wenn das zu leicht ist: Preise selbst festlegen (steht im Steckbrief) oder mehr Dinge für Taler

## Noch nicht gebaut (aus dem Steckbrief)

Maßband (Markisen und Theken zuschneiden), Stapellager (Würfeltürme), Wetterhahn und Strichliste, Schokolade, Krümel als Kleingeld (100 Krümel = 1 Taler), Preise selbst festlegen, Lieferant, Pannen (verbrannte Kekse, Krümelmöwen), Festbestellung über 100 Kekse.
