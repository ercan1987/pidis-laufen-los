class_name Spielzeug
extends Schirm
## Ein Gebäude zum Anfassen (Probe des neuen Spielprinzips): liegt als eigenes Bild über der Insel.
## Die Insel reicht Finger und Maus hierher durch. Die Regeln stehen in probe.gd, hier ist nur Bild und Griff.
var insel: Insel
var probe: Probe
var blende := 0.0                       # 0 zu, 1 offen
var schluss := false                    # schließt gerade
var fluege: Array[Dictionary] = []      # fliegende Teile: {bild, von, nach, t, dauer, hoch, gr, gr2, dann}
var funken: Array[Dictionary] = []      # {pos, v, t, farbe, gr}
var still := 0.0                        # Sekunden ohne Griff (für den Wink von Tüftel)
var danach := Callable()                # was die Insel tut, wenn das Spielzeug zu ist

func _ready() -> void:
	z_index = 3
	modulate.a = 0

func _process(dt: float) -> void:
	dt = minf(dt, .1)
	zeit += dt
	still += dt
	blende = move_toward(blende, 0.0 if schluss else 1.0, dt * 4.5)
	modulate.a = smoothstep(0, 1, blende)
	if schluss and blende <= 0:
		insel.spiel_zu(self)
		return
	knoepfe.clear()
	knopf("zu", Rect2(g.x - r.z - 86, r.y + 14, 70, 66), schliesse)
	schritt(dt)
	for f in fluege:
		f.t = float(f.t) + dt
		if float(f.t) >= float(f.dauer) and (f.dann as Callable).is_valid(): (f.dann as Callable).call()
	fluege = fluege.filter(func(f: Dictionary) -> bool: return float(f.t) < float(f.dauer))
	for f in funken:
		f.t = float(f.t) + dt
		f.v = (f.v as Vector2) + Vector2(0, 520) * dt
		f.pos = (f.pos as Vector2) + (f.v as Vector2) * dt
	funken = funken.filter(func(f: Dictionary) -> bool: return float(f.t) < 1.1)
	queue_redraw()

## Regeln und Bewegung des Spielzeugs, einmal je Bild
func schritt(_dt: float) -> void: pass
## Was beim Schließen zurückgeht (angefangener Tisch)
func beim_schliessen() -> void: pass

func schliesse() -> void:
	if schluss: return
	schluss = true
	beim_schliessen()

func gedrueckt(p: Vector2) -> void:
	still = 0
	if not schluss: super(p)

## Ein Teil fliegt im Bogen von a nach b. verzug: startet so viele Sekunden später
func flieg(bild: String, von: Vector2, nach: Vector2, dauer: float, hoch: float, gr: float, dann := Callable(), verzug := 0.0, gr2 := -1.0) -> void:
	fluege.append({bild = bild, von = von, nach = nach, t = -verzug, dauer = dauer, hoch = hoch, gr = gr, gr2 = gr if gr2 < 0 else gr2, dann = dann})

func funke(m: Vector2, n := 8, farbe := Mal.GELB) -> void:
	for i in n:
		var a := randf() * TAU
		funken.append({pos = m, v = Vector2(cos(a), sin(a) - .9) * randf_range(120, 300), t = randf() * .2, farbe = farbe if i % 3 else Color.WHITE, gr = randf_range(7, 14)})

func male_fluege() -> void:
	for f in fluege:
		var t := float(f.t)
		if t < 0: continue
		var k := clampf(t / float(f.dauer), 0, 1)
		var ort := (f.von as Vector2).lerp(f.nach, ease(k, -1.6)) - Vector2(0, float(f.hoch) * 4 * k * (1 - k))
		Mal.mitte(self, str(f.bild), ort, lerpf(float(f.gr), float(f.gr2), k))
	for f in funken:
		var t := float(f.t)
		Spielbild.stern(self, f.pos, float(f.gr) * (1 - t / 1.1), Color(f.farbe as Color, 1 - smoothstep(.6, 1.1, t)), t * 5)

## Himmel und Wiese hinter dem Spielzeug
func male_grund(himmel_oben: Color, himmel_unten: Color, boden: float, wiese := Color(.5, .78, .36)) -> void:
	Mal.verlauf(self, Rect2(Vector2.ZERO, g), himmel_oben, himmel_unten)
	var y := g.y * boden
	draw_set_transform(Vector2(g.x * .5, y + 760), 0, Vector2(1.5, 1))
	draw_circle(Vector2.ZERO, 800, wiese.darkened(.08))
	draw_set_transform(Vector2(g.x * .16, y + 705), 0, Vector2(1.3, 1))
	draw_circle(Vector2.ZERO, 720, wiese)
	draw_set_transform(Vector2(g.x * .9, y + 730), 0, Vector2(1.2, 1))
	draw_circle(Vector2.ZERO, 720, wiese.lightened(.06))
	draw_set_transform(Vector2.ZERO)

## Knopf zum Schließen und der Vorrat an Äpfeln, auf jedem Spielzeug gleich
func male_rahmen(vorrat := true) -> void:
	var m := male_knopf(self, "zu", Mal.CREME, 22)
	for v: Vector2 in [Vector2(1, 1), Vector2(1, -1)]: draw_line(m - v * 13, m + v * 13, Mal.TINTE, 7, true)
	if vorrat: male_vorrat(insel.dorf.vorrat("apfel"))

var _vorrat_alt := -1
var _vorrat_hupf := 0.0
func male_vorrat(n: int) -> void:
	if _vorrat_alt >= 0 and n != _vorrat_alt: _vorrat_hupf = zeit
	_vorrat_alt = n
	var t := str(n)
	var b := 84.0 + Mal.breite(t, 34)
	var f := Rect2(r.x + 16, r.y + 16, b, 62)
	var hupf := maxf(0, 1 - (zeit - _vorrat_hupf) * 3) * 8 if _vorrat_hupf > 0 else 0.0
	Mal.kasten(self, f, Mal.CREME, 26, 4, 5)
	Spielbild.apfel(self, f.position + Vector2(36, 30 - hupf), 44)
	Mal.schreib(self, t, f.position + Vector2(62 + Mal.breite(t, 34) / 2, 31 - hupf), 34, Mal.TINTE)

## Zettel, der kurz zeigt, was gerade getan wurde (Pidi-Schrift), mit einem kleinen Hüpfer beim Erscheinen
func male_zettel(s: Dictionary, m: Vector2, seit: float, k := 1.3) -> void:
	if seit < 0 or s.is_empty(): return
	var auf := minf(1, seit * 5)
	Spielbild.zettel(self, s, m + Vector2(0, (1 - ease(auf, .4)) * 30), k * (.7 + .3 * ease(auf, .4)), auf)

## Gelber Pfeil, der hüpfend auf eine Stelle zeigt: Tipp hier!
func male_zeiger(auf: Vector2) -> void:
	var q := auf + Vector2(0, -14 - absf(sin(zeit * 4)) * 16)
	draw_colored_polygon(PackedVector2Array([q + Vector2(-26, -40), q + Vector2(26, -40), q]), Mal.TINTE)
	draw_colored_polygon(PackedVector2Array([q + Vector2(-17, -35), q + Vector2(17, -35), q + Vector2(0, -9)]), Mal.GELB)

## Sprechblase mit kurzem Satz, Spitze nach unten auf "auf"
func male_blase(t: String, auf: Vector2, gr := 24, bild := "") -> void:
	var b := Mal.breite(t, gr, Mal.text_) + 40 + (gr * 1.7 if bild != "" else 0.0)
	var f := Rect2(clampf(auf.x - b / 2, r.x + 10, g.x - r.z - b - 10), auf.y - gr * 2.2 - 18, b, gr * 2.2)
	Mal.kasten(self, f, Mal.CREME, int(gr * .9), 4, 4)
	draw_colored_polygon(PackedVector2Array([Vector2(auf.x - 12, f.end.y - 3), Vector2(auf.x + 12, f.end.y - 3), auf]), Mal.CREME)
	var x := f.position.x + 20
	if bild != "":
		Mal.mitte(self, bild, Vector2(x + gr * .7, f.get_center().y), gr * 1.5)
		x += gr * 1.7
	Mal.schreib(self, t, Vector2(x + Mal.breite(t, gr, Mal.text_) / 2, f.get_center().y), gr, Mal.TINTE, 0, Mal.text_)
