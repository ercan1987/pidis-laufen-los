class_name Insel
extends Schirm
## Planet 1 als Bild: Insel in Schrägsicht, Kamera und Zeiger. Die Regeln stecken in Dorf, Leisten und Tafeln in Anzeige.

const K := .75                      # Auflösung des einmal gemalten Bodens
const FB := 80.0                    # halbe Feldbreite in Weltpunkten. Die Bilder sind für 64 gezeichnet: So bleibt Luft zwischen den Gebäuden
const FH := 40.0                    # halbe Feldhöhe
const S := FB / 64.0                # Maß für alles, was genau ein Feld bedecken soll
const ANKER := Vector2(96, 200)     # Feldmitte in einem Bild für 1 Feld
const ANKER2 := Vector2(192, 380)   # Mitte der vier Felder in einem Bild für 2 x 2
const WASSER := Color(.2, .6, .9)
## Wo die Stücke an einem Vorkommen hängen oder liegen
const STUECKE := {
	apfelbaum = [Vector2(-26, -84), Vector2(22, -90), Vector2(-4, -116), Vector2(32, -62), Vector2(-36, -58)],
	busch = [Vector2(-24, -22), Vector2(22, -24), Vector2(0, -46)],
	wiese = [Vector2(-16, -20), Vector2(18, -12)],
	tanne = [Vector2(-34, 4), Vector2(-14, 14), Vector2(10, 14), Vector2(32, 4)],
	fels = [Vector2(-40, 2), Vector2(-26, 12), Vector2(-8, 18), Vector2(12, 18), Vector2(30, 12), Vector2(42, 2)],
}
const STUECK_GR := {apfelbaum = 24, busch = 22, wiese = 30, tanne = 24, fels = 19}

var dorf: Dorf
var kam := Vector2.ZERO             # Weltpunkt in der Bildmitte
var zoom := .9
var modus := ""                     # "", bau, weg, versetzen
var bautyp := ""
var vorschau := Vector2i(-1, -1)    # Feld, auf dem das neue Gebäude probeweise steht
var gewaehlt: Variant = null        # Dorf.Bau oder Dorf.Natur
var menue := false
var liste := false
var jubel := false                  # Tafel nach dem Raketenstart
var schweben: Array[Dictionary] = []
var wackel := {}                    # Gebäude-Nummer -> Sekunden seit dem Plopp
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


static func neu(m: Main) -> Insel:
	var s := Insel.new()
	s.main = m
	s.dorf = Stand.dorf_laden()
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
	add_child(anzeige)
	dorf.ereignisse.clear()

func ordne() -> void:
	if _erstes:
		_erstes = false
		zoom = .66 if hochkant else .9
	zoom = clampf(zoom, _zoom_min(), 1.7)
	if anzeige: anzeige.ordne()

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
	_ereignisse()
	for s in schweben: s.t += dt
	schweben = schweben.filter(func(s: Dictionary) -> bool: return s.t < 1.7)
	for k: int in wackel.keys():
		wackel[k] += dt
		if wackel[k] > 1.2: wackel.erase(k)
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
		Stand.dorf_sichern(dorf)
	anzeige.ordne()
	_welt.position = g / 2 - kam * zoom
	_welt.scale = Vector2.ONE * zoom
	queue_redraw()
	_dinge.queue_redraw()
	anzeige.queue_redraw()

func _ereignisse() -> void:
	for e in dorf.ereignisse:
		match str(e.art):
			"plus":
				schwebe(e.bau, "+%d" % e.zahl, e.ding, "%d + %d = %d" % [e.vorher, e.zahl, e.vorher + e.zahl])
				Klang.spiele("plopp", -6)
			"minus":
				if Stand.linse: schwebe(e.bau, "", e.ding, "%d − %d = %d" % [e.vorher, e.zahl, e.vorher - e.zahl])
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
				Stand.dorf_sichern(dorf)
			"tuefteln":
				Klang.spiele("sieg", -4)
				anzeige.wunsch_blitz = 1.0
			"neu": anzeige.neu_blitz = 6.0
			"betankt": Klang.spiele("stern")
			"weg": boden_neu()
			"start":
				rakete = 0.0
				gewaehlt = null
				Klang.spiele("schub")
				Klang.spiele("sieg")
				Stand.dorf_sichern(dorf)
	dorf.ereignisse.clear()

func schwebe(b: Dorf.Bau, text: String, ding: String, rechnung: String, bild := "") -> void:
	var s := {pos = dorf.mitte(b), hoch = 150.0 if Daten.gross(b.typ) == 1 else 300.0, text = text, ding = ding, bild = bild, rechnung = rechnung, t = 0.0}
	for a in schweben:
		if (a.pos as Vector2) == (s.pos as Vector2) and a.t < .5: s.hoch = float(s.hoch) + 34
	schweben.append(s)


# ---------- Zeiger ----------
func rad(f: float, um: Vector2) -> void:
	var w := (um - g / 2) / zoom + kam
	zoom = clampf(zoom * f, _zoom_min(), 1.7)
	kam = w - (um - g / 2) / zoom
	_begrenze()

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

func abbruch() -> void:
	super()
	_greift = false
	_unten = false
	_gezogen = true

func beginn(p: Vector2) -> void:
	_unten = true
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
			menue = false
			liste = false
			var neu_: Variant = _finde(p)
			gewaehlt = null if neu_ == gewaehlt else neu_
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
	if modus == "versetzen": dorf.versetze(gewaehlt, vorschau)
	else: dorf.baue(bautyp, vorschau)
	modus = ""
	vorschau = Vector2i(-1, -1)

func waehle_bau(typ: String) -> void:
	if (typ == "baumhaus" or typ == "rampe") and dorf.zahl_alle(typ) > 0: return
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
	Stand.dorf_sichern(dorf)
	main.zeige_karte()

## Was liegt unter dem Finger? Erst das Feld, dann die Bilder, die über ihr Feld hinausragen
func _finde(p: Vector2) -> Variant:
	var f := feld_bei(p)
	if dorf.belegt.has(f): return dorf.belegt[f]
	var w := (p - g / 2) / zoom + kam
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
		if o.typ != "wiese" and o.typ != "teich" and Rect2(m + Vector2(-40, -120), Vector2(80, 130)).has_point(w) and m.y > tiefe:
			tiefe = m.y
			bestes = o
	return bestes


# ---------- Malen ----------
func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, g), WASSER)
	# Wellen, die mit der Insel mitwandern
	for i in 46:
		var w := Vector2(fposmod(i * 733.0, 3600.0) - 1800, fposmod(i * 419.0, 2000.0) - 150)
		var p := bild_von(w + Vector2(sin(zeit * .7 + i) * 10, 0))
		if p.x < -60 or p.y < -20 or p.x > g.x + 60 or p.y > g.y + 20: continue
		draw_line(p - Vector2(22, 0) * zoom, p + Vector2(22, 0) * zoom, Color(1, 1, 1, .16 + .08 * sin(zeit + i * 2.0)), 4 * zoom)

func _male_boden() -> void:
	var c := _bleinwand
	var n := Dorf.G
	for y in n:
		for x in n:
			if dorf.ist_land(Vector2i(x, y)): c.draw_colored_polygon(_raute(welt(Vector2(x + .5, y + .5)) + Vector2(0, 20), 1.5), Color(.36, .76, .96))
	for y in n:
		for x in n:
			var f := Vector2i(x, y)
			if not dorf.ist_land(f): continue
			var m := welt(Vector2(x + .5, y + .5))
			if not dorf.ist_land(f + Vector2i(0, 1)): c.draw_colored_polygon(PackedVector2Array([m + Vector2(-FB, 0), m + Vector2(0, FH), m + Vector2(0, FH + 22), m + Vector2(-FB, 22)]), Color(.86, .7, .42))
			if not dorf.ist_land(f + Vector2i(1, 0)): c.draw_colored_polygon(PackedVector2Array([m + Vector2(0, FH), m + Vector2(FB, 0), m + Vector2(FB, 22), m + Vector2(0, FH + 22)]), Color(.74, .58, .34))
	for y in n:
		for x in n:
			var f := Vector2i(x, y)
			if not dorf.ist_land(f): continue
			var ufer := false
			for yy in range(-1, 2):
				for xx in range(-1, 2):
					if not dorf.ist_land(f + Vector2i(xx, yy)): ufer = true
			var farbe := Color(.99, .9, .62) if ufer else (Color(.52, .85, .31) if (x + y) % 2 == 0 else Color(.47, .81, .28))
			c.draw_colored_polygon(_raute(welt(Vector2(x + .5, y + .5)), 1.01), farbe)
	# Grasbüschel und Blümchen, immer an denselben Stellen
	var z := RandomNumberGenerator.new()
	z.seed = 5
	for i in 150:
		var f := Vector2(z.randf_range(2, n - 2), z.randf_range(2, n - 2))
		var art := z.randi_range(0, 5)
		if not dorf.ist_land(Vector2i(f.floor())): continue
		var m := welt(f)
		if art < 3:
			for k in 3: c.draw_line(m + Vector2(k * 5 - 5, 0), m + Vector2(k * 7 - 7, -9), Color(.33, .68, .2), 3, true)
		else: Mal.mitte(c, "blume%d" % (art - 2), m, 16)
	for f: Vector2i in dorf.wege: c.draw_texture_rect(Mal.bild("weg"), Rect2(welt(Vector2(f) + Vector2(.5, .5)) - Vector2(76, 44) * S, Vector2(152, 88) * S), false)

func _licht(f: Vector2i, farbe: Color) -> void:
	_dinge.draw_texture_rect(Mal.bild("raute"), Rect2(welt(Vector2(f) + Vector2(.5, .5)) - Vector2(66, 34) * S, Vector2(132, 68) * S), false, farbe)

func _male_reichweite(typ: String, f: Vector2i) -> void:
	var D: Dictionary = Daten.BAUTEN[typ]
	if not D.has("sammelt"): return
	var w := int(D.weite)
	for y in range(-w, w + 1):
		for x in range(-w, w + 1):
			if dorf.ist_land(f + Vector2i(x, y)): _licht(f + Vector2i(x, y), Color(1, 1, 1, .2))
	for o in dorf.natur_in_reichweite(f, typ): _licht(o.feld, Color(1, .9, .2, .75))

func _male_dinge() -> void:
	var c := _dinge
	var probe := (modus == "bau" or modus == "versetzen") and vorschau.x >= 0
	# Nur malen, was im Bild ist
	var sicht := Rect2(kam - g / 2 / zoom, g / zoom).grow_individual(140, 80, 140, 460)
	if modus != "":
		# Beim Bauen leuchten alle freien Felder
		var raute := Mal.bild("raute")
		var hell := .26 + .06 * sin(zeit * 3)
		for y in Dorf.G:
			for x in Dorf.G:
				var k := Vector2i(x, y)
				if not dorf.ist_land(k) or (dorf.belegt.has(k) and not (modus == "versetzen" and dorf.belegt[k] == gewaehlt)): continue
				var m := welt(Vector2(k) + Vector2(.5, .5))
				if sicht.has_point(m): c.draw_texture_rect(raute, Rect2(m - Vector2(57, 28.5) * S, Vector2(114, 57) * S), false, Color(1, 1, 1, hell))
	if probe:
		_male_reichweite(bautyp, vorschau)
		for k in dorf.felder_ab(vorschau, Daten.gross(bautyp)): _licht(k, Color(.3, 1, .3, .8) if passt() else Color(1, .35, .3, .8))
	elif gewaehlt is Dorf.Bau:
		var b: Dorf.Bau = gewaehlt
		_male_reichweite(b.typ, b.feld)
		for k in dorf.felder(b): _licht(k, Color(1, .95, .3, .85))
	elif gewaehlt is Dorf.Natur: _licht((gewaehlt as Dorf.Natur).feld, Color(1, .95, .3, .85))
	var l: Array = []
	for o in dorf.natur:
		if sicht.has_point(welt(Vector2(o.feld))): l.append([o.feld.x + o.feld.y + 1.0, o])
	for b in dorf.bauten:
		var m := dorf.mitte(b)
		if sicht.has_point(welt(m)): l.append([m.x + m.y, b])
	for p in dorf.pidis:
		if sicht.has_point(welt(p.pos)): l.append([p.pos.x + p.pos.y - .02, p])
	l.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	for e: Array in l:
		if e[1] is Dorf.Natur: _male_natur(c, e[1])
		elif e[1] is Dorf.Bau: _male_bau(c, e[1])
		else: _male_pidi(c, e[1])
	if probe:
		var gr := Daten.gross(bautyp)
		var m := welt(Vector2(vorschau) + Vector2.ONE * gr * .5)
		var stufe := (gewaehlt as Dorf.Bau).stufe if modus == "versetzen" else 1
		var hoch := Vector2(0, -18.0 if _greift else -6 - 4 * sin(zeit * 5))
		c.draw_texture(Mal.bild(Daten.bild(bautyp, stufe)), m - (ANKER if gr == 1 else ANKER2) + hoch, Color(1, 1, 1, .92) if passt() else Color(1, .5, .5, .75))
		# Vier Pfeile: Das hier lässt sich verschieben
		var o := m + Vector2(0, -150.0 * gr - 34) + hoch
		var weit := 1.0 + .12 * sin(zeit * 6)
		for w in 4:
			var v := Vector2.RIGHT.rotated(w * PI / 2)
			for q: Array in [[5.0, Mal.TINTE], [0.0, Color.WHITE]]:
				var d: float = q[0]
				c.draw_line(o + v * 8, o + v * (22 * weit + d * .4), q[1], 8 + d * 1.6)
				c.draw_colored_polygon(PackedVector2Array([o + v * (36 * weit + d * 1.5), o + v * 20 * weit + v.orthogonal() * (11 + d), o + v * 20 * weit - v.orthogonal() * (11 + d)]), q[1])
	for b in dorf.bauten:
		if sicht.has_point(welt(dorf.mitte(b))): _male_zeichen(c, b)
	for s in schweben:
		var t: float = s.t
		var p := welt(s.pos) + Vector2(0, -float(s.hoch) - 46 * ease(minf(t / 1.2, 1), .4))
		var gr := minf(1, t * 8) * (1 - smoothstep(1.4, 1.7, t))
		if Stand.linse and s.rechnung != "":
			Mal.schild(c, s.rechnung, p, int(26 * gr) + 1)
			Mal.mitte(c, "d_" + str(s.ding), p - Vector2(Mal.breite(s.rechnung, 26) / 2 + 34, 0), 40 * gr)
		elif s.bild != "": Mal.mitte(c, s.bild, p, 44 * gr)
		elif s.text != "":
			Mal.mitte(c, "d_" + str(s.ding), p + Vector2(-22, 0), 34 * gr)
			Mal.schreib(c, s.text, p + Vector2(20, 0), 30, Color.WHITE, 8, null, gr)

func _male_natur(c: CanvasItem, o: Dorf.Natur) -> void:
	var m := welt(Vector2(o.feld) + Vector2(.5, .5))
	c.draw_texture(Mal.bild("n_" + o.typ), m - ANKER)
	var ding: String = Daten.NATUR[o.typ].gibt
	if ding == "": return
	var orte: Array = STUECKE[o.typ]
	var gr := float(STUECK_GR[o.typ])
	var b := Mal.bild("d_" + ding)
	for i in mini(o.stueck, orte.size()): c.draw_texture_rect(b, Rect2(m + orte[i] - Vector2.ONE * gr / 2, Vector2.ONE * gr), false)
	if Stand.linse: Mal.schild(c, str(o.stueck), m + Vector2(40, -26), 24)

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
	c.draw_texture(Mal.bild(name_), -anker, Color.WHITE if b.an else Color(.72, .74, .82))
	c.draw_set_transform(Vector2.ZERO)
	if b.fertig and not dorf.ist_lager(b) and (zoom >= .78 or b == gewaehlt or Stand.linse):
		# Fertige Ware: je Sorte eine Zehnerkiste vor dem Haus. Nur aus der Nähe, sonst wird das Dorf unübersichtlich
		var k := 0
		for d: String in b.lager:
			Mal.kiste(c, m + Vector2(-30, 28 - k * 34), {d: b.lager[d]}, 13)
			k += 1
	if b.typ == "rampe" and b.fertig and (not dorf.gestartet or rakete < 50):
		var hoch := maxf(rakete, 0) ** 2.4 * 26
		var ruettel := Vector2(sin(zeit * 60) * 2, 0) if rakete >= 0 else Vector2.ZERO
		Mal.rakete(c, m + Vector2(0, -150 - hoch) + ruettel, 250, 0, Vector2.ONE, 1.0 if rakete >= 0 else 0.0, zeit)

func _male_pidi(c: CanvasItem, p: Dorf.Pidi) -> void:
	var fuss := welt(p.pos)
	var h := 0.0
	var werkelt := p.tat == "baue" or p.tat == "pfluecke" or (p.tat == "da" and p.arbeit and dorf.ist_werk(p.arbeit) and dorf.sorge(p.arbeit) == "")
	if not p.pfad.is_empty(): h = absf(sin(zeit * 11 + p.id)) * 6
	elif werkelt: h = absf(sin(zeit * 8 + p.id)) * 9
	Mal.schatten(c, fuss, 34)
	var name_ := "pidi_helm" if p.arbeit and p.arbeit.typ == "stein" else "pidi"
	var farbe := Color(.78, .84, 1) if p.heim and p.heim.hungrig else Color.WHITE
	Mal.stell(c, name_, fuss - Vector2(0, h), 54, farbe, Vector2(p.blick, 1))
	if p.zahl > 0:
		var b := Mal.bild("d_" + p.ding)
		for i in p.zahl: c.draw_texture_rect(b, Rect2(fuss + Vector2(-11, -76 - h - i * 13), Vector2(22, 22)), false)
	if p.tat == "baue": Mal.mitte(c, "z_hammer", fuss + Vector2(20 * p.blick, -40 - h), 30, Color.WHITE, Vector2.ONE, sin(zeit * 14) * .6)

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
		for art: String in f: soll["apfel" if art == "frucht" else art] = f[art]
		male_bedarf(c, kopf + Vector2(0, sin(zeit * 4) * 4), soll, {}, 22, Color(1, .86, .8))
	else:
		var s := dorf.sorge(b)
		if s == "" or ((s == "leer" or (s == "voll" and not _stau)) and not Stand.linse and b != gewaehlt): return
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
				for d: String in Daten.BAUTEN[b.typ].rein:
					if int(b.rein.get(d, 0)) < int(Daten.BAUTEN[b.typ].rein[d]):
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
