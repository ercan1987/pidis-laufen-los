class_name Rutschspiel
extends Spielzeug
## Spielzeug 11: die Apfelrutsche. Der Apfel rollt von oben durch Weichen in eine der Schalen. Weiche antippen: Sie klappt um.
## Apfel antippen: Er rollt los. Landet er, wo keine Schale steht, kullert er zum Igel. Rote Weichen klemmen, blaue kippen nach jedem Apfel um.
## Regeln: Regeln.Rutsche
const SCHRITT := .34              # Sekunden von einer Weiche zur nächsten
var u: Regeln.Rutsche
var _zeig: Array[int] = []        # wie die Weichen gerade aussehen (sie kippen erst, wenn der Apfel durch ist)
var _dreh: Array[float] = []      # je Weiche: wohin die Klappe zeigt, -1 links bis 1 rechts, weich nachgeführt
var _roll := -1.0                 # Sekunden, seit der Apfel rollt
var _lauf := {}
var _punkte: Array[Vector2] = []
var _klemmt := {}                 # Weiche -> Sekunden, seit an ihr gerüttelt wurde
var breit := 900.0
var y0 := 200.0
var dy := 110.0

func _ready() -> void:
	super()
	stelle_aufgabe("rutsche")
	_neu()

func _neu() -> void:
	u = probe.regel("rutsche")
	_zeig = u.weichen.duplicate()
	_dreh.clear()
	for w in _zeig: _dreh.append(w * 2.0 - 1)
	_roll = -1.0

func neuer_versuch() -> void: _neu()

func ordne() -> void:
	var n := u.schalen()
	breit = minf(g.x - r.x - r.z - (30.0 if hochkant else 340.0), n * (150.0 if n <= 4 else 118.0))
	y0 = oben() + 118
	dy = (g.y - r.w - (270.0 if hochkant else 150.0) - y0) / u.tiefe

func knoten(i: int) -> Vector2:
	var t := 0
	while (1 << (t + 1)) - 1 <= i: t += 1
	return Vector2(g.x / 2 - breit / 2 + (i - ((1 << t) - 1) + .5) * breit / (1 << t), y0 + t * dy)
func blatt(b: int) -> Vector2: return Vector2(g.x / 2 - breit / 2 + (b + .5) * breit / u.schalen(), y0 + u.tiefe * dy)
func start() -> Vector2: return knoten(0) + Vector2(0, -78)
func _kind(i: int, s: int) -> Vector2:
	var k := 2 * i + 1 + s
	return knoten(k) if k < u.weichen.size() else blatt(k - u.weichen.size())

func schritt(dt: float) -> void:
	for i in _dreh.size(): _dreh[i] = move_toward(_dreh[i], _zeig[i] * 2.0 - 1, dt * 8)
	for i: int in _klemmt.keys(): _klemmt[i] += dt
	if _roll >= 0:
		var vorher := _roll
		_roll += dt
		var w: Array = _lauf.weg
		for k in u.tiefe:
			var wann := (k + 1.45) * SCHRITT
			if vorher <= wann and _roll > wann and _zeig[w[k]] != u.weichen[w[k]]:
				_zeig[w[k]] = u.weichen[w[k]]
				Klang.spiele("klick", -8, 1.3)
		if _roll >= (_punkte.size() - 1) * SCHRITT: _gelandet()
		return
	if not laeuft(): return
	for i in u.weichen.size(): knopf("w%d" % i, Rect2(knoten(i) - Vector2(50, 50), Vector2(100, 100)), _tippe.bind(i))
	knopf("los", Rect2(start() - Vector2(64, 60), Vector2(128, 116)), _los)

func _tippe(i: int) -> void:
	if _roll >= 0 or not laeuft(): return
	if u.tippe(i):
		_zeig[i] = u.weichen[i]
		Klang.spiele("klick", -4, 1.1)
	else:
		_klemmt[i] = 0.0
		Klang.spiele("pfft", -8)

func _los() -> void:
	if _roll >= 0 or not laeuft(): return
	_lauf = u.rolle()
	_punkte = [start()]
	var w: Array = _lauf.weg
	for k in u.tiefe: _punkte.append(knoten(w[k]))
	_punkte.append(blatt(int(_lauf.blatt)) + Vector2(0, -6))
	_roll = 0.0
	Klang.spiele("huepf", -7)

func _gelandet() -> void:
	_roll = -1.0
	_zeig = u.weichen.duplicate()
	var b := int(_lauf.blatt)
	if bool(_lauf.gut):
		Klang.spiele("plopp", -4)
		funke(blatt(b) + Vector2(0, -20), 6)
	else:
		Klang.spiele("boing", -6)
		flieg("d_apfel", blatt(b), igel_ort() + Vector2(-70, -50), .6, 150, 46, igel_freut_sich)
	if u.fertig(): melde(u)

func _wo_apfel() -> Vector2:
	var q := _roll / SCHRITT
	var i := mini(int(q), _punkte.size() - 2)
	return _punkte[i].lerp(_punkte[i + 1], smoothstep(0, 1, q - i)) + Vector2(0, -absf(sin((q - i) * PI)) * 7)

func _draw() -> void:
	male_grund(Color(.6, .85, .98), Color(.86, .96, .96), .28 if hochkant else .2, Color(.5, .78, .36))
	var rad := minf(54, breit / u.schalen() * .42)
	# Holzrinnen: Der Weg, den der Apfel gerade nähme, ist hell
	draw_line(start() + Vector2(0, 10), knoten(0), Color(.42, .27, .13), 24, true)
	draw_line(start() + Vector2(0, 10), knoten(0), Color(.74, .52, .3), 15, true)
	for durchgang in 2:
		for i in u.weichen.size():
			for s in 2:
				var a := knoten(i)
				var b := _kind(i, s)
				if durchgang == 0: draw_line(a, b, Color(.42, .27, .13), 24, true)
				else: draw_line(a, b, Color(.74, .52, .3) if _zeig[i] == s else Color(.56, .4, .24), 15, true)
	# Schalen: Ringe für die Äpfel, die sie haben wollen. Wo keine steht, wartet nur Gras
	for b in u.schalen():
		var m := blatt(b)
		if u.ziele[b] == 0:
			for q in 3: draw_line(m + Vector2((q - 1) * 12, 8), m + Vector2((q - 1) * 20, -12), Color(.36, .64, .26), 6, true)
			continue
		Spielbild.teil(self, "s_schale", m + Vector2(0, rad * .2), rad * 2 / .6)
		var da := u.gelandet[b] - (1 if _roll >= 0 and int(_lauf.blatt) == b and bool(_lauf.gut) else 0)
		for q in u.ziele[b]:
			var o := m + Vector2((q - (u.ziele[b] - 1) / 2.0) * rad * .72, rad * .16)
			if q < da: Spielbild.apfel(self, o, rad * .8)
			else: draw_arc(o, rad * .3, 0, TAU, 20, Color(1, 1, 1, .85), 4, true)
	# Weichen: Die Klappe zeigt, wohin es geht
	for i in u.weichen.size():
		var m := knoten(i)
		var fest := u.fest.has(i)
		var ruck := sin(float(_klemmt.get(i, 9)) * 40) * 5 * maxf(0, 1 - float(_klemmt.get(i, 9)) * 3)
		m.x += ruck
		Mal.punkt(self, m, 35, Color(.3, .2, .1))
		Mal.punkt(self, m, 30, Color(.9, .3, .24) if fest else (Color(.42, .68, .98) if u.kipp else Mal.CREME))
		var v := (_kind(i, 0) - knoten(i)).normalized().lerp((_kind(i, 1) - knoten(i)).normalized(), (_dreh[i] + 1) / 2).normalized()
		var q := v.orthogonal()
		draw_line(m - v * 10, m + v * 22, Mal.TINTE, 15, true)
		draw_colored_polygon(PackedVector2Array([m + v * 40, m + v * 16 + q * 17, m + v * 16 - q * 17]), Mal.TINTE)
		draw_line(m - v * 8, m + v * 20, Mal.GELB, 8, true)
		draw_colored_polygon(PackedVector2Array([m + v * 34, m + v * 19 + q * 10, m + v * 19 - q * 10]), Mal.GELB)
		if fest: Mal.punkt(self, m - v * 2, 6, Color(.55, .56, .62))
	# der Apfel: wartet oben, dahinter die, die noch gebraucht werden
	var warten := u.fehlen() - (0 if _roll < 0 else 0)
	for q in range(mini(warten, 8) - 1, 0, -1): Spielbild.apfel(self, start() + Vector2(-q * 40, -6), 44, Color(1, 1, 1, .9))
	if _roll >= 0: Spielbild.apfel(self, _wo_apfel(), 56)
	elif warten > 0 and laeuft(): Spielbild.apfel(self, start() + Vector2(0, -6 - absf(sin(zeit * 2.4)) * 8), 60)
	# so viele Tipps sind erlaubt
	for i in u.hoechstens:
		var m := start() + Vector2(96 + i * 38, -6)
		Mal.punkt(self, m, 15, Color(.3, .2, .1, .6))
		Mal.punkt(self, m, 12, Mal.GELB if i < u.hoechstens - u.tipps else Color(1, 1, 1, .6))
	male_wuenscher(1.3)
	male_igel()
	male_fluege()
	if laeuft() and _roll < 0 and still > 9:
		var t := u.tipp()
		male_zeiger((knoten(t) if t >= 0 else start()) + Vector2(0, -46))
	male_satz()
	male_ende()
	male_rahmen(false)

func selbst() -> void:
	if _roll >= 0: return
	var t := u.tipp()
	if t >= 0: _tippe(t)
	else: _los()
