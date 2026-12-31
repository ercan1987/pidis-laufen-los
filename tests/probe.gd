extends SceneTree
## Prüft die Regeln der Probe ohne Fenster (scripts/probe.gd, regeln.gd, aufgaben.gd): jedes Spielzeug einzeln, jede Aufgabe aller Leitern
## (sie muss sich lösen lassen), dann spielt ein Probespieler von der Landung bis zum Fest und weiter.
## Aufruf: godot --headless --path . -s tests/probe.gd     PIDIS_STAND=/tmp/b davor schreibt Spielstände probe_….json für den Browser ("?probe=1")
var fehler := 0

func pruef(ok: bool, text: String) -> void:
	if ok: return
	fehler += 1
	print("FEHLER ", text)

func _init() -> void:
	Daten.waehle(0)
	_korb()
	_wippe()
	_tisch()
	_leitern()
	_stimme()
	_spiele(1, true)
	_spiele(7, false)
	Daten.waehle(1)
	var d := Dorf.new()
	pruef(d.pidis.size() == 3 and Daten.ESSEN and Daten.KAPSELKISTE == 10 and Daten.GRENZE == 20, "Zurück auf Planet 1 gelten wieder seine Tabellen")
	print("FEHLER: %d" % fehler)
	quit(1 if fehler else 0)

## Die Stimme: Jedes Spielzeug hat eine Erklärung, jeder Satz lässt sich sprechen, und zu jedem Satz gibt es eine Aufnahme (tools/stimme.py)
func _stimme() -> void:
	for sp in Aufgaben.SPIELE: pruef(Sprache.ERKLAER.has(sp) and str(Sprache.ERKLAER[sp]).length() > 20, "Erklärung für %s fehlt" % sp)
	for k: String in Sprache.ERKLAER_ART: pruef(Aufgaben.SPIELE.has(k.split("/")[0]), "Erklärung %s gehört zu keinem Spielzeug" % k)
	pruef(Sprache.saetze("Der Wecker zeigt 7:30. Eine Stunde später gibt es Essen.").size() == 2, "Sätze teilen: Uhrzeit")
	pruef(Sprache.saetze("Zwei Äpfel, aber nur ein Tipp! Und dann?").size() == 2, "Sätze teilen: Ausruf und Frage")
	var saetze := {}
	for t in Sprache.alle():
		pruef(not t.contains("%"), "Platzhalter im Sprechtext: " + t)
		for s in Sprache.saetze(t): saetze[s] = true
	var ohne: Array[String] = []
	for s: String in saetze:
		pruef(s.length() <= 80, "Satz zu lang zum Sprechen: " + s)
		if not FileAccess.file_exists("res://assets/stimme/%s.ogg" % s.md5_text().left(12)): ohne.append(s)
	pruef(ohne.is_empty(), "%d Sätze ohne Aufnahme (tools/stimme.py noch einmal starten), z. B.: %s" % [ohne.size(), " | ".join(ohne.slice(0, 4))])
	# keine verwaisten Aufnahmen
	var da := 0
	for f in DirAccess.get_files_at("res://assets/stimme"):
		if f.ends_with(".ogg"): da += 1
	pruef(da <= saetze.size(), "%d Aufnahmen, aber nur %d Sätze" % [da, saetze.size()])
	print("Stimme: %d Sätze, %d Aufnahmen" % [saetze.size(), da])

func _korb() -> void:
	pruef(Probe.Korb.geht(10, [5, 5]) and Probe.Korb.geht(7, [4, 2, 1, 5]) and not Probe.Korb.geht(1, [2, 3, 5]) and Probe.Korb.geht(0, []), "Teilsummen")
	pruef(Probe.Korb.genau(10, [5, 5, 2], 2) and not Probe.Korb.genau(10, [5, 3, 2, 1], 2) and Probe.Korb.genau(10, [5, 3, 2, 1], 3) and not Probe.Korb.genau(10, [5, 5], 3), "Teilsummen mit genau so vielen Stücken")
	var k := Probe.Korb.new(0, 3)
	pruef(k.aeste[0] == 5 and k.aeste[1] == 5 and k.frei() == 10, "Am Anfang hängen zwei Fünfer vorn")
	var e := k.lege(0)
	pruef(int(e.rein) == 5 and int(e.daneben) == 0 and not bool(e.voll) and k.aeste[0] == 0, "Fünfer fällt ganz hinein")
	e = k.lege(1)
	pruef(bool(e.voll) and k.sauber() and k.teile == [5, 5] and k.wie_gewuenscht(), "Zwei Fünfer machen den Korb sauber voll")
	pruef(k.lege(2).is_empty(), "In einen vollen Korb fällt nichts mehr")
	k = Probe.Korb.new(1, 5)
	k.aeste.assign([4, 4, 5, 1, 2, 3])
	k.lege(0)
	k.lege(1)
	e = k.lege(2)
	pruef(int(e.rein) == 2 and int(e.daneben) == 3 and bool(e.voll) and not k.sauber() and k.daneben == 3 and not k.wie_gewuenscht(), "Was nicht passt, kullert daneben")

func _wippe() -> void:
	var w := Probe.Wippe.new()
	w.links = 7
	w.vorrat = 9
	pruef(w.soll() == 7 and w.kippt() == -1 and w.reicht(), "Leere Wippe: Die Ware ist schwerer")
	pruef(w.lege(5) and w.lege(2) and w.gleich() and w.kippt() == 0 and w.flink() and w.fertig(), "5 + 2 hält 7 im Gleichgewicht, mit so wenigen Stücken wie möglich")
	pruef(w.lege(2) and w.kippt() == 1 and not w.gleich(), "Zu viel: Die Äpfel sind schwerer")
	pruef(not w.lege(1), "Mehr als im Lager liegt, kann man nicht auflegen")
	w.nimm(2)
	w.nimm(0)
	pruef(w.liegt() == 2 and w.lege(1) and w.lege(2) and w.lege(2) and w.gleich() and not w.flink(), "2 + 1 + 2 + 2 geht auch, ist aber nicht flink")
	w.mit_l = 1
	pruef(w.soll() == 8 and not w.gleich(), "Fährt Naschi beim Händler mit, braucht es einen Apfel mehr")
	w.mit_r = 1
	pruef(w.soll() == 7 and w.gleich(), "Sitzt auf jeder Seite ein Zwilling, hebt sich das auf")
	for n: Array in [[1, 1], [4, 2], [7, 2], [9, 3], [10, 1], [12, 2], [16, 3], [19, 4]]:
		pruef(Probe.Wippe.wenigste(n[0]) == n[1] and Probe.Wippe.wenigste_mit(n[0], [1, 2, 5, 10]) == n[1], "Wenigste Stücke für %d" % n[0])
	pruef(Probe.Wippe.wenigste_mit(6, [2, 5, 10]) == 3 and Probe.Wippe.wenigste_mit(3, [2, 5]) == 99 and Probe.Wippe.wenigste_mit(11, [2, 5]) == 4, "Wenigste Stücke mit wenigen Sorten")

func _tisch() -> void:
	var t := Probe.Tisch.new()
	t.setze(["mimi", "momo"], 4)
	pruef(not t.bereit() and not t.zufrieden(0), "Leere Teller: niemand zufrieden")
	pruef(t.bewege(-1, 0) and t.bewege(-1, 0) and t.bewege(-1, 0) and t.bewege(-1, 1) and t.schale == 0, "Äpfel aus der Schale verteilen")
	pruef(t.bereit() and t.zufrieden(0) and not t.zufrieden(1) and not t.alle_zufrieden(), "3 und 1: Wer weniger hat, ist nicht zufrieden")
	pruef(t.bewege(0, 1) and t.alle_zufrieden() and t.teller == [2, 2], "Von Teller zu Teller: 2 und 2 ist gerecht")
	pruef(not t.bewege(-1, 0) and not t.bewege(0, 0) and not t.bewege(5, 0), "Unmögliche Griffe gehen nicht")
	t = Probe.Tisch.new()
	t.setze(["mimi", "momo"], 5)
	t.bewege(-1, 0)
	t.bewege(-1, 1)
	pruef(t.bereit() and not t.alle_zufrieden(), "1 und 1 bei drei Äpfeln in der Schale: Da geht noch eine Runde")
	t.bewege(-1, 0)
	t.bewege(-1, 1)
	pruef(t.alle_zufrieden() and t.schale == 1, "2 und 2, einer bleibt in der Schale")
	t = Probe.Tisch.new()
	t.setze(["mimi", "momo", "naschi"], 6)
	pruef(t.nasche() == 2 and t.teller == [0, 0, 1] and t.schale == 5, "Naschi nimmt sich einen")
	t = Probe.Tisch.new()
	t.setze(["mimi", "momo", "naschi"], 9, [3, 3, 2])
	for i in 3:
		t.bewege(-1, 0)
		t.bewege(-1, 1)
	t.bewege(-1, 2)
	pruef(t.bereit() and not t.alle_zufrieden(), "Naschi will zwei und hat erst einen")
	t.bewege(-1, 2)
	pruef(t.alle_zufrieden() and t.schale == 1, "Alle haben, was sie wollen, einer bleibt in der Schale")

## Jede Aufgabe jeder Leiter muss sich lösen lassen, und zwar so, wie sie es verlangt
func _leitern() -> void:
	var arten := {}
	for spiel in Aufgaben.SPIELE:
		var l := Aufgaben.leiter(spiel)
		pruef(l.size() >= 20, "%s: nur %d Aufgaben" % [spiel, l.size()])
		var gesehen := {}
		for nr in l.size():
			var a: Dictionary = l[nr]
			# keine Aufgabe zweimal auf derselben Leiter (der Satz allein zählt nicht als Unterschied)
			var ohne := a.duplicate()
			ohne.erase("satz")
			var kern := JSON.stringify(ohne)
			pruef(not gesehen.has(kern), "%s %d ist dieselbe Aufgabe wie %d" % [spiel, nr, int(gesehen.get(kern, -1))])
			gesehen[kern] = nr
			# Durchzählen: Keine falsche Karte zeigt eine Zahl, die schon in der Reihe steht
			if a.has("folge") and a.has("karten"):
				for karte: int in a.karten:
					var i := (a.folge as Array).find(karte)
					pruef(i < 0 or (a.offen as Array).has(i), "%s %d: Karte %d steht schon in der Reihe" % [spiel, nr, karte])
			arten["%s/%s" % [spiel, a.art]] = true
			pruef(str(a.get("satz", "")) != "" and str(a.satz).length() <= 62, "%s %d: Satz fehlt oder ist zu lang (%s)" % [spiel, nr, a.get("satz", "")])
			pruef(_loese(spiel, a, 100 + nr), "%s %d (%s) lässt sich nicht lösen: %s" % [spiel, nr, a.art, a])
	pruef(Aufgaben.zahl() >= 300, "Nur %d Aufgaben" % Aufgaben.zahl())
	print("Leitern: %d Aufgaben in %d Arten, %d Spielzeuge" % [Aufgaben.zahl(), arten.size(), Aufgaben.SPIELE.size()])
	pruef(Aufgaben.hole("korb", 1000).has("satz") and Aufgaben.hole("weg", Aufgaben.leiter("weg").size()).has("saat"), "Nach dem Ende der Leiter geht es weiter")

## Löst eine Aufgabe mit den Tipps der Regeln. p: Probe, bei der das Ergebnis gemeldet wird (sonst nur prüfen)
func _loese(spiel: String, a: Dictionary, saat: int, p: Probe = null, patzer := false) -> bool:
	match spiel:
		"korb":
			var k := Probe.Korb.new(1, saat)
			k.stelle(a)
			for korb in (1 if p else 12):
				var griffe := 0
				while not k.voll() and griffe < 60:
					griffe += 1
					k.tick(2.0)
					var i := k.tipp()
					if patzer and korb == 0 and griffe == 1:
						i = 0
						for q in Probe.Korb.PLAETZE:
							if k.aeste[q] > k.aeste[i]: i = q
					if i < 0:
						# nichts passt gerade: warten, bis etwas nachwächst, oder der Baum tauscht
						k._sichere()
						continue
					k.lege(i)
				if not k.voll(): return false
				if p: return p.korb_voll(k)
				if not k.wie_gewuenscht(): return false
				var summe := 0
				for t in k.teile: summe += t
				if summe != 10: return false
				k.neuer_korb()
			return true
		"wippe":
			var w := Probe.wiegen(a) if not p else p.wippe_spiel()
			if not w.frei: return false
			var rest := w.soll()
			var werte := w.erlaubt.duplicate()
			werte.sort()
			werte.reverse()
			while rest > 0:
				var gelegt := false
				for wert: int in werte:
					if wert <= rest and Probe.Wippe.wenigste_mit(rest - wert, w.erlaubt) + 1 == Probe.Wippe.wenigste_mit(rest, w.erlaubt):
						if patzer and rest == w.soll() and w.erlaubt.has(1) and not w.muss_flink and rest > 1: wert = 1
						if not w.lege(wert): return false
						rest -= wert
						gelegt = true
						break
				if not gelegt: return false
			if not w.fertig(): return false
			return p.gewogen(w) if p else true
		"tisch":
			var t: Probe.Tisch
			var bau: Dorf.Bau = null
			if p:
				bau = p.haeuser().back()
				t = p.tisch_spiel(bau)
				if not t or t.gaeste.size() != int(a.gaeste): return false
			else:
				t = Probe.Tisch.new()
				t.setze(["mimi", "momo", "tueftel", "naschi"].slice(0, int(a.gaeste)), int(a.aepfel), a.get("will", []))
			t.nasche()
			var n := t.gaeste.size()
			for i in n:
				while t.will[i] > 0 and t.teller[i] < t.will[i] and t.schale > 0: t.bewege(-1, i)
			var gleiche: Array[int] = []
			for i in n:
				if t.will[i] == 0: gleiche.append(i)
			# reihum, immer an den, der am wenigsten hat, solange es für eine ganze Runde reicht
			while not gleiche.is_empty():
				var tief := gleiche[0]
				var hoch := gleiche[0]
				for i in gleiche:
					if t.teller[i] < t.teller[tief]: tief = i
					if t.teller[i] > t.teller[hoch]: hoch = i
				if t.teller[tief] == t.teller[hoch] and t.schale < gleiche.size(): break
				if t.schale == 0: break
				t.bewege(-1, tief)
			if not t.bereit() or not t.alle_zufrieden(): return false
			return p.gegessen(t, bau) if p else true
		"muster":
			var m := Regeln.Muster.aus(a)
			if patzer: m.setze((m.tipp() + 1) % 4)
			var griffe := 0
			while not m.fertig() and griffe < 40:
				griffe += 1
				if not m.setze(m.tipp()): return false
			return _fertig(spiel, m, m.fertig(), p)
		"bruecke":
			var b := Regeln.Bruecke.aus(a)
			if patzer: b.lege(b.erlaubt.back())
			if patzer and b.tipp() == 0: b.nimm()
			var l := b.rest_loesung()
			if l.is_empty(): return false
			for n in l:
				if b.lege(n) == "nein": return false
			return _fertig(spiel, b, b.wie_gewuenscht(), p)
		"huepfen":
			var h := Regeln.Huepfen.aus(a)
			var l := h.kuerzester()
			if l.is_empty() or l.size() > 12: return false
			for d in l:
				var erg := h.springe(d)
				if erg == "nein" or erg == "platsch": return false
			return _fertig(spiel, h, h.wie_gewuenscht(), p)
		"reihe":
			if a.has("folge"):
				var f := Regeln.Folge.aus(a)
				if patzer:
					for karte in f.karten:
						if karte != f.tipp():
							f.setze(karte)
							break
				while not f.fertig():
					if not f.setze(f.tipp()): return false
				return _fertig(spiel, f, f.karten.size() >= 1, p)
			var r := Regeln.Reihe.aus(a)
			if r.sortiert(): return false
			var griffe := 0
			while not r.sortiert() and griffe < 20:
				griffe += 1
				var t := r.tipp()
				r.tausche(t[0], t[1])
			return _fertig(spiel, r, r.sortiert(), p)
		"weg":
			var w := Regeln.Weg.aus(a)
			if not w: return false
			if patzer:
				w.fuege(3)
				w.fuege(3)
				w.fuege(3)
				w.fuege(3)
				w.fuege(3)
				if w.spur().bumm < 0 and w.geschafft(): return false
				w.befehle.clear()
			for r in w.kuerzester(): w.fuege(r)
			return _fertig(spiel, w, w.wie_gewuenscht(), p)
		"spiegel":
			var s := Regeln.Spiegel.aus(a)
			if patzer and not s.vorlage.has(Vector2i(0, 0)): s.tippe(Vector2i(0, 0), 1)
			var griffe := 0
			while not s.fertig() and griffe < 60:
				griffe += 1
				var t := s.tipp()
				s.tippe(t[0], maxi(1, int(t[1])))
			return _fertig(spiel, s, s.fertig() and s.vorlage.size() == int(a.zahl), p)
		"rutsche":
			var u := Regeln.Rutsche.aus(a)
			if patzer and not u.kipp and u.hoechstens == 0: u.rolle()
			var griffe := 0
			while not u.fertig() and griffe < 80:
				griffe += 1
				var t := u.tipp()
				if t >= 0: u.tippe(t)
				else: u.rolle()
			if not patzer and u.pannen > 0: return false
			return _fertig(spiel, u, u.wie_gewuenscht(), p)
		"sortieren":
			var s := Regeln.Sortieren.aus(a)
			var griffe := 0
			if s.nach == "fremd":
				if s.runden.size() != s.fremd.size(): return false
				while not s.fertig() and griffe < 20:
					griffe += 1
					if patzer and griffe == 1: s.waehle((s.tipp() + 1) % s.runde().size())
					if not s.waehle(s.tipp()): return false
					s.weiter()
			else:
				if s.faecher.size() < 2: return false
				if patzer: s.lege((s.richtig() + 1) % s.faecher.size())
				while not s.fertig() and griffe < 40:
					griffe += 1
					if not s.lege(s.richtig()): return false
			return _fertig(spiel, s, s.fertig(), p)
		"paare":
			var q := Regeln.Paare.aus(a)
			if not q.eindeutig(): return false
			var griffe := 0
			while not q.fertig() and griffe < 80:
				griffe += 1
				var erg := q.decke_auf(q.tipp())
				if erg == "nein": return false
				if erg == "kein": q.zu()
			return _fertig(spiel, q, q.fertig(), p)
		"tuerme":
			var t := Regeln.Tuerme.aus(a)
			if t.fertig(): return false
			var griffe := 0
			while not t.fertig() and griffe < 80:
				griffe += 1
				var g := t.tipp()
				if g.is_empty(): return false
				if g[1] > 0:
					if not t.setze(g[0]): return false
				elif not t.nimm(g[0]): return false
			return _fertig(spiel, t, t.fertig(), p)
		"uhr":
			var u := Regeln.Uhr.aus(a)
			if u.stimmt(): return false
			if u.ziel % 2 == 1 and not u.halb: return false
			if patzer: u.laeute()
			var d := u.tipp()
			# so wie ein Kind: Stunden einzeln weiterdrehen, die halbe zuletzt
			while absi(d) >= 2:
				u.drehe(2 * signi(d))
				d = u.tipp()
			if d != 0: u.drehe(d)
			if not u.laeute(): return false
			return _fertig(spiel, u, u.stimmt(), p)
		"angeln":
			var g := Regeln.Angeln.aus(a)
			if g.fertig(): return false
			var griffe := 0
			if patzer:
				for i in g.fische.size():
					if not g.passt(i):
						g.fange(i)
						break
			while not g.fertig() and griffe < 30:
				griffe += 1
				if not g.fange(g.tipp()): return false
			return _fertig(spiel, g, g.fertig(), p)
		"kasten":
			var k := Regeln.Kasten.aus(a)
			if k.fertig() or not k.ohne_raten(): return false
			var griffe := 0
			if patzer:
				var t := k.tipp()
				k.setze(t[0], (t[1] + 1) % k.n)
			while not k.fertig() and griffe < 40:
				griffe += 1
				var t := k.tipp()
				if k.setze(t[0], t[1]) != "passt": return false
			return _fertig(spiel, k, k.fertig(), p)
		"blick":
			var k := Regeln.Blick.aus(a)
			while not k.fertig():
				var i := k.tipp()
				if i < 0: return false
				# genau eine Antwort (oder ein Paar) ist richtig
				var richtige := 0
				for q in k.schalen().size():
					if k.passt(q): richtige += 1
				if richtige != (2 if k.frage == "gleich" else 1): return false
				if patzer and k.nr == 0: k.waehle((i + 1) % k.schalen().size())
				if not k.waehle(i): return false
				k.weiter()
			return _fertig(spiel, k, true, p)
	return false

func _fertig(spiel: String, regel: Variant, gut: bool, p: Probe) -> bool:
	if not p: return gut
	return p.abschluss(spiel, regel) and gut

## Der Probespieler: erfüllt Wünsche, stellt Geschenke auf, tauscht, pustet Wolken weg, bis zum Fest und noch eine Weile
func _spiele(saat: int, sauber: bool) -> void:
	var d := Dorf.new(saat)
	var p := Probe.new(d, saat)
	pruef(d.pidis.size() == 2 and not Daten.ESSEN and p.markt() != null and p.schluessel(d.pidis[1]) == "naschi", "Landung: zwei Pidis, Händlerplatz steht")
	pruef(d.vorrat("apfel") == 0 and p.wuensche.is_empty() and p.spiele_da() == ["korb"], "Am Anfang ist das Lager leer, es gibt nur den Korb")
	var zeit := 0.0
	var fest_bei := -1.0
	var folge: Array[String] = []        # Spielzeuge in der Reihenfolge der Wünsche
	var naechste := 0.0
	var gespeichert := false
	var taten := 0
	while zeit < 4000 and (fest_bei < 0 or zeit < fest_bei + 900):
		d.tick(.1)
		p.tick(.1)
		zeit += .1
		for e in p.ereignisse:
			if str(e.art) == "fest": fest_bei = zeit
			if str(e.art) == "wunsch" and str(e.wunsch.art) == "spiel": folge.append(str(e.wunsch.spiel))
		p.ereignisse.clear()
		d.ereignisse.clear()
		if zeit < naechste: continue
		naechste = zeit + 4.0
		while not p.pakete.is_empty():
			var typ := p.pakete[0]
			var b := d.baue_fertig(typ, _platz(d, typ))
			pruef(b != null, "Kein Platz für %s" % typ)
			if not b: break
			p.aufgestellt(b)
		if p.wuensche.is_empty(): continue
		var w: Dictionary = p.wuensche[taten % p.wuensche.size()]
		taten += 1
		match str(w.art):
			"spiel":
				var patzer := not sauber and taten % 3 == 0
				var gut := _loese(str(w.spiel), p.aufgabe(str(w.spiel)), saat * 100 + taten, p, patzer)
				# ein Patzer am Korb kostet nur den einen Korb: Der nächste Versuch gelingt
				if not gut and str(w.spiel) == "korb": gut = _loese("korb", p.aufgabe("korb"), saat * 100 + taten + 7, p)
				pruef(gut, "Saat %d: %s Aufgabe %d nicht geschafft: %s" % [saat, w.spiel, int(p.stufen.get(str(w.spiel), 0)), p.aufgabe(str(w.spiel))])
			"tausch":
				if not _tausche(p, d): _loese("korb", p.aufgabe("korb"), saat * 100 + taten, p)
			"wolke":
				var weg := false
				for z in range(1, Dorf.ZONEN + 1):
					if not weg and d.kann_entdecken(z): weg = d.entdecke(z)
				if not weg: _loese("korb", p.aufgabe("korb"), saat * 100 + taten, p)
			"lernen": _loese("korb", p.aufgabe("korb"), saat * 100 + taten, p)
		if fest_bei > 0 and not gespeichert:
			gespeichert = true
			_schreibe(p, d, "fest%d" % saat)
		if p.erfuellt == 3 and saat == 1: _schreibe(p, d, "drei")
		if saat == 1 and p.geschenkt == 4 and p.pakete.is_empty(): _schreibe(p, d, "vier_orte")
	if saat == 1: _schreibe(p, d, "ende")
	pruef(fest_bei > 0, "Saat %d: Das Fest kam nicht (Herzen %d, erfüllt %d)" % [saat, p.herzen, p.erfuellt])
	pruef(p.geschenkt == Probe.ORTE.size() and p.spiele_da().size() == Aufgaben.SPIELE.size(), "Saat %d: Nur diese Spielzeuge sind da: %s" % [saat, p.spiele_da()])
	for spiel in Aufgaben.SPIELE: pruef(int(p.gemacht.get(spiel, 0)) >= 3, "Saat %d: %s nur %d mal gespielt" % [saat, spiel, int(p.gemacht.get(spiel, 0))])
	# Abwechslung: nie zweimal hintereinander dasselbe Spielzeug gewünscht, sobald es drei gibt
	var doppelt := 0
	for i in range(4, folge.size()):
		if folge[i] == folge[i - 1]: doppelt += 1
	pruef(doppelt == 0, "Saat %d: %d mal dasselbe Spielzeug zweimal hintereinander gewünscht: %s" % [saat, doppelt, folge])
	pruef(bool(p.gelernt.sammler.fertig) and d.zahl_bauten("sammler") > 0, "Saat %d: Die Sammelhütte hat es nicht gelernt" % saat)
	pruef(p.pidi_von("mimi") != null and p.pidi_von("momo") != null and p.pidi_von("mimi").heim == p.pidi_von("momo").heim, "Saat %d: Die Zwillinge wohnen zusammen" % saat)
	var seitenarten := {}
	for s in p.seiten: seitenarten[str(s.art)] = true
	pruef(seitenarten.size() >= 7, "Saat %d: Im Buch stehen nur diese Arten von Seiten: %s" % [saat, seitenarten.keys()])
	print("Saat %d (%s): Fest nach %d s, %d Herzen, %d Wünsche, %d Aufgaben (%d glatt), %d Seiten, %d Pidis, %d Äpfel, gespielt: %s" % [saat, "sauber" if sauber else "mit Patzern", int(fest_bei), p.herzen, p.erfuellt,
		int(p.statistik.aufgaben), int(p.statistik.glatt), p.seiten.size(), d.pidis.size(), d.vorrat("apfel"), p.gemacht])
	# Speichern und Laden
	var n := Probe.laden(JSON.parse_string(JSON.stringify(p.sichern())), Dorf.laden(JSON.parse_string(JSON.stringify(d.sichern()))))
	pruef(Daten.planet == 0 and n.herzen == p.herzen and n.seiten.size() == p.seiten.size() and n.figur.size() == p.figur.size() and n.dorf.pidis.size() == d.pidis.size(), "Saat %d: Laden stellt Herzen, Seiten und Figuren wieder her" % saat)
	pruef(n.sterne("sammler") == p.sterne("sammler") and n.wuensche.size() == p.wuensche.size() and n.fest and n.markt() != null and n.dorf.zahl_alle("markt") == 1, "Saat %d: Laden stellt Gelerntes, Wünsche und den Händlerplatz wieder her" % saat)
	pruef(n.stufen == p.stufen and n.geschenkt == p.geschenkt and n.spiele_da() == p.spiele_da() and n.gemacht == p.gemacht, "Saat %d: Laden stellt die Leitern und Orte wieder her" % saat)
	for s in n.seiten: pruef(s.teile is Array and (Probe.schrift(s) != "" or str(s.art) in ["muster", "weg", "spiegel"]), "Seite nach dem Laden lesbar: %s" % s)
	for i in d.bauten.size():
		if d.ist_haus(d.bauten[i]): pruef(n.bewohner(n.dorf.bauten[i]) == p.bewohner(d.bauten[i]) and not p.bewohner(d.bauten[i]).has(""), "Saat %d: Nach dem Laden wohnen in Haus %d %s statt %s" % [saat, i, n.bewohner(n.dorf.bauten[i]), p.bewohner(d.bauten[i])])
	pruef(n.pidi_von("tueftel") != null and n.pidi_von("naschi") != null and n.pidi_von("mimi").heim == n.pidi_von("momo").heim, "Saat %d: Nach dem Laden sind die Figuren noch da" % saat)

func _platz(d: Dorf, typ: String) -> Vector2i:
	var c := d.kapsel.feld
	for r in range(2, Dorf.G):
		for y in range(-r, r + 1):
			for x in range(-r, r + 1):
				var f := c + Vector2i(x, y)
				if maxi(absi(x), absi(y)) == r and (x + y) % 2 == 0 and d.kann_bauen(typ, f) and not d.sperrt(typ, f): return f
	return c

func _tausche(p: Probe, d: Dorf) -> bool:
	if not p.haendler_da() or p.hat_wunsch("wippe"): return false
	var w := p.wippe_spiel()
	if w.frei or not w.reicht(): return false
	var rest := w.soll()
	for wert: int in [10, 5, 2, 1]:
		while rest >= wert:
			pruef(w.lege(wert), "Auflegen von %d geht nicht (Lager %d, liegt %d)" % [wert, w.vorrat, w.liegt()])
			rest -= wert
	var vorher := d.vorrat("apfel")
	pruef(p.getauscht(w) and d.vorrat("apfel") == vorher - w.liegt() and p.pakete.has(w.typ), "Tausch: Äpfel weg, Paket da")
	return true

func _schreibe(p: Probe, d: Dorf, name_: String) -> void:
	var ordner := OS.get_environment("PIDIS_STAND")
	if ordner == "": return
	var f := FileAccess.open("%s/probe_%s.json" % [ordner, name_], FileAccess.WRITE)
	if f: f.store_string(JSON.stringify({dorf = d.sichern(), probe = p.sichern()}))
