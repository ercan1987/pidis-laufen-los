class_name Blickspiel
extends Spielzeug
## Spielzeug 8: das Vorratslager. Zwei oder drei Schalen mit Äpfeln: Wo ist mehr drin, wo weniger, welche zwei sind gleich?
## Nach dem Tipp legen sich die Äpfel in Fünferreihen, und das Zeichen dazwischen zeigt, wie es war. Vier Runden. Regeln: Regeln.Blick
var k: Regeln.Blick
var ab := 340.0                   # Abstand der Schalen
var _wahl := -1
var _seit := 0.0                  # Sekunden seit dem Tipp
var _runde := 0.0                 # Sekunden seit die Runde begann
var _ok := false
var _lagen := {}                  # "Runde/Schale" -> Orte der Äpfel

func _ready() -> void:
	super()
	stelle_aufgabe("blick")
	k = probe.regel("blick")

func ordne() -> void: ab = minf(380, (g.x - r.x - r.z - 30) / k.schalen().size())

func _schale(i: int) -> Vector2: return Vector2(g.x / 2 + (i - (k.schalen().size() - 1) / 2.0) * ab, g.y * (.42 if hochkant else .46))
func _rad() -> float: return ab * .36

func schritt(dt: float) -> void:
	_runde += dt
	if _wahl >= 0:
		_seit += dt
		if _seit > 2.6:
			_wahl = -1
			k.weiter()
			_runde = 0.0
			if k.fertig():
				var l: Array = k.runden.back()
				melde(k, {art = "blick", teile = [Regeln.Blick.menge(l[0]), Regeln.Blick.menge(l[1])], summe = 0} if l.size() == 2 else {})
		return
	if not laeuft(): return
	for i in k.schalen().size():
		var m := _schale(i)
		knopf("s%d" % i, Rect2(m - Vector2.ONE * _rad() * 1.15, Vector2.ONE * _rad() * 2.3), _waehle.bind(i))

func _waehle(i: int) -> void:
	if _wahl >= 0 or not laeuft(): return
	_ok = k.waehle(i)
	_wahl = i
	_seit = 0.0
	Klang.spiele("stern" if _ok else "boing", -4)
	if _ok: funke(_schale(i) + Vector2(0, -40), 10)

## Wo die Äpfel in einer Schale liegen: wie auf dem Würfel, im Kreis, oder durcheinander. Zwei Häufchen liegen links und rechts
func _lage(runde: int, i: int, schale: Array) -> Array:
	var schluessel := "%d/%d" % [runde, i]
	if _lagen.has(schluessel): return _lagen[schluessel]
	var l: Array = []
	var zufall := RandomNumberGenerator.new()
	zufall.seed = runde * 31 + i * 7 + 5
	for h in schale.size():
		var n := int(schale[h])
		var versatz := Vector2.ZERO if schale.size() == 1 else Vector2((h - .5) * 1.0, 0)
		var rad := 1.0 if schale.size() == 1 else .5
		if k.wild:
			for q in n:
				var p := Vector2.ZERO
				for versuch in 30:
					p = Vector2.from_angle(zufall.randf() * TAU) * sqrt(zufall.randf()) * rad * .8
					var frei := true
					for o: Vector2 in l:
						if o.distance_to(p + versatz) < .27 * rad + .08: frei = false
					if frei: break
				l.append(p + versatz)
		else:
			for p in Tischspiel.muster(n, rad): l.append(p + versatz)
	_lagen[schluessel] = l
	return l

func _draw() -> void:
	# Lager: Holzwand und Regalbrett
	Mal.verlauf(self, Rect2(Vector2.ZERO, g), Color(.93, .8, .6), Color(.84, .66, .44))
	for i in 12: draw_line(Vector2(i * g.x / 11.0, 0), Vector2(i * g.x / 11.0, g.y), Color(.6, .42, .24, .25), 4)
	var n := k.schalen().size()
	var rad := _rad()
	var by := _schale(0).y + rad * .9
	Mal.flaeche(self, Rect2(r.x + 10, by, g.x - r.x - r.z - 20, 36), Color(.52, .34, .18), 12)
	Mal.flaeche(self, Rect2(r.x + 10, by, g.x - r.x - r.z - 20, 14), Color(.66, .46, .26), 8)
	var zu := k.blitz > 0 and _wahl < 0 and _runde > k.blitz and laeuft()
	var aufloesung := _wahl >= 0 and _seit > .5
	var mengen: Array[int] = []
	for s: Array in k.schalen(): mengen.append(Regeln.Blick.menge(s))
	for i in n:
		var m := _schale(i)
		var richtig := k.passt(i)
		if aufloesung and richtig: Mal.punkt(self, m, rad * 1.22 + sin(zeit * 6) * 4, Color(1, .92, .35, .7))
		Spielbild.teil(self, "s_schale", m, rad * 2 / .6)
		var l := _lage(k.nr, i, k.schalen()[i])
		var gr := rad * clampf(.62 - mengen[i] * .018, .26, .5)
		for p: Vector2 in l: Spielbild.apfel(self, m + p * rad * .74, gr)
		if zu:
			# Deckel drauf
			var auf := ease(minf(1, (_runde - k.blitz) * 5), .4)
			Mal.punkt(self, m - Vector2(0, (1 - auf) * 200), rad * .9, Color(.6, .4, .2, auf))
			Mal.punkt(self, m - Vector2(0, (1 - auf) * 200), rad * .78, Color(.72, .5, .28, auf))
			Mal.punkt(self, m - Vector2(0, (1 - auf) * 200), rad * .16, Color(.5, .32, .16, auf))
		if aufloesung:
			# die Äpfel noch einmal in Fünferreihen, darunter die Zahl
			var z := minf(20, ab * .72 / 10.6)
			var a := minf(1, (_seit - .5) * 4)
			var sg := Mal.stuecke_gr(mengen[i], z)
			var o := Vector2(m.x - sg.x / 2, by + 56)
			Mal.kasten(self, Rect2(o - Vector2(10, 8), sg + Vector2(20, 54)), Color(Mal.CREME, a), 14, 3, 3)
			Mal.stuecke(self, o, "apfel", mengen[i], int(mengen[i] * a), z)
			Mal.schreib(self, str(mengen[i]), Vector2(m.x, o.y + sg.y + 22), 30, Color(Mal.TINTE, a))
			if i < n - 1:
				var zeichen := "=" if mengen[i] == mengen[i + 1] else (">" if mengen[i] > mengen[i + 1] else "<")
				Mal.schreib(self, zeichen, Vector2(m.x + ab / 2, by + 90), 52, Color(1, 1, 1, a), 9)
	# wer fragt, steht daneben und zeigt, ob es das war
	var figur := "naschi" if k.frage == "mehr" else ("neu2" if k.frage == "weniger" else "mimi")
	var froh := 1.0 if (_wahl >= 0 and _ok) or fertig_seit >= 0 else 0.0
	var ort := Vector2(r.x + (80.0 if hochkant else 110.0), g.y - r.w - 30)
	if _wahl >= 0: ort = ort.lerp(Vector2(_schale(_wahl).x + rad * .8, by - 4), ease(minf(1, _seit * 3), .4))
	Spielbild.pidi(self, ort, 1.4, Probe.ton_von(figur), zeit, ("l" if fposmod(_seit, .6) < .3 else "r") if _wahl >= 0 and not _ok else "", froh, true, froh)
	if k.frage == "gleich": Spielbild.pidi(self, ort + Vector2(86, 6), 1.4, Probe.ton_von("momo"), zeit + .5, "", froh, true, froh)
	# vier Runden: Punkte oben
	for i in k.runden.size():
		var m := Vector2(g.x / 2 + (i - (k.runden.size() - 1) / 2.0) * 34, oben() + 30)
		Mal.punkt(self, m, 12, Color(.4, .26, .12, .5))
		Mal.punkt(self, m, 9, Mal.GELB if i < k.nr or (i == k.nr and _wahl >= 0) else Color(1, 1, 1, .7))
	male_fluege()
	if laeuft() and _wahl < 0 and still > 12 and k.tipp() >= 0: male_zeiger(_schale(k.tipp()) + Vector2(0, -rad * 1.1))
	male_satz()
	male_ende()
	male_rahmen(false)

func selbst() -> void:
	if _wahl < 0 and k.tipp() >= 0: _waehle(k.tipp())
