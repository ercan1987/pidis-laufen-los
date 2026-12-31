class_name Tischspiel
extends Spielzeug
## Spielzeug 3: Tisch decken. Äpfel aus der Schale auf die Teller ziehen (oder einen Teller antippen), bis alle zufrieden sind.
## Die Zwillinge wollen gleich viel, Naschi nimmt sich vorher einen, später haben manche einen eigenen Wunsch. Regeln: Probe.Tisch
var t: Probe.Tisch
var bau: Dorf.Bau
var e := 300.0
var mitte_ := Vector2.ZERO
var schale_ort := Vector2.ZERO
var teller_ort: Array[Vector2] = []
var gast_ort: Array[Vector2] = []
var unterwegs: Array[int] = []       # je Teller: Äpfel, die noch dorthin fliegen
var _von := -2                       # woher der Apfel am Finger kommt: -2 keiner, -1 Schale, sonst Teller
var _finger := Vector2.ZERO
var _start := Vector2.ZERO
var _gezogen := false
var _nasch := .9                     # Sekunden, bis Naschi zugreift
var _glocke := -1.0                  # Sekunden seit dem Läuten
var _gut := false
var _zettel := {}
var _froh: Array[bool] = []

func _ready() -> void:
	super()
	stelle_aufgabe("tisch")
	if probe.tisch_ersatz: satz = Sprache.TISCH_ERSATZ[clampi(t.gaeste.size(), 1, 3) - 1]
	for i in t.gaeste.size():
		unterwegs.append(0)
		_froh.append(false)

func ordne() -> void:
	# quer sitzen ab drei Gästen welche oben: Der Tisch rückt tiefer und wird etwas kleiner, damit ihre Namen unter dem Satz bleiben
	var viele := t.gaeste.size() >= 3
	e = minf(350.0, (g.x - r.x - r.z) / 2.06) if hochkant else (280.0 if viele else 300.0)
	mitte_ = Vector2(g.x / 2, g.y * (.5 if hochkant else (.63 if viele else .58)))
	schale_ort = mitte_ + Vector2(0, .31 * e)
	teller_ort.clear()
	gast_ort.clear()
	var n := t.gaeste.size()
	var winkel: Array = [[270.0], [215.0, 325.0], [195.0, 270.0, 345.0], [188.0, 244.0, 296.0, 352.0]][clampi(n, 1, 4) - 1]
	for i in n:
		var v := Vector2.RIGHT.rotated(deg_to_rad(winkel[i]))
		teller_ort.append(mitte_ + v * .47 * e + Vector2(0, .02 * e))
		# am Handy hochkant rücken die Gäste an den Seiten so weit herein, dass sie ganz im Bild sind
		var weit := Vector2(minf(.92 * e, g.x / 2 - maxf(r.x, r.z) - 84), .92 * e)
		gast_ort.append(mitte_ + v * weit + Vector2(0, .2 * e))

func sprech_art() -> String:
	for n: int in t.will:
		if n > 0: return "wuensche"
	return ""

func schritt(dt: float) -> void:
	if _glocke >= 0:
		_glocke += dt
		if _glocke > (3.0 if _gut else 1.9) and laeuft():
			if _gut: schliesse()
			else:
				nochmal_seit = 0.0      # nicht alle zufrieden: derselbe Tisch noch einmal
				sprich_ende(false)
		return
	if _nasch > 0:
		_nasch -= dt
		if _nasch <= 0:
			var i := t.nasche()
			if i >= 0:
				unterwegs[i] += 1
				flieg("d_apfel", schale_ort, teller_ort[i], .5, 130, e / 6, _da.bind(i))
				Klang.spiele("quiek", -6, 1.2)
	if t.bereit(): knopf("glocke", _glocke_feld(), _laeute)

func _glocke_feld() -> Rect2:
	if hochkant: return Rect2(g.x / 2 - 75, g.y - r.w - 190, 150, 150)
	return Rect2(g.x - r.z - 200, g.y - r.w - 190, 160, 160)

func neuer_versuch() -> void:
	t = probe.tisch_spiel(bau)
	_glocke = -1.0
	_nasch = .9
	for i in unterwegs.size(): unterwegs[i] = 0

func _da(i: int) -> void:
	unterwegs[i] -= 1
	Klang.spiele("plopp", -6, 1.2)

func beim_schliessen() -> void:
	pass

## Was liegt unter dem Finger? -1 Schale, 0.. Teller, -2 nichts
func _ort_bei(p: Vector2, weit := 1.0) -> int:
	var best := -2
	var nah := 1e9
	for i in teller_ort.size():
		var d := teller_ort[i].distance_to(p)
		if d < .26 * e * weit and d < nah:
			nah = d
			best = i
	var ds := schale_ort.distance_to(p)
	if ds < .31 * e * weit and ds < nah: best = -1
	return best

func beginn(p: Vector2) -> void:
	_von = -2
	if _glocke >= 0 or _nasch > 0: return
	_start = p
	_finger = p
	_gezogen = false
	var o := _ort_bei(p)
	if o == -1 and t.schale > 0: _von = -1
	elif o >= 0: _von = o

func zug(p: Vector2) -> void:
	if _von == -2: return
	_finger = p
	if not _gezogen and p.distance_to(_start) > 14:
		_gezogen = true
		# von einem leeren Teller lässt sich nichts wegziehen
		if _von >= 0 and t.teller[_von] - unterwegs[_von] <= 0: _von = -2

func ende(p: Vector2) -> void:
	var von := _von
	_von = -2
	if von == -2 or _glocke >= 0: return
	if not _gezogen:
		# Tipp auf einen Teller: ein Apfel aus der Schale hüpft dorthin
		if von >= 0 and t.bewege(-1, von):
			unterwegs[von] += 1
			flieg("d_apfel", schale_ort, teller_ort[von], .34, 70, e / 6, _da.bind(von))
		return
	var nach := _ort_bei(p, 1.35)
	if nach == -2 or nach == von or not t.bewege(von, nach):
		Klang.spiele("klick", -10, .8)
		return
	Klang.spiele("plopp", -6, 1.2 if nach >= 0 else .9)

func _laeute() -> void:
	if _glocke >= 0 or not t.bereit(): return
	_glocke = 0.0
	_gut = t.alle_zufrieden()
	still = 0
	for i in t.gaeste.size(): _froh[i] = t.zufrieden(i)
	_zettel = {}
	if _gut:
		var teile: Array[int] = []
		for n in t.teller: teile.append(n)
		if t.schale > 0: teile.append(t.schale)
		teile.sort()
		teile.reverse()
		_zettel = {art = "tisch", teile = teile, summe = t.anfang}
	pruef("FERTIG" if _gut else "NOCHMAL")
	probe.gegessen(t, bau)
	Klang.spiele("stern", -2)
	if _gut:
		sprich_ende(true)
		Klang.spiele("sieg", -6)
		funke(mitte_ + Vector2(0, -.5 * e), 20)

## Wo die Äpfel auf einem Teller oder in der Schale liegen: bis sechs wie auf einem Würfel, darüber im Kreis
static func muster(n: int, rad: float) -> Array[Vector2]:
	var l: Array[Vector2] = []
	var q := rad * .52
	match n:
		1: l = [Vector2.ZERO]
		2: l = [Vector2(-q * .62, 0), Vector2(q * .62, 0)]
		3: l = [Vector2(-q * .7, q * .45), Vector2(q * .7, q * .45), Vector2(0, -q * .65)]
		4: l = [Vector2(-q * .68, -q * .68), Vector2(q * .68, -q * .68), Vector2(-q * .68, q * .68), Vector2(q * .68, q * .68)]
		5: l = [Vector2(-q, -q), Vector2(q, -q), Vector2.ZERO, Vector2(-q, q), Vector2(q, q)]
		6: l = [Vector2(-q * .75, -q * 1.1), Vector2(q * .75, -q * 1.1), Vector2(-q * .75, 0), Vector2(q * .75, 0), Vector2(-q * .75, q * 1.1), Vector2(q * .75, q * 1.1)]
		_:
			for i in n: l.append(Vector2.RIGHT.rotated(i * 2.39996) * rad * .82 * sqrt((i + .5) / n))
	return l

func _male_haufen(m: Vector2, n: int, rad: float, gr: float, schrumpf := 1.0) -> void:
	if n <= 0: return
	var groesse := gr if n <= 6 else gr * clampf(1.25 - n * .04, .62, 1.0)
	var orte := muster(n, rad)
	orte.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.y < b.y)
	for o in orte: Spielbild.apfel(self, m + o, groesse * schrumpf)

func _draw() -> void:
	# Stube: warme Wand, Holzboden
	Mal.verlauf(self, Rect2(Vector2.ZERO, g), Color(.99, .9, .72), Color(.97, .8, .58))
	var by := mitte_.y + .1 * e
	Mal.verlauf(self, Rect2(0, by, g.x, g.y - by), Color(.78, .56, .36), Color(.66, .45, .28))
	for i in 9: draw_line(Vector2(0, by + 18 + i * i * 9.0), Vector2(g.x, by + 18 + i * i * 9.0), Color(.5, .32, .18, .3), 3)
	var n := t.gaeste.size()
	var laeuft := _glocke >= 0
	var meist := 0
	for i in n: meist = maxi(meist, t.teller[i])
	# Gäste hinter dem Tisch
	for i in n:
		var fig := t.gaeste[i]
		var froh := _froh[i] if laeuft else (t.zufrieden(i) and _nasch <= 0)
		var art := ""
		if not laeuft and not froh and t.teller[i] > 0 and t.will[i] == 0:
			# schaut zum Teller, auf dem mehr liegt
			for k_ in n:
				if t.teller[k_] == meist and k_ != i: art = "l" if teller_ort[k_].x < teller_ort[i].x else "r"
		var huepf := 1.0 if (laeuft and froh) else (.35 if froh else 0.0)
		Spielbild.pidi(self, gast_ort[i], 1.75 * e / 300, Probe.ton_von(fig), zeit + i * .6, art, huepf, false, 1.0 if laeuft and froh else 0.0)
	draw_texture_rect(Mal.weich(), Rect2(mitte_ + Vector2(-.86 * e, -.74 * e), Vector2(1.72, 1.72) * e), false, Color(.3, .16, .05, .35))
	Spielbild.teil(self, "s_tisch", mitte_, e)
	# Teller und Schale
	var schrumpf := 1.0 if not laeuft else clampf(1.3 - _glocke * 1.1, 0, 1)
	for i in n:
		var zufrieden := t.zufrieden(i) and not laeuft
		if zufrieden: Mal.punkt(self, teller_ort[i], .24 * e + sin(zeit * 4 + i) * 3, Color(1, .92, .4, .5))
		Spielbild.teil(self, "s_teller", teller_ort[i], e)
		var da := t.teller[i] - unterwegs[i] - (1 if _von == i and _gezogen else 0)
		_male_haufen(teller_ort[i], da, .19 * e, e / 6, schrumpf)
	Spielbild.teil(self, "s_schale", schale_ort, e)
	_male_haufen(schale_ort, t.schale - (1 if _von == -1 and _gezogen else 0), .24 * e, e / 6)
	# Blasen über den Gästen: eigener Wunsch (so viele Äpfel) oder ein Herz, wenn es passt
	for i in n:
		var kopf := gast_ort[i] + Vector2(0, -204) * e / 300
		if laeuft:
			if _froh[i] and _glocke > .9:
				var s := _glocke - .9 - i * .12
				if s > 0: Spielbild.herz(self, kopf + Vector2(0, -s * 40), 46 * minf(1, s * 6), 1 - smoothstep(1.2, 1.7, s))
			continue
		if t.will[i] > 0:
			var z := 26.0
			var breit := t.will[i] * z + 22
			Mal.kasten(self, Rect2(kopf - Vector2(breit / 2, 20), Vector2(breit, 40)), Mal.CREME, 18, 3, 3)
			for k_ in t.will[i]: Spielbild.apfel(self, kopf + Vector2((k_ - (t.will[i] - 1) / 2.0) * z, 0), z, Color.WHITE if k_ < t.teller[i] else Color(1, 1, 1, .3))
		elif t.zufrieden(i) and _nasch <= 0: Spielbild.herz(self, kopf + Vector2(0, sin(zeit * 3 + i) * 3), 30)
	# Wer den Tisch deckt, sieht die Namen: so lernt man die Figuren kennen
	for i in n: Mal.schreib(self, Probe.name_von(t.gaeste[i]), gast_ort[i] + Vector2(0, -164) * e / 300, 22, Color.WHITE, 6)
	if _von != -2 and _gezogen: Spielbild.apfel(self, _finger + Vector2(0, -18), e / 5)
	male_fluege()
	# Glocke: Guten Appetit
	if not laeuft:
		var f := _glocke_feld()
		var bereit := t.bereit()
		var hupf := absf(sin(zeit * 4)) * 8 if bereit and t.alle_zufrieden() else 0.0
		Mal.mitte(self, "s_glocke", f.get_center() - Vector2(0, hupf), f.size.y * .86, Color.WHITE if bereit else Color(1, 1, 1, .35))
	else:
		male_zettel(_zettel, mitte_ + Vector2(0, -.2 * e), _glocke - 1.1, 1.5)
	if not laeuft and nochmal_seit < 0 and (int(probe.statistik.mahl) < 2 or still > 12):
		# Die ersten Male (und wenn lange nichts geschieht): ein Pfeil
		if still > 2.5 and _nasch <= 0 and _von == -2:
			if t.bereit() and t.alle_zufrieden(): male_zeiger(_glocke_feld().get_center() + Vector2(0, -70))
			elif t.schale > 0:
				var wenig := 0
				for i in n:
					if t.teller[i] < t.teller[wenig]: wenig = i
				male_zeiger(teller_ort[wenig] + Vector2(0, -.2 * e))
	male_satz()
	male_ende()
	male_rahmen(false)

## Wie im Test: erst die eigenen Wünsche, dann reihum an den, der am wenigsten hat, dann läuten
func selbst() -> void:
	if _glocke >= 0 or _nasch > 0: return
	var n := t.gaeste.size()
	var gleiche: Array[int] = []
	for i in n:
		if t.will[i] > 0 and t.teller[i] < t.will[i] and t.schale > 0:
			beginn(teller_ort[i])
			ende(teller_ort[i])
			return
		if t.will[i] == 0: gleiche.append(i)
	if not gleiche.is_empty() and t.schale > 0:
		var tief := gleiche[0]
		var hoch := gleiche[0]
		for i in gleiche:
			if t.teller[i] < t.teller[tief]: tief = i
			if t.teller[i] > t.teller[hoch]: hoch = i
		if not (t.teller[tief] == t.teller[hoch] and t.schale < gleiche.size()):
			beginn(teller_ort[tief])
			ende(teller_ort[tief])
			return
	for i in n:
		if unterwegs[i] > 0: return
	_laeute()

## Quer sitzen oben Gäste, wo sonst die Meldungen der Leiste stehen: Hier kommen sie links unten aufs Holz
func meldung_ort() -> Vector2: return super() if hochkant else Vector2(r.x + 200, g.y - r.w - 150)
