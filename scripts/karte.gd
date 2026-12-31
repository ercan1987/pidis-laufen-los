class_name Karte
extends Schirm
## Planetenkarte: 13 Planeten, einer je Klasse. Die ersten Daten.PLANETEN sind spielbar, die anderen zeigen, was kommt.
## Solange gebaut und getestet wird, sind alle fertigen Planeten sofort offen. Später öffnet erst der Raketenstart den nächsten.

const PLANETEN: Array[Array] = [
	["Apfelrund", "Dorf gründen", "planet_minze"],
	["Krümel", "Backen und verkaufen", "planet_keks"],
	["Möhria", "Bauernhof", "planet_rot"],
	["Salzbucht", "Hafenstadt", "planet_blau"],
	["Tausend Inseln", "Entdecken", "planet_minze"],
	["Blubber", "Saftfabrik", "planet_blau"],
	["Bibber", "Überwintern", "planet_mond"],
	["Ratter", "Eisenbahn", "planet_rot"],
	["Boing", "Bauen mit Schwerkraft", "planet_ring"],
	["Wucher", "Dschungel", "planet_minze"],
	["Kurvenkamm", "Bergbahnen", "planet_mond"],
	["Orbit", "Raumstation", "planet_ring"],
	["Pidi-Galaxis", "Alle Planeten", "planet_keks"],
]
var wahl := 0
var _orte: Array[Vector2] = []
var _gr := 100.0
var _frage := 0.0            # Sekunden, in denen der zweite Tipp neu anfängt

static func neu(m: Main) -> Karte:
	var s := Karte.new()
	s.main = m
	return s

func ordne() -> void:
	knoepfe.clear()
	_orte.clear()
	var spalten := 3 if hochkant else 7
	var zeilen := ceili(13.0 / spalten)
	var oben := r.y + (300.0 if hochkant else 150.0)
	var unten := g.y - r.w - (230.0 if hochkant else 170.0)
	var dx := (g.x - r.x - r.z) / spalten
	var dy := (unten - oben) / zeilen
	_gr = minf(dx, dy) * .62
	for i in 13:
		var z := i / spalten
		var sp := i % spalten
		if z % 2 == 1: sp = spalten - 1 - sp     # Schlangenlinie
		_orte.append(Vector2(r.x + dx * (sp + .5), oben + dy * (z + .5)))
		knopf("p%d" % i, Rect2(_orte[i] - Vector2.ONE * _gr * .6, Vector2.ONE * _gr * 1.2), _waehle.bind(i))
	knopf("los", Rect2(g.x / 2 - 150, g.y - r.w - 104, 300, 84), _los)
	if _offen(wahl) and Stand.hat_dorf(wahl + 1): knopf("neu", Rect2(r.x + 14, g.y - r.w - 70, 190 if not hochkant else 150, 54), _neu)
	knopf("alt", Rect2(g.x - r.z - (204 if not hochkant else 164), g.y - r.w - 70, 190 if not hochkant else 150, 54), _alt)
	knopf("probe", Rect2(g.x - r.z - (204 if not hochkant else 164), g.y - r.w - 134, 190 if not hochkant else 150, 54), main.zeige_probe)
	ton_knopf()

static func _offen(i: int) -> bool: return i < Daten.PLANETEN

func _waehle(i: int) -> void:
	wahl = i
	_frage = 0
	ordne()

func _los() -> void:
	if _offen(wahl): main.zeige_insel(wahl + 1)
	else: Klang.spiele("pfft", -6)

func _neu() -> void:
	if _frage > 0:
		Stand.dorf_loeschen(wahl + 1)
		_frage = 0
		ordne()
	else: _frage = 3.0

func _alt() -> void: main.zeige_lauf()

func _process(dt: float) -> void:
	zeit += dt
	_frage = maxf(0, _frage - dt)
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, g), Color(.1, .13, .38))
	for i in 90:
		var p := Vector2(fposmod(i * 397.3, g.x), fposmod(i * 211.7, g.y))
		Mal.punkt(self, p, 2 + i % 3, Color(1, 1, 1, .35 + .3 * sin(zeit * 1.5 + i)))
	var lh := 250.0 if hochkant else 130.0
	Mal.mitte(self, "logo", Vector2(g.x / 2 if hochkant else r.x + 130, r.y + lh / 2 + 16), lh)
	if not hochkant: Mal.schreib(self, "13 Planeten, 13 Klassen", Vector2(g.x / 2 + 60, r.y + 80), 34, Color.WHITE, 8)
	# Flugbahn
	for i in 12:
		for k in 6: Mal.punkt(self, _orte[i].lerp(_orte[i + 1], (k + .5) / 6.0), 4, Color(1, 1, 1, .3))
	for i in 13:
		var offen := _offen(i)
		var info := Stand.dorf_info(i + 1)
		var m := _orte[i] + Vector2(0, sin(zeit * 1.6 + i) * 5)
		var gr := _gr * (1.12 + .05 * sin(zeit * 5) if i == wahl else 1.0)
		if i == wahl: Mal.punkt(self, m, gr * .66, Color(1, 1, .6, .25))
		Mal.mitte(self, PLANETEN[i][2], m, gr, Color.WHITE if offen else Color(.55, .58, .75))
		Mal.schild(self, str(i + 1), m + Vector2(-gr * .42, -gr * .4), int(_gr * .22) + 4, Mal.GELB if offen else Mal.CREME)
		if not offen: Mal.mitte(self, "z_schloss", m + Vector2(gr * .34, gr * .3), _gr * .34)
		elif bool(info[2]): Mal.mitte(self, "stern", m + Vector2(gr * .38, gr * .3), _gr * .42)
	# Auskunft zum gewählten Planeten
	var y := g.y - r.w - (196.0 if hochkant else 140.0)
	Mal.schreib(self, "Klasse %d: %s" % [wahl + 1, PLANETEN[wahl][0]], Vector2(g.x / 2, y - 22), 34, Color.WHITE, 8)
	Mal.schreib(self, PLANETEN[wahl][1], Vector2(g.x / 2, y + 14), 24, Color(.8, .9, 1), 0, Mal.text_)
	var m := male_knopf(self, "los", Mal.GRUEN if _offen(wahl) else Color(.6, .62, .7), 26)
	var text := "Kommt später"
	if _offen(wahl): text = "Weiterspielen" if Stand.hat_dorf(wahl + 1) else "Spielen"
	Mal.schreib(self, text, m, 32, Color.WHITE, 8)
	if _offen(wahl) and Stand.hat_dorf(wahl + 1):
		m = male_knopf(self, "neu", Color(1, .5, .45) if _frage > 0 else Mal.CREME, 16)
		Mal.schreib(self, "Wirklich?" if _frage > 0 else "Neu anfangen", m, 19, Mal.TINTE, 0, Mal.text_)
	m = male_knopf(self, "alt", Mal.CREME, 16)
	Mal.mitte(self, "rakete", m + Vector2(-70 if not hochkant else -52, 0), 44, Color.WHITE, Vector2.ONE, .5)
	Mal.schreib(self, "Minispiel", m + Vector2(12, 0), 19, Mal.TINTE, 0, Mal.text_)
	# Probe des neuen Spielprinzips: Gebäude zum Anfassen
	m = male_knopf(self, "probe", Mal.GELB, 16)
	Mal.mitte(self, "stern", m + Vector2(-70 if not hochkant else -52, 0), 34)
	Mal.schreib(self, "Die Probe", m + Vector2(12, 0), 19, Mal.TINTE, 0, Mal.text_)
	male_ton(self)
