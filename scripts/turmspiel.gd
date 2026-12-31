class_name Turmspiel
extends Spielzeug
## Spielzeug 13: Bauklötze. Über einen Turm tippen: Ein loser Klotz kommt obendrauf. Einen Klotz antippen: Der oberste kommt wieder herunter.
## Der rote Turm bleibt, wie er ist. Aufgaben: genauso hoch, gleich hoch, Treppe, doppelt, halb, zusammen so hoch. Regeln: Regeln.Tuerme
const FARBEN: Array[Color] = [Color(.3, .6, 1), Color(1, .8, .2), Color(.4, .8, .36), Color(.75, .5, .95), Color(1, .6, .3)]
const ROT := Color(.95, .3, .26)
var t: Regeln.Tuerme
var a := {}
var s := 60.0                     # Höhe eines Klotzes im Stapel
var ab := 130.0
var boden := 600.0
var _fertig := -1.0
var _neu := {}                    # Turm -> Sekunden, seit oben ein Klotz landete

func _ready() -> void:
	super()
	stelle_aufgabe("tuerme")
	a = probe.aufgabe("tuerme")
	t = probe.regel("tuerme")

func ordne() -> void:
	boden = g.y - r.w - (300.0 if hochkant else 150.0)
	# so hoch, wie die Aufgabe braucht (und etwas Luft), damit die Klötze nicht winzig sind
	var hoechst := 5
	for h in t.hoehen: hoechst = maxi(hoechst, h)
	for h in t.soll: hoechst = maxi(hoechst, h)
	hoechst = mini(Regeln.Tuerme.HOCH, maxi(hoechst, t.summe) + 1)
	s = minf(62, (boden - oben() - 30) / (hoechst + 1.0))
	ab = minf(s * 2.5, (g.x - r.x - r.z - (40.0 if hochkant else 470.0)) / t.hoehen.size())

func _fuss(i: int) -> Vector2: return Vector2(g.x / 2 + (i - (t.hoehen.size() - 1) / 2.0) * ab, boden)
func _klotz(i: int, k: int) -> Vector2: return _fuss(i) + Vector2(0, -s * .86 - k * s)
func _farbe(i: int) -> Color: return ROT if t.fest.has(i) else FARBEN[i % FARBEN.size()]
## Der Haufen loser Klötze
func _haufen(k: int) -> Vector2:
	var kl := minf(s, 46)
	var o := Vector2(g.x / 2, g.y - r.w - 150) if hochkant else Vector2(g.x - r.z - 190, boden - 10)
	return o + Vector2((k % 5 - 2) * kl * 1.25, -(k / 5) * kl * 1.1 + (0.0 if hochkant else -kl * .5))

func schritt(dt: float) -> void:
	for i: int in _neu.keys(): _neu[i] += dt
	if _fertig >= 0:
		_fertig += dt
		if _fertig > .7:
			_fertig = -9.0
			var seite := {}
			if t.alles or t.summe > 0:
				var teile: Array = []
				var n := 0
				for i in t.freie():
					teile.append(t.hoehen[i])
					n += t.hoehen[i]
				seite = {art = "tuerme", teile = teile, summe = n}
			elif a.has("folge"): seite = {art = "folge", teile = t.hoehen, summe = 0}
			elif a.has("rechnung"): seite = {art = "rechnung", teile = [int(a.rechnung[0]), int(a.rechnung[1])], summe = int(a.rechnung[2])}
			melde(t, seite)
		return
	if not laeuft() or _fertig < -1: return
	for i in t.freie():
		var f := _fuss(i)
		var spitze := f.y - t.hoehen[i] * s
		if t.hoehen[i] > 0: knopf("n%d" % i, Rect2(f.x - ab * .48, spitze, ab * .96, t.hoehen[i] * s + 24), _nimm.bind(i))
		knopf("s%d" % i, Rect2(f.x - ab * .48, oben(), ab * .96, maxf(40, spitze - oben())), _setze.bind(i))

func _setze(i: int) -> void:
	if not laeuft() or _fertig != -1.0: return
	var von := _haufen(maxi(0, t.vorrat - 1))
	if not t.setze(i):
		Klang.spiele("pfft", -8)
		return
	_neu[i] = -.22
	flieg("s_klotz", von, _klotz(i, t.hoehen[i] - 1), .22, 60, s * 2.2, Callable(), 0, s * 2.2, _farbe(i))
	Klang.spiele("setzen", -4, .9 + t.hoehen[i] * .06)
	_pruefe()

func _nimm(i: int) -> void:
	if not laeuft() or _fertig != -1.0: return
	var von := _klotz(i, t.hoehen[i] - 1)
	if not t.nimm(i): return
	flieg("s_klotz", von, _haufen(t.vorrat - 1), .22, 60, s * 2.2, Callable(), 0, minf(s, 46) * 2.0, _farbe(i))
	Klang.spiele("plopp", -7, .8)
	_pruefe()

func _pruefe() -> void:
	if t.fertig():
		_fertig = 0.0
		Klang.spiele("stern", -5)

func _draw() -> void:
	male_grund(Color(.62, .86, .98), Color(.88, .96, .95), .26 if hochkant else .2, Color(.52, .8, .38))
	# Brett, auf dem gebaut wird
	var links := _fuss(0).x - ab * .6
	var rechts := _fuss(t.hoehen.size() - 1).x + ab * .6
	Mal.flaeche(self, Rect2(links, boden - 6, rechts - links, 30), Color(.5, .33, .17), 12)
	Mal.flaeche(self, Rect2(links, boden - 6, rechts - links, 12), Color(.7, .5, .28), 8)
	for i in t.hoehen.size():
		var landet := float(_neu.get(i, 9))
		for k in t.hoehen[i]:
			if k == t.hoehen[i] - 1 and landet < 0: continue        # der fliegt noch
			var o := _klotz(i, k)
			if k == t.hoehen[i] - 1 and landet < .25: o.y += sin(landet * 25) * 4 * (1 - landet * 4)
			Mal.mitte(self, "s_klotz", o, s * 2.2, _farbe(i))
		if t.fest.has(i): Mal.punkt(self, _fuss(i) + Vector2(0, 34), 9, ROT)
	# lose Klötze
	for k in t.vorrat: Mal.mitte(self, "s_klotz", _haufen(k), minf(s, 46) * 2.0, Color(.93, .9, .84))
	male_wuenscher(1.3)
	male_fluege()
	if laeuft() and _fertig == -1.0 and still > 10:
		var z := t.tipp()
		if not z.is_empty(): male_zeiger(_klotz(z[0], t.hoehen[z[0]] - (1 if z[1] < 0 else 0)) + Vector2(0, -s * .5))
	male_satz()
	male_ende()
	male_rahmen(false)

func selbst() -> void:
	if _fertig != -1.0: return
	var z := t.tipp()
	if z.is_empty(): return
	if z[1] > 0: _setze(z[0])
	else: _nimm(z[0])

## Unten stehen die Türme und der Haufen: Der Zettel kommt nach oben in den Himmel
func zettel_ort() -> Vector2: return Vector2(g.x / 2, oben() + 230) if hochkant else Vector2(r.x + 300, oben() + 170)
