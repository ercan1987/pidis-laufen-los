class_name Mal
## Zeichenhilfen für alle Bildschirme
const TINTE := Color(.12, .08, .13)
const ROT := Color(.93, .16, .18)
const GRUEN := Color(.27, .74, .2)
const BLAU := Color(.13, .45, .86)
const GELB := Color(1, .82, .18)
const CREME := Color(1, .97, .88)
static var titel: Font = preload("res://assets/schrift/titel.woff2")
static var text_: Font = preload("res://assets/schrift/text.woff2")
static var formel: Font = preload("res://assets/schrift/formel.ttf")     # für Wurzel, Hochzahlen, Integral
static var _bilder: Dictionary = {}

## Grundlage für alle Hilfen hier: So lässt sich ein ganzer Bereich größer oder verschoben malen
static var basis := Transform2D.IDENTITY

static func _setze(c: CanvasItem, m: Vector2, dreh: float, streck: Vector2) -> void:
	c.draw_set_transform_matrix(basis * Transform2D(dreh, streck, 0.0, m))

static func _zurueck(c: CanvasItem) -> void: c.draw_set_transform_matrix(basis)

static var _atlas: Texture2D
static var _orte: Dictionary = {}
## Probe der Knetwelt (Adresse mit ?knete=1): Was es dort schon gibt, kommt aus einem zweiten Atlas, der Rest wie bisher
## Messlatte (?knete=2, stil "k4"): gerenderte 3D-Modelle in vierfacher Auflösung aus einem dritten Atlas
static var stil := ""
static var _atlas_knete: Texture2D
static var _orte_knete: Dictionary = {}
static var _atlas_k4: Texture2D
static var _orte_k4: Dictionary = {}
## Jeder weitere Planet hat einen eigenen Bildsatz (atlas_p2_k4 und atlas_p2_k2), geladen erst, wenn man ihn betritt:
## So bleibt jedes Bild klein genug für Handys, und Planet 1 kostet keinen Speicher für Planet 2
static var _atlas_p: Texture2D
static var _orte_p: Dictionary = {}
static var _planet_p := -99                # Bildsatz welches Planeten geladen ist (0 ist die Probe)
static var kopf_k4: Dictionary = {}      # Kopfhöhe von Pidi je Bewegung und Bild, für den Turm auf dem Kopf
static var K4 := .25                     # so viel kleiner werden die gerenderten Bilder gezeichnet: vierfach .25, zweifach .5
static var bildsatz := 0                 # 0 = selbst wählen, 1 = zweifach (Handy), 2 = vierfach (großer Bildschirm). Adresse: ?bilder=1 oder 2

static func knetig() -> bool: return stil != ""

static func _lade_k4() -> void:
	if _atlas_k4: return
	# Zwei Bildsätze: vierfach für große, scharfe Bildschirme, zweifach für Handys (ein Viertel des Speichers, schneller da)
	var g := DisplayServer.window_get_size()
	var gross := maxi(g.x, g.y) >= 2200 and not (OS.has_feature("web_android") or OS.has_feature("web_ios"))
	# Der vierfache Satz ist ein sehr hohes Bild: nur nehmen, wenn die Grafikkarte so große Bilder kann
	if gross and OS.has_feature("web"):
		var grenze: Variant = JavaScriptBridge.eval("(()=>{const g=document.createElement('canvas').getContext('webgl2');return g?g.getParameter(g.MAX_TEXTURE_SIZE):0})()")
		if int(grenze) < 8192: gross = false
	if bildsatz > 0: gross = bildsatz == 2
	var satz := "atlas_k4" if gross else "atlas_k2"
	K4 = .25 if gross else .5
	_atlas_k4 = load("res://assets/bilder/%s.png" % satz)
	_orte_k4 = JSON.parse_string(FileAccess.get_file_as_string("res://assets/bilder/%s.json" % satz))
	kopf_k4 = JSON.parse_string(FileAccess.get_file_as_string("res://assets/bilder/pidi_k4.json"))

## Bildsatz des Planeten, der gerade gespielt wird (ab Planet 2; die Probe hat atlas_p0 mit den Bildern der Spielzeuge)
static func _lade_planet() -> void:
	if _planet_p == Daten.planet: return
	_planet_p = Daten.planet
	_atlas_p = null
	_orte_p = {}
	var satz := "res://assets/bilder/atlas_p%d_%s" % [Daten.planet, "k4" if K4 < .4 else "k2"]
	if Daten.planet == 1 or Daten.planet < 0 or not FileAccess.file_exists(satz + ".json"): return
	_atlas_p = load(satz + ".png")
	_orte_p = JSON.parse_string(FileAccess.get_file_as_string(satz + ".json"))

## Gibt es das Bild als gerendertes Modell?
static func ist_k4(n: String) -> bool:
	if stil != "k4": return false
	_lade_k4()
	if _orte_k4.has(n): return true
	_lade_planet()
	return _orte_p.has(n)

## Größe eines Bildes im Spiel
static func groesse(n: String) -> Vector2:
	var b := bild(n)
	return Vector2(b.get_width(), b.get_height()) * (K4 if ist_k4(n) else 1.0)

## Bild in seiner Spielgröße, linke obere Ecke auf "ort". Vierfache Bilder werden passend verkleinert
static func male(c: CanvasItem, n: String, ort: Vector2, farbe := Color.WHITE) -> void:
	c.draw_texture_rect(bild(n), Rect2(ort, groesse(n)), false, farbe)

static func _aus_atlas(atlas: Texture2D, o: Array) -> AtlasTexture:
	var a := AtlasTexture.new()
	a.atlas = atlas
	a.region = Rect2(o[0], o[1], o[2], o[3])
	a.margin = Rect2(o[4], o[5], o[6] - o[2], o[7] - o[3])
	a.filter_clip = true
	return a

## Fast alle Bilder liegen zugeschnitten in einem Atlas (tools/atlas.py), der Rest als einzelne Datei
## Gibt es dieses Bild in der Knetwelt? (Planet 2 fragt so, ob ein Gebäude schon ein eigenes Modell hat)
static func gibt(n: String) -> bool: return ist_k4(n)

static func bild(n: String) -> Texture2D:
	if _bilder.has(n): return _bilder[n]
	if stil == "k4":
		_lade_k4()
		if _orte_k4.has(n):
			_bilder[n] = _aus_atlas(_atlas_k4, _orte_k4[n])
			return _bilder[n]
		_lade_planet()
		if _orte_p.has(n):
			_bilder[n] = _aus_atlas(_atlas_p, _orte_p[n])
			return _bilder[n]
	if stil != "":
		if not _atlas_knete:
			_atlas_knete = load("res://assets/bilder/atlas_knete.png")
			_orte_knete = JSON.parse_string(FileAccess.get_file_as_string("res://assets/bilder/atlas_knete.json"))
		if _orte_knete.has(n):
			_bilder[n] = _aus_atlas(_atlas_knete, _orte_knete[n])
			return _bilder[n]
	if not _atlas:
		_atlas = load("res://assets/bilder/atlas.png")
		_orte = JSON.parse_string(FileAccess.get_file_as_string("res://assets/bilder/atlas.json"))
	if _orte.has(n):
		var o: Array = _orte[n]
		var a := AtlasTexture.new()
		a.atlas = _atlas
		a.region = Rect2(o[0], o[1], o[2], o[3])
		a.margin = Rect2(o[4], o[5], o[6] - o[2], o[7] - o[3])
		a.filter_clip = true
		_bilder[n] = a
	else: _bilder[n] = load("res://assets/bilder/%s.png" % n)
	return _bilder[n]

## Bild mit der Unterkante auf "fuss", hoehe in Pixeln
static func stell(c: CanvasItem, n: String, fuss: Vector2, hoehe: float, farbe := Color.WHITE, streck := Vector2.ONE, dreh := 0.0) -> void:
	var b := bild(n)
	var g := Vector2(hoehe * b.get_width() / b.get_height(), hoehe)
	_setze(c, fuss, dreh, streck)
	c.draw_texture_rect(b, Rect2(Vector2(-g.x / 2, -g.y), g), false, farbe)
	_zurueck(c)

## Bild um seine Mitte
static func mitte(c: CanvasItem, n: String, m: Vector2, hoehe: float, farbe := Color.WHITE, streck := Vector2.ONE, dreh := 0.0) -> void:
	var b := bild(n)
	var g := Vector2(hoehe * b.get_width() / b.get_height(), hoehe)
	_setze(c, m, dreh, streck)
	c.draw_texture_rect(b, Rect2(-g / 2, g), false, farbe)
	_zurueck(c)

## Kreis als Bild: viele davon kosten nur einen Zeichenaufruf
static func punkt(c: CanvasItem, m: Vector2, radius: float, farbe: Color) -> void:
	c.draw_texture_rect(bild("punkt"), Rect2(m - Vector2.ONE * radius * 1.016, Vector2.ONE * radius * 2.032), false, farbe)

static var _weich: Texture2D
## Weicher runder Fleck, in der Mitte dicht und zum Rand hin durchsichtig: für große Schatten ohne harte Kante
static func weich() -> Texture2D:
	if not _weich:
		var g := Gradient.new()
		g.offsets = PackedFloat32Array([0.0, .45, 1.0])
		g.colors = PackedColorArray([Color.WHITE, Color(1, 1, 1, .7), Color(1, 1, 1, 0)])
		var t := GradientTexture2D.new()
		t.gradient = g
		t.fill = GradientTexture2D.FILL_RADIAL
		t.fill_from = Vector2(.5, .5)
		t.fill_to = Vector2(1, .5)
		t.width = 64
		t.height = 64
		_weich = t
	return _weich

static func schatten(c: CanvasItem, m: Vector2, breit: float, staerke := .22) -> void:
	_setze(c, m, 0, Vector2(1, .38))
	Mal.punkt(c, Vector2.ZERO, breit / 2, Color(.05, .12, .02, staerke))
	_zurueck(c)

static func schreib(c: CanvasItem, t: String, m: Vector2, groesse: int, farbe := Color.WHITE, rand := 0, schrift: Font = null, skal := 1.0) -> void:
	var f := schrift if schrift else titel
	var b := f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, groesse).x
	var p := Vector2(-b / 2, (f.get_ascent(groesse) - f.get_descent(groesse)) * .5)
	_setze(c, m, 0, Vector2.ONE * skal)
	if rand > 0: c.draw_string_outline(f, p, t, HORIZONTAL_ALIGNMENT_LEFT, -1, groesse, rand, TINTE)
	c.draw_string(f, p, t, HORIZONTAL_ALIGNMENT_LEFT, -1, groesse, farbe)
	_zurueck(c)

static func breite(t: String, groesse: int, schrift: Font = null) -> float:
	return (schrift if schrift else titel).get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, groesse).x

static var _kaesten: Dictionary = {}

static func _box(rund: int, farbe: Color, rand: int) -> StyleBoxFlat:
	var k := "%d|%d|%s" % [rund, rand, farbe.to_html()]
	if not _kaesten.has(k):
		var s := StyleBoxFlat.new()
		s.set_corner_radius_all(rund)
		s.anti_aliasing_size = 1.2
		s.bg_color = farbe
		s.border_color = TINTE
		s.set_border_width_all(rand)
		_kaesten[k] = s
	return _kaesten[k]

## Knetwelt: Schild oder Knopf aus Knete. Kein Tintenrand, dafür eine dunklere Kante unten (die Dicke), ein weicher Schatten und Glanz oben
static func _box_knete(rund: int, farbe: Color, tiefe: int) -> StyleBoxFlat:
	var k := "k%d|%d|%s" % [rund, tiefe, farbe.to_html()]
	if not _kaesten.has(k):
		var s := StyleBoxFlat.new()
		s.set_corner_radius_all(rund)
		s.anti_aliasing_size = 1.2
		s.bg_color = farbe
		s.border_color = Color(farbe.r * .84, farbe.g * .76, farbe.b * .66, farbe.a)
		s.set_border_width_all(2)
		s.border_width_bottom = 2 + int(tiefe * .7)
		s.shadow_color = Color(.24, .14, .05, .3 * farbe.a)
		s.shadow_size = 3 + tiefe
		s.shadow_offset = Vector2(0, 1 + tiefe * .5)
		_kaesten[k] = s
	return _kaesten[k]

static func kasten(c: CanvasItem, r: Rect2, farbe: Color, rund := 22, rand := 5, tiefe := 6) -> void:
	if stil == "k4":
		c.draw_style_box(_box_knete(rund, farbe, tiefe), r)
		if r.size.y > 34: c.draw_style_box(_box(maxi(2, rund - 6), Color(1, 1, 1, .32 * farbe.a), 0), Rect2(r.position + Vector2(rund * .5 + 3, 5), Vector2(r.size.x - rund - 6, minf(9, r.size.y * .12))))
		return
	if tiefe > 0: c.draw_style_box(_box(rund, TINTE, 0), Rect2(r.position + Vector2(0, tiefe), r.size))
	c.draw_style_box(_box(rund, farbe, rand), r)
	# Glanzkante
	if r.size.y > 40: c.draw_style_box(_box(maxi(2, rund - rand - 3), Color(1, 1, 1, .2), 0), Rect2(r.position + Vector2(rand + 4, rand + 3), Vector2(r.size.x - 2 * rand - 8, minf(12, r.size.y * .16))))

## Stücke als Reihe: "hat" davon voll, der Rest blass. Nach 5 eine Lücke, nach 10 eine neue Zeile. o = links oben
static func stuecke(c: CanvasItem, o: Vector2, ding: String, soll: int, hat: int, gr: float) -> void:
	var b := bild("d_" + ding)
	for i in soll:
		var s := i % 10
		var p := o + Vector2(s * gr + (gr * .4 if s >= 5 else 0.0), floorf(i / 10.0) * gr * 1.08)
		c.draw_texture_rect(b, Rect2(p, Vector2.ONE * gr), false, Color.WHITE if i < hat else Color(1, 1, 1, .28))

static func stuecke_gr(soll: int, gr: float) -> Vector2:
	return Vector2(mini(soll, 10) * gr + (gr * .4 if soll > 5 else 0.0), ceilf(soll / 10.0) * gr * 1.08)

## Zehnerkiste: 2 Reihen mit 5 Fächern, gefüllt in der Reihenfolge der Dinge. m = Mitte, z = Fachgröße
static func kiste(c: CanvasItem, m: Vector2, inhalt: Dictionary, z: float) -> void:
	var gr := Vector2(5 * z + 6, 2 * z + 6)
	var o := m - gr / 2
	if stil == "k4":
		# Knetwelt: Holzkiste mit runden Ecken, Fächer als helle Mulden
		c.draw_style_box(_box(int(z * .32) + 3, Color(.62, .42, .24), 0), Rect2(o - Vector2(3, 3), gr + Vector2(6, 7)))
		c.draw_style_box(_box(int(z * .3) + 2, Color(.78, .57, .34), 0), Rect2(o - Vector2(1, 1), gr + Vector2(2, 2)))
		for i in 10: c.draw_style_box(_box(int(z * .22) + 1, Color(.95, .82, .6), 0), Rect2(o + Vector2(3.8 + (i % 5) * z, 3.8 + floorf(i / 5.0) * z), Vector2.ONE * (z - 1.6)))
	else:
		c.draw_rect(Rect2(o - Vector2(2, 2), gr + Vector2(4, 4)), TINTE)
		c.draw_rect(Rect2(o, gr), Color(.74, .52, .3))
		for i in 10: c.draw_rect(Rect2(o + Vector2(3.6 + (i % 5) * z, 3.6 + floorf(i / 5.0) * z), Vector2.ONE * (z - 1.2)), Color(.93, .78, .55))
	var i := 0
	for d in Daten.DINGE:
		for k in int(inhalt.get(d, 0)):
			if i >= 10: return
			c.draw_texture_rect(bild("d_" + d), Rect2(o + Vector2(3 + (i % 5) * z, 3 + floorf(i / 5.0) * z), Vector2.ONE * z), false)
			i += 1

## Fortschritt als runder Balken
static func balken(c: CanvasItem, r: Rect2, anteil: float, farbe: Color) -> void:
	var rund := int(r.size.y / 2)
	c.draw_style_box(_box(rund, Color(.86, .78, .62), 0), r)
	if anteil > 0: c.draw_style_box(_box(rund, farbe, 0), Rect2(r.position, Vector2(maxf(r.size.y, r.size.x * clampf(anteil, 0, 1)), r.size.y)))

## Runde Fläche ohne Rand (Bildfeld auf einer Karte, kleine Marke)
static func flaeche(c: CanvasItem, r: Rect2, farbe: Color, rund: int) -> void:
	c.draw_style_box(_box(rund, farbe, 0), r)

static func schild(c: CanvasItem, t: String, m: Vector2, groesse := 34, farbe := CREME, schrift: Font = null) -> void:
	var b := maxf(breite(t, groesse, schrift) + 26, groesse * 1.7)
	kasten(c, Rect2(m - Vector2(b / 2, groesse * .72), Vector2(b, groesse * 1.44)), farbe, 14, 4, 4)
	schreib(c, t, m, groesse, TINTE, 0, schrift)

# ---------- Minispiel: Maschinen mit Aufschrift ----------
static func farbe_teil(teil: String) -> Color:
	if teil.begins_with("+"): return Color(1, .84, .5)
	if teil.begins_with("x"): return Color(.62, .87, 1)
	if teil.begins_with("-"): return Color(1, .72, .66)
	return Color(.86, .8, 1)

static func schrift_teil(teil: String) -> Font: return titel if Level.schlicht(teil) else formel

## Breite des Schilds einer Maschine bei dieser Schriftgröße
static func teilbreite(teil: String, groesse: int) -> float:
	return maxf(breite(Level.schoen(teil), groesse, schrift_teil(teil)) + 26, groesse * 1.7)

## Schild mit der Aufschrift einer Maschine, höchstens so breit wie "platz"
static func teilschild(c: CanvasItem, teil: String, m: Vector2, groesse: int, platz := 9999.0) -> void:
	var gr := groesse
	while gr > 14 and teilbreite(teil, gr) > platz: gr -= 2
	schild(c, Level.schoen(teil), m, gr, farbe_teil(teil), schrift_teil(teil))

static func verlauf(c: CanvasItem, f: Rect2, a: Color, b: Color) -> void:
	c.draw_polygon(PackedVector2Array([f.position, f.position + Vector2(f.size.x, 0), f.end, f.position + Vector2(0, f.size.y)]), PackedColorArray([a, a, b, b]))

static func baum(c: CanvasItem, p: Vector2, h: float) -> void:
	schatten(c, p + Vector2(h * .06, -h * .04), h * .55)
	stell(c, "baum", p, h)

static func rakete(c: CanvasItem, m: Vector2, hoehe: float, dreh: float, streck: Vector2, feuer: float, t: float) -> void:
	if feuer > 0:
		for i in 3:
			var l := hoehe * (.55 - i * .13) * feuer * (1 + .16 * sin(t * 47 + i * 2))
			var b := hoehe * (.17 - i * .045)
			var p := PackedVector2Array()
			for k in 13:
				var x := k / 12.0
				p.append((Vector2(lerpf(-b, b, x), sin(x * PI) ** .7 * l + hoehe * .3)).rotated(dreh) + m)
			c.draw_colored_polygon(p, [Color(1, .42, .1), Color(1, .75, .15), Color(1, .97, .75)][i])
	mitte(c, "rakete", m, hoehe, Color.WHITE, streck, dreh)
