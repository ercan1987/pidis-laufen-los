class_name Flug
extends Node2D
## Raketenflug: Die Zahl der Pidis ist die Flughöhe. Planeten hängen auf ihrer Zahl.
enum {ZITTERN, STEIGEN, LANDEN, STOTTERN, FALLEN, UNTEN}
var wiese: Wiese
var n := 0
var ziele: Array = []
var phase := ZITTERN
var t := 0.0
var zeit := 0.0
var hoehe := 0.0
var g := Vector2(1280, 720)
var r := Vector4.ZERO
var ort := Vector2.ZERO          # Rakete in der Welt, y nach oben negativ
var dreh := 0.0
var treffer := -1
var neu_getroffen := false
var ente := false
var tafel := 0.0
var erklaert := false            # Tafel „So wurde gerechnet“ ist offen
var _u := 110.0                  # Pixel je Zahl
var _nh := 0.0                   # Flughöhe als Zahl. Weit über dem höchsten Planeten wird gekappt, sonst dauert der Flug ewig
var _kam := 0.0
var _beben := 0.0
var _teile: Array[Dictionary] = []
var _schirme: Array[Dictionary] = []
var _tick := 0

static func neu(w: Wiese, zahl: int, z: Array) -> Flug:
	var f := Flug.new()
	f.wiese = w
	f.n = zahl
	f.ziele = z
	for i in z.size(): if z[i][0] == zahl: f.treffer = i
	f.ente = zahl > int(z[z.size() - 1][0])
	return f

func passe(groesse: Vector2, rand: Vector4) -> void:
	g = groesse
	r = rand
	# Bis 46 hat jede Zahl ihren festen Abstand. Bei größeren Zahlen rückt der Zahlenstrahl zusammen
	var gr := float(ziele[ziele.size() - 1][0])
	_nh = minf(n, gr * 1.35)
	_u = (130.0 if g.y > g.x else 104.0) * minf(1, 46.0 / maxf(gr, _nh))
	if tafel > 0: _tafel_knoepfe()

func planet_ort(i: int) -> Vector2: return Vector2(g.x * ((.63 if i % 2 == 0 else .85) if g.y > g.x else (.62 if i % 2 == 0 else .79)), -float(ziele[i][0]) * _u)
func mitte_x() -> float: return g.x * (.36 if g.y > g.x else .42)
func dauer() -> float: return clampf(1.7 + _nh * _u / 104.0 * .085, 2.0, 5.2)

func _ready() -> void: ort = Vector2(mitte_x(), 0)

func _process(dt: float) -> void:
	dt = minf(dt, .05)
	zeit += dt
	t += dt
	_beben = maxf(0, _beben - dt * 2.2)
	match phase:
		ZITTERN:
			ort = Vector2(mitte_x() + randf_range(-4, 4) * minf(1, t * 2), 0)
			if t < dt * 1.5:
				Klang.schub(true)
			if t > .4: _qualm(ort + Vector2(randf_range(-60, 60), 90), 1)
			if t > .95: _phase(STEIGEN)
		STEIGEN:
			var x := minf(1, t / dauer())
			hoehe = n * (x * x * (3 - 2 * x) * .55 + (1 - pow(1 - x, 2.2)) * .45)
			ort = Vector2(mitte_x() + sin(zeit * 9) * 4, -hoehe / maxf(n, 1) * _nh * _u)
			dreh = sin(zeit * 7) * .035
			if floori(-ort.y / 104.0) != _tick:
				_tick = floori(-ort.y / 104.0)
				Klang.spiele("plopp", -7, minf(2.6, .7 + 1.5 * hoehe / float(ziele[ziele.size() - 1][0])))
			if randf() < .7: _qualm(ort + Vector2(randf_range(-22, 22), 130), 1)
			if x >= 1:
				hoehe = n
				Klang.schub(false)
				_phase(LANDEN if treffer >= 0 else STOTTERN)
		LANDEN:
			var x := smoothstep(0, 1, minf(1, t / .8))
			var a := Vector2(mitte_x(), -_nh * _u)
			var b := planet_ort(treffer) + Vector2(0, -142)
			ort = a.lerp(b, x) + Vector2(0, -sin(x * PI) * 120)
			dreh = sin(x * PI) * .5
			if t >= .8 and t - dt < .8: _gelandet()
			if t > 2.0 and tafel == 0: _zeige_tafel()
		STOTTERN:
			ort = Vector2(mitte_x() + sin(t * 40) * 7, -_nh * _u + sin(t * 9) * 8)
			dreh = sin(t * 14) * .12
			if t < dt * 1.5:
				if ente:
					Klang.spiele("quak", 4)
					Klang.spiele("boing")
					_beben = 1
				else: Klang.spiele("pfft", 3)
			if randf() < .5: _qualm(ort + Vector2(randf_range(-20, 20), 110), 1)
			if t > 1.05:
				Klang.spiele("fallen", 0)
				for i in mini(n, 14): _schirme.append({p = ort + Vector2(randf_range(-50, 50), randf_range(-60, 40)), v = Vector2(randf_range(-260, 260), randf_range(-420, -120)), a = randf() * TAU, unten = false, x = randf_range(.06, .94) * g.x})
				_phase(FALLEN)
		FALLEN:
			var l := clampf(.75 + _nh * _u / 104.0 * .025, .9, 1.7)
			var x := minf(1, t / l)
			ort = Vector2(mitte_x() + sin(t * 5) * 60 * (1 - x), -_nh * _u * (1 - x * x))
			dreh += dt * 9
			if randf() < .6: _qualm(ort, 1)
			if x >= 1:
				dreh = 1.75
				ort = Vector2(mitte_x(), 40)
				_beben = 1.4
				Klang.spiele("rums", 5)
				Klang.spiele("boing", 0, .8)
				for i in 16: _qualm(ort + Vector2(randf_range(-130, 130), 60), 1)
				# Die Schirme schweben kurz über dem Boden ein, damit niemand warten muss
				for s in _schirme:
					s.p = Vector2(s.x, -randf_range(g.y * .35, g.y * .85))
					s.v = Vector2.ZERO
				_phase(UNTEN)
		UNTEN:
			if t > 1.1 and tafel == 0: _zeige_tafel()
	for s in _schirme:
		if phase == UNTEN:
			if s.p.y < 96: s.p += Vector2(sin(zeit * 2 + s.a) * 40, 210) * dt
			elif not s.unten:
				s.unten = true
				Klang.spiele("plopp", -8, randf_range(.8, 1.4))
		else:
			s.v.y = lerpf(s.v.y, 60, dt * 2)
			s.p += s.v * dt
	for i in range(_teile.size() - 1, -1, -1):
		var q := _teile[i]
		q.t -= dt
		q.p += q.v * dt
		if q.konfetti: q.v.y += 420 * dt
		if q.t <= 0: _teile.remove_at(i)
	if tafel > 0: tafel = minf(1, tafel + dt * 3.2)
	var soll := ort.y - g.y * (.12 if phase == STEIGEN else .0)
	if phase in [ZITTERN, UNTEN]: soll = -g.y * .16
	if phase == LANDEN: soll = planet_ort(treffer).y + g.y * (.2 if g.y > g.x else .22)
	_kam = lerpf(_kam, soll, 1 - exp(-dt * (14 if phase == FALLEN else 7))) if zeit > .1 else soll
	queue_redraw()

func _phase(p: int) -> void:
	phase = p
	t = 0

func tipp() -> void: pass

func _gelandet() -> void:
	neu_getroffen = not Stand.hat(wiese.nr, n)
	Stand.melde(wiese.nr, n)
	Klang.spiele("sieg", 2)
	Klang.spiele("setzen")
	_beben = .5
	dreh = 0
	for i in 70: _teile.append({p = ort + Vector2(0, 40), v = Vector2(randf_range(-420, 420), randf_range(-620, 60)), t = randf_range(1.2, 2.6), l = 2.6, r = randf_range(6, 12), c = [Mal.ROT, Mal.GELB, Mal.GRUEN, Mal.BLAU, Color.WHITE][i % 5], konfetti = true})

func _qualm(p: Vector2, k: int) -> void:
	for i in k:
		var l := randf_range(.5, 1.0)
		_teile.append({p = p, v = Vector2(randf_range(-70, 70), randf_range(0, 110)), t = l, l = l, r = randf_range(16, 34), c = Color(1, 1, 1), konfetti = false})

# ---------- Ergebnis ----------
func _zeige_tafel() -> void:
	tafel = .01
	if treffer >= 0 and neu_getroffen: Klang.spiele("stern", 2)
	_tafel_knoepfe()

func _alle() -> bool: return Stand.sterne(wiese.nr) >= ziele.size()

## Der Rechenweg dieses Laufs: je belegter Maschine [Teil, Zahl davor, Zahl danach]
func kette() -> Array:
	var l: Array = []
	var x: int = wiese.level.start
	for teil: String in wiese.stationen():
		if teil == "": continue
		var y := Level.wende(teil, x)
		l.append([teil, x, y])
		if y == 0: break
		x = y
	return l

func _erklaer_um() -> void:
	erklaert = not erklaert
	_tafel_knoepfe()

## Maße der Erklärtafel: [Fläche, Zeilenhöhen, Breite des Textes, Verkleinerung]. Passt nicht alles auf den Bildschirm, wird der Inhalt kleiner
func _erklaer_mass() -> Array:
	var b := minf(800, g.x - 24)
	var tb := b - 48 - 176 - 16
	var hoch: Array[float] = []
	var summe := 0.0
	for e: Array in kette():
		var s := Level.erklaere(e[0], e[1])
		var h := maxf(70, Mal.text_.get_multiline_string_size(s[0], HORIZONTAL_ALIGNMENT_LEFT, tb, 20).y + 42) + 14
		hoch.append(h)
		summe += h
	var platz := g.y - r.y - r.w - 24 - 132 - 96
	var k := minf(1, platz / maxf(summe, 1))
	var h := 132 + summe * k + 96
	return [Rect2(g.x / 2 - b / 2, r.y + maxf(12, (g.y - r.y - r.w - h) / 2), b, h), hoch, tb, k]

func _kiste() -> Rect2:
	var b := minf(640, g.x - 40)
	var h := 360.0 if treffer >= 0 else 328.0
	if treffer < 0: return Rect2(g.x / 2 - b / 2, r.y + (g.y * .12 if g.y > g.x else 26.0), b, h)   # oben, damit man die Bruchlandung sieht
	return Rect2(g.x / 2 - b / 2, g.y - h - 30 - r.w if g.y > g.x else g.y - h - 24, b, h)

func _tafel_knoepfe() -> void:
	wiese.knoepfe.clear()
	if erklaert:
		var f: Rect2 = _erklaer_mass()[0]
		wiese.knopf("klar", Rect2(f.get_center().x - 150, f.end.y - 88, 300, 70), _erklaer_um)
		return
	var k := _kiste()
	# Fragezeichen neben dem Rechenweg: Was haben die Maschinen gemacht?
	wiese.knopf("wie", Rect2(k.end.x - 24 - 60, k.end.y - 112 - 66, 60, 56), _erklaer_um)
	var letzte := wiese.nr % Level.JE_KLASSE == Level.JE_KLASSE - 1
	var weiter := treffer >= 0
	var y := k.end.y - 112
	if not weiter:
		wiese.knopf("nochmal", Rect2(k.get_center().x - 150, y, 300, 86), wiese.nochmal)
		return
	var w := (k.size.x - 72) / 2
	wiese.knopf("nochmal", Rect2(k.position.x + 24, y, w, 86), wiese.nochmal)
	wiese.knopf("weiter", Rect2(k.position.x + 48 + w, y, w, 86), func() -> void:
		if letzte: wiese.main.zeige_lauf(Level.klasse(wiese.nr))
		else: wiese.main.zeige_wiese(wiese.nr + 1))

func text() -> String:
	if treffer >= 0: return "Volltreffer!" if not _alle() else "Alle drei geschafft!"
	if ente: return "Quak! Zu hoch!"
	return "Fast!" if _naechstes()[1] <= 2 else "Bauchlandung!"

## [Zahl des nächsten Planeten, Abstand]
func _naechstes() -> Array:
	var best: Array = [0, 9999]
	for z: Array in ziele: if absi(int(z[0]) - n) < best[1]: best = [z[0], absi(int(z[0]) - n)]
	return best

func zeile() -> String:
	if treffer >= 0: return "%d Pidis" % n if n != 1 else "1 Pidi"
	var q := _naechstes()
	return "%d Pidis. Für die %d %s." % [n, q[0], ("fehlt einer" if q[1] == 1 else "fehlen %d" % q[1]) if n < q[0] else ("war es einer zu viel" if q[1] == 1 else "waren es %d zu viele" % q[1])]

# ---------- Zeichnen ----------
func bild(p: Vector2) -> Vector2: return Vector2(p.x, p.y - _kam + g.y * .56)

func _draw() -> void:
	var beb := Vector2(randf_range(-1, 1), randf_range(-1, 1)) * _beben * 11
	draw_set_transform(beb)
	var hoch := -_kam / _u
	var gr := float(ziele[ziele.size() - 1][0])
	var x := clampf(hoch / (gr * .62), 0, 1)
	var a := Color(.14, .48, .92).lerp(Color(.05, .04, .2), x)
	var b := Color(.62, .88, 1).lerp(Color(.2, .13, .45), x)
	Mal.verlauf(self, Rect2(-20, -20, g.x + 40, g.y + 40), a, b)
	var z := RandomNumberGenerator.new()
	z.seed = 9
	for i in 90:
		var tiefe := z.randf_range(.12, .4)
		var p := Vector2(z.randf() * g.x, fposmod(z.randf() * g.y - _kam * tiefe, g.y))
		Mal.punkt(self, p, z.randf_range(1, 3.2), Color(1, 1, 1, clampf(x * 1.5 - .3, 0, .9)))
	for i in 9:
		var p := Vector2(g.x * fmod(.13 + i * .37, 1.0), -(.8 + i * .55) * gr * .07 * _u)
		var q := bild(p)
		if q.y > -120 and q.y < g.y + 120: Mal.mitte(self, "wolke", q, 110 + (i % 3) * 30, Color(1, 1, 1, .8))
	_boden()
	_strahl()
	for i in ziele.size():
		var q := bild(planet_ort(i))
		if q.y < -200 or q.y > g.y + 200: continue
		var jubel := 1.0 + (absf(sin(zeit * 8)) * .07 if i == treffer and phase == LANDEN and t > .8 else 0.0)
		Mal.mitte(self, "planet_" + ziele[i][1], q, 215, Color.WHITE, Vector2(2 - jubel, jubel), sin(zeit + i) * .04)
		Mal.schild(self, str(ziele[i][0]), q + Vector2(0, 98), 40, Mal.GELB if Stand.hat(wiese.nr, ziele[i][0]) else Mal.CREME)
	if ente:
		var q := bild(Vector2(mitte_x() + 20, -_nh * _u - 200))
		Mal.mitte(self, "ente", q + Vector2(0, sin(zeit * 2) * 6), 190, Color.WHITE, Vector2.ONE, sin(t * 20) * .1 if phase == STOTTERN else 0.0)
	for q in _teile:
		if not q.konfetti: Mal.punkt(self, bild(q.p), q.r * (1.6 - q.t / q.l), Color(q.c, .75 * q.t / q.l))
	var feuer := 0.0
	if phase == ZITTERN: feuer = clampf((t - .4) * 2, 0, 1)
	elif phase == STEIGEN: feuer = 1.15 - .5 * minf(1, t / dauer())
	elif phase == LANDEN and t < .8: feuer = .5
	elif phase == STOTTERN: feuer = .3 if sin(t * 30) > .4 else 0.0
	var st := Vector2(1 + sin(zeit * 40) * .03, 1) if phase == ZITTERN else Vector2.ONE
	if phase == UNTEN: st = Vector2(1, 1 - .25 * maxf(0, 1 - t * 3))
	Mal.rakete(self, bild(ort), 230 - (90 * smoothstep(0, 1, minf(1, t / .8)) if phase == LANDEN else 0.0), dreh, st, feuer, zeit)
	_pidis()
	for q in _teile: if q.konfetti: draw_rect(Rect2(bild(q.p) - Vector2(q.r, q.r * .6) / 2, Vector2(q.r, q.r * absf(sin(q.t * 9)) + 2)), q.c)
	# mitlaufende Zahl
	if (phase in [STEIGEN, STOTTERN, ZITTERN] or (phase == LANDEN and t < .8)) and tafel == 0: Mal.schreib(self, str(roundi(hoehe) if phase != ZITTERN else 0), bild(ort) + (Vector2(0, -170) if g.y > g.x else Vector2(-150, -20)), 78, Color.WHITE, 20)
	if tafel > 0: _male_tafel()

func _boden() -> void:
	var y := bild(Vector2(0, 100)).y
	if y > g.y + 260: return
	for i in 7: Mal.stell(self, "berg", Vector2(g.x * (i + .3) / 6.5, y + 8), 150 + (i * 53) % 90, Color(.86, .93, 1))
	for i in 9: Mal.stell(self, "baum", Vector2(g.x * (i + .2) / 8.5, y + 14), 100 + (i * 37) % 60)
	Mal.verlauf(self, Rect2(-20, y, g.x + 40, maxf(10, g.y - y + 40)), Color(.5, .84, .27), Color(.28, .66, .16))
	draw_set_transform(bild(Vector2(mitte_x(), 118)), 0, Vector2(1, .3))
	Mal.punkt(self, Vector2.ZERO, 170, Color(.55, .38, .2))
	Mal.punkt(self, Vector2(0, -8), 156, Color(.93, .76, .48))
	draw_set_transform(Vector2.ZERO)

## Zahlenstrahl am linken Rand. Die Schrittweite passt sich an, damit die Zahlen lesbar bleiben
func _strahl() -> void:
	var x := r.x + 34.0
	var gr := maxf(float(ziele[ziele.size() - 1][0]), _nh) * 1.08
	var schritt := 1
	for s: int in [1, 2, 5, 10, 20, 50, 100, 200, 500, 1000, 2000, 5000]:
		schritt = s
		if s * _u >= 52: break
	draw_line(Vector2(x, maxf(-10, bild(Vector2(0, -(gr + schritt) * _u)).y)), Vector2(x, minf(g.y + 10, bild(Vector2.ZERO).y)), Color(1, 1, 1, .85), 7, true)
	var marken := {}             # Zahl -> ist ein Planet
	var i := maxi(0, floori((-_kam - g.y * .5) / _u / schritt)) * schritt
	var bis := i + ceili(g.y / _u) + schritt * 2
	while i <= bis and i <= gr + schritt:
		marken[i] = false
		i += schritt
	for z: Array in ziele: marken[int(z[0])] = true
	for k: int in marken:
		var ziel: bool = marken[k]
		var y := bild(Vector2(0, -k * _u)).y
		if y < -40 or y > g.y + 40: continue
		# Marken, die einem Planeten zu nahe kommen, weichen ihm
		var eng := false
		for z: Array in ziele:
			if not ziel and absf(int(z[0]) - k) * _u < 34: eng = true
		if eng: continue
		var gross := ziel or (k / schritt) % 5 == 0
		draw_line(Vector2(x - 12, y), Vector2(x + (32 if gross else 18), y), Mal.GELB if ziel else Color.WHITE, 8 if gross else 5, true)
		var gr_schrift := (40 if gross else 26) if k < 1000 else (32 if gross else 22)
		Mal.schreib(self, str(k), Vector2(x + 54 + Mal.breite(str(k), gr_schrift) / 2, y), gr_schrift, Mal.GELB if ziel else Color(1, 1, 1, 1.0 if gross else .8), 12 if gross else 8)
		if ziel:
			var ende := g.x * .62 - 110
			var p := x + 150
			while p < ende:
				draw_line(Vector2(p, y), Vector2(minf(ende, p + 14), y), Color(1, .85, .3, .45), 4)
				p += 30

func _pidis() -> void:
	if phase == LANDEN and t > .8:
		var m := bild(planet_ort(treffer))
		var k := mini(n, 11)
		for i in k:
			var e := clampf((t - .8 - i * .07) * 3, 0, 1)
			if e <= 0: continue
			var w := -PI / 2 + (float(i) - (k - 1) / 2.0) * .3 + (.42 if i > (k - 1) / 2.0 else -.42)
			var fuss := m + Vector2(cos(w), sin(w)) * 82
			var p := (m + Vector2(0, -150)).lerp(fuss, e) + Vector2(0, -sin(e * PI) * 60)
			var h := absf(sin(zeit * 8 + i)) * 14 * e
			Mal.stell(self, "pidi_all" if i % 3 == 0 else "pidi", p + Vector2(cos(w), sin(w)) * h, 62, Color.WHITE, Vector2.ONE, w + PI / 2)
	for s in _schirme:
		var p := bild(s.p)
		if p.y < -160 or p.y > g.y + 160: continue
		if not s.unten:
			if phase != FALLEN or t > .25: Mal.mitte(self, "schirm", p + Vector2(0, -78), 96, Color.WHITE, Vector2.ONE, sin(zeit * 2 + s.a) * .1)
			Mal.mitte(self, "pidi", p, 58, Color.WHITE, Vector2.ONE, sin(zeit * 3 + s.a) * .2)
		else:
			Mal.schatten(self, p + Vector2(0, 26), 44)
			Mal.stell(self, "pidi", p + Vector2(0, 30 - absf(sin(zeit * 6 + s.a)) * 9), 62)
	if phase == UNTEN:   # Sternchen über der verbeulten Rakete
		for i in 4:
			var w := zeit * 3 + i * TAU / 4
			Mal.mitte(self, "stern", bild(ort) + Vector2(cos(w) * 90 + 60, -110 + sin(w) * 22), 34)

## Rechenweg in einer Zeile: Zahl, Maschine, Zahl, Maschine, Zahl. Wird so klein gemalt, dass er in die Breite passt
func _male_kette(m: Vector2, breit: float) -> void:
	var l := kette()
	if l.is_empty(): return
	var gr := 27
	var gesamt := 0.0
	while gr >= 12:
		gesamt = Mal.breite(str(l[0][1]), gr)
		for e: Array in l: gesamt += Mal.teilbreite(e[0], gr - 3) + Mal.breite(str(e[2]) if int(e[2]) > 0 else "?", gr) + gr * 1.1
		if gesamt <= breit: break
		gr -= 1
	var x := m.x - gesamt / 2
	var zb := Mal.breite(str(l[0][1]), gr)
	Mal.schreib(self, str(l[0][1]), Vector2(x + zb / 2, m.y), gr, Mal.TINTE)
	x += zb + gr * .3
	for e: Array in l:
		var tb := Mal.teilbreite(e[0], gr - 3)
		Mal.teilschild(self, e[0], Vector2(x + tb / 2, m.y), gr - 3)
		x += tb + gr * .25
		wiese.male_pfeil(self, Vector2(x + gr * .12, m.y), gr * .22, Mal.TINTE)
		x += gr * .55
		var z := str(e[2]) if int(e[2]) > 0 else "?"
		zb = Mal.breite(z, gr)
		Mal.schreib(self, z, Vector2(x + zb / 2, m.y), gr, Mal.TINTE if int(e[2]) > 0 else Mal.ROT)
		x += zb + gr * .3

## „So wurde gerechnet“: je Maschine ihr Schild, ein Satz in einfachen Worten und die Rechnung mit den Zahlen dieses Laufs
func _male_erklaerung() -> void:
	var mass := _erklaer_mass()
	var f: Rect2 = mass[0]
	var hoch: Array = mass[1]
	var tb: float = mass[2]
	var k: float = mass[3]
	draw_rect(Rect2(Vector2.ZERO, g), Color(.05, .08, .2, .45))
	Mal.kasten(self, f, Mal.CREME, 34, 6, 8)
	var l := kette()
	Mal.schreib(self, "So wurde gerechnet", Vector2(f.get_center().x, f.position.y + 44), 36 if g.x > 700 else 30, Mal.TINTE)
	Mal.schreib(self, "Am Start: %d %s" % [int(wiese.level.start), "Pidi" if int(wiese.level.start) == 1 else "Pidis"], Vector2(f.get_center().x, f.position.y + 92), 24, Mal.TINTE, 0, Mal.text_)
	Mal.basis = Transform2D(0.0, Vector2(k, k), 0.0, Vector2(f.get_center().x * (1 - k), (f.position.y + 132) * (1 - k)))
	draw_set_transform_matrix(Mal.basis)
	var y := f.position.y + 132
	for i in l.size():
		var e: Array = l[i]
		var s := Level.erklaere(e[0], e[1])
		var h: float = hoch[i]
		if i % 2 == 0: Mal.flaeche(self, Rect2(f.position.x + 16, y, f.size.x - 32, h - 8), Color(.95, .88, .72), 18)
		Mal.teilschild(self, e[0], Vector2(f.position.x + 24 + 88, y + (h - 8) / 2), 24, 168)
		var x := f.position.x + 24 + 176 + 12
		var sh := Mal.text_.get_multiline_string_size(s[0], HORIZONTAL_ALIGNMENT_LEFT, tb, 20).y
		var oben := y + (h - 8 - sh - 34) / 2
		draw_multiline_string(Mal.text_, Vector2(x, oben + Mal.text_.get_ascent(20)), s[0], HORIZONTAL_ALIGNMENT_LEFT, tb, 20, -1, Mal.TINTE)
		# Hochzahlen und Wurzeln kann nur die Formelschrift richtig setzen
		var sf: Font = Mal.titel
		for z in "²³⁴√":
			if s[1].contains(z): sf = Mal.formel
		var rg := 25
		while rg > 15 and Mal.breite(s[1], rg, sf) > tb: rg -= 1
		draw_string(sf, Vector2(x, oben + sh + 8 + sf.get_ascent(rg)), s[1], HORIZONTAL_ALIGNMENT_LEFT, -1, rg, Mal.BLAU if int(e[2]) > 0 else Mal.ROT)
		y += h
	Mal.basis = Transform2D.IDENTITY
	draw_set_transform_matrix(Mal.basis)
	var q := wiese.male_knopf(self, "klar", Mal.GRUEN, 28)
	Mal.schreib(self, "Alles klar", q, 30, Color.WHITE, 8)

func _male_tafel() -> void:
	if erklaert:
		_male_erklaerung()
		return
	var k := _kiste()
	var e := 1 + 2.4 * pow(tafel - 1, 3) + 1.4 * pow(tafel - 1, 2)
	k.position.y += (1 - e) * (420 if treffer >= 0 else -420)
	Mal.kasten(self, k, Mal.CREME, 34, 6, 8)
	var m := Vector2(k.get_center().x, k.position.y)
	Mal.schreib(self, text(), m + Vector2(0, 54), 46 if text().length() < 16 else 38, Mal.GRUEN if treffer >= 0 else Mal.ROT)
	if treffer >= 0:
		for i in ziele.size():
			var da := Stand.hat(wiese.nr, ziele[i][0])
			var p := m + Vector2((i - 1) * 118, 124)
			var s := 1.0
			if i == treffer and neu_getroffen: s = 1 + maxf(0, sin(minf(1, (tafel - .3) * 1.4) * PI)) * .5
			Mal.mitte(self, "stern" if da else "stern_leer", p, 92, Color.WHITE, Vector2.ONE * s)
			var zahl := str(ziele[i][0])
			Mal.schreib(self, zahl, p + Vector2(0, 4), [30, 30, 26, 20, 16][mini(zahl.length(), 4)], Mal.TINTE if da else Color(1, 1, 1, .9))
	else:
		var zg := 31 if g.x > 700 else 28
		while zg > 18 and Mal.breite(zeile(), zg, Mal.text_) > k.size.x - 40: zg -= 1
		Mal.schreib(self, zeile(), m + Vector2(0, 112), zg, Mal.TINTE, 0, Mal.text_)
	# Rechenweg dieses Laufs, daneben das Fragezeichen für die Erklärung
	var ky := k.end.y - 112 - 38
	Mal.flaeche(self, Rect2(k.position.x + 20, ky - 30, k.size.x - 40, 60), Color(.95, .88, .72), 20)
	_male_kette(Vector2(k.position.x + (k.size.x - 76) / 2 + 4, ky), k.size.x - 76 - 44)
	if wiese.knoepfe.is_empty(): return
	var wm := wiese.male_knopf(self, "wie", Mal.BLAU, 22)
	Mal.schreib(self, "?", wm, 34, Color.WHITE, 7)
	var q := wiese.male_knopf(self, "nochmal", Mal.BLAU if treffer < 0 else Color(.6, .8, 1), 30)
	var satz := "Umbauen" if treffer < 0 else "Nochmal" if _alle() else "Andere Zahl"
	Mal.schreib(self, satz, q, 34 if treffer < 0 else 28, Color.WHITE if treffer < 0 else Mal.TINTE, 9 if treffer < 0 else 0)
	if treffer >= 0:
		q = wiese.male_knopf(self, "weiter", Mal.GRUEN, 30)
		Mal.schreib(self, "Weiter", q + Vector2(-16, 0), 34, Color.WHITE, 9)
		wiese.male_pfeil(self, q + Vector2(88, 0), 15, Color.WHITE)
