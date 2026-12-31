class_name Probe
extends RefCounted
## Die Probe des neuen Spielprinzips (konzept/SPIELPRINZIP.md), Regeln ohne Bild (tests/probe.gd):
## Figuren mit Macken, ihre Wünsche, Herzen, Gebäude als Spielzeug (Korb, Wippe, Tisch), Beibringen, Notizbuch, fliegender Händler.
## Die Insel und die Spielzeuge rufen hier nur an und lesen die Ereignisse. Das Dorf darunter ist das von Planet 1 mit den Tabellen aus planet0.gd.

## Die festen Figuren. Die Zwillinge haben dieselbe Farbe und wollen immer gleich viel, Naschi nimmt sich von allem eins
const FIGUREN := {
	tueftel = {name = "Tüftel", ton = Color(1, 1, 1)},
	naschi = {name = "Naschi", ton = Color(1.0, 1.28, .52)},
	mimi = {name = "Mimi", ton = Color(.8, .62, 1.25)},
	momo = {name = "Momo", ton = Color(.8, .62, 1.25)},
}
## Wer später einzieht
const NEUE: Array = [["Bo", Color(.5, 1.2, 1.1)], ["Lu", Color(.62, .8, 1.3)], ["Pip", Color(1.25, .82, .9)], ["Nuno", Color(.75, 1.15, .7)], ["Ela", Color(1.2, 1.0, .7)], ["Tom", Color(.7, .9, 1.1)]]
## Was die Ware des Händlers wiegt, in Äpfeln: beim ersten, zweiten, dritten Kauf dieser Sorte. Was hier nicht steht, wiegt 6, 9, 12 …
const GEWICHT := {haus = [7, 12, 14, 16], sammler = [9, 11], laterne = [4, 6, 8]}
const FEST_HERZEN := 26         # so viele Herzen, dann feiern die Pidis ein Fest (Ende des ersten Bogens)
const LERN_RUNDEN := 3          # so oft zeigen, dann kann es das Gebäude selbst
const OFFEN_HOECHSTENS := 3
## Die ersten Wünsche in fester Folge: Jeder führt ein Spielzeug ein. Danach wünschen sich die Pidis reihum die nächste Aufgabe
## eines Spielzeugs, das es im Dorf schon gibt (aufgaben.gd), und hin und wieder etwas Besonderes (Wolke, Tausch, Beibringen)
const DREHBUCH: Array[Dictionary] = [
	{wer = "naschi", art = "spiel", spiel = "korb", herzen = 1},
	{wer = "tueftel", art = "tausch", typ = "haus", herzen = 2},
	{wer = "mimi", art = "spiel", spiel = "tisch", herzen = 2},
]
## Neue Orte bringt der Händler als Geschenk, sobald genug Herzen da sind. Jeder Ort ist ein neues Spielzeug
const ORTE: Array[Dictionary] = [
	{spiel = "muster", typ = "beet", ab = 4},
	{spiel = "huepfen", typ = "stein", ab = 7},
	{spiel = "reihe", typ = "bank", ab = 10},
	{spiel = "bruecke", typ = "saege", ab = 13},
	{spiel = "blick", typ = "lager", ab = 16},
	{spiel = "weg", typ = "holz", ab = 19},
	{spiel = "spiegel", typ = "brunnen", ab = 22},
	# nach dem Fest (26 Herzen) kommen weitere, damit es danach immer wieder etwas Neues gibt
	{spiel = "rutsche", typ = "saft", ab = 25},
	{spiel = "paare", typ = "beeren", ab = 28},
	{spiel = "tuerme", typ = "kloetze", ab = 31},
	{spiel = "sortieren", typ = "back", ab = 34},
	{spiel = "angeln", typ = "angel", ab = 37},
	{spiel = "uhr", typ = "uhr", ab = 40},
	{spiel = "kasten", typ = "raetsel", ab = 43},
]
## Welches Gebäude welches Spielzeug ist
const SPIEL_VON := {sammler = "korb", markt = "wippe", haus = "tisch", landeplatz = "tisch", beet = "muster", stein = "huepfen", bank = "reihe", saege = "bruecke", lager = "blick", holz = "weg", brunnen = "spiegel",
	saft = "rutsche", beeren = "paare", kloetze = "tuerme", back = "sortieren", angel = "angeln", uhr = "uhr", raetsel = "kasten"}
const ZEICHEN := {korb = "s_korb_voll", wippe = "b_markt", tisch = "s_teller", muster = "s_blume0", huepfen = "s_stein", reihe = "b_bank", bruecke = "b_saege", blick = "s_schale", weg = "n_geschenk", spiegel = "s_seerose",
	rutsche = "b_saft", paare = "d_beere", tuerme = "s_klotz", sortieren = "s_keks3", angeln = "s_fisch0", uhr = "b_uhr", kasten = "n_wiese"}

var dorf: Dorf
var herzen := 0
var seiten: Array[Dictionary] = []     # Notizbuch: {art, teile, summe}
var wuensche: Array[Dictionary] = []   # offen: {nr, wer, art, typ, n, stand, herzen, bau, start}
var erfuellt := 0
var _buch: Array[int] = []             # Stellen im Drehbuch, die noch kommen
var stufen := {}                       # Spielzeug -> Nummer der nächsten Aufgabe auf seiner Leiter
var gemacht := {}                      # Spielzeug -> so viele Aufgaben geschafft
var geschenkt := 0                     # so viele Orte hat der Händler schon gebracht
var _reihum: Array[String] = []        # Spielzeuge in der Reihenfolge, in der sie zuletzt gewünscht wurden
var gehoert := {}                      # Erklärung (Spielzeug oder Spielzeug/Art) -> wie oft sie schon von selbst gesprochen wurde
var _zuletzt := {}                     # Figur -> Nummer ihres letzten Wunsches: Wer am längsten nichts wollte, ist als Nächster dran
var _pause := 1.5                      # Sekunden bis zum nächsten Wunsch
var _naechster := 1
var gelernt := {sammler = {zahl = 0, sauber = 0, fertig = false}, haus = {zahl = 0, sauber = 0, fertig = false}}
var figur := {}                        # Pidi-Nummer -> Schlüssel der Figur ("naschi" oder "neu2")
var gekauft := {}                      # Sorte -> wie oft schon getauscht
var haendler_weg := 0.0                # Sekunden, bis der Ballon wieder da ist
var pakete: Array[String] = []         # getauscht, aber noch nicht aufgestellt
var igel := 0                          # Äpfel, die der Igel bekommen hat
var fest := false
var korb_unsauber := 0                 # so viele der letzten Körbe sind übergelaufen
var tisch_daneben := false             # beim letzten Essen war jemand nicht zufrieden
var tisch_ersatz := false              # der Tisch gerade ist ein Ersatz, weil noch zu wenige Pidis da sind: Er zählt, aber die Aufgabe wartet
var alle_gaeste := false               # nur zum Prüfen: Alle vier Figuren können am Tisch sitzen, auch wenn sie noch nicht eingezogen sind
var statistik := {zeit = 0.0, nach_fest = 0.0, koerbe = 0, sauber = 0, tausch = 0, mahl = 0, perfekt = 0, aufgaben = 0, glatt = 0}
var ereignisse: Array[Dictionary] = []
var _takt := 0.0
var zufall := RandomNumberGenerator.new()


# ---------- Spielzeug 1: der Apfelkorb mit zehn Mulden ----------
class Korb:
	const PLAETZE := 6            # so viele Äste hängen am Baum
	var mulden := 0               # belegte Mulden
	var vor := 0                  # lagen schon drin, als der Korb kam
	var teile: Array[int] = []    # was in diesen Korb gelegt wurde (zuerst der Rest von vorher)
	var daneben := 0              # bei diesem Korb übergelaufen
	var aeste: Array[int] = []    # Äpfel je Platz, 0 = wächst gerade nach
	var uhr: Array[float] = []
	var stufe := 0                # 0: beim allerersten Korb hängen zwei Fünfer vorn
	var regel_teile := 0          # der Korb soll mit genau so vielen Ästen voll werden (0 = egal)
	var bis := 5                  # so groß sind die Äste höchstens
	var vor_fest := 0             # so viele Äpfel liegen schon im Korb, wenn er kommt
	var zufall := RandomNumberGenerator.new()

	func _init(stufe_ := 0, saat := 0) -> void:
		stufe = stufe_
		if saat != 0: zufall.seed = saat
		else: zufall.randomize()
		for i in PLAETZE:
			aeste.append(0)
			uhr.append(0.0)
		# Beim ersten Mal hängen zwei Fünfer vorn: zwei Griffe, und der Korb ist voll
		var anfang: Array[int] = [5, 5, 2, 3, 4, 1]
		for i in PLAETZE: aeste[i] = anfang[i] if stufe == 0 else zufall.randi_range(1, 5)
		neuer_korb()

	## Die Wünsche einer Aufgabe (aufgaben.gd): schon gefüllte Mulden, Zahl der Äste, Größe der Äste. Gilt ab dem nächsten Korb
	func stelle(a: Dictionary, neu_haengen := true) -> void:
		regel_teile = int(a.get("teile", 0))
		bis = int(a.get("bis", 5))
		vor_fest = int(a.get("vor", 0))
		if neu_haengen:
			for i in PLAETZE: aeste[i] = zufall.randi_range(1, bis)
		neuer_korb()

	func neuer_korb() -> void:
		teile.clear()
		daneben = 0
		vor = vor_fest
		mulden = vor
		if vor > 0: teile.append(vor)
		for i in PLAETZE: aeste[i] = mini(aeste[i], bis)
		_sichere()

	func frei() -> int: return 10 - mulden
	func voll() -> bool: return mulden >= 10
	func sauber() -> bool: return daneben == 0
	## So viele Äste sind in diesem Korb schon gelandet
	func gelegt() -> int: return teile.size() - (1 if vor > 0 else 0)
	## Genau voll, nichts daneben, und mit so vielen Ästen wie gewünscht
	func wie_gewuenscht() -> bool: return voll() and sauber() and (regel_teile == 0 or gelegt() == regel_teile)

	## Einen Ast in den Korb schütteln: so viele Äpfel fallen hinein, so viele kullern daneben
	func lege(i: int) -> Dictionary:
		if i < 0 or i >= PLAETZE or aeste[i] <= 0 or voll(): return {}
		var n := aeste[i]
		var rein := mini(n, frei())
		mulden += rein
		daneben += n - rein
		teile.append(n)
		aeste[i] = 0
		uhr[i] = 1.1
		return {zahl = n, rein = rein, daneben = n - rein, voll = voll()}

	func tick(dt: float) -> void:
		var gewachsen := false
		for i in PLAETZE:
			if aeste[i] > 0: continue
			uhr[i] -= dt
			if uhr[i] <= 0:
				aeste[i] = _neue_groesse(i)
				gewachsen = true
		if gewachsen: _sichere()

	## So viele Äste fehlen noch, wenn der Korb eine bestimmte Zahl von Ästen will und das noch aufgehen kann (sonst 0)
	func noch_aeste() -> int:
		if regel_teile <= 0 or gelegt() >= regel_teile: return 0
		var noch := regel_teile - gelegt()
		return noch if frei() >= noch and frei() <= noch * bis else 0

	## Geht es mit diesen Ästen noch so auf, wie der Korb es will?
	func moeglich(liste: Array) -> bool:
		var noch := noch_aeste()
		return genau(frei(), liste, noch) if noch > 0 else geht(frei(), liste)

	## Ein neuer Ast wächst so, dass der Korb mit dem, was hängt, genau voll werden kann
	func _neue_groesse(platz: int) -> int:
		var wahl: Array[int] = []
		for n in range(1, bis + 1): wahl.append(n)
		for i in range(wahl.size() - 1, 0, -1):
			var k := zufall.randi_range(0, i)
			var t := wahl[i]
			wahl[i] = wahl[k]
			wahl[k] = t
		if frei() <= 0 or moeglich(aeste): return wahl[0]
		for s in wahl:
			var probe_ := aeste.duplicate()
			probe_[platz] = s
			if moeglich(probe_): return s
		return wahl[0]

	## Hängt nichts Passendes und wächst auch nichts nach, hängt der Baum eine passende Auswahl hin
	func _sichere() -> void:
		if frei() <= 0 or moeglich(aeste): return
		for i in PLAETZE:
			if aeste[i] == 0: return      # hier wächst gleich etwas nach
		# den Rest in Äste zerlegen: so viele, wie der Korb will, sonst so wenige wie nötig oder einer mehr
		var rest := frei()
		var noch := noch_aeste()
		if noch == 0: noch = clampi(ceili(rest / float(bis)) + zufall.randi_range(0, 1), 1, mini(PLAETZE, rest))
		var plaetze: Array[int] = []
		for i in PLAETZE: plaetze.insert(zufall.randi_range(0, plaetze.size()), i)
		for i in noch:
			var bleiben := noch - i - 1
			var t := zufall.randi_range(maxi(1, rest - bleiben * bis), mini(bis, rest - bleiben))
			aeste[plaetze[i]] = t
			rest -= t

	## Lässt sich ziel genau aus einigen der Zahlen zusammensetzen?
	static func geht(ziel: int, liste: Array) -> bool:
		var da := {0: true}
		for z: int in liste:
			if z <= 0: continue
			for s: int in da.keys():
				if s + z <= ziel: da[s + z] = true
		return da.has(ziel)

	## Lässt sich ziel aus genau so vielen der Zahlen zusammensetzen?
	static func genau(ziel: int, liste: Array, anzahl: int) -> bool:
		var da := {Vector2i(0, 0): true}      # (Summe, Stück)
		for z: int in liste:
			if z <= 0: continue
			for s: Vector2i in da.keys():
				if s.x + z <= ziel and s.y < anzahl: da[Vector2i(s.x + z, s.y + 1)] = true
		return da.has(Vector2i(ziel, anzahl))

	## Ein Ast, der jetzt gut passt (für den Wink von Tüftel): am liebsten einer, der genau füllt, sonst der größte, mit dem es noch aufgeht
	func tipp() -> int:
		var rest := frei()
		var noch := noch_aeste()
		var bester := -1
		for i in PLAETZE:
			if aeste[i] <= 0 or aeste[i] > rest: continue
			var uebrig := aeste.duplicate()
			uebrig[i] = 0
			var gut := false
			if noch > 0: gut = (aeste[i] == rest and noch == 1) or (noch > 1 and genau(rest - aeste[i], uebrig, noch - 1))
			else: gut = aeste[i] == rest or geht(rest - aeste[i], uebrig)
			if gut and (bester < 0 or aeste[i] > aeste[bester]): bester = i
		return bester


# ---------- Spielzeug 2: die Wippe des Händlers ----------
class Wippe:
	const WERTE: Array[int] = [1, 2, 5, 10]     # Apfel, Zweig, Ast, voller Korb
	var typ := ""                # was der Händler anbietet
	var links := 7               # so viel wiegt seine Ware
	var mit_l := 0               # Pidis, die links mitfahren. Jeder wiegt so viel wie ein Apfel
	var mit_r := 0
	var rechts: Array[int] = []  # was das Kind aufgelegt hat
	var vorrat := 0              # Äpfel im Lager
	var frei := false            # nur wiegen: Stücke gibt es beliebig viele, es kostet nichts
	var erlaubt: Array[int] = [1, 2, 5, 10]
	var bild := ""               # was beim Wiegen links liegt
	var muss_flink := false      # gilt erst mit so wenigen Stücken wie möglich

	func soll() -> int: return links + mit_l - mit_r
	func liegt() -> int:
		var n := 0
		for w in rechts: n += w
		return n
	func rest() -> int: return vorrat - liegt()
	func kann(wert: int) -> bool: return erlaubt.has(wert) and (frei or rest() >= wert)
	func reicht() -> bool: return frei or vorrat >= soll()
	func lege(wert: int) -> bool:
		if not kann(wert): return false
		rechts.append(wert)
		return true
	func nimm(i: int) -> void:
		if i >= 0 and i < rechts.size(): rechts.remove_at(i)
	## -1: die Ware ist schwerer, 0: im Gleichgewicht, 1: die Äpfel sind schwerer
	func kippt() -> int: return signi(liegt() - soll())
	func gleich() -> bool: return liegt() == soll()
	## So wenige Stücke braucht man mindestens
	static func wenigste(n: int) -> int: return n / 10 + (n % 10) / 5 + (n % 5) / 2 + (n % 5) % 2
	## So wenige Stücke braucht es mit diesen Sorten mindestens (99: geht nicht)
	static func wenigste_mit(n: int, werte: Array) -> int:
		var best: Array[int] = [0]
		for s in range(1, n + 1):
			var m := 99
			for w: int in werte:
				if w <= s and best[s - w] + 1 < m: m = best[s - w] + 1
			best.append(m)
		return best[n]
	func flink() -> bool: return gleich() and rechts.size() <= wenigste_mit(soll(), erlaubt)
	## Die Wippe steht gerade, und so, wie die Aufgabe es will
	func fertig() -> bool: return gleich() and (not muss_flink or flink())


# ---------- Spielzeug 3: Tisch decken ----------
class Tisch:
	var gaeste: Array[String] = []     # Figuren am Tisch
	var teller: Array[int] = []
	var will: Array[int] = []          # 0 = möchte so viel wie die anderen, sonst mindestens so viele
	var schale := 0
	var anfang := 0                    # so viele Äpfel kamen aus dem Lager

	func setze(figuren: Array, aepfel: int, wuensche_: Array = []) -> void:
		gaeste.assign(figuren)
		teller.clear()
		will.clear()
		for i in gaeste.size():
			teller.append(0)
			will.append(int(wuensche_[i]) if i < wuensche_.size() else 0)
		schale = aepfel
		anfang = aepfel

	## Naschi nimmt sich einen, bevor es losgeht
	func nasche() -> int:
		var i := gaeste.find("naschi")
		if i < 0 or schale <= 0: return -1
		schale -= 1
		teller[i] += 1
		return i

	## Einen Apfel bewegen. -1 ist die Schale
	func bewege(von: int, nach: int) -> bool:
		if von == nach or von < -1 or nach < -1 or von >= teller.size() or nach >= teller.size(): return false
		if (schale if von < 0 else teller[von]) <= 0: return false
		if von < 0: schale -= 1
		else: teller[von] -= 1
		if nach < 0: schale += 1
		else: teller[nach] += 1
		return true

	func zufrieden(i: int) -> bool:
		if teller[i] <= 0: return false
		if will[i] > 0: return teller[i] >= will[i]
		# Wer nichts Bestimmtes will, schaut auf die anderen: Keiner von ihnen soll mehr haben.
		# Und in die Schale: Reicht es dort noch für eine Runde, ist noch nicht fertig verteilt
		var gleiche := 0
		for k in teller.size():
			if will[k] > 0: continue
			gleiche += 1
			if teller[k] > teller[i]: return false
		return schale < gleiche

	func bereit() -> bool:
		for n in teller:
			if n <= 0: return false
		return true

	func alle_zufrieden() -> bool:
		for i in teller.size():
			if not zufrieden(i): return false
		return true


# ---------- Anfang ----------
func _init(d: Dorf, saat := 0) -> void:
	dorf = d
	if saat != 0: zufall.seed = saat
	else: zufall.randomize()
	for i in DREHBUCH.size(): _buch.append(i)
	for t: String in ["haus", "sammler", "laterne", "markt", "wolke"]: dorf.frei[t] = true
	for o in ORTE: dorf.frei[o.typ] = true
	if dorf.pidis.size() >= 2 and figur.is_empty():
		figur[dorf.pidis[0].id] = "tueftel"
		figur[dorf.pidis[1].id] = "naschi"
	if not markt(): _stelle_markt()

func markt() -> Dorf.Bau:
	for b in dorf.bauten:
		if b.typ == "markt": return b
	return null

## Der Händlerplatz steht von Anfang an neben der Kapsel
func _stelle_markt() -> void:
	var c := dorf.kapsel.feld
	for r in range(2, 6):
		for d: Vector2i in [Vector2i(-r, r - 1), Vector2i(r - 1, r), Vector2i(-r, 0), Vector2i(0, r), Vector2i(r, 0), Vector2i(-r, -r)]:
			if dorf.kann_bauen("markt", c + d) and not dorf.sperrt("markt", c + d):
				dorf.baue_fertig("markt", c + d)
				dorf.ereignisse.clear()
				return


# ---------- Figuren ----------
func schluessel(p: Dorf.Pidi) -> String: return str(figur.get(p.id, ""))
static func name_von(k: String) -> String:
	if FIGUREN.has(k): return FIGUREN[k].name
	if k.begins_with("neu"): return NEUE[int(k.substr(3)) % NEUE.size()][0]
	return "Pidi"
static func ton_von(k: String) -> Color:
	if FIGUREN.has(k): return FIGUREN[k].ton
	if k.begins_with("neu"): return NEUE[int(k.substr(3)) % NEUE.size()][1]
	return Color.WHITE

## Ein Satz, der die Figur vorstellt (Tipp auf einen Pidi)
static func vorstellung(k: String) -> String:
	match k:
		"tueftel": return "Das ist Tüftel. Er schreibt alles in sein Buch."
		"naschi": return "Das ist Naschi. Naschi nascht immer zuerst."
		"mimi", "momo": return "Das ist %s. Die Zwillinge wollen immer gleich viel." % name_von(k)
	return "Das ist %s." % name_von(k)

func pidi_von(k: String) -> Dorf.Pidi:
	for p in dorf.pidis:
		if figur.get(p.id, "") == k: return p
	return null

## Wer in einem Haus wohnt, als Figuren
func bewohner(b: Dorf.Bau) -> Array[String]:
	var l: Array[String] = []
	for p in dorf.pidis:
		if p.heim == b: l.append(schluessel(p))
	return l

func haeuser() -> Array[Dorf.Bau]:
	var l: Array[Dorf.Bau] = []
	for b in dorf.bauten:
		if dorf.ist_haus(b) and b.fertig and b.bewohner > 0: l.append(b)
	return l


# ---------- Ablauf ----------
func tick(dt: float) -> void:
	statistik.zeit = float(statistik.zeit) + dt
	if fest: statistik.nach_fest = float(statistik.nach_fest) + dt
	if haendler_weg > 0:
		haendler_weg -= dt
		if haendler_weg <= 0: ereignisse.append({art = "haendler"})
	for e in dorf.ereignisse:
		if str(e.art) == "morgen": _morgen()
	_pause -= dt
	_takt += dt
	if _takt < .5: return
	_takt = 0
	for w: Dictionary in wuensche.duplicate():
		if _ist_erfuellt(w): _erfuelle(w)
	if _pause <= 0 and wuensche.size() < (1 if erfuellt < 3 else OFFEN_HOECHSTENS): _naechster_wunsch()

## Häuser, die es gelernt haben, decken morgens selbst den Tisch: ein Apfel je Pidi, dafür ein Herz
func _morgen() -> void:
	if not gelernt.haus.fertig: return
	for b in haeuser():
		if dorf.nimm_aus_lager("apfel", b.bewohner):
			herz(1, b)
			ereignisse.append({art = "satt", bau = b})

func herz(n: int, bei: Variant = null) -> void:
	if n <= 0: return
	herzen += n
	ereignisse.append({art = "herz", zahl = n, bei = bei})
	_geschenke()
	if not fest and herzen >= FEST_HERZEN:
		fest = true
		ereignisse.append({art = "fest"})


# ---------- Wünsche ----------
func _naechster_wunsch() -> void:
	for i in _buch:
		var e: Dictionary = DREHBUCH[i]
		if not _geht(e): continue
		_buch.erase(i)
		_wuensche(e)
		return
	if _buch.is_empty(): _wuensche(_freier_wunsch())

## Kann dieser Wunsch jetzt schon kommen?
func _geht(e: Dictionary) -> bool:
	if not pidi_von(str(e.wer)): return false
	for w in wuensche:
		if str(w.art) == str(e.art) and str(w.get("spiel", "")) == str(e.get("spiel", "")): return false
	if str(e.art) == "spiel": return hat_spiel(str(e.spiel))
	return true

## Gibt es dieses Spielzeug schon im Dorf?
func hat_spiel(spiel: String) -> bool:
	match spiel:
		"korb": return true
		"wippe": return erfuellt >= 1
		"tisch": return haeuser().size() > 1
	for typ: String in SPIEL_VON:
		if SPIEL_VON[typ] == spiel and dorf.zahl_bauten(typ) > 0: return true
	return false

func spiele_da() -> Array[String]:
	var l: Array[String] = []
	for sp in Aufgaben.SPIELE:
		if hat_spiel(sp): l.append(sp)
	return l

## Die Aufgabe, die bei diesem Spielzeug als Nächstes dran ist
func aufgabe(spiel: String) -> Dictionary: return Aufgaben.hole(spiel, int(stufen.get(spiel, 0)))

func hat_wunsch(spiel: String) -> bool:
	for w in wuensche:
		if str(w.art) == "spiel" and str(w.spiel) == spiel: return true
	return false

func _wuensche(e: Dictionary) -> void:
	if e.is_empty(): return
	var w := {nr = _naechster, wer = str(e.wer), art = str(e.art), spiel = str(e.get("spiel", "")), typ = str(e.get("typ", "")), n = int(e.get("n", 1)), stand = 0, herzen = int(e.get("herzen", 2)), bau = 0, start = 0}
	_naechster += 1
	_zuletzt[str(w.wer)] = int(w.nr)
	match str(w.art):
		"spiel":
			_reihum.erase(str(w.spiel))
			_reihum.append(str(w.spiel))
		"wolke": w.start = dorf.wolken_weg()
		"tausch": w.start = dorf.zahl_bauten(str(w.typ))
	wuensche.append(w)
	ereignisse.append({art = "wunsch", wunsch = w})

## Wer sich als Nächstes etwas wünscht: wer gerade nichts offen hat und am längsten nicht dran war. So wünscht nie dieselbe Figur dreimal hintereinander
func _wer_wuenscht() -> String:
	var best := "tueftel"
	var best_rang := 1 << 40
	for k: String in figur.values():
		var rang := int(_zuletzt.get(k, -1))
		for w in wuensche:
			if str(w.wer) == k: rang += 1000000
		if rang < best_rang:
			best_rang = rang
			best = k
	return best

## Nach dem Drehbuch: reihum das Spielzeug, das am längsten nicht dran war. Jeder vierte Wunsch ist etwas Besonderes
func _freier_wunsch() -> Dictionary:
	var wer := _wer_wuenscht()
	if _naechster % 4 == 0:
		var b := _besonderer(wer)
		if not b.is_empty(): return b
	var best := ""
	for sp in spiele_da():
		if hat_wunsch(sp): continue
		if not _reihum.has(sp): return {wer = wer, art = "spiel", spiel = sp}
		if best == "" or _reihum.find(sp) < _reihum.find(best): best = sp
	return {wer = wer, art = "spiel", spiel = best} if best != "" else _besonderer(wer)

func _besonderer(wer: String) -> Dictionary:
	var arten := {}
	for w in wuensche: arten[str(w.art)] = true
	if not arten.has("lernen") and dorf.zahl_bauten("sammler") > 0 and not bool(gelernt.sammler.fertig): return {wer = "tueftel", art = "lernen", typ = "sammler", herzen = 3}
	if not arten.has("tausch") and pakete.is_empty():
		if dorf.zahl_bauten("sammler") == 0: return {wer = "tueftel", art = "tausch", typ = "sammler", herzen = 2}
		if _naechster % 8 == 0 and dorf.pidis.size() + 2 <= Daten.PIDIS: return {wer = wer, art = "tausch", typ = "haus", herzen = 3}
	if not arten.has("wolke") and dorf.wolken_weg() < Dorf.ZONEN and _naechster % 8 == 4: return {wer = wer, art = "wolke", herzen = 3}
	if not arten.has("tausch") and pakete.is_empty() and dorf.zahl_bauten("laterne") < 3: return {wer = wer, art = "tausch", typ = "laterne", herzen = 2}
	return {}

func _ist_erfuellt(w: Dictionary) -> bool:
	match str(w.art):
		"spiel": return int(w.stand) >= int(w.n)
		"tausch": return dorf.zahl_bauten(str(w.typ)) > int(w.start)
		"wolke": return dorf.wolken_weg() > int(w.start)
		"lernen": return bool(gelernt[w.typ].fertig)
	return false

## Fortschritt eines Wunsches von 0 bis 1 (für den Balken)
func fortschritt(w: Dictionary) -> float:
	match str(w.art):
		"spiel": return clampf(float(w.stand) / maxf(1, float(w.n)), 0, 1)
		"lernen": return clampf(float(gelernt[w.typ].zahl) / LERN_RUNDEN, 0, 1)
	return 0.0

func _erfuelle(w: Dictionary) -> void:
	wuensche.erase(w)
	erfuellt += 1
	if erfuellt == 1: ereignisse.append({art = "erster_haendler"})
	_pause = 2.5
	ereignisse.append({art = "erfuellt", wunsch = w})
	herz(int(w.herzen), pidi_von(str(w.wer)))

## Ein Satz zum Wunsch: bei einem Spielzeug der Satz seiner nächsten Aufgabe
func satz(w: Dictionary) -> String:
	var wer := name_von(str(w.wer))
	match str(w.art):
		"spiel": return str(aufgabe(str(w.spiel)).satz)
		"tausch": return Sprache.WUNSCH_TAUSCH % [wer, _mit_artikel(str(w.typ))]
		"wolke": return Sprache.WUNSCH_WOLKE % wer
		"lernen": return Sprache.LERNEN
	return ""

static func _mit_artikel(typ: String) -> String:
	return Sprache.ARTIKEL.get(typ, "ein Haus")

## Bild für die Wunschblase
func zeichen(w: Dictionary) -> String:
	match str(w.art):
		"spiel": return str(ZEICHEN.get(str(w.spiel), "stern"))
		"tausch", "lernen": return Daten.bild(str(w.typ))
		"wolke": return "wolke"
	return "stern"

## Eine Aufgabe ist geschafft: Die Leiter dieses Spielzeugs rückt eins weiter, ein Wunsch danach ist erfüllt.
## Ohne Wunsch gespielt gibt es trotzdem ein Herz. glatt: ohne Panne
func geschafft(spiel: String, glatt := true) -> void:
	stufen[spiel] = int(stufen.get(spiel, 0)) + 1
	gemacht[spiel] = int(gemacht.get(spiel, 0)) + 1
	statistik.aufgaben = int(statistik.aufgaben) + 1
	if glatt: statistik.glatt = int(statistik.glatt) + 1
	var gewuenscht := false
	for w in wuensche:
		if str(w.art) == "spiel" and str(w.spiel) == spiel and int(w.stand) < int(w.n):
			w.stand = int(w.stand) + 1
			gewuenscht = true
			break
	if not gewuenscht: herz(1)
	ereignisse.append({art = "geschafft", spiel = spiel, glatt = glatt})

## Ein Spielzeug aus regeln.gd meldet sich fertig. Prüft, ob es so lief, wie die Aufgabe es wollte, schreibt die Seite ins Buch und zählt.
## Gibt zurück, ob die Aufgabe geschafft ist (sonst: noch einmal versuchen)
func abschluss(spiel: String, r: Variant) -> bool:
	var gut := false
	var glatt := true
	if r is Regeln.Muster:
		var m: Regeln.Muster = r
		gut = m.fertig()
		glatt = m.pannen == 0
		if gut and glatt: seite("muster", m.folge.slice(0, mini(m.folge.size(), maxi(6, m.einheit.size() * 2))), 0)
	elif r is Regeln.Bruecke:
		var b: Regeln.Bruecke = r
		gut = b.wie_gewuenscht()
		glatt = b.pannen == 0
		if b.drueben() and b.liegt.size() >= 2: seite("bruecke", b.liegt, b.laenge)
	elif r is Regeln.Huepfen:
		var h: Regeln.Huepfen = r
		gut = h.wie_gewuenscht()
		glatt = h.platsch == 0
		if h.fertig() and h.weg.size() >= 2 and h.weg.size() <= 5: seite("huepfen", h.weg, h.pos)
	elif r is Regeln.Reihe:
		var o: Regeln.Reihe = r
		gut = o.sortiert()
		glatt = o.zuege <= o.werte.size()
		if gut: seite("reihe", o.werte, -1 if o.ab else 1)
	elif r is Regeln.Folge:
		var f: Regeln.Folge = r
		gut = f.fertig()
		glatt = f.pannen == 0
		if gut: seite("folge", f.folge, 0)
	elif r is Regeln.Weg:
		var w: Regeln.Weg = r
		gut = w.wie_gewuenscht()
		glatt = w.pannen == 0
		if gut and w.befehle.size() <= 8: seite("weg", w.befehle, 0)
	elif r is Regeln.Spiegel:
		gut = (r as Regeln.Spiegel).fertig()
		glatt = (r as Regeln.Spiegel).pannen == 0
	elif r is Regeln.Blick:
		var k: Regeln.Blick = r
		gut = k.fertig()
		glatt = k.fehl == 0
		var letzte: Array = k.runden.back()
		if gut and letzte.size() == 2: seite("blick", [Regeln.Blick.menge(letzte[0]), Regeln.Blick.menge(letzte[1])], 0)
	elif r is Regeln.Rutsche:
		gut = (r as Regeln.Rutsche).wie_gewuenscht()
		glatt = (r as Regeln.Rutsche).pannen == 0
	elif r is Regeln.Sortieren:
		var s: Regeln.Sortieren = r
		gut = s.fertig()
		glatt = s.pannen == 0
		# so viele lagen in jedem Fach: eine Zerlegung
		if gut and s.nach != "fremd" and s.nach != "beides" and s.drin.size() <= 4:
			var n := 0
			for d in s.drin: n += d
			seite("kekse", s.drin, n)
	elif r is Regeln.Paare:
		var p: Regeln.Paare = r
		gut = p.fertig()
		glatt = p.daneben == 0
		if gut and p.art == "summe": seite("paare", p.paare[0], p.ziel)
		elif gut and p.art == "doppelt": seite("paare", [int(p.paare[0][0]), int(p.paare[0][0])], int(p.paare[0][1]))
	elif r is Regeln.Tuerme:
		var t: Regeln.Tuerme = r
		gut = t.fertig()
		var a := aufgabe(spiel)
		if gut and (t.alles or t.summe > 0):
			var teile: Array = []
			var n := 0
			for i in t.freie():
				teile.append(t.hoehen[i])
				n += t.hoehen[i]
			seite("tuerme", teile, n)
		elif gut and a.has("folge"): seite("folge", t.hoehen, 0)
		elif gut and a.has("rechnung"): _seite_rechnung(a.rechnung)
	elif r is Regeln.Uhr:
		gut = (r as Regeln.Uhr).stimmt()
		glatt = (r as Regeln.Uhr).pannen == 0
		if gut and aufgabe(spiel).has("rechnung"): _seite_rechnung(aufgabe(spiel).rechnung)
	elif r is Regeln.Angeln:
		var g: Regeln.Angeln = r
		gut = g.fertig()
		glatt = g.pannen == 0
		if gut and not g.gefangen.is_empty():
			match g.art:
				"mehr": seite("blick", [g.gefangen.min(), g.grenze], 0)
				"weniger": seite("blick", [g.gefangen.max(), g.grenze], 0)
				"partner": seite("angeln", [g.eimer.back(), g.gefangen.back()], g.ziel)
	elif r is Regeln.Kasten:
		gut = (r as Regeln.Kasten).fertig()
		glatt = (r as Regeln.Kasten).pannen == 0
	if gut: geschafft(spiel, glatt)
	return gut

## Baut die Regeln eines Spielzeugs aus regeln.gd für seine nächste Aufgabe
func regel(spiel: String) -> Variant:
	var a := aufgabe(spiel)
	match spiel:
		"muster": return Regeln.Muster.aus(a)
		"bruecke": return Regeln.Bruecke.aus(a)
		"huepfen": return Regeln.Huepfen.aus(a)
		"reihe": return Regeln.Folge.aus(a) if a.has("folge") else Regeln.Reihe.aus(a)
		"weg": return Regeln.Weg.aus(a)
		"spiegel": return Regeln.Spiegel.aus(a)
		"blick": return Regeln.Blick.aus(a)
		"rutsche": return Regeln.Rutsche.aus(a)
		"sortieren": return Regeln.Sortieren.aus(a)
		"paare": return Regeln.Paare.aus(a)
		"tuerme": return Regeln.Tuerme.aus(a)
		"uhr": return Regeln.Uhr.aus(a)
		"angeln": return Regeln.Angeln.aus(a)
		"kasten": return Regeln.Kasten.aus(a)
	return null

## Seite aus einer Rechnung der Aufgabe: [3, 2, 5] wird „3 + 2 = 5“, [9, -3, 6] wird „9 − 3 = 6“ (mit Bögen wie bei den Hüpfsteinen)
func _seite_rechnung(re: Array) -> void: seite("rechnung", [int(re[0]), int(re[1])], int(re[2]))

## Der Händler bringt neue Orte, sobald genug Herzen da sind
func _geschenke() -> void:
	while geschenkt < ORTE.size() and herzen >= int(ORTE[geschenkt].ab) and _buch.is_empty():
		var o: Dictionary = ORTE[geschenkt]
		geschenkt += 1
		pakete.append(str(o.typ))
		ereignisse.append({art = "geschenk", typ = str(o.typ), spiel = str(o.spiel)})


# ---------- Spielzeug 1: Korb ----------
func korb_spiel(saat := 0) -> Korb:
	# Beim allerersten Korb hängen zwei Fünfer vorn
	var erster := int(statistik.koerbe) == 0
	var k := Korb.new(0 if erster else 1, saat)
	k.stelle(aufgabe("korb"), not erster)
	return k

## Ein Korb ist voll: zehn Äpfel ins Lager. Genau gefüllt gibt eine Seite im Buch. Gibt zurück, ob die Aufgabe damit geschafft ist
func korb_voll(k: Korb) -> bool:
	dorf.gib_ins_lager("apfel", 10)
	statistik.koerbe = int(statistik.koerbe) + 1
	igel += k.daneben
	if k.sauber():
		statistik.sauber = int(statistik.sauber) + 1
		korb_unsauber = 0
		seite("korb", k.teile, 10)
	else: korb_unsauber += 1
	zeige("sammler", k.sauber())
	ereignisse.append({art = "korb", sauber = k.sauber()})
	var gut := str(aufgabe("korb").art) == "voll" or k.wie_gewuenscht()
	if gut: geschafft("korb", k.sauber())
	return gut


# ---------- Spielzeug 2: Wippe ----------
func haendler_da() -> bool: return haendler_weg <= 0 and erfuellt >= 1

## Was der Händler zum Tausch anbietet: das, was sich gerade jemand wünscht, sonst reihum Schmuck, Häuser und Orte, die es schon gibt
func angebot() -> String:
	for w in wuensche:
		if str(w.art) == "tausch": return str(w.typ)
	var wahl: Array[String] = ["laterne"]
	if dorf.zahl_bauten("sammler") == 0: wahl.append("sammler")
	if dorf.pidis.size() + 2 <= Daten.PIDIS: wahl.append("haus")
	for i in geschenkt:
		if dorf.zahl_bauten(str(ORTE[i].typ)) > 0: wahl.append(str(ORTE[i].typ))
	return wahl[int(statistik.tausch) % wahl.size()]

func gewicht(typ: String) -> int:
	var mal := int(gekauft.get(typ, 0))
	if not GEWICHT.has(typ): return mini(6 + mal * 3, 18)
	var l: Array = GEWICHT[typ]
	return int(l[mini(mal, l.size() - 1)])

## Wünscht sich jemand das Wiegen, wiegt der Händler seine Sachen (kostet nichts). Sonst wird getauscht: Äpfel gegen Ware
func wippe_spiel() -> Wippe:
	if hat_wunsch("wippe"): return wiegen(aufgabe("wippe"))
	var w := Wippe.new()
	w.typ = angebot()
	w.links = gewicht(w.typ)
	w.vorrat = dorf.verfuegbar("apfel")
	return w

static func wiegen(a: Dictionary) -> Wippe:
	var w := Wippe.new()
	w.frei = true
	w.bild = str(a.bild)
	w.links = int(a.gewicht)
	w.mit_l = int(a.get("mit_l", 0))
	w.mit_r = int(a.get("mit_r", 0))
	w.erlaubt.assign(a.get("erlaubt", [1, 2, 5, 10]))
	w.muss_flink = bool(a.get("flink", false))
	return w

## Die Wippe steht gerade: Die Äpfel gehen an den Händler, die Ware kommt als Paket
func getauscht(w: Wippe) -> bool:
	if w.frei or not w.gleich() or not dorf.nimm_aus_lager("apfel", w.liegt()): return false
	gekauft[w.typ] = int(gekauft.get(w.typ, 0)) + 1
	statistik.tausch = int(statistik.tausch) + 1
	pakete.append(w.typ)
	haendler_weg = 9.0
	if w.rechts.size() >= 2: seite("wippe", w.rechts, w.liegt())
	ereignisse.append({art = "tausch", typ = w.typ})
	return true

## Gewogen: Die Wippe steht gerade, so wie die Aufgabe es will
func gewogen(w: Wippe) -> bool:
	if not w.frei or not w.fertig(): return false
	if w.rechts.size() >= 2: seite("wippe", w.rechts, w.liegt())
	geschafft("wippe", w.flink())
	return true

## Ein Paket ist aufgestellt. In ein Haus ziehen gleich zwei ein, eine Hütte wartet, bis man es ihr zeigt, ein neuer Ort bringt sofort einen Wunsch mit
func aufgestellt(b: Dorf.Bau) -> void:
	pakete.erase(b.typ)
	if dorf.ist_haus(b) and b.bewohner == 0:
		var erste := not pidi_von("mimi")
		for i in 2:
			if dorf.pidis.size() >= Daten.PIDIS: break
			var p := dorf._neuer_pidi(b)
			b.bewohner += 1
			figur[p.id] = (["mimi", "momo"][i] if erste else "neu%d" % (figur.size() - 4))
			ereignisse.append({art = "einzug", bau = b, pidi = p})
	if dorf.ist_sammler(b): _stelle_ein(b)
	var spiel := str(SPIEL_VON.get(b.typ, ""))
	if spiel != "" and b.typ != "haus" and dorf.zahl_bauten(b.typ) == 1 and not hat_wunsch(spiel) and _buch.is_empty():
		_wuensche({wer = _wer_wuenscht(), art = "spiel", spiel = spiel})
		_pause = 4.0

func _stelle_ein(b: Dorf.Bau) -> void:
	b.an = bool(gelernt.sammler.fertig)
	b.guete = sterne("sammler")
	if not b.an and b.arbeiter: dorf._entlasse(b)


# ---------- Spielzeug 3: Tisch ----------
## Wer sitzt am Tisch, wie viele Äpfel stehen in der Schale? Das sagt die nächste Aufgabe. Zuerst sitzen die Bewohner des Hauses
func tisch_spiel(b: Dorf.Bau) -> Tisch:
	var a := aufgabe("tisch")
	var leute := bewohner(b)
	for k: String in figur.values():
		if leute.size() < int(a.gaeste) and not leute.has(k): leute.append(k)
	if alle_gaeste:
		for k: String in ["tueftel", "naschi", "mimi", "momo"]:
			if leute.size() < int(a.gaeste) and not leute.has(k): leute.append(k)
	leute = leute.slice(0, int(a.gaeste))
	if leute.is_empty(): return null
	# Sitzen weniger am Tisch, als die Aufgabe will: ein einfacher Tisch für die, die da sind (zwei, drei oder vier für jeden).
	# Die Aufgabe selbst wartet, bis genug Pidis eingezogen sind
	var t := Tisch.new()
	tisch_ersatz = leute.size() < int(a.gaeste)
	if tisch_ersatz: t.setze(leute, leute.size() * (2 + int(gemacht.get("tisch", 0)) % 3))
	else: t.setze(leute, int(a.aepfel), a.get("will", []))
	return t

## Es wird gegessen. Sind alle zufrieden, ist die Aufgabe geschafft
func gegessen(t: Tisch, b: Dorf.Bau) -> bool:
	var gut := t.alle_zufrieden()
	statistik.mahl = int(statistik.mahl) + 1
	tisch_daneben = not gut
	if gut:
		statistik.perfekt = int(statistik.perfekt) + 1
		var auf: Array[int] = []
		for n in t.teller: auf.append(n)
		if t.schale > 0: auf.append(t.schale)
		seite("tisch", auf, t.anfang)
		geschafft("tisch", true)
		if tisch_ersatz: stufen["tisch"] = int(stufen["tisch"]) - 1
	zeige("haus", gut)
	ereignisse.append({art = "mahl", bau = b, gut = gut})
	return gut


# ---------- Beibringen ----------
## Dem Gebäude einmal gezeigt, wie es geht. Nach drei Runden kann es das selbst, so gut wie gezeigt
func zeige(typ: String, sauber: bool) -> void:
	if typ == "sammler" and dorf.zahl_bauten("sammler") == 0: return
	var g: Dictionary = gelernt[typ]
	var vorher := sterne(typ)
	g.zahl = int(g.zahl) + 1
	if sauber: g.sauber = int(g.sauber) + 1
	if not bool(g.fertig) and int(g.zahl) >= LERN_RUNDEN:
		g.fertig = true
		ereignisse.append({art = "gelernt", typ = typ, sterne = sterne(typ)})
	elif bool(g.fertig) and sterne(typ) > vorher: ereignisse.append({art = "besser", typ = typ, sterne = sterne(typ)})
	if typ == "sammler":
		for b in dorf.bauten:
			if dorf.ist_sammler(b): _stelle_ein(b)

## Ein bis drei Sterne: so sauber wurde es gezeigt. Wer es später besser zeigt, bekommt mehr
func sterne(typ: String) -> int:
	var g: Dictionary = gelernt[typ]
	if not bool(g.fertig): return 0
	return 3 if int(g.sauber) >= 3 else (2 if int(g.sauber) >= 2 else 1)


# ---------- Notizbuch ----------
## Eine Seite hält fest, was das Kind gerade getan hat. Gibt true zurück, wenn sie neu ist
func seite(art: String, teile: Array, summe: int) -> bool:
	var l: Array[int] = []
	for t: int in teile: l.append(t)
	if art in ["korb", "wippe", "tisch", "bruecke", "huepfen"]:
		l.sort()
		l.reverse()
	for s in seiten:
		if str(s.art) == art and s.teile == l: return false
	var s := {art = art, teile = l, summe = summe}
	seiten.append(s)
	ereignisse.append({art = "seite", seite = s})
	return true

## Die Seite in Pidi-Schrift: „5 + 3 + 2 = 10“, „7 = 5 + 2“, „10 − 2 = 8“, „2 < 4 < 7“, „2, 4, 6, 8“. Muster, Weg und Spiegel sind Bilder ohne Schrift
static func schrift(s: Dictionary) -> String:
	var t: Array[String] = []
	for n: int in s.teile: t.append(str(n))
	match str(s.art):
		"wippe": return "%d = %s" % [int(s.summe), " + ".join(t)]
		"huepfen", "rechnung":
			var text := ""
			for n: int in s.teile: text += (str(n) if text == "" else (" + %d" % n if n > 0 else " − %d" % -n))
			return "%s = %d" % [text, int(s.summe)]
		"reihe": return (" > " if int(s.summe) < 0 else " < ").join(t)
		"folge": return ", ".join(t)
		"blick": return "%s %s %s" % [t[0], "=" if s.teile[0] == s.teile[1] else (">" if s.teile[0] > s.teile[1] else "<"), t[1]]
		"muster", "weg", "spiegel": return ""
	return "%s = %d" % [" + ".join(t), int(s.summe)]


# ---------- Speichern ----------
func sichern() -> Dictionary:
	# Das Dorf speichert seine Pidis nicht einzeln, sondern je Haus die Zahl der Bewohner. Darum merkt sich die Probe je Haus, wer dort wohnt
	var f: Array = []
	for i in dorf.bauten.size():
		if dorf.ist_haus(dorf.bauten[i]): f.append([i, bewohner(dorf.bauten[i])])
	return {v = 2, herzen = herzen, seiten = seiten, wuensche = wuensche, erfuellt = erfuellt, buch = _buch, naechster = _naechster, gelernt = gelernt, figur = f, gekauft = gekauft,
		haendler_weg = haendler_weg, pakete = pakete, igel = igel, fest = fest, korb_unsauber = korb_unsauber, tisch_daneben = tisch_daneben, statistik = statistik,
		stufen = stufen, gemacht = gemacht, geschenkt = geschenkt, reihum = _reihum, zuletzt = _zuletzt, gehoert = gehoert}

static func laden(d: Dictionary, dorf_: Dorf) -> Probe:
	var p := Probe.new(dorf_)
	p.herzen = int(d.get("herzen", 0))
	p.seiten.clear()
	for s: Dictionary in d.get("seiten", []):
		var l: Array[int] = []
		for t: Variant in s.teile: l.append(int(t))
		p.seiten.append({art = str(s.art), teile = l, summe = int(s.summe)})
	p.wuensche.clear()
	for w: Dictionary in d.get("wuensche", []):
		for k: String in ["nr", "n", "stand", "herzen", "bau", "start"]: w[k] = int(w.get(k, 0))
		p.wuensche.append(w)
	p.erfuellt = int(d.get("erfuellt", 0))
	p._buch.clear()
	for i: Variant in d.get("buch", []): p._buch.append(int(i))
	p._naechster = int(d.get("naechster", 1))
	for typ: String in p.gelernt:
		var g: Dictionary = (d.get("gelernt", {}) as Dictionary).get(typ, {})
		p.gelernt[typ] = {zahl = int(g.get("zahl", 0)), sauber = int(g.get("sauber", 0)), fertig = bool(g.get("fertig", false))}
	p.figur.clear()
	for e: Array in d.get("figur", []):
		var nr := int(e[0])
		if nr >= dorf_.bauten.size(): continue
		var wer: Array = e[1]
		var k := 0
		for pi in dorf_.pidis:
			if pi.heim == dorf_.bauten[nr] and k < wer.size():
				p.figur[pi.id] = str(wer[k])
				k += 1
	p.gekauft = {}
	for t: String in d.get("gekauft", {}): p.gekauft[t] = int(d.gekauft[t])
	p.haendler_weg = float(d.get("haendler_weg", 0))
	p.pakete.assign(d.get("pakete", []))
	p.igel = int(d.get("igel", 0))
	p.fest = bool(d.get("fest", false))
	p.korb_unsauber = int(d.get("korb_unsauber", 0))
	for k: String in d.get("stufen", {}): p.stufen[k] = int(d.stufen[k])
	for k: String in d.get("gemacht", {}): p.gemacht[k] = int(d.gemacht[k])
	p.geschenkt = int(d.get("geschenkt", 0))
	p._reihum.assign(d.get("reihum", []))
	for k: String in d.get("zuletzt", {}): p._zuletzt[k] = int(d.zuletzt[k])
	for k: String in d.get("gehoert", {}): p.gehoert[k] = int(d.gehoert[k])
	p.tisch_daneben = bool(d.get("tisch_daneben", false))
	for k: String in p.statistik: p.statistik[k] = (d.get("statistik", {}) as Dictionary).get(k, p.statistik[k])
	for b in dorf_.bauten:
		if dorf_.ist_sammler(b): p._stelle_ein(b)
	return p
