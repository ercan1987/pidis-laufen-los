class_name Karte
extends Schirm
## Titelbild und Levelauswahl im Weltraum
var titel := false
var _auf := 0.0
var _himmel := Standbild.new(_male_himmel)
var _vorn := Node2D.new()

static func neu(m: Main, t: bool) -> Karte:
	var k := Karte.new()
	k.main = m
	k.titel = t
	return k

func _ready() -> void:
	add_child(_himmel)
	add_child(_vorn)
	_vorn.draw.connect(_male_vorn)

func _process(dt: float) -> void:
	zeit += dt
	_auf = minf(1, _auf + dt * 1.6)
	_vorn.queue_redraw()

func ordne() -> void:
	knoepfe.clear()
	ton_knopf()
	if titel:
		var b := 330.0
		knopf("spielen", Rect2(g.x / 2 - b / 2, g.y * (.64 if hochkant else .65), b, 104), func() -> void: main.zeige_wiese(Stand.weiter()))
	else:
		knopf("zurueck", Rect2(r.x + 18, r.y + 16, 66, 62), func() -> void:
			titel = true
			_auf = 0
			ordne())
		for i in Level.ALLE.size():
			if not Stand.offen(i): continue
			var m := ort(i)
			knopf("level%d" % i, Rect2(m - Vector2(76, 76), Vector2(152, 152)), func() -> void: main.zeige_wiese(i))
	if titel: knopf("karte", Rect2(r.x + 18, r.y + 16, 190, 62), func() -> void:
		titel = false
		_auf = 0
		ordne())
	_himmel.neu(g)

func ort(i: int) -> Vector2:
	var n := Level.ALLE.size()
	if hochkant: return Vector2(g.x * (.32 if i % 2 == 0 else .68), lerpf(g.y * .8, g.y * .25, float(i) / (n - 1)))
	return Vector2(lerpf(r.x + 150, g.x - r.z - 150, float(i) / (n - 1)), g.y * (.62 if i % 2 == 0 else .4))

func _male_himmel() -> void:
	var c := _himmel.leinwand
	if titel:
		_verlauf(c, Rect2(Vector2.ZERO, g), Color(.13, .5, .95), Color(.62, .88, 1))
		var boden := g.y * .56
		for i in 5: Mal.mitte(c, "wolke", Vector2(g.x * [.1, .34, .62, .86, .5][i], g.y * [.12, .3, .2, .1, .06][i]), [90, 60, 70, 100, 50][i], Color(1, 1, 1, .85))
		var gr := maxf(g.x, 1100.0)
		for q: Array in [[.02, 300], [.22, 400], [.42, 260], [.62, 330], [.84, 430], [1.0, 280]]: Mal.stell(c, "berg", Vector2(g.x / 2 + (q[0] - .5) * gr, boden + 40), q[1], Color(.92, .95, 1))
		_verlauf(c, Rect2(0, boden, g.x, g.y - boden), Color(.45, .82, .24), Color(.24, .62, .14))
		for q: Array in [[.05, .62, 230], [.17, .58, 170], [.3, .57, 140], [.74, .57, 150], [.87, .6, 200], [.97, .68, 290], [-.02, .8, 380], [1.03, .92, 420]]: _baum(c, Vector2(g.x / 2 + (q[0] - .5) * gr, g.y * q[1]), q[2])
	else:
		_verlauf(c, Rect2(Vector2.ZERO, g), Color(.07, .06, .24), Color(.24, .16, .5))
		var z := RandomNumberGenerator.new()
		z.seed = 5
		for i in 130: Mal.punkt(c, Vector2(z.randf() * g.x, z.randf() * g.y), z.randf_range(1, 3.4), Color(1, 1, 1, z.randf_range(.3, .95)))

static func _baum(c: CanvasItem, p: Vector2, h: float) -> void:
	Mal.schatten(c, p + Vector2(h * .06, -h * .04), h * .55)
	Mal.stell(c, "baum", p, h)

static func _verlauf(c: CanvasItem, f: Rect2, a: Color, b: Color) -> void:
	c.draw_polygon(PackedVector2Array([f.position, f.position + Vector2(f.size.x, 0), f.end, f.position + Vector2(0, f.size.y)]), PackedColorArray([a, a, b, b]))

func _male_vorn() -> void:
	var c := _vorn
	if titel: _male_titel(c)
	else: _male_karte(c)
	male_ton(c)

func _male_titel(c: CanvasItem) -> void:
	var e := 1 + 2.2 * pow(_auf - 1, 3) + 1.2 * pow(_auf - 1, 2)
	var lh := minf(g.y * .44, g.x * .56)
	Mal.mitte(c, "logo", Vector2(g.x / 2, g.y * (.3 if hochkant else .31) + sin(zeit * 1.4) * 5), lh, Color.WHITE, Vector2.ONE * maxf(.01, e), sin(zeit * .9) * .015)
	Mal.schreib(c, "Pidis laufen los!", Vector2(g.x / 2, g.y * (.3 if hochkant else .31) + lh * .56 + 14), 34, Color.WHITE, 12)
	# Parade
	var n := 9
	var y := g.y * (.93 if hochkant else .975)
	for i in n:
		var breit := g.x + 260
		var x := fmod(zeit * 95 + i * breit / n, breit) - 130
		var hopp := absf(sin(zeit * 7 + i * 1.7))
		Mal.schatten(c, Vector2(x, y), 74 - hopp * 14)
		Mal.stell(c, ["pidi", "pidi", "pidi_helm", "pidi", "pidi_all"][i % 5], Vector2(x, y - hopp * 24), [96, 82, 90, 106, 104][i % 5], Color.WHITE, Vector2(1 + (1 - hopp) * .08, 1 - (1 - hopp) * .08), sin(zeit * 7 + i * 1.7) * .06)
	var m := male_knopf(c, "spielen", Mal.GRUEN, 40)
	male_pfeil(c, m + Vector2(-112, 0), 21, Color.WHITE)
	Mal.schreib(c, "Spielen", m + Vector2(26, 0), 44, Color.WHITE, 10)
	m = male_knopf(c, "karte", Mal.CREME)
	Mal.schreib(c, "Alle Level", m, 26, Mal.TINTE)

func _male_karte(c: CanvasItem) -> void:
	Mal.schreib(c, "Wohin zuerst?", Vector2(g.x / 2, r.y + 52), 40, Color.WHITE, 12)
	var m := male_knopf(c, "zurueck", Mal.CREME, 18)
	male_pfeil(c, m, 16, Mal.TINTE, true)
	for i in Level.ALLE.size() - 1:
		var a := ort(i)
		var b := ort(i + 1)
		for k in 9:
			var q := a.lerp(b, (k + .5) / 9)
			Mal.punkt(c, q, 5, Color(1, 1, 1, .8 if Stand.offen(i + 1) else .25))
	var naechst := Stand.weiter()
	for i in Level.ALLE.size():
		var p := ort(i) + Vector2(0, sin(zeit * 1.6 + i) * 6)
		var auf := Stand.offen(i)
		var s := 1.0 + (.05 * sin(zeit * 5) if i == naechst else 0.0)
		# kleine Wiesenkugel
		Mal.punkt(c, p, 74 * s, Mal.TINTE)
		Mal.punkt(c, p, 68 * s, Color(.35, .75, .22) if auf else Color(.36, .38, .5))
		Mal.punkt(c, p + Vector2(-8, -9) * s, 57 * s, Color(.46, .85, .3) if auf else Color(.43, .45, .58))
		if auf: for q: Array in [[-48, -40, 54], [44, -46, 48]]: Mal.stell(c, "baum", p + Vector2(q[0], q[1]) * s, q[2])
		Mal.schreib(c, str(i + 1), p + Vector2(0, -2), 62, Color.WHITE if auf else Color(1, 1, 1, .4), 14 if auf else 0, null, s)
		for k in 3:
			var z: int = Level.ALLE[i].ziele[k][0]
			Mal.mitte(c, "stern" if Stand.hat(i, z) else "stern_leer", p + Vector2((k - 1) * 42, 74 + (0 if k == 1 else -9)), 46)
