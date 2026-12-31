class_name Sortierspiel
extends Spielzeug
## Spielzeug 14: Kekse sortieren. Der große Keks oben wartet: das Fach antippen, in das er gehört (nach Farbe, Form, Größe oder Ecken,
## oder in ein Gitter aus Form und Farbe). Oder: Ein Keks passt nicht zu den anderen, den antippen. Regeln: Regeln.Sortieren
const FARBEN: Array[Color] = [Color(.98, .36, .32), Color(1, .82, .25), Color(.42, .8, .4), Color(.36, .66, 1)]
var s: Regeln.Sortieren
var _nein := -9.0                 # wann zuletzt ein Fach nicht gepasst hat
var _weiter := -1.0               # fremd: Sekunden, bis die nächste Runde kommt
var _wackel := {}
var _liegen: Array = []           # je Fach die Kekse, die schon drin sind
var fb := 200.0                   # Breite eines Fachs
var fh := 170.0

func _ready() -> void:
	super()
	stelle_aufgabe("sortieren")
	s = probe.regel("sortieren")
	for f in s.faecher.size(): _liegen.append([])

func _spalten() -> int:
	if s.nach == "beides": return s.spalten.size()
	return s.faecher.size() if not hochkant or s.faecher.size() <= 3 else ceili(s.faecher.size() / 2.0)
func _zeilen() -> int: return ceili(s.faecher.size() / float(_spalten())) if s.nach != "fremd" else 1

func ordne() -> void:
	if s.nach == "fremd": return
	var platz := g.x - r.x - r.z - (40.0 if hochkant else 360.0) - (90.0 if s.nach == "beides" else 0.0)
	fb = minf(230, platz / _spalten())
	var hoch := g.y - r.w - oben() - (430.0 if hochkant else 250.0)
	fh = minf(190 if s.nach != "beides" else 150, hoch / _zeilen())

func _fach(i: int) -> Rect2:
	var sp := _spalten()
	var links := g.x / 2 - sp * fb / 2 + (45.0 if s.nach == "beides" else 0.0)
	var oben_ := g.y - r.w - (200.0 if hochkant else 40.0) - _zeilen() * fh
	return Rect2(links + (i % sp) * fb + 6, oben_ + (i / sp) * fh + 6, fb - 12, fh - 12)
func _wartet() -> Vector2: return Vector2(g.x / 2, oben() + (120.0 if hochkant else 84.0))
func _fremd_ort(i: int) -> Vector2:
	var n := s.runde().size()
	var sp := n if not hochkant else ceili(n / 2.0)
	var ab := minf(190, (g.x - r.x - r.z - 40) / sp)
	var zeilen := ceili(n / float(sp))
	return Vector2(g.x / 2 + (i % sp - (mini(sp, n - (i / sp) * sp) - 1) / 2.0) * ab, g.y * .47 + (i / sp - (zeilen - 1) / 2.0) * ab * 1.05)

func sprech_art() -> String: return s.nach if s.nach in ["beides", "fremd"] else ""

func schritt(dt: float) -> void:
	for i: int in _wackel.keys(): _wackel[i] += dt
	if _weiter >= 0:
		_weiter -= dt
		if _weiter < 0:
			_weiter = -1.0
			s.weiter()
			if s.fertig(): melde(s)
		return
	if not laeuft(): return
	if s.nach == "fremd":
		for i in s.runde().size(): knopf("k%d" % i, Rect2(_fremd_ort(i) - Vector2(80, 80), Vector2(160, 160)), _waehle.bind(i))
	else:
		for i in s.faecher.size(): knopf("f%d" % i, _fach(i), _lege.bind(i))

func _lege(i: int) -> void:
	if not laeuft() or s.kekse.is_empty(): return
	var k: Array = s.naechster()
	if not s.lege(i):
		_nein = zeit
		_wackel[i] = 0.0
		Klang.spiele("boing", -6, 1.2)
		return
	var n: int = (_liegen[i] as Array).size()
	_liegen[i].append(k)
	flieg("s_keks%d" % int(k[0]), _wartet(), _im_fach(i, n), .3, 90, _gr(k, 200), Callable(), 0, _gr(k, _klein()), FARBEN[int(k[1])])
	Klang.spiele("plopp", -5, 1.0 + i * .1)
	if s.fertig():
		var seite := {}
		if s.nach != "beides" and s.drin.size() <= 4:
			var summe := 0
			for d in s.drin: summe += d
			seite = {art = "kekse", teile = s.drin, summe = summe}
		melde(s, seite)

func _waehle(i: int) -> void:
	if not laeuft() or _weiter >= 0: return
	if s.waehle(i):
		_weiter = .9
		var k: Array = s.runde()[i]
		flieg("s_keks%d" % int(k[0]), _fremd_ort(i), igel_ort() + Vector2(-70, -50), .6, 160, _gr(k, 200), igel_freut_sich, 0, 50, FARBEN[int(k[1])])
		Klang.spiele("stern", -5)
	else:
		_wackel[i] = 0.0
		Klang.spiele("boing", -6, 1.2)

func _gr(k: Array, gross: float) -> float: return gross * (1.0 if int(k[2]) == 1 else .6)
func _klein() -> float: return minf(74, fb * .34)
func _im_fach(i: int, n: int) -> Vector2:
	var f := _fach(i)
	var je := maxi(1, int((f.size.x - _klein() * .3) / (_klein() * .66)))
	return f.position + Vector2(_klein() * .5 + (n % je) * _klein() * .66, f.size.y - _klein() * .42 - (n / je) * _klein() * .6)

func _keks(m: Vector2, k: Array, gross: float, alpha := 1.0) -> void:
	Mal.mitte(self, "s_keks%d" % int(k[0]), m + Vector2(3, 5), _gr(k, gross), Color(0, 0, 0, .16 * alpha))
	Mal.mitte(self, "s_keks%d" % int(k[0]), m, _gr(k, gross), Color(FARBEN[int(k[1])], alpha))

## Was über einem Fach steht: die Farbe, die Form, groß oder klein, oder die Zahl der Ecken
func _schild(m: Vector2, wert: Variant, wonach: String) -> void:
	match wonach:
		"farbe":
			Mal.punkt(self, m, 21, Color(.3, .2, .1))
			Mal.punkt(self, m, 17, FARBEN[int(wert)])
		"form": Mal.mitte(self, "s_keks%d" % int(wert), m, 64, Color(.62, .56, .5))
		"groesse": Mal.mitte(self, "s_keks0", m, 66 if int(wert) == 1 else 38, Color(.62, .56, .5))
		"ecken": Mal.schreib(self, str(wert), m, 34, Mal.TINTE)

func _draw() -> void:
	# Backstube: warme Wand, Arbeitsplatte
	Mal.verlauf(self, Rect2(Vector2.ZERO, g), Color(1, .9, .74), Color(.96, .8, .6))
	Mal.flaeche(self, Rect2(0, g.y * .62, g.x, g.y * .38), Color(.78, .56, .34), 0)
	Mal.flaeche(self, Rect2(0, g.y * .62, g.x, 16), Color(.9, .7, .46), 0)
	if s.nach == "fremd":
		var runde := s.runde()
		for i in runde.size():
			if _weiter >= 0 and i == s.tipp(): continue          # der ist schon unterwegs zum Igel
			var w := float(_wackel.get(i, 9))
			_keks(_fremd_ort(i) + Vector2(sin(w * 34) * 7 * maxf(0, 1 - w * 2.4), 0), runde[i], 200)
		for i in s.runden.size():
			var m := Vector2(g.x / 2 + (i - (s.runden.size() - 1) / 2.0) * 34, oben() + 30)
			Mal.punkt(self, m, 12, Color(.4, .26, .12, .5))
			Mal.punkt(self, m, 9, Mal.GELB if i < s.nr or (i == s.nr and _weiter >= 0) else Color(1, 1, 1, .7))
		male_igel()
	else:
		for i in s.faecher.size():
			var f := _fach(i)
			var w := float(_wackel.get(i, 9))
			f.position.x += sin(w * 34) * 6 * maxf(0, 1 - w * 2.4)
			Mal.kasten(self, f, Mal.CREME, 22, 4, 5)
			Mal.flaeche(self, f.grow(-10), Color(.86, .86, .9), 14)
			if s.nach != "beides": _schild(Vector2(f.get_center().x, f.position.y + 30), s.faecher[i], s.nach)
			var l: Array = _liegen[i]
			# der letzte fliegt vielleicht noch
			var fliegt := 0
			for fl in fluege:
				if (fl.nach as Vector2).distance_to(_im_fach(i, l.size() - 1)) < 2: fliegt = 1
			for n in l.size() - fliegt: _keks(_im_fach(i, n), l[n], _klein())
		if s.nach == "beides":
			# Gitter: oben die Farben, links die Formen
			for x in s.spalten.size(): _schild(Vector2(_fach(x).get_center().x, _fach(0).position.y - 30), s.spalten[x], "farbe")
			for y in s.zeilen.size(): _schild(Vector2(_fach(0).position.x - 46, _fach(y * s.spalten.size()).get_center().y), s.zeilen[y], "form")
		# der Keks, der dran ist, und dahinter die Wartenden
		var wartend := s.kekse.size()
		for i in range(mini(wartend, 7) - 1, 0, -1): _keks(_wartet() + Vector2(120 + i * 66, 16), s.kekse[i], 84, .9)
		if wartend > 0:
			var ruck := sin((zeit - _nein) * 34) * 8 * maxf(0, 1 - (zeit - _nein) * 2.4)
			_keks(_wartet() + Vector2(ruck, sin(zeit * 2.2) * 5), s.kekse[0], 200)
	male_wuenscher(1.3)
	male_fluege()
	if laeuft() and _weiter < 0 and still > 10 and s.tipp() >= 0:
		male_zeiger((_fremd_ort(s.tipp()) + Vector2(0, -80)) if s.nach == "fremd" else Vector2(_fach(s.tipp()).get_center().x, _fach(s.tipp()).position.y - 4))
	male_satz()
	male_ende()
	male_rahmen(false)

func selbst() -> void:
	if _weiter >= 0 or s.tipp() < 0: return
	if s.nach == "fremd": _waehle(s.tipp())
	else: _lege(s.tipp())
