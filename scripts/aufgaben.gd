class_name Aufgaben
extends RefCounted
## Die Leitern der Probe: je Spielzeug eine lange Folge verschiedener Aufgaben, von leicht nach knifflig.
## Jede Zeile ist eine Aufgabe: {spiel, art, satz, …} und alles, was das Spielzeug dafür wissen muss (regeln.gd, probe.gd).
## Die Wünsche der Pidis nehmen immer die nächste Zeile ihres Spielzeugs. So kommt keine Aufgabe zweimal hintereinander.
## tests/probe.gd prüft jede Zeile: Sie muss sich lösen lassen.

const SPIELE: Array[String] = ["korb", "wippe", "tisch", "muster", "huepfen", "reihe", "bruecke", "blick", "weg", "spiegel", "rutsche", "paare", "tuerme", "sortieren", "angeln", "uhr", "kasten"]
const NAME := {korb = "Apfelkorb", wippe = "Wippe", tisch = "Tisch decken", muster = "Blumenbeet", huepfen = "Hüpfsteine", reihe = "Aufstellen", bruecke = "Brücke", blick = "Vorratslager", weg = "Schatzweg", spiegel = "Spiegelbrunnen",
	rutsche = "Apfelrutsche", paare = "Beerenversteck", tuerme = "Bauklötze", sortieren = "Kekse sortieren", angeln = "Angelteich", uhr = "Turmuhr", kasten = "Blumenrätsel"}
static var _leitern := {}

static func leiter(spiel: String) -> Array:
	if not _leitern.has(spiel):
		var l: Array = []
		match spiel:
			"korb": l = _korb()
			"wippe": l = _wippe()
			"tisch": l = _tisch()
			"muster": l = _muster()
			"huepfen": l = _huepfen()
			"reihe": l = _reihe()
			"bruecke": l = _bruecke()
			"blick": l = _blick()
			"weg": l = _weg()
			"spiegel": l = _spiegel()
			"rutsche": l = _rutsche()
			"paare": l = _paare()
			"tuerme": l = _tuerme()
			"sortieren": l = _sortieren()
			"angeln": l = _angeln()
			"uhr": l = _uhr()
			"kasten": l = _kasten()
		for a: Dictionary in l: a.spiel = spiel
		_leitern[spiel] = l
	return _leitern[spiel]

## Aufgabe Nummer nr eines Spielzeugs. Ist die Leiter geschafft, kommt ihre obere Hälfte wieder, immer im Wechsel
static func hole(spiel: String, nr: int) -> Dictionary:
	var l := leiter(spiel)
	if nr < l.size(): return l[nr]
	var halb := l.size() / 2
	return l[halb + (nr - l.size()) % (l.size() - halb)]

static func zahl() -> int:
	var n := 0
	for s in SPIELE: n += leiter(s).size()
	return n

## Wie viele verschiedene Arten von Aufgaben gibt es? (für die Übersicht)
static func arten() -> int:
	var da := {}
	for s in SPIELE:
		for a: Dictionary in leiter(s): da["%s/%s" % [s, a.art]] = true
	return da.size()


# ---------- Apfelkorb ----------
static func _korb() -> Array:
	var l: Array = [
		{art = "voll", satz = "Schüttle die Äste. Füll den Korb!"},
		{art = "sauber", satz = "Füll den Korb genau. Nichts für den Igel!"},
		{art = "angefangen", vor = 5, satz = "Fünf liegen schon drin. Mach den Korb genau voll."},
		{art = "zwei_aeste", teile = 2, satz = "Nur zwei Äste. Welche machen den Korb voll?"},
		{art = "klein", bis = 3, satz = "Heute hängen nur kleine Äste. Füll den Korb genau."},
		{art = "drei_aeste", teile = 3, satz = "Genau drei Äste sollen es sein."},
	]
	var vor: Array[int] = [7, 2, 8, 4, 6, 3, 9, 1]
	var zwei: Array[int] = [4, 6, 1, 3, 5, 2, 7, 8]
	var drei: Array[int] = [1, 3, 2, 4]
	for i in 8:
		l.append({art = "angefangen", vor = vor[i], satz = "Im Korb liegt schon etwas. Mach ihn genau voll."})
		l.append({art = "zwei_aeste", teile = 2, vor = zwei[i], satz = "Nur zwei Äste. Mach den Korb genau voll."})
		if i < 4: l.append({art = "drei_aeste", teile = 3, vor = drei[i], satz = "Genau drei Äste sollen es sein."})
		if i == 1: l.append({art = "vier_aeste", teile = 4, satz = "Genau vier Äste sollen es sein."})
		if i == 3: l.append({art = "winzig", bis = 2, satz = "Nur winzige Äste. Füll den Korb genau."})
		if i == 5: l.append({art = "vier_aeste", teile = 4, vor = 1, satz = "Genau vier Äste sollen es sein."})
		if i == 6: l.append({art = "fuenf_aeste", teile = 5, bis = 3, satz = "Fünf kleine Äste machen den Korb voll."})
		if i == 7: l.append({art = "vier_aeste", teile = 4, bis = 3, satz = "Vier kleine Äste sollen es sein."})
	return l


# ---------- Wippe: Der Händler wiegt seine Sachen ----------
static func _wippe() -> Array:
	var dinge: Array = [["d_kuchen", "der Kuchen"], ["s_igel", "der Igel"], ["d_saft", "der Saft"], ["s_paket", "das Paket"], ["d_stein", "der Stein"], ["s_buch", "das Buch"],
		["n_geschenk", "das Geschenk"], ["d_stamm", "der Stamm"], ["s_glocke", "die Glocke"], ["d_brett", "das Brett"], ["s_korb_voll", "der volle Korb"], ["d_wasser", "das Wasser"]]
	# [Gewicht, Art]
	var folge: Array = [[4, ""], [7, ""], [6, "ohne1"], [9, "flink"], [12, ""], [8, "zweier"], [11, "flink"], [15, "ohne2"], [14, "ohne1"], [13, "flink"], [16, "links"], [10, "zweier"],
		[18, "flink"], [9, "rechts"], [17, ""], [15, "fuenfer"], [19, "flink"], [20, "ohne1"], [12, "ohne15"], [16, "zweier"], [14, "beide"], [20, "fuenfer"], [13, "rechts"], [17, "flink"],
		[19, "links"], [11, "ohne15"], [18, "ohne1"], [16, "flink"]]
	var l: Array = []
	for i in folge.size():
		var d: Array = dinge[i % dinge.size()]
		var a := {art = "wiegen" if str(folge[i][1]) == "" else "wiegen_" + str(folge[i][1]), gewicht = int(folge[i][0]), bild = d[0], satz = "Wie schwer ist %s?" % d[1]}
		match str(folge[i][1]):
			"ohne1":
				a.erlaubt = [2, 5, 10]
				a.satz += " Heute ohne einzelne Äpfel."
			"ohne2":
				a.erlaubt = [1, 5, 10]
				a.satz += " Heute ohne Zweige."
			"ohne15":
				a.erlaubt = [2, 5]
				a.satz += " Nur Zweige und Äste."
			"zweier":
				a.erlaubt = [2]
				a.satz += " Heute gibt es nur Zweige."
			"fuenfer":
				a.erlaubt = [5]
				a.satz += " Heute gibt es nur Äste."
			"flink":
				a.flink = true
				a.satz += " Mit möglichst wenigen Stücken!"
			"links":
				a.mit_l = 1
				a.satz += " Naschi sitzt mit drauf!"
			"rechts":
				a.mit_r = 1
				a.satz += " Naschi hilft auf deiner Seite."
			"beide":
				a.mit_l = 1
				a.mit_r = 1
				a.satz += " Die Zwillinge fahren mit."
		l.append(a)
	return l


# ---------- Tisch decken ----------
static func _tisch() -> Array:
	var gleich := "Alle wollen gleich viel."
	var rest := "Alle wollen gleich viel. Was übrig ist, bleibt in der Schale."
	var eigen := "Jeder wünscht sich etwas anderes."
	# [Gäste, Äpfel, eigene Wünsche]
	var folge: Array = [[2, 4], [2, 6], [3, 6], [2, 5], [2, 8], [3, 9], [3, 6, [3, 1, 2]], [4, 8], [2, 10], [3, 10], [4, 12], [2, 7, [4, 2]], [2, 12], [3, 12], [4, 10], [2, 14],
		[3, 10, [5, 3, 2]], [4, 16], [2, 16], [3, 15], [2, 9], [2, 18], [4, 12, [2, 2, 4, 3]], [3, 18], [2, 20], [4, 20], [3, 20], [4, 18], [3, 14, [6, 4, 3]], [2, 15]]
	var l: Array = []
	for e: Array in folge:
		var a := {gaeste = int(e[0]), aepfel = int(e[1])}
		if e.size() > 2:
			a.art = "wuensche"
			a.will = e[2]
			a.satz = eigen
		elif int(e[1]) % int(e[0]) != 0:
			a.art = "rest_%d" % int(e[0])
			a.satz = rest
		else:
			a.art = "gleich_%d" % int(e[0])
			a.satz = gleich if int(e[0]) > 2 else "Beide wollen gleich viel."
		l.append(a)
	return l


# ---------- Blumenbeet: Muster ----------
static func _muster() -> Array:
	var einheiten: Array = [[0, 1], [0, 1, 1], [0, 0, 1], [0, 1, 2], [0, 0, 1, 1], [0, 1, 2, 1], [0, 0, 1, 2], [0, 1, 1, 2], [0, 1, 0, 2], [0, 0, 0, 1], [0, 1, 2, 3], [0, 1, 2, 2], [0, 0, 1, 1, 2], [0, 1, 2, 1, 0]]
	var l: Array = []
	for i in einheiten.size():
		var e: Array = einheiten[i]
		var farben := _farbwahl(e, i)
		# am Ende weiterpflanzen: Zwei ganze Runden stehen schon da
		var fehlen := 2 + i % 3
		var n := e.size() * 2 + i % 2 + fehlen
		l.append({art = "weiter_%d" % e.size(), einheit = farben, laenge = n, offen = range(n - fehlen, n), satz = "Pflanz die Reihe weiter."})
		# Lücken mittendrin
		n = e.size() * 3
		var offen: Array = [e.size() + i % e.size(), e.size() * 2 + (i + 1) % e.size()]
		if i % 2 == 1 and not offen.has(n - 1): offen.append(n - 1)
		l.append({art = "luecken_%d" % e.size(), einheit = _farbwahl(e, i + 2), laenge = n, offen = offen, satz = "Da fehlen Blumen. Welche gehören hin?"})
		# wie fängt es an?
		if i % 2 == 0 and e.size() >= 3:
			l.append({art = "anfang_%d" % e.size(), einheit = _farbwahl(e, i + 1), laenge = e.size() * 3, offen = [0, 1] if i % 4 == 0 else [0, 2], satz = "Wie fängt die Reihe an?"})
		# eine Reihe, die wächst: A B, A A B, A A A B …
		if i == 4 or i == 8 or i == 12:
			var f: Array = []
			var zwischen := 1 + (i / 4) % 2
			var hinten := i == 12        # beim dritten Mal wächst die zweite Blume: A B, A B B, A B B B …
			for runde in range(1, 5):
				if hinten:
					f.append(0)
					for k in runde: f.append(1)
				else:
					for k in runde: f.append(0)
					for k in zwischen: f.append(1)
			f = f.slice(0, 14 if zwischen == 1 or hinten else 16)
			var m := f.size()
			l.append({art = "wachsend", einheit = [0, 1], folge = _farbwahl(f, i + (1 if hinten else 0)), laenge = m, offen = range(m - (5 if hinten else 4), m), satz = "Diese Reihe wächst. Wie geht sie weiter?"})
	return l

## Dieselbe Folge mit anderen Blumen: Die Farben werden reihum vertauscht
static func _farbwahl(e: Array, um: int) -> Array:
	var l: Array = []
	for f: int in e: l.append((f + um) % 4)
	return l


# ---------- Hüpfsteine ----------
static func _huepfen() -> Array:
	var hol := "Hüpf zum Apfel!"
	var l: Array = [
		{art = "hin", laenge = 6, ziele = [4], spruenge = [1, 2], satz = hol},
		{art = "hin", laenge = 8, ziele = [7], spruenge = [1, 2, 5], satz = hol},
		{art = "zweier", laenge = 8, ziele = [6], spruenge = [2], satz = "Heute nur Zweier-Sprünge."},
		{art = "loch", laenge = 9, ziele = [8], luecken = [5], spruenge = [1, 2, 5], satz = "Vorsicht, da fehlt ein Stein!"},
		{art = "mehrere", laenge = 10, ziele = [3, 7], spruenge = [1, 2, 5], satz = "Hol beide Äpfel."},
		{art = "knapp", laenge = 10, ziele = [9], spruenge = [1, 2, 5], hoechstens = 3, satz = "Schaffst du es mit drei Sprüngen?"},
		{art = "zurueck", laenge = 10, ziele = [8], spruenge = [10, -1], satz = "Ein großer Sprung. Und dann?"},
		{art = "hin", laenge = 12, ziele = [11], spruenge = [1, 2, 5], satz = hol},
		{art = "loch", laenge = 12, ziele = [11], luecken = [5, 10], spruenge = [1, 2, 5], satz = "Da fehlen zwei Steine!"},
		{art = "zurueck", laenge = 12, ziele = [9], spruenge = [10, -1], satz = "Erst weit, dann ein Stück zurück."},
		{art = "fuenfer", laenge = 15, ziele = [5, 10, 15], spruenge = [5], satz = "Immer fünf weiter. Hol alle Äpfel."},
		{art = "knapp", laenge = 14, ziele = [13], spruenge = [1, 2, 10], hoechstens = 3, satz = "Schaffst du es mit drei Sprüngen?"},
		{art = "zweier", laenge = 12, ziele = [4, 8, 12], spruenge = [2], satz = "Nur Zweier-Sprünge. Hol alle Äpfel."},
		{art = "zurueck2", laenge = 12, ziele = [8], spruenge = [10, -2], satz = "Zehn vor, zwei zurück."},
		{art = "mehrere", laenge = 14, ziele = [6, 13], luecken = [7], spruenge = [1, 2, 5], satz = "Zwei Äpfel und ein Loch."},
		{art = "knapp", laenge = 16, ziele = [15], spruenge = [5, 10, 1], hoechstens = 2, satz = "Nur zwei Sprünge!"},
		{art = "zurueck", laenge = 20, ziele = [19], spruenge = [10, -1], hoechstens = 3, satz = "Mit drei Sprüngen zum Apfel."},
		{art = "loch", laenge = 16, ziele = [15], luecken = [2, 5, 10, 12], spruenge = [1, 2, 5], satz = "Viele Löcher! Such dir einen Weg."},
		{art = "zurueck2", laenge = 20, ziele = [18], spruenge = [10, -2], hoechstens = 3, satz = "Mit drei Sprüngen zum Apfel."},
		{art = "dreier", laenge = 15, ziele = [9, 15], spruenge = [3], satz = "Heute nur Dreier-Sprünge."},
		{art = "knapp", laenge = 18, ziele = [17], spruenge = [1, 2, 5, 10], hoechstens = 3, satz = "Schaffst du es mit drei Sprüngen?"},
		{art = "hin_zurueck", laenge = 15, ziele = [14, 6], spruenge = [5, -1, -2], satz = "Ein Apfel liegt hinten, einer vorn."},
		{art = "zurueck", laenge = 20, ziele = [14], spruenge = [5, -1], hoechstens = 4, satz = "Mit vier Sprüngen zum Apfel."},
		{art = "mehrere", laenge = 20, ziele = [4, 11, 18], luecken = [9, 15], spruenge = [1, 2, 5], satz = "Drei Äpfel, zwei Löcher."},
		{art = "vierer", laenge = 20, ziele = [8, 20], spruenge = [4], satz = "Heute nur Vierer-Sprünge."},
		{art = "knapp", laenge = 20, ziele = [19], spruenge = [2, 5, 10], hoechstens = 4, satz = "Vier Sprünge, kein einzelner Schritt."},
		{art = "hin_zurueck", laenge = 20, ziele = [17, 9], spruenge = [10, -1, -2], satz = "Weit vor und in kleinen Sprüngen zurück."},
		{art = "zurueck2", laenge = 20, ziele = [16], spruenge = [10, -2], hoechstens = 4, satz = "Zehn vor, zwei zurück. Vier Sprünge."},
		{art = "loch", laenge = 20, ziele = [20], luecken = [4, 5, 10, 13, 15, 19], spruenge = [1, 2, 5], satz = "Ein Teich voller Löcher."},
		{art = "knapp", laenge = 20, ziele = [7, 16], spruenge = [1, 2, 5, 10], hoechstens = 5, satz = "Zwei Äpfel in fünf Sprüngen."},
	]
	return l


# ---------- Aufstellen und Durchzählen ----------
static func _reihe() -> Array:
	var klein := "Wer am wenigsten hat, steht vorn."
	var gross := "Diesmal steht vorn, wer am meisten hat."
	var fehlt := "Die Pidis zählen durch. Wer fehlt?"
	var ordnen: Array = [
		{art = "groesse", werte = [3, 1, 2], satz = "Stellt euch der Größe nach auf! Der Kleinste vorn."},
		{art = "ordnen", werte = [3, 1, 2], satz = klein},
		{art = "ordnen", werte = [4, 2, 5, 1], satz = klein},
		{art = "groesse", werte = [2, 4, 1, 3], satz = "Der Größe nach, der Kleinste vorn."},
		{art = "ordnen", werte = [6, 3, 8, 5], satz = klein},
		{art = "ordnen_ab", werte = [2, 7, 4, 9], ab = true, satz = gross},
		{art = "ordnen", werte = [7, 10, 4, 8, 5], satz = klein},
		{art = "groesse_ab", werte = [2, 5, 1, 4, 3], ab = true, satz = "Diesmal steht der Größte vorn."},
		{art = "ordnen", werte = [12, 9, 15, 11], satz = klein},
		{art = "ordnen_ab", werte = [13, 8, 16, 10, 11], ab = true, satz = gross},
		{art = "ordnen", werte = [20, 14, 17, 12, 19], satz = klein},
		{art = "ordnen", werte = [9, 6, 12, 3, 15, 10], satz = klein},
		{art = "ordnen_ab", werte = [18, 11, 20, 13, 16, 9], ab = true, satz = gross},
		{art = "ordnen", werte = [19, 17, 20, 16, 18, 15], satz = klein},
	]
	# [Folge, fehlende Plätze, falsche Karten]
	var folgen: Array = [
		[[1, 2, 3, 4, 5, 6], [3], [7, 8]], [[4, 5, 6, 7, 8, 9], [2, 4], [3]], [[2, 4, 6, 8, 10], [2], [5, 7]], [[10, 9, 8, 7, 6, 5], [3], [4, 11]], [[5, 10, 15, 20], [2], [12, 16]],
		[[1, 3, 5, 7, 9], [1, 3], [4, 6]], [[11, 12, 13, 14, 15, 16], [1, 4], [10, 17]], [[20, 18, 16, 14, 12], [2, 4], [15, 13]], [[3, 6, 9, 12, 15], [2, 3], [10, 11]],
		[[8, 10, 12, 14, 16, 18], [1, 4], [11, 15]], [[20, 15, 10, 5, 0], [1, 3], [12, 4]], [[19, 17, 15, 13, 11], [1, 2], [16, 14]], [[4, 8, 12, 16, 20], [1, 3], [10, 14]],
		[[14, 15, 16, 17, 18, 19], [0, 5], [13, 20]], [[18, 15, 12, 9, 6, 3], [2, 4], [10, 7]], [[2, 5, 8, 11, 14, 17], [3, 5], [10, 16]],
	]
	var l: Array = []
	for i in maxi(ordnen.size(), folgen.size()):
		if i < ordnen.size(): l.append(ordnen[i])
		if i < folgen.size():
			var e: Array = folgen[i]
			var karten: Array = []
			for k: int in e[1]: karten.append(int(e[0][k]))
			karten.append_array(e[2])
			# die Wartenden stehen nicht in der Reihenfolge der Lücken
			if i % 2 == 0: karten.reverse()
			var schritt := int(e[0][1]) - int(e[0][0])
			l.append({art = "folge_%s%d" % ["vor" if schritt > 0 else "rueck", absi(schritt)], folge = e[0], offen = e[1], karten = karten, satz = fehlt})
	return l


# ---------- Brücke ----------
static func _bruecke() -> Array:
	var bau := "Bau eine Brücke über den Bach."
	var gleich := "Alle Bretter sollen gleich lang sein."
	var l: Array = [
		{art = "frei", laenge = 5, erlaubt = [1, 2, 3], satz = bau},
		{art = "frei", laenge = 7, erlaubt = [2, 3, 5], satz = bau},
		{art = "gleich", laenge = 6, erlaubt = [2, 3, 4, 5], gleich = true, satz = gleich},
		{art = "zwei_bretter", laenge = 8, erlaubt = [3, 4, 5], genau = 2, satz = "Nimm genau zwei Bretter."},
		{art = "vorrat", laenge = 9, vorrat = {5: 1, 3: 1, 2: 2, 1: 1}, satz = "Mehr Bretter gibt es heute nicht."},
		{art = "gleich", laenge = 10, erlaubt = [2, 3, 4, 5], gleich = true, satz = gleich},
		{art = "drei_bretter", laenge = 9, erlaubt = [2, 3, 4, 5], genau = 3, satz = "Nimm genau drei Bretter."},
		{art = "kurz", laenge = 11, erlaubt = [2, 3], satz = "Heute gibt es nur kurze Bretter."},
		{art = "gleich", laenge = 12, erlaubt = [2, 3, 4, 5], gleich = true, satz = gleich},
		{art = "drei_bretter", laenge = 10, erlaubt = [2, 3, 4, 5], genau = 3, satz = "Nimm genau drei Bretter."},
		{art = "vorrat", laenge = 13, vorrat = {5: 2, 4: 1, 3: 1, 2: 1}, satz = "Mehr Bretter gibt es heute nicht."},
		{art = "zwei_bretter", laenge = 9, erlaubt = [3, 4, 5], genau = 2, satz = "Nimm genau zwei Bretter."},
		{art = "lang", laenge = 14, erlaubt = [3, 4, 5], satz = "Ein breiter Bach. Kleine Bretter gibt es nicht."},
		{art = "gleich", laenge = 15, erlaubt = [2, 3, 4, 5], gleich = true, satz = gleich},
		{art = "drei_bretter", laenge = 13, erlaubt = [3, 4, 5], genau = 3, satz = "Nimm genau drei Bretter."},
		{art = "vorrat", laenge = 14, vorrat = {5: 1, 4: 2, 3: 1, 2: 1, 1: 1}, satz = "Mehr Bretter gibt es heute nicht."},
		{art = "gleich", laenge = 16, erlaubt = [2, 3, 4, 5], gleich = true, satz = gleich},
		{art = "vier_bretter", laenge = 14, erlaubt = [2, 3, 4, 5], genau = 4, satz = "Nimm genau vier Bretter."},
		{art = "kurz", laenge = 13, erlaubt = [2, 3], satz = "Heute gibt es nur kurze Bretter."},
		{art = "vorrat", laenge = 17, vorrat = {5: 2, 4: 1, 3: 2, 2: 1}, satz = "Mehr Bretter gibt es heute nicht."},
		{art = "gleich", laenge = 18, erlaubt = [2, 3, 4, 5], gleich = true, satz = gleich},
		{art = "vier_bretter", laenge = 16, erlaubt = [3, 4, 5], genau = 4, satz = "Nimm genau vier Bretter."},
		{art = "lang", laenge = 19, erlaubt = [4, 5], satz = "Ein breiter Bach. Es gibt nur lange Bretter."},
		{art = "gleich", laenge = 20, erlaubt = [2, 3, 4, 5], gleich = true, satz = gleich},
		{art = "vier_bretter", laenge = 17, erlaubt = [3, 4, 5], genau = 4, satz = "Nimm genau vier Bretter."},
		{art = "vorrat", laenge = 20, vorrat = {5: 2, 4: 2, 3: 1, 2: 1}, satz = "Mehr Bretter gibt es heute nicht."},
		{art = "lang", laenge = 18, erlaubt = [4, 5], satz = "Ein breiter Bach. Es gibt nur lange Bretter."},
		{art = "fuenf_bretter", laenge = 20, erlaubt = [3, 4, 5], genau = 5, satz = "Nimm genau fünf Bretter."},
	]
	return l


# ---------- Vorratslager: mehr, weniger, gleich ----------
static func _blick() -> Array:
	var mehr := "Naschi will immer die vollere Schale."
	var weniger := "Pip ist klein. Er möchte die Schale mit weniger."
	var gleich := "Die Zwillinge suchen zwei gleiche Schalen."
	var l: Array = [
		{art = "mehr", frage = "mehr", runden = [[5, 2], [3, 6], [4, 7], [8, 5]], satz = mehr},
		{art = "weniger", frage = "weniger", runden = [[6, 2], [3, 7], [8, 4], [5, 9]], satz = weniger},
		{art = "mehr_knapp", frage = "mehr", runden = [[5, 4], [6, 7], [8, 9], [7, 6]], satz = mehr},
		{art = "gleich", frage = "gleich", runden = [[3, 5, 3], [4, 4, 6], [2, 5, 5], [6, 4, 6]], satz = gleich},
		{art = "mehr_drei", frage = "mehr", runden = [[3, 6, 4], [7, 5, 8], [9, 6, 7], [5, 8, 6]], satz = mehr},
		{art = "blitz", frage = "mehr", blitz = 2.5, runden = [[6, 3], [4, 8], [7, 5], [9, 6]], satz = "Schau schnell! Gleich gehen die Deckel zu."},
		{art = "weniger_knapp", frage = "weniger", runden = [[7, 6], [8, 9], [5, 6], [10, 9]], satz = weniger},
		{art = "wild", frage = "mehr", wild = true, runden = [[6, 8], [9, 7], [5, 7], [10, 8]], satz = "Alles liegt durcheinander. Wo ist mehr?"},
		{art = "zusammen", frage = "mehr", runden = [[[2, 2], 5], [6, [3, 4]], [[4, 4], 7], [9, [5, 5]]], satz = "Zwei Häufchen oder eins: Wo ist mehr?"},
		{art = "gleich", frage = "gleich", runden = [[7, 8, 7], [9, 6, 9], [5, 8, 8], [6, 6, 7]], satz = gleich},
		{art = "weniger_drei", frage = "weniger", runden = [[6, 4, 7], [8, 9, 5], [7, 10, 6], [9, 8, 10]], satz = weniger},
		{art = "blitz", frage = "mehr", blitz = 2.0, runden = [[7, 8], [9, 6], [5, 7], [10, 9]], satz = "Schau schnell! Gleich gehen die Deckel zu."},
		{art = "zusammen", frage = "mehr", runden = [[[3, 3], [4, 3]], [[5, 2], [4, 4]], [[6, 3], [5, 5]], [[4, 4], [6, 3]]], satz = "Immer zwei Häufchen. Wo ist mehr?"},
		{art = "wild", frage = "weniger", wild = true, runden = [[8, 10], [12, 9], [7, 9], [11, 13]], satz = "Alles durcheinander. Wo ist weniger?"},
		{art = "gleich_zusammen", frage = "gleich", runden = [[[2, 3], 5, 6], [7, [4, 4], 8], [[5, 4], 10, 9], [[3, 3], 7, 6]], satz = "Zwei Schalen haben gleich viel. Welche?"},
		{art = "mehr_drei", frage = "mehr", runden = [[12, 14, 13], [15, 11, 16], [13, 17, 15], [18, 16, 19]], satz = mehr},
		{art = "blitz", frage = "weniger", blitz = 2.0, runden = [[8, 6], [7, 9], [10, 8], [9, 11]], satz = "Schau schnell! Wo ist weniger?"},
		{art = "zusammen", frage = "weniger", runden = [[[5, 5], 9], [8, [4, 5]], [[6, 6], 11], [13, [7, 7]]], satz = "Zwei Häufchen oder eins: Wo ist weniger?"},
		{art = "gleich_zusammen", frage = "gleich", runden = [[[5, 5], [6, 4], 9], [[7, 3], 9, [5, 5]], [[6, 6], [8, 4], 11], [[4, 4], [5, 3], 9]], satz = "Zwei Schalen haben gleich viel. Welche?"},
		{art = "wild", frage = "mehr", wild = true, runden = [[13, 15], [16, 14], [17, 18], [20, 19]], satz = "Alles liegt durcheinander. Wo ist mehr?"},
		{art = "blitz_drei", frage = "mehr", blitz = 2.5, runden = [[5, 7, 6], [8, 6, 9], [7, 10, 8], [9, 8, 7]], satz = "Drei Schalen, und gleich gehen die Deckel zu."},
		{art = "zusammen", frage = "mehr", runden = [[[7, 6], [8, 4]], [[9, 5], [7, 8]], [[6, 6], [9, 4]], [[8, 8], [9, 6]]], satz = "Immer zwei Häufchen. Wo ist mehr?"},
		{art = "gleich", frage = "gleich", runden = [[11, 12, 11], [14, 14, 13], [15, 16, 16], [18, 17, 18]], satz = gleich},
		{art = "weniger_drei", frage = "weniger", runden = [[13, 12, 14], [16, 17, 15], [18, 20, 19], [17, 16, 18]], satz = weniger},
		{art = "blitz_wild", frage = "mehr", blitz = 3.0, wild = true, runden = [[6, 9], [10, 7], [8, 11], [12, 9]], satz = "Durcheinander, und gleich gehen die Deckel zu."},
		{art = "zusammen_drei", frage = "mehr", runden = [[[3, 4], 6, [2, 2]], [8, [5, 4], [3, 3]], [[6, 5], 10, [4, 4]], [[7, 7], 13, [6, 6]]], satz = "Drei Schalen, manche mit zwei Häufchen."},
		{art = "blitz", frage = "gleich", blitz = 3.0, runden = [[4, 6, 4], [7, 5, 7], [6, 6, 8], [9, 8, 9]], satz = "Zwei gleiche Schalen. Schau schnell!"},
		{art = "zusammen", frage = "weniger", runden = [[[8, 7], [9, 5]], [[6, 6], [7, 4]], [[9, 9], [10, 7]], [[8, 5], [7, 7]]], satz = "Immer zwei Häufchen. Wo ist weniger?"},
	]
	return l


# ---------- Schatzweg ----------
static func _weg() -> Array:
	var hin := "Führ Pidi zum Geschenk."
	var apfel := "Sammle unterwegs die Äpfel ein."
	var blind := "Diesmal siehst du die Spur erst beim Laufen."
	var knapp := "Finde den kürzesten Weg."
	# [Breite, Höhe, Hindernisse, Äpfel, Mindestlänge, Art]
	var folge: Array = [[4, 3, 2, 0, 3, "hin"], [4, 3, 3, 0, 4, "hin"], [5, 3, 3, 1, 5, "apfel"], [5, 4, 4, 0, 5, "hin"], [5, 4, 5, 1, 6, "apfel"], [5, 4, 4, 0, 5, "blind"], [5, 4, 6, 0, 6, "knapp"],
		[6, 4, 6, 1, 7, "apfel"], [6, 4, 7, 0, 7, "hin"], [6, 4, 6, 0, 6, "blind"], [6, 4, 6, 2, 8, "apfel"], [6, 5, 8, 0, 7, "knapp"], [6, 5, 8, 1, 8, "apfel"], [6, 5, 9, 0, 8, "blind"],
		[6, 5, 9, 2, 9, "apfel"], [6, 5, 10, 0, 9, "knapp"], [6, 5, 8, 1, 8, "blind_apfel"], [6, 5, 11, 0, 9, "hin"], [6, 5, 9, 2, 10, "apfel"], [6, 5, 10, 1, 9, "knapp_apfel"], [6, 5, 10, 0, 9, "blind"],
		[6, 5, 11, 2, 10, "apfel"], [6, 5, 11, 1, 10, "blind_apfel"], [6, 5, 12, 0, 10, "knapp"], [6, 5, 10, 3, 11, "apfel"], [6, 5, 11, 2, 10, "knapp_apfel"],
		[6, 5, 12, 1, 10, "blind_apfel"], [6, 5, 11, 3, 11, "apfel"], [6, 5, 12, 2, 11, "knapp_apfel"], [6, 5, 11, 0, 10, "blind"]]
	var l: Array = []
	for i in folge.size():
		var e: Array = folge[i]
		var art := str(e[5])
		var a := {art = art, saat = i + 1, b = int(e[0]), h = int(e[1]), busch = int(e[2]), aepfel = int(e[3]), lang = int(e[4]), satz = hin}
		if art.contains("apfel"): a.satz = apfel if int(e[3]) > 1 else "Sammle unterwegs den Apfel ein."
		if art.begins_with("blind"):
			a.vorschau = false
			a.satz = blind
		if art.begins_with("knapp"):
			a.knapp = true
			a.satz = knapp
		l.append(a)
	return l


# ---------- Spiegelbrunnen ----------
static func _spiegel() -> Array:
	var leg := "Leg die Seerosen wie im Spiegel."
	var bunt := "Zwei Farben. Leg sie wie im Spiegel."
	var quer := "Der Spiegel liegt quer. Leg sie genauso."
	# [Breite der Hälfte, Höhe, Seerosen, Farben, quer]
	var folge: Array = [[2, 2, 1, 1, false], [2, 3, 2, 1, false], [3, 3, 2, 1, false], [3, 3, 3, 1, false], [3, 2, 2, 1, true], [3, 3, 3, 2, false], [3, 3, 4, 1, false], [3, 3, 3, 1, true],
		[3, 4, 4, 1, false], [3, 3, 4, 2, false], [4, 3, 4, 1, true], [3, 4, 5, 1, false], [3, 4, 4, 2, false], [4, 3, 5, 2, true], [4, 4, 5, 1, false], [3, 4, 6, 2, false],
		[4, 3, 6, 1, true], [4, 4, 6, 2, false], [4, 4, 7, 1, false], [4, 3, 6, 2, true], [4, 4, 7, 2, false], [4, 4, 8, 1, false], [4, 4, 8, 2, false], [4, 3, 7, 2, true],
		[4, 4, 9, 1, false], [4, 4, 9, 2, false], [4, 3, 8, 2, true], [4, 4, 10, 2, false]]
	var l: Array = []
	for i in folge.size():
		var e: Array = folge[i]
		var art := ("quer" if bool(e[4]) else "spiegel") + ("_bunt" if int(e[3]) > 1 else "") + ("_gross" if int(e[2]) >= 6 else "")
		l.append({art = art, saat = i + 1, b = int(e[0]), h = int(e[1]), zahl = int(e[2]), farben = int(e[3]), quer = bool(e[4]), satz = quer if bool(e[4]) else (bunt if int(e[3]) > 1 else leg)})
	return l


# ---------- Apfelrutsche ----------
static func _rutsche() -> Array:
	var stell := "Stell die Weichen. Dann lass den Apfel rollen."
	var klemmt := "Die rote Weiche klemmt."
	var sparsam := "Nur ein Tipp, dann rollen lassen!"
	return [
		{art = "eine", tiefe = 1, ziele = [0, 1], satz = "Stell die Weiche. Dann tipp den Apfel an."},
		{art = "eine_zwei", tiefe = 1, weichen = [1], ziele = [1, 1], satz = "Zwei Äpfel. Jede Schale bekommt einen."},
		{art = "zwei", tiefe = 2, ziele = [0, 0, 1, 0], satz = stell},
		{art = "zwei", tiefe = 2, weichen = [1, 0, 1], ziele = [0, 1, 0, 0], satz = "Wohin rollt der Apfel? Stell die Weichen."},
		{art = "zwei_mehrere", tiefe = 2, ziele = [1, 0, 0, 1], satz = "Zwei Äpfel, zwei Schalen."},
		{art = "klemmt", tiefe = 2, weichen = [1, 0, 0], fest = [0], ziele = [0, 0, 0, 1], satz = klemmt},
		{art = "kipp_eine", tiefe = 1, kipp = true, ziele = [1, 1], satz = "Diese Weiche kippt nach jedem Apfel um."},
		{art = "zwei_mehrere", tiefe = 2, weichen = [0, 1, 0], ziele = [1, 1, 1, 0], satz = "Drei Äpfel, drei Schalen."},
		{art = "sparsam", tiefe = 2, weichen = [0, 1, 0], ziele = [0, 0, 1, 0], hoechstens = 1, satz = sparsam},
		{art = "kipp_alle", tiefe = 2, kipp = true, ziele = [1, 1, 1, 1], satz = "Alle Weichen kippen. Jede Schale bekommt einen."},
		{art = "drei", tiefe = 3, ziele = [0, 0, 0, 0, 0, 1, 0, 0], satz = "Drei Stockwerke! Wohin rollt der Apfel?"},
		{art = "klemmt", tiefe = 2, weichen = [0, 1, 0], fest = [1], ziele = [0, 1, 1, 0], satz = klemmt},
		{art = "kipp_ziel", tiefe = 1, kipp = true, ziele = [2, 0], satz = "Die Weiche kippt. Beide Äpfel sollen nach links."},
		{art = "drei_mehrere", tiefe = 3, ziele = [1, 0, 0, 0, 0, 0, 0, 1], satz = "Ganz links und ganz rechts."},
		{art = "sparsam", tiefe = 3, weichen = [0, 0, 1, 0, 0, 1, 0], ziele = [0, 0, 0, 0, 0, 0, 1, 0], hoechstens = 1, satz = sparsam},
		{art = "kipp_ziel", tiefe = 2, kipp = true, ziele = [1, 1, 0, 0], satz = "Alles kippt. Beide Äpfel sollen nach links."},
		{art = "klemmt", tiefe = 3, weichen = [1, 0, 0, 0, 0, 0, 0], fest = [0, 2], ziele = [0, 0, 0, 0, 1, 1, 0, 0], satz = "Zwei Weichen klemmen."},
		{art = "zwei_mehrere", tiefe = 2, weichen = [1, 1, 1], ziele = [2, 0, 1, 0], satz = "Eine Schale will zwei Äpfel."},
		{art = "kipp_alle", tiefe = 3, kipp = true, ziele = [1, 1, 1, 1, 1, 1, 1, 1], satz = "Acht Äpfel, acht Schalen. Alles kippt!"},
		{art = "drei_mehrere", tiefe = 3, weichen = [1, 0, 1, 0, 1, 0, 1], ziele = [0, 1, 0, 1, 0, 0, 1, 0], satz = "Drei Äpfel, drei Schalen."},
		{art = "sparsam", tiefe = 3, weichen = [1, 0, 0, 0, 1, 0, 0], ziele = [0, 0, 0, 1, 0, 0, 0, 0], hoechstens = 2, satz = "Nur zwei Tipps, dann rollen lassen!"},
		{art = "kipp_ziel", tiefe = 2, kipp = true, weichen = [1, 0, 0], ziele = [0, 2, 0, 1], satz = "Alles kippt. Eine Schale will zwei Äpfel."},
		{art = "klemmt_kipp", tiefe = 2, kipp = true, fest = [0], ziele = [1, 0, 1, 0], satz = "Die oberste klemmt, aber sie kippt von selbst."},
		{art = "drei_mehrere", tiefe = 3, weichen = [0, 1, 0, 1, 0, 1, 0], ziele = [2, 0, 0, 1, 0, 1, 0, 0], satz = "Vier Äpfel. Schau, wer wie viele will."},
		{art = "sparsam", tiefe = 3, ziele = [1, 0, 0, 0, 1, 0, 0, 0], hoechstens = 1, satz = "Zwei Äpfel, aber nur ein Tipp!"},
		{art = "kipp_ziel", tiefe = 3, kipp = true, ziele = [1, 1, 1, 1, 0, 0, 0, 0], satz = "Alles kippt. Vier Äpfel sollen nach links."},
	]


# ---------- Beerenversteck: Paare ----------
static func _misch(l: Array, saat: int) -> Array:
	var z := RandomNumberGenerator.new()
	z.seed = saat * 7919 + 13
	var m := l.duplicate(true)
	for i in range(m.size() - 1, 0, -1):
		var j := z.randi() % (i + 1)
		var t: Variant = m[i]
		m[i] = m[j]
		m[j] = t
	return m

static func _paare() -> Array:
	# [Art, Regel, Ziel, verdeckt, Paare als [Wert, Bild, Wert, Bild], Satz]
	var gleich := "Gleich viele Beeren gehören zusammen."
	var versteckt := "Jetzt sind sie versteckt. Finde gleich viele."
	var zahl := "Zahl und Beeren gehören zusammen."
	var doppelt := "Ein Blatt hat doppelt so viele wie das andere."
	var plan: Array = [
		["offen_gleich", "gleich", 0, false, [[1, "w", "r"], [2, "w", "r"], [3, "w", "r"]], gleich],
		["offen_gleich", "gleich", 0, false, [[2, "w", "r"], [4, "w", "r"], [5, "w", "r"], [6, "w", "r"]], gleich],
		["gleich", "gleich", 0, true, [[1, "w", "r"], [2, "w", "r"], [3, "w", "r"]], versteckt],
		["gleich", "gleich", 0, true, [[3, "w", "r"], [4, "w", "r"], [5, "w", "r"], [6, "w", "r"]], "Unter den Blättern sind Beeren. Finde gleich viele."],
		["zahl_offen", "gleich", 0, false, [[2, "z", "w"], [3, "z", "w"], [5, "z", "w"]], zahl],
		["zahl", "gleich", 0, true, [[1, "z", "w"], [3, "z", "w"], [4, "z", "w"], [6, "z", "w"]], zahl],
		["zehn_offen", "summe", 10, false, [[1, "r", 9, "r"], [2, "r", 8, "r"], [3, "r", 7, "r"]], "Zwei Blätter haben zusammen 10 Beeren."],
		["gleich_viele", "gleich", 0, true, [[4, "w", "r"], [5, "w", "r"], [6, "w", "r"], [7, "w", "r"], [8, "w", "r"]], versteckt],
		["zahl", "gleich", 0, true, [[5, "z", "r"], [7, "z", "r"], [8, "z", "r"], [9, "z", "r"]], zahl],
		["zehn", "summe", 10, true, [[1, "r", 9, "r"], [4, "r", 6, "r"], [3, "r", 7, "r"]], "Versteckt: Zwei Blätter haben zusammen 10."],
		["doppelt_offen", "doppelt", 0, false, [[3, "r", 6, "r"], [4, "r", 8, "r"], [5, "r", 10, "r"]], doppelt],
		["fuenf_offen", "summe", 5, false, [[1, "w", 4, "w"], [2, "w", 3, "w"], [0, "w", 5, "w"]], "Zusammen 5. Welche zwei gehören zusammen?"],
		["zahl_gross", "gleich", 0, true, [[11, "z", "r"], [12, "z", "r"], [14, "z", "r"], [16, "z", "r"]], zahl],
		["doppelt", "doppelt", 0, true, [[3, "r", 6, "r"], [5, "r", 10, "r"], [1, "r", 2, "r"]], "Versteckt: Ein Blatt hat doppelt so viele."],
		["sieben_offen", "summe", 7, false, [[1, "w", 6, "w"], [2, "w", 5, "w"], [3, "w", 4, "w"]], "Zusammen 7. Welche zwei gehören zusammen?"],
		["zehn_zahl", "summe", 10, false, [[2, "z", 8, "z"], [4, "z", 6, "z"], [1, "z", 9, "z"], [3, "z", 7, "z"]], "Zwei Zahlen machen zusammen 10."],
		["gleich_viele", "gleich", 0, true, [[2, "w", "r"], [3, "w", "r"], [5, "w", "r"], [6, "w", "r"], [8, "w", "r"], [9, "w", "r"]], "Zwölf Blätter! Finde gleich viele."],
		["acht", "summe", 8, true, [[1, "r", 7, "r"], [2, "r", 6, "r"], [3, "r", 5, "r"]], "Versteckt: Zusammen 8."],
		["doppelt_zahl", "doppelt", 0, false, [[4, "z", 8, "z"], [6, "z", 12, "z"], [7, "z", 14, "z"], [9, "z", 18, "z"]], "Eine Zahl ist das Doppelte der anderen."],
		["zehn", "summe", 10, true, [[1, "r", 9, "r"], [2, "r", 8, "r"], [3, "r", 7, "r"], [4, "r", 6, "r"]], "Versteckt: Zwei Blätter haben zusammen 10."],
		["zwanzig_offen", "summe", 20, false, [[11, "z", 9, "r"], [12, "z", 8, "r"], [15, "z", 5, "r"], [13, "z", 7, "r"]], "Zahl und Beeren: zusammen 20."],
		["neun", "summe", 9, true, [[1, "r", 8, "r"], [2, "r", 7, "r"], [3, "r", 6, "r"], [4, "r", 5, "r"]], "Versteckt: Zusammen 9."],
		["doppelt", "doppelt", 0, true, [[4, "r", 8, "r"], [3, "r", 6, "r"], [5, "r", 10, "r"], [7, "r", 14, "r"]], "Versteckt: Ein Blatt hat doppelt so viele."],
		["zwanzig", "summe", 20, true, [[11, "z", 9, "z"], [14, "z", 6, "z"], [17, "z", 3, "z"], [12, "z", 8, "z"]], "Versteckt: Zwei Zahlen machen zusammen 20."],
		["zahl_gross", "gleich", 0, true, [[7, "z", "r"], [9, "z", "r"], [12, "z", "r"], [13, "z", "r"], [15, "z", "r"], [18, "z", "r"]], zahl],
		["zwoelf", "summe", 12, true, [[3, "z", 9, "r"], [4, "z", 8, "r"], [5, "z", 7, "r"], [2, "z", 10, "r"], [1, "z", 11, "r"]], "Versteckt: Zusammen 12."],
	]
	var bild := {w = "wuerfel", r = "reihe", z = "zahl"}
	var l: Array = []
	for i in plan.size():
		var e: Array = plan[i]
		var karten: Array = []
		for p: Array in e[4]:
			if p.size() == 3:
				karten.append([int(p[0]), bild[p[1]]])
				karten.append([int(p[0]), bild[p[2]]])
			else:
				karten.append([int(p[0]), bild[p[1]]])
				karten.append([int(p[2]), bild[p[3]]])
		l.append({art = e[0], paar = e[1], ziel = int(e[2]), verdeckt = bool(e[3]), karten = _misch(karten, i + 1), satz = e[5]})
	return l


# ---------- Bauklötze: Türme ----------
static func _tuerme() -> Array:
	var wie := "Bau einen Turm, genauso hoch wie der rote."
	var beide := "Mach beide Türme gleich hoch."
	var alle := "Mach alle Türme gleich hoch."
	var treppe := "Bau die Treppe weiter."
	var doppelt := "Doppelt so hoch wie der rote Turm!"
	var halb := "Halb so hoch wie der rote Turm."
	var zusammen := "Zwei Türme, zusammen so hoch wie der rote."
	return [
		{art = "wie", hoehen = [3, 0], fest = [0], vorrat = 5, soll = [-1, 3], satz = wie},
		{art = "wie", hoehen = [5, 1], fest = [0], vorrat = 6, soll = [-1, 5], rechnung = [1, 4, 5], satz = wie},
		{art = "gleich_2", hoehen = [5, 1], alles = true, soll = [3, 3], satz = beide},
		{art = "treppe_1", hoehen = [1, 2, 3, 0, 0], fest = [0, 1, 2], vorrat = 10, soll = [-1, -1, -1, 4, 5], folge = true, satz = treppe},
		{art = "doppelt", hoehen = [2, 0], fest = [0], vorrat = 6, soll = [-1, 4], rechnung = [2, 2, 4], satz = doppelt},
		{art = "gleich_2", hoehen = [7, 3], alles = true, soll = [5, 5], satz = beide},
		{art = "mehr", hoehen = [3, 0], fest = [0], vorrat = 8, soll = [-1, 5], rechnung = [3, 2, 5], satz = "Dein Turm soll zwei Klötze höher sein als der rote."},
		{art = "zusammen_2", hoehen = [6, 2, 0], fest = [0], vorrat = 6, summe = 6, satz = zusammen},
		{art = "haelfte", hoehen = [6, 0], fest = [0], vorrat = 6, soll = [-1, 3], rechnung = [3, 3, 6], satz = halb},
		{art = "gleich_3", hoehen = [6, 2, 1], alles = true, soll = [3, 3, 3], satz = alle},
		{art = "treppe_2", hoehen = [2, 4, 6, 0], fest = [0, 1, 2], vorrat = 10, soll = [-1, -1, -1, 8], folge = true, satz = "Die Stufen sind hoch. Bau die Treppe weiter."},
		{art = "doppelt", hoehen = [4, 0], fest = [0], vorrat = 9, soll = [-1, 8], rechnung = [4, 4, 8], satz = doppelt},
		{art = "weniger", hoehen = [7, 0], fest = [0], vorrat = 8, soll = [-1, 4], rechnung = [7, -3, 4], satz = "Dein Turm soll drei Klötze niedriger sein."},
		{art = "zusammen_2", hoehen = [8, 0, 0], fest = [0], vorrat = 9, summe = 8, satz = zusammen},
		{art = "treppe_ab", hoehen = [5, 4, 0, 0, 0], fest = [0, 1], vorrat = 8, soll = [-1, -1, 3, 2, 1], folge = true, satz = "Diese Treppe geht nach unten. Bau weiter."},
		{art = "gleich_3", hoehen = [9, 3, 3], alles = true, soll = [5, 5, 5], satz = alle},
		{art = "haelfte", hoehen = [10, 0], fest = [0], vorrat = 8, soll = [-1, 5], rechnung = [5, 5, 10], satz = halb},
		{art = "mehr", hoehen = [4, 0], fest = [0], vorrat = 10, soll = [-1, 8], rechnung = [4, 4, 8], satz = "Dein Turm soll vier Klötze höher sein als der rote."},
		{art = "treppe_3", hoehen = [1, 4, 7, 0], fest = [0, 1, 2], vorrat = 10, soll = [-1, -1, -1, 10], folge = true, satz = "Jede Stufe ist drei Klötze höher. Bau weiter."},
		{art = "zusammen_2", hoehen = [10, 0, 0], fest = [0], vorrat = 10, summe = 10, satz = zusammen},
		{art = "gleich_4", hoehen = [8, 4, 2, 2], alles = true, soll = [4, 4, 4, 4], satz = alle},
		{art = "doppelt", hoehen = [5, 0], fest = [0], vorrat = 10, soll = [-1, 10], rechnung = [5, 5, 10], satz = doppelt},
		{art = "treppe_ab", hoehen = [9, 7, 0, 0, 0], fest = [0, 1], vorrat = 10, soll = [-1, -1, 5, 3, 1], folge = true, satz = "Immer zwei weniger. Bau die Treppe weiter."},
		{art = "zusammen_3", hoehen = [9, 0, 0, 0], fest = [0], vorrat = 10, summe = 9, satz = "Drei Türme, zusammen so hoch wie der rote."},
		{art = "weniger", hoehen = [9, 0], fest = [0], vorrat = 8, soll = [-1, 5], rechnung = [9, -4, 5], satz = "Dein Turm soll vier Klötze niedriger sein."},
		{art = "gleich_4", hoehen = [10, 6, 3, 1], alles = true, soll = [5, 5, 5, 5], satz = alle},
	]


# ---------- Kekse sortieren ----------
## n Kekse aus diesen Formen, Farben und Größen. Jeder Wert der Eigenschaft, nach der sortiert wird, kommt vor
static func _kekse(saat: int, n: int, formen: Array, farben: Array, gross: Array, nach: String) -> Array:
	var z := RandomNumberGenerator.new()
	z.seed = saat * 104729 + 7
	var l: Array = []
	for i in n:
		var k: Array = [formen[z.randi() % formen.size()], farben[z.randi() % farben.size()], gross[z.randi() % gross.size()]]
		if (nach == "form" or nach == "ecken" or nach == "beides") and i < formen.size(): k[0] = formen[i]
		if (nach == "farbe" or nach == "beides") and i < farben.size(): k[1] = farben[i]
		if nach == "groesse" and i < gross.size(): k[2] = gross[i]
		l.append(k)
	return _misch(l, saat)

## Runden für „Welcher passt nicht?“: Alle haben eine Eigenschaft gemeinsam, einer nicht. bunt: Das Übrige ist durcheinander
static func _fremde(saat: int, wonach: Array, zahl: int, bunt: bool, runden: int) -> Dictionary:
	var z := RandomNumberGenerator.new()
	z.seed = saat * 15485863 + 3
	var r: Array = []
	var f: Array = []
	for nr in runden:
		var e := int(wonach[nr % wonach.size()])       # 0 Form, 1 Farbe, 2 Größe
		var werte: Array[int] = [4, 4, 2]
		var gemeinsam: int = z.randi() % werte[e]
		var anders: int = (gemeinsam + 1 + z.randi() % (werte[e] - 1)) % werte[e]
		var grund: Array = [z.randi() % 3, z.randi() % 4, 1]
		var kekse: Array = []
		var wo: int = z.randi() % zahl
		for versuch in 40:
			kekse.clear()
			for i in zahl:
				var k: Array = grund.duplicate()
				if bunt: k = [z.randi() % 3, z.randi() % 4, z.randi() % 2]
				k[e] = anders if i == wo else gemeinsam
				kekse.append(k)
			# eindeutig: In keiner anderen Eigenschaft darf auch nur einer aus der Reihe fallen
			var klar := true
			for anderes in 3:
				if anderes == e: continue
				var zahlen := {}
				for k: Array in kekse: zahlen[int(k[anderes])] = int(zahlen.get(int(k[anderes]), 0)) + 1
				if zahlen.values().has(zahl - 1): klar = false
			if klar: break
		r.append(kekse)
		f.append(wo)
	return {runden = r, fremd = f}

static func _sortieren() -> Array:
	var farbe := "Sortier die Kekse nach der Farbe."
	var form := "Sortier die Kekse nach der Form."
	var ecken := "Wie viele Ecken hat der Keks?"
	var fremd := "Ein Keks passt nicht zu den anderen. Welcher?"
	var beides := "Form und Farbe: Wo gehört der Keks hin?"
	# [Art, wonach, Zahl, Formen, Farben, Größen, Satz]   oder   [Art, "fremd", [Eigenschaften], Zahl, bunt, Runden, Satz]
	var plan: Array = [
		["farbe_2", "farbe", 5, [0], [0, 2], [1], farbe],
		["form_2", "form", 5, [0, 2], [1], [1], form],
		["farbe_3", "farbe", 6, [0], [0, 1, 2], [1], farbe],
		["fremd_farbe", "fremd", [1], 4, false, 3, fremd],
		["form_3", "form", 6, [0, 1, 2], [0], [1], form],
		["groesse", "groesse", 6, [0], [1], [0, 1], "Große hierhin, kleine dorthin."],
		["form_bunt", "form", 7, [0, 1, 2], [0, 1, 2], [1], "Nach der Form. Die Farbe ist egal."],
		["fremd_form", "fremd", [0], 4, false, 3, fremd],
		["ecken_3", "ecken", 6, [0, 1, 2], [3], [1], ecken],
		["farbe_bunt", "farbe", 7, [0, 1, 2, 3], [0, 1, 2], [1], "Nach der Farbe. Die Form ist egal."],
		["beides_4", "beides", 6, [0, 2], [0, 2], [1], beides],
		["fremd_groesse", "fremd", [2], 5, false, 3, fremd],
		["farbe_4", "farbe", 8, [0, 1], [0, 1, 2, 3], [1], farbe],
		["ecken_4", "ecken", 8, [1, 2, 4, 5], [1], [1], ecken],
		["groesse_bunt", "groesse", 8, [0, 1, 2, 3], [0, 1, 2], [0, 1], "Groß oder klein? Alles andere ist egal."],
		["fremd_bunt", "fremd", [1], 5, true, 3, "Schau genau: Ein Keks passt nicht."],
		["beides_6", "beides", 8, [0, 1, 2], [0, 1], [1], beides],
		["form_4", "form", 8, [0, 1, 2, 3], [0, 1, 2, 3], [1], "Nach der Form. Die Farbe ist egal."],
		["fremd_bunt", "fremd", [0], 5, true, 3, "Schau genau: Ein Keks passt nicht."],
		["ecken_bunt", "ecken", 9, [0, 1, 2, 4, 5], [0, 1, 2, 3], [1], ecken],
		["beides_6", "beides", 8, [1, 2], [0, 1, 2], [1], beides],
		["fremd_bunt", "fremd", [2, 0, 1], 5, true, 4, "Mal Farbe, mal Form, mal Größe. Wer passt nicht?"],
		["beides_9", "beides", 9, [0, 1, 2], [0, 1, 2], [1], beides],
		["form_6", "form", 10, [0, 1, 2, 3, 4, 5], [0, 1, 2, 3], [1], "Sechs Formen! Sortier sie."],
		["fremd_bunt", "fremd", [0, 1, 2, 1, 0], 6, true, 5, "Sechs Kekse. Einer passt nicht."],
		["beides_9", "beides", 10, [1, 2, 3], [1, 2, 3], [0, 1], "Form und Farbe. Die Größe ist egal."],
	]
	var l: Array = []
	for i in plan.size():
		var e: Array = plan[i]
		if str(e[1]) == "fremd":
			var a := _fremde(i + 1, e[2], int(e[3]), bool(e[4]), int(e[5]))
			a.art = e[0]
			a.nach = "fremd"
			a.satz = e[6]
			l.append(a)
		else: l.append({art = e[0], nach = e[1], kekse = _kekse(i + 1, int(e[2]), e[3], e[4], e[5], str(e[1])), satz = e[6]})
	return l


# ---------- Angelteich ----------
static func _angeln() -> Array:
	var voll := "Welcher Fisch macht den Eimer voll? Zusammen 10!"
	return [
		{art = "mehr", fang = "mehr", grenze = 4, fische = [1, 2, 6, 3, 7], satz = "Fang alle Fische mit mehr als 4 Punkten."},
		{art = "weniger", fang = "weniger", grenze = 4, fische = [2, 5, 6, 1, 8, 3], satz = "Fang alle Fische mit weniger als 4 Punkten."},
		{art = "genau", fang = "genau", grenze = 5, fische = [3, 5, 5, 2, 6, 5], satz = "Fang alle Fische mit genau 5 Punkten."},
		{art = "mehr", fang = "mehr", grenze = 6, fische = [5, 6, 7, 4, 8, 3, 9], satz = "Fang alle Fische mit mehr als 6 Punkten."},
		{art = "partner", fang = "partner", eimer = [7], fische = [1, 2, 3, 4, 5], satz = voll},
		{art = "zwischen", fang = "zwischen", grenze = 2, bis = 6, fische = [1, 3, 4, 5, 7, 9], satz = "Fang alle Fische zwischen 2 und 6."},
		{art = "weniger", fang = "weniger", grenze = 6, fische = [9, 4, 7, 6, 2, 8, 5], satz = "Fang alle Fische mit weniger als 6 Punkten."},
		{art = "partner", fang = "partner", eimer = [5, 8, 6], fische = [5, 2, 4, 3, 7, 1], satz = voll},
		{art = "zahlen_mehr", fang = "mehr", grenze = 5, zahlen = true, fische = [3, 8, 5, 9, 6, 2, 7], satz = "Jetzt mit Zahlen: Fang alle über 5."},
		{art = "genau", fang = "genau", grenze = 7, fische = [7, 6, 8, 7, 5, 7, 9], satz = "Fang alle Fische mit genau 7 Punkten."},
		{art = "zahlen_weniger", fang = "weniger", grenze = 10, zahlen = true, fische = [11, 7, 14, 9, 12, 6, 8], satz = "Fang alle Fische unter 10."},
		{art = "gerade", fang = "gerade", fische = [2, 3, 4, 5, 6, 7, 8], satz = "Fang die Fische, bei denen kein Punkt allein ist."},
		{art = "zahlen_partner", fang = "partner", zahlen = true, eimer = [4, 7, 1, 5], fische = [6, 3, 9, 5, 2, 8], satz = voll},
		{art = "zahlen_zwischen", fang = "zwischen", grenze = 10, bis = 15, zahlen = true, fische = [8, 11, 13, 15, 17, 19, 12], satz = "Fang alle Fische zwischen 10 und 15."},
		{art = "ungerade", fang = "ungerade", fische = [1, 2, 3, 4, 5, 6, 9], satz = "Fang die Fische, bei denen ein Punkt allein ist."},
		{art = "zahlen_mehr", fang = "mehr", grenze = 13, zahlen = true, fische = [12, 18, 9, 15, 20, 11, 14, 7], satz = "Fang alle Fische über 13."},
		{art = "partner_20", fang = "partner", ziel = 20, zahlen = true, eimer = [12, 15, 9], fische = [8, 5, 11, 7, 3, 10], satz = "Zusammen 20! Welcher Fisch fehlt im Eimer?"},
		{art = "zahlen_weniger", fang = "weniger", grenze = 15, zahlen = true, fische = [16, 19, 13, 11, 17, 14, 18], satz = "Fang alle Fische unter 15."},
		{art = "zahlen_gerade", fang = "gerade", zahlen = true, fische = [11, 12, 13, 14, 16, 17, 19, 20], satz = "Fang die Fische mit gerader Zahl."},
		{art = "zahlen_zwischen", fang = "zwischen", grenze = 5, bis = 12, zahlen = true, fische = [4, 9, 14, 6, 11, 16, 8, 13], satz = "Fang alle Fische zwischen 5 und 12."},
		{art = "partner", fang = "partner", eimer = [9, 2, 6, 3, 5], fische = [1, 8, 4, 7, 5, 6], satz = voll},
		{art = "zahlen_ungerade", fang = "ungerade", zahlen = true, fische = [10, 11, 13, 14, 15, 18, 19, 20], satz = "Fang die Fische mit ungerader Zahl."},
		{art = "zahlen_mehr", fang = "mehr", grenze = 17, zahlen = true, fische = [19, 17, 20, 16, 18, 15, 14], satz = "Fang alle Fische über 17."},
		{art = "partner_12", fang = "partner", ziel = 12, zahlen = true, eimer = [7, 4, 9], fische = [5, 8, 3, 6, 2], satz = "Zusammen 12! Welcher Fisch fehlt im Eimer?"},
		{art = "zahlen_zwischen", fang = "zwischen", grenze = 14, bis = 19, zahlen = true, fische = [20, 12, 17, 15, 19, 13, 11, 18], satz = "Fang alle Fische zwischen 14 und 19."},
		{art = "partner_20", fang = "partner", ziel = 20, zahlen = true, eimer = [11, 16, 13, 8], fische = [9, 4, 7, 12, 5, 10], satz = "Zusammen 20! Welcher Fisch fehlt im Eimer?"},
	]


# ---------- Turmuhr ----------
## Zeiten in halben Stunden: 2 = 1 Uhr, 3 = halb 2, 24 = 12 Uhr. hilfe: was Tüftel daneben zeigt (uhr: kleine Uhr mit dem Ziel, wecker: Ziel in Ziffern)
static func _uhr() -> Array:
	return [
		{art = "kopie", ziel = 6, hilfe = "uhr", satz = "Stell die Turmuhr wie Tüftels kleine Uhr."},
		{art = "kopie", ziel = 16, hilfe = "uhr", satz = "Stell die Turmuhr wie Tüftels kleine Uhr."},
		{art = "voll", ziel = 14, satz = "Um 7 Uhr steht Naschi auf. Stell die Uhr!"},
		{art = "voll", start = 6, ziel = 24, satz = "Um 12 Uhr gibt es Mittagessen."},
		{art = "spaeter", start = 6, ziel = 10, rechnung = [3, 2, 5], satz = "Es ist 3 Uhr. In 2 Stunden gibt es Kuchen."},
		{art = "voll", start = 4, ziel = 20, satz = "Um 10 Uhr kommt der Händler."},
		{art = "kopie_halb", ziel = 9, halb = true, hilfe = "uhr", satz = "Tüftels Uhr zeigt halb 5. Stell die Turmuhr genauso."},
		{art = "spaeter", start = 12, ziel = 18, rechnung = [6, 3, 9], satz = "Es ist 6 Uhr. In 3 Stunden beginnt das Fest."},
		{art = "halb", ziel = 15, halb = true, satz = "Um halb 8 gibt es Frühstück."},
		{art = "frueher", start = 18, ziel = 14, rechnung = [9, -2, 7], satz = "Es ist 9 Uhr. Vor 2 Stunden ging die Sonne auf."},
		{art = "wecker", start = 22, ziel = 8, hilfe = "wecker", satz = "Tüftels Wecker zeigt 4:00."},
		{art = "halb", start = 20, ziel = 5, halb = true, satz = "Um halb 3 macht Momo ein Nickerchen."},
		{art = "spaeter", start = 16, ziel = 24, rechnung = [8, 4, 12], satz = "Es ist 8 Uhr. In 4 Stunden gibt es Mittagessen."},
		{art = "halbe", start = 8, ziel = 9, halb = true, satz = "Es ist 4 Uhr. In einer halben Stunde gibt es Saft."},
		{art = "frueher", start = 10, ziel = 4, rechnung = [5, -3, 2], satz = "Es ist 5 Uhr. Vor 3 Stunden kam der Händler."},
		{art = "wecker_halb", start = 6, ziel = 19, halb = true, hilfe = "wecker", satz = "Tüftels Wecker zeigt 9:30."},
		{art = "ueber_zwoelf", start = 22, ziel = 4, satz = "Es ist 11 Uhr. In 3 Stunden gibt es Kuchen."},
		{art = "halb_spaeter", start = 5, ziel = 7, halb = true, satz = "Es ist halb 3. In einer Stunde kommt der Händler."},
		{art = "halbe_frueher", start = 12, ziel = 11, halb = true, satz = "Es ist 6 Uhr. Vor einer halben Stunde gab es Essen."},
		{art = "ueber_zwoelf", start = 20, ziel = 6, satz = "Es ist 10 Uhr. In 5 Stunden beginnt das Fest."},
		{art = "halb_spaeter", start = 13, ziel = 17, halb = true, satz = "Es ist halb 7. In 2 Stunden ist Schlafenszeit."},
		{art = "frueher_zwoelf", start = 4, ziel = 20, satz = "Es ist 2 Uhr. Vor 4 Stunden gab es Frühstück."},
		{art = "anderthalb", start = 6, ziel = 9, halb = true, satz = "Es ist 3 Uhr. In anderthalb Stunden gibt es Kuchen."},
		{art = "wecker_spaeter", start = 24, ziel = 17, halb = true, hilfe = "wecker", wecker = 15, satz = "Der Wecker zeigt 7:30. Eine Stunde später gibt es Essen."},
	]


# ---------- Blumenrätsel ----------
## Ein Quadrat, in dem in jeder Reihe und Spalte (und bei viertel in jedem Viertel) jede Blume nur einmal steht, aus der Saat gewürfelt
static func _quadrat(n: int, viertel: bool, z: RandomNumberGenerator) -> Array:
	var q: Array = []
	var grund: Array = [[0, 1, 2, 3], [2, 3, 0, 1], [1, 0, 3, 2], [3, 2, 1, 0]] if n == 4 and viertel else []
	for y in n:
		var zeile: Array = []
		for x in n: zeile.append(int(grund[y][x]) if not grund.is_empty() else (x + y) % n)
		q.append(zeile)
	# Zeilen und Spalten vertauschen (bei Vierteln nur innerhalb ihrer Hälfte), Farben vertauschen
	for runde in 6:
		var a := z.randi() % n
		var b := z.randi() % n
		if viertel: b = a ^ 1
		if runde % 2 == 0:
			var t: Array = q[a]
			q[a] = q[b]
			q[b] = t
		else:
			for y in n:
				var t: int = q[y][a]
				q[y][a] = q[y][b]
				q[y][b] = t
	var farben: Array = range(n)
	farben = _misch(farben, z.randi() % 1000)
	var l: Array = []
	for y in n:
		for x in n: l.append(int(farben[int(q[y][x])]))
	return l

static func _kasten() -> Array:
	var reihe := "In jeder Reihe und Spalte: jede Blume nur einmal."
	var vier := "Auch in jedem Viertel: jede Blume nur einmal."
	# [Größe, mit Vierteln, leere Felder, Art]
	var plan: Array = [[3, false, 2, "drei_leicht"], [3, false, 3, "drei_leicht"], [3, false, 4, "drei"], [3, false, 4, "drei"], [4, false, 4, "vier_leicht"], [3, false, 5, "drei"],
		[4, false, 5, "vier_leicht"], [3, false, 6, "drei_schwer"], [4, true, 5, "viertel_leicht"], [4, false, 6, "vier"], [4, true, 6, "viertel"], [3, false, 6, "drei_schwer"],
		[4, false, 7, "vier"], [4, true, 7, "viertel"], [4, false, 8, "vier"], [4, true, 8, "viertel"], [4, false, 9, "vier_schwer"], [4, true, 9, "viertel_schwer"],
		[4, false, 10, "vier_schwer"], [4, true, 10, "viertel_schwer"], [4, true, 11, "viertel_schwer"], [4, false, 10, "vier_schwer"], [4, true, 11, "viertel_knifflig"], [4, true, 12, "viertel_knifflig"]]
	var l: Array = []
	for i in plan.size():
		var e: Array = plan[i]
		var n := int(e[0])
		var gefunden := {}
		var leer := int(e[2])
		while gefunden.is_empty() and leer > 0:
			for versuch in 60:
				var z := RandomNumberGenerator.new()
				z.seed = (i + 1) * 7907 + versuch * 31 + leer
				var a := {art = e[3], n = n, viertel = bool(e[1]), loesung = _quadrat(n, bool(e[1]), z), offen = _misch(range(n * n), z.randi() % 100000).slice(0, leer)}
				(a.offen as Array).sort()
				if Regeln.Kasten.aus(a).ohne_raten():
					gefunden = a
					break
			leer -= 1
		gefunden.satz = vier if bool(e[1]) else reihe
		l.append(gefunden)
	return l
