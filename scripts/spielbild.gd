class_name Spielbild
extends RefCounted
## Malhilfen für die Probe des neuen Spielprinzips: Teile der Spielzeuge im festen Maßstab, Pidi als Figur, Zettel in Pidi-Schrift.
## Die Bilder s_… kommen aus tools/blender/spiel3d.py und liegen in beiden Bildsätzen (atlas_p0_k4, atlas_p0_k2) in voller Größe.

const PPU := 480.0      # Bildpunkte je Einheit des Modells in den Bildern s_…
const BLUMEN: Array[Color] = [Color(.9, .2, .18), Color(1, .78, .12), Color(.3, .52, .95), Color(1, .97, .93)]      # rot, gelb, blau, weiß: wie die Bilder s_blume0 bis 3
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
	var art := str(s.art)
	if art == "korb": zehner(c, m + Vector2(-5 * 17 * k / 2 + 6 * k, -46 * k), 17 * k, teile)
	elif art == "muster":
		# die Blumen als Punkte in ihren Farben
		var z := minf(22.0 * k, (gr.x - 40 * k) / teile.size())
		for i in teile.size():
			Mal.punkt(c, m + Vector2(6 * k + (i - (teile.size() - 1) / 2.0) * z, 0), z * .46, Color(.4, .3, .2, alpha))
			Mal.punkt(c, m + Vector2(6 * k + (i - (teile.size() - 1) / 2.0) * z, 0), z * .4, Color(BLUMEN[int(teile[i]) % 4], alpha))
	elif art == "weg":
		var z := minf(30.0 * k, (gr.x - 40 * k) / teile.size())
		for i in teile.size(): pfeil(c, m + Vector2(6 * k + (i - (teile.size() - 1) / 2.0) * z, 0), z * .36, int(teile[i]), Color(GRUPPE[int(teile[i]) % 4 + 2], alpha))
	elif art == "bruecke":
		# die Bretter als Stücke eines Balkens
		var z := minf(13.0 * k, (gr.x - 44 * k) / maxf(1, float(s.summe)))
		var x := m.x + 6 * k - float(s.summe) * z / 2
		for i in teile.size():
			Mal.flaeche(c, Rect2(x + 1, m.y - 36 * k, int(teile[i]) * z - 2, 18 * k), Color(GRUPPE[i % GRUPPE.size()], alpha), int(5 * k))
			x += int(teile[i]) * z
	elif art == "reihe" or art == "folge":
		# Säulen: so sieht man die Treppe
		var z := minf(24.0 * k, (gr.x - 44 * k) / teile.size())
		var hoch := 1
		for t: int in teile: hoch = maxi(hoch, t)
		for i in teile.size():
			var h := maxf(4, 44.0 * k * int(teile[i]) / hoch)
			Mal.flaeche(c, Rect2(m.x + 6 * k + (i - teile.size() / 2.0) * z + 2, m.y - 6 * k - h, z - 4, h), Color(GRUPPE[3], alpha), int(4 * k))
	elif art == "huepfen" or art == "rechnung":
		# Bögen über einem Strich: jeder Sprung so weit, wie er war
		var weit := 0
		var hoechst := 1
		for t: int in teile:
			weit += t
			hoechst = maxi(hoechst, weit)
		var z := (gr.x - 50 * k) / hoechst
		var x0 := m.x + 6 * k - hoechst * z / 2
		c.draw_line(Vector2(x0, m.y - 14 * k), Vector2(x0 + hoechst * z, m.y - 14 * k), Color(Mal.TINTE, alpha * .5), 3 * k, true)
		var ort := 0
		for i in teile.size():
			var a := x0 + ort * z
			var b := x0 + (ort + int(teile[i])) * z
			c.draw_arc(Vector2((a + b) / 2, m.y - 14 * k), absf(b - a) / 2, PI, TAU, 14, Color(GRUPPE[0 if int(teile[i]) > 0 else 3], alpha), 4 * k, true)
			ort += int(teile[i])
	elif art == "blick":
		gruppen(c, m + Vector2(6 * k, -28 * k), minf(11.0 * k, (gr.x - 60 * k) / 11.0), teile)
	else:
		# so groß, dass alle Gruppen nebeneinander auf den Zettel passen
		var einheiten := -.6
		for t: int in teile: einheiten += mini(t, 5) + .6
		gruppen(c, m + Vector2(6 * k, -26 * k), minf(15.0 * k, (gr.x - 44 * k) / maxf(1, einheiten)), teile)
	# Die Schrift: Lange Zeilen werden in der Mitte geteilt, vor einem Rechen- oder Vergleichszeichen oder nach einem Komma
	if Probe.schrift(s) == "": return
	var zeilen: Array[String] = [Probe.schrift(s)]
	var platz := gr.x - 34 * k
	if Mal.breite(zeilen[0], int(19 * k)) > platz:
		var w := zeilen[0].split(" ")
		var best := -1
		for i in range(1, w.size()):
			var trenner := ["+", "−", "<", ">"].has(w[i]) or w[i - 1].ends_with(",")
			if trenner and (best < 0 or absi(i * 2 - w.size()) < absi(best * 2 - w.size())): best = i
		if best > 0: zeilen = [" ".join(w.slice(0, best)), " ".join(w.slice(best))]
	var gross := int(27 * k) if zeilen.size() == 1 else int(21 * k)
	for z in zeilen:
		while gross > 9 and Mal.breite(z, gross) > platz: gross -= 1
	for i in zeilen.size(): Mal.schreib(c, zeilen[i], m + Vector2(6 * k, (34 + (i - (zeilen.size() - 1) / 2.0) * 25) * k), gross, Color(Mal.TINTE, alpha))

## Pfeil in eine der vier Richtungen: 0 rechts, 1 runter, 2 links, 3 hoch
static func pfeil(c: CanvasItem, m: Vector2, gr: float, richtung: int, farbe := Mal.TINTE) -> void:
	var v := Vector2.RIGHT.rotated(richtung * PI / 2)
	var q := v.orthogonal()
	c.draw_line(m - v * gr, m + v * gr * .3, farbe, gr * .5, true)
	c.draw_colored_polygon(PackedVector2Array([m + v * gr * 1.1, m + v * gr * .1 + q * gr * .8, m + v * gr * .1 - q * gr * .8]), farbe)

## Stern mit fünf Zacken (ohne Bild, für Funken und Wertungen)
## Ein kleiner Lautsprecher: Hier liest die Stimme vor. t >= 0: Es wird gerade gesprochen, die Wellen laufen
static func lautsprecher(c: CanvasItem, m: Vector2, gr: float, farbe: Color, t := -1.0) -> void:
	c.draw_colored_polygon(PackedVector2Array([m + Vector2(-gr, -gr * .34), m + Vector2(-gr * .5, -gr * .34), m + Vector2(0, -gr * .8), m + Vector2(0, gr * .8), m + Vector2(-gr * .5, gr * .34), m + Vector2(-gr, gr * .34)]), farbe)
	for i in 2:
		var a := 1.0 if t < 0 else .35 + .65 * (.5 + .5 * sin(t * 9 - i * 1.6))
		c.draw_arc(m + Vector2(gr * .1, 0), gr * (.5 + i * .42), -.75, .75, 10, Color(farbe, a), maxf(2.5, gr * .2), true)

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
	if n.begins_with("b_") or n.begins_with("k_") or n.begins_with("n_"): Mal.mitte(c, n, m - Vector2(0, gr * .1), gr * 1.75)
	elif n == "wolke": Mal.mitte(c, n, m, gr * .56)
	elif n.begins_with("s_korb"): Mal.mitte(c, n, m, gr * .6)
	# weiße Knete, die das Spiel färbt: Bauklotz blau, Keks gelb
	elif n == "s_klotz": Mal.mitte(c, n, m, gr * 1.1, Color(.3, .6, 1))
	elif n.begins_with("s_keks"): Mal.mitte(c, n, m, gr * 1.15, Color(1, .82, .25))
	else: Mal.mitte(c, n, m, gr)
