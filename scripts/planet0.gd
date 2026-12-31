class_name P0
## Probe des neuen Spielprinzips (konzept/SPIELPRINZIP.md) auf der Insel von Planet 1. Hier steht nur, was von Planet 1 abweicht:
## Daten.waehle(0) nimmt die Tabellen von P1 und legt diese darüber. Die Regeln der Probe selbst stehen in scripts/probe.gd.
## Einzige Währung sind Äpfel. Gebäude kosten nichts und kommen fertig vom Händler, Hunger gibt es nicht (Mahlzeiten sind Wünsche).

const UNTERTITEL := "Probe: Gebäude zum Anfassen"
const ESSEN := false         # kein Frühstück, kein Hunger, kein Einzug von selbst
const KAPSELKISTE := 200     # so viel passt von einer Sorte in die Kapsel
const GRENZE := 200
const PIDIS := 12
const START := {lager = {}, rein = {}, pidis = 2}
## Wolken kosten volle Körbe Äpfel, darunter liegt ein Geschenk mit Äpfeln (krumme Zahlen, damit das Lager nicht immer rund ist)
const WOLKEN: Array[Dictionary] = [
	{kosten = {apfel = 10}, fund = {apfel = 6}},
	{kosten = {apfel = 10}, fund = {apfel = 8}},
	{kosten = {apfel = 20}, fund = {apfel = 7}},
	{kosten = {apfel = 20}, fund = {apfel = 9}},
	{kosten = {apfel = 30}, fund = {apfel = 13}},
	{kosten = {apfel = 30}, fund = {apfel = 16}},
]
const BAUTEN := {
	landeplatz = {name = "Landekapsel", kosten = {}, kisten = 0, plaetze = [2]},
	weg = {name = "Weg", kosten = {}},
	sammler = {name = "Sammelhütte", kosten = {}, sammelt = ["apfel"], weite = 4},
	haus = {name = "Haus", kosten = {}, stufen = [], plaetze = [2]},
	laterne = {name = "Laterne", kosten = {}, schmuck = true},
	# Orte, die der Händler bringt. Jeder ist ein Spielzeug (Probe.SPIEL_VON), im Dorf selbst tun sie nichts
	beet = {name = "Blumenbeet", kosten = {}, schmuck = true},
	stein = {name = "Hüpfsteine", kosten = {}},
	bank = {name = "Bank zum Aufstellen", kosten = {}, schmuck = true},
	saege = {name = "Brückenbauer", kosten = {}},
	lager = {name = "Vorratslager", kosten = {}},
	holz = {name = "Schatzweg", kosten = {}},
	brunnen = {name = "Spiegelbrunnen", kosten = {}},
	saft = {name = "Apfelrutsche", kosten = {}},
	beeren = {name = "Beerenversteck", kosten = {}, bild = "n_busch"},
	kloetze = {name = "Bauklötze", kosten = {}, bild = "b_baustelle"},
	back = {name = "Keksbäckerei", kosten = {}},
	angel = {name = "Angelteich", kosten = {}, bild = "n_teich"},
	uhr = {name = "Turmuhr", kosten = {}},
	raetsel = {name = "Blumenrätsel", kosten = {}, bild = "n_wiese"},
	markt = {name = "Händlerplatz", kosten = {}},
	baumhaus = {name = "Baumhaus", gross = 2, kosten = {}, stufen = []},
	rampe = {name = "Startrampe", gross = 2, kosten = {}, tank = {}},
}
const MENUE: Array[String] = []
const WUENSCHE: Array[Dictionary] = []
const NEU_V2: Array[int] = []
const TUEFTELN: Array[Dictionary] = []
