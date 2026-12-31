class_name Paarespiel
extends Spielzeug
## Spielzeug 12: das Beerenversteck. Unter Blättern liegen Beeren (oder Zahlen). Zwei antippen: Gehören sie zusammen, bleiben sie offen.
## Zusammen gehört, was gleich viel ist, was zusammen eine Zahl ergibt, oder wo eines das Doppelte ist. Regeln: Regeln.Paare
const BEERE := Color(.36, .22, .74)
var q: Regeln.Paare
var _auf: Array[float] = []       # je Karte: 0 zugedeckt bis 1 offen
var _zu := -1.0                   # Sekunden, bis zwei falsche wieder zugehen
var _froh := {}                   # Karte -> Sekunden, seit sie ihr Paar gefunden hat
var _wackel := {}
var spalten := 4
var kb := 150.0                   # Breite einer Karte

func _ready() -> void:
	super()
	stelle_aufgabe("paare")
	q = probe.regel("paare")
	for i in q.karten.size(): _auf.append(0.0 if q.verdeckt else 1.0)

func ordne() -> void:
	var n := q.karten.size()
	spalten = (3 if n <= 6 else 4) if hochkant else ceili(n / 2.0)
	var zeilen := ceili(n / float(spalten))
	var hoch := g.y - r.w - oben() - (200.0 if hochkant else 184.0)
	kb = minf(minf(176, (g.x - r.x - r.z - 30) / spalten), hoch / zeilen / 1.22)

func _ort(i: int) -> Vector2:
	var n := q.karten.size()
	var zeilen := ceili(n / float(spalten))
	var in_zeile := mini(spalten, n - (i / spalten) * spalten)
	var mitte_y := oben() + (g.y - r.w - oben() - (200.0 if hochkant else 184.0)) / 2 + 20
	return Vector2(g.x / 2 + (i % spalten - (in_zeile - 1) / 2.0) * kb, mitte_y + (i / spalten - (zeilen - 1) / 2.0) * kb * 1.22)

func sprech_art() -> String: return "verdeckt" if q.verdeckt else ""

func schritt(dt: float) -> void:
	for i in _auf.size():
		var offen := not q.verdeckt or q.gefunden[i] or q.auf.has(i)
		_auf[i] = move_toward(_auf[i], 1.0 if offen else 0.0, dt * 6)
	for i: int in _froh.keys(): _froh[i] += dt
	for i: int in _wackel.keys(): _wackel[i] += dt
	if _zu >= 0:
		_zu -= dt
		if _zu < 0:
			q.zu()
			_zu = -1.0
		return
	if not laeuft(): return
	for i in q.karten.size():
		if not q.gefunden[i]: knopf("k%d" % i, Rect2(_ort(i) - Vector2(kb, kb * 1.2) * .47, Vector2(kb, kb * 1.2) * .94), _tippe.bind(i))

func _tippe(i: int) -> void:
	if _zu >= 0 or not laeuft(): return
	var erste := q.auf[0] if q.auf.size() == 1 else -1
	match q.decke_auf(i):
		"eins": Klang.spiele("klick", -5, 1.2)
		"paar":
			_froh[i] = 0.0
			_froh[erste] = 0.0
			Klang.spiele("stern", -5)
			funke(_ort(i), 6)
			funke(_ort(erste), 6)
			if q.fertig():
				var seite := {}
				if q.art == "summe": seite = {art = "paare", teile = q.paare[0], summe = q.ziel}
				elif q.art == "doppelt": seite = {art = "paare", teile = [int(q.paare[0][0]), int(q.paare[0][0])], summe = int(q.paare[0][1])}
				melde(q, seite)
		"kein":
			_wackel[i] = 0.0
			_wackel[erste] = 0.0
			_zu = 1.15
			Klang.spiele("boing", -8, 1.2)

## Beeren auf einer Karte: wie auf dem Würfel, in Fünferreihen, oder als Zahl
func _male_inhalt(m: Vector2, karte: Array, b: float) -> void:
	var n := int(karte[0])
	if str(karte[1]) == "zahl":
		Mal.schreib(self, str(n), m, int(b * .46), Mal.TINTE)
		return
	if str(karte[1]) == "reihe":
		var z := minf(b * .16, b * .9 / 5.6)
		var zeilen := ceili(n / 5.0)
		for i in n:
			var o := m + Vector2((i % 5 - 2) * z + (z * .25 if i % 5 >= 5 else 0.0), (i / 5 - (zeilen - 1) / 2.0) * z * 1.12)
			_beere(o, z * .43)
		return
	var rad := b * .36
	var gr := rad * clampf(.3 - n * .012, .16, .26)
	for p in Tischspiel.muster(n, 1.0): _beere(m + p * rad * .8, gr)

func _beere(o: Vector2, r_: float) -> void:
	Mal.punkt(self, o, r_ * 1.16, Color(.16, .1, .36))
	Mal.punkt(self, o, r_, BEERE)
	Mal.punkt(self, o + Vector2(-r_ * .3, -r_ * .32), r_ * .28, Color(.75, .68, 1, .9))

func _draw() -> void:
	male_grund(Color(.58, .84, .96), Color(.84, .95, .92), .12, Color(.44, .72, .34))
	for i in q.karten.size():
		var m := _ort(i)
		var a := _auf[i]
		var vorn := a > .5
		var sx := absf(a * 2 - 1)
		var froh := float(_froh.get(i, 9))
		var wackel := float(_wackel.get(i, 9))
		m += Vector2(sin(wackel * 34) * 6 * maxf(0, 1 - wackel * 2.4), -absf(sin(froh * 9)) * 14 * maxf(0, 1 - froh * 1.6))
		var gr := Vector2(kb * .88 * maxf(sx, .04), kb * 1.08)
		var f := Rect2(m - gr / 2, gr)
		Mal.flaeche(self, Rect2(f.position + Vector2(3, 6), f.size), Color(.1, .2, .08, .25), 20)
		if vorn:
			Mal.flaeche(self, f, Color(.5, .34, .16), 20)
			Mal.flaeche(self, f.grow(-5), Color(1, .97, .88) if not q.gefunden[i] else Color(.9, 1, .86), 16)
			if sx > .5: _male_inhalt(m, q.karten[i], kb * .88)
		else:
			Mal.flaeche(self, f, Color(.2, .46, .16), 20)
			Mal.flaeche(self, f.grow(-5), Color(.34, .66, .26), 16)
			if sx > .5: Mal.mitte(self, "s_laub", m, kb * .5)
	male_wuenscher(1.3)
	male_fluege()
	if laeuft() and _zu < 0 and still > 12 and (not q.verdeckt or q.auf.is_empty()) and q.tipp() >= 0: male_zeiger(_ort(q.tipp()) + Vector2(0, -kb * .5))
	male_satz()
	male_ende()
	male_rahmen(false)

func selbst() -> void:
	if _zu >= 0: return
	var t := q.tipp()
	if t >= 0: _tippe(t)
