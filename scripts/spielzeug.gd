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
var spiel := ""                         # Schlüssel des Spielzeugs (aufgaben.gd)
var satz := ""                          # der Satz der Aufgabe, steht oben
var wer := ""                           # wer sich das wünscht
var fertig_seit := -1.0                 # Sekunden, seit die Aufgabe geschafft ist. Danach klappt das Spielzeug zu
var nochmal_seit := -1.0                # Sekunden seit einem Versuch, der nicht so war wie gewünscht
var zettel := {}                        # Seite fürs Buch, die am Ende gezeigt wird
var _gesprochen := false                # Satz und Erklärung sind beim Öffnen gesprochen
var _erinnert := false                  # nach langem Zögern kam die Erklärung schon noch einmal
var _hoer := 9.0                        # Sekunden, seit der Satz zum Vorlesen angetippt wurde
const LAUT := 46.0                      # Platz für den Lautsprecher rechts im Satz
var _selbst_t := 0.0
var _offen_seit := 0.0
var _igel_froh := -9.0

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
	# Die Stimme: beim Öffnen der Satz der Aufgabe, die ersten Male auch, wie das Spielzeug geht. Ein Tipp auf den Satz liest alles noch einmal vor
	_hoer += dt
	if satz != "" and _stimme_an():
		knopf("satz", satz_feld(), vorlesen)
		if not _gesprochen and blende > .6:
			_gesprochen = true
			var k := _erklaer_schluessel()
			var n := int(probe.gehoert.get(k, 0))
			sprich_aufgabe(n < 2)
			if n < 2 and Main.selbst == 0: probe.gehoert[k] = n + 1
		if laeuft() and still > 24 and not _erinnert and Main.selbst == 0:
			_erinnert = true
			sprich_aufgabe(true, true)
	if fertig_seit >= 0:
		fertig_seit += dt
		if fertig_seit > (2.9 if not zettel.is_empty() else 2.0): schliesse()
	if nochmal_seit >= 0:
		nochmal_seit += dt
		if nochmal_seit > 2.2:
			nochmal_seit = -1.0
			neuer_versuch()
	schritt(dt)
	if Main.selbst > 0:
		# Prüflauf: alle halbe Sekunde ein hilfreicher Schritt, als hätte ein Kind getippt
		_offen_seit += dt
		if _offen_seit > 90:
			_offen_seit = -1e9
			print("SELBST HAENGT %s %d" % [spiel, int(probe.stufen.get(spiel, 0))])
		if laeuft() and blende >= 1:
			_selbst_t += dt
			if _selbst_t > .5:
				_selbst_t = 0
				selbst()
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
## Nur zum Prüfen (?selbst=1): ein hilfreicher Schritt
func selbst() -> void: pass
## Was beim Schließen zurückgeht (angefangener Tisch)
func beim_schliessen() -> void: pass

## Nach einem Versuch, der nicht so war wie gewünscht: alles wieder auf Anfang
func neuer_versuch() -> void: pass

# ---------- Die Stimme (sprache.gd, Klang.sprich) ----------
## Manche Arten eines Spielzeugs gehen anders und haben eine eigene Erklärung in Sprache.ERKLAER_ART: Dann nennt das Spielzeug hier die Art
func sprech_art() -> String: return ""
func _erklaer_schluessel() -> String:
	var k := spiel + "/" + sprech_art()
	return k if Sprache.ERKLAER_ART.has(k) else spiel
## Wie dieses Spielzeug geht, in ein paar Sätzen
func erklaerung() -> String:
	var k := _erklaer_schluessel()
	return str(Sprache.ERKLAER_ART[k]) if Sprache.ERKLAER_ART.has(k) else str(Sprache.ERKLAER.get(spiel, ""))
func _stimme_an() -> bool: return Stand.ton and Stand.stimme
## Spricht den Satz der Aufgabe und, mit: danach, wie das Spielzeug geht
func sprich_aufgabe(mit: bool, nochmal := false) -> void:
	Klang.sprich(satz, true, nochmal)
	if mit: Klang.sprich(erklaerung(), false, nochmal)
## Tipp auf den Satz: alles noch einmal hören
func vorlesen() -> void:
	_hoer = 0.0
	_erinnert = true
	sprich_aufgabe(true, true)
## Am Ende einer Aufgabe: ein Lob. Oder: noch einmal, und was gewünscht war
func sprich_ende(gut: bool) -> void:
	if gut: Klang.sprich(Sprache.LOB[randi() % Sprache.LOB.size()], true, true)
	else:
		Klang.sprich(Sprache.NOCHMAL, true, true)
		Klang.sprich(satz, false, true)

## Die nächste Aufgabe dieses Spielzeugs: Satz und wer sie sich wünscht
func stelle_aufgabe(spiel_: String) -> void:
	spiel = spiel_
	satz = str(probe.aufgabe(spiel).satz)
	wer = ""
	for w in probe.wuensche:
		if str(w.art) == "spiel" and str(w.spiel) == spiel: wer = str(w.wer)

func laeuft() -> bool: return fertig_seit < 0 and nochmal_seit < 0 and not schluss

## Das Spielzeug ist fertig gespielt: Die Probe prüft, ob es so war, wie die Aufgabe es wollte. Dann Jubel und Zettel, sonst noch einmal
func melde(regel: Variant, seite := {}) -> bool:
	var gut := probe.abschluss(spiel, regel)
	_ende(gut, seite)
	return gut

## Prüflauf: sagt dem Prüfskript (tests/kette.py), was gerade geschah
func pruef(was: String) -> void:
	if Main.selbst > 0: print("SELBST %s %s %d" % [was, spiel, int(probe.stufen.get(spiel, 0))])

func _ende(gut: bool, seite := {}) -> void:
	pruef("FERTIG" if gut else "NOCHMAL")
	sprich_ende(gut)
	if gut:
		fertig_seit = 0.0
		zettel = seite
		Klang.spiele("sieg", -5)
		funke(g / 2 + Vector2(0, -80), 24)
	else:
		nochmal_seit = 0.0
		Klang.spiele("boing", -4)

func schliesse() -> void:
	if schluss: return
	schluss = true
	beim_schliessen()

func gedrueckt(p: Vector2) -> void:
	still = 0
	if not schluss: super(p)

## Ein Teil fliegt im Bogen von a nach b. verzug: startet so viele Sekunden später
func flieg(bild: String, von: Vector2, nach: Vector2, dauer: float, hoch: float, gr: float, dann := Callable(), verzug := 0.0, gr2 := -1.0, farbe := Color.WHITE) -> void:
	fluege.append({bild = bild, von = von, nach = nach, t = -verzug, dauer = dauer, hoch = hoch, gr = gr, gr2 = gr if gr2 < 0 else gr2, dann = dann, farbe = farbe})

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
		Mal.mitte(self, str(f.bild), ort, lerpf(float(f.gr), float(f.gr2), k), f.get("farbe", Color.WHITE))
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

## Der Satz der Aufgabe, oben in der Mitte (am Handy hochkant unter den Knöpfen), mit dem Kopf dessen, der sie sich wünscht.
## Rechts ein Lautsprecher: Ein Tipp auf den Satz liest ihn und die Erklärung vor
func _satz_zeilen() -> Array[String]:
	var kopf := 52.0 if wer != "" else 0.0
	var laut := LAUT if _stimme_an() else 0.0
	return Probeleiste.umbruch(satz, (g.x - r.x - r.z - 40 if hochkant else g.x - r.x - r.z - 420) - kopf - 36 - laut, 23)
func satz_feld() -> Rect2:
	if satz == "": return Rect2()
	var kopf := 52.0 if wer != "" else 0.0
	var laut := LAUT if _stimme_an() else 0.0
	var zeilen := _satz_zeilen()
	var breit := 0.0
	for z in zeilen: breit = maxf(breit, Mal.breite(z, 23, Mal.text_))
	return Rect2(g.x / 2 - (breit + kopf + laut + 36) / 2, r.y + (92.0 if hochkant else 16.0), breit + kopf + laut + 36, maxf(60, zeilen.size() * 28 + 22))
func male_satz() -> void:
	if satz == "": return
	var kopf := 52.0 if wer != "" else 0.0
	var laut := LAUT if _stimme_an() else 0.0
	var zeilen := _satz_zeilen()
	var f := satz_feld()
	var breit := f.size.x - kopf - laut - 36
	var hupf := sin(_hoer * 22) * 5 * maxf(0, 1 - _hoer * 2.5)
	f.position.y += hupf
	Mal.kasten(self, f, Mal.CREME, 24, 4, 5)
	if wer != "": Spielbild.kopf(self, f.position + Vector2(38, f.size.y / 2), 42, Probe.ton_von(wer))
	for i in zeilen.size():
		var m := Vector2(f.position.x + 18 + kopf + breit / 2, f.get_center().y + (i - (zeilen.size() - 1) / 2.0) * 28)
		Mal.schreib(self, zeilen[i], m, 23, Mal.TINTE, 0, Mal.text_)
	if laut > 0: Spielbild.lautsprecher(self, Vector2(f.end.x - 34, f.get_center().y), 15, Mal.BLAU, zeit if Klang.spricht() else -1.0)

## Wo unter dem Satz das Spielfeld anfangen kann
func oben() -> float: return r.y + (176.0 if hochkant else 96.0)

## Am Ende: der Zettel fürs Buch. Nach einem Versuch, der nicht passte: der Satz noch einmal groß
func male_ende() -> void:
	if fertig_seit >= 0 and not zettel.is_empty(): male_zettel(zettel, zettel_ort(), fertig_seit - .5, 1.2)
	if nochmal_seit >= 0:
		var a := minf(1, nochmal_seit * 5)
		var zeilen := Probeleiste.umbruch(satz, minf(g.x - 80, 560), 28)
		var hoch := zeilen.size() * 36 + 56.0
		var f := Rect2(g.x / 2 - minf(g.x - 40, 620) / 2, g.y / 2 - hoch / 2 - 60 + (1 - ease(a, .4)) * 30, minf(g.x - 40, 620), hoch)
		Mal.kasten(self, f, Color(Mal.GELB, a), 28, 5, 6)
		Mal.schreib(self, "Noch einmal!", f.position + Vector2(f.size.x / 2, 26), 22, Color(Mal.TINTE, a), 0, Mal.text_)
		for i in zeilen.size(): Mal.schreib(self, zeilen[i], Vector2(g.x / 2, f.position.y + 62 + i * 36), 28, Color(Mal.TINTE, a), 0, Mal.text_)

## Wo die Meldungen der Leiste stehen, solange das Spielzeug offen ist (Mitte der obersten): unter dem Satz
func meldung_ort() -> Vector2: return Vector2(g.x / 2, oben() + 4)

## Wo der Zettel am Ende erscheint: unten in der Mitte, wo vorher die Knöpfe waren. So bleibt das fertige Werk frei,
## und oben ist Platz für die Meldungen der Leiste (Danke, neue Seite im Buch)
func zettel_ort() -> Vector2: return Vector2(g.x / 2, g.y - r.w - 96)

## Der Igel sitzt in der Ecke: Was daneben geht, landet bei ihm
func igel_ort() -> Vector2: return Vector2(g.x - r.z - (100.0 if hochkant else 140.0), g.y - r.w - 24)
func igel_freut_sich() -> void:
	_igel_froh = zeit
	Klang.spiele("quiek", -8)
func male_igel() -> void:
	var o := igel_ort()
	var froh := zeit - _igel_froh
	Mal.schatten(self, o + Vector2(-6, -4), 130, .2)
	Mal.stell(self, "s_igel", o - Vector2(0, absf(sin(froh * 9)) * 12 * maxf(0, 1 - froh)), 116)
	if froh < 1.4: Spielbild.herz(self, o + Vector2(-26, -132 - froh * 36), 34 * minf(1, froh * 6), 1 - smoothstep(1, 1.4, froh))

## Wer sich die Aufgabe wünscht, steht unten links und jubelt am Ende
func male_wuenscher(k := 1.5) -> void:
	var froh := 1.0 if fertig_seit >= 0 else 0.0
	Spielbild.pidi(self, Vector2(r.x + (84.0 if hochkant else 116.0), g.y - r.w - 30), k, Probe.ton_von(wer if wer != "" else "tueftel"), zeit, "", froh, true, froh)

## Runder Knopf mit einem Zeichen: "zurueck" (Pfeil im Bogen) oder "weg" (Kreuz)
func male_rundknopf(name_: String, zeichen: String, farbe := Mal.CREME) -> void:
	var m := male_knopf(self, name_, farbe, 26)
	if m == Vector2.ZERO: return
	if zeichen == "weg":
		for v: Vector2 in [Vector2(1, 1), Vector2(1, -1)]: draw_line(m - v * 12, m + v * 12, Mal.TINTE, 7, true)
	else:
		draw_arc(m, 15, -PI * .1, PI * 1.45, 16, Mal.TINTE, 6, true)
		var e := m + Vector2.from_angle(-PI * .1) * 15
		draw_colored_polygon(PackedVector2Array([e + Vector2(-10, -4), e + Vector2(8, -3), e + Vector2(1, 12)]), Mal.TINTE)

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
