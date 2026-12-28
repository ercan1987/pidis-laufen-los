extends SceneTree
## Spielt Planet 1 ohne Fenster von der Landung bis zum Raketenstart durch und prüft die Regeln.
## Aufruf: godot --headless --path . -s tests/dorf.gd
var fehler := 0

func _init() -> void:
	_spiele(1)
	_spiele(60)
	_spiele(240)
	_regeln()
	_stillstand()
	for saat in 2: _wild(saat)
	print("FEHLER: %d" % fehler)
	quit(1 if fehler else 0)

## Ein Dorf vom 28.12.2026, in dem es nicht mehr weiterging (tests/staende/zugebaute_wiese.json):
## Drei Beete warteten auf Blumen. Die einzige Wiese in Reichweite einer Hütte lag hinter einer Häuserreihe, das Spiel hielt sie trotzdem
## für gesammelt und gab keinen Hinweis. Die Kapsel hungerte, obwohl 26 Äpfel in den Hütten lagen. 17 von 20 Pidis standen an vollen Hütten.
func _stillstand() -> void:
	var text := FileAccess.get_file_as_string("res://tests/staende/zugebaute_wiese.json")
	var d := Dorf.laden(JSON.parse_string(text))
	pruef(d != null and d.wunsch == 25 and d.pidis.size() == 20, "Stillstand: Stand lädt")
	if not d: return
	pruef(not d.wird_gesammelt("blume") and d.verbaut("blume") != null, "Stillstand: Eine zugebaute Wiese zählt nicht als gesammelt")
	var o := d.ohne_huette("blume")
	pruef(o != null and d.erreichbar(o), "Stillstand: Der Hinweis zeigt auf eine Wiese, an die Pidis herankommen")
	# Keine Hütte sammelt Blumen, nirgends liegen welche: Dann pflückt ein freier Pidi sie selbst für die Baustelle
	pruef(d.von_hand("blume") and not d.von_hand("stamm") and not d.von_hand("brett"), "Stillstand: Blumen gehen von Hand, Stämme (liegen im Lager) und Bretter (wachsen nicht) nicht")
	var sek := 0
	while sek < 600 and d.wunsch == 25:
		for i in 10: d.tick(.1)
		sek += 1
		_pruefe(d, sek)
	pruef(d.wunsch > 25, "Stillstand: Ein Beet wird fertig, ohne dass das Kind etwas tun muss (nach %d s)" % sek)
	for i in 3000:
		d.tick(.1)
		if i % 10 == 0: _pruefe(d, i / 10)
	pruef(d.zahl_bauten("beet") == 3, "Stillstand: Alle drei Beete sind fertig, es sind %d" % d.zahl_bauten("beet"))
	pruef(not d.kapsel.hungrig, "Stillstand: Träger bringen der Kapsel Früchte")
	pruef(d.freie_pidis() >= 6, "Stillstand: Pidis aus vollen Hütten tragen mit, frei sind %d" % d.freie_pidis())
	pruef(d.vorrat("saft") + d.vorrat("kuchen") >= 20, "Stillstand: Saft und Kuchen kommen ins Lager: %d und %d" % [d.vorrat("saft"), d.vorrat("kuchen")])
	# Mit einer Sammelhütte an der Wiese ist die Hütte zuständig, von Hand pflückt dann niemand mehr
	var h: Dorf.Bau
	for y in Dorf.G:
		for x in Dorf.G:
			var f := Vector2i(x, y)
			if not h and maxi(absi(x - o.feld.x), absi(y - o.feld.y)) <= 2 and d.kann_bauen("sammler", f) and not d.sperrt("sammler", f): h = d.baue("sammler", f)
	pruef(h != null and d.wird_gesammelt("blume") and not d.von_hand("blume"), "Stillstand: Mit Hütte an der Wiese sammelt die Hütte")
	# Dieselbe Falle darf niemand mehr bauen: Eine Hütte, die ein Vorkommen zubaut, wird abgelehnt
	d = Dorf.laden(JSON.parse_string(text))
	var riegel: Dorf.Bau
	for b: Dorf.Bau in d.bauten:
		if b.typ == "sammler" and b.feld == Vector2i(19, 13): riegel = b
	var wiese := d.verbaut("blume")
	pruef(riegel != null and wiese != null and d.reisse_ab(riegel) and d.erreichbar(wiese), "Stillstand: Ohne die Hütte davor ist die Wiese wieder frei")
	pruef(d.sperrt("sammler", Vector2i(19, 13)) and not d.baue("sammler", Vector2i(19, 13)), "Stillstand: Die Wiese lässt sich nicht noch einmal zubauen")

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
			if langsam == 1 and ordner != "" and letzter in [5, 6, 7, 13, 18, 22, 26, 30, 32, 33]: FileAccess.open("%s/stand%d.json" % [ordner, letzter], FileAccess.WRITE).store_string(JSON.stringify(d.sichern()))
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
	pruef(d.gestartet, "Rakete nicht gestartet nach %d s, hängt bei Wunsch %d: %s" % [t, d.wunsch + 1, Daten.WUENSCHE[mini(d.wunsch, Daten.WUENSCHE.size() - 1)].text])
	print("Fertig nach %d min Spielzeit, %d Tagen, %d Pidis, %d Gebäuden, %d Sternen, Tüfteln %s" % [t / 60, d.tag, d.pidis.size(), d.bauten.size(), d.sterne, d.tuefteln])

func pruef(ok: bool, text: String) -> void:
	if ok: return
	fehler += 1
	print("FEHLER ", text)

## Was in jeder Sekunde gelten muss
func _pruefe(d: Dorf, t: int) -> void:
	for ding in Daten.DINGE:
		pruef(d.vorrat(ding) <= Daten.GRENZE, "%d s: %d %s im Lager, mehr als 20" % [t, d.vorrat(ding), ding])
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
		pruef(p.zahl <= Daten.TRAGEN, "%d s: Pidi trägt %d" % [t, p.zahl])
		pruef(d.ist_land(Vector2i(p.pos.floor())), "%d s: Pidi im Wasser bei %s" % [t, p.pos])
		pruef(d.sichtbar(Vector2i(p.pos.floor())), "%d s: Pidi unter einer Wolke bei %s" % [t, p.pos])
	for b in d.bauten:
		for k in d.felder(b): pruef(d.frei_land(k), "%d s: %s steht unter einer Wolke oder im Wasser" % [t, b.typ])
	for f: Vector2i in d.wege: pruef(d.frei_land(f), "%d s: Weg unter einer Wolke" % t)

func _alles_auf(d: Dorf) -> void:
	for z in range(1, Dorf.ZONEN + 1): d.entdecke(z, true)
	for o in d.natur.duplicate():
		if o.typ == "geschenk":
			d.natur.erase(o)
			d.belegt.erase(o.feld)
	d._netz_neu()
	d.ereignisse.clear()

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
	for i in 250: d.tick(.1)
	pruef(h.fertig and d.vorrat("stamm") == 5, "Sammelhütte kostet 3 von 8 Stämmen: %d übrig" % d.vorrat("stamm"))
	pruef(h.arbeiter != null and d.freie_pidis() == 2, "Ein Pidi arbeitet in der Hütte")
	# Regel vom 28.12.2026: Ist die Hütte voll und im Lager kein Platz mehr, geht ihr Pidi tragen, statt davor zu warten
	var ruht := false
	for i in 3000:
		if ruht: break
		d.tick(.1)
		ruht = d.ware(h) >= Dorf.KISTE and h.arbeiter == null and d.freie_pidis() == 3 and d.sorge(h) == "voll"
	pruef(ruht, "Volle Hütte schickt ihren Pidi zum Tragen: %d in der Hütte, Sorge %s" % [d.ware(h), d.sorge(h)])
	# Sobald wieder Platz ist (höchstens eine halbe Kiste), kommt ein Pidi zurück
	h.lager = {apfel = 5}
	var wieder := false
	for i in 100:
		d.tick(.1)
		if h.arbeiter: wieder = true
	pruef(wieder, "Halb leere Hütte bekommt wieder einen Pidi")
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
	for i in 900:
		d.tick(.1)
		# Die Hütten bleiben am Arbeiten: Was sie sammeln, wird gleich gegessen
		for b: Dorf.Bau in d.bauten:
			if b.typ == "sammler" and d.ware(b) > 3: b.lager = {}
	pruef(d.vorrat("stamm") == 0 and d._besetzt("sammler") == 2 and d.freie_pidis() == 1, "Vorbereitung Sackgasse: %d Stämme, %d Sammler besetzt" % [d.vorrat("stamm"), d._besetzt("sammler")])
	var hh := d.baue("holz", c + Vector2i(-2, -4))
	var hatte_pidi := false
	var sammler_dann := -1
	for i in 900:
		d.tick(.1)
		for b: Dorf.Bau in d.bauten:
			if b.typ == "sammler" and d.ware(b) > 3: b.lager = {}
		if hh.arbeiter and not hatte_pidi:
			hatte_pidi = true
			sammler_dann = d._besetzt("sammler")
	pruef(hh.fertig and hatte_pidi and d.vorrat("stamm") > 0 and sammler_dann == 1, "Holzhütte rettet das Dorf: fertig %s, Pidi %s, %d Stämme, %d Sammler besetzt" % [hh.fertig, hatte_pidi, d.vorrat("stamm"), sammler_dann])
	# Fehler vom 27.12.2026: Äpfel sind knapp, die Saftpresse steht vor der Backstube. Früher bekam die Backstube nie einen Apfel
	d = Dorf.new()
	d.wunsch = Daten.WUENSCHE.size() - 1
	d._schalte_frei()
	_alles_auf(d)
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
	d.wunsch = Daten.WUENSCHE.size() - 1
	d._schalte_frei()
	_alles_auf(d)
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
	_regeln_wolken()
	# Versetzen behält alles
	pruef(d.versetze(h, c + Vector2i(-3, 3)) and h.bewohner == 2 and h.feld == c + Vector2i(-3, 3), "Haus versetzen")
	pruef(not d.kann_abreissen(h) and not d.kann_abreissen(d.kapsel), "Bewohnte Häuser und die Kapsel bleiben stehen")

## Wolken: Am Anfang liegt alles außer der Lichtung darunter. Wegpusten kostet Waren, darunter liegen Vorkommen und ein Geschenk.
func _regeln_wolken() -> void:
	var d := Dorf.new()
	var c := d.kapsel.feld
	var fels: Dorf.Natur
	var geschenk: Dorf.Natur
	var je_zone := {}
	for o in d.natur:
		var z := d.zone[o.feld.y * Dorf.G + o.feld.x]
		if o.typ == "fels" and z == 1: fels = o
		if o.typ == "geschenk":
			je_zone[z] = int(je_zone.get(z, 0)) + 1
			if z == 1: geschenk = o
	pruef(je_zone.size() == Dorf.ZONEN and not je_zone.has(0), "Unter jeder Wolke liegt ein Geschenk: %s" % je_zone)
	pruef(d.wolken_weg() == 0 and d.waechst_sichtbar("apfel") and d.waechst_sichtbar("stamm") and not d.waechst_sichtbar("stein") and not d.waechst_sichtbar("beere") and not d.waechst_sichtbar("blume"), "Am Anfang sieht man nur Äpfel und Tannen")
	pruef(d.wolke_mit("stein") == 1 and d.wolke_mit("beere") == 3 and d.wolke_mit("blume") == 4 and d.wolke_mit("stamm") == 2, "Stein unter Wolke 1, Beeren 3, Blumen 4, Tannen 2")
	pruef(d.unter_wolke(1)[0] == "stein" and d.unter_wolke(3)[0] == "beere" and d.unter_wolke(4)[0] == "blume" and d.unter_wolke(5)[0] == "apfel", "Schilder zeigen, was darunter liegt")
	pruef(fels != null and not d.sichtbar(fels.feld) and not d.kann_bauen("weg", fels.feld + Vector2i(1, 0)) and not d.kann_bauen("weg", fels.feld + Vector2i(0, 1)), "Unter der Wolke kann man nicht bauen")
	pruef(not d.kann_entdecken(1) and not d.entdecke(1), "Vor dem Wolken-Wunsch lässt sich keine Wolke wegpusten")
	pruef(not d.oeffne(geschenk), "Ein Geschenk unter der Wolke geht nicht auf")
	d.wunsch = 6
	d._schalte_frei()
	pruef(str(Daten.WUENSCHE[6].art) == "sicht" and d.frei.has("wolke") and not d.erfuellt(Daten.WUENSCHE[6]), "Wunsch 7 schaltet das Wegpusten frei")
	d.kapsel.lager = {apfel = 4}
	pruef(not d.kann_entdecken(1), "4 Äpfel reichen nicht für die Wolke")
	d.kapsel.lager = {apfel = 7, stamm = 9}
	pruef(d.kann_entdecken(1) and not d.kann_entdecken(2) and not d.kann_entdecken(3), "Mit 7 Äpfeln und 9 Stämmen geht nur Wolke 1")
	pruef(d.entdecke(1) and d.vorrat("apfel") == 2 and d.auf[1] and d.wolken_weg() == 1, "Wegpusten kostet 5 Äpfel: %d übrig" % d.vorrat("apfel"))
	pruef(not d.entdecke(1) and d.vorrat("apfel") == 2, "Dieselbe Wolke kostet nicht zweimal")
	pruef(d.sichtbar(fels.feld) and d.waechst_sichtbar("stein") and d.erfuellt(Daten.WUENSCHE[6]), "Jetzt sieht man die Felsen, der Wunsch ist erfüllt")
	var n := d.natur.size()
	pruef(d.oeffne(geschenk) and d.vorrat("stein") == 5 and d.natur.size() == n - 1 and not d.belegt.has(geschenk.feld), "Im Geschenk sind 5 Steine: %d" % d.vorrat("stein"))
	pruef(not d.oeffne(geschenk), "Ein Geschenk geht nur einmal auf")
	# Volles Lager: Das Geschenk bleibt zu, nichts geht verloren
	d.kapsel.lager = {stamm = 10, brett = 8}
	pruef(d.entdecke(2), "Wolke 2 kostet 10 Stämme")
	var g2: Dorf.Natur
	for o in d.natur:
		if o.typ == "geschenk" and d.zone[o.feld.y * Dorf.G + o.feld.x] == 2: g2 = o
	pruef(not d.geschenk_passt(g2) and not d.oeffne(g2) and d.natur.has(g2), "5 Bretter passen nicht zu 8 in die Kiste: Geschenk bleibt zu")
	d.kapsel.lager = {brett = 5}
	pruef(d.oeffne(g2) and d.vorrat("brett") == 10, "Jetzt passt es: 5 + 5 = 10 Bretter")
	# Eine Steinhütte am frisch entdeckten Felsen arbeitet, Pidis laufen dorthin
	d.kapsel.lager = {stamm = 8, apfel = 9}
	d.wunsch = 7
	d._schalte_frei()
	var h: Dorf.Bau
	for y in Dorf.G:
		for x in Dorf.G:
			if not h and d.kann_bauen("stein", Vector2i(x, y)) and d.natur_in_reichweite(Vector2i(x, y), "stein").size() >= 3 and d.zone[y * Dorf.G + x] == 1: h = d.baue("stein", Vector2i(x, y))
	for i in 1500:
		d.tick(.1)
		if i % 10 == 0: _pruefe(d, i / 10)
	pruef(h != null and h.fertig and (h.arbeiter != null or d.sorge(h) == "voll") and d.ware(h) + d.vorrat("stein") > 0, "Steinhütte unter der alten Wolke sammelt Steine")
	# Auskunft für die Hinweise: Welche Vorkommen erreicht keine Hütte, was sammelt niemand?
	pruef(d.ist_roh("stein") and d.ist_roh("blume") and not d.ist_roh("brett") and not d.ist_roh("saft"), "Steine und Blumen wachsen, Bretter und Saft nicht")
	pruef(d.wird_gesammelt("stein") and not d.wird_gesammelt("apfel") and not d.wird_gesammelt("blume"), "Nur Steine werden gesammelt")
	pruef(d.ohne_huette("apfel") != null and d.sichtbar(d.ohne_huette("apfel").feld) and d.ohne_huette("blume") == null, "Apfelbäume ohne Hütte gibt es, Blumen sind noch unter der Wolke")
	# Speichern und Laden behält die Wolken
	var e := Dorf.laden(JSON.parse_string(JSON.stringify(d.sichern())))
	pruef(e != null and e.auf == d.auf and e.natur.size() == d.natur.size() and e.wolken_weg() == 2, "Laden behält offene und geschlossene Wolken")
	# Alter Spielstand von vor den Wolken: Wo gebaut ist, liegt keine Wolke. Die Wünsche rücken um die neuen weiter.
	d = Dorf.new()
	d.wunsch = Daten.WUENSCHE.size() - 1
	d._schalte_frei()
	_alles_auf(d)
	d.kapsel.lager = {stamm = 10}
	var alt_h := d.baue("holz", _frei_in(d, 1))
	d.baue("weg", _frei_in(d, 3))
	pruef(alt_h != null and d.wege.size() == 1, "Vorbereitung alter Stand")
	var alt := d.sichern()
	alt.v = 1
	alt.erase("auf")
	for fall: Array in [[5, 5], [6, 6], [7, 8], [19, 20], [20, 22], [22, 24], [23, 26], [30, 33]]:
		alt.wunsch = fall[0]
		alt.sterne = fall[0]
		e = Dorf.laden(JSON.parse_string(JSON.stringify(alt)))
		pruef(e != null and e.wunsch == int(fall[1]) and e.sterne == int(fall[1]), "Alter Stand bei Wunsch %d geht bei %d weiter" % fall)
	pruef(e.auf[1] and e.auf[3] and not e.auf[2] and not e.auf[4] and not e.auf[5] and not e.auf[6], "Alter Stand: offen ist, wo gebaut wurde: %s" % [e.auf])
	je_zone = {}
	for o in e.natur:
		if o.typ == "geschenk": je_zone[e.zone[o.feld.y * Dorf.G + o.feld.x]] = true
	pruef(je_zone.keys().size() == 4 and not je_zone.has(1) and not je_zone.has(3), "Alter Stand: Geschenke nur unter den Wolken, die noch da sind: %s" % [je_zone.keys()])
	for p in e.pidis: pruef(e.sichtbar(Vector2i(p.pos.floor())), "Alter Stand: Pidi steht frei")

func _frei_in(d: Dorf, z: int) -> Vector2i:
	for y in Dorf.G:
		for x in Dorf.G:
			if d.zone[y * Dorf.G + x] == z and d.kann_bauen("holz", Vector2i(x, y)) and not d.sperrt("holz", Vector2i(x, y)): return Vector2i(x, y)
	return Vector2i(-1, -1)

## Wildes Kind: baut, versetzt, reißt ab und schaltet um, ganz ohne Plan. Nichts darf dabei kaputtgehen.
func _wild(saat: int) -> void:
	var z := RandomNumberGenerator.new()
	z.seed = saat
	var d := Dorf.new()
	d.wunsch = Daten.WUENSCHE.size() - 1
	d._schalte_frei()
	d.kapsel.lager = {stamm = 10, stein = 10, brett = 10, apfel = 10}
	var wolken := 0
	var geschenke := 0
	var taten := 0
	for t in 1500:
		for i in 5: d.tick(.1)
		for k in 2:
			var f := Vector2i(z.randi_range(3, Dorf.G - 4), z.randi_range(3, Dorf.G - 4))
			var b: Dorf.Bau = d.bauten[z.randi_range(0, d.bauten.size() - 1)]
			match z.randi_range(0, 11):
				10:
					if d.entdecke(z.randi_range(1, Dorf.ZONEN)): wolken += 1
				11:
					for o in d.natur:
						if o.typ == "geschenk" and d.oeffne(o):
							geschenke += 1
							break
				0, 1, 2: d.baue(Daten.MENUE[z.randi_range(0, Daten.MENUE.size() - 1)], f)
				3: d.versetze(b, f)
				4: d.reisse_ab(b)
				5: d.schalte(b)
				6: d.baue_aus(b)
				7: d.weg_weg(f)
				8: d._notlager(["stamm", "stein", "brett", "apfel", "beere", "blume", "saft", "kuchen"][z.randi_range(0, 7)], 20)
				9: d.starte()
			taten += 1
		_pruefe(d, t)
		if t % 400 == 399:
			d = Dorf.laden(JSON.parse_string(JSON.stringify(d.sichern())))
			pruef(d != null, "Laden im wilden Spiel")
	d.ereignisse.clear()
	print("Wildes Spiel %d: %d Taten, %d Gebäude, %d Pidis, %d Wege, Tag %d, %d Wolken weg, %d Geschenke" % [saat, taten, d.bauten.size(), d.pidis.size(), d.wege.size(), d.tag, wolken, geschenke])

## Der Probespieler: erfüllt den offenen Wunsch auf dem einfachsten Weg
func _bot(d: Dorf) -> void:
	if d.wunsch >= Daten.WUENSCHE.size(): return
	var w: Dictionary = Daten.WUENSCHE[d.wunsch]
	var c := d.kapsel.feld
	# Geschenke auspacken, und wer schon weit ist, pustet jede Wolke weg, die er bezahlen kann
	for o in d.natur.duplicate():
		if o.typ == "geschenk": d.oeffne(o)
	if d.wunsch >= 14:
		for z in range(1, Dorf.ZONEN + 1): d.entdecke(z)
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
		"sicht": d.entdecke(d.wolke_mit(w.ding))
		"start": d.starte()
	# Blumen fürs Fest und fürs Beet
	if d.wunsch >= 25 and not _sammelt(d, "blume"): _setze(d, "sammler", c, "wiese")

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
