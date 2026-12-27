class_name Laufkarte
extends Schirm
## Levelwahl des Minispiels „Pidis laufen los“: 13 Klassen mit je 20 Leveln, in jedem Level drei Sterne

var klasse := 1
var _klassen: Array[Rect2] = []
var _level: Array[Rect2] = []

static func neu(m: Main, k: int) -> Laufkarte:
	var s := Laufkarte.new()
	s.main = m
	Level.lade()
	s.klasse = k if k >= 1 and k <= Level.KLASSEN else maxi(1, Stand.lauf_klasse)
	return s

func ordne() -> void:
	knoepfe.clear()
	_klassen.clear()
	_level.clear()
	ton_knopf()
	knopf("zurueck", Rect2(r.x + 18, r.y + 16, 66, 62), main.zeige_karte)
	# Klassen: eine Reihe im Querformat, zwei Reihen hochkant
	var links := r.x + 20
	var breit := g.x - r.x - r.z - 40
	var je := 7 if hochkant else 13
	var kb := minf(86, (breit - (je - 1) * 8) / je)
	var oben := r.y + (190.0 if hochkant else 104.0)
	for i in Level.KLASSEN:
		var zeile := i / je
		var in_zeile := mini(je, Level.KLASSEN - zeile * je)
		var x0 := links + (breit - in_zeile * kb - (in_zeile - 1) * 8) / 2
		var f := Rect2(x0 + (i % je) * (kb + 8), oben + zeile * (kb + 14), kb, kb)
		_klassen.append(f)
		knopf("k%d" % i, f, _waehle.bind(i + 1))
	# Level: 10 x 2 im Querformat, 4 x 5 hochkant
	var spalten := 4 if hochkant else 10
	var zeilen := Level.JE_KLASSE / spalten
	var o2 := _klassen[Level.KLASSEN - 1].end.y + (56.0 if hochkant else 44.0)
	var hoch := g.y - r.w - 20 - o2
	var lb := minf((breit - (spalten - 1) * 12) / spalten, (hoch - (zeilen - 1) * 12) / zeilen / 1.08)
	var x0 := links + (breit - spalten * lb - (spalten - 1) * 12) / 2
	for j in Level.JE_KLASSE:
		var f := Rect2(x0 + (j % spalten) * (lb + 12), o2 + (j / spalten) * (lb * 1.08 + 12), lb, lb * 1.08)
		_level.append(f)
		knopf("l%d" % j, f, _starte.bind(j))

func _waehle(k: int) -> void:
	klasse = k
	Stand.lauf_klasse = k
	Stand.sichern()

func _starte(j: int) -> void:
	var nr := (klasse - 1) * Level.JE_KLASSE + j
	if Stand.offen(nr): main.zeige_wiese(nr)
	else: Klang.spiele("pfft", -6)

func _process(dt: float) -> void:
	zeit += dt
	queue_redraw()

func _draw() -> void:
	Mal.verlauf(self, Rect2(Vector2.ZERO, g), Color(.13, .5, .95), Color(.62, .88, 1))
	for i in 5: Mal.mitte(self, "wolke", Vector2(g.x * [.1, .34, .62, .86, .5][i] + sin(zeit * .2 + i) * 12, g.y * [.2, .5, .32, .62, .86][i]), [90, 60, 70, 100, 80][i], Color(1, 1, 1, .55))
	var m := male_knopf(self, "zurueck", Mal.CREME, 18)
	male_pfeil(self, m, 16, Mal.TINTE, true)
	male_ton(self)
	Mal.schreib(self, "Pidis laufen los", Vector2(g.x / 2, r.y + (70.0 if hochkant else 46.0)), 46 if hochkant else 44, Color.WHITE, 12)
	var alle := Stand.sterne_lauf()
	var sy := r.y + (132.0 if hochkant else 46.0)
	var sx := g.x / 2 if hochkant else g.x - r.z - 250
	Mal.mitte(self, "stern", Vector2(sx - 60, sy), 44)
	Mal.schreib(self, "%d von %d" % [alle, Level.ALLE.size() * 3], Vector2(sx + 30, sy), 24, Color.WHITE, 8)
	for i in Level.KLASSEN:
		var an := i + 1 == klasse
		var k := male_knopf(self, "k%d" % i, Mal.GELB if an else Mal.CREME, 18)
		var gr := _klassen[i].size.x
		Mal.schreib(self, str(i + 1), k + Vector2(0, -gr * .1), int(gr * .42), Mal.TINTE)
		# kleiner Balken: Wie viele der 60 Sterne dieser Klasse sind geholt?
		var teil := Stand.sterne_klasse(i + 1) / float(Level.JE_KLASSE * 3)
		draw_rect(Rect2(k + Vector2(-gr * .32, gr * .24), Vector2(gr * .64, 7)), Color(0, 0, 0, .16))
		draw_rect(Rect2(k + Vector2(-gr * .32, gr * .24), Vector2(gr * .64 * teil, 7)), Color(1, .6, .1))
	var titel_y := _klassen[Level.KLASSEN - 1].end.y + (28.0 if hochkant else 22.0)
	Mal.schreib(self, "Klasse %d" % klasse, Vector2(g.x / 2, titel_y), 28, Color.WHITE, 8)
	for j in Level.JE_KLASSE:
		var nr := (klasse - 1) * Level.JE_KLASSE + j
		var offen := Stand.offen(nr)
		var n := Stand.sterne(nr)
		var f := _level[j]
		var k := male_knopf(self, "l%d" % j, (Color(.75, 1, .7) if n == 3 else Color.WHITE) if offen else Color(.7, .78, .9), 20)
		var b := f.size.x
		if offen: Mal.schreib(self, str(j + 1), k + Vector2(0, -b * .14), int(b * .36), Mal.TINTE)
		else: Mal.mitte(self, "z_schloss", k + Vector2(0, -b * .1), b * .42)
		for i in 3: Mal.mitte(self, "stern" if i < n else "stern_leer", k + Vector2((i - 1) * b * .27, b * .3), b * .28, Color.WHITE if offen else Color(1, 1, 1, .4))
