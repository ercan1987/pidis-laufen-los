class_name Spiegelspiel
extends Spielzeug
## Spielzeug 10: der Spiegelbrunnen. Auf der einen Seite des Spiegels liegen Seerosen, das Kind legt sie auf der anderen genauso.
## Antippen legt eine Seerose, noch einmal antippen nimmt sie weg. Was nicht stimmt, wackelt. Regeln: Regeln.Spiegel
var s: Regeln.Spiegel
var z := 96.0
var mitte_ := Vector2.ZERO
var _farbe := 1
var _seit := {}                   # Feld -> Sekunden, seit dort gelegt wurde
var _fertig_warten := -1.0

func _ready() -> void:
	super()
	stelle_aufgabe("spiegel")
	s = probe.regel("spiegel")

func ordne() -> void:
	var hoch := g.y - r.w - oben() - (150.0 if s.farben > 1 else 40.0)
	var breit := g.x - r.x - r.z - 60
	z = minf(130.0 if hochkant else 112.0, minf(breit / (s.b if s.quer else s.b * 2 + .3), hoch / (s.h * 2 + .3 if s.quer else s.h)))
	mitte_ = Vector2(g.x / 2, oben() + hoch / 2 + 10)

## Mitte eines Felds. eigen: die Seite des Kindes (rechts oder unten), sonst die Vorlage. Die erste Zahl (oder Zeile) liegt am Spiegel
func feld(f: Vector2i, eigen: bool) -> Vector2:
	var ri := 1.0 if eigen else -1.0
	if s.quer: return mitte_ + Vector2((f.x - s.b / 2.0 + .5) * z, ri * ((f.y + .5) * z + z * .15))
	return mitte_ + Vector2(ri * ((f.x + .5) * z + z * .15), (f.y - s.h / 2.0 + .5) * z)

func _knopf(i: int) -> Rect2: return Rect2(g.x / 2 + (i - 1) * 150 + 10, g.y - r.w - 128, 130, 112)

func sprech_art() -> String: return "bunt" if s.farben > 1 else ""

func schritt(dt: float) -> void:
	for k: Vector2i in _seit.keys(): _seit[k] += dt
	if _fertig_warten >= 0:
		_fertig_warten += dt
		if _fertig_warten > .6:
			_fertig_warten = -1.0
			melde(s)
		return
	if not laeuft(): return
	if s.farben > 1:
		for i in 2: knopf("f%d" % (i + 1), _knopf(i), _waehle.bind(i + 1))

func _waehle(f: int) -> void: _farbe = f

func beginn(p: Vector2) -> void:
	if not laeuft() or _fertig_warten >= 0: return
	for y in s.h:
		for x in s.b:
			var f := Vector2i(x, y)
			if feld(f, true).distance_to(p) > z * .5: continue
			match s.tippe(f, _farbe):
				"passt":
					_seit[f] = 0.0
					Klang.spiele("plopp", -5, 1.2)
					funke(feld(f, true), 4, Color(.8, 1, .9))
				"daneben":
					_seit[f] = 0.0
					Klang.spiele("plopp", -9, .7)
				"weg": Klang.spiele("klick", -8)
			if s.fertig():
				_fertig_warten = 0.0
				Klang.spiele("stern", -4)
			return

func _male_rose(m: Vector2, farbe: int, gr: float, alpha := 1.0, dreh := 0.0) -> void:
	Mal.mitte(self, "s_seerose" if farbe == 1 else "s_seerose2", m, gr, Color(1, 1, 1, alpha), Vector2.ONE, dreh)

func _draw() -> void:
	male_grund(Color(.62, .86, .98), Color(.88, .96, .95), .18, Color(.5, .78, .36))
	# Teich: zwei Hälften, dazwischen der Spiegel
	var gr := Vector2(s.b * 2 + .3, s.h) * z if not s.quer else Vector2(s.b, s.h * 2 + .3) * z
	Mal.flaeche(self, Rect2(mitte_ - gr / 2 - Vector2(26, 26), gr + Vector2(52, 52)), Color(.5, .52, .56), 40)
	Mal.flaeche(self, Rect2(mitte_ - gr / 2 - Vector2(14, 14), gr + Vector2(28, 28)), Color(.3, .62, .9), 30)
	for i in 7:
		var w := mitte_ + Vector2(fposmod(i * 131.0 + zeit * 9, gr.x - 60) - gr.x / 2 + 10, fposmod(i * 67.0, gr.y - 20) - gr.y / 2 + 10)
		draw_line(w, w + Vector2(36, 0), Color(1, 1, 1, .2), 3, true)
	for eigen: bool in [false, true]:
		for y in s.h:
			for x in s.b:
				var f := Vector2i(x, y)
				var m := feld(f, eigen)
				Mal.punkt(self, m, z * .44, Color(1, 1, 1, .2 if eigen else .1))
				if not eigen:
					if s.vorlage.has(f): _male_rose(m + Vector2(0, sin(zeit * 1.5 + x + y) * 2), int(s.vorlage[f]), z * .92)
				elif s.gelegt.has(f):
					var seit := float(_seit.get(f, 9.0))
					var auf := .7 + .3 * ease(minf(1, seit * 6), .4)
					if s.stimmt(f): _male_rose(m + Vector2(0, sin(zeit * 1.5 + x + y) * 2), int(s.gelegt[f]), z * .92 * auf)
					else: _male_rose(m, int(s.gelegt[f]), z * .8 * auf, .6, sin(zeit * 9) * .12)      # stimmt nicht: wackelt und ist blasser
	# der Spiegel: ein heller Streifen mit Glanz
	var a := mitte_ + (Vector2(-gr.x / 2 - 8, 0) if s.quer else Vector2(0, -gr.y / 2 - 8))
	var e := mitte_ + (Vector2(gr.x / 2 + 8, 0) if s.quer else Vector2(0, gr.y / 2 + 8))
	draw_line(a, e, Color(.86, .7, .4), 14, true)
	draw_line(a, e, Color(1, 1, 1, .9), 6, true)
	for k in 2: Mal.punkt(self, a if k == 0 else e, 13, Color(.7, .5, .25))
	male_wuenscher(1.3)
	male_fluege()
	if laeuft() and _fertig_warten < 0:
		if s.farben > 1:
			for i in 2:
				var m := male_knopf(self, "f%d" % (i + 1), Mal.GELB if _farbe == i + 1 else Mal.CREME, 26)
				_male_rose(m, i + 1, 92)
		if still > 10:
			var t := s.tipp()
			if not t.is_empty(): male_zeiger(feld(t[0], true) + Vector2(0, -z * .3))
	male_satz()
	male_ende()
	male_rahmen(false)

func selbst() -> void:
	if _fertig_warten >= 0: return
	var t := s.tipp()
	if t.is_empty(): return
	_farbe = maxi(1, int(t[1]))
	beginn(feld(t[0], true))
