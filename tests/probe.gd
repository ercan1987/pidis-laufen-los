extends SceneTree
## Prüft die Regeln der Probe (scripts/probe.gd) ohne Fenster: die drei Spielzeuge einzeln, dann spielt ein Probespieler
## von der Landung bis zum Fest und weiter. Aufruf: godot --headless --path . -s tests/probe.gd
## PIDIS_STAND=/tmp/b davor schreibt Spielstände probe_stand….json für den Browser ("?probe=1").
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
	_spiele(1, true)
	_spiele(7, false)
	Daten.waehle(1)
	var d := Dorf.new()
	pruef(d.pidis.size() == 3 and Daten.ESSEN and Daten.KAPSELKISTE == 10 and Daten.GRENZE == 20, "Zurück auf Planet 1 gelten wieder seine Tabellen")
	print("FEHLER: %d" % fehler)
	quit(1 if fehler else 0)

func _korb() -> void:
	pruef(Probe.Korb.geht(10, [5, 5]) and Probe.Korb.geht(7, [4, 2, 1, 5]) and not Probe.Korb.geht(1, [2, 3, 5]) and Probe.Korb.geht(0, []), "Teilsummen")
	# Erster Korb: zwei Fünfer, sauber
	var k := Probe.Korb.new(0, 3)
	pruef(k.aeste[0] == 5 and k.aeste[1] == 5 and k.frei() == 10, "Am Anfang hängen zwei Fünfer vorn")
	var e := k.lege(0)
	pruef(int(e.rein) == 5 and int(e.daneben) == 0 and not bool(e.voll) and k.aeste[0] == 0, "Fünfer fällt ganz hinein")
	e = k.lege(1)
	pruef(bool(e.voll) and k.sauber() and k.teile == [5, 5], "Zwei Fünfer machen den Korb sauber voll")
	pruef(k.lege(2).is_empty(), "In einen vollen Korb fällt nichts mehr")
	# Überlaufen: Der Rest kullert daneben, der Korb ist trotzdem voll
	k = Probe.Korb.new(1, 5)
	k.aeste.assign([4, 4, 5, 1, 2, 3])
	k.lege(0)
	k.lege(1)
	e = k.lege(2)
	pruef(int(e.rein) == 2 and int(e.daneben) == 3 and bool(e.voll) and not k.sauber() and k.daneben == 3, "Was nicht passt, kullert daneben")
	# Über viele Körbe: Es gibt immer einen Weg, den Korb genau zu füllen, sobald alles nachgewachsen ist
	for stufe in 3:
		k = Probe.Korb.new(stufe, 11 + stufe)
		var saubere := 0
		for runde in 400:
			k.tick(2.0)
			pruef(Probe.Korb.geht(k.frei(), k.aeste), "Stufe %d, Korb mit %d frei: kein genauer Weg mit %s" % [stufe, k.frei(), k.aeste])
			var i := k.tipp()
			pruef(i >= 0, "Kein Tipp bei %d frei und %s" % [k.frei(), k.aeste])
			if i < 0: break
			if bool(k.lege(i).voll):
				pruef(k.sauber() and k.mulden == 10, "Mit den Tipps wird der Korb sauber voll")
				var summe := 0
				for t in k.teile: summe += t
				pruef(summe == 10, "Die Teile ergeben zehn: %s" % [k.teile])
				saubere += 1
				k.neuer_korb()
				pruef(k.stufe >= 2 or k.vor == 0, "Nur auf Stufe 2 liegt schon etwas im Korb")
		pruef(saubere > 80, "Stufe %d: nur %d Körbe in 400 Griffen" % [stufe, saubere])

func _wippe() -> void:
	var w := Probe.Wippe.new()
	w.links = 7
	w.vorrat = 9
	pruef(w.soll() == 7 and w.kippt() == -1 and w.reicht(), "Leere Wippe: Die Ware ist schwerer")
	pruef(w.lege(5) and w.lege(2) and w.gleich() and w.kippt() == 0 and w.flink(), "5 + 2 hält 7 im Gleichgewicht, mit so wenigen Stücken wie möglich")
	pruef(w.lege(2) and w.kippt() == 1 and not w.gleich(), "Zu viel: Die Äpfel sind schwerer")
	pruef(not w.lege(1), "Mehr als im Lager liegt, kann man nicht auflegen")
	w.nimm(2)
	w.nimm(0)
	pruef(w.liegt() == 2 and w.lege(1) and w.lege(2) and w.lege(2) and w.gleich() and not w.flink(), "2 + 1 + 2 + 2 geht auch, ist aber nicht flink")
	w.mit_l = 1
	pruef(w.soll() == 8 and not w.gleich(), "Fährt Naschi beim Händler mit, braucht es einen Apfel mehr")
	w.mit_r = 1
	pruef(w.soll() == 7 and w.gleich(), "Sitzt auf jeder Seite ein Zwilling, hebt sich das auf")
	for n: Array in [[1, 1], [4, 2], [7, 2], [9, 3], [10, 1], [12, 2], [16, 3], [19, 4]]: pruef(Probe.Wippe.wenigste(n[0]) == n[1], "Wenigste Stücke für %d" % n[0])

func _tisch() -> void:
	var t := Probe.Tisch.new()
	t.setze(["mimi", "momo"], 4)
	pruef(not t.bereit() and not t.zufrieden(0), "Leere Teller: niemand zufrieden")
	pruef(t.bewege(-1, 0) and t.bewege(-1, 0) and t.bewege(-1, 0) and t.bewege(-1, 1) and t.schale == 0, "Äpfel aus der Schale verteilen")
	pruef(t.bereit() and t.zufrieden(0) and not t.zufrieden(1) and not t.alle_zufrieden(), "3 und 1: Wer weniger hat, ist nicht zufrieden")
	pruef(t.bewege(0, 1) and t.alle_zufrieden() and t.teller == [2, 2], "Von Teller zu Teller: 2 und 2 ist gerecht")
	pruef(not t.bewege(-1, 0) and not t.bewege(0, 0) and not t.bewege(5, 0), "Unmögliche Griffe gehen nicht")
	# Naschi nimmt sich vorher einen
	t = Probe.Tisch.new()
	t.setze(["mimi", "momo", "naschi"], 6)
	pruef(t.nasche() == 2 and t.teller == [0, 0, 1] and t.schale == 5, "Naschi nimmt sich einen")
	for i in 2:
		t.bewege(-1, 0)
		t.bewege(-1, 1)
	t.bewege(-1, 2)
	pruef(t.alle_zufrieden() and t.schale == 0 and t.teller == [2, 2, 2], "Trotz Naschi: jeder zwei")
	# Bestimmte Wünsche
	t = Probe.Tisch.new()
	t.setze(["mimi", "momo", "naschi"], 9, [3, 3, 2])
	for i in 3:
		t.bewege(-1, 0)
		t.bewege(-1, 1)
	t.bewege(-1, 2)
	pruef(t.bereit() and not t.alle_zufrieden(), "Naschi will zwei und hat erst einen")
	t.bewege(-1, 2)
	pruef(t.alle_zufrieden() and t.schale == 1, "Alle haben, was sie wollen, einer bleibt in der Schale")

## Der Probespieler: füllt Körbe (sauber oder mit Überlauf), tauscht, stellt auf, deckt Tische, pustet Wolken weg
func _spiele(saat: int, sauber: bool) -> void:
	var d := Dorf.new(saat)
	var p := Probe.new(d, saat)
	pruef(d.pidis.size() == 2 and not Daten.ESSEN and p.markt() != null and p.schluessel(d.pidis[1]) == "naschi", "Landung: zwei Pidis, Händlerplatz steht")
	pruef(d.vorrat("apfel") == 0 and p.wuensche.is_empty(), "Am Anfang ist das Lager leer")
	var zeit := 0.0
	var fest_bei := -1.0
	var arten := {}
	var naechste := 0.0
	var gespeichert := false
	while zeit < 1500 and (fest_bei < 0 or zeit < fest_bei + 240):
		d.tick(.1)
		p.tick(.1)
		zeit += .1
		for e in p.ereignisse:
			if str(e.art) == "fest": fest_bei = zeit
			if str(e.art) == "wunsch": arten[str(e.wunsch.art)] = true
		p.ereignisse.clear()
		d.ereignisse.clear()
		if zeit < naechste: continue
		naechste = zeit + 4.0
		# Pakete aufstellen
		while not p.pakete.is_empty():
			var typ := p.pakete[0]
			var b := d.baue_fertig(typ, _platz(d, typ))
			pruef(b != null, "Kein Platz für %s" % typ)
			if not b: break
			p.aufgestellt(b)
		var getan := false
		for w: Dictionary in p.wuensche.duplicate():
			if getan: break
			match str(w.art):
				"korb", "lernen", "seiten":
					if str(w.art) == "lernen" and str(w.typ) == "haus": getan = _iss(p, d, d.kapsel, sauber)
					else: getan = _fuelle(p, sauber)
				"tausch", "zwei": getan = _tausche(p, d, sauber)
				"essen":
					for b in d.bauten:
						if b.id == int(w.bau): getan = _iss(p, d, b, sauber)
				"wolke":
					for z in range(1, Dorf.ZONEN + 1):
						if not getan and d.kann_entdecken(z):
							d.entdecke(z)
							getan = true
		# Nichts ging (zu wenig Äpfel): Körbe füllen
		if not getan: _fuelle(p, sauber)
		if fest_bei > 0 and not gespeichert:
			gespeichert = true
			_schreibe(p, d, "fest%d" % saat)
		if p.erfuellt == 3 and saat == 1: _schreibe(p, d, "drei")
	pruef(fest_bei > 0, "Saat %d: Das Fest kam nicht in 25 Minuten (Herzen %d, erfüllt %d)" % [saat, p.herzen, p.erfuellt])
	pruef(arten.size() >= 7, "Saat %d: Nur diese Wunscharten kamen vor: %s" % [saat, arten.keys()])
	pruef(bool(p.gelernt.sammler.fertig), "Saat %d: Die Sammelhütte hat es nicht gelernt" % saat)
	pruef(p.sterne("sammler") >= 1 and (not sauber or p.sterne("sammler") == 3), "Saat %d: Sterne der Hütte %d" % [saat, p.sterne("sammler")])
	pruef(p.pidi_von("mimi") != null and p.pidi_von("momo") != null and p.pidi_von("mimi").heim == p.pidi_von("momo").heim, "Saat %d: Die Zwillinge wohnen zusammen" % saat)
	pruef(not p.seiten.is_empty() or not sauber, "Saat %d: Keine Seite im Buch" % saat)
	var hat_arbeiter := false
	for b in d.bauten:
		if d.ist_sammler(b) and b.an: hat_arbeiter = true
	pruef(hat_arbeiter, "Saat %d: Die gelernte Hütte arbeitet nicht" % saat)
	print("Saat %d (%s): Fest nach %d s, %d Herzen, %d Wünsche, %d Körbe (%d sauber), %d Tausch, %d Essen, %d Seiten, %d Pidis, %d Äpfel, Igel %d" % [saat, "sauber" if sauber else "mit Pannen", int(fest_bei), p.herzen, p.erfuellt,
		int(p.statistik.koerbe), int(p.statistik.sauber), int(p.statistik.tausch), int(p.statistik.mahl), p.seiten.size(), d.pidis.size(), d.vorrat("apfel"), p.igel])
	# Speichern und Laden
	var n := Probe.laden(JSON.parse_string(JSON.stringify(p.sichern())), Dorf.laden(JSON.parse_string(JSON.stringify(d.sichern()))))
	pruef(Daten.planet == 0 and n.herzen == p.herzen and n.seiten.size() == p.seiten.size() and n.figur.size() == p.figur.size() and n.dorf.pidis.size() == d.pidis.size(), "Saat %d: Laden stellt Herzen, Seiten und Figuren wieder her" % saat)
	pruef(n.sterne("sammler") == p.sterne("sammler") and n.wuensche.size() == p.wuensche.size() and n.fest and n.markt() != null and n.dorf.zahl_alle("markt") == 1, "Saat %d: Laden stellt Gelerntes, Wünsche und den Händlerplatz wieder her" % saat)
	for s in n.seiten: pruef(s.teile is Array and Probe.schrift(s).contains("="), "Seite nach dem Laden lesbar")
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

func _fuelle(p: Probe, sauber: bool) -> bool:
	var k := p.korb_spiel(p.zufall.randi())
	for griff in 40:
		k.tick(2.0)
		var i := k.tipp()
		if not sauber:
			# mit Pannen: immer den größten Ast
			i = 0
			for a in Probe.Korb.PLAETZE:
				if k.aeste[a] > k.aeste[i]: i = a
		if bool(k.lege(i).get("voll", false)):
			p.korb_voll(k)
			return true
	pruef(false, "Korb wurde nicht voll")
	return false

func _tausche(p: Probe, d: Dorf, flink: bool) -> bool:
	if not p.haendler_da(): return false
	var w := p.wippe_spiel()
	if not w.reicht(): return false
	var rest := w.soll()
	for wert: int in ([10, 5, 2, 1] if flink else [1]):
		while rest >= wert:
			pruef(w.lege(wert), "Auflegen von %d geht nicht (Lager %d, liegt %d)" % [wert, w.vorrat, w.liegt()])
			rest -= wert
	pruef(w.gleich(), "Wippe nicht im Gleichgewicht")
	var vorher := d.vorrat("apfel")
	pruef(p.getauscht(w) and d.vorrat("apfel") == vorher - w.liegt() and p.pakete.has(w.typ), "Tausch: Äpfel weg, Paket da")
	return true

func _iss(p: Probe, d: Dorf, b: Dorf.Bau, gerecht: bool) -> bool:
	var vorher := d.vorrat("apfel")
	var t := p.tisch_spiel(b)
	if not t: return false
	pruef(d.vorrat("apfel") == vorher - t.schale, "Die Äpfel für den Tisch kommen aus dem Lager")
	t.nasche()
	if gerecht:
		# gerecht: erst die Wünsche, dann reihum, solange es für alle reicht
		for i in t.gaeste.size():
			while t.will[i] > 0 and t.teller[i] < t.will[i] and t.schale > 0: t.bewege(-1, i)
		var weiter := true
		while weiter:
			weiter = false
			var tief := 99
			for i in t.gaeste.size():
				if t.will[i] == 0: tief = mini(tief, t.teller[i])
			for i in t.gaeste.size():
				if t.will[i] == 0 and t.teller[i] == tief and t.schale > 0:
					var fehlen := 0
					for k in t.gaeste.size():
						if t.will[k] == 0 and t.teller[k] == tief: fehlen += 1
					if t.schale >= fehlen:
						t.bewege(-1, i)
						weiter = true
		pruef(t.alle_zufrieden(), "Gerecht gedeckt, aber nicht alle zufrieden: %s wollen %s, Schale %d" % [t.teller, t.will, t.schale])
	else:
		# mit Pannen: alles auf den ersten Teller, je einen auf die anderen
		for i in range(1, t.gaeste.size()):
			if t.teller[i] == 0: t.bewege(-1, i)
		while t.schale > 0: t.bewege(-1, 0)
	pruef(t.bereit(), "Tisch nicht bereit: %s" % [t.teller])
	var auf_tellern := 0
	for n in t.teller: auf_tellern += n
	p.gegessen(t, b)
	pruef(d.vorrat("apfel") == vorher - auf_tellern, "Nach dem Essen fehlen genau die gegessenen Äpfel")
	return true

func _schreibe(p: Probe, d: Dorf, name_: String) -> void:
	var ordner := OS.get_environment("PIDIS_STAND")
	if ordner == "": return
	var f := FileAccess.open("%s/probe_%s.json" % [ordner, name_], FileAccess.WRITE)
	if f: f.store_string(JSON.stringify({dorf = d.sichern(), probe = p.sichern()}))
