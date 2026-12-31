class_name Musterspiel
extends Spielzeug
## Spielzeug 4: das Blumenbeet. Eine Reihe Blumen folgt einem Muster, das Kind pflanzt weiter oder füllt Lücken.
## Was nicht ins Muster passt, hüpft wieder heraus und landet beim Igel. Regeln: Regeln.Muster
var m: Regeln.Muster
var _orte: Array[Vector2] = []
var _da: Array[float] = []        # je Platz: Sekunden, seit die Blume steht (unter 0: sie fliegt noch)
var gr := 96.0
var _reihen := 1

func _ready() -> void:
	super()
	stelle_aufgabe("muster")
	m = probe.regel("muster")
	for i in m.folge.size(): _da.append(9.0)

func ordne() -> void:
	_orte.clear()
	var n := m.folge.size()
	_reihen = 2 if n > (8 if hochkant else 16) else 1
	var je := ceili(n / float(_reihen))
	gr = minf(108, (g.x - r.x - r.z - 50) / je)
	var y0 := g.y * (.47 if hochkant else .52) - (_reihen - 1) * gr * .9
	for i in n: _orte.append(Vector2(g.x / 2 + (i % je - (je - 1) / 2.0) * gr, y0 + (i / je) * gr * 1.9))

func _knopf(f: int) -> Rect2:
	var breit := minf(150, (g.x - r.x - r.z - (30 if hochkant else 220)) / m.farben)
	# am Handy hochkant stehen die Knöpfe über Pidi und Igel, sonst zwischen ihnen
	return Rect2(g.x / 2 + (f - m.farben / 2.0) * breit + 6, g.y - r.w - (300 if hochkant else 150), breit - 12, 132)

func schritt(dt: float) -> void:
	for i in _da.size(): _da[i] += dt
	if not laeuft(): return
	for f in m.farben: knopf("f%d" % f, _knopf(f), _pflanze.bind(f))

func _pflanze(f: int) -> void:
	var i := m.luecke()
	if i < 0 or not laeuft(): return
	var von := _knopf(f).get_center()
	if m.setze(f):
		_da[i] = -.26
		flieg("s_blume%d" % f, von, _orte[i] - Vector2(0, gr * .45), .26, 70, gr * .8, Callable(), 0, gr * 1.1)
		Klang.spiele("plopp", -5, 1.0 + f * .12)
		if m.fertig(): melde(m, {art = "muster", teile = m.folge.slice(0, mini(m.folge.size(), maxi(6, m.einheit.size() * 2))), summe = 0} if m.pannen == 0 else {})
	else:
		# passt nicht ins Muster: hüpft wieder heraus, zum Igel
		Klang.spiele("boing", -6, 1.3)
		flieg("s_blume%d" % f, von, _orte[i] - Vector2(0, gr * .45), .26, 70, gr * .8, _raus.bind(f, _orte[i] - Vector2(0, gr * .45)), 0, gr * 1.1)

func _raus(f: int, von: Vector2) -> void: flieg("s_blume%d" % f, von, igel_ort() + Vector2(-70, -50), .6, 150, gr * 1.1, igel_freut_sich, 0, 54)

func _draw() -> void:
	male_grund(Color(.6, .85, .98), Color(.86, .96, .96), .34 if hochkant else .3, Color(.52, .8, .38))
	var n := m.folge.size()
	var je := ceili(n / float(_reihen))
	# Beet: ein Streifen Erde je Reihe, darauf ein Hügel je Blume
	for z in _reihen:
		var a := _orte[z * je]
		var b := _orte[mini(n, (z + 1) * je) - 1]
		Mal.flaeche(self, Rect2(a.x - gr * .62, a.y - 8, b.x - a.x + gr * 1.24, 58), Color(.46, .3, .17), 28)
		Mal.flaeche(self, Rect2(a.x - gr * .56, a.y - 4, b.x - a.x + gr * 1.12, 40), Color(.58, .39, .22), 22)
	var offen := m.luecke()
	for i in n:
		var o := _orte[i]
		Mal.punkt(self, o + Vector2(0, 12), gr * .3, Color(.4, .26, .14))
		if m.steht[i] >= 0 and _da[i] >= 0:
			var auf := 1.0 + .25 * sin(minf(_da[i], .5) / .5 * PI) * (1 - minf(_da[i], .5) / .5)
			Mal.stell(self, "s_blume%d" % m.steht[i], o + Vector2(sin(zeit * 1.6 + i) * 2, 20), gr * 1.2 * auf, Color.WHITE, Vector2.ONE, sin(zeit * 1.6 + i) * .03)
		elif m.steht[i] < 0:
			# hier fehlt eine: Loch in der Erde, die nächste Lücke leuchtet
			Mal.punkt(self, o + Vector2(0, 10), gr * .2, Color(.27, .17, .09))
			if i == offen and laeuft():
				draw_arc(o + Vector2(0, -gr * .32), gr * .34 + sin(zeit * 5) * 3, 0, TAU, 28, Color(1, .92, .3, .9), 6, true)
				Mal.schreib(self, "?", o + Vector2(0, -gr * .32), int(gr * .38), Color(1, 1, 1, .9), 6)
	male_igel()
	male_wuenscher()
	male_fluege()
	if laeuft():
		for f in m.farben:
			var mitte := male_knopf(self, "f%d" % f, Mal.CREME, 28)
			Mal.mitte(self, "s_blume%d" % f, mitte + Vector2(0, -2), 108)
		if still > 9 and m.tipp() >= 0: male_zeiger(_knopf(m.tipp()).get_center() + Vector2(0, -70))
	male_satz()
	male_ende()
	male_rahmen(false)

func selbst() -> void:
	if m.tipp() >= 0: _pflanze(m.tipp())
