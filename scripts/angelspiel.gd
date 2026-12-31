class_name Angelspiel
extends Spielzeug
## Spielzeug 15: der Angelteich. Fische schwimmen hin und her, jeder trägt Punkte oder eine Zahl. Antippen fängt ihn,
## wenn er zur Aufgabe passt (mehr als, weniger als, genau, dazwischen, macht den Eimer voll). Sonst schwimmt er einfach weiter.
## Es gibt keine Eile: Die Fische kommen immer wieder vorbei. Regeln: Regeln.Angeln
var a: Regeln.Angeln
var _zuck := {}                   # Fisch -> Sekunden, seit er nicht gepasst hat
var _weg := {}                    # Fisch -> true: fliegt gerade in den Eimer
var _voll := -1.0                 # Partner: Sekunden, seit der Eimer voll wurde
var _voll_wert := 0
var _voll_eimer := 0
var bahn := 110.0
var teich_oben := 200.0

func _ready() -> void:
	super()
	stelle_aufgabe("angeln")
	a = probe.regel("angeln")

func _spalten() -> int: return 1 if hochkant or a.fische.size() <= 4 else 2
func ordne() -> void:
	teich_oben = oben() + 96
	var bahnen := ceili(a.fische.size() / float(_spalten()))
	bahn = minf(150, (g.y - r.w - (310.0 if hochkant else 190.0) - teich_oben) / bahnen)

func _eimer() -> Vector2: return Vector2(g.x - r.z - (120.0 if hochkant else 190.0), g.y - r.w - 96)
## Wo Fisch i gerade schwimmt und in welche Richtung (1 rechts, -1 links)
func _fisch(i: int) -> Array:
	var sp := _spalten()
	var breit := (g.x - r.x - r.z - 60) / sp
	var links := r.x + 30 + (i % sp) * breit
	var weit := breit / 2 - 96
	var w := zeit * (.42 + (i * 37 % 10) * .022) + i * 1.9
	return [Vector2(links + breit / 2 + sin(w) * weit, teich_oben + (i / sp + .55) * bahn + sin(zeit * 2 + i) * 5), 1.0 if cos(w) >= 0 else -1.0]

func sprech_art() -> String: return "partner" if a.art == "partner" else ""

func schritt(dt: float) -> void:
	for i: int in _zuck.keys(): _zuck[i] += dt
	if _voll >= 0:
		_voll += dt
		if _voll > 1.5:
			_voll = -1.0
			if a.fertig(): _melde()
		return
	if not laeuft(): return
	for i in a.fische.size():
		if a.da[i]: knopf("f%d" % i, Rect2((_fisch(i)[0] as Vector2) - Vector2(86, 74), Vector2(172, 126)), _fange.bind(i))

func _melde() -> void:
	var seite := {}
	if not a.gefangen.is_empty():
		match a.art:
			"mehr": seite = {art = "blick", teile = [a.gefangen.min(), a.grenze], summe = 0}
			"weniger": seite = {art = "blick", teile = [a.gefangen.max(), a.grenze], summe = 0}
			"partner": seite = {art = "angeln", teile = [a.eimer.back(), a.gefangen.back()], summe = a.ziel}
	melde(a, seite)

func _fange(i: int) -> void:
	if not laeuft() or _voll >= 0 or not a.da[i]: return
	var ort: Vector2 = _fisch(i)[0]
	var im_eimer := a.im_eimer()
	if not a.fange(i):
		_zuck[i] = 0.0
		Klang.spiele("pfft", -8)
		funke(ort, 4, Color(.8, .92, 1))
		return
	_weg[i] = true
	Klang.spiele("platsch", -6)
	funke(ort, 8, Color(.8, .92, 1))
	flieg("s_fisch%d" % (i % 4), ort, _eimer() + Vector2(0, -40), .5, 190, 110, func() -> void: _weg.erase(i), 0, 70)
	if a.art == "partner":
		_voll = 0.0
		_voll_wert = a.fische[i]
		_voll_eimer = im_eimer
		Klang.spiele("stern", -6)
	elif a.fertig(): _melde()

## Schild über dem Fisch: Punkte (bei gerade und ungerade in Zweierreihen) oder die Zahl
func _schild(m: Vector2, wert: int) -> void:
	if a.zahlen:
		var b := 50.0 + Mal.breite(str(wert), 34) * .5
		Mal.kasten(self, Rect2(m - Vector2(b / 2, 25), Vector2(b, 48)), Mal.CREME, 16, 3, 3)
		Mal.schreib(self, str(wert), m + Vector2(0, -2), 32, Mal.TINTE)
		return
	var je := 2 if a.art in ["gerade", "ungerade"] else 5
	var spalten := mini(wert, je) if je == 5 else ceili(wert / 2.0)
	var zeilen := ceili(wert / 5.0) if je == 5 else mini(wert, 2)
	var z := 15.0
	var gr := Vector2(spalten * z + 16, zeilen * z + 14)
	Mal.kasten(self, Rect2(m - Vector2(gr.x / 2, gr.y - 22), gr), Mal.CREME, 12, 3, 3)
	for k in wert:
		var x := k % 5 if je == 5 else k / 2
		var y := k / 5 if je == 5 else k % 2
		Mal.punkt(self, m + Vector2((x - (spalten - 1) / 2.0) * z, 22 - gr.y + 7 + z / 2 + y * z), 5.4, Mal.TINTE)

func _draw() -> void:
	# Himmel, Teich, Ufer vorn
	Mal.verlauf(self, Rect2(Vector2.ZERO, g), Color(.6, .86, .98), Color(.86, .96, .95))
	var ufer := g.y - r.w - (250.0 if hochkant else 160.0)
	Mal.verlauf(self, Rect2(0, teich_oben - 40, g.x, ufer - teich_oben + 80), Color(.38, .7, .96), Color(.2, .5, .86))
	for i in 9:
		var w := Vector2(fposmod(i * 173.0 + zeit * 12, g.x + 80) - 40, teich_oben + fposmod(i * 97.0, ufer - teich_oben))
		draw_line(w, w + Vector2(46, 0), Color(1, 1, 1, .2), 4, true)
	Mal.flaeche(self, Rect2(0, ufer, g.x, g.y - ufer), Color(.5, .78, .36), 0)
	Mal.flaeche(self, Rect2(0, ufer, g.x, 12), Color(.62, .86, .44), 0)
	for i in a.fische.size():
		if not a.da[i]: continue
		var f := _fisch(i)
		var m: Vector2 = f[0]
		var zuck := float(_zuck.get(i, 9))
		m.y += sin(zuck * 30) * 9 * maxf(0, 1 - zuck * 2.2)
		Mal.mitte(self, "s_fisch%d" % (i % 4), m + Vector2(4, 12), 96, Color(0, 0, .2, .14), Vector2(float(f[1]), 1))
		Mal.mitte(self, "s_fisch%d" % (i % 4), m, 96, Color.WHITE, Vector2(float(f[1]), 1))
		_schild(m + Vector2(0, -64), a.fische[i])
	# der Eimer. Bei „zusammen“: ein Rahmen mit so vielen Plätzen, die schon belegten sind voll
	var e := _eimer()
	Mal.flaeche(self, Rect2(e - Vector2(62, 46), Vector2(124, 100)), Color(.46, .3, .15), 22)
	Mal.flaeche(self, Rect2(e - Vector2(54, 40), Vector2(108, 86)), Color(.66, .47, .26), 18)
	Mal.flaeche(self, Rect2(e - Vector2(54, 40), Vector2(108, 26)), Color(.3, .56, .9), 12)
	if a.art == "partner":
		var zeilen := 2 if a.ziel <= 12 else 4
		var spalten := ceili(a.ziel / float(zeilen))
		var z := minf(34, (e.x - r.x - 230) / spalten)
		var o := Vector2(e.x - 90 - spalten * z, e.y - zeilen * z / 2 - 2)
		Mal.kasten(self, Rect2(o - Vector2(12, 12), Vector2(spalten * z + 24, zeilen * z + 24)), Mal.CREME, 16, 4, 4)
		var drin := a.im_eimer() if _voll < 0 else _voll_eimer
		var neu := 0 if _voll < 0 else mini(_voll_wert, int(_voll * 9))
		if a.fertig() and _voll < 0: drin = a.ziel
		for k in a.ziel:
			var m := o + Vector2((k % spalten + .5) * z, (k / spalten + .5) * z)
			Mal.punkt(self, m, z * .4, Color(.82, .8, .76))
			if k < drin: Mal.punkt(self, m, z * .34, Color(.2, .5, .9))
			elif k < drin + neu: Mal.punkt(self, m, z * .34, Color(.98, .55, .2))
		for i in a.eimer.size():
			var m := Vector2(g.x / 2 + (i - (a.eimer.size() - 1) / 2.0) * 34, oben() + 30)
			Mal.punkt(self, m, 12, Color(.2, .3, .5, .5))
			Mal.punkt(self, m, 9, Mal.GELB if i < a.nr else Color(1, 1, 1, .7))
	else:
		for k in mini(a.gefangen.size(), 6): Mal.mitte(self, "s_fisch%d" % (k % 4), e + Vector2(-34 + (k % 3) * 34, -52 - (k / 3) * 26), 46, Color.WHITE, Vector2.ONE, -1.2)
	male_wuenscher(1.3)
	male_fluege()
	if laeuft() and _voll < 0 and still > 12 and a.tipp() >= 0: male_zeiger((_fisch(a.tipp())[0] as Vector2) + Vector2(0, -100))
	male_satz()
	male_ende()
	male_rahmen(false)

func selbst() -> void:
	if _voll < 0 and a.tipp() >= 0: _fange(a.tipp())

## Unten stehen Eimer und Rahmen: Der Zettel kommt über den Teich
func zettel_ort() -> Vector2: return Vector2(g.x / 2, teich_oben + 120)
