class_name P1
## Planet 1 · Wiesenplanet „Apfelrund“ (Klasse 1): Dinge, Vorkommen, Gebäude, Wünsche. Das Spiel liest sie über Daten (Daten.waehle(1)).
## Zahlenraum Klasse 1: Von keiner Sorte und von den Pidis gibt es mehr als 20, kein Bau kostet mehr als 20. Nur die Sterne zählen weiter.

const DINGE: Array[String] = ["apfel", "beere", "blume", "stamm", "stein", "wasser", "brett", "saft", "kuchen"]
const DING_NAME := {apfel = "Äpfel", beere = "Beeren", blume = "Blumen", stamm = "Stämme", stein = "Steine", wasser = "Wasser", brett = "Bretter", saft = "Saft", kuchen = "Kuchen"}
const NAME := "Apfelrund"
const UNTERTITEL := "Dorf gründen"
const FRUCHT: Array[String] = ["apfel", "beere"]
const KORB: Array[String] = ["saft", "kuchen"]          # was Häuser ab Stufe 2 und ab Stufe 3 zusätzlich im Korb wollen
const WARE: Array[String] = ["apfel", "beere", "blume", "stamm", "stein", "brett", "saft", "kuchen"]     # Wasser liegt nie im Lager
const EINZAHL: Array[String] = ["wasser", "saft"]        # „Saft fehlt“ statt „Äpfel fehlen“
const GRENZE := 20          # mehr als 20 von einem Ding passt nicht ins Dorf
const PIDIS := 20
const TAG := 80.0           # Sekunden von Frühstück zu Frühstück
const TRAGEN := 5           # so viel trägt ein Pidi höchstens
const FREIHUETTE := "holz"  # kostet nichts und bekommt notfalls einen Pidi von woanders: So geht der Baustoff nie ganz aus
const WAHRZEICHEN := "baumhaus"
const START := {lager = {stamm = 8, apfel = 6}, rein = {apfel = 3}}
## Vorkommen auf der Lichtung am Landeplatz: [Vorkommen, x, y vom Landeplatz aus, Anzahl, Streuung]
const LICHTUNG: Array = [["apfelbaum", 5, -2, 5, 2], ["tanne", -2, -6, 7, 3]]
const FARBEN := {wiese = Color(.6, .79, .29), ufer = Color(.96, .86, .58), kante_a = Color(.9, .77, .5), kante_b = Color(.8, .66, .4), meer = Color(.2, .6, .9), meer_hell = Color(.36, .76, .96),
	weg = Color(.94, .84, .52), weg_rand = Color(.78, .66, .36), weg_tupfer = Color(.84, .73, .42), wolke = Color.WHITE}

## Vorkommen: wachsen nach, zeigen ihre Stücke
const NATUR := {
	apfelbaum = {name = "Apfelbaum", gibt = "apfel", voll = 5, wachsen = 9.0},
	busch = {name = "Beerenbusch", gibt = "beere", voll = 3, wachsen = 14.0},
	wiese = {name = "Blumenwiese", gibt = "blume", voll = 2, wachsen = 18.0},
	tanne = {name = "Tanne", gibt = "stamm", voll = 4, wachsen = 11.0},
	fels = {name = "Felsen", gibt = "stein", voll = 6, wachsen = 11.0},
	teich = {name = "Teich", gibt = "", voll = 0, wachsen = 0.0},
	geschenk = {name = "Geschenk", gibt = "", voll = 1, wachsen = 0.0},
}

## Sechs Gebiete liegen am Anfang unter Wolken. kosten: Das kostet es, die Wolke wegzuschicken. fund: Das steckt im Geschenk darunter.
## Die Preise folgen dem Dorf: erst Äpfel, dann Stämme, Steine, Bretter, Saft, Kuchen. Zehn Stück sind immer eine volle Kiste.
const WOLKEN: Array[Dictionary] = [
	{kosten = {apfel = 5}, fund = {stein = 5}},
	{kosten = {stamm = 10}, fund = {brett = 5}},
	{kosten = {stein = 10}, fund = {saft = 3}},
	{kosten = {brett = 10}, fund = {kuchen = 3}},
	{kosten = {saft = 5}, fund = {stein = 10}},
	{kosten = {kuchen = 5}, fund = {brett = 10}},
]
## Was unter welcher Wolke wächst: [Gebiet, Vorkommen, x, y vom Landeplatz aus, Anzahl, Streuung]
const HAINE: Array = [
	[1, "fels", -7, 0, 5, 2], [1, "teich", -8, -3, 1, 0],
	[2, "tanne", 4, -7, 5, 2],
	[3, "busch", 3, 7, 6, 2],
	[4, "wiese", -5, 6, 6, 2], [4, "apfelbaum", -3, 9, 3, 1],
	[5, "teich", 8, 3, 1, 0], [5, "apfelbaum", 9, 1, 4, 2], [5, "wiese", 7, 5, 2, 1],
	[6, "busch", -7, -6, 4, 2], [6, "fels", -6, -5, 2, 1],
]

## kosten: Material für den Bau. stufen: Material für Stufe 2 und 3. plaetze: Pidis je Stufe.
## sammelt + weite: Sammelhütte. rein/raus/dauer: Werkstatt. kisten: Lagerplätze (je 10). gross: 2 = 2 x 2 Felder.
const BAUTEN := {
	landeplatz = {name = "Landekapsel", kosten = {}, kisten = 0, plaetze = [3]},      # Lager mit einer Kiste je Sorte
	weg = {name = "Weg", kosten = {}},
	sammler = {name = "Sammelhütte", kosten = {stamm = 3}, sammelt = ["apfel", "beere", "blume"], weite = 3},
	holz = {name = "Holzhütte", kosten = {}, sammelt = ["stamm"], weite = 3},      # kostet nichts: So geht das Holz nie ganz aus
	stein = {name = "Steinhütte", kosten = {stamm = 4}, sammelt = ["stein"], weite = 3},
	haus = {name = "Haus", kosten = {stamm = 4}, stufen = [{brett = 4, stein = 2}, {brett = 6, stein = 4}], plaetze = [2, 3, 4]},
	lager = {name = "Lager", kosten = {stamm = 6, stein = 4}, kisten = 4},
	saege = {name = "Säge", kosten = {stamm = 5, stein = 3}, rein = {stamm = 1}, raus = {brett = 2}, dauer = 4.0},
	brunnen = {name = "Brunnen", kosten = {stein = 6}, quelle = "wasser", dauer = 6.0},
	saft = {name = "Saftpresse", kosten = {brett = 6, stein = 4}, rein = {apfel = 2, wasser = 1}, raus = {saft = 1}, dauer = 6.0},
	back = {name = "Backstube", kosten = {brett = 8, stein = 6}, rein = {beere = 3, apfel = 1}, raus = {kuchen = 1}, dauer = 8.0},
	beet = {name = "Blumenbeet", kosten = {blume = 3, brett = 1}, schmuck = true},
	bank = {name = "Bank", kosten = {brett = 2}, schmuck = true},
	laterne = {name = "Laterne", kosten = {stein = 2, brett = 1}, schmuck = true},
	baumhaus = {name = "Baumhaus", gross = 2, kosten = {stamm = 10, stein = 6}, stufen = [{brett = 12, stein = 8, saft = 4}, {brett = 20, blume = 10, kuchen = 5}]},
	rampe = {name = "Startrampe", gross = 2, kosten = {stein = 20, brett = 20}, tank = {saft = 10, kuchen = 10}},
}
## Reihenfolge im Baumenü
const MENUE: Array[String] = ["weg", "haus", "sammler", "holz", "stein", "lager", "saege", "brunnen", "saft", "back", "beet", "bank", "laterne", "baumhaus", "rampe"]

## Die Geschichte: ein Wunsch nach dem anderen. frei = was mit diesem Wunsch neu ins Baumenü kommt ("wolke": Ab jetzt lassen sich Wolken wegpusten).
## art: bau (zahl fertige Gebäude von typ), vorrat (zahl von ding im Lager), weg (Felder), pidis, stufe (zahl Gebäude von typ ab stufe), start,
## sicht (ding wächst irgendwo, wo keine Wolke mehr liegt), wolke (zahl Wolken weg)
const WUENSCHE: Array[Dictionary] = [
	{text = "Baue eine Sammelhütte bei den Apfelbäumen", art = "bau", typ = "sammler", zahl = 1, frei = ["sammler"]},
	{text = "Sammle 5 Äpfel", art = "vorrat", ding = "apfel", zahl = 5},
	{text = "Baue eine Holzhütte am Wald", art = "bau", typ = "holz", zahl = 1, frei = ["holz"]},
	{text = "Baue ein Haus für neue Pidis", art = "bau", typ = "haus", zahl = 1, frei = ["haus"]},
	{text = "5 Pidis sollen hier wohnen", art = "pidis", zahl = 5},
	{text = "Lege 5 Felder Weg", art = "weg", zahl = 5, frei = ["weg"]},
	{text = "Puste die Wolke mit dem Stein weg", art = "sicht", ding = "stein", frei = ["wolke"]},
	{text = "Baue eine Steinhütte am Felsen", art = "bau", typ = "stein", zahl = 1, frei = ["stein"]},
	{text = "Sammle 6 Steine", art = "vorrat", ding = "stein", zahl = 6},
	{text = "Baue ein Lager", art = "bau", typ = "lager", zahl = 1, frei = ["lager"]},
	{text = "Sammle 12 Äpfel: eine volle Kiste und 2", art = "vorrat", ding = "apfel", zahl = 12},
	{text = "Baue ein zweites Haus", art = "bau", typ = "haus", zahl = 2},
	{text = "Baue eine Säge", art = "bau", typ = "saege", zahl = 1, frei = ["saege"]},
	{text = "Säge 6 Bretter", art = "vorrat", ding = "brett", zahl = 6},
	{text = "Baue einen Brunnen", art = "bau", typ = "brunnen", zahl = 1, frei = ["brunnen"]},
	{text = "Baue eine Saftpresse", art = "bau", typ = "saft", zahl = 1, frei = ["saft"]},
	{text = "Presse 4 Saft", art = "vorrat", ding = "saft", zahl = 4},
	{text = "Mach ein Haus größer", art = "stufe", typ = "haus", stufe = 2, zahl = 1, frei = ["haus2"]},
	{text = "8 Pidis im Dorf", art = "pidis", zahl = 8},
	{text = "Baue das große Baumhaus", art = "bau", typ = "baumhaus", zahl = 1, frei = ["baumhaus"]},
	{text = "Puste die Wolke mit den Beeren weg", art = "sicht", ding = "beere"},
	{text = "Sammle 9 Beeren", art = "vorrat", ding = "beere", zahl = 9},
	{text = "Baue eine Backstube", art = "bau", typ = "back", zahl = 1, frei = ["back"]},
	{text = "Backe 3 Kuchen", art = "vorrat", ding = "kuchen", zahl = 3},
	{text = "Puste die Wolke mit den Blumen weg", art = "sicht", ding = "blume"},
	{text = "Mach das Dorf schön: ein Blumenbeet", art = "bau", typ = "beet", zahl = 1, frei = ["beet", "bank", "laterne"]},
	{text = "Ein Haus für 4 Pidis", art = "stufe", typ = "haus", stufe = 3, zahl = 1, frei = ["haus3"]},
	{text = "Baue eine Hütte ins Baumhaus", art = "stufe", typ = "baumhaus", stufe = 2, zahl = 1, frei = ["baumhaus2"]},
	{text = "12 Pidis im Dorf", art = "pidis", zahl = 12},
	{text = "Schmücke das Baumhaus zum Fest", art = "stufe", typ = "baumhaus", stufe = 3, zahl = 1, frei = ["baumhaus3"]},
	{text = "Baue die Startrampe", art = "bau", typ = "rampe", zahl = 1, frei = ["rampe"]},
	{text = "Pack ein: 10 Saft und 10 Kuchen", art = "tank"},
	{text = "Starte die Rakete!", art = "start"},
]

## Diese Wünsche kamen mit den Wolken dazu (Platz in der alten Liste), damit alte Spielstände an der richtigen Stelle weitergehen
const NEU_V2: Array[int] = [6, 19, 22]

## Knobelziele für Starke, jederzeit offen
const TUEFTELN: Array[Dictionary] = [
	{text = "Zwei volle Kisten: 20 Äpfel", art = "vorrat", ding = "apfel", zahl = 20},
	{text = "3 Tage lang alle satt", art = "satt", zahl = 3},
	{text = "Eine lange Straße: 20 Felder Weg", art = "weg", zahl = 20},
	{text = "3 Häuser für 4 Pidis", art = "stufe", typ = "haus", stufe = 3, zahl = 3},
	{text = "20 Pidis im Dorf", art = "pidis", zahl = 20},
	{text = "Alle 6 Wolken weg", art = "wolke", zahl = 6},
]
