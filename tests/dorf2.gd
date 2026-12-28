extends SceneTree
## Spielt Planet 2 „Krümel“ ohne Fenster von der Landung bis zum Raketenstart durch und prüft die neuen Regeln:
## Backbleche (Reihen mal Spalten), Laden mit Kasse und Wechselgeld, Uhr, Hunderterregal, Taler in den Baukosten.
## Aufruf: godot --headless --path . -s tests/dorf2.gd
var fehler := 0

func pruef(ok: bool, text: String) -> void:
	if ok: return
	fehler += 1
	print("FEHLER ", text)

func _init() -> void:
	Daten.waehle(2)
	_regeln()
	_spiele(1)
	_spiele(45)
	Daten.waehle(1)
	print("FEHLER: %d" % fehler)
	quit(1 if fehler else 0)

func _regeln() -> void:
	pruef(Daten.planet == 2 and Daten.GRENZE == 100 and Daten.TRAGEN == 10 and Daten.FRUCHT == ["keks"], "Tabellen von Planet 2 gewählt")
	# Jede Zahl bleibt im Zahlenraum bis 100
	for typ: String in Daten.BAUTEN:
		var D: Dictionary = Daten.BAUTEN[typ]
		var alle: Array = [D.kosten] + D.get("stufen", []) + ([D.tank] if D.has("tank") else [])
		for k: Dictionary in alle:
			for d: String in k: pruef(int(k[d]) >= 1 and int(k[d]) <= 100 and (d == "taler" or Daten.DINGE.has(d)), "Kosten von %s: %d %s" % [typ, int(k[d]), d])
	for w: Dictionary in Daten.WUENSCHE + Daten.TUEFTELN: pruef(int(w.get("zahl", 1)) <= 100, "Wunsch über 100: %s" % w.text)
	# Jedes Gebäude der Geschichte wird irgendwann freigeschaltet, jede Sorte hat einen Namen
	var frei := {}
	for w: Dictionary in Daten.WUENSCHE:
		for t: String in w.get("frei", []): frei[t] = true
	for typ: String in Daten.MENUE: pruef(frei.has(typ), "%s wird nie freigeschaltet" % typ)
	for d in Daten.DINGE: pruef(Daten.DING_NAME.has(d), "Name fehlt: %s" % d)
	var d := Dorf.new()
	var c := d.kapsel.feld
	pruef(d.pidis.size() == 3 and d.vorrat("keks") == 12 and d.vorrat("waffel") == 8, "Start: 3 Pidis, 12 Kekse, 8 Waffeln")
	# Uhr: 7 Uhr am Morgen, 13 Uhr zur Tagesmitte, der Laden hat von 9 bis 17 Uhr offen
	pruef(is_equal_approx(d.stunde(), 7.0) and not d.laden_offen(), "Der Tag beginnt um 7 Uhr, der Laden ist zu")
	d.tagzeit = Daten.TAG / 2
	pruef(is_equal_approx(d.stunde(), 13.0) and d.laden_offen(), "Tagesmitte ist 13 Uhr, der Laden ist offen")
	d.tagzeit = Daten.TAG * 10.5 / 12
	pruef(is_equal_approx(d.stunde(), 17.5) and not d.laden_offen(), "Um halb 6 ist der Laden zu")
	d.tagzeit = 0
	# Backbleche: Die Malaufgabe ist das Blech
	var back := Dorf.Bau.new()
	back.typ = "back"
	var soll := [[2, 5, 10], [3, 4, 12], [4, 6, 24]]
	for i in 3:
		back.blech = i
		var R := d.rezept(back)
		var t: Dictionary = (Daten.BAUTEN.back.bleche as Array)[i]
		pruef(int(t.reihen) == soll[i][0] and int(t.spalten) == soll[i][1] and int(R.raus.keks) == soll[i][2], "Blech %d: %d Reihen zu %d geben %d Kekse" % [i, int(t.reihen), int(t.spalten), int(R.raus.keks)])
	pruef(d.blech_frei(back, 0) and not d.blech_frei(back, 1) and not d.setze_blech(back, 1), "Am Anfang gibt es nur das Blech 2 mal 5")
	d.frei["blech2"] = true
	pruef(d.setze_blech(back, 1) and back.blech == 1, "Mit dem Wunsch kommt das Blech 3 mal 4")
	pruef(d.fasst(back) == 30, "In die Backstube passen 30 Kekse")
	# Laden: Preis ist Stück mal 2, gezahlt wird mit der kleinsten passenden Münze, der Rest kommt zurück
	var laden := Dorf.Bau.new()
	laden.typ = "laden"
	laden.fertig = true
	laden.arbeiter = Dorf.Pidi.new()
	for e: Array in [[1, 2, 2, 0], [2, 4, 5, 1], [3, 6, 10, 4], [4, 8, 10, 2], [5, 10, 10, 0]]:
		laden.rein = {keks = 10}
		d.taler = 0
		d.ereignisse.clear()
		var g := Dorf.Gast.new()
		g.will = e[0]
		g.laden = laden
		var ok := d._verkaufe(g)
		var v: Dictionary = d.ereignisse.back() if not d.ereignisse.is_empty() else {}
		pruef(ok and d.taler == e[1] and int(laden.rein.keks) == 10 - int(e[0]) and int(v.get("gezahlt", -1)) == e[2] and int(v.get("zurueck", -1)) == e[3], "%d Kekse kosten %d Taler, gezahlt %d, zurück %d (war: %s)" % [e[0], e[1], e[2], e[3], v])
		pruef(int(v.get("gezahlt", 0)) - int(v.get("preis", 0)) == int(v.get("zurueck", -1)) and int(v.get("zahl", 0)) * int(v.get("einzel", 0)) == int(v.get("preis", -1)), "Rechnung im Laden stimmt")
	# Nur 2 Kekse da: Der Gast bekommt 2. Keine da: kein Verkauf. Kasse voll: kein Verkauf
	laden.rein = {keks = 2}
	d.taler = 0
	var g2 := Dorf.Gast.new()
	g2.will = 5
	g2.laden = laden
	pruef(d._verkaufe(g2) and d.taler == 4 and int(laden.rein.keks) == 0, "Nur 2 Kekse da: 2 verkauft für 4 Taler")
	pruef(not d._verkaufe(g2) and d.taler == 4, "Keine Kekse: kein Verkauf")
	laden.rein = {keks = 10}
	d.taler = 99
	pruef(not d._verkaufe(g2) and d.taler == 99, "In die Kasse passen höchstens 100 Taler")
	d.taler = 96
	pruef(d._verkaufe(g2) and d.taler == 100, "Kasse fast voll: nur noch 2 Kekse für 4 Taler")
	# Taler in den Baukosten zahlt die Kasse von selbst, auch in Raten
	d = Dorf.new()
	d.wunsch = Daten.WUENSCHE.size() - 1
	d._schalte_frei()
	d.kapsel.lager = {waffel = 10}
	d.taler = 4
	var im := d.baue("imker", c + Vector2i(2, 2))
	d._zahle_bau()
	pruef(im != null and d.taler == 0 and int(im.geliefert.get("taler", 0)) == 4 and not d.material_da(im), "Imkerei: 4 von 10 Talern angezahlt")
	d.taler = 30
	d._zahle_bau()
	pruef(d.taler == 24 and int(im.geliefert.taler) == 10, "Imkerei: Rest bezahlt, 24 Taler bleiben")
	# Speichern und Laden behält Planet, Kasse und Blech
	d.taler = 37
	d.bleche_fertig = {1: 3}
	var b2 := d.baue("back", c + Vector2i(-3, 2))
	b2.blech = 1
	var text := JSON.stringify(d.sichern())
	Daten.waehle(1)
	var n := Dorf.laden(JSON.parse_string(text))
	var b3: Dorf.Bau
	for b in n.bauten:
		if b.typ == "back": b3 = b
	pruef(Daten.planet == 2 and n.taler == 37 and int(n.bleche_fertig.get(1, 0)) == 3 and b3 != null and b3.blech == 1, "Laden stellt Planet 2, 37 Taler und das Blech wieder her")

## Ganze Geschichte spielen. langsam = alle wie viele Sekunden der Probespieler etwas tut
func _spiele(langsam: int) -> void:
	var d := Dorf.new()
	var t := 0
	var letzter := 0
	var gaeste := 0
	print("--- Planet 2, eine Tat alle %d s. Vorkommen: %d" % [langsam, d.natur.size()])
	while t < 4 * 3600 and not d.gestartet:
		if t % langsam == 0: _bot(d)
		for i in 10:
			d.tick(.1)
			for e in d.ereignisse:
				if e.art == "gast": gaeste += 1
			d.ereignisse.clear()
		t += 1
		_pruefe(d, t)
		if d.wunsch != letzter:
			letzter = d.wunsch
			var ordner := OS.get_environment("PIDIS_STAND")
			if langsam == 1 and ordner != "" and letzter in [3, 12, 16, 19, 23, 30, 37]: FileAccess.open("%s/p2_stand%d.json" % [ordner, letzter], FileAccess.WRITE).store_string(JSON.stringify(d.sichern()))
			if langsam == 1: print("%5d s  Tag %2d  Wunsch %2d erfüllt  Pidis %2d (frei %d)  Gebäude %2d  Taler %3d  Kekse %3d  verkauft %3d" % [t, d.tag, d.wunsch, d.pidis.size(), d.freie_pidis(), d.bauten.size(), d.taler, d.vorrat("keks"), d.verkauft])
	pruef(d.gestartet, "Rakete gestartet (Tat alle %d s): hängt bei Wunsch %d „%s“ nach %d s. Pidis %d, Taler %d, Vorrat %s" % [langsam, d.wunsch, Daten.WUENSCHE[mini(d.wunsch, Daten.WUENSCHE.size() - 1)].text, t, d.pidis.size(), d.taler, _vorrat(d)])
	print("    fertig nach %d s (%d Tage), %d Gäste, %d Stück verkauft, %d Pidis, %d Gebäude" % [t, d.tag, gaeste, d.verkauft, d.pidis.size(), d.bauten.size()])

func _vorrat(d: Dorf) -> Dictionary:
	var v := {}
	for ding in Daten.DINGE: v[ding] = d.vorrat(ding)
	return v

## Regeln, die in jeder Sekunde gelten
func _pruefe(d: Dorf, t: int) -> void:
	pruef(d.taler >= 0 and d.taler <= int(P2.KASSE), "%d s: %d Taler in der Kasse" % [t, d.taler])
	pruef(d.stunde() >= 7.0 and d.stunde() < 19.01, "%d s: Uhr zeigt %.2f" % [t, d.stunde()])
	for ding in Daten.DINGE: pruef(d.vorrat(ding) <= Daten.GRENZE, "%d s: %d %s im Lager" % [t, d.vorrat(ding), ding])
	for b in d.bauten:
		for k: Dictionary in [b.lager, b.rein, b.geliefert, b.unterwegs, b.vergeben]:
			for ding: String in k: pruef(int(k[ding]) >= 0, "%d s: %s hat %d %s" % [t, b.typ, int(k[ding]), ding])
		if d.ist_werk(b): pruef(d.ware(b) <= d.fasst(b), "%d s: %s mit %d Stück, es passen %d" % [t, b.typ, d.ware(b), d.fasst(b)])
	pruef(d.pidis.size() <= Daten.PIDIS and d.gaeste.size() <= 12, "%d s: %d Pidis, %d Gäste" % [t, d.pidis.size(), d.gaeste.size()])

func _plaetze(d: Dorf) -> int:
	var n := 0
	for b in d.bauten:
		if d.ist_haus(b): n += d.plaetze(b)
	return n

func _sammelt(d: Dorf, ding: String) -> bool:
	for b in d.bauten:
		if not d.ist_sammler(b): continue
		for o in d.sammelbar(b):
			if Daten.NATUR[o.typ].gibt == ding: return true
	return false

func _hat(d: Dorf, typ: String) -> int: return d.zahl_alle(typ)

## Der Probespieler: erfüllt den Wunsch und hält das Dorf am Laufen wie ein Kind, das den Hinweisen folgt
func _bot(d: Dorf) -> void:
	if d.wunsch >= Daten.WUENSCHE.size(): return
	var w: Dictionary = Daten.WUENSCHE[d.wunsch]
	var c := d.kapsel.feld
	for o in d.natur.duplicate():
		if o.typ == "geschenk": d.oeffne(o)
	if d.wunsch >= 16:
		for z in range(1, Dorf.ZONEN + 1): d.entdecke(z)
	# Lagerplatz, Wohnraum, Nachschub
	if d.frei.has("regal") and (d.stau() or d.kisten_gesamt() - d.kisten_benutzt() < 2) and _hat(d, "regal") == d.zahl_bauten("regal"): _setze(d, "regal", c)
	if d.frei.has("haus") and d.freie_pidis() < 4 and _plaetze(d) <= d.pidis.size() and d.pidis.size() < Daten.PIDIS: _setze(d, "haus", c)
	if d.wunsch >= 14 and _hat(d, "ernte") < 2: _setze(d, "ernte", c)
	if d.wunsch >= 20 and _hat(d, "muehle") < 2: _setze(d, "muehle", c)
	if d.wunsch >= 24 and _hat(d, "back") < 2: _setze(d, "back", c)
	if d.wunsch >= 27 and _hat(d, "zuckerh") < 2: _setze(d, "zuckerh", c)
	# Das größte freie Blech nehmen, für das es die Zutaten gibt (Eier erst mit dem Hof)
	for b in d.bauten:
		if b.typ != "back" or not b.fertig: continue
		var ziel := 0
		if str(w.art) == "blech": ziel = int(w.blech)
		elif d.blech_frei(b, 2) and _sammelt(d, "ei"): ziel = 2
		elif d.blech_frei(b, 1): ziel = 1
		d.setze_blech(b, ziel)
	match str(w.art):
		"bau":
			if _hat(d, w.typ) < int(w.zahl): _setze(d, w.typ, c)
		"pidis":
			if _plaetze(d) < int(w.zahl): _setze(d, "haus", c)
		"weg":
			for i in range(1, 12):
				if d.wege.size() < int(w.zahl): d.baue("weg", c + Vector2i(i, 1))
		"stufe":
			for b in d.bauten:
				if b.typ != w.typ or b.stufe != int(w.stufe) - 1: continue
				if d.kann_ausbauen(b) == "schmuck":
					for n in [Vector2i(1, 1), Vector2i(-1, 1), Vector2i(1, -1), Vector2i(-1, -1), Vector2i(2, 0), Vector2i(0, 2)]:
						if d.baue("bank", b.feld + n): break
				d.baue_aus(b)
				break
		"sicht": d.entdecke(d.wolke_mit(w.ding))
		"start": d.starte()

## Sucht einen Bauplatz: Sammelhütten dort, wo am meisten zu holen ist, alles andere nah an der Kapsel, mit Abstand zu anderen Gebäuden
func _setze(d: Dorf, typ: String, um: Vector2i) -> void:
	if not d.frei.has(typ): return
	var gr := Daten.gross(typ)
	var sammelt: bool = Daten.BAUTEN[typ].has("sammelt")
	var bestes := Vector2i(-1, -1)
	var bw := -INF
	for y in Dorf.G:
		for x in Dorf.G:
			var f := Vector2i(x, y)
			if not d.kann_bauen(typ, f) or d.sperrt(typ, f): continue
			var eng := false
			for yy in range(-1, gr + 1):
				for xx in range(-1, gr + 1):
					if d.belegt.get(f + Vector2i(xx, yy)) is Dorf.Bau: eng = true
			if eng: continue
			var wert := -Vector2(f - um).length()
			if sammelt:
				# Vorkommen, die noch keine andere Hütte erreicht, zählen doppelt
				var n := 0.0
				for o in d.natur_in_reichweite(f, typ):
					if not d.erreichbar(o): continue
					var schon := false
					for b in d.bauten:
						if b.typ == typ and maxi(absi(o.feld.x - b.feld.x), absi(o.feld.y - b.feld.y)) <= 3: schon = true
					n += .5 if schon else 1.0
				if n == 0: continue
				wert += n * 4.0
			if wert > bw:
				bw = wert
				bestes = f
	if bestes.x >= 0: d.baue(typ, bestes)
