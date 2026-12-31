class_name Brueckenspiel
extends Spielzeug
## Spielzeug 5: die Brücke. Bretter verschiedener Länge antippen, sie legen sich von links nach rechts über den Bach.
## Ein Brett, das über das andere Ufer hinausragt, kippt ins Wasser. Tipp auf die Brücke nimmt das letzte Brett zurück. Regeln: Regeln.Bruecke
var b: Regeln.Bruecke
var u := 54.0                     # Punkte je Feld
var links := Vector2.ZERO         # Oberkante der Brücke am linken Ufer
var _seit: Array[float] = []      # je liegendem Brett: Sekunden, seit es liegt
var _fall: Array[Dictionary] = [] # Bretter, die gerade ins Wasser kippen: {n, x, t}
var _lauf := -1.0                 # Pidi läuft hinüber: Sekunden

func _ready() -> void:
	super()
	stelle_aufgabe("bruecke")
	b = probe.regel("bruecke")

func ordne() -> void:
	var ufer := 100.0 if hochkant else 150.0
	u = minf(70, (g.x - r.x - r.z - ufer * 2) / b.laenge)
	links = Vector2(g.x / 2 - b.laenge * u / 2, g.y * (.44 if hochkant else .47))

func _knopf(i: int) -> Rect2:
	var n := b.erlaubt.size()
	var breit := minf(190, (g.x - r.x - r.z - (40 if hochkant else 260)) / n)
	return Rect2(g.x / 2 + (i - n / 2.0) * breit + 5, g.y - r.w - 128, breit - 10, 112)

func schritt(dt: float) -> void:
	for i in _seit.size(): _seit[i] += dt
	for f in _fall:
		var vorher := float(f.t)
		f.t = vorher + dt
		if vorher < .75 and float(f.t) >= .75:
			Klang.spiele("platsch", -4)
			funke(Vector2(float(f.x) + int(f.n) * u * .6, links.y + 120), 10, Color(.7, .9, 1))
	_fall = _fall.filter(func(f: Dictionary) -> bool: return float(f.t) < 2.2)
	if _lauf >= 0:
		_lauf += dt
		if _lauf > 1.7:
			_lauf = -1.0
			melde(b, {art = "bruecke", teile = _sortiert(), summe = b.laenge} if b.liegt.size() >= 2 else {})
		return
	if not laeuft(): return
	for i in b.erlaubt.size(): knopf("b%d" % i, _knopf(i), _lege.bind(b.erlaubt[i]))
	if not b.liegt.is_empty():
		knopf("bruecke", Rect2(links.x, links.y - 60, b.summe() * u, 110), _nimm)
		knopf("weg", Rect2(r.x + 16, g.y - r.w - 250, 74, 70), _nimm)

func _sortiert() -> Array:
	var l := b.liegt.duplicate()
	l.sort()
	l.reverse()
	return l

func neuer_versuch() -> void:
	b.liegt.clear()
	_seit.clear()

func _nimm() -> void:
	if b.nimm():
		_seit.pop_back()
		Klang.spiele("plopp", -8, .8)

func _lege(n: int) -> void:
	if not laeuft() or _lauf >= 0: return
	var x := links.x + b.summe() * u
	match b.lege(n):
		"nein": Klang.spiele("pfft", -8)
		"lang":
			# ragt über: kippt ins Wasser und treibt davon
			_fall.append({n = n, x = x, t = 0.0})
			Klang.spiele("boing", -6, .8)
		"ok":
			_seit.append(0.0)
			Klang.spiele("setzen", -3, 1.3 - n * .08)
		"drueben":
			_seit.append(0.0)
			Klang.spiele("setzen", -3, 1.3 - n * .08)
			Klang.spiele("stern", -6)
			_lauf = 0.0

func _male_brett(n: int, x: float, y: float, dreh := 0.0, alpha := 1.0) -> void:
	# Die Bilder sind 0,3 Einheiten je Feld lang: so groß zeichnen, dass ein Feld u breit ist
	Spielbild.teil(self, "s_planke%d" % n, Vector2(x + n * u / 2, y).rotated(0) if dreh == 0.0 else Vector2(x, y) + Vector2(n * u / 2, 0).rotated(dreh), u / .3, dreh, Color(1, 1, 1, alpha))

func _draw() -> void:
	Mal.verlauf(self, Rect2(Vector2.ZERO, g), Color(.58, .84, .98), Color(.88, .96, .97))
	var y := links.y
	var rechts := links.x + b.laenge * u
	var grund := g.y - r.w - (170.0 if hochkant else 150.0)
	# Bach
	Mal.verlauf(self, Rect2(links.x - 30, y + 54, rechts - links.x + 60, grund - y - 20), Color(.36, .7, .95), Color(.2, .5, .86))
	for i in 9:
		var wx := links.x + fposmod(i * 97.0 + zeit * 26, rechts - links.x - 50)
		draw_line(Vector2(wx, y + 84 + i % 4 * 30), Vector2(wx + 44, y + 84 + i % 4 * 30), Color(1, 1, 1, .3), 4, true)
	# Pfosten: einer je Feld, jeder fünfte dicker und mit gelber Kappe. So lässt sich die Breite des Bachs abzählen
	for i in range(1, b.laenge):
		var px := links.x + i * u
		var dick := 13.0 if i % 5 == 0 else 8.0
		Mal.flaeche(self, Rect2(px - dick / 2, y + 16, dick, 92), Color(.5, .32, .16) if i % 5 == 0 else Color(.62, .42, .22), 4)
		if i % 5 == 0: Mal.punkt(self, Vector2(px, y + 16), 9, Mal.GELB)
	# Ufer
	for seite in 2:
		var ux := links.x if seite == 0 else rechts
		var breit := maxf(ux - r.x, 60) if seite == 0 else maxf(g.x - r.z - ux, 60)
		var f := Rect2(ux - breit - 40 if seite == 0 else ux, y + 12, breit + 40, grund - y + 60)
		Mal.flaeche(self, f, Color(.5, .34, .2), 30)
		Mal.flaeche(self, Rect2(f.position, Vector2(f.size.x, 42)), Color(.45, .76, .32), 22)
	Mal.verlauf(self, Rect2(0, grund + 30, g.x, g.y - grund), Color(.5, .34, .2, 0), Color(.5, .34, .2, 0))
	# liegende Bretter
	var x := links.x
	for i in b.liegt.size():
		var n := b.liegt[i]
		var hoch := (1 - ease(minf(1, _seit[i] * 6), .3)) * 60
		_male_brett(n, x, y - hoch, 0, minf(1, _seit[i] * 8 + .3))
		x += n * u
	# Bretter, die kippen: erst wackeln, dann drehen sie sich um die letzte Stütze und rutschen ins Wasser
	for f in _fall:
		var t := float(f.t)
		var dreh := smoothstep(.25, .75, t) * 1.1
		var runter := maxf(0, t - .7) * 210
		_male_brett(int(f.n), float(f.x) + maxf(0, t - .8) * 50, y + runter + sin(t * 30) * 3 * maxf(0, 1 - t * 4), dreh if t < .9 else 1.1 - minf(1.1, (t - .9) * 2), 1 - smoothstep(1.5, 2.2, t))
	# Wer hinüber will, und wer drüben wartet
	var ton := Probe.ton_von(wer if wer != "" else "tueftel")
	var kk := .95 if hochkant else 1.3
	var fuss := Vector2(links.x - 46, y + 18)
	var huepf := 0.0
	if _lauf >= 0 or fertig_seit >= 0:
		var k := 1.0 if fertig_seit >= 0 else clampf(_lauf / 1.5, 0, 1)
		fuss.x = lerpf(links.x - 46, rechts + 34, k)
		huepf = 1.0
	Spielbild.pidi(self, fuss, kk, ton, zeit, "", huepf, true, 1.0 if fertig_seit >= 0 else 0.0)
	Spielbild.pidi(self, Vector2(rechts + (54 if hochkant else 96), y + 18), kk, Probe.ton_von("momo" if wer != "momo" else "naschi"), zeit + .7, "l" if fertig_seit < 0 and fposmod(zeit, 4) > 3 else "", 1.0 if fertig_seit >= 0 else 0.0, true, 1.0 if fertig_seit >= 0 or fposmod(zeit, 6) > 5 else 0.0)
	# so viele Bretter sollen es sein
	if b.genau > 0:
		for i in maxi(b.genau, b.liegt.size()):
			var f := Rect2(g.x / 2 + (i - b.genau / 2.0) * 46 + 4, y - 150, 38, 18)
			Mal.flaeche(self, f, Color(.62, .42, .22) if i < b.liegt.size() and i < b.genau else (Color(1, .6, .5) if i >= b.genau else Color(1, 1, 1, .55)), 6)
	male_fluege()
	if laeuft() and _lauf < 0:
		var tipp := b.tipp() if still > 9 else -1
		for i in b.erlaubt.size():
			var n := b.erlaubt[i]
			var geht := b.kann(n)
			var m := male_knopf(self, "b%d" % i, Mal.CREME if geht else Color(.9, .88, .82), 24)
			var e := minf(34.0, (_knopf(i).size.x - 24) / n)
			Spielbild.teil(self, "s_planke%d" % n, m + Vector2(0, -6), e / .3, 0, Color(1, 1, 1, 1.0 if geht else .35))
			if b.vorrat.has(n): Mal.schild(self, str(maxi(0, b.uebrig(n))), m + Vector2(_knopf(i).size.x / 2 - 22, -40), 20, Mal.GELB if b.uebrig(n) > 0 else Color(.85, .82, .78))
			if n == tipp: male_zeiger(m + Vector2(0, -58))
		if not b.liegt.is_empty():
			male_rundknopf("weg", "zurueck")
			if tipp == 0: male_zeiger(Vector2(r.x + 53, g.y - r.w - 256))
	male_satz()
	male_ende()
	male_rahmen(false)

func selbst() -> void:
	if _lauf >= 0: return
	var l := b.rest_loesung()
	if l.is_empty(): _nimm()
	else: _lege(l[0])
