class_name Wegspiel
extends Spielzeug
## Spielzeug 9: der Schatzweg. Auf einer Wiese mit Büschen und Felsen legt das Kind Pfeile aneinander, dann läuft Pidi los.
## Stößt er an, macht es boing, und der Weg wird von dort an neu gelegt. Regeln: Regeln.Weg
const HINDERNIS: Array[String] = ["n_busch", "n_fels", "n_tanne"]
var w: Regeln.Weg
var z := 100.0                    # Größe eines Felds
var ecke := Vector2.ZERO          # linke obere Ecke der Wiese
var _lauf := -1.0                 # Pidi läuft: Sekunden
var _spur := {}
var _bumm := -1.0                 # Sekunden seit dem Anstoßen
var _ratlos := -1.0               # Sekunden, seit der Weg irgendwo endete

func _ready() -> void:
	super()
	stelle_aufgabe("weg")
	w = probe.regel("weg")

func ordne() -> void:
	var hoch := g.y - r.w - oben() - (290.0 if hochkant else 216.0)
	z = minf(minf(140.0 if hochkant else 112.0, (g.x - r.x - r.z - 30) / w.b), hoch / w.h)
	ecke = Vector2(g.x / 2 - w.b * z / 2, oben() + (hoch - w.h * z) / 2 + 8)

func mitte(f: Vector2i) -> Vector2: return ecke + (Vector2(f) + Vector2(.5, .5)) * z

func _knopf(i: int) -> Rect2:
	# vier Pfeile, zurücknehmen, los
	var breit := minf(112, (g.x - r.x - r.z - 20) / 6)
	return Rect2(g.x / 2 + (i - 3) * breit + 4, g.y - r.w - 112, breit - 8, 98)

func schritt(dt: float) -> void:
	if _bumm >= 0:
		_bumm += dt
		if _bumm > 1.0:
			# von der Stelle an neu legen
			w.befehle = w.befehle.slice(0, int(_spur.bumm))
			_bumm = -1.0
		return
	if _ratlos >= 0:
		_ratlos += dt
		if _ratlos > 1.1: _ratlos = -1.0
		return
	if _lauf >= 0:
		_lauf += dt
		var orte: Array = _spur.orte
		if _lauf >= orte.size() * .26 + .2:
			_lauf = -1.0
			if int(_spur.bumm) >= 0:
				w.pannen += 1
				_bumm = 0.0
				Klang.spiele("boing", -2)
				funke(mitte(orte.back() if not orte.is_empty() else w.start) + Vector2(0, -40), 8)
			elif w.geschafft(): melde(w, {art = "weg", teile = w.befehle.duplicate(), summe = 0} if w.befehle.size() <= 8 else {})
			else:
				_ratlos = 0.0
				Klang.spiele("pfft", -6)
		return
	if not laeuft(): return
	# Reihenfolge der Knöpfe: links, hoch, runter, rechts
	var ri: Array[int] = [2, 3, 1, 0]
	for i in 4: knopf("r%d" % i, _knopf(i), _fuege.bind(ri[i]))
	knopf("weg", _knopf(4), _nimm)
	knopf("los", _knopf(5), _los)

func neuer_versuch() -> void: w.befehle.clear()

func _fuege(ri: int) -> void:
	if w.fuege(ri): Klang.spiele("plopp", -8, 1.0 + w.befehle.size() * .04)
	else: Klang.spiele("pfft", -8)

func _nimm() -> void:
	if not w.befehle.is_empty(): w.befehle.pop_back()

func _los() -> void:
	if w.befehle.is_empty(): return
	_spur = w.spur()
	_lauf = 0.0
	Klang.spiele("huepf", -4)

func _draw() -> void:
	male_grund(Color(.6, .85, .98), Color(.86, .96, .96), .2, Color(.5, .78, .36))
	# Wiese aus Feldern
	Mal.flaeche(self, Rect2(ecke - Vector2(12, 12), Vector2(w.b, w.h) * z + Vector2(24, 24)), Color(.36, .62, .26), 26)
	for y in w.h:
		for x in w.b: Mal.flaeche(self, Rect2(ecke + Vector2(x, y) * z + Vector2(3, 3), Vector2(z - 6, z - 6)), Color(.6, .86, .42) if (x + y) % 2 == 0 else Color(.55, .82, .38), int(z * .16))
	# die Spur der Pfeile
	var spur := _spur if _lauf >= 0 or _bumm >= 0 else w.spur()
	var orte: Array = spur.orte
	if w.vorschau or _lauf >= 0 or _bumm >= 0:
		var p := mitte(w.start)
		for i in orte.size():
			var q := mitte(orte[i])
			for k in 3: Mal.punkt(self, p.lerp(q, (k + 1) / 3.0), z * .07, Color(1, .95, .5, .95))
			p = q
	# Äpfel, Geschenk, Hindernisse (von hinten nach vorn)
	var schritt_nr := int(_lauf / .26) if _lauf >= 0 else (orte.size() if _bumm >= 0 else -1)
	for a in w.aepfel:
		var weg_ := false
		for i in mini(schritt_nr, orte.size()):
			if orte[i] == a: weg_ = true
		if not weg_: Spielbild.apfel(self, mitte(a) + Vector2(0, sin(zeit * 3 + a.x) * 3), z * .5)
	for y in w.h:
		for x in w.b:
			var f := Vector2i(x, y)
			if w.fest.has(f): Mal.mitte(self, HINDERNIS[int(w.fest[f])], mitte(f) + Vector2(0, -z * .3), z * 1.95)
			if f == w.ziel:
				var auf := fertig_seit >= 0
				Mal.mitte(self, "n_geschenk", mitte(f) + Vector2(0, -z * .46 - (absf(sin(zeit * 3)) * 6 if not auf else 0.0)), z * 2.7 * (1.0 if not auf else maxf(0, 1 - fertig_seit * 3)))
				if auf: Spielbild.herz(self, mitte(f) + Vector2(0, -20 - fertig_seit * 30), z * .6)
	# Pidi
	var ort := mitte(w.start)
	var art := ""
	var huepf := 0.0
	if _lauf >= 0 and not orte.is_empty():
		var t := _lauf / .26
		var i := mini(int(t), orte.size() - 1)
		var von := mitte(w.start) if i == 0 else mitte(orte[i - 1])
		ort = von.lerp(mitte(orte[i]), clampf(t - i, 0, 1))
		huepf = 1.0
	elif _bumm >= 0:
		ort = (mitte(orte.back()) if not orte.is_empty() else mitte(w.start)) + Vector2(sin(_bumm * 40) * 6 * maxf(0, 1 - _bumm * 2), 0)
		art = "zu1"
	elif _ratlos >= 0:
		ort = mitte(orte.back()) if not orte.is_empty() else mitte(w.start)
		art = "l" if fposmod(_ratlos, .5) < .25 else "r"
	elif fertig_seit >= 0:
		ort = mitte(w.ziel)
		huepf = 1.0
	Spielbild.pidi(self, ort + Vector2(0, z * .3), z / 105, Probe.ton_von(wer if wer != "" else "naschi"), zeit, art, huepf, true, 1.0 if fertig_seit >= 0 else 0.0)
	if _bumm >= 0:
		for k in 3: Spielbild.stern(self, ort + Vector2(-30 + k * 30, -z * .55 - sin(_bumm * 8 + k) * 8), 10, Mal.GELB, _bumm * 6 + k)
	# die gelegten Pfeile in einer Reihe, darunter die Knöpfe
	var y0 := g.y - r.w - 150.0
	var n := w.befehle.size()
	var gr := minf(40, (g.x - r.x - r.z - 60) / float(Regeln.Weg.LAENGSTENS))
	Mal.kasten(self, Rect2(g.x / 2 - Regeln.Weg.LAENGSTENS * gr / 2 - 12, y0 - gr * .62, Regeln.Weg.LAENGSTENS * gr + 24, gr * 1.24), Color(1, 1, 1, .6), int(gr * .5), 0, 0)
	for i in n:
		var m := Vector2(g.x / 2 + (i - (Regeln.Weg.LAENGSTENS - 1) / 2.0) * gr, y0)
		var dran := _lauf >= 0 and i == int(_lauf / .26)
		Spielbild.pfeil(self, m, gr * (.36 if not dran else .46), w.befehle[i], Spielbild.GRUPPE[w.befehle[i] % 4 + 2] if w.hoechstens == 0 or i < w.hoechstens else Color(1, .5, .45))
	if w.hoechstens > 0: draw_line(Vector2(g.x / 2 + (w.hoechstens - Regeln.Weg.LAENGSTENS / 2.0) * gr, y0 - gr * .6), Vector2(g.x / 2 + (w.hoechstens - Regeln.Weg.LAENGSTENS / 2.0) * gr, y0 + gr * .6), Mal.ROT, 4, true)
	male_fluege()
	if laeuft() and _lauf < 0 and _bumm < 0 and _ratlos < 0:
		var ri: Array[int] = [2, 3, 1, 0]
		for i in 4:
			var m := male_knopf(self, "r%d" % i, Mal.CREME if w.kann() else Color(.9, .88, .82), 24)
			Spielbild.pfeil(self, m, 26, ri[i], Spielbild.GRUPPE[ri[i] % 4 + 2])
		male_rundknopf("weg", "zurueck")
		var m := male_knopf(self, "los", Mal.GRUEN if n > 0 else Color(.72, .76, .7), 26)
		draw_colored_polygon(PackedVector2Array([m + Vector2(-13, -20), m + Vector2(22, 0), m + Vector2(-13, 20)]), Color.WHITE)
		if still > 10 and n > 0: male_zeiger(_knopf(5).get_center() + Vector2(0, -54))
	male_satz()
	male_ende()
	male_rahmen(false)

func selbst() -> void:
	if _lauf >= 0: return
	var l := w.kuerzester()
	if w.befehle.size() < l.size(): _fuege(l[w.befehle.size()])
	else: _los()
