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
## Was die Ware des Händlers wiegt, in Äpfeln: beim ersten, zweiten, dritten Kauf dieser Sorte
const GEWICHT := {haus = [7, 12, 14, 16], sammler = [9, 11], beet = [4, 5, 6], laterne = [6, 8], bank = [8, 9]}
const SCHMUCK: Array[String] = ["beet", "laterne", "bank"]
const FEST_HERZEN := 14         # so viele Herzen, dann feiern die Pidis ein Fest (Ende des ersten Bogens)
const LERN_RUNDEN := 3          # so oft zeigen, dann kann es das Gebäude selbst
const OFFEN_HOECHSTENS := 3
## Die ersten Wünsche in fester Folge. Die ersten drei kommen einzeln und führen je ein Spielzeug ein, danach sind bis zu drei offen
const DREHBUCH: Array[Dictionary] = [
	{wer = "naschi", art = "korb", n = 1, herzen = 1},
	{wer = "tueftel", art = "tausch", typ = "haus", herzen = 2},
	{wer = "mimi", art = "essen", wo = "haus", herzen = 2},
	{wer = "tueftel", art = "tausch", typ = "sammler", herzen = 1},
	{wer = "naschi", art = "wolke", herzen = 2},
	{wer = "momo", art = "zwei", typ = "beet", herzen = 3},
	{wer = "tueftel", art = "lernen", typ = "sammler", herzen = 3},
	{wer = "naschi", art = "essen", wo = "kapsel", herzen = 2},
	{wer = "tueftel", art = "seiten", n = 4, herzen = 2},
]

var dorf: Dorf
var herzen := 0
var seiten: Array[Dictionary] = []     # Notizbuch: {art, teile, summe}
var wuensche: Array[Dictionary] = []   # offen: {nr, wer, art, typ, n, stand, herzen, bau, start}
var erfuellt := 0
var _buch: Array[int] = []             # Stellen im Drehbuch, die noch kommen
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
var statistik := {zeit = 0.0, nach_fest = 0.0, koerbe = 0, sauber = 0, tausch = 0, mahl = 0, perfekt = 0}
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
	var stufe := 0                # 0 leicht, 1 alle Größen, 2 der Korb ist manchmal schon angefangen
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

	func neuer_korb() -> void:
		teile.clear()
		daneben = 0
		vor = zufall.randi_range(2, 7) if stufe >= 2 and zufall.randf() < .6 else 0
		mulden = vor
		if vor > 0: teile.append(vor)
		_sichere()

	func frei() -> int: return 10 - mulden
	func voll() -> bool: return mulden >= 10
	func sauber() -> bool: return daneben == 0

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
		for i in PLAETZE:
			if aeste[i] > 0: continue
			uhr[i] -= dt
			if uhr[i] <= 0: aeste[i] = _neue_groesse(i)

	## Ein neuer Ast wächst so, dass der Korb mit dem, was hängt, genau voll werden kann
	func _neue_groesse(platz: int) -> int:
		var rest := frei()
		var wahl: Array[int] = [1, 2, 3, 4, 5]
		for i in range(4, 0, -1):
			var k := zufall.randi_range(0, i)
			var t := wahl[i]
			wahl[i] = wahl[k]
			wahl[k] = t
		if rest <= 0 or geht(rest, aeste): return wahl[0]
		for s in wahl:
			var probe_ := aeste.duplicate()
			probe_[platz] = s
			if geht(rest, probe_): return s
		return mini(rest, 5)

	## Hängt nichts Passendes und wächst auch nichts nach, tauscht der Baum einen Ast aus
	func _sichere() -> void:
		var rest := frei()
		if rest <= 0 or geht(rest, aeste): return
		for i in PLAETZE:
			if aeste[i] == 0: return      # hier wächst gleich das Passende
		var platz := zufall.randi_range(0, PLAETZE - 1)
		aeste[platz] = 0
		aeste[platz] = _neue_groesse(platz)

	## Lässt sich ziel genau aus einigen der Zahlen zusammensetzen?
	static func geht(ziel: int, liste: Array) -> bool:
		var da := {0: true}
		for z: int in liste:
			if z <= 0: continue
			for s: int in da.keys():
				if s + z <= ziel: da[s + z] = true
		return da.has(ziel)

	## Ein Ast, der jetzt gut passt (für den Wink von Tüftel): am liebsten einer, der genau füllt, sonst der größte, der noch hineingeht
	func tipp() -> int:
		var rest := frei()
		var bester := -1
		for i in PLAETZE:
			if aeste[i] <= 0 or aeste[i] > rest: continue
			var uebrig := aeste.duplicate()
			uebrig[i] = 0
			if aeste[i] == rest or geht(rest - aeste[i], uebrig):
				if bester < 0 or aeste[i] > aeste[bester]: bester = i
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

	func soll() -> int: return links + mit_l - mit_r
	func liegt() -> int:
		var n := 0
		for w in rechts: n += w
		return n
	func rest() -> int: return vorrat - liegt()
	func kann(wert: int) -> bool: return rest() >= wert
	func reicht() -> bool: return vorrat >= soll()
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
	func flink() -> bool: return gleich() and rechts.size() <= wenigste(soll())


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
		# Wer nichts Bestimmtes will, schaut auf die anderen: Keiner von ihnen soll mehr haben
		for k in teller.size():
			if will[k] == 0 and teller[k] > teller[i]: return false
		return true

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
	for t: String in ["haus", "sammler", "beet", "laterne", "bank", "markt", "wolke"]: dorf.frei[t] = true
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
	if _buch.is_empty() or erfuellt >= 3: _wuensche(_zufallswunsch())

## Kann dieser Wunsch jetzt schon kommen?
func _geht(e: Dictionary) -> bool:
	if not pidi_von(str(e.wer)): return false
	for w in wuensche:
		if str(w.art) == str(e.art): return false
	match str(e.art):
		"lernen": return dorf.zahl_bauten(str(e.typ)) > 0 and not bool(gelernt[e.typ].fertig)
		"wolke": return dorf.wolken_weg() < Dorf.ZONEN
		"essen": return _ort(str(e.wo)) != null
	return true

func _ort(wo: String) -> Dorf.Bau:
	if wo == "kapsel": return dorf.kapsel
	for b in haeuser():
		if b != dorf.kapsel: return b
	return null

func _wuensche(e: Dictionary) -> void:
	if e.is_empty(): return
	var w := {nr = _naechster, wer = str(e.wer), art = str(e.art), typ = str(e.get("typ", "")), n = int(e.get("n", 1)), stand = 0, herzen = int(e.get("herzen", 1)), bau = 0, start = 0}
	_naechster += 1
	match str(w.art):
		"essen":
			var b: Dorf.Bau = e.bau if e.has("bau") else _ort(str(e.get("wo", "haus")))
			if not b: return
			w.bau = b.id
		"wolke": w.start = dorf.wolken_weg()
		"tausch": w.start = dorf.zahl_bauten(str(w.typ))
		"zwei":
			w.start = dorf.zahl_bauten(str(w.typ))
			w.n = 2
	wuensche.append(w)
	ereignisse.append({art = "wunsch", wunsch = w})

## Nach dem Drehbuch: immer etwas zu tun, nie zweimal dasselbe zugleich
func _zufallswunsch() -> Dictionary:
	var wahl: Array[Dictionary] = []
	var arten := {}
	for w in wuensche: arten[str(w.art)] = true
	var alle: Array = figur.values()
	var wer := str(alle[zufall.randi_range(0, alle.size() - 1)]) if not alle.is_empty() else "tueftel"
	if not arten.has("essen"):
		for b in haeuser():
			var l := bewohner(b)
			if not l.is_empty(): wahl.append({wer = l[zufall.randi_range(0, l.size() - 1)], art = "essen", bau = b, herzen = 2})
	if not arten.has("korb"): wahl.append({wer = wer, art = "korb", n = 2, herzen = 2})
	if not arten.has("tausch") and not arten.has("zwei"):
		wahl.append({wer = wer, art = "tausch", typ = SCHMUCK[zufall.randi_range(0, SCHMUCK.size() - 1)], herzen = 2})
		if dorf.pidis.size() + 2 <= Daten.PIDIS: wahl.append({wer = "tueftel", art = "tausch", typ = "haus", herzen = 3})
	if not arten.has("wolke") and dorf.wolken_weg() < Dorf.ZONEN: wahl.append({wer = wer, art = "wolke", herzen = 2})
	if not arten.has("seiten"): wahl.append({wer = "tueftel", art = "seiten", n = seiten.size() + 2, herzen = 2})
	if not arten.has("lernen") and not bool(gelernt.haus.fertig) and int(statistik.mahl) >= 1: wahl.append({wer = "tueftel", art = "lernen", typ = "haus", herzen = 3})
	if wahl.is_empty(): return {}
	return wahl[zufall.randi_range(0, wahl.size() - 1)]

func _ist_erfuellt(w: Dictionary) -> bool:
	match str(w.art):
		"korb", "essen": return int(w.stand) >= int(w.n)
		"tausch": return dorf.zahl_bauten(str(w.typ)) > int(w.start)
		"zwei": return dorf.zahl_bauten(str(w.typ)) >= int(w.start) + 2
		"wolke": return dorf.wolken_weg() > int(w.start)
		"lernen": return bool(gelernt[w.typ].fertig)
		"seiten": return seiten.size() >= int(w.n)
	return false

## Fortschritt eines Wunsches von 0 bis 1 (für den Balken)
func fortschritt(w: Dictionary) -> float:
	match str(w.art):
		"korb", "essen": return clampf(float(w.stand) / maxf(1, float(w.n)), 0, 1)
		"zwei": return clampf((dorf.zahl_bauten(str(w.typ)) - int(w.start)) / 2.0, 0, 1)
		"lernen": return clampf(float(gelernt[w.typ].zahl) / LERN_RUNDEN, 0, 1)
		"seiten": return clampf(float(seiten.size()) / maxf(1, float(w.n)), 0, 1)
	return 0.0

func _erfuelle(w: Dictionary) -> void:
	wuensche.erase(w)
	erfuellt += 1
	if erfuellt == 1: ereignisse.append({art = "erster_haendler"})
	_pause = 2.5
	ereignisse.append({art = "erfuellt", wunsch = w})
	herz(int(w.herzen), pidi_von(str(w.wer)))

## Ein Satz zum Wunsch, kurz und ohne Zahlenaufgabe
func satz(w: Dictionary) -> String:
	var wer := name_von(str(w.wer))
	match str(w.art):
		"korb": return "%s möchte Äpfel. Fülle einen Korb!" % wer if int(w.n) <= 1 else "%s möchte Äpfel. Fülle %d Körbe!" % [wer, int(w.n)]
		"tausch": return "%s wünscht sich: %s. Tausche beim Händler!" % [wer, _mit_artikel(str(w.typ))]
		"zwei": return "%s möchte zwei gleiche: %s" % [wer, Daten.BAUTEN[w.typ].name]
		"essen": return "%s hat Hunger. Deck den Tisch!" % wer
		"wolke": return "%s ist neugierig: Was ist unter der Wolke?" % wer
		"lernen": return "Zeig der Hütte, wie man Körbe füllt!" if str(w.typ) == "sammler" else "Zeig dem Haus, wie man den Tisch deckt!"
		"seiten": return "%s sammelt Seiten für sein Buch." % wer
	return ""

static func _mit_artikel(typ: String) -> String:
	return {haus = "ein Haus", sammler = "eine Sammelhütte", beet = "ein Blumenbeet", laterne = "eine Laterne", bank = "eine Bank"}.get(typ, typ)

## Bild für die Wunschblase
func zeichen(w: Dictionary) -> String:
	match str(w.art):
		"korb": return "s_korb_voll"
		"tausch", "zwei": return Daten.bild(str(w.typ))
		"essen": return "s_teller"
		"wolke": return "wolke"
		"lernen": return Daten.bild(str(w.typ))
		"seiten": return "s_buch"
	return "stern"


# ---------- Spielzeug 1: Korb ----------
func korb_stufe() -> int:
	var s := 0 if int(statistik.sauber) < 2 else (1 if int(statistik.sauber) < 5 else 2)
	return maxi(0, s - 1) if korb_unsauber >= 2 else s

func korb_spiel(saat := 0) -> Korb:
	# Beim allerersten Korb hängen zwei Fünfer vorn, danach nur noch auf der leichten Stufe gemischt
	var k := Korb.new(korb_stufe(), saat)
	if int(statistik.koerbe) > 0 and k.stufe == 0:
		for i in Korb.PLAETZE: k.aeste[i] = [5, 3, 2, 5, 4, 1, 5, 2, 3][(i + int(statistik.koerbe) * 2) % 9]
		k._sichere()
	return k

## Ein Korb ist voll: zehn Äpfel ins Lager. Sauber gefüllt gibt eine Seite im Buch
func korb_voll(k: Korb) -> void:
	dorf.gib_ins_lager("apfel", 10)
	statistik.koerbe = int(statistik.koerbe) + 1
	igel += k.daneben
	if k.sauber():
		statistik.sauber = int(statistik.sauber) + 1
		korb_unsauber = 0
		seite("korb", k.teile, 10)
	else: korb_unsauber += 1
	for w in wuensche:
		if str(w.art) == "korb": w.stand = int(w.stand) + 1
	zeige("sammler", k.sauber())
	ereignisse.append({art = "korb", sauber = k.sauber()})


# ---------- Spielzeug 2: Wippe ----------
func haendler_da() -> bool: return haendler_weg <= 0 and erfuellt >= 1

## Was der Händler als Nächstes bringt: das, was sich gerade jemand wünscht, sonst Schmuck
func angebot() -> String:
	for w in wuensche:
		if str(w.art) == "tausch" or str(w.art) == "zwei": return str(w.typ)
	return SCHMUCK[int(statistik.tausch) % SCHMUCK.size()]

func gewicht(typ: String) -> int:
	var l: Array = GEWICHT[typ]
	return int(l[mini(int(gekauft.get(typ, 0)), l.size() - 1)])

func wippe_spiel() -> Wippe:
	var w := Wippe.new()
	w.typ = angebot()
	w.links = gewicht(w.typ)
	w.vorrat = dorf.verfuegbar("apfel")
	# Ab dem dritten Tausch fährt manchmal jemand mit: Naschi beim Händler, oder die Zwillinge, einer auf jeder Seite
	var n := int(statistik.tausch)
	if n >= 2 and pidi_von("naschi") and n % 3 == 2: w.mit_l = 1
	elif n >= 3 and pidi_von("mimi") and pidi_von("momo") and n % 3 == 0:
		w.mit_l = 1
		w.mit_r = 1
	return w

## Die Wippe steht gerade: Die Äpfel gehen an den Händler, die Ware kommt als Paket
func getauscht(w: Wippe) -> bool:
	if not w.gleich() or not dorf.nimm_aus_lager("apfel", w.liegt()): return false
	gekauft[w.typ] = int(gekauft.get(w.typ, 0)) + 1
	statistik.tausch = int(statistik.tausch) + 1
	pakete.append(w.typ)
	haendler_weg = 9.0
	if w.rechts.size() >= 2: seite("wippe", w.rechts, w.liegt())
	if w.flink() and w.rechts.size() >= 2: herz(1, markt())
	ereignisse.append({art = "tausch", typ = w.typ})
	return true

## Ein Paket ist aufgestellt. In ein Haus ziehen gleich zwei ein, eine Hütte wartet, bis man es ihr zeigt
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

func _stelle_ein(b: Dorf.Bau) -> void:
	b.an = bool(gelernt.sammler.fertig)
	b.guete = sterne("sammler")
	if not b.an and b.arbeiter: dorf._entlasse(b)


# ---------- Spielzeug 3: Tisch ----------
func tisch_stufe() -> int:
	var s := mini(3, int(statistik.mahl) / 2)
	return maxi(0, s - 1) if tisch_daneben else s

## Wer sitzt am Tisch, wie viele Äpfel stehen in der Schale? null, wenn die Äpfel nicht einmal für einen je Pidi reichen
func tisch_spiel(b: Dorf.Bau) -> Tisch:
	var leute := bewohner(b)
	var stufe := tisch_stufe()
	if stufe >= 1 and not leute.has("naschi") and pidi_von("naschi") and leute.size() < 4: leute.append("naschi")
	if leute.is_empty(): return null
	var n := leute.size()
	var wollen: Array[int] = []
	var aepfel := n * 2
	if stufe == 1: aepfel = n * 2
	elif stufe == 2: aepfel = n * zufall.randi_range(2, 3) + 1
	elif stufe >= 3:
		aepfel = 0
		for i in n:
			wollen.append(zufall.randi_range(1, 4))
			aepfel += wollen[i]
		# Die Zwillinge wollen auch hier dasselbe
		var a := leute.find("mimi")
		var c := leute.find("momo")
		if a >= 0 and c >= 0:
			aepfel += wollen[a] - wollen[c]
			wollen[c] = wollen[a]
		aepfel += zufall.randi_range(0, 2)
	# Reichen die Äpfel im Lager nicht, gibt es den einfachen Tisch (zwei für jeden). Reicht es auch dafür nicht: erst Körbe füllen
	if dorf.verfuegbar("apfel") < aepfel:
		wollen.clear()
		aepfel = n * 2
	if not dorf.nimm_aus_lager("apfel", aepfel): return null
	var t := Tisch.new()
	t.setze(leute, aepfel, wollen)
	return t

## Es wird gegessen. Was in der Schale bleibt, geht zurück ins Lager
func gegessen(t: Tisch, b: Dorf.Bau) -> void:
	if t.schale > 0: dorf.gib_ins_lager("apfel", t.schale)
	var gut := t.alle_zufrieden()
	statistik.mahl = int(statistik.mahl) + 1
	tisch_daneben = not gut
	if gut:
		statistik.perfekt = int(statistik.perfekt) + 1
		var auf: Array[int] = []
		for n in t.teller: auf.append(n)
		if t.schale > 0: auf.append(t.schale)
		seite("tisch", auf, t.anfang)
		herz(1, b)
	for w in wuensche:
		if str(w.art) == "essen" and int(w.bau) == b.id: w.stand = int(w.stand) + 1
	zeige("haus", gut)
	ereignisse.append({art = "mahl", bau = b, gut = gut})

## Abgebrochen: Alles kommt zurück ins Lager
func tisch_zurueck(t: Tisch) -> void:
	var n := t.schale
	for k in t.teller: n += k
	if n > 0: dorf.gib_ins_lager("apfel", n)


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
	l.sort()
	l.reverse()
	for s in seiten:
		if str(s.art) == art and s.teile == l: return false
	var s := {art = art, teile = l, summe = summe}
	seiten.append(s)
	ereignisse.append({art = "seite", seite = s})
	return true

## Die Seite in Pidi-Schrift: „5 + 3 + 2 = 10“
static func schrift(s: Dictionary) -> String:
	var t: Array[String] = []
	for n: int in s.teile: t.append(str(n))
	if str(s.art) == "wippe": return "%d = %s" % [int(s.summe), " + ".join(t)]
	return "%s = %d" % [" + ".join(t), int(s.summe)]


# ---------- Speichern ----------
func sichern() -> Dictionary:
	# Das Dorf speichert seine Pidis nicht einzeln, sondern je Haus die Zahl der Bewohner. Darum merkt sich die Probe je Haus, wer dort wohnt
	var f: Array = []
	for i in dorf.bauten.size():
		if dorf.ist_haus(dorf.bauten[i]): f.append([i, bewohner(dorf.bauten[i])])
	return {v = 2, herzen = herzen, seiten = seiten, wuensche = wuensche, erfuellt = erfuellt, buch = _buch, naechster = _naechster, gelernt = gelernt, figur = f, gekauft = gekauft,
		haendler_weg = haendler_weg, pakete = pakete, igel = igel, fest = fest, korb_unsauber = korb_unsauber, tisch_daneben = tisch_daneben, statistik = statistik}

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
	p.tisch_daneben = bool(d.get("tisch_daneben", false))
	for k: String in p.statistik: p.statistik[k] = (d.get("statistik", {}) as Dictionary).get(k, p.statistik[k])
	for b in dorf_.bauten:
		if dorf_.ist_sammler(b): p._stelle_ein(b)
	return p
