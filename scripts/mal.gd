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
static var _bilder: Dictionary = {}

static func bild(n: String) -> Texture2D:
	if not _bilder.has(n): _bilder[n] = load("res://assets/bilder/%s.png" % n)
	return _bilder[n]

## Bild mit der Unterkante auf "fuss", hoehe in Pixeln
static func stell(c: CanvasItem, n: String, fuss: Vector2, hoehe: float, farbe := Color.WHITE, streck := Vector2.ONE, dreh := 0.0) -> void:
	var b := bild(n)
	var g := Vector2(hoehe * b.get_width() / b.get_height(), hoehe)
	c.draw_set_transform(fuss, dreh, streck)
	c.draw_texture_rect(b, Rect2(Vector2(-g.x / 2, -g.y), g), false, farbe)
	c.draw_set_transform(Vector2.ZERO)

## Bild um seine Mitte
static func mitte(c: CanvasItem, n: String, m: Vector2, hoehe: float, farbe := Color.WHITE, streck := Vector2.ONE, dreh := 0.0) -> void:
	var b := bild(n)
	var g := Vector2(hoehe * b.get_width() / b.get_height(), hoehe)
	c.draw_set_transform(m, dreh, streck)
	c.draw_texture_rect(b, Rect2(-g / 2, g), false, farbe)
	c.draw_set_transform(Vector2.ZERO)

## Kreis als Bild: viele davon kosten nur einen Zeichenaufruf
static func punkt(c: CanvasItem, m: Vector2, radius: float, farbe: Color) -> void:
	c.draw_texture_rect(bild("punkt"), Rect2(m - Vector2.ONE * radius * 1.016, Vector2.ONE * radius * 2.032), false, farbe)

static func schatten(c: CanvasItem, m: Vector2, breit: float, staerke := .22) -> void:
	c.draw_set_transform(m, 0, Vector2(1, .38))
	Mal.punkt(c, Vector2.ZERO, breit / 2, Color(.05, .12, .02, staerke))
	c.draw_set_transform(Vector2.ZERO)

static func schreib(c: CanvasItem, t: String, m: Vector2, groesse: int, farbe := Color.WHITE, rand := 0, schrift: Font = null, skal := 1.0) -> void:
	var f := schrift if schrift else titel
	var b := f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, groesse).x
	var p := Vector2(-b / 2, (f.get_ascent(groesse) - f.get_descent(groesse)) * .5)
	c.draw_set_transform(m, 0, Vector2.ONE * skal)
	if rand > 0: c.draw_string_outline(f, p, t, HORIZONTAL_ALIGNMENT_LEFT, -1, groesse, rand, TINTE)
	c.draw_string(f, p, t, HORIZONTAL_ALIGNMENT_LEFT, -1, groesse, farbe)
	c.draw_set_transform(Vector2.ZERO)

static func breite(t: String, groesse: int, schrift: Font = null) -> float:
	return (schrift if schrift else titel).get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, groesse).x

static func kasten(c: CanvasItem, r: Rect2, farbe: Color, rund := 22, rand := 5, tiefe := 6) -> void:
	var s := StyleBoxFlat.new()
	s.set_corner_radius_all(rund)
	s.anti_aliasing_size = 1.2
	if tiefe > 0:
		s.bg_color = TINTE
		c.draw_style_box(s, Rect2(r.position + Vector2(0, tiefe), r.size))
	s.bg_color = farbe
	s.border_color = TINTE
	s.set_border_width_all(rand)
	c.draw_style_box(s, r)
	# Glanzkante
	var g := StyleBoxFlat.new()
	g.set_corner_radius_all(maxi(2, rund - rand - 3))
	g.bg_color = Color(1, 1, 1, .2)
	c.draw_style_box(g, Rect2(r.position + Vector2(rand + 4, rand + 3), Vector2(r.size.x - 2 * rand - 8, minf(12, r.size.y * .16))))

static func schild(c: CanvasItem, t: String, m: Vector2, groesse := 34, farbe := CREME) -> void:
	var b := maxf(breite(t, groesse) + 26, groesse * 1.7)
	kasten(c, Rect2(m - Vector2(b / 2, groesse * .72), Vector2(b, groesse * 1.44)), farbe, 14, 4, 4)
	schreib(c, t, m, groesse, TINTE)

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

static func farbe_teil(teil: String) -> Color:
	return Color(1, .84, .5) if teil.begins_with("+") else Color(.62, .87, 1) if teil.begins_with("x") else Color(1, .72, .66)
