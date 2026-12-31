# Stand

28.12.2026: **Planet 1 „Apfelrund“, Planet 2 „Krümel“ (erste Fassung) und das Minispiel „Pidis laufen los“ (260 Level) sind gebaut und online.** Neuer Chat? Zuerst diese Datei lesen.

**30.12.2026, Ercans Urteil: „Ich finde das Gameplay weiterhin ziemlich langweilig.“** Er will Mathe so eingebaut, dass Kinder nicht merken, dass sie rechnen, und auch Kinder mit Mathe-Angst erreichen. Diagnose, Forschung mit Quellen und Vorschlag für ein neues Spielprinzip (Gebäude als Spielzeug, beibringen, Pidis mit Macken, Notizbuch): **`konzept/SPIELPRINZIP.md`**.

**31.12.2026: Die Probe dieses Prinzips ist gebaut und online** (Ercan: „ja bitte“): die ersten 15 Minuten von Planet 1 als eigener Modus, **`?probe=1`** oder Knopf „Die Probe“ auf der Planetenkarte. Was drin ist und wie getestet wird: `konzept/SPIELPRINZIP.md`, Abschnitt „Die Probe ist gebaut“. **Als Nächstes: Ercan probiert sie selbst und mit Kindern, dann entscheidet er über Weg A, B oder C.** Bis dahin keine weiteren Planeten und keinen neuen Inhalt auf dem alten Kern bauen.

- Spielbar: https://ercan1987.github.io/pidis-laufen-los/ · direkt auf die Insel: `?insel=1`, auf den Keksplaneten: `?insel=2` · **die Probe: `?probe=1`**
- Repo `ercan1987/pidis-laufen-los` (öffentlich), GitHub Pages aus `docs/` auf `main`
- Original (Unity), Vorentwicklung: privates Repo `ercan1987/pidis-world`

## Worum es geht

Ercans Studienprojekt „Pidi's World“ neu gedacht: ein **Aufbauspiel in Schrägsicht**, das Kindern Freude an Mathe macht. 13 Planeten, einer je Klasse 1 bis 13, jeder ein eigenes Aufbauspiel auf einem gemeinsamen Kern. Leitsatz: Das Spiel stellt nie eine Aufgabe. Wer rechnet, baut besser.

- Gesamtkonzept: `konzept/PLANETEN.md` (Rahmen von Ercan am 27.12.2026 freigegeben: „Hört sich super an, lass es uns bauen“)
- Planet 1 im Detail, mit allen Zahlen: `konzept/PLANET1.md`
- Minispiel im Detail: `konzept/MINISPIEL.md`
- Stil: `konzept/STIL.md`. Von drei Richtungen (A Knetwelt, B Comic, C Bilderbuch) hat Ercan am 27.12.2026 A gewählt: „Ich finde die Knetwelt richtig cool!“ Die erste Probe aus ausgeschnittenen Bildern (`?insel=1&knete=1`) hat ihn nicht überzeugt (unscharf, weißer Rand, Bedienung überladen). Seine Messlatte: Clash of Clans. Pidi ohne Beine, schön animiert. Analyse: `konzept/KNETWELT_ANALYSE.md`
- **Freigegeben am 27.12.2026 („ja beides“):** Weg B, also 3D-Modelle in Blender, zu Bildern gerendert. Und: Waren oben nur zeigen, wenn sie gebraucht werden
- **Messlatte gebaut (27.12.2026): `konzept/MESSLATTE.md`**, im Spiel unter `?insel=1&knete=2`. Verlauf am 27.12.2026: Erste Fassung „ganz OK, aber noch lange nicht Weltklasse“. Zweite Fassung: **„Gebäude sind in diesem Format spitze“ (Güte und Format der Gebäude damit freigegeben)**, Pidi nicht. Dritte Fassung von Pidi: wieder nicht. Ercan hat daraufhin seine Zeichnung zum Maß erklärt („das ist tatsächlich die Ursprungsform“): Hände getrennt vom Körper wie bei Rayman, als Faust wie im Concept Art, ein Auge leicht größer, Brauen genau wie in der Vorlage, Körper verformbar wie Knete. **Vierte Fassung (online): Zeichnung vermessen und nachgebaut, Fäuste schweben frei.** Ercan am 28.12.2026: „schon sehr gut“. Ein Nachbesserungsversuch gefiel ihm nicht („zurück auf diese Version“). Danach drei gezielte Wünsche, umgesetzt und online: rechter Rand unten abgerundet, Rückseite mit der typischen Form, Faust genau wie in der Zeichnung (Form, Größe, eng anliegend). **Gültiger Stand von Pidi: siehe `konzept/MESSLATTE.md`, Abschnitt „Verlauf am 28.12.2026 und gültiger Stand“.** Sein Urteil dazu steht aus Offen: der Entwurf der Bedienung (`konzept/bedienung/`)

## Was drin ist

- **Planetenkarte** mit 13 Planeten. Planet 1 und 2 sind spielbar (vorerst beide sofort offen, zum Testen), die anderen zeigen Klasse, Name und Spielart. Jeder Planet hat seinen eigenen Spielstand
- **Planet 2 „Krümel“ (Klasse 2, erste Fassung vom 28.12.2026):** Keksinsel im Kakaomeer. Backbleche als Malaufgaben, Laden mit Kasse und Gästen, Taler, Hunderterregal, Turmuhr. 6 Vorkommen, 9 Sorten, 18 Gebäude, 39 Wünsche bis zur Rakete, 6 Knobelziele. Alles in `konzept/PLANET2.md`
- **Planet 1 „Apfelrund“ (Klasse 1):** Insel, 6 Vorkommen, 8 Sorten im Lager plus Wasser, 15 Gebäude, Pidis als Bewohner und Arbeitskräfte, Träger, Zehnerkisten, Baustellen, Häuser mit Korb in 3 Stufen, Wege, Tag und Nacht, sechs Wolken zum Wegpusten mit Geschenken darunter, 33 Wünsche bis zum Raketenstart, 6 Knobelziele, Mathe-Linse, Versetzen und Abreißen, Spielstand im Browser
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

Motivations-Bausteine, in dieser Reihenfolge:
1. **Insel unter Wolken: gebaut (27.12.2026).** Am Anfang sieht man nur die Lichtung am Landeplatz (133 von 376 Feldern). Sechs Wolken decken den Rest zu. Mit Wunsch 7 („Puste die Wolke mit dem Stein weg“) kommen Schilder über die Wolken: oben, was darunter wächst, unten der Preis als Stücke (volle liegen schon im Lager). Tipp auf Wolke oder Schild öffnet die Tafel mit dem Knopf „Wegpusten“. Darunter liegen Vorkommen und ein Geschenk, das beim Antippen aufgeht. Preise folgen dem Dorf: 5 Äpfel, 10 Stämme, 10 Steine, 10 Bretter, 5 Saft, 5 Kuchen. Keine Wolke kostet etwas, das nur unter ihr selbst zu finden ist. Zahlen und Inhalte: `Daten.WOLKEN` und `Daten.HAINE`, Tabelle in `konzept/PLANET1.md`
   - Drei neue Wünsche (Stein, Beeren, Blumen) und ein neues Knobelziel („Alle 6 Wolken weg“)
   - Tipp auf den Wunsch oben links: Die Kamera fährt zur gemeinten Wolke. Bei einem neuen Wolken-Wunsch fährt sie von selbst
   - Alte Spielstände (Version 1): Wo gebaut, gesammelt oder ein Weg gelegt ist, liegt keine Wolke. Der Wunsch-Zähler rückt um die neuen Wünsche weiter. Ercans Dorf bleibt also spielbar und bekommt über den unbebauten Ecken Wolken
   - Spätere Bausteine sollen unter den Wolken wohnen: der Steg (Baustein 2) an der Küste unter Wolke 5, der Igel (Baustein 4) im Wald unter Wolke 2
   - Dazu gebaut, nachdem Ercans echter Spielstand im neuen Spiel geprüft war (20 Pidis, fast keine Äpfel, Blumenbeet wartet auf Blumen, die niemand sammelt): Hinweise unter dem Wunsch nennen jetzt die Stelle. „Niemand sammelt Blumen. Baue hier eine Hütte!“ und „Hunger! Hier fehlt noch eine Sammelhütte.“ Tipp auf den Hinweis: Die Kamera fährt hin, ein Pfeil zeigt auf das Vorkommen. Was den Wunsch aufhält, steht vor dem Hunger
2. Aufträge von Besuchern am Steg mit Belohnung: offen
3. Dorfstufen mit Geschenken: offen
4. Mehr Leben (Namen, Feste, Wetter, Igel): offen. Zu klären: Wie passen Wetter und Igel zu „Pannen statt Strafen“?
5. Weniger Wartezeit am Anfang: offen

Stil: noch nicht entschieden. Das Concept Art liegt seit dem 27.12.2026 vor: drei Richtungen, je ein Inselbild und ein Blatt mit Pidi, Gebäuden, Natur, Zehnerkiste und Waren. Bilder in `konzept/stil/`, Vergleich und Einschätzung in `konzept/STIL.md`, alles auch in Canva (Design `DAHe8q__TQo`). Ercan hat A gewählt. Die Knetwelt läuft als Probe neben dem alten Aussehen (38 Bilder, Werkzeuge `tools/knete.py` und `tools/knete_teile.py`, zweiter Atlas `assets/bilder/atlas_knete.png`)

## Ercans Vorgaben vom 28.12.2026 (nach dem Go zu Pidi: „ok wir können weitermachen“)

1. **Name:** Zuerst: „das Spiel sollte auch wirklich Pidi's World heißen“. Kurz darauf: **„Wir brauchen einen anderen Namen. Pidi hört sich falsch an.“** Der Name ist damit offen. Vorgeschlagen: Hopsi, Knubbel, Nupsi, Nocki, Tonni, Numi (mein Favorit Hopsi, dann Knubbel). Seine Wahl steht aus. Vor Logo und Titelbild den gewählten Namen auf vorhandene Spiele und Marken prüfen. Im Quelltext heißen die Figuren weiter `pidi`, das Spiel im Browser „Pidi's World“, bis er entschieden hat. Die Adresse (Repo `pidis-laufen-los`) erst umbenennen, wenn der Name feststeht und er zustimmt
2. **Figuren anziehen:** „Das sind die Ausgangscharaktere jetzt. Sehen aber noch nackt aus. D.h. für ein Kinderspiel nicht geeignet. Wir müssen sie anziehen. Wir wollen noch unterschiedliche Jobs der Pidis haben. Es gibt unzählige Jobvarianten und Aussehen, eventuell sogar weiblich.“ Dazu eine neue Skizze mit Haaren (`konzept/stil/vorlage_pidi_haare.png`, Schrägansicht und Ansicht von vorn mit beiden Fäusten). Seine früheren Jobfiguren: Arbeiter mit gelber Kappe, blauer Latzhose und gelben Handschuhen (`assets/roh/pidi_helm.png`) und Astronaut mit weißem Anzug, roten Streifen, grauen Handschuhen und Glashelm (im Archiv-Repo `unity/Assets/Grafik/Pidis.png`). Plan: Kleidung, Kopfbedeckung, Handschuhe und Haare als eigene Bilder über dem Körper (gleiche Bewegung, wenig Speicher). Erst ein Blatt mit Haaren und zwei, drei Jobs zum Urteilen, dann alle Jobs von Planet 1 und weibliche Varianten
3. **Intro von früher** (Film `04_PidisWorld - MotionTeaser.mp4`, 30 Sekunden, liegt nur im Chat): Logos MD.H (bleibt draußen) und „Erco Entertainment“ (sein eigenes Zeichen), Wald in Grautönen, Pidi, eine Maschine landet mit Rauch, Wolken, dann das rote, pralle Logo vor einem grauen Planeten. Standbilder ohne Hochschullogo in `konzept/titel/`. Seine Wünsche: **Geräusche und Stimmen der Pidis ähnlich machen oder übernehmen; das Logo im Knet-Stil vollenden; einen Titelbildschirm in dieser Form bauen, sobald Szenerie und Grafik der ganzen Welt stehen.** Befund zum Ton: Unter allen Stimmen liegt durchgehend Musik, sauber herausschneiden lassen sie sich nicht. Stimmen sind hohe Laute mit Bogen in der Tonhöhe (bei 8,8 s, 10 bis 12,5 s, 18 bis 19 s, 20,5 bis 21,5 s, 27 s). Im alten Unity-Projekt liegen keine Stimmen, nur Musik von Bensound und vier Geräusche unklarer Herkunft. Gefragt: Hat er die Stimmen als einzelne Dateien, und sind sie von ihm? Antwort steht aus. Ohne Antwort: ähnlich nachbauen

4. **Seine Antworten vom Abend des 28.12.2026** auf vier offene Fragen: Name: „bin mir unsicher, wir lassen es erstmal bis ich es weiß“ (Name bleibt, bis er sich meldet; Titelbild, Logo und Umbenennen warten). Kleidung und Jobs: **„muss von der Qualität deutlich besser, du weichst immer wieder vom Concept ab“** (die Probe `konzept/stil/trachten/blatt.jpg` ist abgelehnt; neu bauen, streng nach seinen 2D-Zeichnungen, vorher vermessen wie bei Pidi, wieder erst als Blatt zeigen). Stimmen als einzelne Dateien: „nein“, also ähnlich nachbauen. Entwurf der Bedienung (`konzept/bedienung/`): **„ok“**, bauen
5. **„Die Wolken müssen noch in der Knet-Optik.“** Erledigt am 28.12.2026, siehe unten
6. **„Ich komme teilweise nicht mehr voran, da es nicht mehr weitergeht, obwohl die Pidis arbeiten müssten und Sachen in die anderen Gebäude tragen. Spiel es mal mit meinem Spielstand im Browser für eine Weile.“** Gefunden und behoben am 28.12.2026, siehe „Stillstand im Dorf“

## Stillstand im Dorf (gefunden und behoben am 28.12.2026)

Ercans Stand (Wunsch 25 „Blumenbeet“, 20 Pidis, 35 Gebäude, als Kopie aus seinem Chrome gelesen, liegt als `tests/staende/zugebaute_wiese.json`). Ohne Fenster 10 Minuten weitergespielt (`tests/stand.gd`): Der Wunsch kam nie voran. Drei Ursachen, alle in `scripts/dorf.gd`:

- **Zugebaute Wiese.** Drei Beete warteten auf Blumen. Die einzige Wiese in Reichweite einer Hütte lag in einer Tasche hinter drei Sammelhütten, kein Pidi kam hin. Das Spiel hielt sie trotzdem für gesammelt und gab keinen Hinweis. Jetzt zählt nur, was zu Fuß erreichbar ist (`erreichbar`, `sammelbar`, `wird_gesammelt`), der Hinweis zeigt auf eine freie Wiese („Niemand sammelt Blumen. Baue hier eine Hütte!“) oder nennt die Sperre („Kein Weg zu den Blumen. Versetze ein Gebäude!“, `verbaut`). Neue Gebäude, die ein Vorkommen zubauen würden, lehnt das Spiel ab (`sperrt`, `_zu_liste`), wie bisher schon bei Gebäuden
- **17 von 20 Pidis standen an vollen Hütten.** Nur 3 trugen, und die kamen mit Essen und Zutaten nicht nach. Neue Regel: Ist eine Hütte oder Werkstatt voll (oder findet nichts), geht ihr Pidi tragen. Er kommt wieder, sobald höchstens eine halbe Kiste da ist (`_arbeit_da`, `_teile_arbeit`). In Ercans Dorf tragen jetzt 8 bis 12 Pidis
- **Die Kapsel hungerte**, obwohl 26 Äpfel in den Hütten lagen: Ihr Korb füllte sich nur aus der eigenen Kiste. Jetzt bringen Träger ihr Früchte wie jedem Haus (`_auftrag_essen`). Der falsche Hinweis „Hunger! Hier fehlt noch eine Sammelhütte.“ ist damit weg

- **Nachtrag am selben Abend: „keiner kümmert sich um die Blumenbeete“.** Ercan hatte zwei Beete zu den Wiesen versetzt statt eine Sammelhütte zu bauen, der Hinweis hat also nicht gereicht. Neue Regel: Fehlt einer Baustelle etwas, das wächst, nirgends herumliegt und von keiner Hütte gesammelt wird, pflückt ein freier Pidi es selbst und trägt es hin (`von_hand`, `_auftrag_pfluecken`, Zustände `zu_natur` und `pfluecke` ohne Arbeitsplatz). Der Hinweis „Niemand sammelt … Baue hier eine Hütte!“ entfällt damit, es bleibt „Kein Weg zu den …“, wenn alles zugebaut ist. Sobald eine Hütte die Sorte sammelt, ist wieder die Hütte zuständig. In seinem Dorf (Stand von 05:04 Uhr, als Kopie): erstes Beet nach 16 Sekunden, alle drei nach 27

Geprüft: Mit einer Hütte an der Wiese ist das erste Beet nach rund 90 Sekunden fertig, alle drei kurz danach, niemand hungert, Saft und Kuchen füllen das Lager. Im Testbrowser mit der Maus so gespielt (Hinweis antippen, Hütte bauen, 4 Minuten laufen lassen). Der Probespieler ist mit den neuen Regeln schneller am Raketenstart (461 statt 515 Sekunden). Der Fall ist fester Teil von `tests/dorf.gd` (`_stillstand`). **Sein eigener Spielstand ist unverändert.** Seit dem Nachtrag muss er dafür nichts mehr tun: Nach dem Neuladen pflücken freie Pidis die Blumen.

Bekannt und offen: Werkstätten ohne Zutaten behalten ihren Pidi (er wartet).

## Wolken aus Knete (28.12.2026)

Die Wolkendecke über der Insel besteht jetzt aus gerollten Knetklumpen in drei Formen (`nebel1` bis `nebel3`, Modell `nebel()` in `tools/blender/dorf3d.py`, Aufruf `python tools/blender/dorf3d.py nebel1 nebel2 nebel3`, je 384 x 384) statt aus gezeichneten Kreisen, mit weichem Schatten am Boden (`Mal.weich`, `Insel._male_wolken`). Das alte Aussehen (`?knete=3`) behält die Kreise. Ercans Urteil steht aus.

## Bedienung nach dem Entwurf gebaut (28.12.2026)

Ercan hat den Entwurf (`konzept/bedienung/entwurf_*.jpg`) mit „ok“ freigegeben. Gebaut in `scripts/anzeige.gd` (neu geschrieben) und `scripts/mal.gd`, Bilder des Ergebnisses: `konzept/bedienung/gebaut.jpg` und `gebaut_handy.jpg`. Sein Urteil zum Gebauten steht aus.

- **Dauerhaft im Bild:** Wunsch-Band (Pidi, ein Satz, Balken, Stern; antippen fährt zum Ziel), freie Pidis, höchstens 3 Waren (`_bedarf`: was Baustelle, Ausbau, Wolke oder Wunsch gerade braucht, rot mit „hat / soll“ oder mit grünem Haken), Sterne mit Menü dahinter (Knobelziele, Ton, Mathe-Linse, Planetenkarte), Bauen, Überblick. Plus und Minus sind weg (Mausrad, zwei Finger)
- **Sprechblase** unter dem Band nur, wenn etwas klemmt, mit Pfeil zur Stelle
- **Karte am Gebäude** statt Leiste über die ganze Breite (`_ordne_karte`, `_male_karte`): Bild, Name, eine Bildzeile (Rezept, Sorten, Sterne), höchstens ein Satz, wenn etwas klemmt (`_klemmt`), Inhalt als Zehnerkisten, Knöpfe mit Bild (Ausbau mit Preis, Pause, Versetzen, Abreißen). Auch für Bäume, Geschenke und Wolken. Das Lager und die Kapsel zeigen alle Waren des Dorfes als Zwanzigerfeld. Hochkant ist die Karte 1,3-fach so groß und sitzt unter oder über dem Gebäude
- **Ein Aussehen aus Knete:** `Mal.kasten` malt in der Knetwelt Schilder und Knöpfe ohne Tintenrand (dunklere Kante unten, weicher Schatten, Glanz), `Mal.kiste` eine runde Holzkiste. Das gilt auch für Karte, Levelwahl und Minispiel. Das alte Aussehen (`?knete=3`) hat dieselbe Anordnung mit den alten Kästen
- Geprüft im Testbrowser: 1280 x 720 (alle Kartenarten, Baumenü, Versetzen, Sternenliste), 390 x 844, Android-Handy mit echtem Tippen (Karte öffnen, Bauen), altes Aussehen, Planetenkarte, Levelwahl, ein Level. Nicht geprüft: echtes Gerät
- Offen: Karte und Sprechblase können sich auf kleinen Bildschirmen überdecken; die Baukarte (Platzieren) ist noch die Leiste unten

## Minispiel: Erklärung nach dem Flug (28.12.2026)

Auf Ercans Wunsch („Ich habe keine Ahnung, was bei Klasse 13 abgeht“): Nach Landung oder Absturz zeigt die Tafel den Rechenweg, das Fragezeichen öffnet „So wurde gerechnet“ mit einem Satz und der Rechnung je Maschine. Einzelheiten in `konzept/MINISPIEL.md`, Abschnitt „Erklärung nach dem Flug“. Sein Urteil steht aus.

## Planet 2 „Krümel“ gebaut (28.12.2026)

Auf Ercans „ok lass uns nun level 2 bauen“. Feindesign, Tabellen, Zahlen und was noch fehlt: `konzept/PLANET2.md`. Sein Urteil steht aus.

- **Daten je Planet:** `scripts/planet1.gd` (`P1`) und `scripts/planet2.gd` (`P2`) sind reine Tabellen. `Daten.waehle(n)` stellt um, Dorf, Insel und Anzeige lesen nur aus `Daten`. Ein Spielstand merkt sich seinen Planeten (`p`)
- **Neue Regeln in `dorf.gd`:** Bleche (`rezept`, `setze_blech`), Laden mit Gästen und Kasse (`Gast`, `_verkaufe`, `taler`), Taler als Baukosten (`_zahle_bau`), Uhr (`stunde`, `laden_offen`), Hunderterregal (`Daten.GRENZE` 100)
- **Bilder:** `tools/blender/keks3d.py` baut alle Modelle von Planet 2 (ein Modell je Aufruf). Eigener Bildsatz `atlas_p2_k4` / `atlas_p2_k2`, im Spiel erst beim Betreten des Planeten geladen. Der große Bildsatz von Planet 1 ist dadurch nicht gewachsen
- **Planetenkarte:** Planet 2 ist vorerst immer offen, damit Ercan ihn sofort ansehen kann. Später soll erst der Raketenstart von Planet 1 ihn öffnen (`Karte._offen`)
- **Noch nicht gebaut:** Maßband, Stapellager, Wetterhahn und Strichliste, Schokolade, eigene Preise (Liste in `konzept/PLANET2.md`)

**Geprüft am 28.12.2026:** `tests/dorf2.gd` (Regeln und Probespieler bis zum Raketenstart, schnell und langsam), `tests/dorf.gd` und `tests/lauf.gd`: je 0 Fehler. Im Testbrowser (Chrome, 1280 × 720): neues Spiel auf Planet 2, Baumenü, Spielstände des Probespielers nach Wunsch 16 und 30, Karten von Kapsel, Backstube (Blech gewechselt), Laden, Regal, Mühle, Schloss, Sternenliste, Mathe-Linse mit Verkauf („3 · 2 = 6“, „10 − 6 = 4“), Gäste mit Wunschblase, Uhr, Planetenkarte. Hochkant 390 × 844 und als Pixel 7 mit echten Fingertipps: Karte der Backstube öffnet, Blech lässt sich wechseln. Planet 1 mit Ercans Dorf sieht aus wie vorher. Bilder: `konzept/planet2/` (Dorf, Insel, Backstube, alle Modelle). **Nicht geprüft:** ein ganzes Spiel von Hand von Wunsch 1 bis zur Rakete (nur der Probespieler ohne Fenster), echtes Handy, Ladezeit, ein Kind am Spiel.

Bekannt: Das Spiel ist durch den zweiten Bildsatz von 10,5 auf 13,7 MB gewachsen. Gäste stehen manchmal hinter den Kisten vor dem Laden. Die Backstube von Planet 1 und 2 heißt gleich, sieht aber verschieden aus (gewollt).

## Die Probe des neuen Spielprinzips (31.12.2026)

Erste Fassung mit drei Spielzeugen. **Was sich danach geändert hat (zehn Spielzeuge, Leitern, Fest bei 26 Herzen), steht im nächsten Abschnitt.**

- Eigener Planet 0: `scripts/planet0.gd` (nur die Abweichungen von Planet 1: kein Essen, Lager bis 200, alles kostet nichts, Wolken kosten Äpfel). `Daten.waehle(0)` legt sie über die Tabellen von Planet 1
- Regeln ohne Bild: `scripts/probe.gd` (Figuren, Wünsche und Drehbuch, Herzen, Fest, Korb, Wippe, Tisch, Beibringen, Notizbuch, Händler). Die Insel und die Spielzeuge rufen dort nur an und lesen `ereignisse`
- Bild und Griff: `scripts/spielzeug.gd` (Grundlage: liegt über der Insel und bekommt alle Finger), `korbspiel.gd`, `wippenspiel.gd`, `tischspiel.gd`, `spielbild.gd` (Malhilfen: Pidi als Figur, Zettel, Zehnerkorb), `probeleiste.gd` (Leiste statt `anzeige.gd`: Wünsche, Äpfel, Herzen, Buch, Paket, Meldungen, Fest, „Für Erwachsene“)
- In `insel.gd` hängt alles an `probe` (null im bisherigen Spiel): Laden und Speichern, `oeffne_korb/wippe/tisch`, `_probe_tipp`, `_probe_ereignisse`, `_male_probe`, `stelle_auf` (Paket vom Händler mit dem vorhandenen Bau-Modus)
- **Eigener Spielstand** im selben Browserspeicher unter dem Schlüssel `probe` (`{dorf, probe}`). `Stand.dorf_sichern` tut in der Probe nichts: Sie kann kein Dorf überschreiben. Das Dorf speichert Pidis nicht einzeln, darum merkt sich die Probe je Haus, welche Figuren dort wohnen
- Bilder: `tools/blender/spiel3d.py` → `assets/roh_p0_k4/` → `atlas_p0_k4` und `atlas_p0_k2`. **Die Teile der Spielzeuge (`s_…`) liegen in beiden Sätzen in voller Größe** (sie werden groß gezeigt), im zweiten halbiert sind nur die Gebäude `b_…` und die Teile, die das Spiel nur mit `Mal.mitte` malt (`s_keks…`, `s_fisch…`, `s_klotz`): `python tools/halb.py assets/roh_p0_k4 /tmp/halb`, dann `s_*.png` aus `roh_p0_k4` und `b_*.png` aus `/tmp/halb` nach `assets/roh_p0_k2/`, dann `python tools/atlas.py assets/roh_p0_k4 assets/bilder/atlas_p0_k4 16 4096` und `python tools/atlas.py assets/roh_p0_k2 assets/bilder/atlas_p0_k2 8 2048`
- Zum Prüfen: `?probe=1&spiel=1` öffnet sofort den Korb, `spiel=2` die Wippe, `spiel=3` den Tisch. `godot --headless --path . -s tests/probe.gd` prüft die Regeln und spielt zweimal bis zum Fest und weiter (einmal sauber, einmal mit Pannen), muss mit `FEHLER: 0` enden. `PIDIS_STAND=/tmp/b` davor schreibt `probe_drei.json`, `probe_fest1.json`, `probe_fest7.json` für `python tests/web.py … "?probe=1" datei.json`
- Geprüft am 31.12.2026: alle vier Tests ohne Fehler. Im Testbrowser quer mit Maus: erster Korb, Ankunft des Händlers, Tausch an der Wippe, Paket aufstellen, Tisch decken, Wolke wegpusten, Buch, Menü, „Für Erwachsene“, Planet 1 und 2 und die Karte wie vorher. Als nachgestelltes Handy (Pixel 7) hochkant mit Fingertipps: erster Korb, Tausch, Aufstellen, Hinweis bei zu wenig Äpfeln, Tisch mit Tippen und Ziehen, Fest, Buch. **Nicht geprüft: ein echtes Gerät, ein ganzer Durchgang von Hand am Stück, ein Kind**
- Das Spiel ist damit 14,7 MB groß (vorher 13,7)

## Zehn Spielzeuge, 300 Aufgaben (31.12.2026)

Ercans Urteil zur ersten Probe (31.12.2026): „es ist ok. Aber noch viel zu eintönig. Man muss immer wieder wieder das gleiche machen. Das muss hunderte von unterschiedlichen Tasks beinhalten, dass es spannend bleibt“. Daraufhin gebaut:

- **Zehn Spielzeuge statt drei**, jedes mit einer eigenen **Leiter** aus Aufgaben: `scripts/aufgaben.gd` (`Aufgaben.SPIELE`, `leiter(spiel)`, `hole(spiel, nr)`; nach dem Ende der Leiter geht es mit ihrer oberen Hälfte weiter). Zusammen **300 Aufgaben in 99 Arten**, keine steht zweimal auf einer Leiter (der Test prüft das). Innerhalb einer Art unterscheiden sich die Aufgaben durch Zahlen, Größe und Anordnung, nicht durch eine neue Regel

  | Nr. | Spielzeug (Ort auf der Insel) | Aufgaben | Arten | Was drinsteckt |
  |---|---|---|---|---|
  | 1 | Apfelkorb (Apfelbaum, Sammelhütte) | 31 | 9 | Zerlegen der 10: genau zwei, drei, vier, fünf Äste, angefangener Korb, nur kleine Äste |
  | 2 | Wippe (Händlerplatz) | 28 | 10 | Dinge wiegen mit Stücken zu 1, 2, 5, 10: ohne Einzelne, nur Zweier, nur Fünfer, möglichst wenige Stücke, Mitfahrer links und rechts |
  | 3 | Tisch decken (Haus, Kapsel) | 30 | 7 | Gerecht teilen für 2, 3, 4 Gäste, mit Rest, eigene Wünsche |
  | 4 | Blumenbeet (`beet`) | 37 | 12 | Muster fortsetzen, Lücken füllen, Anfang finden, wachsende Reihen |
  | 5 | Hüpfsteine (`stein`) | 30 | 11 | Zahlenstrahl bis 20: Sprünge zu 1, 2, 5, 10, vor und zurück, Löcher, genau so viele Sprünge |
  | 6 | Aufstellen (`bank`) | 30 | 13 | Der Größe nach, Zahlen ordnen (auf und ab), Durchzählen in Schritten von 1 bis 5 vor und zurück |
  | 7 | Brücke (`saege`) | 28 | 9 | Längen, die zusammen passen: gleiche Bretter, genau so viele Bretter, begrenzter Vorrat |
  | 8 | Vorratslager (`lager`) | 28 | 14 | Mehr, weniger, gleich auf einen Blick, mit Deckel (Blitzblick), zwei Häufchen zusammen |
  | 9 | Schatzweg (`holz`) | 30 | 6 | Wege aus Pfeilen planen, Äpfel einsammeln, kürzester Weg, ohne Vorschau |
  | 10 | Spiegelbrunnen (`brunnen`) | 28 | 8 | Spiegeln an senkrechter und waagerechter Achse, zwei Farben, große Teiche |

- **Die Orte 4 bis 10 nutzen vorerst die vorhandenen Gebäudemodelle von Planet 1** (Beet, Steinhütte, Bank, Sägewerk, Lager, Holzhütte, Brunnen), eigene Modelle gibt es dafür noch nicht. Neu gerendert sind nur die Teile im Spielzeug: Blumen, Bretter, Hüpfstein, Seerosen (`tools/blender/spiel3d.py`, Atlas `atlas_p0_k4` jetzt 4096 × 1104 mit 31 Bildern)
- Regeln ohne Bild: `scripts/regeln.gd` (Klassen `Muster`, `Bruecke`, `Huepfen`, `Reihe`, `Folge`, `Weg`, `Spiegel`, `Blick`), Korb, Wippe und Tisch weiter in `probe.gd`. Bild und Griff: je Spielzeug eine Datei (`musterspiel.gd`, `huepfspiel.gd`, `reihenspiel.gd`, `brueckenspiel.gd`, `blickspiel.gd`, `wegspiel.gd`, `spiegelspiel.gd`), Grundlage `spielzeug.gd`: Satz oben (`male_satz`), Zettel am Ende unten in der Mitte (`zettel_ort`), Meldungen der Leiste unter dem Satz (`meldung_ort`), „Noch einmal!“ wenn es nicht so war wie gewünscht, Igel
- **Wünsche**: Nach drei festen Wünschen (Korb, Haus tauschen, Tisch) wünschen sich die Pidis reihum das Spielzeug, das am längsten nicht dran war, nie zweimal dasselbe hintereinander; jeder vierte Wunsch ist etwas Besonderes (Beibringen, Tausch, Wolke). Es wünscht, wer gerade nichts offen hat und am längsten nicht dran war (`_wer_wuenscht`). Eine Aufgabe ohne Wunsch gibt 1 Herz
- **Neue Orte kommen als Geschenk vom Händler**, bei 4, 7, 10, 13, 16, 19 und 22 Herzen (`Probe.ORTE`); aufgestellt bringt jeder gleich einen Wunsch. **Das Fest ist jetzt bei 26 Herzen** (`FEST_HERZEN`, vorher 14). Die Tafel dazu erscheint erst, wenn das Spielzeug zu ist
- Tisch: Sitzen noch zu wenige Pidis im Dorf für die Aufgabe, gibt es einen einfachen Ersatztisch, und die Aufgabe wartet (`tisch_ersatz`)
- „Für Erwachsene“ zeigt zusätzlich: Aufgaben geschafft, wie viele ohne Panne, und je Spielzeug
- **Zum Prüfen:** `?probe=1&spiel=N&stufe=K` öffnet Spielzeug N (1 bis 10, Reihenfolge wie in der Tabelle) mit Aufgabe K (ab 0). `&selbst=1` lässt es sich selbst spielen, `&selbst=2` danach gleich die nächste Aufgabe bis zum Ende der Leiter. `python3 tests/kette.py AUSGABE N quer|hoch [ab] [bis]` macht das im Testbrowser, legt je Aufgabe zwei Bilder ab (Anfang und Ende) und meldet Konsolenfehler, Hänger und Wiederholungen. `tests/probe.gd` löst alle 300 Aufgaben über die Regeln, prüft Doppelte und spielt zweimal bis zum Fest und weiter; `PIDIS_STAND=/tmp/b` schreibt dazu auch `probe_vier_orte.json`
- **Geprüft am 31.12.2026:** alle vier Tests ohne Fehler. **Alle 300 Aufgaben im Testbrowser vom Spiel selbst durchgespielt, quer (1280 × 720) und hochkant (Pixel 7 nachgestellt): 20 Läufe, 0 Fehler, 0 Hänger**, die Bilder stichprobenweise angesehen (alle zehn Spielzeuge in beiden Lagen, Anfang, Mitte und Ende der Leitern). Von Hand im Testbrowser quer: Geschenk aufstellen, Bank, Beet und Steinhütte antippen (öffnen ihr Spielzeug), Wunsch antippen, Buch mit allen Seitenarten, „Für Erwachsene“, dazu Karte, Planet 1 und 2 wie vorher. **Nicht geprüft: das Tippen und Ziehen von Hand in den sieben neuen Spielzeugen hochkant (dort hat nur das Spiel selbst gespielt), ein echtes Gerät, ein ganzer Durchgang von Hand am Stück, ein Kind.** Ob 300 Aufgaben in 99 Arten sich für ein Kind abwechslungsreich genug anfühlen, weiß erst der Test
- Bilder: `konzept/probe/zehn_spielzeuge.jpg`, `insel_zehn.jpg`, `bruecke_ende.jpg`, `huepfsteine_handy.jpg`
- Das Spiel ist damit 15,1 MB groß

## Siebzehn Minispiele, 478 Aufgaben (31.12.2026)

Ercan nach den zehn Spielzeugen (31.12.2026): „ok bitte noch mehr minigames“. Dazugekommen sind sieben, wieder jedes mit eigener Leiter (zusammen jetzt **478 Aufgaben**, keine doppelt, der Test prüft das):

| Nr. | Minispiel (Ort, Bild auf der Insel) | Aufgaben | Was das Kind tut | Was drinsteckt |
|---|---|---|---|---|
| 11 | Apfelrutsche (`saft`, Saftpresse) | 26 | Weichen antippen, dann den Apfel rollen lassen. Rote Weichen klemmen, blaue kippen nach jedem Apfel um | Vorausdenken, Wege, Wenn-dann |
| 12 | Beerenversteck (`beeren`, Beerenbusch) | 26 | Zwei Blätter umdrehen, Paare finden (offen oder verdeckt) | gleich viel in zwei Bildern, Zahl und Menge, zusammen 5 bis 20, das Doppelte |
| 13 | Bauklötze (`kloetze`, Baustelle) | 26 | Über einen Turm tippen legt einen Klotz auf, einen Klotz antippen nimmt ihn herunter | gleich hoch (ausgleichen), Treppen, doppelt, halb, zusammen so hoch, um n höher |
| 14 | Kekse sortieren (`back`, Bäckerei) | 26 | Den Keks ins richtige Fach tippen, oder den antippen, der nicht passt | Ordnen nach Farbe, Form, Größe, Ecken, nach zwei Merkmalen zugleich |
| 15 | Angelteich (`angel`, Teich) | 26 | Schwimmende Fische antippen, die zur Aufgabe passen. Kein Zeitdruck, sie kommen immer wieder vorbei | mehr, weniger, genau, zwischen, gerade und ungerade, ergänzen bis 10, 12, 20 |
| 16 | Turmuhr (`uhr`, neues Modell) | 24 | Zahl am Zifferblatt antippen oder eine Stunde vor und zurück drehen, dann die Glocke läuten | volle und halbe Stunden, später und früher, über die 12 |
| 17 | Blumenrätsel (`raetsel`, Blumenwiese) | 24 | Blume wählen, Feld antippen: In jeder Reihe und Spalte (und jedem Viertel) jede Blume nur einmal | Logik, Ausschließen. Jedes Rätsel geht ohne Raten auf (der Test prüft das) |

- Regeln: `scripts/regeln.gd` (`Rutsche`, `Sortieren`, `Paare`, `Tuerme`, `Uhr`, `Angeln`, `Kasten`), Leitern in `scripts/aufgaben.gd` (`_rutsche` bis `_kasten`), Bedienung in `rutschspiel.gd`, `paarespiel.gd`, `turmspiel.gd`, `sortierspiel.gd`, `angelspiel.gd`, `uhrspiel.gd`, `kastenspiel.gd`
- **Orte:** Der Händler bringt sie bei 25, 28, 31, 34, 37, 40 und 43 Herzen (`Probe.ORTE`), also rund um das Fest (26) und danach. Orte ohne eigenes Modell nehmen ein vorhandenes Bild: Eintrag `bild` in `P0.BAUTEN`, gelesen von `Daten.bild`. Neu gerendert ist nur der Uhrturm (`b_uhr`)
- Neue Teile aus `tools/blender/spiel3d.py`: sechs Knetformen `s_keks0` bis `5` und der Klotz `s_klotz` in Weiß (das Spiel färbt sie beim Malen), vier Fische `s_fisch0` bis `3`. Der Atlas `atlas_p0_k4` hat jetzt 43 Bilder (4096 × 1344), `atlas_p0_k2` 2048 × 1888
- **Alle Minispiele zum Ausprobieren:** Menü oben rechts → „Für Erwachsene“ → „Alle Minispiele“. Die Tafel zeigt alle 17 mit ihrem Stand („3 von 26“), Antippen spielt die nächste Aufgabe, auch wenn der Ort noch nicht auf der Insel steht (`Probeleiste._male_kiste`, `Insel.probiere`). Gedacht fürs Testen, nicht für Kinder
- Zum Prüfen wie bisher: `?probe=1&spiel=11` bis `17`, `&stufe=K`, `&selbst=1|2`, `python3 tests/kette.py AUSGABE N quer|hoch`. `PIDIS_STAND=/tmp/b` schreibt jetzt auch `probe_ende.json` (Insel mit allen 14 Orten)
- **Geprüft am 31.12.2026 auf dem veröffentlichten Stand:** alle vier Tests ohne Fehler (`tests/probe.gd` löst alle 478 Aufgaben über die Regeln und spielt zweimal bis weit hinter das Fest). Im Testbrowser hat das Spiel **alle 178 Aufgaben der sieben neuen Minispiele selbst durchgespielt, quer und hochkant (14 Läufe, 0 Fehler, 0 Hänger)**, von den zehn alten je vier Aufgaben als Gegenprobe (10 Läufe, 0 Fehler); die Bilder davon stichprobenweise angesehen. Von Hand im Testbrowser: Insel mit allen Orten quer und hochkant, „Für Erwachsene“, Tafel „Alle Minispiele“ quer und hochkant, daraus Bauklötze, Blumenbeet und Angelteich gestartet. **Nicht geprüft: das Tippen von Hand in den sieben neuen Minispielen (dort hat nur das Spiel selbst gespielt), ein echtes Gerät, ein Kind.** Die zehn alten Minispiele sind auf diesem Stand nicht noch einmal ganz durchgespielt worden (zuletzt alle 300 Aufgaben beim Stand davor)
- Bekannte Abstriche: Die Turmuhr braucht ihren Satz zum Verstehen (kein Bild dafür). Nur die Turmuhr hat ein eigenes Gebäudemodell. Eigene Geräusche gibt es für keines der neuen Minispiele
- Bilder: `konzept/probe/sieben_weitere.jpg`, `insel_siebzehn.jpg`
- Das Spiel ist damit 15,5 MB groß

## Die Stimme: Die Probe geht ohne Lesen (31.12.2026)

Ercan (31.12.2026): „Das spiel muss auch ohne text funktionieren, d.h. eine sprachausgabe, wie wir sie bei Kunterpark nutzen sollte verbaut sein und das gesamt spiel und alle games und aufgaben erklärt“. Gebaut für die Probe (`?probe=1`), mit derselben Technik und derselben Stimme wie in Kunterpark:

- **Was gesprochen wird** (alles steht in `scripts/sprache.gd`, die Liste liefert `Sprache.alle()`):
  - der Satz jeder der 478 Aufgaben (derselbe, der oben im Minispiel steht)
  - je Minispiel eine Erklärung, wie es geht (`Sprache.ERKLAER`, 17 Stück), dazu neun eigene Erklärungen für Arten, die anders gehen (`Sprache.ERKLAER_ART`: Tausch an der Wippe, Wünsche am Tisch, Zahlenreihe, zwei Farben im Spiegel, verdeckte Paare, Kekse nach Form und Farbe, der Keks, der nicht passt, Eimer voll machen, halbe Stunden). Welche Art gerade dran ist, sagt das Spielzeug mit `sprech_art()`
  - am Ende ein Lob (acht verschiedene) oder „Fast! Probier es noch einmal.“ und der Satz noch einmal
  - auf der Insel: Begrüßung beim ersten Start, jeder Wunsch, „Tipp dorthin, wo der Pfeil zeigt.“, Händler, Paket aufstellen (wohin, grüner Haken), Wolke, Buch, Fest, alle Meldungen (Danke, neue Seite, zieht ein, kann es jetzt selbst), wer ein Pidi ist (Tipp auf ihn)
- **Wann:** Öffnet sich ein Minispiel, kommt der Satz der Aufgabe, die ersten beiden Male je Minispiel (und je besonderer Art) auch die Erklärung (`Probe.gehoert`, steht im Spielstand). Wer 24 Sekunden nichts tut, hört beides noch einmal. **Ein Tipp auf den Satz oben (blauer Lautsprecher) liest alles noch einmal vor.** Auf der Insel gilt: Tippt das Kind etwas an, bricht die Stimme ab und sagt das Neue. Meldet die Insel von selbst etwas, stellt es sich hinten an. Die Musik wird leiser, solange gesprochen wird
- **Im Browser kommt Ton erst nach dem ersten Griff** (das verlangen die Browser). Darum begrüßt die Stimme das Kind nach dem ersten Tippen und zeigt danach den ersten Wunsch (`Insel._war_wach`, `_zeig_spaeter`)
- **Schalter:** Menü oben rechts, zweiter Knopf (Sprechblase) schaltet nur die Stimme, der erste (Lautsprecher) wie bisher den ganzen Ton (`Stand.stimme`, `Klang.stimme_umschalten`)
- **Technik im Spiel:** `Klang.sprich(text, jetzt, nochmal)` teilt den Text in Sätze (`Sprache.saetze`), jeder Satz ist eine fertige Aufnahme `assets/stimme/<erste 12 Zeichen der MD5 des Satzes>.ogg`, gespielt nacheinander auf einem Kanal. Derselbe Text kommt nicht zweimal innerhalb von 6 Sekunden. Ein Satz ohne Aufnahme bleibt stumm und steht als `STIMME FEHLT: …` in der Konsole
- **Aufnahmen erzeugen:** `tools/stimme.py` (nach `tools/theo.py` aus Kunterpark). Qwen3-TTS 1.7B rechnet auf dem eigenen Rechner (kein Dienst, Apache 2.0), Vorbild ist `tools/stimme_vorbild.wav`: **Theos Stimme aus Kunterpark**, vom Modell nach einer Beschreibung erfunden, also von keinem echten Menschen. Whisper hört jede Aufnahme ab, schwache werden bis zu fünfmal neu gesprochen, die beste bleibt. Die Noten je Satz stehen in `tools/stimme_noten.json` (`ok`: Anteil, den Whisper verstanden hat, `hoert`: was es gehört hat). Ziffern liest das Skript als Wörter („7:30“ → „sieben Uhr dreißig“, `sprechbar()`)
  - **Nach jeder Änderung an einem Satz** (auch an einer Aufgabe in `aufgaben.gd`): Skript noch einmal starten, es spricht nur, was fehlt, und löscht Aufnahmen, deren Satz es nicht mehr gibt. Aufruf und Einrichtung stehen oben im Skript. Auf zwei Kernen dauert ein Satz rund 8 Sekunden, alles zusammen gut eineinhalb Stunden
  - `python3 tools/stimme.py --liste` zählt Sätze, Aufnahmen und schwache Noten, ohne zu sprechen
  - `tests/probe.gd` schlägt fehl, wenn ein Satz keine Aufnahme hat oder ein Minispiel keine Erklärung
- **Zum Prüfen:** `?hoer=1` schreibt jeden gesprochenen Satz in die Konsole (`SPRICHT …`), `?hoer=2` spricht nach dem ersten Griff zusätzlich alle Lobworte als Hörprobe. Im Selbstlauf (`?selbst`, `tests/kette.py`) spricht das Spiel ohne Griff, ein fehlender Satz zählt dort als Fehler
- **Stand der Aufnahmen (31.12.2026): 460 Sätze, 460 Aufnahmen, zusammen 12 Minuten Ton, 6,1 MB.** Abgehört von der Spracherkennung Whisper (Modell „small“): **442 Sätze Wort für Wort verstanden, 17 fast (ab 0,9), einer nicht sicher: „Welche?“** (gehört „Weische?“, auch nach zwölf Versuchen). Fünf kurze Sätze sind verstanden, fallen aber in Tonlage, Tempo oder Rauschen leicht aus dem Rahmen („Füll den Korb!“, „Geschafft!“, „Prima!“, „Stell die Uhr!“, „Und dann?“). Ganz kurze Sätze sind die Schwachstelle des Sprachmodells, bei ihnen schwankt die Stimme am meisten
- **Was diese Prüfung nicht kann:** Eine Spracherkennung sagt, ob die Wörter stimmen, nicht, wie es klingt. Betonung, Wärme, Tempo und ob die Stimme zum Spiel passt, **muss ein Mensch hören. Das hat noch niemand getan** (Ercan steht aus). Whisper „base“, mit dem Kunterpark prüft, verhörte sich bei kurzen Sätzen oft und schnitt dichte Sätze ab (es darf nur sechs Wortteile je Sekunde Ton ausgeben). Darum hängt das Skript jetzt fünf Sekunden Stille an und kann mit `WHISPER=small KURZ=0.9` strenger prüfen. Für Kunterpark lohnt dieselbe Änderung
- **Geprüft am 31.12.2026 auf dem veröffentlichten Stand:** alle vier Tests ohne Fehler (`tests/probe.gd` prüft jetzt auch: jede Erklärung da, jeder Satz hat seine Aufnahme, keine verwaisten). Im Testbrowser mit `?hoer=1` mitgelesen, was gesprochen wird: erster Start quer und am Handyformat (Begrüßung, dann erster Wunsch und Pfeil), Apfelkorb (Satz, Erklärung, Lob, Meldungen), Tausch beim Händler (eigene Erklärung, „Abgemacht!“), Paket aufstellen, Wolke, Buch, Fest, Stimme aus und wieder an. **Alle 17 Minispiele haben ihre ersten 12 Aufgaben selbst gespielt, abwechselnd quer und hochkant: 204 Aufgaben, 0 Fehler, kein Satz ohne Aufnahme.** Die Abfolge der Aufnahmen im Browser stimmt (eine nach der anderen, Abstände wie die Länge der Sätze)
- **Nicht geprüft:** der Klang mit eigenen Ohren, ein echtes Handy (dort gibt der Browser den Ton erst nach dem ersten Tippen frei, das ist eingebaut, aber nur im Testbrowser gelaufen), iPhone und Safari, ein Kind
- **Bekannte Abstriche:** Das Spiel ist mit den Aufnahmen 22,4 MB groß (vorher 15,5), der erste Start dauert entsprechend länger. Ausweg, wenn es stört: die Aufnahmen als eigenes Paket nachladen. Die Stimme spricht zügig (wie in Kunterpark), für die Jüngsten vielleicht zu schnell: Im Skript ließe sich jede Aufnahme langsamer rechnen (ffmpeg `atempo`), ohne neu zu sprechen geht das nicht, weil nur die fertigen Dateien aufbewahrt werden. Nicht gesprochen werden die Seiten im Buch, die Tafel „Für Erwachsene“, die Namen über den Gästen am Tisch und alles außerhalb der Probe (Karte, Planet 1 und 2, „Pidis laufen los“). Die Stimme erzählt, sie ist keine Figur des Spiels: Ob Tüftel oder ein anderer Pidi spricht und eine eigene Stimme bekommt, ist offen (`tools/helfer/design.py` in Kunterpark erfindet Stimmen nach Beschreibung)
- Auch geändert: Der Pfeil auf der Insel steht 9 statt 6 Sekunden, Meldungen rutschen unter die Sprechblase, wenn beide zugleich da sind. `?selbst=1` zeigt nach dem Spielzeug die Fest-Tafel (vorher nie im Selbstlauf)
- Bild: `konzept/probe/stimme.jpg` (Satz mit Lautsprecher, Menü mit dem Schalter für die Stimme)
- Das Spiel ist damit 22,4 MB groß

## Nächste Schritte

0. **Probe testen (Ercan, dann Kinder), danach seine Entscheidung zum Spielprinzip.** Sein Urteil zur erweiterten Probe (17 Minispiele, 478 Aufgaben, seit dem 31.12.2026 mit Stimme) steht aus. **Die Stimme muss er sich anhören** (ich kann sie nur von einer Spracherkennung abhören lassen): Passt Theos Stimme hierher oder soll das Spiel eine eigene bekommen? Ist das Tempo recht? Welche Sätze klingen undeutlich? Offen in der Probe: eigene Modelle für die sieben neuen Orte, eigene Geräusche, Kleidung der Figuren, Pläne und Werkzeuge, mehr Waren als Äpfel. Reicht ihm die Abwechslung noch nicht: neue Arten je Spielzeug in `aufgaben.gd` ergänzen (wenig Aufwand, die Regeln stehen) oder weitere Spielzeuge bauen (je eine Regelklasse in `regeln.gd`, eine Leiter und eine Bedien-Datei)

1. **Pidi ist freigegeben** (28.12.2026, nach der letzten Korrektur an der Rückansicht: „ok wir können weitermachen“). Nicht mehr anfassen, Einzelheiten in `konzept/MESSLATTE.md`
   - **Gebaut am 28.12.2026: alle Modelle von Planet 1 in der freigegebenen Güte** (`tools/blender/dorf3d.py`): Haus 2 und 3, Holzhütte, Sammelhütte, Steinhütte, Lager, Sägewerk, Saftpresse, Bäckerei, Brunnen, Beet, Bank, Laterne, Baustelle, Tanne, Fels, Beerenbusch, Blumenwiese, Teich, Geschenk, Weg, 14 Waren und Zeichen, dazu Baumhaus 1 bis 3, Startrampe, große Baustelle, Rakete, Wolke. Übersicht: `konzept/stil/messlatte/modelle.jpg`. **Ercans Urteil dazu steht aus**
   - **Die Knetwelt ist seit dem 28.12.2026 das Aussehen des Spiels** (`Main._ready`: `?knete=3` zeigt das alte gezeichnete, `?knete=1` die frühe Probe aus ausgeschnittenen Bildern). Leiste, Gebäudekarten und Minispiel zeigen den freigegebenen Pidi (`tools/pidi_ganz.py` setzt Körper und Fäuste zu `pidi.png` zusammen; `pidi_helm` und `pidi_all` sind vorerst dasselbe Bild)
   - **Handy: „mobile kann man nichts anklicken … Es passiert schlicht nichts auf touch“ (Ercan, Chrome am Handy, 28.12.2026).** Im Testbrowser als Android-Handy und als iPhone nicht nachzustellen, dort ging Tippen vorher und nachher. Trotzdem umgebaut, weil die alte Verarbeitung dauerhaft hängen bleiben konnte: Finger werden jetzt direkt gelesen (`Main._unhandled_input`), die aus Fingern nachgebildete Maus wird übergangen, ein Finger ohne Meldung gilt nach 3 Sekunden als losgelassen, ohne Finger ist das Kneifen immer aus. **Ob das seinen Fehler behebt, ist offen, bis er es am Handy geprüft hat.** Hilfe zur Fehlersuche: `?tast=1` schreibt die letzten Eingaben aufs Bild
   - Offen: Der vierfache Bildsatz ist mit 4096 x 7568 Punkten sehr groß (rund 120 MB im Grafikspeicher, Download des Spiels jetzt 10,4 MB statt 3,9). Dichter packen oder die großen Gebäude teilen. Bei Grafikkarten, die so hohe Bilder nicht können, nimmt das Spiel von selbst den zweifachen Satz
   - Zwei Bildsätze: `atlas_k4` (vierfach, große Bildschirme) und `atlas_k2` (zweifach, Handys), das Spiel wählt selbst (`Mal._lade_k4`, erzwingen mit `?bilder=1` oder `2`)
   - **Kleidung und Jobs: Die erste Probe ist abgelehnt** („muss von der Qualität deutlich besser, du weichst immer wieder vom Concept ab“, 28.12.2026). Neu bauen: seine Zeichnungen vermessen wie bei Pidi (Umriss, Lage und Größe von Helm, Kragen, Taschen, Streifen), nichts dazuerfinden, wieder als Blatt zeigen. Stand der abgelehnten Probe: (`konzept/stil/trachten/blatt.jpg`, Einzelbilder in `konzept/stil/trachten/roh/`, Bau in `knete3d.py`: `tracht`, `_hemd`, `_helm`, `_haare`, Aufruf `python tools/blender/knete3d.py tracht`). Arbeiter und Astronaut nach seinen Zeichnungen, Haare nach seiner Skizze, Hemd und weibliche Figur als Vorschlag. **Sein Urteil steht aus. Seine Ansage dazu: „Bitte halte dich an die Vorgaben, also an die 2D-Konzept-Vorlagen“** (ein erster Versuch mit eigenen Entwürfen kam nicht an). Im Spiel ist davon noch nichts. Danach: alle Jobs von Planet 1 als Bilder über dem Körper (`pidi_t_<name>_v/h`, Fäuste in Handschuhfarbe), im Spiel je nach Arbeit zeichnen
   - Seine weiteren 2D-Vorlagen für die Figur liegen im Drive-Ordner „Konzept“: `1-1.png` (26 Formvarianten, eine mit Brille), `1-2.png` (mit Haaren von schräg, von vorn mit beiden Fäusten, **von hinten: glatter Rücken mit zwei Falten, beide Fäuste an den Seiten, kein Auge zu sehen**; ohne Haare von schräg und von vorn; eine Figur mit dichten Brauen). Die Rückansicht im Spiel weicht davon ab (Auge schaut hervor), er hat sie aber so freigegeben. Nur ändern, wenn er es will
   - Danach: Pidis weitere Bewegungen (pflücken, hämmern, jubeln, hungrig, schlafen, winken), die Bedienung nach dem Entwurf ist gebaut (siehe „Bedienung nach dem Entwurf gebaut“), Titelbild und Logo (wenn der Name feststeht), Geräusche und Stimmen
2. Motivations-Baustein 2: Aufträge von Besuchern am Steg (von Ercan freigegeben, noch nicht gebaut), danach 3 bis 5
3. Mit einem Kind testen (noch nicht geschehen). Ercans Urteil zu den Knetwolken und zum behobenen Stillstand abwarten
4. Offene Teile von Planet 1, siehe `konzept/PLANET1.md`: Gabelungen, Spiegelteich und Wippe, Muster, Turmuhr, Formenhäuser, sichtbare Pannen
5. Minispiel: Ercans Urteil abwarten. Offen sind negative Zahlen, eigene Bilder je Maschine, Verbindung zum Dorf (siehe `konzept/MINISPIEL.md`)
6. Planet 2 „Krümel“: erste Fassung ist gebaut (siehe oben). Ercans Urteil abwarten, dann die offenen Teile aus `konzept/PLANET2.md` und der Planet 3 „Möhria“

## Geprüft am 27.12.2026

- Probespieler ohne Fenster: Geschichte dreimal bis zum Raketenstart (8, 20 und 80 Minuten Spielzeit, alle sechs Wolken weg), Regeln in jeder Sekunde (auch: kein Pidi, Gebäude oder Weg unter einer Wolke), Einzelregeln zu Wolken, Geschenken und alten Spielständen, zwei wilde Spiele, Speichern und Laden mittendrin: 0 Fehler
- Ercans echter Spielstand vom 27.12.2026, 19:22 Uhr (aus seinem Chrome gelesen, dort nichts verändert): lädt im neuen Spiel, 10 Minuten ohne Fenster gespielt, im Browser quer und hochkant angesehen. Er steht bei „Blumenbeet“, drei Wolken bleiben
- Wolken im Browser (1280 × 720 und 390 × 844): neues Spiel, Wolken-Wunsch mit Kamerafahrt, Tafel, Wegpusten, Geschenk auspacken, alter Spielstand vom Vortag mit Wolken über den unbebauten Ecken
- Echter Browser (Chrome, 1280 × 720 und 390 × 844): Karte, die ersten 6 Wünsche von Hand geklickt, Weg malen, Tafeln aller Gebäudearten, Raketenstart, Sternenliste, Mathe-Linse, zurück zur Karte, altes Spiel
- Minispiel im Browser: Levelwahl quer und hochkant, Klasse 8 Level 1 (2 → 5 → 24) und Klasse 10 Level 20 (2 → 4 → 16 → 80 → 6400) von Hand gebaut und bis zur Landung gespielt
- Messlatte, zweite Fassung: Probespieler und Minispiel-Rechner 0 Fehler, im Testbrowser neues Dorf und Ercans Dorf quer mit doppelter Pixeldichte und hochkant angesehen, altes Aussehen und `?knete=1` unverändert. Die Bewegung selbst ist nur als gerechnete Vorschau geprüft (`konzept/stil/messlatte/pidi_bewegungen.gif`), nicht auf einem echten Gerät
- Messlatte, erste Fassung (`?knete=2`): im Testbrowser quer mit doppelter Pixeldichte (1440 × 800 und 1280 × 720) und hochkant (390 × 844) angesehen, neues Dorf und Ercans Dorf. Altes Aussehen und `?knete=1` laufen unverändert. Probespieler und Minispiel-Rechner: 0 Fehler. Online-Stand stimmt mit dem lokalen Bau überein (Prüfsumme der Spieldatei aus Ercans Chrome). In Ercans Chrome am Mac lädt `?lauf=1&knete=2`, der Stern kommt dort scharf aus dem neuen Atlas. Die Insel selbst ist dort nicht geöffnet worden, damit sein Spielstand unberührt bleibt. Nicht geprüft: ein echtes Handy, vor allem Ladezeit und Speicher mit dem großen Atlas
- **Nicht geprüft:** echtes Handy, Zoomen mit zwei Fingern, Ton nach Gehör, ein Kind am Spiel. Im Minispiel sind nur 2 der 260 Level im Browser gespielt, die übrigen nur vom Rechner

## Aufbau

- `scripts/planet1.gd`, `scripts/planet2.gd`: alles, was einen Planeten ausmacht (Dinge, Vorkommen, Gebäude, Wünsche, Knobelziele, Farben). Neue Gebäude und Wünsche hier eintragen. `scripts/daten.gd` hält die Tabellen des Planeten, der gerade gespielt wird
- `scripts/dorf.gd`: die Wirtschaft ohne Bild (Karte, Träger, Lager, Werkstätten, Häuser, Wünsche, Speichern). Läuft im Test ohne Fenster
- Gerenderte Modelle: `tools/blender/knete3d.py` (Modelle, Kamera, Licht, Pidi-Bewegungen) schreibt nach `assets/roh_k4/`, `tools/atlas.py` packt daraus `assets/bilder/atlas_k4.png`. Pidi: `tools/blender/vorlage_messen.py` vermisst Ercans Zeichnung, `pidi()` und `faust()` bauen sie nach. Im Spiel: `Mal.stil`, `Mal.male`, `Mal.ist_k4`, `Insel._male_pidi_k4` und `Insel.pidi_form` (Pidis Bewegung und seine schwebenden Hände werden gerechnet, nicht abgespielt). Ablauf in `konzept/MESSLATTE.md`
- `scripts/insel.gd`: Insel malen, Kamera, Zeiger. `scripts/anzeige.gd`: Leisten und Tafeln
- Minispiel: `scripts/level.gd` (Maschinen als Funktionen, Rechenregel), `horde.gd` (Lauf ohne Bild), `wiese.gd` (Bauen und Laufen), `flug.gd` (Rakete), `laufkarte.gd` (Levelwahl). Level in `assets/lauf.json`, erzeugt von `tools/lauf_level.gd`
- `scripts/karte.gd`: Planetenkarte. `schirm.gd` (Knöpfe), `main.gd` (Wechsel, Eingabe), `mal.gd` (Zeichenhilfen), `stand.gd` (Spielstand), `klang.gd`
- Bilder: `tools/iso.py` zeichnet Gebäude, Natur, Dinge nach `assets/roh/`. Dort liegen auch Ercans Figuren (Pidi, Rakete, Tanne, Felsen). `tools/atlas.py` packt alles in `assets/bilder/atlas.png`
- Ein Planet = eigene Tabelle und, wo nötig, eigene Regeln im selben `dorf.gd` (Planet 2: Bleche, Laden, Taler, Uhr). Modelle von Planet 2: `tools/blender/keks3d.py` → `assets/roh_p2_k4/` → `python tools/halb.py assets/roh_p2_k4 assets/roh_p2_k2` → `python tools/atlas.py assets/roh_p2_k4 assets/bilder/atlas_p2_k4 16 4096` und `python tools/atlas.py assets/roh_p2_k2 assets/bilder/atlas_p2_k2 8 2048`. Neue Bildsätze brauchen in ihrer `.import`-Datei `compress/mode=1` und `compress/lossy_quality=0.9`, sonst wird das Spiel viel größer

## Testen und veröffentlichen

- Geht es in einem Dorf nicht weiter: Spielstand als Datei nehmen (im Browser liegt er in IndexedDB `/userfs`, Datei `pidis_welt.json`, Schlüssel `dorf`) und ohne Fenster weiterspielen: `godot --headless --path . -s tests/stand.gd -- stand.json 10` schreibt alle 5 Minuten auf, was jedes Gebäude und jeder Pidi tut. Im Browser: `python tests/web.py AUSGABE 1280x720 "warte 5; bild a" "?insel=1" stand.json`

- `godot --headless --path . -s tests/dorf.gd`: spielt die Geschichte dreimal durch (sofort, eine Tat pro Minute, eine Tat alle 4 Minuten), prüft dabei jede Sekunde die Regeln, dazu Einzelregeln und zwei wilde Spiele mit 3000 zufälligen Taten. Muss mit `FEHLER: 0` enden
- `godot --headless --path . -s tests/dorf2.gd`: Planet 2, Einzelregeln (Bleche, Laden, Kasse, Uhr) und der Probespieler zweimal bis zum Raketenstart. Muss mit `FEHLER: 0` enden. `PIDIS_STAND=/tmp/b` davor schreibt Spielstände `p2_stand….json` für den Browser (`"?insel=2"`)
- `godot --headless --path . -s tests/lauf.gd`: Minispiel, alle 260 Level lösbar, 1040 Läufe der Horde gegen die Rechnung. Muss mit `FEHLER: 0` enden
- `godot --headless --path . -s tools/lauf_level.gd` würfelt die Level neu (gleiche Saat, gleiches Ergebnis). Danach den Test laufen lassen
- `PIDIS_STAND=/tmp/b` davor schreibt Spielstände, `python tests/web.py /tmp/b 1280x720 "warte 2;bild a" "?insel=1" /tmp/b/stand23.json` lädt einen davon im echten Browser und macht Bilder
- `godot --headless --path . -s tools/feindesign.gd` schreibt die Tabellen für `konzept/PLANET1.md` neu
- Nach neuen Bildern: `python tools/iso.py && python tools/atlas.py`
- Nach jeder Änderung an einem Satz der Probe (Aufgabe, Erklärung, Meldung): `tools/stimme.py` laufen lassen, sonst bleibt der Satz stumm (siehe „Die Stimme“). `tests/probe.gd` merkt das
- `sh web/bauen.sh` baut mit Godot 4.8 nach `docs/`, danach committen und pushen. `docs/laufen-los/` nicht anfassen

## Regeln

- Nie falsche Mathe zeigen. Rechnungen nur als vollständige, richtige Gleichung (8 + 5 = 13), nie als Kette
- Kein „Falsch“, kein rotes Kreuz, kein Zeitdruck, wenig Text, jede Zahl gehört zu sichtbaren Dingen
- Die Probe muss ohne Lesen gehen: Was als Text dasteht, spricht die Stimme auch (Texte in `scripts/sprache.gd`, nicht verstreut im Code)
- Pannen statt Strafen: nichts geht kaputt, niemand verschwindet
- Nur eigene oder frei nutzbare Inhalte. Myriad Pro, Bensound-Musik, die alten Klänge und das Hochschullogo bleiben draußen
- Kreise über `Mal.punkt` zeichnen, Bilder über den Atlas: sonst ruckelt es am Handy
