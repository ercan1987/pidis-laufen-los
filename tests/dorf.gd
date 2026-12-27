extends SceneTree
## Spielt Planet 1 ohne Fenster von der Landung bis zum Raketenstart durch und prüft die Regeln.
## Aufruf: godot --headless --path . -s tests/dorf.gd
var fehler := 0

func _init() -> void:
	_spiele(1)
	_spiele(60)
	_spiele(240)
	_regeln()
	for saat in 2: _wild(saat)
	print("FEHLER: %d" % fehler)
	quit(1 if fehler else 0)

## Ganze Geschichte spielen. langsam = alle wie viele Sekunden der Probespieler etwas tut (1 = sofort, 60 = trödelt)
func _spiele(langsam: int) -> void:
	var d := Dorf.new()
	var t := 0
	var letzter := 0
	var geladen := false
	print("--- Probespiel, eine Tat alle %d s. Land: %d Felder, Vorkommen: %d" % [langsam, d.land.count(1), d.natur.size()])
	while t < 6 * 3600 and not d.gestartet:
		if t % langsam == 0: _bot(d)
		for i in 10: d.tick(.1)
		t += 1
		_pruefe(d, t)
		if d.wunsch != letzter:
			letzter = d.wunsch
			# Spielstände für die Browserprüfung (tests/web.py)
			var ordner := OS.get_environment("PIDIS_STAND")
			if langsam == 1 and ordner != "" and letzter in [5, 12, 17, 23, 27, 29, 30]: FileAccess.open("%s/stand%d.json" % [ordner, letzter], FileAccess.WRITE).store_string(JSON.stringify(d.sichern()))
			if langsam == 1: print("%5d s  Wunsch %2d erfüllt  Pidis %2d (frei %d)  Gebäude %2d  Kisten %d/%d" % [t, d.wunsch, d.pidis.size(), d.freie_pidis(), d.bauten.size(), d.kisten_benutzt(), d.kisten_gesamt()])
		if d.wunsch == 15 and not geladen:
			# Speichern und Laden mitten im Spiel: Danach muss alles weiterlaufen
			geladen = true
			var vorher := [d.pidis.size(), d.bauten.size(), d.wege.size(), d.natur.size(), d.vorrat("apfel")]
			var text := JSON.stringify(d.sichern())
			d = Dorf.laden(JSON.parse_string(text))
			var nachher := [d.pidis.size(), d.bauten.size(), d.wege.size(), d.natur.size(), d.vorrat("apfel")]
			pruef(d != null and vorher.slice(0, 4) == nachher.slice(0, 4), "Laden: %s -> %s" % [vorher, nachher])
	d.ereignisse.clear()
	pruef(d.gestartet, "Rakete nicht gestartet nach %d s, hängt bei Wunsch %d: %s" % [t, d.wunsch + 1, Daten.WUENSCHE[mini(d.wunsch, 29)].text])
	print("Fertig nach %d min Spielzeit, %d Tagen, %d Pidis, %d Gebäuden, %d Sternen, Tüfteln %s" % [t / 60, d.tag, d.pidis.size(), d.bauten.size(), d.sterne, d.tuefteln])

func pruef(ok: bool, text: String) -> void:
	if ok: return
	fehler += 1
	print("FEHLER ", text)

## Was in jeder Sekunde gelten muss
func _pruefe(d: Dorf, t: int) -> void:
	for ding in Daten.DINGE:
		pruef(d.vorrat(ding) <= Dorf.GRENZE, "%d s: %d %s im Lager, mehr als 20" % [t, d.vorrat(ding), ding])
	for b in d.bauten:
		for q: Dictionary in [b.lager, b.rein, b.geliefert, b.unterwegs, b.vergeben]:
			for k: String in q: pruef(int(q[k]) >= 0, "%d s: %s hat %d %s" % [t, b.typ, q[k], k])
		for k: String in b.vergeben: pruef(int(b.vergeben[k]) <= int(b.lager.get(k, 0)), "%d s: %s verspricht mehr %s als da ist" % [t, b.typ, k])
		if d.ist_lager(b):
			var kisten := 0
			for k: String in b.lager: kisten += ceili(int(b.lager[k]) / 10.0)
			if b != d.kapsel: pruef(kisten <= int(Daten.BAUTEN[b.typ].kisten), "%d s: %s braucht %d Kisten" % [t, b.typ, kisten])
			else:
				for k: String in b.lager: pruef(int(b.lager[k]) <= Dorf.KISTE, "%d s: Kapsel hat %d %s" % [t, b.lager[k], k])
		pruef(b.bewohner <= (d.plaetze(b) if d.ist_haus(b) else 0), "%d s: zu viele Bewohner" % t)
		if not d.ist_lager(b):
			for k: String in b.lager: pruef(int(b.lager[k]) <= Dorf.KISTE, "%d s: %s hat %d %s" % [t, b.typ, b.lager[k], k])
	var n := 0
	for b in d.bauten: n += b.bewohner
	pruef(n == d.pidis.size(), "%d s: %d Bewohner, aber %d Pidis" % [t, n, d.pidis.size()])
	for p in d.pidis:
		pruef(p.zahl <= Dorf.TRAGEN, "%d s: Pidi trägt %d" % [t, p.zahl])
		pruef(d.ist_land(Vector2i(p.pos.floor())), "%d s: Pidi im Wasser bei %s" % [t, p.pos])

## Einzelne Regeln an kleinen Dörfern
func _regeln() -> void:
	var d := Dorf.new()
	var c := d.kapsel.feld
	pruef(d.pidis.size() == 3 and d.vorrat("stamm") == 8, "Start: 3 Pidis und 8 Stämme")
	pruef(d.baue("haus", c + Vector2i(2, 2)) == null, "Haus ist am Anfang noch nicht frei")
	pruef(not d.kann_bauen("sammler", c), "Auf der Kapsel darf man nicht bauen")
	pruef(not d.kann_bauen("sammler", Vector2i(0, 0)), "Im Wasser darf man nicht bauen")
	# Zehnerkisten: Die Kapsel hat je Sorte eine Kiste, ein Lager hat 4 Kisten für beliebige Sorten
	pruef(d.platz(d.kapsel, "stamm") == 2 and d.platz(d.kapsel, "stein") == 10, "Kapsel: Platz für 2 Stämme und 10 Steine")
	var l := Dorf.Bau.new()
	l.typ = "lager"
	l.lager = {stamm = 10, apfel = 10, stein = 10, beere = 3}
	pruef(d.platz(l, "beere") == 7 and d.platz(l, "blume") == 0 and d.platz(l, "stamm") == 0, "Volles Lager")
	l.lager = {stamm = 13}
	pruef(d.platz(l, "stamm") == 7 + 20 and d.platz(l, "apfel") == 20, "Lager mit 13 Stämmen: 2 Kisten belegt")
	# Abreißen gibt alles Material zurück
	d = Dorf.new()
	var h := d.baue("sammler", c + Vector2i(3, 0))
	for i in 600: d.tick(.1)
	pruef(h.fertig and d.vorrat("stamm") == 5, "Sammelhütte kostet 3 von 8 Stämmen: %d übrig" % d.vorrat("stamm"))
	pruef(h.arbeiter != null and d.freie_pidis() == 2, "Ein Pidi arbeitet in der Hütte")
	d.schalte(h)
	pruef(h.arbeiter == null and d.freie_pidis() == 3 and d.sorge(h) == "aus", "Pause gibt den Pidi frei")
	var im_lager := d.vorrat("apfel")
	var in_huette := d.ware(h)
	d.reisse_ab(h)
	pruef(d.vorrat("stamm") == 8, "Abriss gibt 3 Stämme zurück: %d" % d.vorrat("stamm"))
	# Äpfel aus der Hütte kommen ins Lager, solange Platz ist: Die Kapsel hat eine Kiste für 10 Äpfel
	pruef(d.vorrat("apfel") == mini(im_lager + in_huette, Dorf.KISTE), "Abriss: %d im Lager + %d in der Hütte -> %d" % [im_lager, in_huette, d.vorrat("apfel")])
	# Eine Hütte, in deren Reichweite nichts wächst, meldet das
	d = Dorf.new()
	for y in Dorf.G:
		for x in Dorf.G:
			if h.typ == "sammler" and d.kann_bauen("holz", Vector2i(x, y)) and d.natur_in_reichweite(Vector2i(x, y), "holz").is_empty():
				d.wunsch = 2
				d._schalte_frei()
				h = d.baue("holz", Vector2i(x, y))
	for i in 600: d.tick(.1)
	pruef(h.typ == "holz" and h.fertig and d.sorge(h) == "fern", "Holzhütte ohne Tannen: %s" % d.sorge(h))
	# Sackgasse: Alle Stämme in Sammelhütten verbaut, zwei davon besetzt. Die Holzhütte kostet nichts und bekommt trotzdem einen Pidi.
	d = Dorf.new()
	d.wunsch = 2
	d._schalte_frei()
	for f in [Vector2i(3, -1), Vector2i(3, 1), Vector2i(1, 3)]: d.baue("sammler", c + f)
	for i in 900: d.tick(.1)
	pruef(d.vorrat("stamm") == 0 and d._besetzt("sammler") == 2 and d.freie_pidis() == 1, "Vorbereitung Sackgasse: %d Stämme, %d Sammler besetzt" % [d.vorrat("stamm"), d._besetzt("sammler")])
	var hh := d.baue("holz", c + Vector2i(-2, -4))
	for i in 900: d.tick(.1)
	pruef(hh.fertig and hh.arbeiter != null and d.vorrat("stamm") > 0 and d._besetzt("sammler") == 1, "Holzhütte rettet das Dorf: fertig %s, Pidi %s, %d Stämme" % [hh.fertig, hh.arbeiter != null, d.vorrat("stamm")])
	# Fehler vom 27.12.2026: Äpfel sind knapp, die Saftpresse steht vor der Backstube. Früher bekam die Backstube nie einen Apfel
	d = Dorf.new()
	d.wunsch = 29
	d._schalte_frei()
	d.kapsel.lager = {stamm = 10, stein = 10, brett = 10}
	var gebaut := {}
	for e: Array in [["sammler", Vector2i(3, 0)], ["brunnen", Vector2i(0, 3)], ["saft", Vector2i(-3, 0)], ["back", Vector2i(0, -3)], ["haus", Vector2i(3, 3)], ["haus", Vector2i(-3, 3)], ["haus", Vector2i(-3, -3)], ["haus", Vector2i(-5, 1)], ["haus", Vector2i(1, 5)]]:
		var f: Vector2i = c + e[1]
		while not d.kann_bauen(e[0], f) or d.sperrt(e[0], f): f += Vector2i(1, 0)
		var b := d.baue(e[0], f)
		b.fertig = true
		b.baustelle = false
		gebaut[e[0]] = b
	var baeume := 0
	for o in d.natur.duplicate():
		if o.typ != "apfelbaum": continue
		baeume += 1
		if baeume > 2:
			d.natur.erase(o)
			d.belegt.erase(o.feld)
	var kuchen := 0
	var saft := 0
	var hunger := 0
	for i in 6000:
		d.tick(.1)
		if i % 50 == 0: gebaut.back.rein["beere"] = 6      # Beeren sind hier nie das Problem
		for e in d.ereignisse:
			if str(e.art) == "werk" and e.bau.typ == "back": kuchen += 1
			if str(e.art) == "werk" and e.bau.typ == "saft": saft += 1
			if str(e.art) == "hunger": hunger += 1
		d.ereignisse.clear()
	pruef(kuchen >= 5 and saft >= 5, "Knappe Äpfel: %d Kuchen und %d Saft in 10 Minuten" % [kuchen, saft])
	print("Knappe Äpfel (2 Bäume, 13 Pidis): %d Saft, %d Kuchen, %d mal Hunger in 10 Minuten" % [saft, kuchen, hunger])
	# Zubauen: Das vierte Gebäude um eine Hütte herum wird nicht erlaubt
	d = Dorf.new()
	d.wunsch = 29
	d._schalte_frei()
	var m := Vector2i(-1, -1)
	for y in range(3, Dorf.G - 3):
		for x in range(3, Dorf.G - 3):
			var frei := true
			for yy in range(-2, 3):
				for xx in range(-2, 3):
					if not d.ist_land(Vector2i(x + xx, y + yy)) or d.belegt.has(Vector2i(x + xx, y + yy)): frei = false
			if frei and m.x < 0: m = Vector2i(x, y)
	h = d.baue("sammler", m)
	pruef(d.baue("bank", m + Vector2i(1, 0)) != null and d.baue("bank", m + Vector2i(-1, 0)) != null and d.baue("bank", m + Vector2i(0, 1)) != null, "Drei Bänke um die Hütte gehen")
	pruef(d.sperrt("bank", m + Vector2i(0, -1)) and d.baue("bank", m + Vector2i(0, -1)) == null, "Die vierte Bank würde die Hütte zubauen und wird abgelehnt")
	pruef(d.sorge(h) == "", "Hütte ist noch erreichbar")
	# Ein zugebautes Gebäude aus einem alten Spielstand meldet sich und hält die Träger nicht auf
	d._neuer_bau("bank", m + Vector2i(0, -1))
	h.fertig = true
	h.baustelle = false
	h.lager = {apfel = 10}
	pruef(d.sorge(h) == "zu", "Zugebaute Hütte meldet: %s" % d.sorge(h))
	var zweite := d.baue("holz", m + Vector2i(3, 3))
	for i in 900: d.tick(.1)
	pruef(zweite != null and zweite.fertig and int(h.lager.get("apfel", 0)) == 10, "Träger lassen die zugebaute Hütte links liegen und bauen woanders weiter")
	# Ohne Essen zieht niemand ein, und Hunger macht langsam, aber niemand verschwindet
	d = Dorf.new()
	d.wunsch = 3
	d._schalte_frei()
	d.kapsel.lager = {stamm = 4}
	d.kapsel.rein = {}
	h = d.baue("haus", c + Vector2i(0, 3))
	for i in 2000: d.tick(.1)
	pruef(h.fertig and h.bewohner == 0 and d.pidis.size() == 3, "Leeres Haus ohne Früchte bleibt leer")
	pruef(d.kapsel.hungrig and d.fehlt_essen(d.kapsel) == {frucht = 3}, "Kapsel hungrig: %s" % d.fehlt_essen(d.kapsel))
	d.kapsel.lager = {apfel = 12}
	for i in 600: d.tick(.1)
	pruef(not d.kapsel.hungrig and h.bewohner == 2 and d.pidis.size() == 5, "Mit Äpfeln: satt und 2 neue Pidis (%d)" % d.pidis.size())
	# Versetzen behält alles
	pruef(d.versetze(h, c + Vector2i(-3, 3)) and h.bewohner == 2 and h.feld == c + Vector2i(-3, 3), "Haus versetzen")
	pruef(not d.kann_abreissen(h) and not d.kann_abreissen(d.kapsel), "Bewohnte Häuser und die Kapsel bleiben stehen")

## Wildes Kind: baut, versetzt, reißt ab und schaltet um, ganz ohne Plan. Nichts darf dabei kaputtgehen.
func _wild(saat: int) -> void:
	var z := RandomNumberGenerator.new()
	z.seed = saat
	var d := Dorf.new()
	d.wunsch = Daten.WUENSCHE.size() - 1
	d._schalte_frei()
	d.kapsel.lager = {stamm = 10, stein = 10, brett = 10, apfel = 10}
	var taten := 0
	for t in 1500:
		for i in 5: d.tick(.1)
		for k in 2:
			var f := Vector2i(z.randi_range(3, Dorf.G - 4), z.randi_range(3, Dorf.G - 4))
			var b: Dorf.Bau = d.bauten[z.randi_range(0, d.bauten.size() - 1)]
			match z.randi_range(0, 9):
				0, 1, 2: d.baue(Daten.MENUE[z.randi_range(0, Daten.MENUE.size() - 1)], f)
				3: d.versetze(b, f)
				4: d.reisse_ab(b)
				5: d.schalte(b)
				6: d.baue_aus(b)
				7: d.weg_weg(f)
				8: d._notlager(["stamm", "stein", "brett", "apfel", "beere", "blume"][z.randi_range(0, 5)], 20)
				9: d.starte()
			taten += 1
		_pruefe(d, t)
		if t % 400 == 399:
			d = Dorf.laden(JSON.parse_string(JSON.stringify(d.sichern())))
			pruef(d != null, "Laden im wilden Spiel")
	d.ereignisse.clear()
	print("Wildes Spiel %d: %d Taten, %d Gebäude, %d Pidis, %d Wege, Tag %d" % [saat, taten, d.bauten.size(), d.pidis.size(), d.wege.size(), d.tag])

## Der Probespieler: erfüllt den offenen Wunsch auf dem einfachsten Weg
func _bot(d: Dorf) -> void:
	if d.wunsch >= Daten.WUENSCHE.size(): return
	var w: Dictionary = Daten.WUENSCHE[d.wunsch]
	var c := d.kapsel.feld
	if d.frei.has("lager") and d.stau() and d.zahl_alle("lager") == d.zahl_bauten("lager"): _setze(d, "lager", c)
	if d.frei.has("haus") and d.freie_pidis() < 3 and _plaetze(d) <= d.pidis.size(): _setze(d, "haus", c)
	match str(w.art):
		"bau":
			if d.zahl_alle(w.typ) < int(w.zahl): _setze(d, w.typ, c)
		"pidis":
			if _plaetze(d) < int(w.zahl): _setze(d, "haus", c)
		"weg":
			for i in range(1, 12):
				if d.wege.size() < int(w.zahl): d.baue("weg", c + Vector2i(i, 1))
		"vorrat":
			if w.ding == "beere" and not _sammelt(d, "beere"): _setze(d, "sammler", c, "busch")
		"stufe":
			for b in d.bauten:
				if b.typ != w.typ or b.stufe != int(w.stufe) - 1: continue
				if d.kann_ausbauen(b) == "schmuck" and d.zahl_alle("bank") == 0:
					for n in [Vector2i(1, 1), Vector2i(-1, 1), Vector2i(1, -1), Vector2i(-1, -1), Vector2i(2, 0), Vector2i(0, 2)]:
						if d.baue("bank", b.feld + n): break
				d.baue_aus(b)
				break
		"tank":
			if not _sammelt(d, "blume"): pass
		"start": d.starte()
	# Blumen fürs Fest und fürs Beet
	if d.wunsch >= 22 and not _sammelt(d, "blume"): _setze(d, "sammler", c, "wiese")

func _plaetze(d: Dorf) -> int:
	var n := 0
	for b in d.bauten:
		if d.ist_haus(b): n += d.plaetze(b)
	return n

func _sammelt(d: Dorf, ding: String) -> bool:
	for b in d.bauten:
		if not d.ist_sammler(b): continue
		for o in d.natur_in_reichweite(b.feld, b.typ):
			if Daten.NATUR[o.typ].gibt == ding: return true
	return false

## Sucht einen Bauplatz: Sammelhütten dort, wo am meisten zu holen ist, alles andere nah an der Kapsel, mit Abstand zu anderen Gebäuden
func _setze(d: Dorf, typ: String, um: Vector2i, bei_natur := "") -> void:
	if not d.frei.has(typ): return
	var gr := Daten.gross(typ)
	var bestes := Vector2i(-1, -1)
	var bw := -INF
	var will := bei_natur
	if will == "": will = {sammler = "apfelbaum", holz = "tanne", stein = "fels"}.get(typ, "")
	for y in Dorf.G:
		for x in Dorf.G:
			var f := Vector2i(x, y)
			if not d.kann_bauen(typ, f): continue
			var eng := false
			for yy in range(-1, gr + 1):
				for xx in range(-1, gr + 1):
					if d.belegt.get(f + Vector2i(xx, yy)) is Dorf.Bau: eng = true
			if eng: continue
			var wert := -Vector2(f - um).length()
			if will != "":
				var n := 0
				for o in d.natur_in_reichweite(f, typ):
					if o.typ == will: n += 1
				if n == 0: continue
				wert += n * 4.0
			if wert > bw:
				bw = wert
				bestes = f
	if bestes.x >= 0: d.baue(typ, bestes)
