class_name Aufgaben
extends RefCounted
## Die Leitern der Probe: je Spielzeug eine lange Folge verschiedener Aufgaben, von leicht nach knifflig.
## Jede Zeile ist eine Aufgabe: {spiel, art, satz, …} und alles, was das Spielzeug dafür wissen muss (regeln.gd, probe.gd).
## Die Wünsche der Pidis nehmen immer die nächste Zeile ihres Spielzeugs. So kommt keine Aufgabe zweimal hintereinander.
## tests/probe.gd prüft jede Zeile: Sie muss sich lösen lassen.

const SPIELE: Array[String] = ["korb", "wippe", "tisch", "muster", "huepfen", "reihe", "bruecke", "blick", "weg", "spiegel"]
const NAME := {korb = "Apfelkorb", wippe = "Wippe", tisch = "Tisch decken", muster = "Blumenbeet", huepfen = "Hüpfsteine", reihe = "Aufstellen", bruecke = "Brücke", blick = "Vorratslager", weg = "Schatzweg", spiegel = "Spiegelbrunnen"}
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
