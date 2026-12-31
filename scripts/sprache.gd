class_name Sprache
extends RefCounted
## Alles, was die Probe spricht. Die Stimme liest vor, was sonst nur als Text dasteht: So geht das Spiel auch für Kinder, die noch nicht lesen.
## Gesprochen wird wie in Kunterpark mit fertigen Aufnahmen: tools/stimme.py spricht jeden Satz, den alle() liefert, einmal vorab
## (assets/stimme/<Kürzel>.ogg, das Kürzel ist der Anfang der Prüfsumme des Satzes). Neue oder geänderte Sätze: Skript noch einmal starten.
## Abgespielt wird mit Klang.sprich(text): Der Text wird in Sätze geteilt, jeder Satz ist eine Aufnahme.

## Wie ein Minispiel geht. Kommt die ersten beiden Male von selbst, nach langem Zögern noch einmal und immer, wenn man den Satz oben antippt
const ERKLAER := {
	korb = "Tipp auf einen Ast. Dann fallen seine Äpfel in den Korb. Der Korb hat zehn Plätze. Was nicht mehr hineinpasst, schnappt sich der Igel.",
	wippe = "Links liegt etwas Schweres. Tipp unten die Äpfel an, dann legen sie sich auf die Wippe. Leg so viele auf, bis die Wippe gerade steht. Ein Tipp auf die Wippe nimmt etwas wieder herunter.",
	tisch = "Zieh die Äpfel aus der Schale auf die Teller. Oder tipp einen Teller an, dann hüpft ein Apfel hin. Sind alle zufrieden, dann läute die Glocke.",
	muster = "Schau dir die Blumen genau an. Wo das Fragezeichen ist, fehlt eine. Tipp unten die Blume an, die dorthin gehört.",
	huepfen = "Unten sind die Sprünge. Tipp einen an, dann hüpft Pidi so viele Steine weiter. Pass auf: Wo ein Stein fehlt, fällt Pidi ins Wasser.",
	reihe = "Tipp zwei Pidis an, dann tauschen sie die Plätze.",
	bruecke = "Tipp unten ein Brett an, dann legt es sich über den Bach. Die Brücke muss genau bis zum anderen Ufer reichen. Ein Tipp auf die Brücke nimmt das letzte Brett wieder weg.",
	blick = "Schau dir die Schalen an. Tipp die richtige an.",
	weg = "Tipp die Pfeile an und bau einen Weg. Mit dem grünen Knopf läuft Pidi los.",
	spiegel = "In der Mitte ist ein Spiegel. Auf einer Seite liegen Seerosen. Tipp auf der anderen Seite die Felder an, bis es aussieht wie im Spiegel.",
	rutsche = "Tipp auf eine Weiche, dann klappt sie um. Tipp auf den Apfel, dann rollt er los. Jeder Apfel soll in einer Schale landen.",
	paare = "Tipp zwei Blätter an, die zusammengehören.",
	tuerme = "Tipp über einen Turm, dann kommt ein Klotz obendrauf. Tipp auf einen Klotz, dann kommt er wieder herunter. Der rote Turm bleibt, wie er ist.",
	sortieren = "Oben wartet ein Keks. Tipp das Fach an, in das er gehört.",
	angeln = "Die Fische schwimmen hin und her. Tipp die Fische an, die passen. Lass dir Zeit, sie kommen immer wieder vorbei.",
	uhr = "Tipp auf eine Zahl, dann springt der kleine Zeiger dorthin. Die Pfeile drehen eine Stunde vor oder zurück. Stimmt die Uhr, dann läute die Glocke.",
	kasten = "Wähl unten eine Blume aus und tipp auf ein leeres Feld. In jeder Reihe und in jeder Spalte darf jede Blume nur einmal stehen.",
}
## Manche Arten gehen anders: Dann gilt diese Erklärung statt der allgemeinen (Schlüssel: Spielzeug/Art, die Art nennt Spielzeug.sprech_art)
const ERKLAER_ART := {
	"wippe/tausch": "Der Händler tauscht. Tipp unten die Äpfel an, dann legen sie sich auf die Wippe. Steht die Wippe gerade, dann gehört es dir.",
	"tisch/wuensche": "Manche Pidis zeigen über ihrem Kopf, wie viele Äpfel sie sich wünschen. Zieh die Äpfel aus der Schale auf die Teller. Sind alle zufrieden, dann läute die Glocke.",
	"reihe/folge": "Die Pidis halten Karten hoch. Wo das Fragezeichen ist, fehlt einer. Unten warten Pidis mit Karten. Tipp den an, der dorthin gehört.",
	"spiegel/bunt": "In der Mitte ist ein Spiegel. Auf einer Seite liegen Seerosen. Tipp auf der anderen Seite die Felder an, bis es aussieht wie im Spiegel. Unten wählst du die Farbe.",
	"paare/verdeckt": "Die Beeren sind unter den Blättern versteckt. Tipp zwei Blätter an. Gehören sie zusammen, bleiben sie offen. Merk dir, was wo liegt.",
	"sortieren/beides": "Oben wartet ein Keks. Über den Fächern stehen die Farben, links daneben die Formen. Tipp das Fach an, in das er gehört.",
	"sortieren/fremd": "Schau dir alle Kekse an. Einer ist anders. Tipp ihn an.",
	"angeln/partner": "Neben dem Eimer siehst du, wie viele schon drin sind. Tipp den Fisch an, der genau die fehlenden bringt.",
	"uhr/halb": "Tipp auf eine Zahl, dann springt der kleine Zeiger dorthin. Die Pfeile drehen eine Stunde vor oder zurück. Der dritte Knopf dreht eine halbe Stunde weiter. Stimmt die Uhr, dann läute die Glocke.",
}
const LOB: Array[String] = ["Super!", "Genau so!", "Toll gemacht!", "Klasse!", "Das war spitze!", "Prima!", "Wunderbar!", "Geschafft!"]
const NOCHMAL := "Fast! Probier es noch einmal."
const ABGEMACHT := "Abgemacht!"

const TAUSCH := "Tausch: Leg Äpfel auf, bis die Wippe gerade steht."
const AEPFEL_HOLEN := "Du hast zu wenig Äpfel. Tipp auf den gelben Knopf und füll erst einen Korb."

# ---------- Auf der Insel ----------
const HALLO := "Hallo! Schön, dass du da bist. Die Pidis sind auf einer neuen Insel gelandet. Sie haben viele Wünsche. Oben links siehst du sie. Tipp einen Wunsch an, dann zeige ich dir, wo es hingeht."
const WUNSCH_TIPP := "Oben links siehst du die Wünsche der Pidis. Tipp einen an!"
const PFEIL := "Tipp dorthin, wo der Pfeil zeigt."
const WOLKE_TIPP := "Tipp die Wolke an."
const HAENDLER_WEG := "Der Händler ist unterwegs. Gleich landet er wieder."
const BALLON := "Ein Ballon! Der Händler ist gelandet."
const PAKET_DA := "Der Händler bringt etwas Neues. Stell es auf!"
const PAKET_TIPP := "Tipp unten rechts auf das Paket."
const WOHIN := "Wohin damit? Schieb es an seinen Platz."
const HAKEN := "Dann tipp auf den grünen Haken."
const ERST_PAKET := "Stell erst das Paket auf."
const MEHR_AEPFEL := "Dafür brauchst du mehr Äpfel. Fülle Körbe!"
const WOLKE := "Unter der Wolke ist etwas versteckt. Der grüne Knopf pustet sie weg. Das kostet Äpfel."
const VERSETZEN := "Mit dem gelben Knopf kannst du es an einen anderen Platz stellen."
const FEST := "Das Fest! Alle Pidis sind froh. Das hast du geschafft!"
const FEST_WEITER := "Tipp auf den grünen Knopf, dann geht es weiter."
const BUCH_LEER := "Das Buch ist noch leer. Tüftel schreibt auf, was du herausfindest."
const BUCH := "Das ist Tüftels Buch. Hier steht alles, was du herausgefunden hast."
const DANKE := "Danke!"
const NEUE_SEITE := "Neue Seite im Buch!"
const HUETTE_KANN := "Die Hütte kann es jetzt selbst!"
const HAUS_KANN := "Das Haus kann es jetzt selbst!"
const BESSER := "Noch besser gezeigt!"
const GESCHENK := "Ein Geschenk vom Händler!"
const EINZUG := "%s zieht ein!"
const WUNSCH_TAUSCH := "%s wünscht sich: %s. Tausche beim Händler!"
const WUNSCH_WOLKE := "%s ist neugierig: Was ist unter der Wolke?"
const LERNEN := "Zeig der Hütte, wie man Körbe füllt!"
const ARTIKEL := {haus = "ein Haus", sammler = "eine Sammelhütte", beet = "ein Blumenbeet", laterne = "eine Laterne", bank = "eine Bank"}
const GERADE := "Gerade! Geht es mit weniger Stücken?"
const TISCH_ERSATZ: Array[String] = ["Deck den Tisch!", "Beide wollen gleich viel.", "Alle wollen gleich viel."]

static var _schnitt: RegEx

## Teilt einen Text in Sätze. Jeder Satz ist eine Aufnahme (dieselbe Regel steht in tools/stimme.py)
static func saetze(text: String) -> Array[String]:
	if not _schnitt:
		_schnitt = RegEx.new()
		_schnitt.compile("(?:[^.!?…]|\\.(?=\\d))+(?:[.!?…]+|$)")
	var l: Array[String] = []
	for m in _schnitt.search_all(text.replace("\n", " ")):
		var s := m.get_string().strip_edges()
		if s.length() > 1: l.append(s)
	return l

static func datei(satz: String) -> String: return "res://assets/stimme/%s.ogg" % satz.md5_text().left(12)

## Alle Texte, die das Spiel sprechen kann. tools/stimme_liste.gd gibt ihre Sätze an tools/stimme.py
static func alle() -> Array[String]:
	var l: Array[String] = []
	for sp in Aufgaben.SPIELE:
		for a: Dictionary in Aufgaben.leiter(sp): l.append(str(a.satz))
	for k: String in ERKLAER: l.append(ERKLAER[k])
	for k: String in ERKLAER_ART: l.append(ERKLAER_ART[k])
	l.append_array(LOB)
	l.append_array(TISCH_ERSATZ)
	l.append_array([NOCHMAL, ABGEMACHT, TAUSCH, AEPFEL_HOLEN, HALLO, WUNSCH_TIPP, PFEIL, WOLKE_TIPP, HAENDLER_WEG, BALLON, PAKET_DA, PAKET_TIPP, WOHIN, HAKEN, ERST_PAKET, MEHR_AEPFEL, WOLKE, VERSETZEN, FEST, FEST_WEITER, BUCH_LEER, BUCH,
		DANKE, NEUE_SEITE, HUETTE_KANN, HAUS_KANN, BESSER, GESCHENK, LERNEN, GERADE])
	var figuren: Array[String] = ["tueftel", "naschi", "mimi", "momo"]
	for i in Probe.NEUE.size(): figuren.append("neu%d" % i)
	for k in figuren:
		var name_ := Probe.name_von(k)
		l.append(Probe.vorstellung(k))
		l.append(EINZUG % name_)
		l.append(WUNSCH_WOLKE % name_)
		for typ: String in ["haus", "sammler", "laterne"]: l.append(WUNSCH_TAUSCH % [name_, ARTIKEL[typ]])
	return l
