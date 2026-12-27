class_name Wiese
extends Schirm
## Ein Level: Maschinen aufstellen, Horde laufen lassen, dann übernimmt Flug
enum {BAUEN, LAUFEN, FLIEGEN}
var nr := 0
var level: Dictionary
var zustand := BAUEN
var kurve := Curve2D.new()
var orte: Array[float] = []
var belegt: Array[int] = []        # je Station: Index des Teils oder -1
var horde := Horde.new()
var flug: Flug
var schnell := false
var _boden := Standbild.new(_male_boden)
var _vorn := Node2D.new()
var _himmel_h := 200.0
var _leiste := Rect2()
var _karten: Array[Rect2] = []
# Ziehen
var _zieht := -1
var _zieht_von := -1
var _start := Vector2.ZERO
var _wo := Vector2.ZERO
var _gewaehlt := -1
# Lebendiges
var _wackel: Dictionary = {}       # Station -> Restzeit
var _zahl_pop := 0.0
var _zahl_ort := Vector2.ZERO
var _rakete_pop := 0.0
var _quiek: Dictionary = {}
var _funken: Array[Dictionary] = []
var _spruch := ""
var _spruch_zeit := 0.0
var _versuche := 0
var _pannen_zeit := 0.0

static func neu(m: Main, n: int) -> Wiese:
	var w := Wiese.new()
	w.main = m
	w.nr = n
	Level.lade()
	w.level = Level.ALLE[n]
	for t: String in w.level.weg: w.belegt.append(-1)
	return w

func _ready() -> void:
	add_child(_boden)
	add_child(_vorn)
	_vorn.draw.connect(_male_vorn)
	horde.passiert.connect(_passiert)

# ---------- Aufbau ----------
func ordne() -> void:
	_himmel_h = g.y * .24 if hochkant else 206.0
	var leiste_h := 250.0 if hochkant else 134.0
	_leiste = Rect2(0, g.y - leiste_h - r.w, g.x, leiste_h + r.w)
	var oben := _himmel_h + (120.0 if hochkant else 96.0)
	var unten := _leiste.position.y - (60.0 if hochkant else 46.0)
	var h := unten - oben
	var x0 := r.x + 60
	var x1 := g.x - r.z - (120.0 if hochkant else 130.0)
	var p: Array[Vector2] = []
	if hochkant:
		for q: Array in [[0, .02], [.5, .0], [.93, .07], [1.04, .2], [.72, .31], [.3, .34], [.05, .45], [.1, .59], [.42, .66], [.78, .68], [.98, .79], [.93, .97]]: p.append(Vector2(lerpf(x0, x1, q[0]), oben + h * q[1]))
	else:
		for q: Array in [[0, .55], [.13, .2], [.27, .22], [.4, .7], [.54, .84], [.66, .5], [.76, .2], [.88, .3], [1, .82]]: p.append(Vector2(lerpf(x0, x1, q[0]), oben + h * q[1]))
	kurve.clear_points()
	kurve.bake_interval = 6
	for i in p.size():
		var v := (p[mini(i + 1, p.size() - 1)] - p[maxi(i - 1, 0)]) / 6.0
		kurve.add_point(p[i], -v, v)
	orte.clear()
	var n: int = level.weg.size()
	var l := kurve.get_baked_length()
	for i in n: orte.append(lerpf(175, l - 130, (i + .5) / n))
	if flug: flug.passe(g, r)
	if zustand == LAUFEN: zustand = BAUEN   # Drehen des Handys mitten im Lauf: einfach neu aufstellen
	if zustand == BAUEN: _aufstellen()
	_knoepfe()
	_boden.neu(g)

func _knoepfe() -> void:
	knoepfe.clear()
	_karten.clear()
	if zustand == FLIEGEN: return
	ton_knopf()
	knopf("karte", Rect2(r.x + 18, r.y + 16, 66, 62), func() -> void: main.zeige_lauf(Level.klasse(nr)))
	var y := _leiste.position.y
	var n: int = level.teile.size()
	var kb := 158.0
	var start_b := 250.0
	var frei := g.x - r.x - r.z
	if hochkant:
		for i in n: _karten.append(Rect2(g.x / 2 + (i - n / 2.0) * (kb + 18) + 9, y + 14, kb, 104))
	else:
		var von := r.x + (frei - start_b - 30) / 2 - n * (kb + 18) / 2.0
		for i in n: _karten.append(Rect2(von + i * (kb + 18) + 9, y + 15, kb, 104))
	var sr := Rect2(g.x / 2 - start_b / 2, y + 136, start_b, 88) if hochkant else Rect2(g.x - r.z - start_b - 24, y + 20, start_b, 92)
	if zustand == BAUEN: knopf("start", sr, _los)
	else:
		knopf("stopp", Rect2(sr.position, Vector2(sr.size.x * .47, sr.size.y)), _stopp)
		knopf("schnell", Rect2(sr.position + Vector2(sr.size.x * .53, 0), Vector2(sr.size.x * .47, sr.size.y)), func() -> void: schnell = not schnell)

func stationen() -> Array:
	var a: Array = []
	for i in belegt.size(): a.append(level.weg[i] if level.weg[i] != "" else level.teile[belegt[i]] if belegt[i] >= 0 else "")
	return a

func _aufstellen() -> void:
	horde.aufstellen(kurve, stationen(), orte, level.start)
	_zahl_ort = kurve.sample_baked(50) + Vector2(20, 74)

func _los() -> void:
	zustand = LAUFEN
	_gewaehlt = -1
	_zieht = -1
	schnell = false
	_versuche += 1
	_pannen_zeit = 0
	_spruch = ""
	_aufstellen()
	horde.los()
	Klang.spiele("quiek", 2)
	_knoepfe()

func _stopp() -> void:
	zustand = BAUEN
	_aufstellen()
	_knoepfe()

# ---------- Ablauf ----------
func _process(dt: float) -> void:
	dt = minf(dt, .05)
	zeit += dt
	if zustand == FLIEGEN: return
	horde.schritt(dt * (2.4 if schnell and zustand == LAUFEN else 1.0))
	_zahl_pop = maxf(0, _zahl_pop - dt * 5)
	_rakete_pop = maxf(0, _rakete_pop - dt * 6)
	_spruch_zeit -= dt
	for k: int in _wackel.keys():
		_wackel[k] -= dt * 3.4
		if _wackel[k] <= 0: _wackel.erase(k)
	for k: int in _quiek.keys():
		_quiek[k] -= dt * 2.6
		if _quiek[k] <= 0: _quiek.erase(k)
	for i in range(_funken.size() - 1, -1, -1):
		var f := _funken[i]
		f.t -= dt
		f.v.y += 700 * dt
		f.p += f.v * dt
		if f.t <= 0: _funken.remove_at(i)
	# Die Zahl schwebt über der Horde
	var summe := Vector2.ZERO
	var n := 0
	for p in horde.pidis:
		if p.art == Horde.HALT: continue
		summe += p.pos
		n += 1
	if n > 0: _zahl_ort = _zahl_ort.lerp(Vector2(summe.x / n, minf(summe.y / n + 74, _leiste.position.y - 36)), 1 - exp(-dt * 7))
	if zustand == LAUFEN and horde.ergebnis >= 0:
		_pannen_zeit += dt
		if horde.ergebnis == 0:
			if _pannen_zeit > 2.6: _stopp()
		elif _pannen_zeit > .55: _abheben()
	_vorn.queue_redraw()

func _passiert(was: String, wo: int, zahl: int) -> void:
	match was:
		"hoehle", "rohr":
			_wackel[wo] = 1.0
			_zahl_pop = 1
			Klang.spiele("plopp" if was == "hoehle" else "kanone", 0 if was == "hoehle" else -5, minf(2.2, .8 + zahl * .035))
			if was == "rohr": _puste(kurve.sample_baked(orte[wo]) + Vector2(0, -100), Color(1, 1, 1), 5)
		"huepf": Klang.spiele("huepf", -8, randf_range(.9, 1.3))
		"halten":
			_zahl_pop = 1
			Klang.spiele("setzen", -2)
			if horde.steht[wo] == (horde.teile[wo] as String).substr(1).to_int(): Klang.spiele("stern", -6)
		"rakete":
			_rakete_pop = 1
			Klang.spiele("plopp", 0, minf(2.4, .7 + zahl * .05))
		"maschine":
			_wackel[wo] = 1.0
			_zahl_pop = 1
			Klang.spiele("kanone", -3, .8)
			_puste(kurve.sample_baked(orte[wo]) + Vector2(0, -100), Color(1, 1, 1), 9)
		"panne":
			# Die Maschine kann mit dieser Zahl nichts anfangen
			var teil: String = horde.teile[wo]
			_spruch = {"/": "Das geht nicht auf!", "w": "Keine Quadratzahl!", "W": "Keine Quadratzahl!", "g": "Keine glatte Hochzahl!", "-": "Zu wenige Pidis!", "%": "Das geht nicht auf!", "p": "Das geht nicht auf!", "b": "Das geht nicht auf!"}.get(teil[0], "Hier passt die Zahl nicht!")
			_spruch_zeit = 2.6
			_wackel[wo] = 1.0
			_puste(kurve.sample_baked(orte[wo]) + Vector2(0, -90), Color(.6, .6, .65), 14)
			Klang.spiele("pfft", 3)
		"fertig":
			if zahl == 0 and horde.panne < 0:
				_spruch = "Zu wenige für die Brücke!"
				_spruch_zeit = 2.6
				for i in level.weg.size():
					if horde.steht[i] > 0:
						for k in 4: _puste(horde.halteplatz(i, k), Color(.5, .85, 1), 6)
				Klang.spiele("platsch", 3)

func _puste(p: Vector2, farbe: Color, n: int) -> void:
	for i in n: _funken.append({p = p, v = Vector2(randf_range(-190, 190), randf_range(-330, -90)), t = randf_range(.3, .6), c = farbe, r = randf_range(5, 11)})

func _abheben() -> void:
	zustand = FLIEGEN
	_knoepfe()
	flug = Flug.neu(self, horde.an_bord, level.ziele)
	add_child(flug)
	flug.passe(g, r)

## Aufruf aus Flug
func nochmal() -> void:
	flug.queue_free()
	flug = null
	zustand = BAUEN
	_aufstellen()
	_knoepfe()

# ---------- Zeiger ----------
func _platz_bei(p: Vector2) -> int:
	var best := -1
	var weit := 105.0
	for i in orte.size():
		if level.weg[i] != "": continue
		var d := p.distance_to(kurve.sample_baked(orte[i]) + Vector2(0, -25))
		if d < weit:
			weit = d
			best = i
	return best

func beginn(p: Vector2) -> void:
	if zustand == FLIEGEN:
		flug.tipp()
		return
	_start = p
	_wo = p
	if zustand == BAUEN:
		for i in _karten.size():
			if _karten[i].grow(6).has_point(p) and not i in belegt:
				_zieht = i
				_zieht_von = -1
				Klang.spiele("huepf", -4)
				return
		var s := _platz_bei(p)
		if s >= 0 and _gewaehlt >= 0:
			_setze(_gewaehlt, s, -1)
			return
		if s >= 0 and belegt[s] >= 0:
			_zieht = belegt[s]
			_zieht_von = s
			belegt[s] = -1
			Klang.spiele("huepf", -4)
			return
	_gewaehlt = -1
	# Pidis kitzeln
	for i in horde.pidis.size():
		if horde.pidis[i].pos.distance_to(p + Vector2(0, 28)) < 46:
			_quiek[i] = 1.0
			Klang.spiele("quiek", 0, randf_range(.85, 1.35))
			return

func zug(p: Vector2) -> void: _wo = p

func ende(p: Vector2) -> void:
	if _zieht < 0: return
	var t := _zieht
	var von := _zieht_von
	_zieht = -1
	var s := _platz_bei(p)
	if p.distance_to(_start) < 14:
		if von < 0:
			_gewaehlt = -1 if _gewaehlt == t else t   # antippen statt ziehen
			return
		Klang.spiele("huepf", -4, .8)                 # Maschine antippen: zurück in die Leiste
		_aufstellen()
		return
	if s >= 0: _setze(t, s, von)
	else:
		Klang.spiele("huepf", -4, .8)
		_aufstellen()

func _setze(teil: int, s: int, von: int) -> void:
	if von >= 0: belegt[von] = belegt[s]   # tauschen
	belegt[s] = teil
	_gewaehlt = -1
	_wackel[s] = 1.0
	Klang.spiele("setzen")
	_puste(kurve.sample_baked(orte[s]), Color(.75, .6, .4), 7)
	_aufstellen()

# ---------- Zeichnen ----------
func _male_boden() -> void:
	var c := _boden.leinwand
	Mal.verlauf(c, Rect2(0, 0, g.x, _himmel_h + 10), Color(.12, .42, .86), Color(.6, .87, 1))
	for q: Array in [[.08, .3, 56], [.45, .16, 44], [.9, .5, 60], [.7, .24, 40]]: Mal.mitte(c, "wolke", Vector2(g.x * q[0], _himmel_h * q[1] + 26), q[2], Color(1, 1, 1, .7))
	var br := maxf(g.x, 900.0)
	for q: Array in [[.03, 120], [.14, 88], [.33, 104], [.52, 80], [.68, 112], [.86, 92], [.98, 130]]: Mal.stell(c, "berg", Vector2(g.x / 2 + (q[0] - .5) * br, _himmel_h + 16), q[1], Color(.86, .93, 1))
	Mal.verlauf(c, Rect2(0, _himmel_h, g.x, g.y - _himmel_h), Color(.5, .84, .27), Color(.3, .68, .16))
	var z := RandomNumberGenerator.new()
	z.seed = nr * 7 + 3
	for i in 14:
		c.draw_set_transform(Vector2(z.randf() * g.x, lerpf(_himmel_h + 30, g.y, z.randf())), 0, Vector2(1, .4))
		Mal.punkt(c, Vector2.ZERO, z.randf_range(50, 130), Color(.62, .9, .32, .28) if i % 2 else Color(.2, .55, .1, .13))
	c.draw_set_transform(Vector2.ZERO)
	# Weg
	var pkt := kurve.get_baked_points()
	var vor := PackedVector2Array([pkt[0] + Vector2(-260, 0)])
	vor.append_array(pkt)
	for q: Array in [[118.0, Color(.24, .5, .1, .5), 6.0], [108.0, Color(.55, .38, .2), 0.0], [96.0, Color(.93, .76, .48), 0.0], [70.0, Color(.98, .85, .6), 0.0]]:
		var weg := PackedVector2Array()
		for p in vor: weg.append(p + Vector2(0, q[2]))
		c.draw_polyline(weg, q[1], q[0], true)
		for k in range(0, weg.size(), 3): Mal.punkt(c, weg[k], q[0] / 2, q[1])
		Mal.punkt(c, weg[weg.size() - 1], q[0] / 2 + 14, q[1])
	for i in 40:
		var s := z.randf() * kurve.get_baked_length()
		Mal.punkt(c, horde_punkt(s, z.randf_range(-34, 34)), z.randf_range(2, 5), Color(.78, .6, .36))
	# Bäume und Blumen, aber nicht auf dem Weg
	var baeume: Array[Vector2] = []
	for i in 260:
		var p := Vector2(z.randf_range(-20, g.x + 20), z.randf_range(_himmel_h + 24, _leiste.position.y + 6))
		var d := p.distance_to(kurve.get_closest_point(p))
		var hoch_frei := (p + Vector2(0, -70)).distance_to(kurve.get_closest_point(p + Vector2(0, -70)))
		if d > 96 and hoch_frei > 92 and p.y > _himmel_h + 40 and baeume.size() < 26:
			var ok := true
			for b in baeume: if b.distance_to(p) < 74: ok = false
			if ok: baeume.append(p)
		elif d > 72: Mal.stell(c, "blume%d" % (1 + i % 3), p, z.randf_range(20, 30))
	for i in 16: baeume.append(Vector2((i + z.randf()) / 16.0 * g.x, _himmel_h + z.randf_range(18, 32)))
	baeume.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.y < b.y)
	for b in baeume: Mal.baum(c, b, lerpf(62, 132, clampf((b.y - _himmel_h) / 380, 0, 1)))

func horde_punkt(s: float, spur: float) -> Vector2:
	horde.kurve = kurve
	horde.laenge = kurve.get_baked_length()
	return horde.punkt(s, spur)

func _male_vorn() -> void:
	var c := _vorn
	_male_ziele(c)
	var teile := stationen()
	# flach auf dem Boden
	for i in teile.size():
		var p := kurve.sample_baked(orte[i])
		if _ist_bruecke(teile, i): _male_teich(c, i, p)
		elif teile[i] == "": _male_platz(c, i, p)
	# alles Stehende von hinten nach vorn
	var liste: Array[Dictionary] = []
	for i in teile.size():
		if teile[i] == "" or _ist_bruecke(teile, i): continue
		var p := kurve.sample_baked(orte[i])
		liste.append({y = p.y - (34.0 if (teile[i] as String).begins_with("+") else 2.0), a = "maschine", i = i, p = p})
	var ende_ := kurve.sample_baked(kurve.get_baked_length())
	liste.append({y = ende_.y + 20, a = "rakete", i = 0, p = ende_})
	for i in horde.pidis.size():
		var q := horde.pidis[i]
		liste.append({y = q.pos.y if q.art != Horde.SPRUNG else maxf(q.von.y, q.nach.y), a = "pidi", i = i, p = q.pos})
	liste.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.y < b.y)
	for d in liste:
		match d.a:
			"maschine": male_maschine(c, teile[d.i], d.p, 1.0, _wackel.get(d.i, 0.0))
			"rakete": _male_rakete(c, d.p)
			"pidi": _male_pidi(c, d.i)
	for i in teile.size():
		if _ist_bruecke(teile, i) and zustand == BAUEN: Mal.schild(c, Level.schoen(teile[i]), kurve.sample_baked(orte[i]) + Vector2(0, -96), 36, Mal.farbe_teil(teile[i]))
	for f in _funken: Mal.punkt(c, f.p, f.r * minf(1, f.t * 3), f.c)
	# Zahl über der Horde
	if horde.an_bord > 0:
		_male_zehner(c, ende_)
		Mal.schreib(c, str(horde.an_bord), ende_ + Vector2(0, -250 - ceili(mini(horde.an_bord, 50) / 10.0) * 19), 58, Color.WHITE, 16, null, 1 + _rakete_pop * .2)
	elif horde.ergebnis != 0: Mal.schreib(c, str(horde.zahl), _zahl_ort, 58, Color.WHITE, 16, null, 1 + _zahl_pop * .35)
	_male_leiste(c)
	if _spruch_zeit > 0:
		var m := Vector2(g.x / 2, _himmel_h + 60)
		var b := Mal.breite(_spruch, 38) + 60
		Mal.kasten(c, Rect2(m - Vector2(b / 2, 36), Vector2(b, 72)), Mal.CREME)
		Mal.schreib(c, _spruch, m, 38, Mal.ROT)
	if zustand == BAUEN: _male_hilfe(c)
	var k := male_knopf(c, "karte", Mal.CREME, 18)
	male_pfeil(c, k, 16, Mal.TINTE, true)
	male_ton(c)

## Eine Brücke mit Teich ist es nur, solange man jedem Pidi einzeln zusehen kann. Sonst steht dort eine Maschine
func _ist_bruecke(teile: Array, i: int) -> bool:
	return (teile[i] as String).begins_with("-") and horde.genau.size() > i and horde.genau[i]

func _male_ziele(c: CanvasItem) -> void:
	var n: int = level.ziele.size()
	for i in n:
		var z: Array = level.ziele[i]
		var m := Vector2(g.x / 2 + (i - (n - 1) / 2.0) * (196.0 if hochkant else 230.0), r.y + _himmel_h * (.5 if hochkant else .42) + sin(zeit * 1.5 + i * 2) * 5)
		if hochkant: m.y += 20
		var da := Stand.hat(nr, z[0])
		Mal.mitte(c, "planet_" + z[1], m, 146, Color.WHITE, Vector2.ONE, sin(zeit * 1.1 + i) * .05)
		Mal.schild(c, str(z[0]), m + Vector2(0, 66), 36, Mal.GELB if da else Mal.CREME)
		if da: Mal.mitte(c, "stern", m + Vector2(52, -46), 52, Color.WHITE, Vector2.ONE, sin(zeit * 2 + i) * .15)

func _male_platz(c: CanvasItem, i: int, p: Vector2) -> void:
	var an := (_zieht >= 0 and _platz_bei(_wo) == i)
	var lockt := _zieht >= 0 or _gewaehlt >= 0
	var s := 1.0 + (.07 * sin(zeit * 7) if lockt else 0.0) + (.14 if an else 0.0)
	c.draw_set_transform(p, 0, Vector2(1, .62) * s)
	Mal.punkt(c, Vector2.ZERO, 54, Color(1, 1, 1, .75 if lockt else .38))
	for k in 12: c.draw_arc(Vector2.ZERO, 54, (k + .15) * TAU / 12 + zeit * .3, (k + .7) * TAU / 12 + zeit * .3, 5, Color(.5, .32, .16) if not an else Mal.GRUEN, 7, true)
	c.draw_set_transform(Vector2.ZERO)
	if zustand == BAUEN and not lockt:
		var o := p + Vector2(0, -34 - absf(sin(zeit * 3 + i)) * 12)
		for q: Array in [[7.0, Mal.TINTE], [0.0, Color.WHITE]]:   # hüpfender Pfeil: hier darf etwas hin
			var d: float = q[0]
			c.draw_colored_polygon(PackedVector2Array([o + Vector2(-9 - d, -24 - d), o + Vector2(9 + d, -24 - d), o + Vector2(9 + d, -2 - d), o + Vector2(24 + d * 2, -2 - d), o + Vector2(0, 24 + d * 1.5), o + Vector2(-24 - d * 2, -2 - d), o + Vector2(-9 - d, -2 - d)]), q[1])

func _male_teich(c: CanvasItem, i: int, p: Vector2) -> void:
	var w := (horde.teile[i] as String).substr(1).to_int()
	var q := horde.richtung(orte[i])
	var ufer := PackedVector2Array()
	var nass := PackedVector2Array()
	var hell := PackedVector2Array()
	for k in 36:
		var a := k * TAU / 36
		var d := Vector2(cos(a) * 68, sin(a) * 104 * (1 + .06 * sin(a * 3)))
		var v := q * d.x + Vector2(-q.y, q.x) * d.y
		ufer.append(p + v * 1.09 + Vector2(0, 3))
		nass.append(p + v)
		hell.append(p + v * .82 + Vector2(sin(zeit * 1.6) * 3, 3))
	c.draw_colored_polygon(ufer, Color(.45, .32, .18))
	c.draw_colored_polygon(nass, Color(.16, .52, .86))
	c.draw_colored_polygon(hell, Color(.27, .66, .95))
	for k in 4:
		var o := p + Vector2([-30, 26, -8, 34][k], [-42, -22, 34, 52][k]) + Vector2(sin(zeit * 1.8 + k) * 5, 0)
		c.draw_arc(o, 11, PI * 1.15, PI * 1.85, 8, Color(1, 1, 1, .6), 3, true)
	var fest := horde.steht.size() > i and horde.steht[i] >= w
	var auf := 1.0 if fest else .35
	for k in 7:
		var m := p + q * (k - 3) * 23.0
		var senk := Vector2(-q.y, q.x) * 31.0
		c.draw_line(m - senk, m + senk, Color(.3, .17, .08, auf), 23)
		c.draw_line(m - senk * .93, m + senk * .93, Color(.8, .56, .3, auf), 17)
	# so viele Helfer braucht die Brücke
	for k in w:
		if horde.halter.size() > i and k < horde.halter[i]: continue
		Mal.stell(c, "pidi_helm", horde.halteplatz(i, k) + Vector2(0, 10), 44, Color(1, 1, 1, .5))

static func male_maschine(c: CanvasItem, teil: String, p: Vector2, s: float, wackel: float) -> void:
	var w := sin(wackel * 18) * wackel
	var st := Vector2(1 + w * .16, 1 - w * .16) * s
	if teil.begins_with("+"):
		Mal.schatten(c, p + Vector2(0, -34) * s, 150 * s)
		Mal.stell(c, "hoehle", p + Vector2(0, -30) * s, 118, Color.WHITE, st)
		Mal.teilschild(c, teil, p + Vector2(0, -154) * s, int(36 * s))
	else:
		Mal.schatten(c, p + Vector2(0, 12) * s, 140 * s, .3)
		Mal.stell(c, "kanone", p + Vector2(0, 34) * s, 138, Color.WHITE if teil.begins_with("x") else Color(.9, .82, 1), st)
		Mal.teilschild(c, teil, p + Vector2(0, -128) * s, int((36 if Level.schlicht(teil) else 30) * s), 230)

func _male_pidi(c: CanvasItem, i: int) -> void:
	var p := horde.pidis[i]
	var hopp := 0.0
	var dreh := 0.0
	var st := Vector2.ONE
	if p.art == Horde.LAUF:
		var x := absf(sin(p.takt))
		hopp = x * (13.0 if horde.laeuft else 3.0)
		st = Vector2(1 + (1 - x) * .1, 1 - (1 - x) * .1)
		dreh = sin(p.takt) * (.09 if horde.laeuft else .03)
	elif p.art == Horde.SPRUNG:
		st = Vector2(.92, 1.1)
		dreh = p.t * TAU if p.danach == "weg" and p.hoch > 80 else 0.0
	else: hopp = sin(zeit * 9 + i) * 1.5
	if _quiek.has(i):
		hopp += sin(_quiek[i] * PI) * 40
		st = Vector2(1 + sin(_quiek[i] * 20) * .15, 1 - sin(_quiek[i] * 20) * .15)
	if p.links: st.x *= -1
	if p.art == Horde.LAUF: Mal.schatten(c, p.pos + Vector2(0, -2), 44 - hopp * .4)
	var h := 62.0
	if dreh > 1 or dreh < -1: Mal.mitte(c, "pidi", p.pos + Vector2(0, -h / 2), h, Color.WHITE, st, dreh)
	else: Mal.stell(c, "pidi_helm" if p.helm else "pidi", p.pos + Vector2(0, 8 - hopp), h, Color.WHITE, st, dreh)

func _male_rakete(c: CanvasItem, p: Vector2) -> void:
	var x := sin(_rakete_pop * PI) * .1
	var voll := clampf(horde.an_bord / float(level.ziele[2][0]), 0, 1.4) * .07
	Mal.schatten(c, p + Vector2(0, 12), 170, .3)
	Mal.stell(c, "rakete", p + Vector2(0, 42), 236, Color.WHITE, Vector2(1 + x + voll, 1 - x))

## Pidis an Bord in Zehnerreihen
func _male_zehner(c: CanvasItem, p: Vector2) -> void:
	var n := horde.an_bord
	if n > 50: return
	var reihen := ceili(n / 10.0)
	var b := 10 * 17 + 22.0
	var h := reihen * 19 + 18.0
	var o := Vector2(clampf(p.x - b / 2, 10, g.x - r.z - b - 10), p.y - 212 - h)
	Mal.kasten(c, Rect2(o, Vector2(b, h)), Mal.CREME, 14, 4, 4)
	for i in n: Mal.punkt(c, o + Vector2(19.5 + (i % 10) * 17, 19 + floori(i / 10.0) * 19), 7, Color(.94, .5, .38) if floori(i / 10.0) < floori(n / 10.0) else Color(1, .74, .3))

func _male_leiste(c: CanvasItem) -> void:
	c.draw_rect(Rect2(_leiste.position + Vector2(0, -6), Vector2(g.x, 6)), Mal.TINTE)
	Mal.verlauf(c, _leiste, Color(.2, .42, .72), Color(.12, .27, .54))
	if zustand == BAUEN:
		for i in _karten.size():
			var f := _karten[i]
			var weg := i in belegt or i == _zieht
			if weg:
				Mal.kasten(c, f, Color(.14, .3, .56), 20, 3, 0)
				continue
			if i == _gewaehlt: f.position.y -= 8 + sin(zeit * 8) * 3
			_male_karte(c, f, level.teile[i], i == _gewaehlt)
		var bereit := belegt.any(func(b: int) -> bool: return b >= 0)
		for k in knoepfe: if k.name == "start" and bereit and _druck == "": k.flaeche.size.y = (88.0 if hochkant else 92.0) + sin(zeit * 5) * 3
		var m := male_knopf(c, "start", Mal.GRUEN, 34)
		male_pfeil(c, m + Vector2(-82, 0), 19, Color.WHITE)
		Mal.schreib(c, "Start", m + Vector2(22, 0), 42, Color.WHITE, 10)
		if _zieht >= 0:
			male_maschine(c, level.teile[_zieht], _wo + Vector2(0, 40), 1.0, 0)
	else:
		# Rechenweg zum Mitlesen: Zahl, Maschine, Zahl. Bewusst ohne Gleichheitszeichen, denn 3 + 2 = 5 + 5 wäre falsch
		var kette: Array[String] = [str(level.start)]
		var teile := stationen()
		for i in teile.size():
			if teile[i] == "": continue
			if not (horde.benutzt[i] or horde.halter[i] > 0): break
			kette.append(teile[i])
			if horde.werte[i] == 0: break      # Panne: kein falsches Ergebnis zeigen
			kette.append(str(horde.werte[i]))
		var platz := g.x - r.x - r.z - (40.0 if hochkant else 320.0)
		var gr := 46
		while gr > 18 and _kette_breit(kette, gr) > platz: gr -= 2
		var x := r.x + 20 + (platz - _kette_breit(kette, gr)) / 2
		var y := _leiste.position.y + 66
		for k in kette.size():
			var b := _glied_breit(kette[k], gr, k)
			if k % 2 == 1: Mal.teilschild(c, kette[k], Vector2(x + b / 2, y), int(gr * .8))
			else: Mal.schreib(c, kette[k], Vector2(x + b / 2, y), gr, Color.WHITE, 10)
			x += b + gr * .45
		var m := male_knopf(c, "stopp", Mal.ROT, 28)
		c.draw_rect(Rect2(m - Vector2(15, 15), Vector2(30, 30)), Color.WHITE)
		m = male_knopf(c, "schnell", Mal.GELB if schnell else Mal.CREME, 28)
		male_pfeil(c, m + Vector2(-13, 0), 15, Mal.TINTE)
		male_pfeil(c, m + Vector2(12, 0), 15, Mal.TINTE)

func _glied_breit(t: String, gr: int, k: int) -> float: return Mal.teilbreite(t, int(gr * .8)) if k % 2 == 1 else Mal.breite(t, gr)
func _kette_breit(kette: Array[String], gr: int) -> float:
	var b := -gr * .45
	for k in kette.size(): b += _glied_breit(kette[k], gr, k) + gr * .45
	return b

func _male_karte(c: CanvasItem, f: Rect2, teil: String, hell: bool) -> void:
	Mal.kasten(c, f, Mal.farbe_teil(teil).lightened(.35 if hell else 0.0), 20)
	var m := f.get_center()
	if Level.schlicht(teil):
		Mal.mitte(c, "hoehle" if teil.begins_with("+") else "kanone", m + Vector2(-34, 2), 72)
		var gr := 42
		while gr > 20 and Mal.breite(Level.schoen(teil), gr) > 76: gr -= 2
		Mal.schreib(c, Level.schoen(teil), m + Vector2(36, 0), gr, Color.WHITE, 12)
	else:
		# Formel: die ganze Karte gehört der Aufschrift
		var gr := 34
		while gr > 13 and Mal.breite(Level.schoen(teil), gr, Mal.formel) > f.size.x - 22: gr -= 1
		Mal.schreib(c, Level.schoen(teil), m, gr, Mal.TINTE, 0, Mal.formel)

## Zeigehand, solange im ersten Level noch nichts gebaut wurde
func _male_hilfe(c: CanvasItem) -> void:
	if nr > 0 or _versuche > 0 or _zieht >= 0 or _karten.is_empty(): return
	var a := _karten[0].get_center()
	var b := kurve.sample_baked(orte[0])
	var x := fmod(zeit * .55, 1.35)
	var p := a.lerp(b, smoothstep(.12, .8, x))
	if belegt.any(func(q: int) -> bool: return q >= 0):
		for k in knoepfe: if k.name == "start": p = (k.flaeche as Rect2).get_center() + Vector2(58, -14 + absf(sin(zeit * 4)) * 16)
		x = .5
	elif x > .12 and x < .95: male_maschine(c, level.teile[0], p + Vector2(0, 30), .8, 0)
	var auf := clampf((1.3 - x) * 5, 0, 1)
	_hand(c, p + Vector2(8, 10), auf)

func _hand(c: CanvasItem, p: Vector2, auf: float) -> void:
	for q: Array in [[7.0, Color(Mal.TINTE, auf)], [0.0, Color(1, 1, 1, auf)]]:
		var d: float = q[0]
		c.draw_line(p + Vector2(6, 8), p + Vector2(16, 42), q[1], 17 + d, true)
		Mal.punkt(c, p + Vector2(6, 8), 8.5 + d / 2, q[1])
		Mal.punkt(c, p + Vector2(28, 52), 23 + d / 2, q[1])
		c.draw_line(p + Vector2(8, 52), p + Vector2(2, 38), q[1], 12 + d, true)
		Mal.punkt(c, p + Vector2(2, 38), 6 + d / 2, q[1])
