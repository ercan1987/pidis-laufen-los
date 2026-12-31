class_name Uhrspiel
extends Spielzeug
## Spielzeug 16: die Turmuhr. Eine Zahl am Zifferblatt antippen: Der kleine Zeiger springt dorthin. Die Knöpfe drehen eine Stunde vor
## oder zurück, bei manchen Aufgaben auch eine halbe. Die Glocke läuten, wenn die Uhr stimmt. Regeln: Regeln.Uhr
var u: Regeln.Uhr
var a := {}
var mitte_ := Vector2.ZERO
var weite := 220.0
var _gross := 0.0                 # Winkel des großen Zeigers, läuft weich nach
var _klein := 0.0
var _nein := -9.0
var _gong := -1.0

func _ready() -> void:
	super()
	stelle_aufgabe("uhr")
	a = probe.aufgabe("uhr")
	u = probe.regel("uhr")
	_klein = _winkel_klein(u.zeit)
	_gross = _winkel_gross(u.zeit)

func ordne() -> void:
	weite = minf(minf(250, (g.x - r.x - r.z) * (.4 if hochkant else .2)), (g.y - r.w - oben() - (340.0 if hochkant else 170.0)) / 2.35)
	mitte_ = Vector2(g.x / 2, oben() + weite * 1.35 + (40.0 if hochkant else 6.0))

static func _winkel_klein(z: int) -> float: return z / 24.0 * TAU
static func _winkel_gross(z: int) -> float: return (z % 2) * PI
func _zahl(h: int) -> Vector2: return mitte_ + Vector2.UP.rotated(h / 12.0 * TAU) * weite * .78

func _knopf(i: int) -> Rect2:
	var n := 4 if u.halb else 3
	var breit := minf(170, (g.x - r.x - r.z - (40.0 if hochkant else 420.0)) / n)
	return Rect2(g.x / 2 + (i - n / 2.0) * breit + 5, g.y - r.w - 128, breit - 10, 112)

func sprech_art() -> String: return "halb" if u.halb else ""

func schritt(dt: float) -> void:
	_klein = lerp_angle(_klein, _winkel_klein(u.zeit), minf(1, dt * 9))
	_gross = lerp_angle(_gross, _winkel_gross(u.zeit), minf(1, dt * 9))
	if _gong >= 0:
		_gong += dt
		if _gong > .8:
			_gong = -1.0
			var seite := {}
			if a.has("rechnung"): seite = {art = "rechnung", teile = [int(a.rechnung[0]), int(a.rechnung[1])], summe = int(a.rechnung[2])}
			melde(u, seite)
		return
	if not laeuft(): return
	for h in range(1, 13): knopf("z%d" % h, Rect2(_zahl(h) - Vector2.ONE * weite * .17, Vector2.ONE * weite * .34), _stelle.bind(h))
	knopf("zurueck", _knopf(0), _drehe.bind(-2))
	knopf("vor", _knopf(1), _drehe.bind(2))
	if u.halb: knopf("halb", _knopf(2), _drehe.bind(1))
	knopf("glocke", _knopf(3 if u.halb else 2), _laeute)

func _stelle(h: int) -> void:
	if not laeuft() or _gong >= 0: return
	u.stelle(h)
	Klang.spiele("klick", -4, 1.1)
func _drehe(halbe: int) -> void:
	if not laeuft() or _gong >= 0: return
	u.drehe(halbe)
	Klang.spiele("klick", -4, 1.3 if halbe > 0 else .9)
func _laeute() -> void:
	if not laeuft() or _gong >= 0: return
	if u.laeute():
		_gong = 0.0
		Klang.spiele("stern", -3)
		funke(mitte_ + Vector2(0, -weite), 12)
	else:
		_nein = zeit
		Klang.spiele("boing", -5)

## Zifferblatt mit Zeigern. Die Zahlen nur auf der großen Uhr
func _male_uhr(m: Vector2, ra: float, klein: float, gross: float, zahlen: bool) -> void:
	Mal.punkt(self, m, ra * 1.09, Color(.42, .27, .13))
	Mal.punkt(self, m, ra, Color(1, .98, .9))
	for h in range(1, 13):
		var v := Vector2.UP.rotated(h / 12.0 * TAU)
		if zahlen: Mal.schreib(self, str(h), m + v * ra * .78, int(ra * .2), Mal.TINTE)
		else: Mal.punkt(self, m + v * ra * .8, ra * .06, Mal.TINTE)
	var vg := Vector2.UP.rotated(gross)
	var vk := Vector2.UP.rotated(klein)
	draw_line(m - vg * ra * .08, m + vg * ra * (.6 if zahlen else .68), Color(.25, .32, .55), maxf(5, ra * .05), true)
	draw_line(m - vk * ra * .08, m + vk * ra * .42, Mal.ROT, maxf(7, ra * .085), true)
	Mal.punkt(self, m, ra * .07, Mal.TINTE)

func _draw() -> void:
	male_grund(Color(.56, .82, .98), Color(.86, .95, .96), .22, Color(.5, .78, .36))
	# Turm: Schaft unter der Uhr, rotes Dach darüber
	var ruck := sin((zeit - _nein) * 36) * 7 * maxf(0, 1 - (zeit - _nein) * 2.4)
	var m := mitte_ + Vector2(ruck, 0)
	Mal.flaeche(self, Rect2(m.x - weite * .62, m.y, weite * 1.24, g.y), Color(.95, .88, .74), 0)
	for sx: float in [-1.0, 1.0]: Mal.flaeche(self, Rect2(m.x + sx * weite * .62 - 10, m.y, 20, g.y), Color(.5, .33, .17), 0)
	draw_colored_polygon(PackedVector2Array([m + Vector2(-weite * 1.25, -weite * .84), m + Vector2(weite * 1.25, -weite * .84), m + Vector2(0, -weite * 1.33)]), Color(.86, .24, .2))
	_male_uhr(m, weite, _klein, _gross, true)
	# Knöpfe: eine Stunde zurück, eine vor, eine halbe vor, Glocke
	if laeuft() or _gong >= 0:
		for e: Array in [["zurueck", "1", true], ["vor", "1", false], ["halb", "½", false]]:
			var k := male_knopf(self, str(e[0]), Mal.CREME, 24)
			if k == Vector2.ZERO: continue
			draw_arc(k + Vector2(0, 8), 26, PI * 1.1, PI * 1.9, 14, Mal.BLAU if not bool(e[2]) else Mal.ROT, 7, true)
			var spitze := k + Vector2(0, 8) + Vector2.from_angle(PI * (1.1 if bool(e[2]) else 1.9)) * 26
			var dreh := -1.0 if bool(e[2]) else 1.0
			draw_colored_polygon(PackedVector2Array([spitze + Vector2(dreh * 4, 14), spitze + Vector2(-dreh * 12, -4), spitze + Vector2(dreh * 12, -8)]), Mal.BLAU if not bool(e[2]) else Mal.ROT)
			Mal.schreib(self, str(e[1]), k + Vector2(0, 16), 34, Mal.TINTE)
		var gl := male_knopf(self, "glocke", Mal.GELB, 24)
		if gl != Vector2.ZERO: Mal.mitte(self, "s_glocke", gl + Vector2(0, sin(_gong * 30) * 4 if _gong >= 0 else 0.0), 84)
	# Tüftel zeigt, was gemeint ist: seine kleine Uhr oder seinen Wecker
	var hilfe := str(a.get("hilfe", ""))
	var fuss := Vector2(r.x + (84.0 if hochkant else 116.0), g.y - r.w - (150.0 if hochkant else 30.0))
	Spielbild.pidi(self, fuss, 1.3, Probe.ton_von(wer if wer != "" else "tueftel"), zeit, "", 1.0 if fertig_seit >= 0 else 0.0, true, 1.0 if fertig_seit >= 0 else 0.0)
	if hilfe != "":
		var o := fuss + Vector2(118, -150)
		Mal.kasten(self, Rect2(o - Vector2(76, 76), Vector2(152, 152)), Mal.CREME, 26, 4, 5)
		var z := int(a.get("wecker", a.ziel))
		if hilfe == "uhr": _male_uhr(o, 56, _winkel_klein(z), _winkel_gross(z), false)
		else:
			Mal.flaeche(self, Rect2(o - Vector2(60, 34), Vector2(120, 68)), Color(.16, .2, .26), 14)
			Mal.schreib(self, "%d:%s" % [Regeln.Uhr.rund(z) / 2 if Regeln.Uhr.rund(z) / 2 > 0 else 12, "30" if z % 2 == 1 else "00"], o + Vector2(0, -2), 38, Color(.5, 1, .6))
	male_fluege()
	if laeuft() and _gong < 0 and still > 12:
		var d := u.tipp()
		male_zeiger(_knopf(3 if u.halb else 2).get_center() + Vector2(0, -54) if d == 0 else (_knopf(2 if absi(d) == 1 else (1 if d > 0 else 0)).get_center() + Vector2(0, -54)))
	male_satz()
	male_ende()
	male_rahmen(false)

func selbst() -> void:
	if _gong >= 0: return
	var d := u.tipp()
	if absi(d) >= 2: _drehe(2 * signi(d))
	elif d != 0: _drehe(d)
	else: _laeute()

## Quer steht unten in der Mitte der Turm: Der Zettel kommt rechts daneben
func zettel_ort() -> Vector2: return super() if hochkant else Vector2(g.x - r.z - 210, g.y - r.w - 120)
