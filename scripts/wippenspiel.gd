class_name Wippenspiel
extends Spielzeug
## Spielzeug 2: die Wippe des fliegenden Händlers. Links liegt seine Ware, rechts legt das Kind Äpfel auf:
## einzeln, als Zweig (2), als Ast (5) oder als vollen Korb (10). Steht die Wippe gerade, gilt der Tausch. Regeln: Probe.Wippe
const HAENDLER := Color(1.3, .86, .5)
var w: Probe.Wippe
var e := 290.0
var achse := Vector2.ZERO
var winkel := 0.0
var _dreh := 0.0                   # Drehgeschwindigkeit
var _gleich := 0.0                 # Sekunden im Gleichgewicht
var _fertig := -1.0                # Sekunden seit dem Handschlag
var _zettel := {}
var _flink := false
var _felder: Array = []            # Vorrat unten: [Wert, Rect2]
var _stuecke: Array = []           # was rechts liegt: [Nummer in w.rechts, Mitte auf dem Brett, Wert]
var _neu := {}                     # Nummer in w.rechts -> Sekunden, seit es aufgelegt wurde
var _holen := false
var _holen_gesagt := false
var _gerade_gesagt := false

func _ready() -> void:
	super()
	w = probe.wippe_spiel()
	if w.frei: stelle_aufgabe("wippe")      # der Händler wiegt seine Sachen: kostet nichts
	else: satz = Sprache.TAUSCH

func _erklaer_schluessel() -> String: return "wippe/tausch" if not w.frei else super()

## Die Stücke, die es heute gibt
func _werte() -> Array[int]:
	var l: Array[int] = []
	for v in Probe.Wippe.WERTE:
		if w.erlaubt.has(v): l.append(v)
	return l

func ordne() -> void:
	e = 270.0 if hochkant else 300.0
	achse = Vector2(g.x / 2, g.y * (.5 if hochkant else .44))

func _ziel() -> float:
	var d := w.liegt() - w.soll()
	return signf(d) * deg_to_rad(15) * tanh(absf(d) / 5.0)

func schritt(dt: float) -> void:
	for nr: int in _neu.keys(): _neu[nr] += dt
	# Das Brett schwingt nach und kommt zur Ruhe
	_dreh += ((_ziel() - winkel) * 46 - _dreh * 6.5) * dt
	winkel += _dreh * dt
	_ordne_stuecke()
	_felder.clear()
	_holen = false
	if not laeuft(): return
	if _fertig >= 0:
		_fertig += dt
		if _fertig > (2.6 if not _zettel.is_empty() else 1.7): schliesse()
		return
	var hoch := 132.0 if hochkant else 112.0
	var werte := _werte()
	var breit := minf(170, (g.x - r.x - r.z - 30) / 4)
	var x0 := g.x / 2 - breit * werte.size() / 2.0
	var y := g.y - r.w - hoch - 18
	for i in werte.size():
		var f := Rect2(x0 + i * breit + 5, y, breit - 10, hoch)
		_felder.append([werte[i], f])
		knopf("wert%d" % i, f, _lege.bind(werte[i], f.get_center()))
	if not w.reicht():
		if not _holen_gesagt and blende >= 1: Klang.sprich(Sprache.AEPFEL_HOLEN)
		_holen_gesagt = _holen_gesagt or blende >= 1
		_holen = true
		knopf("holen", Rect2(g.x / 2 - 150, y - 80, 300, 64), _hole_aepfel)
	# Steht die Wippe gerade, aber es ginge mit weniger Stücken: Das sagt die Blase, und die Stimme
	var gerade := w.gleich() and absf(winkel) < .03 and w.frei and not w.fertig()
	if gerade and not _gerade_gesagt: Klang.sprich(Sprache.GERADE, true)
	_gerade_gesagt = gerade
	if w.gleich() and absf(winkel) < .012 and absf(_dreh) < .05:
		_gleich += dt
		if _gleich > .8:
			if not w.frei: _handschlag()
			elif w.fertig(): _gewogen()
	else: _gleich = 0

func _lege(wert: int, von: Vector2) -> void:
	if _fertig >= 0: return
	if not w.lege(wert):
		Klang.spiele("pfft", -8)
		return
	_neu[w.rechts.size() - 1] = 0.0
	_gleich = 0
	Klang.spiele("plopp", -5, 1.3 - wert * .04)
	_dreh += .25
	funke(von + Vector2(0, -40), 3, Color(1, .9, .6))

func _hole_aepfel() -> void:
	danach = insel.oeffne_korb
	schliesse()

## Gewogen: Die Wippe steht gerade, so wie die Aufgabe es will
func _gewogen() -> void:
	var seite := {}
	if w.rechts.size() >= 2:
		var teile := w.rechts.duplicate()
		teile.sort()
		teile.reverse()
		seite = {art = "wippe", teile = teile, summe = w.liegt()}
	_ende(probe.gewogen(w), seite)

func _handschlag() -> void:
	_flink = w.flink() and w.rechts.size() >= 2
	_zettel = {}
	if w.rechts.size() >= 2:
		var teile := w.rechts.duplicate()
		teile.sort()
		teile.reverse()
		_zettel = {art = "wippe", teile = teile, summe = w.liegt()}
	if not probe.getauscht(w): return
	_fertig = 0.0
	Klang.spiele("sieg", -5)
	Klang.sprich(Sprache.ABGEMACHT, true, true)
	funke(achse + Vector2(0, -80), 22)
	var typ := w.typ
	danach = func() -> void: insel.stelle_auf(typ)

## Wo jedes Stück rechts auf dem Brett liegt (im Maß des Bretts, Nullpunkt = Achse). Große Stücke unten
func _ordne_stuecke() -> void:
	_stuecke.clear()
	var a := .125 * e
	var folge: Array = []
	for i in w.rechts.size(): folge.append([w.rechts[i], i])
	folge.sort_custom(func(p: Array, q: Array) -> bool: return p[0] > q[0] or (p[0] == q[0] and p[1] < q[1]))
	var breit := .7 * e
	var x := 0.0
	var y := -.07 * e
	var zeile := 0.0
	for p: Array in folge:
		var gr := _mass(p[0], a)
		if x + gr.x > breit + 1:
			x = 0
			y -= zeile
			zeile = 0
		_stuecke.append([p[1], Vector2(.7 * e - breit / 2 + x + gr.x / 2, y - gr.y / 2), p[0]])
		x += gr.x + 3
		zeile = maxf(zeile, gr.y)

func _mass(wert: int, a: float) -> Vector2:
	match wert:
		10: return Vector2(5 * a + 12, 2 * a + 12)
		5: return Vector2(5 * a, a)
		2: return Vector2(2 * a, a)
	return Vector2(a, a)

func beginn(p: Vector2) -> void:
	if _fertig >= 0: return
	# Ein Stück auf der Wippe antippen: wieder herunternehmen
	var q := (p - achse).rotated(-winkel)
	var best := -1
	var weit := 70.0
	for s: Array in _stuecke:
		var d := (s[1] as Vector2).distance_to(q)
		if d < weit:
			weit = d
			best = int(s[0])
	if best < 0 and Rect2(.3 * e, -.9 * e, .8 * e, .95 * e).has_point(q) and not w.rechts.is_empty(): best = w.rechts.size() - 1
	if best < 0: return
	w.nimm(best)
	var neu_ := {}
	for nr: int in _neu:
		if nr < best: neu_[nr] = _neu[nr]
		elif nr > best: neu_[nr - 1] = _neu[nr]
	_neu = neu_
	_gleich = 0
	_dreh -= .2
	Klang.spiele("plopp", -8, .8)

## Ein Stück: Apfel, Zweig mit zwei, Ast mit fünf oder voller Korb. m = Mitte, a = Größe eines Apfels
func _male_stueck(wert: int, m: Vector2, a: float, farbe := Color.WHITE) -> void:
	match wert:
		10:
			Mal.flaeche(self, Rect2(m - Vector2(5 * a + 12, 2 * a + 12) / 2, Vector2(5 * a + 12, 2 * a + 12)), Color(.62, .42, .22, farbe.a), int(a * .4))
			Mal.flaeche(self, Rect2(m - Vector2(5 * a + 4, 2 * a + 4) / 2, Vector2(5 * a + 4, 2 * a + 4)), Color(.86, .68, .4, farbe.a), int(a * .32))
			for i in 10: Spielbild.apfel(self, m + Vector2((i % 5 - 2) * a, (i / 5 - .5) * a), a * .98, farbe)
		5, 2:
			draw_line(m + Vector2(-wert * a / 2 + 4, -a * .34), m + Vector2(wert * a / 2 - 4, -a * .42), Color(.5, .32, .14, farbe.a), maxf(3, a * .16), true)
			for i in wert: Spielbild.apfel(self, m + Vector2((i - (wert - 1) / 2.0) * a, a * .04), a * 1.02, farbe)
		_: Spielbild.apfel(self, m, a * 1.05, farbe)

func _draw() -> void:
	male_grund(Color(.6, .84, .98), Color(.9, .96, .95), .62 if hochkant else .64, Color(.56, .8, .4))
	var a := .125 * e
	# Ballon und Händler
	var bx := r.x + (110.0 if hochkant else 170.0)
	var by := achse.y - e * (1.05 if hochkant else .7) + sin(zeit * 1.3) * 8
	Mal.mitte(self, "s_ballon", Vector2(bx, by), 330 if hochkant else 400)
	var froh := 1.0 if _fertig >= 0 else 0.0
	var boden := achse.y + .46 * e
	Spielbild.pidi(self, Vector2(achse.x - 1.38 * e if not hochkant else r.x + 70, boden + 26), 1.5, HAENDLER, zeit + 1.2, "r" if _fertig < 0 and fposmod(zeit, 5) > 3.6 else "", froh, true, froh)
	# Wippe
	Mal.schatten(self, Vector2(achse.x, boden + 2), 1.1 * e, .16)
	Spielbild.teil(self, "s_bock", achse + Vector2(0, .24 * e), e)
	Spielbild.teil(self, "s_brett", achse, e, winkel)
	# links die Ware, wer mitfährt, sitzt daneben. Alles auf dem Brett dreht sich mit
	var ware := 1.0 if _fertig < 0 else maxf(0, 1 - _fertig * 3)
	Mal.basis = Transform2D(winkel, achse)
	if w.frei:
		# beim Wiegen liegt eine Sache des Händlers auf der Wippe
		var hoch := (.86 if w.bild.begins_with("n_") else .46) * e
		Mal.stell(self, w.bild, Vector2(-.72 * e + (.1 * e if w.mit_l > 0 else 0.0), -.05 * e + (hoch * .16 if w.bild.begins_with("n_") else 0.0)), hoch)
	elif ware > 0:
		var hoch := (.82 if Daten.gross(w.typ) == 1 else .6) * e * ware
		Mal.stell(self, Daten.bild(w.typ), Vector2(-.72 * e + (.1 * e if w.mit_l > 0 else 0.0), -.05 * e + hoch * .16), hoch)
	Mal.basis = Transform2D.IDENTITY
	draw_set_transform(Vector2.ZERO)
	if w.mit_l > 0: Spielbild.pidi(self, achse + Vector2(-1.0 * e, -.07 * e).rotated(winkel), 1.0, Probe.ton_von("naschi" if w.mit_r == 0 else "mimi"), zeit, "", 0, false)
	if w.mit_r > 0: Spielbild.pidi(self, achse + Vector2(1.0 * e, -.07 * e).rotated(winkel), 1.0, Probe.ton_von("momo" if w.mit_l > 0 else "naschi"), zeit + .4, "", 0, false)
	# rechts die Äpfel
	draw_set_transform(achse, winkel)
	for s: Array in _stuecke:
		var seit := float(_neu.get(int(s[0]), 9.0))
		var fall := (1 - ease(minf(1, seit * 5), .35)) * 70
		_male_stueck(int(s[2]), (s[1] as Vector2) - Vector2(0, fall), a)
	draw_set_transform(Vector2.ZERO)
	# Stern über der Achse: leuchtet, wenn die Wippe gerade steht
	var gerade := w.gleich() and absf(winkel) < .03
	var sm := achse + Vector2(0, -.42 * e)
	if gerade and w.frei and not w.fertig() and laeuft(): male_blase(Sprache.GERADE, sm + Vector2(0, -40))
	if gerade or _fertig >= 0 or fertig_seit >= 0:
		Mal.punkt(self, sm, 44 + sin(zeit * 8) * 4, Color(1, .92, .4, .45))
		Spielbild.stern(self, sm, 30 + 4 * sin(zeit * 8), Mal.GELB, sin(zeit * 2) * .2)
	else: Spielbild.stern(self, sm, 22, Color(1, 1, 1, .5))
	if _fertig >= 0:
		# Die Ware wird zum Paket und hüpft in die Mitte
		var k := ease(minf(1, _fertig * 2.2), .4)
		var von := achse + Vector2(-.72 * e, -.3 * e)
		var nach := Vector2(g.x / 2, g.y - r.w - 150)
		Mal.mitte(self, "s_paket", von.lerp(nach, k) - Vector2(0, 160 * 4 * k * (1 - k) * .5), 120 + 30 * sin(minf(1, _fertig * 2.2) * PI))
		# Der Zettel erscheint dort, wo eben noch die Ware lag
		male_zettel(_zettel, Vector2(achse.x, maxf(r.y + 190, achse.y - .95 * e)) if hochkant else achse + Vector2(-.85 * e, -.52 * e), _fertig - .3)
		if _flink and _fertig > .7:
			var t := _fertig - .7
			Spielbild.herz(self, Vector2(achse.x - 1.38 * e if not hochkant else r.x + 70, boden - 150 - t * 50), 56 * minf(1, t * 6), 1 - smoothstep(1, 1.5, t))
	elif laeuft():
		# Vorrat unten: die Sorten Stücke, die es heute gibt
		for nr in _felder.size():
			var f: Array = _felder[nr]
			var wert := int(f[0])
			var feld: Rect2 = f[1]
			var geht := w.kann(wert)
			var m := male_knopf(self, "wert%d" % nr, Mal.CREME if geht else Color(.9, .88, .82), 24)
			var klein := minf(a, (feld.size.x - 26) / (5.2 if wert >= 5 else 2.4))
			_male_stueck(wert, m + Vector2(0, 2), klein, Color(1, 1, 1, 1.0 if geht else .3))
		if _holen:
			var m := male_knopf(self, "holen", Mal.GELB, 26)
			Mal.mitte(self, "s_korb_voll", m + Vector2(-104, 0), 40)
			Mal.schreib(self, "Äpfel holen", m + Vector2(24, 0), 27, Mal.TINTE)
		elif int(probe.statistik.tausch) + int(probe.gemacht.get("wippe", 0)) < 2:
			# Die ersten Male: ein Pfeil auf ein Stück, das gut passt
			var fehlt := w.soll() - w.liegt()
			if still > 2.5 and fehlt > 0:
				var best := -1
				for i in _felder.size():
					if int(_felder[i][0]) <= fehlt and w.kann(int(_felder[i][0])): best = i      # das größte Stück, das noch passt
				if best >= 0: male_zeiger((_felder[best][1] as Rect2).get_center() + Vector2(0, -62))
	male_fluege()
	male_satz()
	male_ende()
	male_rahmen(not w.frei)
	# Was im Lager übrig bleibt, steht oben links: Dort zieht die Wippe ihre Äpfel ab
	if not w.frei and _fertig < 0 and w.liegt() > 0:
		var t := "− %d" % w.liegt()
		Mal.schreib(self, t, Vector2(r.x + 150 + Mal.breite(str(insel.dorf.vorrat("apfel")), 34) + Mal.breite(t, 26) / 2, r.y + 47), 26, Mal.TINTE)

func selbst() -> void:
	if _fertig >= 0 or not w.frei: return
	var rest := w.soll() - w.liegt()
	if rest < 0:
		w.nimm(w.rechts.size() - 1)
		return
	var werte := _werte()
	werte.sort()
	werte.reverse()
	for wert in werte:
		if wert <= rest and Probe.Wippe.wenigste_mit(rest - wert, w.erlaubt) + 1 == Probe.Wippe.wenigste_mit(rest, w.erlaubt):
			_lege(wert, achse)
			return
