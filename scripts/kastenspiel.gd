class_name Kastenspiel
extends Spielzeug
## Spielzeug 17: das Blumenrätsel. Ein Beet aus drei mal drei oder vier mal vier Feldern: In jeder Reihe und jeder Spalte steht jede Blume
## nur einmal (bei den schwereren auch in jedem Viertel). Unten eine Blume wählen, dann ein leeres Feld antippen.
## Was dort nicht hingehört, hüpft wieder heraus und landet beim Igel. Regeln: Regeln.Kasten
var k: Regeln.Kasten
var z := 120.0
var mitte_ := Vector2.ZERO
var _farbe := 0
var _seit := {}                   # Feld -> Sekunden, seit dort gepflanzt wurde
var _fertig := -1.0

func _ready() -> void:
	super()
	stelle_aufgabe("kasten")
	k = probe.regel("kasten")

func ordne() -> void:
	var hoch := g.y - r.w - oben() - (330.0 if hochkant else 170.0)
	z = minf(minf(150, (g.x - r.x - r.z - 50) / k.n), hoch / k.n)
	mitte_ = Vector2(g.x / 2, oben() + hoch / 2 + 16)

func feld(i: int) -> Vector2: return mitte_ + Vector2((i % k.n - (k.n - 1) / 2.0) * z, (i / k.n - (k.n - 1) / 2.0) * z)
func _knopf(f: int) -> Rect2:
	var breit := minf(150, (g.x - r.x - r.z - (30.0 if hochkant else 300.0)) / k.n)
	return Rect2(g.x / 2 + (f - k.n / 2.0) * breit + 6, g.y - r.w - (300.0 if hochkant else 146.0), breit - 12, 132)

func schritt(dt: float) -> void:
	for i: int in _seit.keys(): _seit[i] += dt
	if _fertig >= 0:
		_fertig += dt
		if _fertig > .6:
			_fertig = -9.0
			melde(k)
		return
	if not laeuft() or _fertig < -1: return
	for f in k.n: knopf("f%d" % f, _knopf(f), _waehle.bind(f))
	for i in k.n * k.n:
		if not k.gelegt.has(i): knopf("z%d" % i, Rect2(feld(i) - Vector2.ONE * z * .48, Vector2.ONE * z * .96), _setze.bind(i))

func _waehle(f: int) -> void:
	_farbe = f
	Klang.spiele("klick", -6, 1.0 + f * .12)

func _setze(i: int) -> void:
	if not laeuft() or _fertig != -1.0: return
	var von := _knopf(_farbe).get_center()
	var ziel := feld(i) - Vector2(0, z * .1)
	match k.setze(i, _farbe):
		"passt":
			_seit[i] = -.26
			flieg("s_blume%d" % _farbe, von, ziel, .26, 70, z * .7, Callable(), 0, z * .86)
			Klang.spiele("plopp", -5, 1.0 + _farbe * .12)
			if k.fertig():
				_fertig = 0.0
				Klang.spiele("stern", -5)
		"doppelt":
			Klang.spiele("boing", -6, 1.3)
			flieg("s_blume%d" % _farbe, von, ziel, .26, 70, z * .7, _raus.bind(_farbe, ziel), 0, z * .86)

func _raus(f: int, von: Vector2) -> void: flieg("s_blume%d" % f, von, igel_ort() + Vector2(-70, -50), .6, 150, z * .86, igel_freut_sich, 0, 54)

func _draw() -> void:
	male_grund(Color(.6, .85, .98), Color(.86, .96, .96), .2, Color(.52, .8, .38))
	var n := k.n
	var gr := Vector2.ONE * n * z
	Mal.flaeche(self, Rect2(mitte_ - gr / 2 - Vector2(18, 18), gr + Vector2(36, 36)), Color(.5, .33, .17), 26)
	Mal.flaeche(self, Rect2(mitte_ - gr / 2 - Vector2(8, 8), gr + Vector2(16, 16)), Color(.38, .25, .14), 18)
	for i in n * n:
		var m := feld(i)
		var hell := (i % n + i / n) % 2 == 0
		if k.viertel: hell = (i % n / 2 + i / n / 2) % 2 == 0
		Mal.flaeche(self, Rect2(m - Vector2.ONE * z * .47, Vector2.ONE * z * .94), Color(.56, .38, .2) if hell else Color(.48, .32, .17), 14)
		Mal.punkt(self, m + Vector2(0, z * .22), z * .2, Color(.3, .19, .1))
	if k.viertel:
		draw_line(mitte_ - Vector2(0, gr.y / 2), mitte_ + Vector2(0, gr.y / 2), Color(.26, .16, .08), 9, true)
		draw_line(mitte_ - Vector2(gr.x / 2, 0), mitte_ + Vector2(gr.x / 2, 0), Color(.26, .16, .08), 9, true)
	for i in n * n:
		if not k.gelegt.has(i) or float(_seit.get(i, 9)) < 0: continue
		var seit := float(_seit.get(i, 9))
		var hupf := absf(sin(seit * 12)) * 10 * maxf(0, 1 - seit * 2.5)
		Mal.mitte(self, "s_blume%d" % k.farbe(i), feld(i) - Vector2(0, z * .1 + hupf), z * .86, Color.WHITE if not k.fest.has(i) else Color(.93, .93, .93))
	# Blumen zur Wahl
	if laeuft() and _fertig == -1.0:
		for f in n:
			var m := male_knopf(self, "f%d" % f, Mal.GELB if f == _farbe else Mal.CREME, 24)
			if m != Vector2.ZERO: Mal.mitte(self, "s_blume%d" % f, m, 104)
	male_wuenscher(1.3)
	male_igel()
	male_fluege()
	if laeuft() and _fertig == -1.0 and still > 12:
		var t := k.tipp()
		if not t.is_empty(): male_zeiger(_knopf(t[1]).get_center() + Vector2(0, -70) if t[1] != _farbe else feld(t[0]) + Vector2(0, -z * .4))
	male_satz()
	male_ende()
	male_rahmen(false)

func selbst() -> void:
	if _fertig != -1.0: return
	var t := k.tipp()
	if t.is_empty(): return
	_farbe = t[1]
	_setze(t[0])
