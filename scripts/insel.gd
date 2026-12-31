class_name Insel
extends Schirm
## Ein Planet als Bild: Insel in Schrägsicht, Kamera und Zeiger. Die Regeln stecken in Dorf, Leisten und Tafeln in Anzeige,
## Farben und Tabellen des Planeten in Daten.

const K := .75                      # Auflösung des einmal gemalten Bodens
const FB := 80.0                    # halbe Feldbreite in Weltpunkten. Die Bilder sind für 64 gezeichnet: So bleibt Luft zwischen den Gebäuden
const FH := 40.0                    # halbe Feldhöhe
const S := FB / 64.0                # Maß für alles, was genau ein Feld bedecken soll
const ANKER := Vector2(96, 200)     # Feldmitte in einem Bild für 1 Feld
const ANKER2 := Vector2(192, 380)   # Mitte der vier Felder in einem Bild für 2 x 2
## Wo die Stücke an einem Vorkommen hängen oder liegen
const STUECKE := {
	apfelbaum = [Vector2(-26, -84), Vector2(22, -90), Vector2(-4, -116), Vector2(32, -62), Vector2(-36, -58)],
	busch = [Vector2(-24, -22), Vector2(22, -24), Vector2(0, -46)],
	wiese = [Vector2(-16, -20), Vector2(18, -12)],
	tanne = [Vector2(-34, 4), Vector2(-14, 14), Vector2(10, 14), Vector2(32, 4)],
	fels = [Vector2(-40, 2), Vector2(-26, 12), Vector2(-8, 18), Vector2(12, 18), Vector2(30, 12), Vector2(42, 2)],
	# Planet 2
	waffelbaum = [Vector2(-40, 6), Vector2(-22, 14), Vector2(-2, 18), Vector2(18, 16), Vector2(36, 8), Vector2(-12, 2)],
	kornfeld = [Vector2(-44, 6), Vector2(-30, 14), Vector2(-14, 19), Vector2(4, 20), Vector2(20, 17), Vector2(34, 11), Vector2(-22, 2), Vector2(12, 4)],
	zuckerfels = [Vector2(-42, 4), Vector2(-28, 13), Vector2(-10, 18), Vector2(10, 18), Vector2(28, 13), Vector2(42, 4)],
	kuh = [Vector2(-40, 10), Vector2(-22, 17), Vector2(-4, 20), Vector2(14, 18)],
	nest = [Vector2(-10, -17), Vector2(4, -17), Vector2(-3, -25)],
	bienenkorb = [Vector2(-34, 12), Vector2(-14, 18), Vector2(6, 18)],
}
const STUECK_GR := {apfelbaum = 24, busch = 22, wiese = 30, tanne = 24, fels = 19, waffelbaum = 22, kornfeld = 20, zuckerfels = 20, kuh = 24, nest = 20, bienenkorb = 24}
const GAST_TON: Array[Color] = [Color(.6, .75, 1.3), Color(.45, 1.25, 1.1), Color(1, 1.3, .5), Color(.78, .6, 1.25)]      # Gäste von anderen Planeten: Pidis in anderen Farben

var dorf: Dorf
var kam := Vector2.ZERO             # Weltpunkt in der Bildmitte
var zoom := .9
var modus := ""                     # "", bau, weg, versetzen
var bautyp := ""
var vorschau := Vector2i(-1, -1)    # Feld, auf dem das neue Gebäude probeweise steht
var gewaehlt: Variant = null        # Dorf.Bau, Dorf.Natur oder die Nummer einer Wolke
var lueften := {}                   # Wolke -> Sekunden, seit sie weggepustet wurde
var _wolkenfelder: Array = []       # je Gebiet die Felder, von hinten nach vorn
var zeiger := Vector2i(-1, -1)      # Feld, auf das gerade ein Pfeil zeigt (nach Tipp auf einen Hinweis)
var _zeiger_uhr := 0.0
var _fahrt := 1.0                   # Kamerafahrt zu einem Ziel: 0 bis 1
var _fahrt_von := Vector2.ZERO
var _fahrt_nach := Vector2.ZERO
var _fahrt_zoom := Vector2.ZERO     # Zoom am Anfang und am Ende
var menue := false
var liste := false
var jubel := false                  # Tafel nach dem Raketenstart
var schweben: Array[Dictionary] = []
var wackel := {}                    # Gebäude-Nummer -> Sekunden seit dem Plopp
var verkauf := {}                   # Laden-Nummer -> letzter Verkauf (für die Karte am Laden)
var rakete := -1.0                  # Sekunden seit dem Start
var anzeige: Anzeige
var _welt := Node2D.new()
var _dinge := Node2D.new()
var _bfeld := SubViewport.new()
var _bleinwand := Node2D.new()
var _bbild := Sprite2D.new()
var _unten := false
var _greift := false                # Finger hält das Vorschau-Gebäude
var _griff := Vector2.ZERO          # Abstand Finger zu Gebäudemitte beim Zugreifen
var _gezogen := false
var _start := Vector2.ZERO
var _kam0 := Vector2.ZERO
var _sicher := 0.0
var _erstes := true
var sperrt := false                 # Vorschau würde ein Gebäude zubauen
var _passt_schluessel: Array = []
var _passt_wert := false
var _stau := false                  # Lager voll? Nur dann zeigen Hütten ihr Kisten-Schild
var _stau_uhr := 0.0
# Probe des neuen Spielprinzips (planet0.gd, probe.gd): eigene Leiste, Gebäude als Spielzeug
var probe: Probe
var leiste: Probeleiste
var spiel: Spielzeug                # offenes Spielzeug (eines der zehn aus aufgaben.gd) oder null
var _fest_wartet := false           # das Fest ist erreicht, die Tafel kommt, sobald das Spielzeug zu ist
var _ballon := 0.0                  # Händlerballon: 0 weg, 1 gelandet
var _ruhe := 0.0                    # Sekunden ohne Finger
var _ruhe_mal := 0                  # so oft hat die Insel seitdem von selbst auf den ersten Wunsch gezeigt (die Stimme nur die ersten beiden Male)
var _hallo := false                 # neue Insel: Die Stimme begrüßt das Kind, sobald der Browser Ton freigibt
var _war_wach := false              # der erste Griff war da (vorher gibt der Browser keinen Ton frei)
var _zeig_spaeter := {}             # dieser Wunsch wird gezeigt, sobald die Stimme ausgeredet hat


static func neu(m: Main, planet := 1) -> Insel:
	var s := Insel.new()
	s.main = m
	Daten.waehle(planet)
	if planet == 0:
		# Probe: eigener Spielstand {dorf, probe}, das Dorf von Planet 1 bleibt unberührt
		var stand := Stand.probe_laden()
		if OS.has_feature("web"):
			var v: Variant = JavaScriptBridge.eval("window.pidisStand||''")
			var d: Variant = JSON.parse_string(str(v)) if str(v) != "" else null
			if d is Dictionary and d.has("dorf"): stand = d
		if stand.get("dorf") is Dictionary:
			s.dorf = Dorf.laden(stand.dorf)
			s.probe = Probe.laden(stand.get("probe", {}), s.dorf)
		else:
			s.dorf = Dorf.new()
			s.probe = Probe.new(s.dorf)
		return s
	s.dorf = Stand.dorf_laden(planet)
	# Für Tests: ein vorbereiteter Spielstand aus der Seite
	if OS.has_feature("web"):
		var v: Variant = JavaScriptBridge.eval("window.pidisStand||''")
		var d: Variant = JSON.parse_string(str(v)) if str(v) != "" else null
		if d is Dictionary: s.dorf = Dorf.laden(d)
	if not s.dorf: s.dorf = Dorf.new()
	return s

func _ready() -> void:
	kam = welt(dorf.mitte(dorf.kapsel))
	if dorf.gestartet: rakete = 100
	var gr := Vector2(Dorf.G * FB * 2, Dorf.G * FH * 2 + 90)
	_bfeld.disable_3d = true
	_bfeld.transparent_bg = true
	_bfeld.size = Vector2i(gr * K)
	_bfeld.render_target_update_mode = SubViewport.UPDATE_ONCE
	_bleinwand.scale = Vector2.ONE * K
	_bleinwand.position = Vector2(Dorf.G * FB, 20) * K
	_bleinwand.draw.connect(_male_boden)
	_bfeld.add_child(_bleinwand)
	add_child(_bfeld)
	_bbild.texture = _bfeld.get_texture()
	_bbild.centered = false
	_bbild.position = Vector2(-Dorf.G * FB, -20)
	_bbild.scale = Vector2.ONE / K
	_bbild.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_welt.add_child(_bbild)
	_dinge.draw.connect(_male_dinge)
	_welt.add_child(_dinge)
	add_child(_welt)
	anzeige = Anzeige.new()
	anzeige.insel = self
	anzeige.visible = not Main.nackt and not probe
	add_child(anzeige)
	if probe:
		leiste = Probeleiste.new()
		leiste.insel = self
		leiste.probe = probe
		leiste.z_index = 5
		leiste.visible = not Main.nackt
		add_child(leiste)
		probe.ereignisse.clear()
		_ballon = 1.0 if probe.haendler_da() else 0.0
		_hallo = probe.herzen == 0 and probe.erfuellt == 0 and probe.gemacht.is_empty() and Main.selbst == 0 and Main.spiel_start <= 0
		if Main.spiel_start > 0: _pruef_start.call_deferred()
	dorf.ereignisse.clear()
	for z in Dorf.ZONEN + 1: _wolkenfelder.append([])
	for summe in Dorf.G * 2:
		for x in Dorf.G:
			var f := Vector2i(x, summe - x)
			if dorf.ist_land(f): _wolkenfelder[dorf.zone[f.y * Dorf.G + f.x]].append(f)

func ordne() -> void:
	if _erstes:
		_erstes = false
		zoom = .66 if hochkant else .9
	zoom = clampf(zoom, _zoom_min(), 1.7)
	if spiel: spiel.passe(g, r)
	if leiste: leiste.ordne()
	elif anzeige: anzeige.ordne()

func _zoom_min() -> float: return .3 if hochkant else .38

func boden_neu() -> void:
	_bleinwand.queue_redraw()
	_bfeld.render_target_update_mode = SubViewport.UPDATE_ONCE


# ---------- Rechnen zwischen Feld, Welt und Bild ----------
static func welt(f: Vector2) -> Vector2: return Vector2((f.x - f.y) * FB, (f.x + f.y) * FH)

func feld_bei(p: Vector2) -> Vector2i:
	var w := (p - g / 2) / zoom + kam
	return Vector2i(floori((w.x / FB + w.y / FH) / 2), floori((w.y / FH - w.x / FB) / 2))

func bild_von(w: Vector2) -> Vector2: return (w - kam) * zoom + g / 2

func _raute(m: Vector2, s := 1.0) -> PackedVector2Array:
	return PackedVector2Array([m + Vector2(0, -FH) * s, m + Vector2(FB, 0) * s, m + Vector2(0, FH) * s, m + Vector2(-FB, 0) * s])


# ---------- Ablauf ----------
func _process(dt: float) -> void:
	zeit += dt
	dorf.tick(minf(dt, .1))
	if probe:
		probe.tick(minf(dt, .1))
		_ballon = move_toward(_ballon, 1.0 if probe.haendler_da() else 0.0, dt / 1.6)
		# Lange nichts getan: Die Insel zeigt noch einmal, wo der erste Wunsch spielt
		_ruhe += dt
		if _ruhe > 25 and not spiel and modus == "" and not probe.wuensche.is_empty() and leiste.frei():
			_ruhe = 0
			_ruhe_mal += 1
			zeige_wunsch(probe.wuensche[0], Probeleiste.STUMM if _ruhe_mal > 2 else Probeleiste.JETZT)
		# Der Ton ist da (im Browser erst nach dem ersten Griff): Auf einer neuen Insel begrüßt die Stimme das Kind.
		# Danach, und auch beim Wiederkommen, zeigt die Insel den ersten Wunsch
		if not _war_wach and Klang.wach and zeit > .8 and not spiel and leiste.frei():
			_war_wach = true
			if Main.selbst == 0 and Main.spiel_start <= 0 and modus == "" and not Klang.spricht():
				if _hallo: Klang.sprich(Sprache.HALLO, true)
				if not probe.wuensche.is_empty(): _zeig_spaeter = probe.wuensche[0]
		if not _zeig_spaeter.is_empty() and not Klang.spricht() and not spiel and modus == "" and leiste.frei():
			var w := _zeig_spaeter
			_zeig_spaeter = {}
			if probe.wuensche.has(w): zeige_wunsch(w, Probeleiste.DANACH)
	_ereignisse()
	for s in schweben: s.t += dt
	schweben = schweben.filter(func(s: Dictionary) -> bool: return s.t < 1.7)
	for k: int in wackel.keys():
		wackel[k] += dt
		if wackel[k] > 1.2: wackel.erase(k)
	for z: int in lueften.keys():
		lueften[z] += dt
		if lueften[z] > 1.5: lueften.erase(z)
	if gewaehlt is int and dorf.auf[int(gewaehlt)]: gewaehlt = null
	_zeiger_uhr = maxf(0, _zeiger_uhr - dt)
	if _fahrt < 1:
		_fahrt = minf(1, _fahrt + dt / .8)
		var k := smoothstep(0, 1, _fahrt)
		kam = _fahrt_von.lerp(_fahrt_nach, k)
		zoom = lerpf(_fahrt_zoom.x, _fahrt_zoom.y, k)
	if rakete >= 0 and rakete < 50:
		rakete += dt
		if rakete > 4.5:
			jubel = true
			rakete = 100
	if gewaehlt is Dorf.Bau and (gewaehlt as Dorf.Bau).weg: gewaehlt = null
	_stau_uhr -= dt
	if _stau_uhr <= 0:
		_stau_uhr = 1.0
		_stau = dorf.stau()
	_sicher += dt
	if _sicher > 10:
		_sicher = 0
		sichere()
	if leiste:
		leiste.ordne()
		leiste.queue_redraw()
	else: anzeige.ordne()
	_welt.visible = not (spiel and spiel.blende >= 1 and not spiel.schluss)      # unter einem offenen Spielzeug muss die Insel nicht gemalt werden
	_welt.position = g / 2 - kam * zoom
	_welt.scale = Vector2.ONE * zoom
	queue_redraw()
	_dinge.queue_redraw()
	anzeige.queue_redraw()

## Spielstand ablegen: das Dorf des Planeten oder die Probe an ihrem eigenen Platz
func sichere() -> void:
	if probe: Stand.probe_sichern({dorf = dorf.sichern(), probe = probe.sichern()})
	else: Stand.dorf_sichern(dorf)

## Die Mathe-Linse gehört zum bisherigen Spiel. In der Probe gibt es sie nicht: Dort zeigt das Notizbuch die Schrift
func _linse() -> bool: return Stand.linse and not probe

func _ereignisse() -> void:
	if probe: _probe_ereignisse()
	for e in dorf.ereignisse:
		match str(e.art):
			"plus":
				schwebe(e.bau, "+%d" % e.zahl, e.ding, "%d + %d = %d" % [e.vorher, e.zahl, e.vorher + e.zahl])
				Klang.spiele("plopp", -6)
			"minus":
				if _linse(): schwebe(e.bau, "", e.ding, "%d − %d = %d" % [e.vorher, e.zahl, e.vorher - e.zahl])
			"geliefert":
				schwebe(e.bau, "+%d" % e.zahl, e.ding, "")
				Klang.spiele("plopp", -9, 1.3)
			"gesetzt":
				wackel[e.bau.id] = 0.0
				Klang.spiele("setzen")
			"fertig":
				wackel[e.bau.id] = 0.0
				Klang.spiele("boing", -2)
				schwebe(e.bau, "", "", "", "stern")
			"werk": wackel[e.bau.id] = .5
			"einzug":
				Klang.spiele("huepf")
				schwebe(e.bau, "+1", "", "", "pidi")
			"satt": schwebe(e.bau, "", "", "", "z_herz")
			"hunger": Klang.spiele("pfft", -8)
			"wunsch":
				Klang.spiele("stern")
				anzeige.wunsch_blitz = 1.0
				sichere()
				zeige_ziel(true)
			"tuefteln":
				Klang.spiele("sieg", -4)
				anzeige.wunsch_blitz = 1.0
			"neu":
				if str(e.typ) != "wolke": anzeige.neu_blitz = 6.0
			"betankt": Klang.spiele("stern")
			"weg": boden_neu()
			"wolke":
				lueften[int(e.zone)] = 0.0
				Klang.spiele("pfft", -3, .55)
				Klang.spiele("stern", -2)
				sichere()
			"fund":
				var nr := 0
				for d: String in e.inhalt:
					schweben.append({pos = Vector2(e.feld) + Vector2(.5, .5), hoch = 96.0 + nr * 44, text = "+%d" % int(e.inhalt[d]), ding = d, bild = "", rechnung = "", t = -.25 * nr})
					nr += 1
				Klang.spiele("sieg", -5)
			"verkauf":
				# Der Laden rechnet vor: Stück mal Preis, mit der Mathe-Linse auch das Rückgeld
				verkauf[e.bau.id] = e
				wackel[e.bau.id] = .5
				# Das spätere Schild schwebt höher: erst das Rückgeld (unten), dann die Malaufgabe (oben), so liest man von oben nach unten
				if _linse() and int(e.zurueck) > 0: schwebe(e.bau, "", "taler", "%d − %d = %d" % [e.gezahlt, e.preis, e.zurueck])
				schwebe(e.bau, "+%d" % e.preis, "taler", "%d · %d = %d" % [e.zahl, e.einzel, e.preis])
				Klang.spiele("plopp", -4, 1.5)
			"ausflug":
				schwebe(dorf.kapsel, "+%d" % e.zahl, "", "", "pidi")
				Klang.spiele("huepf")
			"blech":
				wackel[e.bau.id] = 0.0
				Klang.spiele("setzen")
			"start":
				rakete = 0.0
				gewaehlt = null
				Klang.spiele("schub")
				Klang.spiele("sieg")
				sichere()
	dorf.ereignisse.clear()

func schwebe(b: Dorf.Bau, text: String, ding: String, rechnung: String, bild := "") -> void:
	var s := {pos = dorf.mitte(b), hoch = 150.0 if Daten.gross(b.typ) == 1 else 300.0, text = text, ding = ding, bild = bild, rechnung = rechnung, t = 0.0}
	for a in schweben:
		if (a.pos as Vector2) == (s.pos as Vector2) and a.t < .5: s.hoch = float(s.hoch) + 34
	schweben.append(s)


# ---------- Zeiger ----------
func rad(f: float, um: Vector2) -> void:
	if spiel: return
	_fahrt = 1
	var w := (um - g / 2) / zoom + kam
	zoom = clampf(zoom * f, _zoom_min(), 1.7)
	kam = w - (um - g / 2) / zoom
	_begrenze()

## Die Kamera fährt dorthin, wo der Wunsch spielt. Bisher: zur Wolke, die weggepustet werden soll
func zeige_ziel(nur_wolke := false) -> void:
	if dorf.wunsch >= Daten.WUENSCHE.size(): return
	var w: Dictionary = Daten.WUENSCHE[dorf.wunsch]
	var z := 0
	if str(w.art) == "sicht": z = dorf.wolke_mit(str(w.ding))
	if z > 0 and not dorf.waechst_sichtbar(str(w.ding)): _fahre_zu(_schild_ort(z) + Vector2(0, 60), clampf(zoom, .5, .8))
	elif not nur_wolke: Klang.spiele("klick", -8)

## Kamera zu einem Feld, ein Pfeil zeigt ein paar Sekunden darauf
func zeige_feld(f: Vector2i) -> void:
	zeiger = f
	_zeiger_uhr = 9.0      # so lange, dass der Pfeil noch steht, wenn die Stimme „wo der Pfeil zeigt“ gesagt hat
	_fahre_zu(welt(Vector2(f) + Vector2(.5, .5)) + Vector2(0, -40), clampf(zoom, .6, .9))

func _fahre_zu(ziel: Vector2, zoom_: float) -> void:
	_fahrt = 0
	_fahrt_von = kam
	_fahrt_nach = ziel
	_fahrt_zoom = Vector2(zoom, zoom_)

## Überblick: das ganze Dorf ins Bild holen
func ueberblick() -> void:
	var f := Rect2(welt(dorf.mitte(dorf.kapsel)), Vector2.ZERO)
	for b in dorf.bauten: f = f.expand(welt(dorf.mitte(b)))
	f = f.grow_individual(260, 330, 260, 200)
	var frei := Vector2(g.x, g.y - (300.0 if hochkant else 190.0))
	zoom = clampf(minf(frei.x / f.size.x, frei.y / f.size.y), _zoom_min(), 1.0)
	kam = f.get_center() + Vector2(0, 30) / zoom
	_begrenze()

func _begrenze() -> void:
	kam.x = clampf(kam.x, -Dorf.G * FB * .875, Dorf.G * FB * .875)
	kam.y = clampf(kam.y, Dorf.G * FH * .125, Dorf.G * FH * 1.875)

func gedrueckt(p: Vector2) -> void:
	_ruhe = 0
	_ruhe_mal = 0
	if spiel: spiel.gedrueckt(p)
	else: super(p)

func losgelassen(p: Vector2) -> void:
	if spiel: spiel.losgelassen(p)
	else: super(p)

func bewegt(p: Vector2) -> void:
	if spiel: spiel.bewegt(p)
	else: super(p)

func abbruch() -> void:
	super()
	if spiel: spiel.abbruch()
	_greift = false
	_unten = false
	_gezogen = true

func beginn(p: Vector2) -> void:
	_unten = true
	_fahrt = 1
	_gezogen = false
	_start = p
	_kam0 = kam
	# Das Vorschau-Gebäude lässt sich anfassen und verschieben
	_greift = false
	if (modus == "bau" or modus == "versetzen") and vorschau.x >= 0:
		var m := bild_von(_vorschau_mitte())
		var gr := Daten.gross(bautyp)
		if Rect2(m + Vector2(-80, -170) * gr * zoom, Vector2(160, 230) * gr * zoom).has_point(p):
			_greift = true
			_griff = p - m

func _vorschau_mitte() -> Vector2: return welt(Vector2(vorschau) + Vector2.ONE * Daten.gross(bautyp) * .5)

## Feld, auf dem ein Gebäude steht, dessen Mitte im Bild bei p liegt
func _feld_fuer_mitte(p: Vector2) -> Vector2i:
	var w := (p - g / 2) / zoom + kam
	var f := Vector2((w.x / FB + w.y / FH) / 2, (w.y / FH - w.x / FB) / 2)
	if Daten.gross(bautyp) == 2: return Vector2i((f - Vector2.ONE).round())
	return Vector2i(f.floor())

## Nächstes Feld um f, auf dem das Gebäude Platz hat. Zuerst eines mit Luft ringsum, damit man es gut sieht
func _platz_nah(f: Vector2i) -> Vector2i:
	for luftig: bool in [true, false]:
		for rad in Dorf.G:
			for y in range(-rad, rad + 1):
				for x in range(-rad, rad + 1):
					var k := f + Vector2i(x, y)
					if maxi(absi(x), absi(y)) != rad or not dorf.kann_bauen(bautyp, k): continue
					var frei := true
					var gr := Daten.gross(bautyp)
					if luftig:
						for yy in range(-1, gr + 1):
							for xx in range(-1, gr + 1):
								if dorf.belegt.has(k + Vector2i(xx, yy)): frei = false
					if frei: return k
	return f

func zug(p: Vector2) -> void:
	if not _unten: return
	if not _gezogen and p.distance_to(_start) < 14: return
	_gezogen = true
	if _greift:
		var f := _feld_fuer_mitte(p - _griff)
		if f != vorschau:
			vorschau = f
			Klang.spiele("klick", -12, 1.4 if passt() else .8)
	elif modus == "weg":
		var f := feld_bei(p)
		if not dorf.wege.has(f) and dorf.kann_bauen("weg", f):
			dorf.baue("weg", f)
			Klang.spiele("plopp", -8, 1.5)
	else:
		kam = _kam0 - (p - _start) / zoom
		_begrenze()

func ende(p: Vector2) -> void:
	if not _unten: return
	_unten = false
	var griff := _greift
	_greift = false
	if _gezogen: return
	# Tipp auf das Vorschau-Gebäude selbst: bauen
	if griff:
		if passt(): bestaetige()
		else: Klang.spiele("pfft", -6)
		return
	var f := feld_bei(p)
	match modus:
		"weg":
			if dorf.wege.has(f):
				dorf.weg_weg(f)
				boden_neu()
			elif dorf.kann_bauen("weg", f):
				dorf.baue("weg", f)
				Klang.spiele("plopp", -8, 1.5)
			else: Klang.spiele("pfft", -6)
		"bau", "versetzen":
			if Daten.gross(bautyp) == 2: f -= Vector2i(1, 1)
			if f == vorschau and passt(): bestaetige()
			else:
				vorschau = f
				Klang.spiele("klick", -4, 1.0 if passt() else .7)
		_:
			if probe:
				_probe_tipp(p)
				return
			menue = false
			liste = false
			var neu_: Variant = _finde(p)
			# Ein Geschenk geht beim Antippen auf, wenn der Inhalt ins Lager passt
			if neu_ is Dorf.Natur and (neu_ as Dorf.Natur).typ == "geschenk" and dorf.oeffne(neu_):
				gewaehlt = null
				return
			gewaehlt = null if typeof(neu_) == typeof(gewaehlt) and neu_ == gewaehlt else neu_
			if gewaehlt != null: Klang.spiele("klick", -4)

## Passt das Gebäude auf das Vorschaufeld?
func passt() -> bool:
	if vorschau.x < 0: return false
	var schluessel := [modus, bautyp, vorschau, dorf.bauten.size()]
	if schluessel != _passt_schluessel:
		_passt_schluessel = schluessel
		var ausser: Dorf.Bau = gewaehlt as Dorf.Bau if modus == "versetzen" else null
		var frei := dorf.kann_bauen(bautyp, vorschau, ausser)
		sperrt = frei and dorf.sperrt(bautyp, vorschau, ausser)
		_passt_wert = frei and not sperrt
	return _passt_wert

func bestaetige() -> void:
	if not passt(): return
	if probe and modus == "bau":
		# Probe: Das Paket vom Händler steht sofort fertig da
		var b := dorf.baue_fertig(bautyp, vorschau)
		if b:
			probe.aufgestellt(b)
			sichere()
	elif modus == "versetzen": dorf.versetze(gewaehlt, vorschau)
	else: dorf.baue(bautyp, vorschau)
	modus = ""
	vorschau = Vector2i(-1, -1)

func waehle_bau(typ: String) -> void:
	if (typ == Daten.WAHRZEICHEN or typ == "rampe") and dorf.zahl_alle(typ) > 0: return
	menue = false
	gewaehlt = null
	bautyp = typ
	modus = "weg" if typ == "weg" else "bau"
	# Das Gebäude steht sofort zur Probe da: auf dem nächsten freien Feld in der Bildmitte
	vorschau = Vector2i(-1, -1) if typ == "weg" else _platz_nah(_feld_fuer_mitte(Vector2(g.x / 2, g.y * (.5 if hochkant else .56))))
	anzeige.neu_blitz = 0

func beginne_versetzen() -> void:
	if not gewaehlt is Dorf.Bau: return
	bautyp = (gewaehlt as Dorf.Bau).typ
	modus = "versetzen"
	vorschau = (gewaehlt as Dorf.Bau).feld

func schluss() -> void:
	modus = ""
	vorschau = Vector2i(-1, -1)

func zur_karte() -> void:
	sichere()
	main.zeige_karte()


# ---------- Probe: Gebäude als Spielzeug ----------
func oeffne(s: Spielzeug) -> void:
	if spiel: return
	spiel = s
	s.insel = self
	s.probe = probe
	s.main = main
	gewaehlt = null
	_unten = false
	add_child(s)
	s.passe(g, r)
	Klang.spiele("huepf", -4)

## Das Spielzeug ist zugeklappt: weiter auf der Insel, zum Beispiel das Paket aufstellen
func spiel_zu(s: Spielzeug) -> void:
	var danach := s.danach
	s.queue_free()
	spiel = null
	sichere()
	if _fest_wartet:
		_fest_wartet = false
		if Main.selbst < 2 and not danach.is_valid(): leiste.fest_seit = 0.0      # nicht im Kettenlauf (?selbst=2), dort ginge es nicht weiter
	if danach.is_valid(): danach.call()
	elif Main.selbst >= 2 and s.spiel != "":
		# Prüflauf: gleich die nächste Aufgabe desselben Spielzeugs, bis seine Leiter zu Ende ist
		var nr := int(probe.stufen.get(s.spiel, 0))
		print("SELBST ZU %s %d Herzen %d" % [s.spiel, nr, probe.herzen])
		if nr >= Aufgaben.leiter(s.spiel).size() or nr < 1:
			print("SELBST ENDE %s" % s.spiel)
			Main.selbst = 0
		else:
			Main.spiel_start = Aufgaben.SPIELE.find(s.spiel) + 1
			Main.stufe_start = nr
			get_tree().create_timer(.35).timeout.connect(_pruef_start)

func oeffne_korb() -> void: oeffne(Korbspiel.new())

## Ein Spielzeug aus regeln.gd mit seiner nächsten Aufgabe
func oeffne_spiel(spiel: String) -> void:
	match spiel:
		"korb": oeffne_korb()
		"wippe": oeffne_wippe()
		"tisch": oeffne_tisch(probe.haeuser().back())
		"muster": oeffne(Musterspiel.new())
		"bruecke": oeffne(Brueckenspiel.new())
		"huepfen": oeffne(Huepfspiel.new())
		"reihe": oeffne(Reihenspiel.new())
		"weg": oeffne(Wegspiel.new())
		"spiegel": oeffne(Spiegelspiel.new())
		"blick": oeffne(Blickspiel.new())
		"rutsche": oeffne(Rutschspiel.new())
		"paare": oeffne(Paarespiel.new())
		"tuerme": oeffne(Turmspiel.new())
		"sortieren": oeffne(Sortierspiel.new())
		"angeln": oeffne(Angelspiel.new())
		"uhr": oeffne(Uhrspiel.new())
		"kasten": oeffne(Kastenspiel.new())

## Von der Tafel „Alle Minispiele“: ein Spielzeug sofort spielen, auch wenn sein Ort noch nicht auf der Insel steht
func probiere(spiel_: String) -> void:
	if spiel_ == "wippe":
		probe.erfuellt = maxi(probe.erfuellt, 1)
		probe.haendler_weg = 0
		if not probe.hat_wunsch("wippe"): probe._wuensche({wer = "tueftel", art = "spiel", spiel = "wippe"})
	if spiel_ == "tisch": probe.alle_gaeste = true
	oeffne_spiel(spiel_)

## Zum Prüfen: ?probe=1&spiel=4&stufe=7 öffnet sofort das vierte Spielzeug (Reihenfolge in aufgaben.gd) mit seiner achten Aufgabe
func _pruef_start() -> void:
	var spiel := Aufgaben.SPIELE[clampi(Main.spiel_start, 1, Aufgaben.SPIELE.size()) - 1]
	Main.spiel_start = 0
	if Main.stufe_start >= 0: probe.stufen[spiel] = Main.stufe_start
	if spiel == "tisch": probe.alle_gaeste = true
	if spiel == "wippe":
		probe.erfuellt = maxi(probe.erfuellt, 1)
		probe.haendler_weg = 0
		if Main.stufe_start >= 0 and not probe.hat_wunsch("wippe"): probe._wuensche({wer = "tueftel", art = "spiel", spiel = "wippe"})
	oeffne_spiel(spiel)

func oeffne_wippe() -> void:
	if not probe.haendler_da():
		leiste.sage(Sprache.HAENDLER_WEG, "s_ballon")
		return
	oeffne(Wippenspiel.new())

func oeffne_tisch(b: Dorf.Bau) -> void:
	if probe.bewohner(b).is_empty(): return
	var t := probe.tisch_spiel(b)
	if not t: return
	var s := Tischspiel.new()
	s.t = t
	s.bau = b
	oeffne(s)

## Das Paket vom Händler aufstellen
func stelle_auf(typ: String) -> void:
	if not probe.pakete.has(typ): return
	# mitten im Dorf anfangen, nicht dort, wo die Kamera zuletzt hingeschaut hat
	_fahrt = 1
	kam = welt(dorf.mitte(dorf.kapsel)) + Vector2(0, -30)
	_begrenze()
	waehle_bau(typ)
	leiste.sage(Sprache.WOHIN, "s_paket", "", Sprache.HAKEN)

## Der sichtbare Apfelbaum, der dem Landeplatz am nächsten steht
func _baum_nah() -> Vector2i:
	var best := Vector2i(-1, -1)
	var weit := 1e9
	for o in dorf.natur:
		if o.typ != "apfelbaum" or not dorf.sichtbar(o.feld): continue
		var d := Vector2(o.feld).distance_to(dorf.mitte(dorf.kapsel))
		if d < weit:
			weit = d
			best = o.feld
	return best

## Wo ein Wunsch spielt: das Feld, auf das der Pfeil zeigt (oder -1), bei einer Wolke die Kamerafahrt dorthin
func zeige_wunsch(w: Dictionary, ton := Probeleiste.JETZT) -> void:
	var stumm := ton == Probeleiste.STUMM
	_zeig_spaeter = {}
	leiste.sage(probe.satz(w), "", str(w.wer), "", ton)
	var ziel := Vector2i(-1, -1)
	match str(w.art):
		"spiel":
			# dorthin, wo dieses Spielzeug steht
			var spiel := str(w.spiel)
			if spiel == "korb": ziel = _baum_nah()
			elif spiel == "tisch": ziel = (probe.haeuser().back() as Dorf.Bau).feld
			else:
				for b in dorf.bauten:
					if str(Probe.SPIEL_VON.get(b.typ, "")) == spiel and ziel.x < 0: ziel = b.feld
				if ziel.x < 0 and not probe.pakete.is_empty():
					leiste.sage(Sprache.ERST_PAKET, "s_paket", "", Sprache.PAKET_TIPP)
					return
		"tausch":
			if not probe.pakete.is_empty():
				leiste.sage(Sprache.ERST_PAKET, "s_paket", "", Sprache.PAKET_TIPP)
				return
			if probe.markt(): ziel = probe.markt().feld
		"lernen": ziel = _baum_nah()
		"wolke":
			for z in range(1, Dorf.ZONEN + 1):
				if not dorf.auf[z]:
					_fahre_zu(_schild_ort(z) + Vector2(0, 60), clampf(zoom, .5, .8))
					if not stumm: Klang.sprich(Sprache.WOLKE_TIPP)
					return
	if ziel.x >= 0:
		zeige_feld(ziel)
		if not stumm: Klang.sprich(Sprache.PFEIL)

## Tipp auf die Insel in der Probe: Bäume, Hütten, Häuser und der Händlerplatz sind Spielzeuge
func _probe_tipp(p: Vector2) -> void:
	leiste.menue = false
	var w := (p - g / 2) / zoom + kam
	# Wunschblase über einem Pidi
	for wu in probe.wuensche:
		var pi := probe.pidi_von(str(wu.wer))
		if pi and Rect2(welt(pi.pos) + Vector2(-44, -168), Vector2(88, 170)).has_point(w):
			gewaehlt = null
			Klang.spiele("klick", -4)
			zeige_wunsch(wu)
			return
	var m := probe.markt()
	if m and _ballon > .5 and Rect2(welt(dorf.mitte(m)) + Vector2(-70, -300), Vector2(140, 320)).has_point(w):
		gewaehlt = null
		oeffne_wippe()
		return
	# ein Pidi: Wer ist das?
	for pi in dorf.pidis:
		if Rect2(welt(pi.pos) + Vector2(-26, -76), Vector2(52, 84)).has_point(w):
			gewaehlt = null
			Klang.spiele("quiek", -8, 1.1)
			leiste.sage(Probe.vorstellung(probe.schluessel(pi)), "", probe.schluessel(pi))
			return
	var ziel: Variant = _finde(p)
	if ziel is Dorf.Natur:
		gewaehlt = null
		if (ziel as Dorf.Natur).typ == "apfelbaum": oeffne_korb()
		elif (ziel as Dorf.Natur).typ == "geschenk": dorf.oeffne(ziel)
		return
	if ziel is Dorf.Bau:
		var b: Dorf.Bau = ziel
		var spiel := str(Probe.SPIEL_VON.get(b.typ, ""))
		if spiel == "tisch":
			if b.fertig and not probe.bewohner(b).is_empty(): oeffne_tisch(b)
		elif spiel != "": oeffne_spiel(spiel)
		else:
			gewaehlt = null if gewaehlt == ziel else ziel
			if gewaehlt != null: Klang.spiele("klick", -4)
			return
		gewaehlt = null
		return
	# Wolke oder nichts
	gewaehlt = null if typeof(ziel) == typeof(gewaehlt) and ziel == gewaehlt else ziel
	if gewaehlt != null: Klang.spiele("klick", -4)

func _probe_ereignisse() -> void:
	for e in probe.ereignisse:
		match str(e.art):
			"wunsch":
				Klang.spiele("stern", -3)
				leiste.neuer_wunsch(e.wunsch)
				# Die ersten Wünsche zeigen von selbst, wo es langgeht
				if not spiel and modus == "" and probe.erfuellt < 5: _zeig_spaeter = e.wunsch      # sobald die Stimme ausgeredet hat
			"erfuellt":
				Klang.spiele("sieg", -6)
				leiste.melde({art = "erfuellt", wunsch = e.wunsch})
			"herz": leiste.herz(int(e.zahl), e.bei)
			"fest":
				# nicht über ein offenes Spielzeug legen: erst zuklappen lassen. Im Prüflauf ohne Tafel
				if spiel: _fest_wartet = true
				elif Main.selbst == 0: leiste.fest_seit = 0.0
				sichere()
			"einzug":
				schwebe(e.bau, "+1", "", "", "pidi")
				Klang.spiele("huepf")
				leiste.melde({art = "einzug", figur = probe.schluessel(e.pidi)})
			"satt": schwebe(e.bau, "", "", "", "z_herz")
			"gelernt", "besser":
				Klang.spiele("sieg", -3)
				leiste.melde({art = str(e.art), typ = str(e.typ), sterne = int(e.sterne)})
			"seite":
				Klang.spiele("stern", -5, 1.3)
				leiste.melde({art = "seite", seite = e.seite})
			"haendler": Klang.spiele("huepf", -6, .7)
			"erster_haendler":
				Klang.spiele("huepf", -4, .7)
				leiste.sage(Sprache.BALLON, "s_ballon", "", "", Probeleiste.DANACH)
			"geschenk":
				Klang.spiele("sieg", -5)
				leiste.melde({art = "geschenk", typ = str(e.typ)}, not spiel)
				if not spiel: leiste.sage(Sprache.PAKET_DA, "s_paket", "", Sprache.PAKET_TIPP, Probeleiste.DANACH)
			"tausch", "korb", "mahl", "geschafft": sichere()
	probe.ereignisse.clear()

## Was liegt unter dem Finger? Erst das Feld, dann die Bilder, die über ihr Feld hinausragen
func _finde(p: Vector2) -> Variant:
	var f := feld_bei(p)
	var w := (p - g / 2) / zoom + kam
	# Wolken: das Schild oder irgendein Feld darunter
	var pusten := dorf.frei.has("wolke")
	for z in range(1, Dorf.ZONEN + 1):
		if pusten and not dorf.auf[z] and Rect2(_schild_ort(z) + Vector2(-70, -90) * _schild_mass(), Vector2(140, 140) * _schild_mass()).has_point(w): return z
	if dorf.ist_land(f) and not dorf.sichtbar(f):
		if pusten: return int(dorf.zone[f.y * Dorf.G + f.x])
		return null
	if dorf.belegt.has(f): return dorf.belegt[f]
	var bestes: Variant = null
	var tiefe := -INF
	for b in dorf.bauten:
		var m := welt(dorf.mitte(b))
		var gr := Daten.gross(b.typ)
		if Rect2(m + Vector2(-46, -120) * gr, Vector2(92, 130) * gr).has_point(w) and m.y > tiefe:
			tiefe = m.y
			bestes = b
	for o in dorf.natur:
		var m := welt(Vector2(o.feld) + Vector2(.5, .5))
		if o.typ != "wiese" and o.typ != "teich" and o.typ != "geschenk" and dorf.sichtbar(o.feld) and Rect2(m + Vector2(-40, -120), Vector2(80, 130)).has_point(w) and m.y > tiefe:
			tiefe = m.y
			bestes = o
	return bestes


# ---------- Malen ----------
func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, g), Daten.FARBEN.meer)
	# Wellen, die mit der Insel mitwandern
	for i in 46:
		var w := Vector2(fposmod(i * 733.0, 3600.0) - 1800, fposmod(i * 419.0, 2000.0) - 150)
		var p := bild_von(w + Vector2(sin(zeit * .7 + i) * 10, 0))
		if p.x < -60 or p.y < -20 or p.x > g.x + 60 or p.y > g.y + 20: continue
		draw_line(p - Vector2(22, 0) * zoom, p + Vector2(22, 0) * zoom, Color(1, 1, 1, .16 + .08 * sin(zeit + i * 2.0)), 4 * zoom)

func _male_boden() -> void:
	var c := _bleinwand
	var n := Dorf.G
	var knete := Mal.knetig()
	for y in n:
		for x in n:
			if dorf.ist_land(Vector2i(x, y)): c.draw_colored_polygon(_raute(welt(Vector2(x + .5, y + .5)) + Vector2(0, 20), 1.5), Daten.FARBEN.meer_hell)
	for y in n:
		for x in n:
			var f := Vector2i(x, y)
			if not dorf.ist_land(f): continue
			var m := welt(Vector2(x + .5, y + .5))
			if not dorf.ist_land(f + Vector2i(0, 1)): c.draw_colored_polygon(PackedVector2Array([m + Vector2(-FB, 0), m + Vector2(0, FH), m + Vector2(0, FH + 22), m + Vector2(-FB, 22)]), Daten.FARBEN.kante_a if knete else Color(.86, .7, .42))
			if not dorf.ist_land(f + Vector2i(1, 0)): c.draw_colored_polygon(PackedVector2Array([m + Vector2(0, FH), m + Vector2(FB, 0), m + Vector2(FB, 22), m + Vector2(0, FH + 22)]), Daten.FARBEN.kante_b if knete else Color(.74, .58, .34))
	for y in n:
		for x in n:
			var f := Vector2i(x, y)
			if not dorf.ist_land(f): continue
			var ufer := false
			for yy in range(-1, 2):
				for xx in range(-1, 2):
					if not dorf.ist_land(f + Vector2i(xx, yy)): ufer = true
			var farbe := Color(.99, .9, .62) if ufer else (Color(.52, .85, .31) if (x + y) % 2 == 0 else Color(.47, .81, .28))
			# Knetwelt: eine Wiese wie aus Filz, ohne Schachbrett, mit sanften Flecken
			if knete: farbe = Daten.FARBEN.ufer if ufer else (Daten.FARBEN.wiese as Color).lightened(((x * 7 + y * 13) % 5) * .012)
			c.draw_colored_polygon(_raute(welt(Vector2(x + .5, y + .5)), 1.01), farbe)
	# Grasbüschel und Blümchen, immer an denselben Stellen
	var z := RandomNumberGenerator.new()
	z.seed = 5
	if knete:
		# Filzflecken: helle und dunkle Tupfer, flach gedrückt
		for i in 700:
			var f := Vector2(z.randf_range(1, n - 1), z.randf_range(1, n - 1))
			var gr := z.randf_range(10, 34)
			var hell := z.randf() < .5
			if not dorf.ist_land(Vector2i(f.floor())) or not dorf.ist_land(Vector2i((f + Vector2(.4, .4)).floor())) or not dorf.ist_land(Vector2i((f - Vector2(.4, .4)).floor())): continue
			c.draw_set_transform(welt(f), 0, Vector2(1, .5))
			c.draw_circle(Vector2.ZERO, gr, Color(1, 1, .55, .07) if hell else Color(.1, .35, .05, .06))
		c.draw_set_transform(Vector2.ZERO)
	for i in 150:
		var f := Vector2(z.randf_range(2, n - 2), z.randf_range(2, n - 2))
		var art := z.randi_range(0, 5)
		if not dorf.ist_land(Vector2i(f.floor())): continue
		var m := welt(f)
		if knete:
			# kleine Knetbüschel statt Strichen und Blümchen
			if Daten.planet == 2:
				# Keksplanet: bunte Zuckerstreusel statt Gras
				if art < 3:
					for k in 3: c.draw_circle(m + Vector2(k * 11 - 11, (k * 7 + i) % 9 - 4), 4.5, [Color(.98, .46, .64), Color(1, .82, .25), Color(.45, .6, 1), Color(.9, .2, .25), Color(1, 1, 1)][(i + k * 2) % 5])
			elif art < 2:
				for k in 3: c.draw_circle(m + Vector2(k * 9 - 9, -3 if k == 1 else 0), 6, Color(.42, .66, .2))
			continue
		if art < 3:
			for k in 3: c.draw_line(m + Vector2(k * 5 - 5, 0), m + Vector2(k * 7 - 7, -9), Color(.33, .68, .2), 3, true)
		else: Mal.mitte(c, "blume%d" % (art - 2), m, 16)
	if knete:
		# Knetwelt: Wege aus einem Stück, ohne Naht zwischen den Feldern
		for f: Vector2i in dorf.wege: c.draw_colored_polygon(_raute(welt(Vector2(f) + Vector2(.5, .5)) + Vector2(0, 4), 1.0), Daten.FARBEN.weg_rand)
		for f: Vector2i in dorf.wege: c.draw_colored_polygon(_raute(welt(Vector2(f) + Vector2(.5, .5)), 1.0), Daten.FARBEN.weg)
		for f: Vector2i in dorf.wege:
			for k in 4: c.draw_circle(welt(Vector2(f) + Vector2(.5, .5)) + Vector2(((f.x * 31 + k * 47) % 90) - 45, ((f.y * 17 + k * 29) % 30) - 15), 3.5, Daten.FARBEN.weg_tupfer)
		return
	for f: Vector2i in dorf.wege: c.draw_texture_rect(Mal.bild("weg"), Rect2(welt(Vector2(f) + Vector2(.5, .5)) - Vector2(76, 44) * S, Vector2(152, 88) * S), false)

func _licht(f: Vector2i, farbe: Color) -> void:
	_dinge.draw_texture_rect(Mal.bild("raute"), Rect2(welt(Vector2(f) + Vector2(.5, .5)) - Vector2(66, 34) * S, Vector2(132, 68) * S), false, farbe)

func _male_reichweite(typ: String, f: Vector2i) -> void:
	var D: Dictionary = Daten.BAUTEN[typ]
	if not D.has("sammelt"): return
	var w := int(D.weite)
	for y in range(-w, w + 1):
		for x in range(-w, w + 1):
			if dorf.frei_land(f + Vector2i(x, y)): _licht(f + Vector2i(x, y), Color(1, 1, 1, .2))
	for o in dorf.natur_in_reichweite(f, typ): _licht(o.feld, Color(1, .9, .2, .75))

func _male_dinge() -> void:
	var c := _dinge
	var stellt := (modus == "bau" or modus == "versetzen") and vorschau.x >= 0
	# Nur malen, was im Bild ist
	var sicht := Rect2(kam - g / 2 / zoom, g / zoom).grow_individual(140, 80, 140, 460)
	if modus != "":
		# Beim Bauen leuchten alle freien Felder
		var raute := Mal.bild("raute")
		var hell := .26 + .06 * sin(zeit * 3)
		for y in Dorf.G:
			for x in Dorf.G:
				var k := Vector2i(x, y)
				if not dorf.frei_land(k) or (dorf.belegt.has(k) and not (modus == "versetzen" and dorf.belegt[k] == gewaehlt)): continue
				var m := welt(Vector2(k) + Vector2(.5, .5))
				if sicht.has_point(m): c.draw_texture_rect(raute, Rect2(m - Vector2(57, 28.5) * S, Vector2(114, 57) * S), false, Color(1, 1, 1, hell))
	if stellt:
		_male_reichweite(bautyp, vorschau)
		for k in dorf.felder_ab(vorschau, Daten.gross(bautyp)): _licht(k, Color(.3, 1, .3, .8) if passt() else Color(1, .35, .3, .8))
	elif gewaehlt is Dorf.Bau:
		var b: Dorf.Bau = gewaehlt
		_male_reichweite(b.typ, b.feld)
		for k in dorf.felder(b): _licht(k, Color(1, .95, .3, .85))
	elif gewaehlt is Dorf.Natur: _licht((gewaehlt as Dorf.Natur).feld, Color(1, .95, .3, .85))
	var l: Array = []
	for o in dorf.natur:
		if sicht.has_point(welt(Vector2(o.feld))) and dorf.sichtbar(o.feld): l.append([o.feld.x + o.feld.y + 1.0, o])
	for b in dorf.bauten:
		var m := dorf.mitte(b)
		if sicht.has_point(welt(m)): l.append([m.x + m.y, b])
	for p in dorf.pidis:
		if sicht.has_point(welt(p.pos)): l.append([p.pos.x + p.pos.y - .02, p])
	for ga in dorf.gaeste:
		if ga.uhr <= 0 or ga.tat != "hin":
			if sicht.has_point(welt(ga.pos)): l.append([ga.pos.x + ga.pos.y - .02, ga])
	l.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	for e: Array in l:
		if e[1] is Dorf.Natur: _male_natur(c, e[1])
		elif e[1] is Dorf.Bau: _male_bau(c, e[1])
		elif e[1] is Dorf.Gast: _male_gast(c, e[1])
		else:
			if probe: _ton = Probe.ton_von(probe.schluessel(e[1]))      # jede Figur hat ihre Farbe
			_male_pidi(c, e[1])
			_ton = Color.WHITE
	if stellt:
		var gr := Daten.gross(bautyp)
		var m := welt(Vector2(vorschau) + Vector2.ONE * gr * .5)
		var stufe := (gewaehlt as Dorf.Bau).stufe if modus == "versetzen" else 1
		var hoch := Vector2(0, -18.0 if _greift else -6 - 4 * sin(zeit * 5))
		Mal.male(c, Daten.bild(bautyp, stufe), m - (ANKER if gr == 1 else ANKER2) + hoch, Color(1, 1, 1, .92) if passt() else Color(1, .5, .5, .75))
		# Vier Pfeile: Das hier lässt sich verschieben
		var o := m + Vector2(0, -150.0 * gr - 34) + hoch
		var weit := 1.0 + .12 * sin(zeit * 6)
		for w in 4:
			var v := Vector2.RIGHT.rotated(w * PI / 2)
			for q: Array in [[5.0, Mal.TINTE], [0.0, Color.WHITE]]:
				var d: float = q[0]
				c.draw_line(o + v * 8, o + v * (22 * weit + d * .4), q[1], 8 + d * 1.6)
				c.draw_colored_polygon(PackedVector2Array([o + v * (36 * weit + d * 1.5), o + v * 20 * weit + v.orthogonal() * (11 + d), o + v * 20 * weit - v.orthogonal() * (11 + d)]), q[1])
	_male_wolken(c, sicht)
	if _zeiger_uhr > 0:
		var q := welt(Vector2(zeiger) + Vector2(.5, .5)) + Vector2(0, -190 - absf(sin(zeit * 4)) * 22)
		c.draw_colored_polygon(PackedVector2Array([q + Vector2(-34, -34), q + Vector2(34, -34), q + Vector2(0, 16)]), Mal.TINTE)
		c.draw_colored_polygon(PackedVector2Array([q + Vector2(-22, -28), q + Vector2(22, -28), q + Vector2(0, 6)]), Mal.GELB)
		_licht(zeiger, Color(1, .9, .2, .5 + .3 * sin(zeit * 6)))
	if probe: _male_probe(c, sicht)
	else:
		for b in dorf.bauten:
			if sicht.has_point(welt(dorf.mitte(b))): _male_zeichen(c, b)
	for s in schweben:
		var t: float = s.t
		var p := welt(s.pos) + Vector2(0, -float(s.hoch) - 46 * ease(minf(t / 1.2, 1), .4))
		var gr := minf(1, t * 8) * (1 - smoothstep(1.4, 1.7, t))
		if _linse() and s.rechnung != "":
			Mal.schild(c, s.rechnung, p, int(26 * gr) + 1)
			Mal.mitte(c, "d_" + str(s.ding), p - Vector2(Mal.breite(s.rechnung, 26) / 2 + 34, 0), 40 * gr)
		elif s.bild != "": Mal.mitte(c, s.bild, p, 44 * gr)
		elif s.text != "":
			Mal.mitte(c, "d_" + str(s.ding), p + Vector2(-22, 0), 34 * gr)
			Mal.schreib(c, s.text, p + Vector2(20, 0), 30, Color.WHITE, 8, null, gr)

## Probe: Händlerballon, Hütten, die noch zuschauen wollen, und die Wünsche der Pidis als Blasen über ihren Köpfen
func _male_probe(c: CanvasItem, sicht: Rect2) -> void:
	var m := probe.markt()
	if m and _ballon > 0:
		var o := welt(dorf.mitte(m))
		var hoch := (1 - ease(_ballon, .4)) * 1000
		Mal.stell(c, "s_ballon", o + Vector2(-10, -58 - hoch + sin(zeit * 1.4) * 5), 220)
		if _ballon >= 1: Spielbild.pidi(c, o + Vector2(52, 26), .8, Wippenspiel.HAENDLER, zeit + 2.0)
	var mass := clampf(.8 / zoom, 1, 1.8)
	if not bool(probe.gelernt.sammler.fertig):
		for b in dorf.bauten:
			if not dorf.ist_sammler(b) or not sicht.has_point(welt(dorf.mitte(b))): continue
			# Die Hütte schaut zu: drei Körbe, dann kann sie es selbst
			var o := welt(dorf.mitte(b)) + Vector2(0, -150 - absf(sin(zeit * 2.4)) * 5)
			Mal.kasten(c, Rect2(o - Vector2(52, 22) * mass, Vector2(104, 44) * mass), Mal.CREME, int(20 * mass), 3, 4)
			for i in Probe.LERN_RUNDEN:
				var da := i < int(probe.gelernt.sammler.zahl)
				Mal.mitte(c, "s_korb_voll" if da else "s_korb", o + Vector2(-32 + i * 32, 0) * mass, 15 * mass, Color.WHITE if da else Color(1, 1, 1, .5))
	for w in probe.wuensche:
		var p := probe.pidi_von(str(w.wer))
		if not p or not sicht.has_point(welt(p.pos)): continue
		var o := welt(p.pos) + Vector2(0, -92 - 34 * mass - absf(sin(zeit * 3 + int(w.nr))) * 6)
		Mal.kasten(c, Rect2(o - Vector2(34, 32) * mass, Vector2(68, 62) * mass), Mal.CREME, int(22 * mass), 3, 4)
		c.draw_colored_polygon(PackedVector2Array([o + Vector2(-10, 27) * mass, o + Vector2(10, 27) * mass, o + Vector2(0, 42) * mass]), Mal.CREME)
		Spielbild.zeichen(c, probe.zeichen(w), o - Vector2(0, 2) * mass, 44 * mass)

func _schild_mass() -> float: return clampf(.8 / zoom, 1, 2.3)

## Wo das Schild einer Wolke schwebt (Weltpunkt)
func _schild_ort(z: int) -> Vector2: return welt(Vector2(dorf.zmitte[z]) + Vector2(.5, .5)) + Vector2(0, -70)

## Wolkendecke über allem, was noch nicht entdeckt ist. Eine weggepustete Wolke treibt auseinander.
func _male_wolken(c: CanvasItem, sicht: Rect2) -> void:
	var rand := Mal.bild("punkt")
	var bausch := Mal.bild("nebel")
	# Knetwelt: Die Wolkendecke besteht aus gerollten Knetklumpen in drei Formen
	var klumpen: Array[Texture2D] = []
	if Mal.stil == "k4":
		for i in 3: klumpen.append(Mal.bild("nebel%d" % (i + 1)))
	var weit := sicht.grow(120)
	for lauf in 2:
		for z in range(1, Dorf.ZONEN + 1):
			var t := float(lueften.get(z, -1.0))
			if dorf.auf[z] and t < 0: continue
			var fort := clampf(t / 1.3, 0, 1) if t >= 0 else 0.0
			var mitte := welt(Vector2(dorf.zmitte[z]) + Vector2(.5, .5))
			for f: Vector2i in _wolkenfelder[z]:
				var m := welt(Vector2(f) + Vector2(.5, .5))
				if not weit.has_point(m): continue
				var h := float((f.x * 7 + f.y * 13) % 10)
				var r := (66.0 + h * 1.6) * (1 - fort * .7)
				var p := m + Vector2((h - 4.5) * 2.2, -30 + sin(zeit * .9 + h * 1.7) * 3.5)
				if fort > 0: p += ((m - mitte).normalized() * 210 + Vector2(0, -90)) * ease(fort, .5)
				if lauf == 0 and Mal.knetig(): c.draw_texture_rect(Mal.weich(), Rect2(m + Vector2(-r * 1.15, -r * .5 + 12), Vector2(r * 2.3, r * 1.25)), false, Color(.06, .2, .32, .3 * clampf(1 - fort * 4, 0, 1)))    # Knetwelt: weicher Schatten am Boden statt Umriss
				elif lauf == 0: c.draw_texture_rect(rand, Rect2(p - Vector2(r + 6, r + 6), Vector2(r + 6, r + 6) * 2), false, Color(Mal.TINTE, clampf(1 - fort * 4, 0, 1)))
				elif klumpen.is_empty(): c.draw_texture_rect(bausch, Rect2(p - Vector2(r, r), Vector2(r, r) * 2), false, Color(1, 1, 1, 1 - fort))
				else: c.draw_texture_rect(klumpen[(f.x * 5 + f.y * 3) % 3], Rect2(p - Vector2(r, r), Vector2(r, r) * 2), false, Color(Daten.FARBEN.wolke, 1 - fort))
	# Schilder: Was liegt darunter, was kostet es? Volle Stücke = schon im Lager
	var ziel := 0
	if dorf.wunsch < Daten.WUENSCHE.size() and str(Daten.WUENSCHE[dorf.wunsch].art) == "sicht": ziel = dorf.wolke_mit(str(Daten.WUENSCHE[dorf.wunsch].ding))
	for z in range(1, Dorf.ZONEN + 1):
		if dorf.auf[z] or not dorf.frei.has("wolke"): continue
		var geht := dorf.kann_entdecken(z)
		var p := _schild_ort(z) + Vector2(0, sin(zeit * (5.0 if geht else 2.0) + z) * (7.0 if geht else 3.0))
		if not sicht.grow(60).has_point(p): continue
		var k := dorf.kosten_wolke(z)
		var hat := {}
		for d: String in k: hat[d] = dorf.verfuegbar(d)
		var gewaehlt_ := gewaehlt is int and int(gewaehlt) == z
		# Aus der Ferne wachsen die Schilder mit, damit man sie lesen kann
		Mal.basis = Transform2D(0.0, Vector2.ONE * _schild_mass(), 0.0, p)
		c.draw_set_transform_matrix(Mal.basis)
		male_bedarf(c, Vector2(0, 30), k, hat, 15, Color(1, .9, .4) if geht or gewaehlt_ else Mal.CREME)
		var unter := dorf.unter_wolke(z)
		Mal.kasten(c, Rect2(Vector2(-34, -78), Vector2(68, 68)), Color(1, .9, .4) if geht or gewaehlt_ else Mal.CREME, 34, 4, 4)
		if not unter.is_empty(): Mal.mitte(c, "d_" + unter[0], Vector2(0, -44), 46)
		if z == ziel:
			# Der Wunsch zeigt auf diese Wolke
			var q := Vector2(0, -112 - absf(sin(zeit * 4)) * 18)
			c.draw_colored_polygon(PackedVector2Array([q + Vector2(-30, -30), q + Vector2(30, -30), q + Vector2(0, 14)]), Mal.TINTE)
			c.draw_colored_polygon(PackedVector2Array([q + Vector2(-19, -25), q + Vector2(19, -25), q + Vector2(0, 5)]), Mal.GELB)
		Mal.basis = Transform2D.IDENTITY
		c.draw_set_transform_matrix(Mal.basis)

func _male_natur(c: CanvasItem, o: Dorf.Natur) -> void:
	var m := welt(Vector2(o.feld) + Vector2(.5, .5))
	if o.typ == "geschenk":
		# hüpft und wackelt: Tipp mich an!
		var hupf := absf(sin(zeit * 3.2 + o.feld.x)) * 12
		Mal.schatten(c, m + Vector2(0, 4), 40)
		c.draw_set_transform(m - Vector2(0, hupf), sin(zeit * 6.4 + o.feld.x) * .06, Vector2.ONE)
		Mal.male(c, "n_geschenk", -ANKER)
		c.draw_set_transform(Vector2.ZERO)
		return
	Mal.male(c, "n_" + o.typ, m - ANKER)
	var ding: String = Daten.NATUR[o.typ].gibt
	if ding == "": return
	var orte: Array = STUECKE[o.typ]
	var gr := float(STUECK_GR[o.typ])
	var b := Mal.bild("d_" + ding)
	for i in mini(o.stueck, orte.size()): c.draw_texture_rect(b, Rect2(m + orte[i] - Vector2.ONE * gr / 2, Vector2.ONE * gr), false)
	if _linse(): Mal.schild(c, str(o.stueck), m + Vector2(40, -26), 24)

func _male_bau(c: CanvasItem, b: Dorf.Bau) -> void:
	var m := welt(dorf.mitte(b))
	var gr := Daten.gross(b.typ)
	var anker := ANKER if gr == 1 else ANKER2
	var name_ := Daten.bild(b.typ, b.stufe)
	if not b.fertig: name_ = "b_baustelle" if gr == 1 else "b_baustelle2"
	if modus == "versetzen" and b == gewaehlt and vorschau.x >= 0: return
	var s := 1.0
	if wackel.has(b.id): s = 1 + .2 * sin(float(wackel[b.id]) * 16) * exp(-float(wackel[b.id]) * 5)
	c.draw_set_transform(m, 0, Vector2(2 - s, s))
	Mal.male(c, name_, -anker, Color.WHITE if b.an else Color(.72, .74, .82))
	c.draw_set_transform(Vector2.ZERO)
	if b.fertig and not dorf.ist_lager(b) and (zoom >= .78 or b == gewaehlt or _linse()):
		# Fertige Ware: je Sorte eine Zehnerkiste vor dem Haus. Nur aus der Nähe, sonst wird das Dorf unübersichtlich
		var k := 0
		for d: String in b.lager:
			var n := int(b.lager[d])
			while true:
				Mal.kiste(c, m + Vector2(-30, 28 - k * 34), {d: mini(n, 10)}, 13)
				k += 1
				n -= 10
				if n <= 0 or k >= 3: break
		if dorf.ist_laden(b):
			var ding: String = Daten.BAUTEN[b.typ].verkauft
			var da := int(b.rein.get(ding, 0))
			Mal.kiste(c, m + Vector2(-30, 28), {ding: mini(da, 10)}, 13)
			if da > 10: Mal.kiste(c, m + Vector2(-30, -6), {ding: da - 10}, 13)
			var auf := dorf.laden_offen() and b.an and b.arbeiter != null
			Mal.schild(c, "Offen" if auf else "Zu", m + Vector2(46, -8), 17, Color(.7, .95, .6) if auf else Color(1, .76, .7))
	if b.typ == "rampe" and b.fertig and (not dorf.gestartet or rakete < 50):
		var hoch := maxf(rakete, 0) ** 2.4 * 26
		var ruettel := Vector2(sin(zeit * 60) * 2, 0) if rakete >= 0 else Vector2.ZERO
		Mal.rakete(c, m + Vector2(0, -150 - hoch) + ruettel, 250, 0, Vector2.ONE, 1.0 if rakete >= 0 else 0.0, zeit)

## Ein Gast ist ein Pidi in einer anderen Farbe. Nach dem Einkauf trägt er seine Kekse zur Kapsel
func _male_gast(c: CanvasItem, ga: Dorf.Gast) -> void:
	var p := Dorf.Pidi.new()
	p.id = ga.id
	p.pos = ga.pos
	p.pfad = ga.pfad
	p.blick = ga.blick
	p.hoch = ga.hoch
	p.tat = "gast"
	if ga.tat == "weg" and ga.hat > 0:
		p.ding = "keks"
		p.zahl = mini(ga.hat, 5)
	_ton = GAST_TON[ga.id % GAST_TON.size()]
	_male_pidi(c, p)
	_ton = Color.WHITE
	# Wunschblase: so viele Kekse möchte der Gast
	if ga.tat == "wartet":
		var m := welt(ga.pos) + Vector2(0, -92 - absf(sin(zeit * 3 + ga.id)) * 4)
		var breit := ga.will * 17.0 + 16
		Mal.kasten(c, Rect2(m - Vector2(breit / 2, 15), Vector2(breit, 30)), Mal.CREME, 14, 3, 3)
		for i in ga.will: Mal.mitte(c, "d_keks", m + Vector2((i - (ga.will - 1) / 2.0) * 17, 0), 20)

var _ton := Color.WHITE      # Farbe, in der der nächste Pidi gemalt wird

func _male_pidi(c: CanvasItem, p: Dorf.Pidi) -> void:
	var fuss := welt(p.pos)
	var h := 0.0
	var werkelt := p.tat == "baue" or p.tat == "pfluecke" or (p.tat == "da" and p.arbeit and dorf.ist_werk(p.arbeit) and dorf.sorge(p.arbeit) == "")
	if not p.pfad.is_empty(): h = absf(sin(zeit * 11 + p.id)) * 6
	elif werkelt: h = absf(sin(zeit * 8 + p.id)) * 9
	var farbe := Color(.78, .84, 1) if p.heim and p.heim.hungrig else _ton
	if Mal.ist_k4("pidi_v"):
		_male_pidi_k4(c, p, fuss, werkelt)
		return
	Mal.schatten(c, fuss, 34)
	var name_ := "pidi_helm" if p.arbeit and p.arbeit.typ == "stein" else "pidi"
	Mal.stell(c, name_, fuss - Vector2(0, h), 54, farbe, Vector2(p.blick, 1))
	if p.zahl > 0:
		var b := Mal.bild("d_" + p.ding)
		for i in p.zahl: c.draw_texture_rect(b, Rect2(fuss + Vector2(-11, -76 - h - i * 13), Vector2(22, 22)), false)
	if p.tat == "baue": Mal.mitte(c, "z_hammer", fuss + Vector2(20 * p.blick, -40 - h), 30, Color.WHITE, Vector2.ONE, sin(zeit * 14) * .6)

const PIDI_K4 := .8      # so groß steht das gerenderte Modell im Dorf
var _pk := {}            # je Pidi: [Drehung -1 bis 1, Schwung 0 bis 1, letzte Zeit]

## Pidi als gerendertes Modell nach Ercans Zeichnung. Gerendert sind nur der Körper (Lider, Blick, vorn, hinten), die Faust und der Schatten.
## Alles andere rechnet das Spiel in jedem Bild neu, es läuft stufenlos: Hüpfen, Stauchen und Strecken wie Knete, Neigen, Atmen, Umdrehen.
## Die Hände schweben frei neben dem Körper (wie bei Rayman) und ziehen ihm beim Hüpfen nach.
func _male_pidi_k4(c: CanvasItem, p: Dorf.Pidi, fuss: Vector2, werkelt: bool) -> void:
	var laeuft := not p.pfad.is_empty()
	var z: Array = _pk.get(p.id, [p.blick, 0.0, zeit])
	var dt := clampf(zeit - float(z[2]), 0.0, .1)
	z[0] = move_toward(float(z[0]), p.blick, dt * 9.0)                                  # dreht sich weich um
	z[1] = move_toward(float(z[1]), 1.0 if laeuft or werkelt else 0.0, dt * 5.0)       # hüpft weich an und läuft weich aus
	z[2] = zeit
	_pk[p.id] = z
	var dreh := float(z[0])
	var schwung := float(z[1])
	var trag := p.zahl > 0
	var t := zeit + p.id * .37
	var f := pidi_form(t, schwung, trag)                 # [Höhe 0 bis 1, Streckung, Neigung]
	var f2 := pidi_form(t - .085, schwung, trag)         # die Hände ziehen dem Körper nach
	var hub := 9.0 if trag else 15.0
	var hoch := float(f[0])
	var sprung := hoch * hub * schwung
	var s := float(f[1])
	var ri := 1.0 if dreh >= 0.0 else -1.0
	var neig := float(f[2]) * ri
	var hinten := p.hoch and laeuft
	var n := "pidi_h" if hinten else "pidi_v"
	if not hinten:
		if trag: n = "pidi_v_hoch"       # schaut zum Turm hoch
		elif schwung < .05:
			# steht: blinzelt alle paar Sekunden, schaut sich ab und zu um
			var tb := fposmod(t, 3.1 + (p.id % 5) * .37)
			var tg := fposmod(t, 7.3 + (p.id % 3))
			if tb < .05 or (tb >= .11 and tb < .16): n = "pidi_v_zu1"
			elif tb < .11: n = "pidi_v_zu2"
			elif tg > 5.0 and tg < 5.9: n = "pidi_v_l"
			elif tg > 6.2 and tg < 6.9: n = "pidi_v_r"
	var m: Dictionary = Mal.kopf_k4
	var k := PIDI_K4
	var feld := Rect2(-Vector2(m.stand[0], m.stand[1]), Vector2(m.bild[0], m.bild[1]))
	# Schatten: wandert mit der Sprunghöhe vom Körper weg und wird kleiner und blasser
	c.draw_set_transform(fuss + Vector2(sprung * .55, -sprung * .2), 0, Vector2.ONE * k * (1.0 - .2 * hoch * schwung))
	c.draw_texture_rect(Mal.bild("pidi_schatten"), feld, false, Color(1, 1, 1, 1.0 - .35 * hoch * schwung))
	# Hände: eigene Bilder ohne Arm, in Ruhe eng am Körper und so groß wie in Ercans Zeichnung. x zeigt in Blickrichtung
	var nach := float(f2[0]) * hub * schwung * 1.25
	var schweb := sin(t * 2.3) * 1.3 * (1.0 - schwung)
	var pendel := sin(t * TAU / (.5 if trag else .46)) * 2.5 * schwung
	var nah := (Vector2(m.nah[0], m.nah[1]) + Vector2(pendel, schweb)) * k - Vector2(0, nach)
	var fern := (Vector2(m.fern[0], m.fern[1]) + Vector2(-pendel, -schweb)) * k - Vector2(0, nach)
	if hinten:      # von hinten sind die Seiten vertauscht: Die rechte Hand liegt rechts vorn am Körper zum Betrachter, die linke links dahinter
		nah = (Vector2(-m.nah[0], m.nah[1]) + Vector2(-pendel, schweb)) * k - Vector2(0, nach)
		fern = (Vector2(-m.fern[0], m.fern[1]) + Vector2(pendel, -schweb)) * k - Vector2(0, nach)
	var kopf := float(m.kopf) * s * k + sprung
	if trag:                       # stützen den Turm auf dem Kopf
		nah = Vector2(-13 * k, -kopf - 5)
		fern = Vector2(13 * k, -kopf - 7)
	elif p.tat == "baue": nah = Vector2(21 * k, -30 * k - sprung + sin(zeit * 14) * 3)
	elif p.tat == "pfluecke":      # greifen abwechselnd nach oben
		nah = Vector2(13, -50 + sin(t * 9.0) * 5) * k
		fern = Vector2(23, -46 - sin(t * 9.0) * 5) * k
	var hand := Mal.bild("pidi_hand_h" if hinten else "pidi_hand_v")
	var hg := float(m.hand)
	_male_hand(c, hand, fuss, fern, dreh, -ri if hinten else ri, k * .92, hg)
	var breit := ri * (.6 + .4 * absf(dreh)) / sqrt(s)      # beim Umdrehen kurz schmal, nie ein Strich
	c.draw_set_transform(fuss - Vector2(0, sprung), neig, Vector2(breit, s) * k)
	c.draw_texture_rect(Mal.bild(n), feld, false, _ton)
	c.draw_set_transform(Vector2.ZERO)
	if trag:
		var b := Mal.bild("d_" + p.ding)
		for i in p.zahl:
			var wack := sin(t * 9.0 - i * .7) * .9 * (i + 1) * schwung           # der Turm schwankt, oben mehr als unten
			c.draw_texture_rect(b, Rect2(fuss + Vector2(-11 + wack, -kopf - 19 - i * 13), Vector2(22, 22)), false)
	_male_hand(c, hand, fuss, nah, dreh, -ri if hinten else ri, k, hg)
	if p.tat == "baue": Mal.mitte(c, "z_hammer", fuss + Vector2(nah.x * dreh, nah.y - 12), 30, Color.WHITE, Vector2(ri, 1), sin(zeit * 14) * .6)

func _male_hand(c: CanvasItem, bild_: Texture2D, fuss: Vector2, ort: Vector2, dreh: float, ri: float, gr: float, hg: float) -> void:
	c.draw_set_transform(fuss + Vector2(ort.x * dreh, ort.y), 0, Vector2(ri, 1) * gr)
	c.draw_texture_rect(bild_, Rect2(-hg / 2, -hg / 2, hg, hg), false, _ton)
	c.draw_set_transform(Vector2.ZERO)

## Form von Pidi zur Zeit t: [Höhe 0 bis 1, Streckung, Neigung]. Ein Hüpfer hat Bodenzeit (stauchen) und Flug (strecken),
## die Übergänge sind stetig. schwung blendet zwischen Stehen (atmen, wiegen) und Hüpfen
static func pidi_form(t: float, schwung: float, trag: bool) -> Array:
	const BODEN := .28
	var ph := fposmod(t / (.5 if trag else .46), 1.0)
	var hoch := 0.0
	var s := 1.0
	var neig := 0.0
	if ph < BODEN:
		var k := ph / BODEN
		s = 1.15 - .42 * sin(k * PI)        # staucht sich kräftig wie Knete
		neig = -.07 + .14 * smoothstep(0.0, 1.0, k)
	else:
		var u := (ph - BODEN) / (1.0 - BODEN)
		hoch = 4.0 * u * (1.0 - u)
		s = 1.0 + .15 * absf(1.0 - 2.0 * u)
		neig = .07 * (1.0 - 2.0 * u)
	return [hoch, lerpf(1.0 + .022 * sin(t * 2.3), s, schwung), lerpf(.025 * sin(t * 1.1), neig, schwung)]

## Schilder über den Gebäuden: Was fehlt auf der Baustelle? Wo klemmt es?
func _male_zeichen(c: CanvasItem, b: Dorf.Bau) -> void:
	var gr := Daten.gross(b.typ)
	var kopf := welt(dorf.mitte(b)) + Vector2(0, -98 if not b.fertig else (-150 if gr == 1 else -330))
	if modus == "versetzen" and b == gewaehlt and vorschau.x >= 0: return
	if b.baustelle:
		if b.fertig: Mal.mitte(c, "z_hammer", kopf + Vector2(52, 40), 34, Color.WHITE, Vector2.ONE, sin(zeit * 6) * .4)
		male_bedarf(c, kopf, dorf.kosten(b), b.geliefert, 17)
	elif b.typ == "rampe" and not b.betankt and not dorf.gestartet: male_bedarf(c, kopf, Daten.BAUTEN.rampe.tank, b.rein, 17)
	elif b.hungrig:
		var f := dorf.fehlt_essen(b)
		var soll := {}
		for art: String in f: soll[Daten.FRUCHT[0] if art == "frucht" else art] = f[art]
		male_bedarf(c, kopf + Vector2(0, sin(zeit * 4) * 4), soll, {}, 22, Color(1, .86, .8))
	else:
		var s := dorf.sorge(b)
		if s == "" or ((s == "leer" or (s == "voll" and not _stau)) and not _linse() and b != gewaehlt): return
		var p := kopf + Vector2(0, 10 + sin(zeit * 3 + b.id) * 4)
		Mal.kasten(c, Rect2(p - Vector2(27, 50), Vector2(54, 50)), Mal.CREME, 14, 3, 3)
		match s:
			"pidi":
				Mal.mitte(c, "pidi", p + Vector2(0, -25), 36, Color(1, 1, 1, .35))
				Mal.schreib(c, "?", p + Vector2(0, -25), 30, Mal.ROT, 6)
			"voll": Mal.mitte(c, "z_kiste", p + Vector2(0, -25), 34)
			"aus": Mal.schreib(c, "Zz", p + Vector2(0, -25), 26, Mal.BLAU)
			"zu":
				# zugebaut: Weg mit Fragezeichen
				c.draw_texture_rect(Mal.bild("weg"), Rect2(p + Vector2(-22, -36), Vector2(44, 25)), false)
				Mal.schreib(c, "?", p + Vector2(0, -26), 30, Mal.ROT, 6)
			"fern":
				Mal.mitte(c, "d_" + str(Daten.BAUTEN[b.typ].sammelt[0]), p + Vector2(0, -25), 34, Color(1, 1, 1, .4))
				Mal.schreib(c, "?", p + Vector2(0, -25), 30, Mal.ROT, 6)
			"leer":
				var rein: Dictionary = dorf.rezept(b).rein
				for d: String in rein:
					if int(b.rein.get(d, 0)) < int(rein[d]):
						Mal.mitte(c, "d_" + d, p + Vector2(0, -25), 34, Color(1, 1, 1, .4))
						break

## Tafel mit Stücken: gelieferte voll, fehlende blass. unten = Mitte der Unterkante
static func male_bedarf(c: CanvasItem, unten: Vector2, soll: Dictionary, hat: Dictionary, gr: float, farbe := Mal.CREME) -> void:
	var breit := 0.0
	var hoch := 0.0
	for d: String in soll:
		var s := Mal.stuecke_gr(int(soll[d]), gr)
		breit = maxf(breit, s.x)
		hoch += s.y + 3
	if hoch == 0: return
	var r := Rect2(unten - Vector2(breit / 2 + 9, hoch + 13), Vector2(breit + 18, hoch + 13))
	Mal.kasten(c, r, farbe, 12, 3, 3)
	var y := r.position.y + 8
	for d: String in soll:
		Mal.stuecke(c, Vector2(r.position.x + 9, y), d, int(soll[d]), int(hat.get(d, 0)), gr)
		y += Mal.stuecke_gr(int(soll[d]), gr).y + 3
