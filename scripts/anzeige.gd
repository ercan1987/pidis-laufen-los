class_name Anzeige
extends Node2D
## Leisten und Tafeln über der Insel: Vorrat, Wunsch, Baumenü, Auskunft zum gewählten Gebäude

const WARE: Array[String] = ["apfel", "beere", "blume", "stamm", "stein", "brett", "saft", "kuchen"]
const SORGEN := {pidi = "Hier fehlt ein Pidi", voll = "Die Kiste ist voll", leer = "Zutaten fehlen", aus = "Pause", fern = "Hier gibt es nichts zu sammeln", zu = "Zugebaut: Kein Pidi kommt hierher"}
var insel: Insel
var dorf: Dorf:
	get: return insel.dorf
var wunsch_blitz := 0.0
var neu_blitz := 0.0
var tafel := Rect2()            # offene Tafel, leer wenn keine offen ist
var _karten: Array = []         # Baumenü: [typ, Rect2]
var _taten: Array[String] = []  # Knöpfe der Auskunft
var _abriss := 0.0              # Sekunden, in denen der zweite Tipp abreißt
var _tipp_jetzt: Array = []     # [Bild, Text, Ziel auf der Insel oder null], einmal je Bild ausgerechnet
var _l := 0.0
var _o := 0.0
var _re := 0.0


func _process(dt: float) -> void:
	wunsch_blitz = maxf(0, wunsch_blitz - dt)
	neu_blitz = maxf(0, neu_blitz - dt)
	_abriss = maxf(0, _abriss - dt)

func _nichts() -> void: pass
func _liste_um() -> void:
	insel.liste = not insel.liste
	insel.menue = false
func _linse_um() -> void:
	Stand.linse = not Stand.linse
	Stand.sichern()
func _menue_auf() -> void:
	insel.menue = true
	neu_blitz = 0
func _menue_zu() -> void: insel.menue = false
func _abwahl() -> void: insel.gewaehlt = null
func _jubel_zu() -> void: insel.jubel = false
func _naeher() -> void: insel.rad(1.25, insel.g / 2)
func _weiter() -> void: insel.rad(.8, insel.g / 2)

func _tipp_feld() -> Rect2:
	var breit := minf(_re - _l, 620)
	return Rect2(_l, _o + (126.0 if insel.hochkant else 64.0) + 88, minf(breit, Mal.breite(_tipp_jetzt[1], 21, Mal.text_) + 76 + (34.0 if _tipp_jetzt[2] != null else 0.0)), 50)

func _zeig_tipp() -> void:
	if _tipp_jetzt.is_empty() or _tipp_jetzt[2] == null: return
	insel.zeige_feld(_tipp_jetzt[2])

func _wolke_weg() -> void:
	if dorf.entdecke(int(insel.gewaehlt)): insel.gewaehlt = null
	else: Klang.spiele("pfft", -6)

func _tat(name_: String) -> void:
	var b: Dorf.Bau = insel.gewaehlt
	match name_:
		"start": dorf.starte()
		"ausbau":
			if not dorf.baue_aus(b): Klang.spiele("pfft", -6)
		"an": dorf.schalte(b)
		"versetzen": insel.beginne_versetzen()
		"abriss":
			if _abriss > 0:
				dorf.reisse_ab(b)
				insel.gewaehlt = null
				insel.boden_neu()
				Klang.spiele("rums", -4)
				_abriss = 0
			else: _abriss = 3.0

## Legt jeden Frame fest, welche Knöpfe es gerade gibt
func ordne() -> void:
	var s := insel
	var g := s.g
	_l = s.r.x + 10
	_o = s.r.y + 10
	_re = g.x - s.r.z - 10
	s.knoepfe.clear()
	_karten.clear()
	_taten.clear()
	tafel = Rect2()
	s.knopf("ton", Rect2(_re - 58, _o, 58, 58), Klang.umschalten)
	s.knopf("lupe", Rect2(_re - 124, _o, 58, 58), _linse_um)
	s.knopf("sterne", Rect2(_re - 232, _o, 100, 58), _liste_um)
	# Tipp auf den Wunsch: Die Kamera zeigt, wo er spielt
	_tipp_jetzt = _tipp()
	if not s.jubel and not s.liste:
		var wy := _o + (126.0 if s.hochkant else 64.0)
		s.knopf("wunsch", Rect2(_l, wy, minf(_re - _l, 620), 76), s.zeige_ziel)
		# Tipp auf den Hinweis darunter: Die Kamera fährt zu der Stelle, um die es geht
		if not _tipp_jetzt.is_empty() and _tipp_jetzt[2] != null and not s.menue: s.knopf("tipp", _tipp_feld(), _zeig_tipp)
	if s.jubel:
		var b := minf(g.x - 20, 620)
		tafel = Rect2(g.x / 2 - b / 2, g.y / 2 - 200, b, 400)
		s.knopf("tafel", tafel, _nichts)
		s.knopf("weiter", Rect2(g.x / 2 - 150, tafel.end.y - 96, 300, 70), _jubel_zu)
		return
	if s.liste:
		var b := minf(g.x - 20, 640)
		var h := 190.0 + Daten.TUEFTELN.size() * 58 + 96
		tafel = Rect2(g.x / 2 - b / 2, g.y / 2 - h / 2, b, h)
		s.knopf("tafel", tafel, _nichts)
		s.knopf("zu", Rect2(tafel.end.x - 72, tafel.position.y + 14, 58, 58), _liste_um)
		s.knopf("karte", Rect2(g.x / 2 - 150, tafel.end.y - 88, 300, 66), s.zur_karte)
		return
	if s.modus != "":
		tafel = Rect2(0, g.y - s.r.w - 124, g.x, 124 + s.r.w + 40)
		s.knopf("tafel", tafel, _nichts)
		s.knopf("abbruch", Rect2(_re - 88, tafel.position.y + 20, 88, 84), s.schluss)
		if s.modus != "weg":
			s.knopf("ok", Rect2(_re - 88 - 104, tafel.position.y + 20, 96, 84), s.bestaetige)
			# Derselbe Haken schwebt neben dem Gebäude
			if s.vorschau.x >= 0 and s.passt() and not s._greift:
				var m := s.bild_von(s._vorschau_mitte()) + Vector2(96 * Daten.gross(s.bautyp), -50) * s.zoom
				m = m.clamp(Vector2(_l + 50, _o + 110), Vector2(_re - 50, tafel.position.y - 50))
				s.knopf("ok2", Rect2(m - Vector2(42, 40), Vector2(84, 76)), s.bestaetige)
	elif s.menue:
		var typen: Array[String] = []
		for t in Daten.MENUE:
			if dorf.frei.has(t): typen.append(t)
		var spalten := 4 if s.hochkant else 8
		var kb := minf(150, (_re - _l - (spalten - 1) * 8) / spalten)
		var zeilen := ceili(typen.size() / float(spalten))
		var th := zeilen * 172.0 + 80
		tafel = Rect2(0, g.y - s.r.w - th, g.x, th + s.r.w + 40)
		s.knopf("tafel", tafel, _nichts)
		s.knopf("zu", Rect2(_re - 58, tafel.position.y + 12, 58, 58), _menue_zu)
		var x0 := (g.x - spalten * kb - (spalten - 1) * 8) / 2
		for i in typen.size():
			var f := Rect2(x0 + (i % spalten) * (kb + 8), tafel.position.y + 78 + floorf(i / float(spalten)) * 172, kb, 164)
			_karten.append([typen[i], f])
			s.knopf("k_" + typen[i], f, s.waehle_bau.bind(typen[i]))
	elif s.gewaehlt != null:
		var th := 356.0 if s.hochkant else 204.0
		tafel = Rect2(0, g.y - s.r.w - th, g.x, th + s.r.w + 40)
		s.knopf("tafel", tafel, _nichts)
		s.knopf("zu", Rect2(_re - 58, tafel.position.y + 12, 58, 58), _abwahl)
		if s.gewaehlt is Dorf.Bau:
			var b: Dorf.Bau = s.gewaehlt
			if b.typ == "rampe" and b.betankt and not dorf.gestartet: _taten.append("start")
			if dorf.kann_ausbauen(b) == "" or dorf.kann_ausbauen(b) == "schmuck": _taten.append("ausbau")
			if dorf.braucht_pidi(b) and b.fertig: _taten.append("an")
			if b != dorf.kapsel: _taten.append("versetzen")
			if dorf.kann_abreissen(b): _taten.append("abriss")
			var x := _re
			for i in range(_taten.size() - 1, -1, -1):
				var breit := 150.0 if _taten[i] == "start" else 84.0
				x -= breit
				s.knopf("t_" + _taten[i], Rect2(x, tafel.position.y + th - 96, breit, 80), _tat.bind(_taten[i]))
				x -= 10
		elif s.gewaehlt is int: s.knopf("t_wolke", Rect2(_re - 240, tafel.position.y + th - 96, 240, 80), _wolke_weg)
	else: s.knopf("bauen", Rect2(_re - 120, g.y - s.r.w - 130, 120, 120), _menue_auf)
	var zy := (tafel.position.y if tafel.size.y > 0 else g.y - s.r.w) - 140
	s.knopf("heim", Rect2(_l, zy - 66, 58, 58), s.ueberblick)
	s.knopf("plus", Rect2(_l, zy, 58, 58), _naeher)
	s.knopf("minus", Rect2(_l, zy + 66, 58, 58), _weiter)


# ---------- Malen ----------
func _links(t: String, p: Vector2, gr: int, farbe := Mal.TINTE, schrift: Font = null) -> void:
	var f := schrift if schrift else Mal.text_
	draw_string(f, p + Vector2(0, (f.get_ascent(gr) - f.get_descent(gr)) * .5), t, HORIZONTAL_ALIGNMENT_LEFT, -1, gr, farbe)

func _draw() -> void:
	var s := insel
	var g := s.g
	var t := dorf.tagzeit / Dorf.TAG
	var nacht := smoothstep(.74, .82, t) * (1 - smoothstep(.93, 1.0, t))
	if nacht > 0: draw_rect(Rect2(Vector2.ZERO, g), Color(.05, .08, .38, .24 * nacht))
	_male_leiste(nacht > .5)
	_male_wunsch()
	for n: String in ["plus", "minus"]:
		var m := s.male_knopf(self, n, Mal.CREME, 18)
		draw_line(m - Vector2(13, 0), m + Vector2(13, 0), Mal.TINTE, 6)
		if n == "plus": draw_line(m - Vector2(0, 13), m + Vector2(0, 13), Mal.TINTE, 6)
	# Überblick: Häuschen-Knopf holt das ganze Dorf ins Bild
	var hm := s.male_knopf(self, "heim", Mal.CREME, 18)
	draw_colored_polygon(PackedVector2Array([hm + Vector2(-17, -1), hm + Vector2(0, -17), hm + Vector2(17, -1)]), Mal.ROT)
	draw_rect(Rect2(hm + Vector2(-12, -1), Vector2(24, 16)), Mal.TINTE)
	draw_rect(Rect2(hm + Vector2(-4, 5), Vector2(8, 10)), Mal.CREME)
	if s.jubel: _male_jubel()
	elif s.liste: _male_liste()
	elif s.modus != "": _male_bauleiste()
	elif s.menue: _male_menue()
	elif s.gewaehlt != null: _male_auskunft()
	else:
		var puls := 1 + .06 * sin(s.zeit * 7) if neu_blitz > 0 else 1.0
		var m := s.male_knopf(self, "bauen", Color(1, .62, .15), 34)
		Mal.mitte(self, "z_hammer", m, 76 * puls)
		if neu_blitz > 0: Mal.mitte(self, "stern", m + Vector2(42, -44), 44 * puls)
		# Ganz am Anfang zeigt ein Pfeil auf den Hammer
		if dorf.bauten.size() == 1 and dorf.wunsch == 0:
			var p := m + Vector2(0, -104 - absf(sin(s.zeit * 4)) * 22)
			draw_colored_polygon(PackedVector2Array([p + Vector2(-34, -34), p + Vector2(34, -34), p + Vector2(0, 16)]), Mal.TINTE)
			draw_colored_polygon(PackedVector2Array([p + Vector2(-22, -28), p + Vector2(22, -28), p + Vector2(0, 6)]), Mal.GELB)

func _chip(x: float, y: float, bild: String, text: String, farbe := Mal.CREME) -> float:
	var breit := (54.0 + Mal.breite(text, 26)) if text != "" else 50.0
	Mal.kasten(self, Rect2(x, y, breit, 54), farbe, 16, 4, 4)
	if bild == "trag":
		Mal.mitte(self, "pidi", Vector2(x + 24, y + 30), 34)
		Mal.mitte(self, "z_kiste", Vector2(x + 30, y + 14), 20)
	else: Mal.mitte(self, bild, Vector2(x + 25, y + 27), 38)
	Mal.schreib(self, text, Vector2(x + 46 + Mal.breite(text, 26) / 2, y + 27), 26, Mal.TINTE)
	return x + breit + 6

func _male_leiste(nacht: bool) -> void:
	var s := insel
	var x := _l
	var y := _o
	x = _chip(x, y, "pidi", str(dorf.pidis.size()))
	x = _chip(x, y, "trag", str(dorf.freie_pidis()))
	var frei := dorf.kisten_gesamt() - dorf.kisten_benutzt()
	if dorf.kisten_gesamt() > 0: x = _chip(x, y, "z_kiste", str(maxi(frei, 0)), Mal.CREME if frei > 0 else Color(1, .72, .6))
	x = _chip(x, y, "z_mond" if nacht else "z_sonne", "")
	if s.hochkant:
		x = _l
		y += 62
	for d in WARE:
		if dorf.gesehen.has(d): x = _chip(x, y, "d_" + d, str(dorf.vorrat(d)), Color(1, .9, .55) if dorf.vorrat(d) >= Dorf.GRENZE else Mal.CREME)
	var m := s.male_knopf(self, "sterne", Color(1, .86, .3), 18)
	Mal.mitte(self, "stern", m + Vector2(-22, 0), 40)
	Mal.schreib(self, str(dorf.sterne), m + Vector2(22, 0), 26, Mal.TINTE)
	m = s.male_knopf(self, "lupe", Color(.6, .9, 1) if Stand.linse else Mal.CREME, 18)
	Mal.mitte(self, "z_lupe", m, 40)
	s.male_ton(self)

## Was gerade klemmt, als Tipp unter dem Wunsch: [Bild, Text, Feld auf der Insel oder null]
func _tipp() -> Array:
	var t := _tipp_roh()
	if not t.is_empty() and t.size() < 3: t.append(null)
	return t

func _tipp_roh() -> Array:
	var voll := false
	var pidi := false
	var hunger := false
	var knapp: Array = []
	var wolke := _tipp_wolke()
	for b in dorf.bauten:
		var so := dorf.sorge(b)
		if so == "voll": voll = true
		if so == "pidi": pidi = true
		if so == "zu": return ["weg", "Ein Gebäude ist zugebaut. Versetze es!"]
		if so == "fern": return ["z_schaufel", "Eine Hütte findet nichts. Versetze sie!"]
		if so == "leer" and knapp.is_empty():
			# Einer Werkstatt fehlt eine Zutat, und im ganzen Dorf ist keine mehr da
			for d: String in Daten.BAUTEN[b.typ].rein:
				if int(b.rein.get(d, 0)) >= int(Daten.BAUTEN[b.typ].rein[d]): continue
				if d == "wasser" and dorf.zahl_bauten("brunnen") == 0: knapp = ["d_wasser", "Wasser fehlt. Baue einen Brunnen!"]
				elif d != "wasser" and dorf.vorrat(d) == 0: knapp = ["d_" + d, "%s fehlen. Sammle mehr davon!" % Daten.DING_NAME[d]]
		if b.hungrig: hunger = true
	# Zuerst, was den Wunsch aufhält: eine Wolke, oder eine Baustelle wartet auf etwas, das niemand sammelt
	if not wolke.is_empty(): return wolke
	for b in dorf.bauten:
		if not b.baustelle: continue
		var k := dorf.kosten(b)
		for d: String in k:
			if int(b.geliefert.get(d, 0)) >= int(k[d]) or dorf.vorrat(d) > 0 or not dorf.ist_roh(d) or dorf.wird_gesammelt(d): continue
			var o := dorf.ohne_huette(d)
			# Wächst es irgendwo erreichbar, pflücken freie Pidis es selbst: kein Hinweis nötig
			if o: continue
			# Es wächst nur noch hinter einer Häuserreihe: Dort kommt kein Pidi hin
			var zu := dorf.verbaut(d)
			if zu: return ["weg", "Kein Weg zu den %s. Versetze ein Gebäude!" % Daten.DING_NAME[d], zu.feld]
	if hunger:
		# Wo wächst noch Obst, an das keine Sammelhütte heranreicht?
		for d in Daten.FRUCHT:
			var o := dorf.ohne_huette(d)
			if o and dorf.frei.has("sammler"): return ["d_" + d, "Hunger! Hier fehlt noch eine Sammelhütte.", o.feld]
		return ["d_apfel", "Die Pidis haben Hunger. Sammle mehr Früchte!"]
	if voll and dorf.stau() and dorf.frei.has("lager"): return ["z_kiste", "Das Lager ist voll. Baue noch ein Lager!"]
	if pidi and dorf.frei.has("haus"): return ["pidi", "Es fehlen Pidis. Baue ein Haus!"]
	if pidi: return ["pidi", "Es fehlen Pidis. Tippe auf eine Hütte: Pause"]
	return knapp

## Braucht der Wunsch etwas, das noch unter einer Wolke liegt?
func _tipp_wolke() -> Array:
	if dorf.wunsch >= Daten.WUENSCHE.size() or not dorf.frei.has("wolke"): return []
	var w: Dictionary = Daten.WUENSCHE[dorf.wunsch]
	var dinge: Array = []
	match str(w.art):
		"sicht", "vorrat": dinge = [w.ding]
		"bau": dinge = Daten.BAUTEN[w.typ].get("sammelt", [])
	for d: String in dinge:
		var z := dorf.wolke_mit(d)
		if z == 0 or dorf.waechst_sichtbar(d): continue
		if dorf.kann_entdecken(z): return ["d_" + d, "Tippe auf die Wolke und puste sie weg!"]
		var k := dorf.kosten_wolke(z)
		for kd: String in k:
			if dorf.verfuegbar(kd) < int(k[kd]): return ["d_" + kd, "Die Wolke kostet %d %s. Sammle sie!" % [int(k[kd]), Daten.DING_NAME[kd]]]
	return []

func _male_wunsch() -> void:
	var s := insel
	var y := _o + (126.0 if s.hochkant else 64.0)
	var breit := minf(_re - _l, 620)
	var f := Rect2(_l, y, breit, 76)
	var blitz := wunsch_blitz > 0
	Mal.kasten(self, f.grow(4 * sin(wunsch_blitz * 12) if blitz else 0.0), Color(1, .9, .4) if blitz else Color(1, 1, 1, .94), 20, 4, 5)
	var text := "Alle Wünsche erfüllt! Bau weiter, wie du magst."
	var w := {}
	if dorf.wunsch < Daten.WUENSCHE.size():
		w = Daten.WUENSCHE[dorf.wunsch]
		text = str(w.text)
	Mal.mitte(self, "pidi", f.position + Vector2(40, 40), 56)
	var soll := dorf.ziel(w) if not w.is_empty() else 0
	var rechts := 76.0 if soll <= 1 else (Mal.stuecke_gr(soll, 15).x + 22)
	var tb := breit - 78 - rechts
	var gr := 25
	var hoch := Mal.text_.get_multiline_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, tb, gr, 2).y
	draw_multiline_string(Mal.text_, f.position + Vector2(76, 38 - hoch / 2 + Mal.text_.get_ascent(gr)), text, HORIZONTAL_ALIGNMENT_LEFT, tb, gr, 2, Mal.TINTE)
	# Fortschritt: Punkte im Zwanzigerfeld oder ein Stern
	var p := Vector2(f.end.x - rechts + 6, f.position.y + 38)
	if w.is_empty() or soll <= 1: Mal.mitte(self, "stern" if w.is_empty() else "stern_leer", Vector2(f.end.x - 40, p.y), 48)
	else:
		var hat := dorf.stand(w)
		var o := p - Vector2(0, Mal.stuecke_gr(soll, 15).y / 2)
		for i in soll:
			var sp := i % 10
			var q := o + Vector2(sp * 15 + (6.0 if sp >= 5 else 0.0) + 7, floorf(i / 10.0) * 16 + 7)
			Mal.punkt(self, q, 7, Mal.TINTE)
			Mal.punkt(self, q, 5, Color(1, .8, .15) if i < hat else Color(.9, .9, .88))
	var tipp := _tipp_jetzt
	if tipp.is_empty() or s.menue or s.liste or s.jubel: return
	var tf := _tipp_feld()
	Mal.kasten(self, tf, Color(1, .84, .7), 16, 3, 4)
	Mal.mitte(self, tipp[0], tf.position + Vector2(30, 25), 36)
	_links(tipp[1], tf.position + Vector2(56, 25), 21)
	# Pfeil: Tipp antippen, dann zeigt die Kamera die Stelle
	if tipp[2] != null: s.male_pfeil(self, Vector2(tf.end.x - 24, tf.position.y + 25), 10, Mal.TINTE)

func _male_tafel(titel := "", links := 0.0) -> void:
	Mal.kasten(self, tafel, Mal.CREME, 28, 5, 0)
	if titel != "": _links(titel, tafel.position + Vector2(_l + 14 + links, 40), 30, Mal.TINTE, Mal.titel)
	if insel.knoepfe.any(func(k: Dictionary) -> bool: return k.name == "zu"):
		var m := insel.male_knopf(self, "zu", Color(1, .5, .45), 18)
		draw_line(m - Vector2(11, 11), m + Vector2(11, 11), Color.WHITE, 7)
		draw_line(m - Vector2(11, -11), m + Vector2(11, -11), Color.WHITE, 7)

func _male_haken(m: Vector2, gr: float, farbe := Color.WHITE) -> void:
	draw_polyline(PackedVector2Array([m + Vector2(-gr, 0), m + Vector2(-gr * .3, gr * .7), m + Vector2(gr, -gr * .7)]), farbe, gr * .45, true)

## Bild eines Gebäudes in eine Fläche einpassen (die Bilder haben viel leeren Rand)
func _male_haus(typ: String, stufe: int, m: Vector2, hoch: float, farbe := Color.WHITE) -> void:
	if typ == "weg":
		Mal.mitte(self, "weg", m, hoch * .5, farbe)
		return
	var n := Daten.bild(typ, stufe)
	var k := hoch / (190.0 if Daten.gross(typ) == 1 else 420.0)
	var anker := Vector2(96, 130) if Daten.gross(typ) == 1 else Vector2(192, 200)
	draw_texture_rect(Mal.bild(n), Rect2(m - anker * k, Mal.groesse(n) * k), false, farbe)

## Kosten als Zahl mit Bild, mittig um m
func _male_kosten(k: Dictionary, m: Vector2, gr := 22) -> void:
	var breit := 0.0
	for d: String in k: breit += Mal.breite(str(k[d]), gr) + gr * 1.25 + 10
	var x := m.x - (breit - 10) / 2
	for d: String in k:
		var zb := Mal.breite(str(k[d]), gr)
		Mal.schreib(self, str(k[d]), Vector2(x + zb / 2, m.y), gr, Mal.TINTE)
		Mal.mitte(self, "d_" + d, Vector2(x + zb + gr * .68, m.y), gr * 1.25)
		x += zb + gr * 1.25 + 10

func _male_menue() -> void:
	_male_tafel("Bauen")
	for e: Array in _karten:
		var typ: String = e[0]
		var f: Rect2 = e[1]
		var einmal := (typ == "baumhaus" or typ == "rampe") and dorf.zahl_alle(typ) > 0
		var m := insel.male_knopf(self, "k_" + typ, Color(.9, .9, .86) if einmal else Color.WHITE, 16)
		var oben := m.y - f.size.y / 2
		_male_haus(typ, 1, Vector2(m.x, oben + 54), 88, Color(1, 1, 1, .45) if einmal else Color.WHITE)
		Mal.schreib(self, Daten.BAUTEN[typ].name, Vector2(m.x, oben + 112), 19, Mal.TINTE, 0, Mal.text_)
		if einmal: _male_haken(Vector2(m.x, oben + 140), 12, Mal.GRUEN)
		else: _male_kosten(Daten.BAUTEN[typ].kosten, Vector2(m.x, oben + 140), 20)

func _male_bauleiste() -> void:
	var s := insel
	_male_tafel()
	var y := tafel.position.y
	_male_haus(s.bautyp, 1, Vector2(_l + 60, y + 62), 96)
	_links(Daten.BAUTEN[s.bautyp].name, Vector2(_l + 124, y + 40), 28, Mal.TINTE, Mal.titel)
	var tipp := "Male den Weg mit dem Finger"
	if s.modus != "weg":
		tipp = "Tippe auf einen Platz" if s.vorschau.x < 0 else ("Schieb es hin. Der Haken baut." if s.passt() else "Kein Platz. Nimm ein helles Feld.")
		if s.vorschau.x >= 0 and not s.passt() and s.sperrt: tipp = "Hier würde etwas zugebaut."
		if s.passt() and Daten.BAUTEN[s.bautyp].has("sammelt") and dorf.natur_in_reichweite(s.vorschau, s.bautyp).is_empty(): tipp = "Hier wächst nichts zum Sammeln"
		var m := s.male_knopf(self, "ok", Mal.GRUEN if s.passt() else Color(.78, .78, .76), 22)
		_male_haken(m, 20)
	_links(tipp, Vector2(_l + 124, y + 82), 22)
	if s.knoepfe.any(func(k: Dictionary) -> bool: return k.name == "ok2"): _male_haken(s.male_knopf(self, "ok2", Mal.GRUEN, 22), 18)
	if s.modus == "bau" and not s.hochkant: _male_kosten(Daten.BAUTEN[s.bautyp].kosten, Vector2(_l + 560, y + 40), 24)
	var m := s.male_knopf(self, "abbruch", Mal.GRUEN if s.modus == "weg" else Color(1, .5, .45), 22)
	if s.modus == "weg": _male_haken(m, 20)
	else:
		draw_line(m - Vector2(14, 14), m + Vector2(14, 14), Color.WHITE, 8)
		draw_line(m - Vector2(14, -14), m + Vector2(14, -14), Color.WHITE, 8)

func _male_auskunft() -> void:
	var s := insel
	var y := tafel.position.y
	var x := _l + 150
	if s.gewaehlt is int:
		_male_wolke(int(s.gewaehlt), x, y)
		return
	if s.gewaehlt is Dorf.Natur:
		var o: Dorf.Natur = s.gewaehlt
		var D: Dictionary = Daten.NATUR[o.typ]
		_male_tafel(D.name, 136)
		draw_texture_rect(Mal.bild("n_" + o.typ), Rect2(_l + 6, y + 14, 132, 176), false)
		if o.typ == "geschenk":
			var inhalt: Dictionary = Daten.WOLKEN[dorf.zone[o.feld.y * Dorf.G + o.feld.x] - 1].fund
			var kx := x
			for d: String in inhalt:
				Mal.kiste(self, Vector2(kx + 62, y + 96), {d: int(inhalt[d])}, 22)
				kx += 140
			_links("Kein Platz im Lager. Baue noch ein Lager!", Vector2(x, y + 160), 21, Mal.ROT)
		elif str(D.gibt) != "":
			Mal.stuecke(self, Vector2(x, y + 74), D.gibt, int(D.voll), o.stueck, 44)
			_links("Wächst nach. Eine Hütte in der Nähe sammelt es.", Vector2(x, y + 150), 21)
		else: _links("Hier schwimmen nur Enten.", Vector2(x, y + 90), 21)
		return
	var b: Dorf.Bau = s.gewaehlt
	var D: Dictionary = Daten.BAUTEN[b.typ]
	var titel: String = D.name
	if not b.fertig: titel = "Baustelle: " + titel
	_male_tafel(titel, 136)
	_male_haus(b.typ, b.stufe, Vector2(_l + 70, y + 104), 150, Color.WHITE if b.fertig else Color(1, 1, 1, .5))
	var zeile := y + 84.0
	# Auf dem Handy ist die Tafel höher: Inhalt um 30 % größer malen
	var k := 1.3 if s.hochkant else 1.0
	Mal.basis = Transform2D(0.0, Vector2(k, k), 0.0, Vector2(x, y + 56) * (1 - k))
	draw_set_transform_matrix(Mal.basis)
	_male_inhalt(b, D, x, zeile)
	Mal.basis = Transform2D.IDENTITY
	draw_set_transform_matrix(Mal.basis)
	_male_taten(b, D)

## Tafel zu einer Wolke: Was liegt darunter, was kostet das Wegpusten?
func _male_wolke(z: int, x: float, y: float) -> void:
	_male_tafel("Wolke", 136)
	Mal.mitte(self, "wolke", Vector2(_l + 70, y + 96), 84)
	Mal.schreib(self, "?", Vector2(_l + 70, y + 100), 44, Mal.BLAU)
	# Auf dem Handy ist die Tafel höher: Inhalt um 30 % größer malen
	var gross := 1.3 if insel.hochkant else 1.0
	Mal.basis = Transform2D(0.0, Vector2(gross, gross), 0.0, Vector2(x, y + 56) * (1 - gross))
	draw_set_transform_matrix(Mal.basis)
	# Darunter: was dort wächst, und ein Geschenk
	var kx := x
	for d in dorf.unter_wolke(z):
		Mal.mitte(self, "d_" + d, Vector2(kx + 24, y + 84), 46)
		kx += 56
	draw_texture_rect(Mal.bild("n_geschenk"), Rect2(kx - 36, y - 26, 120, 160), false)
	# Preis als Stücke: volle sind schon im Lager
	var k := dorf.kosten_wolke(z)
	var ky := y + 122.0
	for d: String in k:
		Mal.stuecke(self, Vector2(x, ky), d, int(k[d]), dorf.verfuegbar(d), 30)
		ky += Mal.stuecke_gr(int(k[d]), 30).y + 4
	Mal.basis = Transform2D.IDENTITY
	draw_set_transform_matrix(Mal.basis)
	var geht := dorf.kann_entdecken(z)
	var m := insel.male_knopf(self, "t_wolke", Mal.GRUEN if geht else Color(.82, .82, .8), 22)
	Mal.schreib(self, "Wegpusten", m, 30, Color.WHITE, 8)

func _male_inhalt(b: Dorf.Bau, D: Dictionary, x: float, zeile: float) -> void:
	var s := insel
	if b.baustelle:
		# Was liegt schon da, was fehlt noch?
		var ko := dorf.kosten(b)
		var yy := zeile - 18
		for d: String in ko:
			Mal.stuecke(self, Vector2(x, yy), d, int(ko[d]), int(b.geliefert.get(d, 0)), 26)
			yy += Mal.stuecke_gr(int(ko[d]), 26).y + 4
		if not b.fertig: return
	elif dorf.ist_haus(b):
		for i in dorf.plaetze(b): Mal.mitte(self, "pidi", Vector2(x + 24 + i * 50, zeile), 48, Color.WHITE if i < b.bewohner else Color(1, 1, 1, .25))
		# Korb: Früchte, ab Stufe 2 Saft, ab Stufe 3 Kuchen
		var soll := dorf.korb_soll(b)
		var kx := x
		var ky := zeile + 34
		var a := int(b.rein.get("apfel", 0))
		var be := int(b.rein.get("beere", 0))
		for i in int(soll.frucht):
			var bild := "d_apfel" if i < a or i >= a + be else "d_beere"
			draw_texture_rect(Mal.bild(bild), Rect2(kx, ky, 30, 30), false, Color.WHITE if i < a + be else Color(1, 1, 1, .28))
			kx += 30
		kx += 14
		for art: String in ["saft", "kuchen"]:
			if not soll.has(art): continue
			Mal.stuecke(self, Vector2(kx, ky), art, int(soll[art]), int(b.rein.get(art, 0)), 30)
			kx += 74
		if b.hungrig: _links("Hunger! Im Korb fehlt Essen.", Vector2(x, ky + 52), 21, Mal.ROT)
		elif b.bewohner < dorf.plaetze(b): _links("Ist der Korb gefüllt, zieht ein Pidi ein.", Vector2(x, ky + 52), 21)
	if dorf.ist_lager(b) and b.fertig:
		# Zehnerkisten: jede Kiste eine Sorte, 2 Reihen zu 5
		var kisten: Array[Dictionary] = []
		for d in Daten.DINGE:
			var n := int(b.lager.get(d, 0))
			while n > 0:
				kisten.append({d: mini(n, 10)})
				n -= 10
		while kisten.size() < int(D.kisten): kisten.append({})
		var kapsel := b == dorf.kapsel
		var z := 17.0 if kapsel else 23.0
		var o := Vector2(x, zeile - 26)
		if kapsel: o = Vector2(x, zeile + 82) if s.hochkant else Vector2(x + 270, zeile - 26)
		var je := 4 if kapsel or not s.hochkant else 2
		for i in kisten.size(): Mal.kiste(self, o + Vector2((i % je) * (5 * z + 16) + 2.5 * z + 4, floorf(i / float(je)) * (2 * z + 14) + z + 4), kisten[i], z)
	elif dorf.ist_sammler(b) and b.fertig:
		# Je Sorte eine Kiste, leer und blass, wenn noch nichts da ist
		var kx := x
		for d: String in D.sammelt:
			Mal.kiste(self, Vector2(kx + 62, zeile + 12), {d: b.lager.get(d, 0)}, 22)
			Mal.mitte(self, "d_" + d, Vector2(kx + 62, zeile - 34), 30, Color.WHITE if b.lager.has(d) else Color(1, 1, 1, .4))
			kx += 134
		_links("Sammelt alles in den gelben Feldern.", Vector2(x, zeile + 58), 20)
	elif dorf.ist_werk(b) and b.fertig:
		# Rezept als Stücke: Zutaten, Pfeil, Ware
		var kx := x
		for d: String in D.rein:
			var soll := int(D.rein[d]) * 2
			Mal.stuecke(self, Vector2(kx, zeile - 20), d, int(D.rein[d]), mini(int(b.rein.get(d, 0)), int(D.rein[d])), 38)
			kx += int(D.rein[d]) * 38 + 12
		draw_line(Vector2(kx, zeile), Vector2(kx + 34, zeile), Mal.TINTE, 6)
		insel.male_pfeil(self, Vector2(kx + 38, zeile), 12, Mal.TINTE)
		kx += 62
		for d: String in D.raus:
			Mal.stuecke(self, Vector2(kx, zeile - 20), d, int(D.raus[d]), int(D.raus[d]), 38)
			kx += int(D.raus[d]) * 38 + 12
		# Fortschritt und fertige Ware
		draw_rect(Rect2(x, zeile + 30, 200, 12), Color(.85, .82, .72))
		draw_rect(Rect2(x, zeile + 30, 200 * clampf(b.uhr / float(D.dauer), 0, 1), 12), Mal.GRUEN)
		Mal.kiste(self, Vector2(x + 62, zeile + 76), b.lager, 22)
	elif D.has("quelle") and b.fertig:
		Mal.stuecke(self, Vector2(x, zeile - 20), D.quelle, 5, int(b.lager.get(D.quelle, 0)), 44)
		_links("Das Wasser kommt von selbst.", Vector2(x, zeile + 52), 21)
	elif D.has("schmuck") and b.fertig: _links("Macht das Dorf schön.", Vector2(x, zeile), 22)
	elif b.typ == "baumhaus" and b.fertig and not b.baustelle:
		for i in 3: Mal.mitte(self, "stern" if i < b.stufe else "stern_leer", Vector2(x + 30 + i * 62, zeile), 56)
	elif b.typ == "rampe" and b.fertig:
		var tank: Dictionary = D.tank
		var kx := x
		for d: String in tank:
			Mal.kiste(self, Vector2(kx + 66, zeile + 10), {d: int(b.rein.get(d, 0))}, 24)
			kx += 150
		if dorf.gestartet: _links("Die Rakete ist unterwegs zu Planet 2.", Vector2(x, zeile + 62), 21)
	# Sorge als Satz
	var so := dorf.sorge(b)
	if so != "" and not b.baustelle: _links(SORGEN[so], Vector2(x + 250 if dorf.ist_werk(b) else x, zeile + (76 if dorf.ist_werk(b) else 82)), 21, Mal.ROT if so != "aus" else Mal.BLAU)

func _male_taten(b: Dorf.Bau, D: Dictionary) -> void:
	var s := insel
	for n in _taten:
		var farbe := Mal.CREME
		if n == "start": farbe = Mal.GRUEN
		if n == "ausbau": farbe = Color(1, .86, .3) if dorf.kann_ausbauen(b) == "" else Color(.85, .85, .82)
		if n == "abriss" and _abriss > 0: farbe = Color(1, .5, .45)
		var m := s.male_knopf(self, "t_" + n, farbe, 20)
		match n:
			"start": Mal.schreib(self, "Start!", m, 30, Color.WHITE, 8)
			"ausbau":
				Mal.mitte(self, "z_hammer", m + Vector2(-8, 4), 44)
				draw_colored_polygon(PackedVector2Array([m + Vector2(22, -4), m + Vector2(34, -4), m + Vector2(28, -18)]), Mal.TINTE)
				draw_line(m + Vector2(28, -4), m + Vector2(28, 14), Mal.TINTE, 5)
			"an":
				if b.an:
					draw_rect(Rect2(m + Vector2(-13, -15), Vector2(9, 30)), Mal.TINTE)
					draw_rect(Rect2(m + Vector2(4, -15), Vector2(9, 30)), Mal.TINTE)
				else: s.male_pfeil(self, m + Vector2(2, 0), 17, Mal.GRUEN)
			"versetzen":
				for w in 4:
					var v := Vector2.RIGHT.rotated(w * PI / 2)
					draw_line(m, m + v * 18, Mal.TINTE, 5)
					draw_colored_polygon(PackedVector2Array([m + v * 27, m + v * 16 + v.orthogonal() * 8, m + v * 16 - v.orthogonal() * 8]), Mal.TINTE)
			"abriss":
				Mal.mitte(self, "z_schaufel", m, 50)
				if _abriss > 0: Mal.schreib(self, "?", m + Vector2(24, -18), 30, Color.WHITE, 8)
	# Ausbau: Was kostet die nächste Stufe?
	if _taten.has("ausbau"):
		for k in s.knoepfe:
			if k.name != "t_ausbau": continue
			var f: Rect2 = k.flaeche
			var grund := dorf.kann_ausbauen(b)
			if grund == "schmuck":
				var tb := Mal.breite("Erst Schmuck daneben", 19, Mal.text_)
				_links("Erst Schmuck daneben", Vector2(minf(f.position.x, _re - tb), f.position.y - 18), 19, Mal.ROT)
			else: _male_kosten((D.stufen as Array)[b.stufe - 1], Vector2(f.get_center().x, f.position.y - 18), 20)

func _male_liste() -> void:
	_male_tafel("Sterne: %d" % dorf.sterne)
	var x := tafel.position.x + 28
	var y := tafel.position.y + 96
	Mal.mitte(self, "pidi", Vector2(x + 22, y), 48)
	_links("Wünsche: %d von %d" % [dorf.wunsch, Daten.WUENSCHE.size()], Vector2(x + 58, y), 24)
	y += 54
	_links("Knobelziele für Tüftler", Vector2(x, y), 26, Mal.TINTE, Mal.titel)
	y += 50
	for i in Daten.TUEFTELN.size():
		var w: Dictionary = Daten.TUEFTELN[i]
		Mal.mitte(self, "stern" if dorf.tuefteln[i] else "stern_leer", Vector2(x + 22, y), 46)
		_links(str(w.text), Vector2(x + 58, y), 23)
		if not dorf.tuefteln[i]: Mal.schreib(self, "%d" % dorf.stand(w), Vector2(tafel.end.x - 50, y), 24, Mal.BLAU)
		y += 58
	var m := insel.male_knopf(self, "karte", Color(.6, .9, 1), 22)
	Mal.schreib(self, "Zur Planetenkarte", m, 24, Mal.TINTE)

func _male_jubel() -> void:
	Mal.kasten(self, tafel, Mal.CREME, 30, 6, 8)
	var m := tafel.get_center()
	Mal.schreib(self, "Geschafft!", Vector2(m.x, tafel.position.y + 64), 56, Mal.GELB, 12)
	for i in 3: Mal.mitte(self, "stern", Vector2(m.x - 80 + i * 80, tafel.position.y + 150 - (14 if i == 1 else 0)), 76, Color.WHITE, Vector2.ONE, (i - 1) * .2)
	Mal.schreib(self, "Die Rakete fliegt zu Planet 2.", Vector2(m.x, tafel.position.y + 222), 24, Mal.TINTE, 0, Mal.text_)
	Mal.schreib(self, "Dein Dorf bleibt. Bau weiter!", Vector2(m.x, tafel.position.y + 258), 24, Mal.TINTE, 0, Mal.text_)
	var k := insel.male_knopf(self, "weiter", Mal.GRUEN, 24)
	Mal.schreib(self, "Weiter bauen", k, 30, Color.WHITE, 8)
