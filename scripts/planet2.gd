class_name P2
## Planet 2 · Keksplanet „Krümel“ (Klasse 2). Feindesign in konzept/PLANET2.md.
## Zahlenraum Klasse 2: Von jeder Sorte passen 100 ins Hunderterregal, in der Kasse liegen höchstens 100 Taler, kein Preis liegt über 100.
const NAME := "Krümel"
const UNTERTITEL := "Backen und verkaufen"
const DINGE: Array[String] = ["keks", "milch", "honig", "ei", "waffel", "zucker", "korn", "mehl", "lebkuchen"]
const DING_NAME := {keks = "Kekse", milch = "Milch", honig = "Honig", ei = "Eier", waffel = "Waffeln", zucker = "Zucker", korn = "Korn", mehl = "Mehl", lebkuchen = "Lebkuchen", taler = "Taler"}
const FRUCHT: Array[String] = ["keks"]
const KORB: Array[String] = ["milch", "honig"]
const WARE: Array[String] = ["keks", "waffel", "zucker", "korn", "mehl", "milch", "ei", "honig", "lebkuchen"]
const EINZAHL: Array[String] = ["milch", "honig", "zucker", "korn", "mehl"]
const GRENZE := 100
const PIDIS := 30
const TAG := 120.0          # ein Tag von 7 bis 19 Uhr: 10 Sekunden je Stunde
const TRAGEN := 10          # Handkarren mit 10 Plätzen
const FREIHUETTE := "waffel"
const WAHRZEICHEN := "schloss"
const START := {lager = {waffel = 8, keks = 12}, rein = {keks = 3}}
const LICHTUNG: Array = [["kornfeld", 5, -2, 5, 2], ["waffelbaum", -2, -6, 7, 3]]
const FARBEN := {wiese = Color(.66, .87, .74), ufer = Color(.86, .62, .34), kante_a = Color(.74, .5, .26), kante_b = Color(.62, .4, .2), meer = Color(.5, .34, .25), meer_hell = Color(.62, .44, .32),
	weg = Color(.95, .76, .44), weg_rand = Color(.72, .5, .24), weg_tupfer = Color(.82, .6, .3), wolke = Color(1, .84, .92)}      # Wege aus Waffel, Wolken aus Zuckerwatte
## Uhr: Der Laden hat von 9 bis 17 Uhr offen. Jede volle Stunde kommt ein Gast, um halb 3 landet die Ausflugsrakete mit 4 Gästen.
const LADEN_AUF := 9.0
const LADEN_ZU := 17.0
const AUSFLUG := 14.5
const AUSFLUG_GAESTE := 4
const KASSE := 100          # mehr Taler passen nicht in die Kasse

const NATUR := {
	waffelbaum = {name = "Waffelbaum", gibt = "waffel", voll = 6, wachsen = 9.0},
	kornfeld = {name = "Kornfeld", gibt = "korn", voll = 8, wachsen = 6.0},
	zuckerfels = {name = "Zuckerfels", gibt = "zucker", voll = 6, wachsen = 10.0},
	kuh = {name = "Milchkuh", gibt = "milch", voll = 4, wachsen = 11.0},
	nest = {name = "Hühnernest", gibt = "ei", voll = 3, wachsen = 13.0},
	bienenkorb = {name = "Bienenkorb", gibt = "honig", voll = 3, wachsen = 14.0},
	geschenk = {name = "Geschenk", gibt = "", voll = 1, wachsen = 0.0},
}

## Sechs Gebiete unter Wolken. Zehn Stück sind immer eine volle Reihe im Regal.
const WOLKEN: Array[Dictionary] = [
	{kosten = {waffel = 10}, fund = {zucker = 10}},
	{kosten = {zucker = 10}, fund = {mehl = 10}},
	{kosten = {keks = 20}, fund = {milch = 5}},
	{kosten = {mehl = 20}, fund = {honig = 5}},
	{kosten = {keks = 30}, fund = {lebkuchen = 5}},
	{kosten = {lebkuchen = 10}, fund = {keks = 20}},
]
const HAINE: Array = [
	[1, "zuckerfels", -7, 0, 5, 2],
	[2, "waffelbaum", 4, -7, 5, 2], [2, "kornfeld", 7, -5, 3, 1],
	[3, "kuh", 3, 7, 4, 2], [3, "nest", 5, 6, 3, 1],
	[4, "bienenkorb", -5, 6, 5, 2],
	[5, "kornfeld", 9, 1, 4, 2], [5, "zuckerfels", 7, 5, 3, 1],
	[6, "kuh", -7, -6, 3, 2], [6, "nest", -6, -4, 3, 1],
]

## Wie auf Planet 1, dazu neu: bleche (Backstube: Reihen mal Spalten, die Malaufgabe ist das Blech), platz (so viel fertige Ware passt hinein),
## verkauft + preis (Laden: Gäste kaufen diese Ware für Taler), taler in den Kosten (wird aus der Kasse bezahlt, ohne Träger)
const BAUTEN := {
	landeplatz = {name = "Landekapsel", kosten = {}, kisten = 0, plaetze = [3]},
	weg = {name = "Weg", kosten = {}},
	waffel = {name = "Waffelhütte", kosten = {}, sammelt = ["waffel"], weite = 3},
	ernte = {name = "Erntehütte", kosten = {waffel = 3}, sammelt = ["korn"], weite = 3},
	zuckerh = {name = "Zuckerhütte", kosten = {waffel = 4}, sammelt = ["zucker"], weite = 3},
	haus = {name = "Lebkuchenhaus", kosten = {waffel = 4}, stufen = [{lebkuchen = 4, zucker = 6}, {lebkuchen = 8, taler = 20}], plaetze = [2, 3, 4]},
	muehle = {name = "Mühle", kosten = {waffel = 6, zucker = 4}, rein = {korn = 1}, raus = {mehl = 2}, dauer = 4.0},
	back = {name = "Backstube", kosten = {waffel = 8, zucker = 6}, platz = 30, backt = "keks", bleche = [
		{reihen = 2, spalten = 5, rein = {mehl = 2, zucker = 1}, dauer = 6.0},
		{reihen = 3, spalten = 4, rein = {mehl = 3, zucker = 1}, dauer = 7.0, frei = "blech2"},
		{reihen = 4, spalten = 6, rein = {mehl = 4, zucker = 2, ei = 1}, dauer = 12.0, frei = "blech3"}]},
	regal = {name = "Hunderterregal", kosten = {waffel = 10, zucker = 6}, kisten = 10},
	laden = {name = "Laden", kosten = {waffel = 10, zucker = 8}, verkauft = "keks", preis = 2, rein = {keks = 10}},
	uhr = {name = "Turmuhr", kosten = {waffel = 8, zucker = 8, taler = 10}, schmuck = true},
	hof = {name = "Hof", kosten = {waffel = 6, mehl = 6}, sammelt = ["milch", "ei"], weite = 3},
	imker = {name = "Imkerei", kosten = {waffel = 6, taler = 10}, sammelt = ["honig"], weite = 3},
	lebk = {name = "Lebkuchenbäckerei", kosten = {waffel = 8, zucker = 8, taler = 15}, rein = {mehl = 2, honig = 1}, raus = {lebkuchen = 2}, dauer = 8.0},
	stange = {name = "Zuckerstange", kosten = {zucker = 3}, schmuck = true},
	bonbon = {name = "Bonbonbeet", kosten = {zucker = 2, honig = 1}, schmuck = true},
	bank = {name = "Bank", kosten = {waffel = 2}, schmuck = true},
	schloss = {name = "Lebkuchenschloss", gross = 2, kosten = {lebkuchen = 10, zucker = 10}, stufen = [{lebkuchen = 20, taler = 30}, {lebkuchen = 30, honig = 10, taler = 50}]},
	rampe = {name = "Startrampe", gross = 2, kosten = {waffel = 30, zucker = 30, taler = 40}, tank = {keks = 50, milch = 20}},
}
const MENUE: Array[String] = ["weg", "haus", "waffel", "ernte", "zuckerh", "muehle", "back", "regal", "laden", "uhr", "hof", "imker", "lebk", "stange", "bonbon", "bank", "schloss", "rampe"]

## art wie auf Planet 1, dazu: blech (zahl Bleche der Form Nummer blech gebacken)
const WUENSCHE: Array[Dictionary] = [
	{text = "Baue eine Waffelhütte am Waffelwald", art = "bau", typ = "waffel", zahl = 1, frei = ["waffel"]},
	{text = "Sammle 10 Waffeln: eine volle Reihe", art = "vorrat", ding = "waffel", zahl = 10},
	{text = "Baue eine Erntehütte am Kornfeld", art = "bau", typ = "ernte", zahl = 1, frei = ["ernte"]},
	{text = "Baue ein Lebkuchenhaus", art = "bau", typ = "haus", zahl = 1, frei = ["haus"]},
	{text = "5 Pidis sollen hier wohnen", art = "pidis", zahl = 5},
	{text = "Lege 5 Felder Weg", art = "weg", zahl = 5, frei = ["weg"]},
	{text = "Puste die Wolke mit dem Zucker weg", art = "sicht", ding = "zucker", frei = ["wolke"]},
	{text = "Baue eine Zuckerhütte am Zuckerfels", art = "bau", typ = "zuckerh", zahl = 1, frei = ["zuckerh"]},
	{text = "Baue eine Mühle", art = "bau", typ = "muehle", zahl = 1, frei = ["muehle"]},
	{text = "Mahle 10 Mehl", art = "vorrat", ding = "mehl", zahl = 10},
	{text = "Baue eine Backstube", art = "bau", typ = "back", zahl = 1, frei = ["back"]},
	{text = "Backe 2 Bleche: 2 Reihen zu 5", art = "blech", blech = 0, zahl = 2},
	{text = "Baue ein Hunderterregal", art = "bau", typ = "regal", zahl = 1, frei = ["regal"]},
	{text = "30 Kekse ins Regal: 3 volle Reihen", art = "vorrat", ding = "keks", zahl = 30},
	{text = "Baue einen Laden", art = "bau", typ = "laden", zahl = 1, frei = ["laden"]},
	{text = "Verdiene 20 Taler", art = "vorrat", ding = "taler", zahl = 20},
	{text = "Backe ein Blech mit 3 Reihen zu 4", art = "blech", blech = 1, zahl = 1, frei = ["blech2"]},
	{text = "8 Pidis im Dorf", art = "pidis", zahl = 8},
	{text = "Baue die Turmuhr", art = "bau", typ = "uhr", zahl = 1, frei = ["uhr"]},
	{text = "Puste die Wolke mit den Kühen weg", art = "sicht", ding = "milch"},
	{text = "Baue einen Hof bei Kühen und Hühnern", art = "bau", typ = "hof", zahl = 1, frei = ["hof"]},
	{text = "Sammle 10 Milch", art = "vorrat", ding = "milch", zahl = 10},
	{text = "Backe ein großes Blech: 4 Reihen zu 6", art = "blech", blech = 2, zahl = 1, frei = ["blech3"]},
	{text = "Puste die Wolke mit den Bienen weg", art = "sicht", ding = "honig"},
	{text = "Baue eine Imkerei", art = "bau", typ = "imker", zahl = 1, frei = ["imker"]},
	{text = "Baue eine Lebkuchenbäckerei", art = "bau", typ = "lebk", zahl = 1, frei = ["lebk"]},
	{text = "Backe 10 Lebkuchen", art = "vorrat", ding = "lebkuchen", zahl = 10},
	{text = "Mach ein Haus größer", art = "stufe", typ = "haus", stufe = 2, zahl = 1, frei = ["haus2"]},
	{text = "Baue das Lebkuchenschloss", art = "bau", typ = "schloss", zahl = 1, frei = ["schloss"]},
	{text = "12 Pidis im Dorf", art = "pidis", zahl = 12},
	{text = "Mach das Dorf schön: eine Zuckerstange", art = "bau", typ = "stange", zahl = 1, frei = ["stange", "bonbon", "bank"]},
	{text = "50 Kekse im Regal: das halbe Hunderterregal", art = "vorrat", ding = "keks", zahl = 50},
	{text = "Setz dem Schloss Türme auf", art = "stufe", typ = "schloss", stufe = 2, zahl = 1, frei = ["schloss2"]},
	{text = "Ein Haus für 4 Pidis", art = "stufe", typ = "haus", stufe = 3, zahl = 1, frei = ["haus3"]},
	{text = "50 Taler in der Kasse", art = "vorrat", ding = "taler", zahl = 50},
	{text = "Verziere das Schloss zum Fest", art = "stufe", typ = "schloss", stufe = 3, zahl = 1, frei = ["schloss3"]},
	{text = "Baue die Startrampe", art = "bau", typ = "rampe", zahl = 1, frei = ["rampe"]},
	{text = "Proviant: 50 Kekse und 20 Milch", art = "tank"},
	{text = "Starte die Rakete!", art = "start"},
]
const NEU_V2: Array[int] = []

const TUEFTELN: Array[Dictionary] = [
	{text = "Das Regal voll: 100 Kekse", art = "vorrat", ding = "keks", zahl = 100},
	{text = "3 Tage lang alle satt", art = "satt", zahl = 3},
	{text = "100 Taler in der Kasse", art = "vorrat", ding = "taler", zahl = 100},
	{text = "3 Häuser für 4 Pidis", art = "stufe", typ = "haus", stufe = 3, zahl = 3},
	{text = "30 Pidis im Dorf", art = "pidis", zahl = 30},
	{text = "Alle 6 Wolken weg", art = "wolke", zahl = 6},
]
