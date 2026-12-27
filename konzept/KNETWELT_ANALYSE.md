# Knetwelt: Analyse nach Ercans Urteil zur Probe

**Nachtrag 27.12.2026:** Ercan hat Weg B und den Vorschlag zur Bedienung freigegeben („ja beides“). Die Messlatte und der Entwurf der Bedienung sind gebaut: `MESSLATTE.md`.

Stand 27.12.2026. **Das hier ist nur Analyse. Gebaut wird erst nach Ercans Go.**

Ercans Urteil zur Probe (`?insel=1&knete=1`), 27.12.2026:

> „alle grafiken sehen sehr niedrigauflösend aus und haben einen weissen rand (bitte orientiere dich an der qualität von Clash of clans! Komplett erstmal analysieren bevor du weiterbaust. Die Pidis dürfen keine beine haben und sollen bitte sehr schön animiert werden. UI ist zudem überladen und auch nicht wirklich übersichtlich und schön.“

Entschieden damit: Pidi hat keine Beine. Messlatte ist Clash of Clans.

## 1. Warum die Probe unscharf ist (gemessen)

| | auf dem erzeugten Blatt | im Spiel abgelegt | gezeigt am Mac (Retina) | gezeigt am Handy |
| --- | --- | --- | --- | --- |
| Haus | 297 × 246 Pixel | 118 × 105 | 266 bis 502 breit | 84 bis 217 breit |
| Apfelbaum | 271 × 284 | 132 × 138 | 297 bis 561 breit | 94 bis 242 breit |

Die Spannen gelten vom Start-Zoom bis ganz nah. Am Mac wird jedes Bild also auf das 2,3- bis 4,3-Fache gezogen, am Handy bis auf das 1,8-Fache.

Drei Ursachen, alle in meinem Herstellweg:

1. **Ein Bild für 16 bis 30 Gegenstände.** Jeder Gegenstand bekam nur rund 250 Pixel.
2. **Ich habe die Bilder auf das alte Raster verkleinert** (Feld 128 Pixel breit). Dabei ging das 2,5-Fache an Schärfe verloren.
3. **Das Spiel rechnet in voller Bildschirmauflösung** und zieht die kleinen Bilder groß. Die alten gezeichneten Bilder waren genauso klein, bei flachen Farben mit hartem Umriss fällt das kaum auf. Knete mit feiner Struktur verschwimmt sofort.

Was nötig ist: Ein Bild muss mindestens so viele Pixel haben, wie es ganz nah am größten Bildschirm zeigt. Das heißt Gebäude rund 512 Pixel breit (das Vierfache von heute), Pidi rund 256, Waren rund 128. Für Handys reicht die halbe Größe aus denselben Vorlagen.

## 2. Woher der weiße Rand kommt (gemessen)

Die Gegenstände wurden aus einem fast weißen Blatt geschnitten. Am Rand jedes Gegenstands sind die Pixel eine Mischung aus Gegenstand und weißem Grund. Gemessen (Helligkeit 0 bis 100): Rand beim Haus 72, innen 58. Bei der Holzhütte 75 gegen 49. Zwischen 6 und 11 von 100 Randpixeln sind fast weiß. Dazu kommen Reste des Blattschattens unter Kapsel und Brunnen.

Mit Nachbessern am Ausschneiden geht das nicht sauber weg. Es braucht Bilder, die von Anfang an durchsichtig sind (gerendert), oder Vorlagen auf kräftig farbigem Grund mit ordentlichem Freistellen.

## 3. Was „Qualität von Clash of Clans“ heißt

Die Grafik von Clash of Clans ist vorgerendertes 3D: Gebäude und Figuren sind 3D-Modelle, aus denen Bilder gerechnet werden. Supercell nennt als Vorteil, dass sich so alles leicht in Retina-Auflösung rendern ließ (Quelle: [PocketGamer, The making of Clash of Clans](https://www.pocketgamer.biz/feature/45814/chart-rush-making-of-clash-of-clans/)).

Daraus die Messlatte für Pidi's World:

1. Scharf bei jedem Zoom, auf Handy und Retina
2. Eine Kamera, ein Licht, ein Material für alles. Schatten als eigene weiche Ebene auf dem Boden, kein Hof
3. Dicke, klare Formen: Jedes Gebäude erkennt man auch daumennagelgroß
4. Ausbaustufen sehen deutlich verschieden aus
5. Figuren bewegen sich in gerenderten Bildfolgen: stehen, laufen, arbeiten, jubeln
6. Bedienung: wenige feste Elemente, groß, der Rest erscheint beim Antippen

Dahinter steht ein Studio mit vielen Grafikern. Wir können Verfahren und Messlatte übernehmen. Einzelne Modelle werden schlichter sein als dort.

## 4. Drei Wege dorthin

**A. Weiter mit erzeugten Bildern, nur größer.** Ein Gegenstand je Bild mit 1024 Pixeln, kräftig farbiger Grund, sauberes Freistellen.
- Dafür: schnell, viele Details, sieht aus wie das Concept Art
- Dagegen: Winkel und Licht schwanken von Bild zu Bild. Pidi lässt sich so nicht schön animieren, weil jedes Einzelbild etwas anders aussieht. Rund 70 Bilder in Canva plus Nacharbeit. Ränder besser, aber nicht sicher sauber

**B. 3D-Modelle, zu Bildern gerendert, wie bei Clash of Clans.** Jedes Modell entsteht als Skript in Blender. Blender ist im Arbeitsbereich installierbar (geprüft: verfügbar als `bpy` 5.3, gerendert ist noch nichts).
- Dafür: jede Auflösung aus derselben Vorlage, echte Durchsichtigkeit ohne Rand, Schatten als eigene Ebene, gleiche Kamera und gleiches Licht für alles, Pidi als Bildfolgen animierbar. Das Spiel selbst bleibt, wie es ist
- Dagegen: rund 45 Modelle plus Pidi mit seinen Bewegungen. Modelle aus Skripten sind schlichter als die Konzeptbilder. Knete verzeiht das: runde Grundformen, leichte Dellen, Fingerabdruck-Struktur

**C. Echtes 3D im Spiel** (Godot 3D mit fester Schrägkamera).
- Dafür: immer scharf, Pidis frei beweglich, echte Schatten
- Dagegen: Die ganze Darstellung der Insel müsste neu geschrieben werden. Im Browser auf dem Handy gehen nur einfache Licht- und Materialeffekte, Knete wirkt dort flacher als gerendert. Größtes Risiko

**Empfehlung: Weg B.** Die Konzeptbilder der Knetwelt bleiben die Vorlage, nach der modelliert wird.

## 5. Pidi: ohne Beine, schön animiert

- Aussehen nach Ercans Original: birnenförmiger Körper, keine Beine, Stummelarme, große Augen, kräftige Brauen
- Fortbewegung wie ein Knetklumpen: hüpfen und rutschen. Beim Aufkommen staucht er sich, beim Absprung streckt er sich
- Bewegungen: stehen (atmen, blinzeln, umsehen), hüpfen, tragen (der Turm auf dem Kopf wackelt mit), pflücken, hämmern, essen und jubeln, hungrig (schlaff, langsam), schlafen in der Nacht, winken beim Antippen
- Technik bei Weg B: 12 bis 16 Bilder je Bewegung, zwei Blickrichtungen (von vorn, von hinten), links und rechts gespiegelt. Dazu im Spiel Stauchen, Strecken und ein weicher Schatten. Das passt in einen eigenen Atlas

## 6. Bedienung: was überladen ist, und ein Vorschlag

Gezählt im Spiel: In einem weit gebauten Dorf stehen bis zu 21 Elemente dauerhaft im Bild. Oben 12 Schilder (Pidis, freie Pidis, Kisten, Sonne, 8 Waren), darunter Wunsch und Hinweis, rechts oben 3 Knöpfe, links unten 3, rechts unten Bauen. Die Tafel zu einem Gebäude nimmt 28 % der Bildhöhe über die ganze Breite. Kästen und Schrift stammen aus dem alten Aussehen.

Vorschlag, nach dem Grundsatz „dauerhaft nur das Nötigste“:

1. **Oben links ein Wunsch-Band:** Pidi-Kopf, ein Satz, Fortschritt. Ein Hinweis erscheint nur als Sprechblase dieses Pidis, wenn etwas klemmt
2. **Oben rechts die Sterne.** Dahinter ein Menü mit Ton, Mathe-Linse und Planetenkarte
3. **Waren nur bei Bedarf:** dauerhaft die Pidis (frei und gesamt in einem Schild) und höchstens die 3 Waren, die der Wunsch oder das gewählte Gebäude gerade braucht. Alle Waren zeigt das Lager beim Antippen, als Zehnerkisten
4. **Unten rechts Bauen, unten links Überblick.** Plus und Minus entfallen (zwei Finger, Mausrad)
5. **Tafeln als kleine Karte am Gebäude** statt als Leiste über die ganze Breite: großes Bild, höchstens eine Zeile Text, Knöpfe mit Bild
6. **Ein Aussehen:** Knöpfe und Schilder aus Knete, eine Schrift in zwei Größen

Damit sinkt die Zahl der festen Elemente von bis zu 21 auf etwa 7. Vor dem Bauen kommt ein Entwurf als Bild.

## 7. Vorgeschlagene Reihenfolge (nichts davon ist gebaut)

1. **Messlatte nach Weg B:** Haus, Apfelbaum, Landekapsel und Pidi ohne Beine mit drei Bewegungen (stehen, hüpfen, tragen), in vierfacher Auflösung. Als Bild und in der Probe. Ercan vergleicht mit Clash of Clans und entscheidet
2. **Entwurf der Bedienung als Bild:** Spielbildschirm und eine Gebäude-Karte
3. Nach seinem Go: alle Modelle, alle Bewegungen, neue Bedienung
4. Danach die Motivations-Bausteine 2 bis 5

Die Probe von heute bleibt unter `?knete=1` erreichbar, bis die Messlatte sie ersetzt.

## 8. Offen, für Ercan

- Weg B (3D-Modelle, gerendert)?
- Bedienung wie in Abschnitt 6, vor allem: Waren nur bei Bedarf zeigen?
