class_name Huepfspiel
extends Spielzeug
## Spielzeug 6: die Hüpfsteine. Pidi steht am Ufer auf Stein 0 und hüpft mit Sprüngen fester Weite über den Teich zu den Äpfeln.
## Wo kein Stein ist, macht es platsch, und Pidi schwimmt zurück. Regeln: Regeln.Huepfen
var h: Regeln.Huepfen
var ab := 50.0                    # Abstand der Steine
var _sprung := {}                 # laufender Sprung: {von, nach, t, dauer, erg}
var _nass := -1.0                 # Sekunden seit dem Platsch (Pidi schwimmt zurück)
var _nass_von := Vector2.ZERO
var _geholt := {}                 # Stein -> Sekunden, seit der Apfel dort geholt wurde

func _ready() -> void:
	super()
	stelle_aufgabe("huepfen")
	h = probe.regel("huepfen")

var _zeilen := false              # am Handy hochkant bei langen Wegen: Reihen zu je fünf Steinen, wie Zeilen (0 bis 4, 5 bis 9, …)

func ordne() -> void:
	_zeilen = hochkant and h.laenge > 10
	ab = minf(104, (g.x - r.x - r.z - 150) / 4.0) if _zeilen else minf(92, (g.x - r.x - r.z - (60 if hochkant else 150)) / h.laenge)

func stein(i: int) -> Vector2:
	if _zeilen:
		var reihen := h.laenge / 5 + 1
		return Vector2(g.x / 2 + 30 + (i % 5 - 2) * ab, g.y * .46 + (i / 5 - (reihen - 1) / 2.0) * 158 + sin(i * 1.3) * 8)
	return Vector2(g.x / 2 + (i - h.laenge / 2.0) * ab, g.y * (.47 if hochkant else .5) + sin(i * 1.3) * 12)

func _knopf(i: int) -> Rect2:
	var n := h.spruenge.size()
	var breit := minf(170, (g.x - r.x - r.z - (110 if hochkant else 300)) / n)
	return Rect2(g.x / 2 + (i - n / 2.0) * breit + 5 + (36 if hochkant else 0), g.y - r.w - 128, breit - 10, 112)

func schritt(dt: float) -> void:
	for k: int in _geholt.keys(): _geholt[k] += dt
	if _nass >= 0:
		_nass += dt
		if _nass > .9: _nass = -1.0
		return
	if not _sprung.is_empty():
		_sprung.t = float(_sprung.t) + dt
		if float(_sprung.t) >= float(_sprung.dauer): _lande()
		return
	if not laeuft(): return
	for i in h.spruenge.size(): knopf("s%d" % i, _knopf(i), _springe.bind(h.spruenge[i]))
	if not h.weg.is_empty(): knopf("weg", Rect2(r.x + 16, g.y - r.w - (250 if not hochkant else 128), 74, 70), _zurueck)

func _zurueck() -> void:
	h.zurueck()
	_geholt.clear()
	Klang.spiele("plopp", -8, .8)

func neuer_versuch() -> void: _zurueck()

func _springe(d: int) -> void:
	if not laeuft() or not _sprung.is_empty() or _nass >= 0: return
	var von := h.pos
	var erg := h.springe(d)
	if erg == "nein":
		Klang.spiele("pfft", -8)
		return
	_sprung = {von = stein(von), nach = stein(von + d), t = 0.0, dauer = .3 + .035 * absi(d), erg = erg, ziel = von + d}
	Klang.spiele("huepf", -6, 1.25 - absi(d) * .03)

func _lande() -> void:
	var erg := str(_sprung.erg)
	var ort: Vector2 = _sprung.nach
	if erg == "platsch":
		Klang.spiele("platsch", -3)
		funke(ort + Vector2(0, -10), 12, Color(.75, .92, 1))
		_nass = 0.0
		_nass_von = ort
	else:
		Klang.spiele("plopp", -8, 1.1)
		if erg == "apfel" or erg == "fertig":
			_geholt[int(_sprung.ziel)] = 0.0
			Klang.spiele("stern", -4)
			funke(ort + Vector2(0, -50), 8)
		if erg == "fertig":
			var l := h.weg.duplicate()
			l.sort()
			l.reverse()
			melde(h, {art = "huepfen", teile = l, summe = h.pos} if h.weg.size() >= 2 and h.weg.size() <= 5 else {})
	_sprung = {}

func _draw() -> void:
	# Teich
	Mal.verlauf(self, Rect2(Vector2.ZERO, g), Color(.42, .76, .95), Color(.22, .56, .88))
	for i in 14:
		var w := Vector2(fposmod(i * 263.0 + zeit * 12, g.x + 120) - 60, fposmod(i * 157.0, g.y))
		draw_line(w, w + Vector2(50, 0), Color(1, 1, 1, .16 + .08 * sin(zeit + i)), 4, true)
	# Ufer links, dort steht Stein 0
	var s0 := stein(0)
	draw_set_transform(Vector2(s0.x - 250, s0.y + 40), 0, Vector2(1, 1.5))
	draw_circle(Vector2.ZERO, 300, Color(.48, .78, .35))
	draw_set_transform(Vector2.ZERO)
	if _zeilen:
		# von einer Zeile zur nächsten führt eine Spur aus kleinen Punkten
		for z in range(1, h.laenge / 5 + 1):
			var a := stein(z * 5 - 1)
			var b := stein(z * 5)
			for q in 9: Mal.punkt(self, a.lerp(b, (q + 1) / 10.0) + Vector2(0, sin((q + 1) / 10.0 * PI) * 26), 4, Color(1, 1, 1, .35))
	var gross := clampf(ab * 1.05, 46, 96)
	for i in range(0, h.laenge + 1):
		var o := stein(i)
		if h.luecken.has(i):
			# kein Stein: nur Ringe im Wasser
			for q in 2: draw_arc(o, gross * (.22 + q * .14) + sin(zeit * 2 + i) * 2, 0, TAU, 20, Color(1, 1, 1, .32 - q * .12), 3, true)
		elif i > 0: Mal.mitte(self, "s_stein", o + Vector2(0, 4), gross * .9)
		# Zahlen: jede fünfte groß, die anderen klein. Der Strich darunter zeigt, wo Pidi steht
		if i % 5 == 0: Mal.schreib(self, str(i), o + Vector2(0, gross * .62), int(clampf(ab * .5, 20, 34)), Color.WHITE, 7)
		elif ab >= 40: Mal.schreib(self, str(i), o + Vector2(0, gross * .56), int(clampf(ab * .3, 13, 20)), Color(1, 1, 1, .8), 4)
	# Äpfel
	for z in h.alle_ziele:
		var o := stein(z) + Vector2(0, -gross * .34)
		if h.ziele.has(z): Spielbild.apfel(self, o + Vector2(0, sin(zeit * 3 + z) * 4), gross * .56)
		elif _geholt.has(z) and float(_geholt[z]) < .6: Spielbild.apfel(self, o + Vector2(0, -float(_geholt[z]) * 160), gross * .56 * (1 - float(_geholt[z]) / .6))
	# Pidi
	var k := clampf(ab / 62, .7, 1.25)
	var ort := stein(h.pos)
	var huepf := 0.0
	var art := ""
	if not _sprung.is_empty():
		var t := clampf(float(_sprung.t) / float(_sprung.dauer), 0, 1)
		ort = (_sprung.von as Vector2).lerp(_sprung.nach, t) - Vector2(0, sin(t * PI) * (60 + (_sprung.von as Vector2).distance_to(_sprung.nach) * .22))
	elif _nass >= 0:
		var t := _nass / .9
		ort = _nass_von.lerp(stein(h.pos), ease(t, -1.8)) + Vector2(0, 16 * sin(t * PI))
		art = "zu1"
	if fertig_seit >= 0: huepf = 1.0
	Spielbild.pidi(self, ort + Vector2(0, 6), k, Probe.ton_von(wer if wer != "" else "naschi"), zeit, art, huepf, _sprung.is_empty() and _nass < 0, 1.0 if fertig_seit >= 0 else 0.0)
	# höchstens so viele Sprünge
	if h.hoechstens > 0:
		for i in maxi(h.hoechstens, h.weg.size()):
			var m := Vector2(g.x / 2 + (i - (h.hoechstens - 1) / 2.0) * 40, oben() + 34)
			Mal.punkt(self, m, 15, Color(.2, .3, .5, .35))
			Mal.punkt(self, m, 12, Mal.GELB if i < h.weg.size() and i < h.hoechstens else (Color(1, .6, .5) if i >= h.hoechstens else Color(1, 1, 1, .7)))
	male_fluege()
	if laeuft() and _sprung.is_empty() and _nass < 0:
		var tipp := 0
		if still > 9:
			var l := h.kuerzester()
			if not l.is_empty(): tipp = l[0]
		for i in h.spruenge.size():
			var d := h.spruenge[i]
			var geht := h.kann(d)
			var m := male_knopf(self, "s%d" % i, Mal.CREME if geht else Color(.9, .88, .82), 24)
			var farbe := Color(Mal.TINTE, 1.0 if geht else .3)
			# Bogen in Sprungrichtung und die Weite als Zahl
			var ri := 1.0 if d > 0 else -1.0
			draw_arc(m + Vector2(0, 4), 30, PI, TAU, 14, Color(Spielbild.GRUPPE[0 if d > 0 else 3], 1.0 if geht else .3), 7, true)
			draw_colored_polygon(PackedVector2Array([m + Vector2(ri * 30, 20), m + Vector2(ri * 18, 0), m + Vector2(ri * 42, 0)]), Color(Spielbild.GRUPPE[0 if d > 0 else 3], 1.0 if geht else .3))
			Mal.schreib(self, str(absi(d)), m + Vector2(0, 6), 34, farbe)
			if d == tipp: male_zeiger(m + Vector2(0, -58))
		if not h.weg.is_empty(): male_rundknopf("weg", "zurueck")
	male_satz()
	male_ende()
	male_rahmen(false)

func selbst() -> void:
	if not _sprung.is_empty() or _nass >= 0: return
	var l := h.kuerzester()
	if not l.is_empty(): _springe(l[0])
