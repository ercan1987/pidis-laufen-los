class_name Spielbild
extends RefCounted
## Malhilfen für die Probe des neuen Spielprinzips: Teile der Spielzeuge im festen Maßstab, Pidi als Figur, Zettel in Pidi-Schrift.
## Die Bilder s_… kommen aus tools/blender/spiel3d.py und liegen in beiden Bildsätzen (atlas_p0_k4, atlas_p0_k2) in voller Größe.

const PPU := 480.0      # Bildpunkte je Einheit des Modells in den Bildern s_…
const GRUPPE: Array[Color] = [Color(.9, .16, .14), Color(1, .74, .1), Color(.3, .72, .26), Color(.2, .56, .95), Color(.7, .42, .9), Color(1, .5, .7)]

## Teil eines Spielzeugs um seine Mitte. e = Punkte im Spiel je Einheit des Modells
static func teil(c: CanvasItem, n: String, m: Vector2, e: float, dreh := 0.0, farbe := Color.WHITE, streck := Vector2.ONE) -> void:
	var b := Mal.bild(n)
	var gr := Vector2(b.get_width(), b.get_height()) * e / PPU
	c.draw_set_transform(m, dreh, streck)
	c.draw_texture_rect(b, Rect2(-gr / 2, gr), false, farbe)
	c.draw_set_transform(Vector2.ZERO)

static func apfel(c: CanvasItem, m: Vector2, gr: float, farbe := Color.WHITE) -> void:
	c.draw_texture_rect(Mal.bild("d_apfel"), Rect2(m - Vector2.ONE * gr / 2, Vector2.ONE * gr), false, farbe)

## Pidi von vorn als Figur: Körper, zwei freie Hände, Schatten. fuss = wo er steht, k = Größe (1 = etwa 80 hoch)
## art: "" blinzelt von selbst, sonst l, r, hoch, zu1. huepf 0 bis 1: wie doll er hüpft. arme: 0 unten, 1 jubelnd oben
static func pidi(c: CanvasItem, fuss: Vector2, k: float, ton: Color, t: float, art := "", huepf := 0.0, schatten := true, arme := 0.0) -> void:
	if not Mal.ist_k4("pidi_v") or Mal.kopf_k4.is_empty():
		Mal.stell(c, "pidi", fuss, 60 * k, ton)
		return
	var m: Dictionary = Mal.kopf_k4
	var feld := Rect2(-Vector2(m.stand[0], m.stand[1]), Vector2(m.bild[0], m.bild[1]))
	var f := Insel.pidi_form(t, huepf, false)
	var f2 := Insel.pidi_form(t - .085, huepf, false)
	var sprung := float(f[0]) * 15.0 * huepf * k
	var nach := float(f2[0]) * 15.0 * huepf * 1.25 * k
	var s := float(f[1])
	var n := "pidi_v"
	if art != "": n = "pidi_v_" + art
	else:
		var tb := fposmod(t, 3.3)
		if tb < .05 or (tb >= .11 and tb < .16): n = "pidi_v_zu1"
		elif tb < .11: n = "pidi_v_zu2"
	if schatten:
		c.draw_set_transform(fuss + Vector2(sprung * .55, -sprung * .2), 0, Vector2.ONE * k * (1.0 - .2 * float(f[0]) * huepf))
		c.draw_texture_rect(Mal.bild("pidi_schatten"), feld, false, Color(1, 1, 1, 1.0 - .35 * float(f[0]) * huepf))
	var hand := Mal.bild("pidi_hand_v")
	var hg := float(m.hand)
	var schweb := sin(t * 2.3) * 1.3 * (1.0 - huepf)
	var kopf := float(m.kopf) * s
	var nah := Vector2(m.nah[0], m.nah[1] + schweb).lerp(Vector2(-20, -kopf - 2 + sin(t * 9.0) * 3), arme)
	var fern := Vector2(m.fern[0], m.fern[1] - schweb).lerp(Vector2(21, -kopf - 4 - sin(t * 9.0) * 3), arme)
	c.draw_set_transform(fuss + fern * k - Vector2(0, nach), 0, Vector2.ONE * k * .92)
	c.draw_texture_rect(hand, Rect2(-hg / 2, -hg / 2, hg, hg), false, ton)
	c.draw_set_transform(fuss - Vector2(0, sprung), float(f[2]), Vector2(1.0 / sqrt(s), s) * k)
	c.draw_texture_rect(Mal.bild(n), feld, false, ton)
	c.draw_set_transform(fuss + nah * k - Vector2(0, nach), 0, Vector2.ONE * k)
	c.draw_texture_rect(hand, Rect2(-hg / 2, -hg / 2, hg, hg), false, ton)
	c.draw_set_transform(Vector2.ZERO)

## Nur der Kopf als Marke, um seine Mitte (für Wunsch-Chips und Listen)
static func kopf(c: CanvasItem, m: Vector2, hoehe: float, ton: Color) -> void:
	if Mal.ist_k4("pidi_v"):
		# Das Bild hat Rand für die Bewegungen: Der Körper füllt gut die Hälfte und sitzt unterhalb der Bildmitte
		var h := hoehe / .586
		Mal.mitte(c, "pidi_v", m - Vector2(0, h * .121), h, ton)
	else: Mal.mitte(c, "pidi", m, hoehe, ton)

## Zehnerkorb im Kleinen, die Teile in Farben: so sieht man 5 + 3 + 2 auf einen Blick. o = links oben, z = Größe eines Fachs
static func zehner(c: CanvasItem, o: Vector2, z: float, teile: Array) -> void:
	Mal.flaeche(c, Rect2(o - Vector2(4, 4), Vector2(5 * z + 8, 2 * z + 8)), Color(.74, .54, .3), int(z * .3) + 3)
	var i := 0
	var nr := 0
	for t: int in teile:
		for k in t:
			if i >= 10: break
			Mal.punkt(c, o + Vector2((i % 5 + .5) * z, (floorf(i / 5.0) + .5) * z), z * .4, GRUPPE[nr % GRUPPE.size()])
			i += 1
		nr += 1
	while i < 10:
		Mal.punkt(c, o + Vector2((i % 5 + .5) * z, (floorf(i / 5.0) + .5) * z), z * .4, Color(.6, .42, .22))
		i += 1

## Teile als Punktgruppen in einer Reihe: ●●●●● ●● (für die Seiten von Wippe und Tisch)
static func gruppen(c: CanvasItem, m: Vector2, z: float, teile: Array) -> void:
	var breit := 0.0
	for t: int in teile: breit += minf(t, 5) * z + z * .6
	breit -= z * .6
	var x := m.x - breit / 2
	var nr := 0
	for t: int in teile:
		var je := mini(t, 5)
		var zeilen := ceili(t / 5.0)
		for k in t: Mal.punkt(c, Vector2(x + (k % 5 + .5) * z, m.y + (floorf(k / 5.0) - (zeilen - 1) / 2.0) * z), z * .4, GRUPPE[nr % GRUPPE.size()])
		x += je * z + z * .6
		nr += 1

## Zettel aus dem Notizbuch: Bild oben, darunter die Pidi-Schrift. m = Mitte, k = Größe (1 = 190 breit)
static func zettel(c: CanvasItem, s: Dictionary, m: Vector2, k := 1.0, alpha := 1.0) -> void:
	var gr := Vector2(190, 128) * k
	var f := Rect2(m - gr / 2, gr)
	Mal.flaeche(c, Rect2(f.position + Vector2(3, 5) * k, f.size), Color(.3, .2, .1, .22 * alpha), int(12 * k))
	Mal.flaeche(c, f, Color(1, .98, .9, alpha), int(12 * k))
	for i in 5: Mal.punkt(c, f.position + Vector2(13 * k, (16 + i * 24) * k), 4 * k, Color(.72, .74, .8, alpha))      # Löcher für die Ringe
	var teile: Array = s.teile
	if str(s.art) == "korb": zehner(c, m + Vector2(-5 * 17 * k / 2 + 6 * k, -46 * k), 17 * k, teile)
	else:
		# so groß, dass alle Gruppen nebeneinander auf den Zettel passen
		var einheiten := -.6
		for t: int in teile: einheiten += mini(t, 5) + .6
		gruppen(c, m + Vector2(6 * k, -26 * k), minf(15.0 * k, (gr.x - 44 * k) / maxf(1, einheiten)), teile)
	# Die Schrift: lange Rechnungen in zwei Zeilen, getrennt vor einem Plus
	var zeilen: Array[String] = [Probe.schrift(s)]
	var platz := gr.x - 34 * k
	if Mal.breite(zeilen[0], int(19 * k)) > platz:
		var stuecke := zeilen[0].split(" + ")
		var halb := ceili(stuecke.size() / 2.0)
		zeilen = [" + ".join(stuecke.slice(0, halb)), "+ " + " + ".join(stuecke.slice(halb))]
	var gross := int(27 * k) if zeilen.size() == 1 else int(21 * k)
	for z in zeilen:
		while gross > 9 and Mal.breite(z, gross) > platz: gross -= 1
	for i in zeilen.size(): Mal.schreib(c, zeilen[i], m + Vector2(6 * k, (34 + (i - (zeilen.size() - 1) / 2.0) * 25) * k), gross, Color(Mal.TINTE, alpha))

## Stern mit fünf Zacken (ohne Bild, für Funken und Wertungen)
static func stern(c: CanvasItem, m: Vector2, r: float, farbe: Color, dreh := 0.0) -> void:
	if r < 1.0: return
	var p := PackedVector2Array()
	for i in 10: p.append(m + Vector2.UP.rotated(dreh + i * PI / 5) * (r if i % 2 == 0 else r * .46))
	c.draw_colored_polygon(p, farbe)

## Herz mit Zahl, um die Mitte
static func herz(c: CanvasItem, m: Vector2, gr: float, alpha := 1.0) -> void:
	Mal.mitte(c, "z_herz", m, gr, Color(1, 1, 1, alpha))

## Bild für einen Wunsch, etwa so groß wie gr. Gebäude und Wolke haben viel Rand um sich: Die werden passend vergrößert
static func zeichen(c: CanvasItem, n: String, m: Vector2, gr: float) -> void:
	if n.begins_with("b_") or n.begins_with("k_"): Mal.mitte(c, n, m - Vector2(0, gr * .1), gr * 1.75)
	elif n == "wolke": Mal.mitte(c, n, m, gr * .56)
	elif n.begins_with("s_korb"): Mal.mitte(c, n, m, gr * .6)
	else: Mal.mitte(c, n, m, gr)
