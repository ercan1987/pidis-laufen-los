class_name Probeleiste
extends Node2D
## Bedienung der Probe des neuen Spielprinzips: die Wünsche der Pidis, Äpfel, Herzen, Notizbuch, Pakete, Meldungen, das Fest.
## Wenig Text, große Flächen. Die Knöpfe meldet sie in jedem Bild bei der Insel an (wie anzeige.gd im bisherigen Spiel).
var insel: Insel
var probe: Probe
var menue := false
var buch := false
var eltern := false
var kiste := false                     # Tafel „Alle Minispiele“: jedes zum Ausprobieren, auch wenn sein Ort noch nicht steht
var fest_seit := -1.0                  # Sekunden seit dem Fest; die Tafel steht, bis „Weiterspielen“ getippt ist
var meldungen: Array[Dictionary] = []  # {art, t, …}
var _satz := ""
var _satz_bild := ""
var _satz_wer := ""
var _satz_uhr := 0.0
var _herzen: Array[Dictionary] = []    # fliegende Herzen: {von, t}
var _herz_hupf := 9.0
var _blitz := {}                       # Wunsch-Nummer -> Sekunden, seit er kam
var _buch_neu := 9.0
var _blatt := 0
var _loeschen := 0.0
var _zeit := 0.0
var _fest_gesagt := false
var _wolke_gesagt := -1                # die Wolke, deren Karte die Stimme schon erklärt hat
var _bau_gesagt: Variant = null        # das Gebäude, dessen Karte die Stimme schon erklärt hat
var _l := 0.0
var _o := 0.0
var _re := 0.0
var _un := 0.0

func _process(dt: float) -> void:
	_zeit += dt
	_satz_uhr = maxf(0, _satz_uhr - dt)
	_herz_hupf += dt
	_buch_neu += dt
	_loeschen = maxf(0, _loeschen - dt)
	if fest_seit >= 0:
		fest_seit += dt
		if not _fest_gesagt and fest_seit > .5:
			_fest_gesagt = true
			Klang.sprich(Sprache.FEST, true)
			Klang.sprich(Sprache.FEST_WEITER)
	# Die Karte einer Wolke geht auf: Die Stimme sagt, was der Knopf tut
	if insel.gewaehlt is int and not insel.spiel:
		if _wolke_gesagt != int(insel.gewaehlt):
			_wolke_gesagt = int(insel.gewaehlt)
			Klang.sprich(Sprache.WOLKE, true)
	else: _wolke_gesagt = -1
	# Die Karte eines Gebäudes ohne Spielzeug: Der gelbe Knopf versetzt es
	if insel.gewaehlt is Dorf.Bau and not insel.spiel and insel.modus == "":
		if _bau_gesagt != insel.gewaehlt:
			_bau_gesagt = insel.gewaehlt
			Klang.sprich(Sprache.VERSETZEN, true)
	else: _bau_gesagt = null
	for nr: int in _blitz.keys(): _blitz[nr] += dt
	for m in meldungen: m.t = float(m.t) + dt
	meldungen = meldungen.filter(func(m: Dictionary) -> bool: return float(m.t) < 3.6)
	for h in _herzen:
		var vorher := float(h.t)
		h.t = vorher + dt
		if vorher < .8 and float(h.t) >= .8:
			_herz_hupf = 0.0
			Klang.spiele("plopp", -6, 1.5)
	_herzen = _herzen.filter(func(h: Dictionary) -> bool: return float(h.t) < .8)

# ---------- Was die Insel meldet ----------
## Ein Satz in der Blase, und die Stimme spricht ihn. dazu: was die Stimme noch anhängt, ohne dass es dasteht
## ton: JETZT (das Kind hat getippt: Was gerade gesprochen wird, bricht ab), DANACH (die Insel meldet etwas: hinten anstellen), STUMM
const JETZT := 0
const DANACH := 1
const STUMM := 2
func sage(text: String, bild := "", wer := "", dazu := "", ton := JETZT) -> void:
	_satz = text
	_satz_bild = bild
	_satz_wer = wer
	_satz_uhr = 7.0
	if ton == STUMM: return
	Klang.sprich(text, ton == JETZT)
	if dazu != "": Klang.sprich(dazu)

func neuer_wunsch(w: Dictionary) -> void: _blitz[int(w.nr)] = 0.0

func melde(d: Dictionary, stumm := false) -> void:
	d.t = 0.0
	if not stumm: Klang.sprich(_melde_text(d))
	if str(d.art) == "seite": _buch_neu = 0.0
	meldungen.append(d)
	if meldungen.size() > 3: meldungen.pop_front()

func _melde_text(d: Dictionary) -> String:
	match str(d.art):
		"erfuellt": return Sprache.DANKE
		"seite": return Sprache.NEUE_SEITE
		"gelernt": return Sprache.HUETTE_KANN if str(d.typ) == "sammler" else Sprache.HAUS_KANN
		"besser": return Sprache.BESSER
		"einzug": return Sprache.EINZUG % Probe.name_von(str(d.figur))
		"geschenk": return Sprache.GESCHENK
	return ""

## Herzen fliegen von dort, wo sie verdient wurden, in die Leiste
func herz(n: int, bei: Variant) -> void:
	var von := insel.g / 2
	if not insel.spiel:
		if bei is Dorf.Pidi: von = insel.bild_von(Insel.welt((bei as Dorf.Pidi).pos)) + Vector2(0, -90) * insel.zoom
		elif bei is Dorf.Bau: von = insel.bild_von(Insel.welt(insel.dorf.mitte(bei))) + Vector2(0, -120) * insel.zoom
	for i in n: _herzen.append({von = von + Vector2(i * 26 - (n - 1) * 13, 0), t = -i * .16})

## Keine Tafel offen?
func frei() -> bool: return not buch and not eltern and not kiste and not menue and fest_seit < 0

# ---------- Knöpfe ----------
func _nichts() -> void: pass
func _zu() -> void:
	buch = false
	eltern = false
	kiste = false
func _kiste_auf() -> void:
	eltern = false
	kiste = true
func _probiere(spiel: String) -> void:
	kiste = false
	insel.probiere(spiel)
## Feld Nummer i auf der Tafel „Alle Minispiele“
func _kachel(i: int) -> Rect2:
	var f := _tafel_feld()
	var spalten := 3 if insel.hochkant else 6
	var zeilen := ceili(Aufgaben.SPIELE.size() / float(spalten))
	var gr := Vector2((f.size.x - 40) / spalten, (f.size.y - 110) / zeilen)
	return Rect2(f.position + Vector2(20 + (i % spalten) * gr.x + 5, 90 + (i / spalten) * gr.y + 5), gr - Vector2(10, 10))
func _menue_um() -> void: menue = not menue
func _buch_auf() -> void:
	buch = true
	menue = false
	_blatt = maxi(0, _blaetter() - 1)
	Klang.sprich(Sprache.BUCH_LEER if probe.seiten.is_empty() else Sprache.BUCH, true)
func _eltern_auf() -> void:
	eltern = true
	menue = false
	_loeschen = 0
func _fest_zu() -> void:
	fest_seit = -1.0
	_fest_gesagt = false
	Klang.schweig()
func _zeig(i: int) -> void:
	if i < probe.wuensche.size(): insel.zeige_wunsch(probe.wuensche[i])
func _paket() -> void:
	if not probe.pakete.is_empty(): insel.stelle_auf(probe.pakete[0])
func _vor() -> void: _blatt = mini(_blatt + 1, _blaetter() - 1)
func _rueck() -> void: _blatt = maxi(_blatt - 1, 0)
func _abwahl() -> void: insel.gewaehlt = null

func _puste() -> void:
	var z := int(insel.gewaehlt)
	if insel.dorf.entdecke(z): insel.gewaehlt = null
	else:
		sage(Sprache.MEHR_AEPFEL, "s_korb_voll")
		Klang.spiele("pfft", -6)

func _neu_anfangen() -> void:
	if _loeschen <= 0:
		_loeschen = 3.0
		return
	Stand.probe_loeschen()
	insel.main.zeige_probe()

func _chip(i: int) -> Rect2: return Rect2(_l, _o + i * 80, 150, 70)

func _karte_feld() -> Rect2:
	var b := minf(insel.g.x - 24, 470)
	return Rect2(insel.g.x / 2 - b / 2, _un - 118, b, 118)

func _tafel_feld() -> Rect2:
	var g := insel.g
	var b := minf(g.x - 20, (1100 if kiste else 900) if buch or kiste else 660)
	var h := minf(g.y - insel.r.y - insel.r.w - 40, (1040.0 if insel.hochkant else 640.0) if buch or kiste else 600.0)
	return Rect2(g.x / 2 - b / 2, g.y / 2 - h / 2, b, h)

func _fest_feld() -> Rect2:
	var g := insel.g
	var b := minf(g.x - 24, 660)
	return Rect2(g.x / 2 - b / 2, g.y / 2 - 240, b, 480)

## Seiten je Blatt im Buch: [Spalten, Zeilen]
func _raster() -> Vector2i:
	var f := _tafel_feld()
	return Vector2i(maxi(1, int((f.size.x - 40) / 204)), maxi(1, int((f.size.y - 170) / 144)))

func _blaetter() -> int:
	var ra := _raster()
	return maxi(1, ceili(probe.seiten.size() / float(ra.x * ra.y)))

func ordne() -> void:
	var s := insel
	var g := s.g
	_l = s.r.x + 12
	_o = s.r.y + 12
	_re = g.x - s.r.z - 12
	_un = g.y - s.r.w - 12
	s.knoepfe.clear()
	if s.spiel: return      # das Spielzeug hat seine eigenen Knöpfe
	if fest_seit >= 0:
		s.knopf("schleier", Rect2(Vector2.ZERO, g), _nichts)
		if fest_seit > 1.6: s.knopf("weiter", Rect2(g.x / 2 - 170, _fest_feld().end.y - 104, 340, 78), _fest_zu)
		return
	if buch or eltern or kiste:
		var f := _tafel_feld()
		s.knopf("schleier", Rect2(Vector2.ZERO, g), _zu)
		s.knopf("tafel", f, _nichts)
		s.knopf("zu", Rect2(f.end.x - 52, f.position.y - 12, 62, 62), _zu)
		if buch and _blaetter() > 1:
			s.knopf("rueck", Rect2(f.position.x + 24, f.end.y - 84, 90, 64), _rueck)
			s.knopf("vor", Rect2(f.end.x - 114, f.end.y - 84, 90, 64), _vor)
		if eltern:
			s.knopf("neu", Rect2(f.position.x + 30, f.end.y - 88, 290, 62), _neu_anfangen)
			s.knopf("kiste", Rect2(f.end.x - 320, f.end.y - 88, 290, 62), _kiste_auf)
		if kiste:
			for i in Aufgaben.SPIELE.size(): s.knopf("probier%d" % i, _kachel(i), _probiere.bind(Aufgaben.SPIELE[i]))
		return
	s.knopf("menue", Rect2(_re - 66, _o, 66, 62), _menue_um)
	if menue:
		s.knopf("ton", Rect2(_re - 66, _o + 72, 66, 62), Klang.umschalten)
		s.knopf("stimme", Rect2(_re - 66, _o + 144, 66, 62), Klang.stimme_umschalten)
		s.knopf("karte", Rect2(_re - 66, _o + 216, 66, 62), s.zur_karte)
		s.knopf("eltern", Rect2(_re - 250, _o + 288, 250, 56), _eltern_auf)
	for i in probe.wuensche.size(): s.knopf("wunsch%d" % i, _chip(i), _zeig.bind(i))
	if s.modus != "":
		s.knopf("nein", Rect2(g.x / 2 - 170, _un - 94, 150, 90), s.schluss)
		s.knopf("ja", Rect2(g.x / 2 + 20, _un - 94, 150, 90), s.bestaetige)
		return
	s.knopf("buch", Rect2(_l, _un - 100, 104, 100), _buch_auf)
	if not probe.pakete.is_empty(): s.knopf("paket", Rect2(_re - 128, _un - 128, 128, 128), _paket)
	if s.gewaehlt is int or s.gewaehlt is Dorf.Bau:
		var f := _karte_feld()
		s.knopf("karte_", f, _nichts)
		s.knopf("ab", Rect2(f.end.x - 44, f.position.y - 16, 56, 56), _abwahl)
		if s.gewaehlt is int: s.knopf("pusten", Rect2(f.end.x - 196, f.position.y + 22, 170, 74), _puste)
		else: s.knopf("versetzen", Rect2(f.end.x - 196, f.position.y + 22, 170, 74), s.beginne_versetzen)

# ---------- Malen ----------
func _links(t: String, p: Vector2, gr: int, farbe := Mal.TINTE, schrift: Font = null) -> void:
	var f := schrift if schrift else Mal.text_
	draw_string(f, p + Vector2(0, (f.get_ascent(gr) - f.get_descent(gr)) * .5), t, HORIZONTAL_ALIGNMENT_LEFT, -1, gr, farbe)

## Text in Zeilen, die in die Breite passen
static func umbruch(t: String, breit: float, gr: int) -> Array[String]:
	var zeilen: Array[String] = []
	var z := ""
	for w in t.split(" "):
		var probe_ := w if z == "" else z + " " + w
		if z != "" and Mal.breite(probe_, gr, Mal.text_) > breit:
			zeilen.append(z)
			z = w
		else: z = probe_
	if z != "": zeilen.append(z)
	return zeilen

func _haken(m: Vector2, gr: float, farbe := Color.WHITE) -> void:
	draw_polyline(PackedVector2Array([m + Vector2(-gr, 0), m + Vector2(-gr * .3, gr * .7), m + Vector2(gr, -gr * .7)]), farbe, gr * .42, true)

func _kreuz(m: Vector2, gr: float, farbe := Mal.TINTE) -> void:
	for v: Vector2 in [Vector2(1, 1), Vector2(1, -1)]: draw_line(m - v * gr, m + v * gr, farbe, gr * .5, true)

func _herz_ort() -> Vector2: return Vector2(_re - 76 - 78 - Mal.breite(str(probe.herzen), 30) + 34, _o + 31)

func _draw() -> void:
	var s := insel
	_male_herzpille()
	if not s.spiel:
		_male_leiste()
		for i in probe.wuensche.size(): _male_wunsch(i)
		if s.modus != "": _male_ja_nein()
		else:
			_male_buchknopf()
			if not probe.pakete.is_empty(): _male_paket()
			if s.gewaehlt is int or s.gewaehlt is Dorf.Bau: _male_karte()
		_male_satz()
	_male_meldungen()
	for h in _herzen:
		var t := float(h.t)
		if t < 0: continue
		var k := ease(t / .8, -1.8)
		var ort := (h.von as Vector2).lerp(_herz_ort(), k) - Vector2(0, 90 * 4 * k * (1 - k) * .5)
		Spielbild.herz(self, ort, lerpf(54, 38, k))
	if fest_seit >= 0: _male_fest()
	if buch: _male_buch()
	if eltern: _male_eltern()
	if kiste: _male_kiste()

## Alle Minispiele auf einer Tafel: Bild, Name und wie weit die Leiter schon geschafft ist. Antippen spielt die nächste Aufgabe
func _male_kiste() -> void:
	_male_tafel("Alle Minispiele")
	for i in Aufgaben.SPIELE.size():
		var sp := Aufgaben.SPIELE[i]
		var m := insel.male_knopf(self, "probier%d" % i, Color(1, 1, 1), 20)
		if m == Vector2.ZERO: continue
		var f := _kachel(i)
		var bild := str(Probe.ZEICHEN[sp])
		var gross := 1.22 if bild.begins_with("b_") or bild.begins_with("n_") else 1.0
		Spielbild.zeichen(self, bild, Vector2(m.x, f.position.y + f.size.y * (.3 if gross > 1 else .36)), minf(f.size.y * .5, 92) * gross)
		var name_ := str(Aufgaben.NAME[sp])
		var gr := 19
		while gr > 12 and Mal.breite(name_, gr, Mal.text_) > f.size.x - 12: gr -= 1
		Mal.schreib(self, name_, Vector2(m.x, f.end.y - 46), gr, Mal.TINTE, 0, Mal.text_)
		Mal.schreib(self, "%d von %d" % [mini(int(probe.stufen.get(sp, 0)), Aufgaben.leiter(sp).size()), Aufgaben.leiter(sp).size()], Vector2(m.x, f.end.y - 22), 15, Color(Mal.TINTE, .6), 0, Mal.text_)

func _male_herzpille() -> void:
	var t := str(probe.herzen)
	var b := 78.0 + Mal.breite(t, 30)
	var f := Rect2(_re - 76 - b, _o, b, 62)
	var hupf := maxf(0, 1 - _herz_hupf * 3.5) * 9
	Mal.kasten(self, f, Mal.CREME, 26, 4, 5)
	Spielbild.herz(self, f.position + Vector2(34, 30 - hupf), 42 + hupf)
	Mal.schreib(self, t, f.position + Vector2(58 + Mal.breite(t, 30) / 2, 30), 30, Mal.TINTE)
	# bis zum Fest füllt sich ein Balken
	if not probe.fest: Mal.balken(self, Rect2(f.position.x + 16, f.end.y - 11, f.size.x - 32, 6), float(probe.herzen) / Probe.FEST_HERZEN, Mal.ROT)

func _male_leiste() -> void:
	var s := insel
	# Äpfel
	var t := str(s.dorf.vorrat("apfel"))
	var hb := 78.0 + Mal.breite(str(probe.herzen), 30)
	var b := 78.0 + Mal.breite(t, 30)
	var f := Rect2(_re - 76 - hb - 10 - b, _o, b, 62)
	Mal.kasten(self, f, Mal.CREME, 26, 4, 5)
	Spielbild.apfel(self, f.position + Vector2(34, 30), 44)
	Mal.schreib(self, t, f.position + Vector2(58 + Mal.breite(t, 30) / 2, 30), 30, Mal.TINTE)
	# Menü
	var m := s.male_knopf(self, "menue", Mal.CREME, 20)
	for i in 3: draw_line(m + Vector2(-15, -11 + i * 11), m + Vector2(15, -11 + i * 11), Mal.TINTE, 5, true)
	if menue:
		s.male_ton(self)
		# die Stimme an oder aus (ohne Ton schweigt sie ohnehin)
		m = s.male_knopf(self, "stimme", Mal.CREME, 20)
		var an := Stand.stimme and Stand.ton
		var blau := Mal.BLAU if an else Color(.62, .6, .56)
		Mal.flaeche(self, Rect2(m + Vector2(-20, -17), Vector2(40, 28)), blau, 11)
		draw_colored_polygon(PackedVector2Array([m + Vector2(-10, 9), m + Vector2(-13, 21), m + Vector2(2, 10)]), blau)
		for i in 3: Mal.punkt(self, m + Vector2(-10 + i * 10, -3 - (3 * maxf(0, sin(_zeit * 8 - i * .9)) if an and Klang.spricht() else 0.0)), 3.2, Color.WHITE)
		if not an: draw_line(m + Vector2(-21, 19), m + Vector2(21, -19), Mal.ROT, 5, true)
		m = s.male_knopf(self, "karte", Mal.CREME, 20)
		Mal.mitte(self, "rakete", m, 44, Color.WHITE, Vector2.ONE, .5)
		m = s.male_knopf(self, "eltern", Mal.CREME, 18)
		Mal.schreib(self, "Für Erwachsene", m, 21, Mal.TINTE, 0, Mal.text_)

func _male_wunsch(i: int) -> void:
	var w: Dictionary = probe.wuensche[i]
	var f := _chip(i)
	var neu := float(_blitz.get(int(w.nr), 9.0))
	if neu < 2.6: Mal.flaeche(self, f.grow(5 + 3 * sin(neu * 9)), Color(1, .86, .2, .8 * (1 - neu / 2.6)), 30)
	var m := insel.male_knopf(self, "wunsch%d" % i, Mal.CREME, 26)
	Spielbild.kopf(self, m + Vector2(-38, 1), 54, Probe.ton_von(str(w.wer)))
	Spielbild.zeichen(self, probe.zeichen(w), m + Vector2(30, -6), 42)
	# Wie weit ist der Wunsch? Punkte für Körbe und Mahlzeiten, sonst ein Balken
	var n := int(w.n)
	if (str(w.art) == "korb" or str(w.art) == "essen") and n > 1:
		for k in n: Mal.punkt(self, m + Vector2(30 + (k - (n - 1) / 2.0) * 14, 24), 5, Mal.GRUEN if k < int(w.stand) else Color(.82, .76, .64))
	elif str(w.art) in ["zwei", "lernen", "seiten"]: Mal.balken(self, Rect2(m.x + 4, m.y + 20, 52, 7), probe.fortschritt(w), Mal.GRUEN)
	for h in int(w.herzen): Spielbild.herz(self, Vector2(f.position.x + 14 + h * 13, f.end.y - 9), 17)

func _male_satz() -> void:
	if _satz_uhr <= 0 or _satz == "": return
	var s := insel
	var alpha := minf(1, _satz_uhr * 2.5)
	var x := _l + 162
	var y := _o + 78
	var mit_bild := _satz_bild != "" or _satz_wer != ""
	var platz := minf(560, _re - x) - 36 - (58.0 if mit_bild else 0.0)
	var zeilen := umbruch(_satz, platz, 22)
	var breit := 0.0
	for z in zeilen: breit = maxf(breit, Mal.breite(z, 22, Mal.text_))
	var f := Rect2(x, y, breit + 36 + (58.0 if mit_bild else 0.0), maxf(58, zeilen.size() * 28 + 26))
	if s.modus != "": f.position = Vector2(s.g.x / 2 - f.size.x / 2, _un - 110 - f.size.y)
	Mal.kasten(self, f, Color(Mal.CREME, alpha), 22, 4, 4)
	var tx := f.position.x + 18
	if _satz_wer != "":
		Spielbild.kopf(self, Vector2(tx + 22, f.get_center().y), 44, Color(Probe.ton_von(_satz_wer), alpha))
		tx += 58
	elif _satz_bild != "":
		Spielbild.zeichen(self, _satz_bild, Vector2(tx + 22, f.get_center().y), 42)
		tx += 58
	for i in zeilen.size(): _links(zeilen[i], Vector2(tx, f.get_center().y + (i - (zeilen.size() - 1) / 2.0) * 28), 22, Color(Mal.TINTE, alpha))

func _male_ja_nein() -> void:
	var s := insel
	var m := s.male_knopf(self, "nein", Mal.CREME, 28)
	_kreuz(m, 17)
	m = s.male_knopf(self, "ja", Mal.GRUEN if s.passt() else Color(.72, .76, .7), 28)
	_haken(m, 22)

func _male_buchknopf() -> void:
	var s := insel
	var f := Rect2(_l, _un - 100, 104, 100)
	if _buch_neu < 3: Mal.punkt(self, f.get_center(), 62 + 6 * sin(_buch_neu * 10), Color(1, .9, .3, .6 * (1 - _buch_neu / 3)))
	var m := s.male_knopf(self, "buch", Mal.CREME, 30)
	Mal.mitte(self, "s_buch", m + Vector2(0, -2 - absf(sin(_buch_neu * 8)) * 10 * maxf(0, 1 - _buch_neu)), 84)
	if not probe.seiten.is_empty(): Mal.schild(self, str(probe.seiten.size()), f.position + Vector2(90, 12), 22, Mal.GELB)

func _male_paket() -> void:
	var s := insel
	var m := s.male_knopf(self, "paket", Color(1, 1, 1, 0), 26)
	var hupf := absf(sin(_zeit * 3.4)) * 12
	Mal.punkt(self, m, 66, Color(1, .92, .4, .4 + .15 * sin(_zeit * 5)))
	Mal.mitte(self, "s_paket", m - Vector2(0, hupf), 104)
	Spielbild.zeichen(self, Daten.bild(probe.pakete[0]), m + Vector2(34, 30), 44)
	if probe.pakete.size() > 1: Mal.schild(self, str(probe.pakete.size()), m + Vector2(-44, -44), 22, Mal.GELB)

## Karte unten: eine Wolke (was kostet das Wegpusten?) oder ein Schmuckstück (versetzen)
func _male_karte() -> void:
	var s := insel
	var f := _karte_feld()
	Mal.kasten(self, f, Mal.CREME, 26, 5, 6)
	var m := s.male_knopf(self, "ab", Mal.CREME, 20)
	_kreuz(m, 10)
	if s.gewaehlt is int:
		var z := int(s.gewaehlt)
		var preis := int(s.dorf.kosten_wolke(z).get("apfel", 0))
		Mal.mitte(self, "wolke", f.position + Vector2(74, 48), 64)
		Mal.schreib(self, "?", f.position + Vector2(74, 50), 34, Mal.BLAU)
		Spielbild.apfel(self, f.position + Vector2(160, 46), 46)
		Mal.schreib(self, str(preis), f.position + Vector2(190 + Mal.breite(str(preis), 34) / 2, 46), 34, Mal.TINTE)
		# so viele volle Körbe sind das
		for k in preis / 10: Mal.mitte(self, "s_korb_voll", f.position + Vector2(40 + k * 42, 96), 19)
		var geht := s.dorf.kann_entdecken(z)
		m = s.male_knopf(self, "pusten", Mal.GRUEN if geht else Color(.72, .76, .7), 24)
		Mal.schreib(self, "Pusten", m, 28, Color.WHITE, 7)
	else:
		var b: Dorf.Bau = s.gewaehlt
		Spielbild.zeichen(self, Daten.bild(b.typ, b.stufe), f.position + Vector2(64, 58), 72)
		_links(str(Daten.BAUTEN[b.typ].name), f.position + Vector2(124, 58), 25, Mal.TINTE, Mal.titel)
		m = s.male_knopf(self, "versetzen", Mal.GELB, 24)
		for q in 4:
			var v := Vector2.RIGHT.rotated(q * PI / 2)
			draw_line(m + v * 4, m + v * 17, Mal.TINTE, 6, true)
			draw_colored_polygon(PackedVector2Array([m + v * 27, m + v * 15 + v.orthogonal() * 9, m + v * 15 - v.orthogonal() * 9]), Mal.TINTE)

func _male_meldungen() -> void:
	var g := insel.g
	# über einem offenen Spielzeug: dort, wo es Platz dafür hat (meist unter seinem Satz)
	var ort := Vector2(g.x / 2, _o + 84.0) if not insel.spiel else insel.spiel.meldung_ort()
	# auf der Insel unter der Sprechblase, solange eine dasteht (sonst liegen beide übereinander)
	if not insel.spiel and insel.modus == "" and _satz_uhr > 0 and _satz != "": ort.y = _o + 78.0 + 96.0
	var y := ort.y
	for d in meldungen:
		var t := float(d.t)
		var alpha := minf(1, t * 6) * (1 - smoothstep(3.1, 3.6, t))
		var text := ""
		var kopf_ton: Variant = null
		var bild := ""
		var sterne := -1
		var herzen := 0
		match str(d.art):
			"erfuellt":
				kopf_ton = Probe.ton_von(str(d.wunsch.wer))
				herzen = int(d.wunsch.herzen)
			"seite": bild = "s_buch"
			"gelernt", "besser":
				bild = Daten.bild(str(d.typ))
				sterne = int(d.sterne)
			"einzug": kopf_ton = Probe.ton_von(str(d.figur))
			"geschenk": bild = Daten.bild(str(d.typ))
		text = _melde_text(d)
		var b := Mal.breite(text, 23, Mal.text_) + 40 + (56.0 if bild != "" or kopf_ton != null else 0.0) + (3 * 34.0 if sterne >= 0 else 0.0) + herzen * 34.0
		var f := Rect2(clampf(ort.x - b / 2, _l, maxf(_l, _re - b)), y - (1 - ease(minf(1, t * 5), .4)) * 40, b, 58)
		Mal.kasten(self, f, Color(Mal.CREME, alpha), 26, 4, 5)
		var x := f.position.x + 18
		if kopf_ton != null:
			Spielbild.kopf(self, Vector2(x + 22, f.get_center().y), 44, Color(kopf_ton as Color, alpha))
			x += 56
		elif bild != "":
			Spielbild.zeichen(self, bild, Vector2(x + 22, f.get_center().y), 42)
			x += 56
		_links(text, Vector2(x, f.get_center().y), 23, Color(Mal.TINTE, alpha))
		x += Mal.breite(text, 23, Mal.text_) + 12
		for i in herzen: Spielbild.herz(self, Vector2(x + 14 + i * 34, f.get_center().y), 32, alpha)
		if sterne >= 0:
			for i in 3: Mal.mitte(self, "stern" if i < sterne else "stern_leer", Vector2(x + 14 + i * 34, f.get_center().y), 32, Color(1, 1, 1, alpha))
		y += 66

func _male_fest() -> void:
	var g := insel.g
	var auf := minf(1, fest_seit * 1.6)
	draw_rect(Rect2(Vector2.ZERO, g), Color(.08, .1, .3, .5 * auf))
	# Konfetti
	for i in 70:
		var x := fposmod(i * 137.5 + sin(_zeit * 1.3 + i) * 30, g.x)
		var y := fposmod(i * 71.3 + _zeit * (90 + i % 7 * 22), g.y + 60) - 30
		Spielbild.stern(self, Vector2(x, y), 7.0 + i % 4 * 3, Spielbild.GRUPPE[i % 6], _zeit * 2 + i)
	var f := _fest_feld()
	f.position.y += (1 - ease(auf, .35)) * 60
	Mal.kasten(self, f, Color(Mal.CREME, auf), 34, 6, 8)
	Mal.schreib(self, "Das Fest!", f.position + Vector2(f.size.x / 2, 62), 58, Mal.GELB, 10)
	# Alle Pidis feiern
	var alle: Array = probe.figur.values()
	var n := mini(alle.size(), 12)
	var je := mini(n, 6)
	var k := minf(1.25, (f.size.x - 60) / (je * 92.0))
	for i in n:
		var zeile := i / 6
		var in_zeile := mini(6, n - zeile * 6)
		var x := f.position.x + f.size.x / 2 + (i % 6 - (in_zeile - 1) / 2.0) * 92 * k
		Spielbild.pidi(self, Vector2(x, f.position.y + 212 + zeile * 92), k, Probe.ton_von(str(alle[i])), _zeit + i * .31, "", 1.0, true, 1.0)
	Mal.schreib(self, "Alle Pidis sind froh. Das hast du geschafft!", f.position + Vector2(f.size.x / 2, f.size.y - 142), 23 if f.size.x > 600 else 19, Mal.TINTE, 0, Mal.text_)
	if fest_seit > 1.6:
		var m := insel.male_knopf(self, "weiter", Mal.GRUEN, 28)
		Mal.schreib(self, "Weiterspielen", m, 31, Color.WHITE, 8)

func _male_tafel(titel: String) -> Rect2:
	var s := insel
	draw_rect(Rect2(Vector2.ZERO, s.g), Color(.08, .1, .3, .45))
	var f := _tafel_feld()
	Mal.kasten(self, f, Mal.CREME, 30, 6, 8)
	Mal.schreib(self, titel, f.position + Vector2(f.size.x / 2, 46), 36, Mal.TINTE)
	var m := s.male_knopf(self, "zu", Mal.CREME, 22)
	_kreuz(m, 12)
	return f

func _male_buch() -> void:
	var s := insel
	var f := _male_tafel("Tüftels Buch")
	Mal.mitte(self, "s_buch", f.position + Vector2(58, 46), 66)
	if probe.seiten.is_empty():
		Spielbild.pidi(self, f.position + Vector2(f.size.x / 2, f.size.y / 2 + 40), 1.6, Probe.ton_von("tueftel"), _zeit)
		var zeilen := umbruch("Noch leer. Tüftel schreibt auf, was du mit den Äpfeln machst.", f.size.x - 80, 23)
		for i in zeilen.size(): Mal.schreib(self, zeilen[i], f.position + Vector2(f.size.x / 2, f.size.y / 2 + 90 + i * 30), 23, Mal.TINTE, 0, Mal.text_)
		return
	var ra := _raster()
	var je := ra.x * ra.y
	_blatt = clampi(_blatt, 0, _blaetter() - 1)
	var x0 := f.position.x + f.size.x / 2 - (ra.x - 1) * 102.0
	for i in je:
		var nr := _blatt * je + i
		if nr >= probe.seiten.size(): break
		Spielbild.zettel(self, probe.seiten[nr], Vector2(x0 + (i % ra.x) * 204, f.position.y + 162 + (i / ra.x) * 144))
	if _blaetter() > 1:
		var m := s.male_knopf(self, "rueck", Mal.CREME if _blatt > 0 else Color(.9, .88, .82), 22)
		s.male_pfeil(self, m, 15, Mal.TINTE, true)
		m = s.male_knopf(self, "vor", Mal.CREME if _blatt < _blaetter() - 1 else Color(.9, .88, .82), 22)
		s.male_pfeil(self, m, 15, Mal.TINTE)
		Mal.schreib(self, "%d / %d" % [_blatt + 1, _blaetter()], Vector2(f.get_center().x, f.end.y - 52), 24, Mal.TINTE)

## Für Erwachsene: was die Probe misst. Der wichtigste Wert ist die Zeit, die ein Kind nach dem Fest freiwillig weiterspielt
func _male_eltern() -> void:
	var s := insel
	var f := _male_tafel("Für Erwachsene")
	var st: Dictionary = probe.statistik
	var zeilen: Array[String] = [
		"Probe des neuen Spielprinzips: Gebäude zum Anfassen.",
		"",
		"Spielzeit: %s" % _dauer(float(st.zeit)),
		"Davon nach dem Fest, also freiwillig: %s" % (_dauer(float(st.nach_fest)) if probe.fest else "noch kein Fest"),
		"Aufgaben geschafft: %d (es gibt %d verschiedene), ohne Panne: %d" % [int(st.aufgaben), Aufgaben.zahl(), int(st.glatt)],
		_je_spiel(),
		"Körbe gefüllt: %d, davon genau: %d. Getauscht: %d" % [int(st.koerbe), int(st.sauber), int(st.tausch)],
		"Seiten im Buch: %d" % probe.seiten.size(),
		"Wünsche erfüllt: %d, Herzen: %d" % [probe.erfuellt, probe.herzen],
		"Äpfel beim Igel: %d" % probe.igel,
	]
	var y := f.position.y + 100
	for z in zeilen:
		# die lange Liste je Minispiel kleiner, damit alles auf die Tafel passt
		var gr := 17 if z == _je_spiel() else 21
		for teil in umbruch(z, f.size.x - 64, gr):
			_links(teil, Vector2(f.position.x + 32, y), gr)
			y += 24 if gr == 17 else 29
		if z == "": y += 6
	var m := s.male_knopf(self, "neu", Color(1, .5, .45) if _loeschen > 0 else Mal.CREME, 20)
	Mal.schreib(self, "Wirklich? Noch mal tippen" if _loeschen > 0 else "Probe neu anfangen", m, 21, Mal.TINTE, 0, Mal.text_)
	var mk := s.male_knopf(self, "kiste", Mal.GELB, 20)
	Mal.schreib(self, "Alle Minispiele", mk, 21, Mal.TINTE, 0, Mal.text_)

func _je_spiel() -> String:
	var l: Array[String] = []
	for sp in Aufgaben.SPIELE:
		if int(probe.gemacht.get(sp, 0)) > 0: l.append("%s %d" % [Aufgaben.NAME[sp], int(probe.gemacht[sp])])
	return ", ".join(l) if not l.is_empty() else "Noch keine Aufgabe geschafft."

static func _dauer(sek: float) -> String:
	var m := int(sek / 60)
	return "%d min %02d s" % [m, int(sek) % 60]
