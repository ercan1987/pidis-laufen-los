class_name Anzeige
extends Node2D

## Bedienung über der Insel. Entwurf vom 27.12.2026 (konzept/bedienung/), von Ercan am 28.12.2026 freigegeben:
## Dauerhaft stehen nur das Wunsch-Band, die freien Pidis, höchstens 3 Waren, die Sterne (dahinter das Menü), Bauen und Überblick.
## Alles andere erscheint beim Antippen: die kleine Karte am Gebäude, das Baumenü, die Sternenliste.

const KB := 340.0               # Breite der Karte am Gebäude, bevor sie fürs Handy vergrößert wird
const BRAUN := Color(.45, .33, .22)
var insel: Insel
var dorf: Dorf:
	get: return insel.dorf
var wunsch_blitz := 0.0
var neu_blitz := 0.0
var tafel := Rect2()            # offene Tafel oder Karte, leer wenn keine offen ist
var _karten: Array = []         # Baumenü: [typ, Rect2]
var _taten: Array[String] = []  # Knöpfe der Karte
var _abriss := 0.0              # Sekunden, in denen der zweite Tipp abreißt
var _tipp_jetzt: Array = []     # [Bild, Text, Ziel auf der Insel oder null], einmal je Bild ausgerechnet
var _bedarf_jetzt: Array = []   # höchstens 3 Waren: [Ding, hat, soll]
var _wunsch_feld := Rect2()
var _tipp_feld := Rect2()
var _plan := {}                 # Maße der offenen Karte
var _klemmt_jetzt: Array = []   # Zeile der Karte, wenn etwas klemmt: [Bild, Text, Feld oder null, Farbe]
var _k := 1.0                   # Vergrößerung der Karte (Handy hochkant)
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
	insel.gewaehlt = null
	neu_blitz = 0

func _menue_zu() -> void: insel.menue = false

func _abwahl() -> void: insel.gewaehlt = null

func _jubel_zu() -> void: insel.jubel = false

func _zeig_tipp() -> void:
	if _tipp_jetzt.is_empty() or _tipp_jetzt[2] == null: return
	insel.zeige_feld(_tipp_jetzt[2])

func _zeig_klemme() -> void:
	if _klemmt_jetzt.size() > 2 and _klemmt_jetzt[2] != null: insel.zeige_feld(_klemmt_jetzt[2])

func _wolke_weg() -> void:
	if dorf.entdecke(int(insel.gewaehlt)): insel.gewaehlt = null
	else: Klang.spiele("pfft", -6)

func _blech(i: int) -> void:
	var b: Dorf.Bau = insel.gewaehlt
	if not dorf.blech_frei(b, i): Klang.spiele("pfft", -6)
	else: dorf.setze_blech(b, i)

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
func _wunsch_text() -> String:
	if dorf.wunsch < Daten.WUENSCHE.size(): return str(Daten.WUENSCHE[dorf.wunsch].text)
	return "Alle Wünsche erfüllt! Bau weiter."

## Welche Waren gerade zählen, höchstens 3: was die Baustelle, der Ausbau, die Wolke oder der Wunsch braucht. [Ding, hat, soll]
func _bedarf() -> Array:
	var s := insel
	var kosten := {}
	var da := {}                # schon auf der Baustelle oder im Tank
	var l: Array = []
	if s.modus == "bau" and s.bautyp != "weg": kosten = Daten.BAUTEN[s.bautyp].kosten
	elif s.gewaehlt is int: kosten = dorf.kosten_wolke(int(s.gewaehlt))
	elif s.gewaehlt is Dorf.Bau and (s.gewaehlt as Dorf.Bau).baustelle:
		kosten = dorf.kosten(s.gewaehlt)
		da = (s.gewaehlt as Dorf.Bau).geliefert
	elif s.gewaehlt is Dorf.Bau and dorf.kann_ausbauen(s.gewaehlt) != "fertig" and dorf.kann_ausbauen(s.gewaehlt) != "zu":
		kosten = (Daten.BAUTEN[(s.gewaehlt as Dorf.Bau).typ].stufen as Array)[(s.gewaehlt as Dorf.Bau).stufe - 1]
	elif dorf.wunsch < Daten.WUENSCHE.size():
		var w: Dictionary = Daten.WUENSCHE[dorf.wunsch]
		match str(w.art):
			"vorrat": l.append([str(w.ding), dorf.vorrat(str(w.ding)), int(w.zahl)])
			"pidis": l.append(["pidi", dorf.pidis.size(), int(w.zahl)])
			"sicht":
				var z := dorf.wolke_mit(str(w.ding))
				if z > 0 and not dorf.waechst_sichtbar(str(w.ding)): kosten = dorf.kosten_wolke(z)
			"bau", "stufe":
				# Gibt es die Baustelle schon, zählt, was ihr noch fehlt. Sonst der Preis
				var stufe := int(w.get("stufe", 1))
				var offen: Dorf.Bau
				var vorher: Dorf.Bau
				var am_wenigsten := 9999
				for b in dorf.bauten:
					if b.typ != str(w.typ): continue
					if b.baustelle and (b.stufe == stufe - 1 if b.fertig else stufe == 1):
						# von mehreren Baustellen zählt die, der am wenigsten fehlt
						var rest := 0
						for d: String in dorf.kosten(b): rest += maxi(0, int(dorf.kosten(b)[d]) - int(b.geliefert.get(d, 0)))
						if rest < am_wenigsten:
							am_wenigsten = rest
							offen = b
					elif b.fertig and b.stufe == stufe - 1: vorher = b
				if offen:
					kosten = dorf.kosten(offen)
					da = offen.geliefert
				elif stufe == 1: kosten = Daten.BAUTEN[str(w.typ)].kosten
				elif vorher: kosten = (Daten.BAUTEN[str(w.typ)].stufen as Array)[stufe - 2]
			"tank":
				for b in dorf.bauten:
					if b.typ == "rampe" and b.fertig:
						kosten = Daten.BAUTEN.rampe.tank
						da = b.rein
	for d: String in kosten:
		var fehlt := int(kosten[d]) - int(da.get(d, 0))
		if fehlt > 0: l.append([d, dorf.verfuegbar(d), fehlt])
	return l.slice(0, 3)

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
	_klemmt_jetzt = []
	tafel = Rect2()
	_tipp_jetzt = _tipp()
	_bedarf_jetzt = _bedarf()
	var sb := 104.0 + Mal.breite(str(dorf.sterne), 28)
	s.knopf("sterne", Rect2(_re - sb, _o, sb, 60), _liste_um)
	# Wunsch-Band: so breit wie der Satz. Antippen: Die Kamera zeigt, wo der Wunsch spielt
	var wb := clampf(Mal.breite(_wunsch_text(), 25, Mal.text_) + 84 + 66, 340, (_re - _l) if s.hochkant else minf(520, _re - _l - sb - 250))
	_wunsch_feld = Rect2(_l, _o + (70.0 if s.hochkant else 0.0), wb, 72)
	_tipp_feld = Rect2()
	if not s.jubel and not s.liste:
		s.knopf("wunsch", _wunsch_feld, s.zeige_ziel)
		# Sprechblase darunter, nur wenn etwas klemmt. Antippen: Die Kamera fährt zu der Stelle
		if not _tipp_jetzt.is_empty() and not s.menue:
			var tb := minf(_re - _l - 26, Mal.breite(_tipp_jetzt[1], 21, Mal.text_) + 70 + (52.0 if _tipp_jetzt[2] != null else 8.0))
			_tipp_feld = Rect2(_l + 26, _wunsch_feld.end.y + 12, tb, 48)
			if _tipp_jetzt[2] != null: s.knopf("tipp", _tipp_feld, _zeig_tipp)
	if s.jubel:
		var b := minf(g.x - 20, 620)
		tafel = Rect2(g.x / 2 - b / 2, g.y / 2 - 200, b, 400)
		s.knopf("tafel", tafel, _nichts)
		s.knopf("weiter", Rect2(g.x / 2 - 150, tafel.end.y - 96, 300, 70), _jubel_zu)
		return
	if s.liste:
		# Hinter den Sternen: Knobelziele, Ton, Mathe-Linse, Planetenkarte
		var b := minf(g.x - 20, 640)
		var h := 190.0 + Daten.TUEFTELN.size() * 58 + 104
		tafel = Rect2(g.x / 2 - b / 2, g.y / 2 - h / 2, b, h)
		s.knopf("tafel", tafel, _nichts)
		s.knopf("zu", Rect2(tafel.end.x - 44, tafel.position.y - 14, 58, 58), _liste_um)
		var uy := tafel.end.y - 92
		s.knopf("ton", Rect2(tafel.position.x + 24, uy, 76, 70), Klang.umschalten)
		s.knopf("lupe", Rect2(tafel.position.x + 110, uy, 76, 70), _linse_um)
		s.knopf("karte", Rect2(tafel.position.x + 200, uy, tafel.size.x - 224, 70), s.zur_karte)
		return
	var unten := g.y - s.r.w
	if s.modus != "":
		tafel = Rect2(0, g.y - s.r.w - 124, g.x, 124 + s.r.w + 40)
		unten = tafel.position.y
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
		unten = tafel.position.y
		s.knopf("tafel", tafel, _nichts)
		s.knopf("zu", Rect2(_re - 58, tafel.position.y + 12, 58, 58), _menue_zu)
		var x0 := (g.x - spalten * kb - (spalten - 1) * 8) / 2
		for i in typen.size():
			var f := Rect2(x0 + (i % spalten) * (kb + 8), tafel.position.y + 78 + floorf(i / float(spalten)) * 172, kb, 164)
			_karten.append([typen[i], f])
			s.knopf("k_" + typen[i], f, s.waehle_bau.bind(typen[i]))
	else:
		s.knopf("bauen", Rect2(_re - 124, unten - 134, 124, 124), _menue_auf)
		if s.gewaehlt != null: _ordne_karte()
	s.knopf("heim", Rect2(_l, unten - 106, 96, 96), s.ueberblick)

# ---------- Karte am Gebäude ----------

## Was klemmt bei dem, was gewählt ist? [Bild, Text, Feld auf der Insel oder null, Farbe] oder leer
func _klemmt() -> Array:
	var s := insel
	if s.gewaehlt is Dorf.Natur:
		var o: Dorf.Natur = s.gewaehlt
		if o.typ == "geschenk": return ["z_kiste", "Kein Platz im Lager", null, Mal.ROT]
		if str(Daten.NATUR[o.typ].gibt) != "" and not dorf.erreichbar(o): return ["weg", "Kein Weg hierher", null, Mal.ROT]
		return []
	if not s.gewaehlt is Dorf.Bau: return []
	var b: Dorf.Bau = s.gewaehlt
	if b.baustelle:
		# Der Baustelle fehlt etwas, das niemand sammelt
		var k := dorf.kosten(b)
		for d: String in k:
			if int(b.geliefert.get(d, 0)) >= int(k[d]) or dorf.vorrat(d) > 0 or not dorf.ist_roh(d) or dorf.wird_gesammelt(d): continue
			# Wächst es irgendwo erreichbar, pflückt ein freier Pidi es selbst. Sonst ist der Weg dorthin zugebaut
			if dorf.ohne_huette(d): continue
			var zu := dorf.verbaut(d)
			return ["weg" if zu else "d_" + d, "Zugebaut: %s" % Daten.fehlt(d) if zu else Daten.es_fehlt(d), zu.feld if zu else null, Mal.ROT]
		if not b.fertig: return []
	if b.hungrig: return ["d_" + Daten.FRUCHT[0], "Hunger! Es fehlt Essen", null, Mal.ROT]
	match dorf.sorge(b):
		"zu": return ["weg", "Zugebaut: kein Weg", null, Mal.ROT]
		"pidi": return ["pidi", "Hier fehlt ein Pidi", null, Mal.ROT]
		"fern": return ["z_schaufel", "Hier wächst nichts", null, Mal.ROT]
		"aus": return ["", "Pause", null, Mal.BLAU]
		"voll":
			if dorf.stau(): return ["z_kiste", "Das Lager ist voll", null, Mal.ROT]
		"leer":
			var rein: Dictionary = dorf.rezept(b).rein
			for d: String in rein:
				if int(b.rein.get(d, 0)) >= int(rein[d]): continue
				var o := dorf.ohne_huette(d) if dorf.ist_roh(d) and dorf.vorrat(d) == 0 else null
				return ["d_" + d, Daten.es_fehlt(d), o.feld if o else null, Mal.ROT]
	if dorf.ist_laden(b) and b.fertig and b.an:
		if dorf.taler >= int(P2.KASSE): return ["d_taler", "Die Kasse ist voll", null, Mal.ROT]
		if not dorf.laden_offen(): return ["", "Geschlossen bis %d Uhr" % int(P2.LADEN_AUF), null, Mal.BLAU]
	if dorf.kann_ausbauen(b) == "schmuck": return [Daten.schmuck_bild(), "Ausbau: erst Schmuck daneben", null, BRAUN]
	return []

## Höhe des Mittelteils der Karte, je nachdem was gewählt ist
func _inhalt_hoch() -> float:
	var s := insel
	if s.gewaehlt is int:
		var h := 0.0
		var k := dorf.kosten_wolke(int(s.gewaehlt))
		for d: String in k: h += Mal.stuecke_gr(int(k[d]), 27).y + 8
		return h
	if s.gewaehlt is Dorf.Natur:
		var o: Dorf.Natur = s.gewaehlt
		if o.typ == "geschenk": return 62.0
		return 46.0 if str(Daten.NATUR[o.typ].gibt) != "" else 0.0
	var b: Dorf.Bau = s.gewaehlt
	var D: Dictionary = Daten.BAUTEN[b.typ]
	var h := 0.0
	if b.baustelle:
		var k := dorf.kosten(b)
		for d: String in k: h += Mal.stuecke_gr(int(k[d]), 27).y + 8
		if not b.fertig: return h
	if dorf.ist_haus(b): h += 92
	if dorf.ist_lager(b): h += (ceili(_lagerdinge().size() / 3.0) * 54.0 + 4) if Daten.GRENZE > 20 else (ceili(_lagerdinge().size() / 2.0) * 36.0 + 4)
	elif dorf.ist_sammler(b): h += 78
	elif dorf.ist_werk(b): h += 74 + (92.0 if D.has("bleche") else 0.0)
	elif dorf.ist_laden(b): h += 118
	elif D.has("quelle"): h += 46
	elif b.typ == "rampe": h += 66
	return h

## Alle Sorten, die es im Dorf schon gab: Das Lager zeigt sie beim Antippen
func _lagerdinge() -> Array[String]:
	var l: Array[String] = []
	for d in Daten.WARE:
		if dorf.gesehen.has(d) or dorf.vorrat(d) > 0: l.append(d)
	return l

func _ordne_karte() -> void:
	var s := insel
	var g := s.g
	_k = 1.3 if s.hochkant else 1.0
	_klemmt_jetzt = _klemmt()
	var anker := Vector2.ZERO
	var halb := 70.0
	var breit := KB
	if s.gewaehlt is Dorf.Bau:
		var b: Dorf.Bau = s.gewaehlt
		anker = s.welt(dorf.mitte(b))
		halb = 84.0 * Daten.gross(b.typ)
		if b.typ == "rampe" and b.betankt and not dorf.gestartet: _taten.append("start")
		if dorf.kann_ausbauen(b) == "" or dorf.kann_ausbauen(b) == "schmuck": _taten.append("ausbau")
		if dorf.braucht_pidi(b) and b.fertig: _taten.append("an")
		if b != dorf.kapsel: _taten.append("versetzen")
		if dorf.kann_abreissen(b): _taten.append("abriss")
		if dorf.ist_lager(b): breit = 404.0
	elif s.gewaehlt is Dorf.Natur: anker = s.welt(Vector2((s.gewaehlt as Dorf.Natur).feld) + Vector2(.5, .5))
	else: anker = s._schild_ort(int(s.gewaehlt)) + Vector2(0, 40)
	var knopf_hoch := 0.0
	if not _taten.is_empty() or s.gewaehlt is int: knopf_hoch = 86.0
	_plan = {breit = breit, kopf = 96.0, klemmt = 0.0 if _klemmt_jetzt.is_empty() else 52.0, inhalt = _inhalt_hoch(), knoepfe = knopf_hoch, anker = anker}
	_plan.hoch = float(_plan.kopf) + float(_plan.klemmt) + float(_plan.inhalt) + (8.0 if float(_plan.inhalt) > 0 else 0.0) + knopf_hoch + 12
	var gr := Vector2(breit, float(_plan.hoch)) * _k
	var a := s.bild_von(anker)
	var ab := halb * s.zoom + 30
	var oben := _wunsch_feld.end.y + 16
	var boden := g.y - s.r.w - 14
	var p := Vector2(a.x + ab, a.y - gr.y * .5 - 40 * s.zoom)
	if p.x + gr.x > _re: p.x = a.x - ab - gr.x
	if p.x < _l:
		# Weder rechts noch links ist Platz (Handy): unter das Gebäude, sonst darüber
		p.x = a.x - gr.x / 2
		p.y = a.y + 60 * s.zoom
		if p.y + gr.y > boden: p.y = a.y - 190 * s.zoom - gr.y
	p.x = clampf(p.x, _l, maxf(_l, _re - gr.x))
	p.y = clampf(p.y, oben, maxf(oben, boden - gr.y))
	tafel = Rect2(p, gr)
	s.knopf("tafel", tafel, _nichts)
	s.knopf("zu", Rect2(tafel.end.x - 40 * _k, tafel.position.y - 16 * _k, 54 * _k, 54 * _k), _abwahl)
	if not _klemmt_jetzt.is_empty() and _klemmt_jetzt[2] != null:
		s.knopf("klemme", Rect2(tafel.position + Vector2(12, float(_plan.kopf)) * _k, Vector2(breit - 24, 44) * _k), _zeig_klemme)
	# Backstube: drei Bleche zur Wahl, jedes ein Feld aus Reihen und Spalten
	if s.gewaehlt is Dorf.Bau and (s.gewaehlt as Dorf.Bau).fertig and Daten.BAUTEN[(s.gewaehlt as Dorf.Bau).typ].has("bleche"):
		var zahl := (Daten.BAUTEN[(s.gewaehlt as Dorf.Bau).typ].bleche as Array).size()
		var bb := (breit - 32 - 8 * (zahl - 1)) / zahl
		for i in zahl: s.knopf("blech%d" % i, Rect2(tafel.position + Vector2(16 + i * (bb + 8), float(_plan.kopf) + float(_plan.klemmt) + 2) * _k, Vector2(bb, 82) * _k), _blech.bind(i))
	# Knöpfe mit Bild in einer Reihe, der Ausbau mit Preis ist breiter
	var ky := tafel.position.y + (float(_plan.hoch) - 12 - 76) * _k
	if s.gewaehlt is int:
		s.knopf("t_wolke", Rect2(tafel.position.x + 14 * _k, ky, (breit - 28) * _k, 76 * _k), _wolke_weg)
		return
	var teile := 0.0
	for n in _taten: teile += 1.7 if n == "ausbau" or n == "start" else 1.0
	if teile == 0: return
	var luecke := 8.0
	var einheit := (breit - 28 - luecke * (_taten.size() - 1)) / maxf(teile, 3.0)
	var x := 14.0 + (breit - 28 - einheit * teile - luecke * (_taten.size() - 1)) / 2
	for n in _taten:
		var kb := einheit * (1.7 if n == "ausbau" or n == "start" else 1.0)
		s.knopf("t_" + n, Rect2(tafel.position.x + x * _k, ky, kb * _k, 76 * _k), _tat.bind(n))
		x += kb + luecke

# ---------- Malen ----------

func _links(t: String, p: Vector2, gr: int, farbe := Mal.TINTE, schrift: Font = null) -> void:
	var f := schrift if schrift else Mal.text_
	draw_string(f, p + Vector2(0, (f.get_ascent(gr) - f.get_descent(gr)) * .5), t, HORIZONTAL_ALIGNMENT_LEFT, -1, gr, farbe)

func _draw() -> void:
	var s := insel
	var g := s.g
	var t := dorf.tagzeit / Daten.TAG
	var nacht := smoothstep(.74, .82, t) * (1 - smoothstep(.93, 1.0, t))
	if nacht > 0: draw_rect(Rect2(Vector2.ZERO, g), Color(.05, .08, .38, .24 * nacht))
	_male_leiste()
	_male_wunsch()
	# Überblick: Das Häuschen holt das ganze Dorf ins Bild
	if _gibt("heim"):
		var hm := s.male_knopf(self, "heim", Mal.CREME, 48)
		_male_haus("haus", 1, hm + Vector2(0, -2), 78)
	if s.jubel: _male_jubel()
	elif s.liste: _male_liste()
	elif s.modus != "": _male_bauleiste()
	elif s.menue: _male_menue()
	else:
		var puls := 1 + .06 * sin(s.zeit * 7) if neu_blitz > 0 else 1.0
		var m := s.male_knopf(self, "bauen", Color(1, .6, .2), 62)
		Mal.mitte(self, "z_hammer", m + Vector2(0, -2), 74 * puls)
		if neu_blitz > 0: Mal.mitte(self, "stern", m + Vector2(42, -44), 44 * puls)
		# Ganz am Anfang zeigt ein Pfeil auf den Hammer
		if dorf.bauten.size() == 1 and dorf.wunsch == 0:
			var p := m + Vector2(0, -104 - absf(sin(s.zeit * 4)) * 22)
			draw_colored_polygon(PackedVector2Array([p + Vector2(-34, -34), p + Vector2(34, -34), p + Vector2(0, 16)]), Mal.TINTE)
			draw_colored_polygon(PackedVector2Array([p + Vector2(-22, -28), p + Vector2(22, -28), p + Vector2(0, 6)]), Mal.GELB)
		if s.gewaehlt != null: _male_karte()

## Schild in der oberen Reihe: Bild, Zahl, kleiner Zusatz. Gibt das rechte Ende zurück
func _pille(x: float, y: float, bild: String, zahl: String, zusatz: String, farbe: Color, schrift := Mal.TINTE, haken := false) -> float:
	var zb := Mal.breite(zahl, 27)
	var breit := 56.0 + zb + (Mal.breite(zusatz, 19, Mal.text_) + 6 if zusatz != "" else 0.0) + (26.0 if haken else 0.0) + 16
	Mal.kasten(self, Rect2(x, y, breit, 54), farbe, 27, 4, 4)
	Mal.mitte(self, bild, Vector2(x + 30, y + 26), 40)
	Mal.schreib(self, zahl, Vector2(x + 56 + zb / 2, y + 27), 27, schrift)
	if zusatz != "": _links(zusatz, Vector2(x + 62 + zb, y + 29), 19, schrift)
	if haken: _male_haken(Vector2(x + breit - 26, y + 28), 9, Mal.GRUEN)
	return x + breit + 8

## Obere Reihe: freie Pidis, höchstens 3 Waren, rechts die Sterne
func _male_leiste() -> void:
	var s := insel
	var m := s.male_knopf(self, "sterne", Color(1, .84, .28), 30)
	var zb := Mal.breite(str(dorf.sterne), 28)
	Mal.mitte(self, "stern", m + Vector2(-zb / 2 - 18, -1), 42)
	Mal.schreib(self, str(dorf.sterne), m + Vector2(4, 0), 28, Mal.TINTE)
	for i in 3: Mal.flaeche(self, Rect2(m + Vector2(zb / 2 + 20, -10 + i * 8.0), Vector2(22, 4)), BRAUN, 2)
	var x := _l if s.hochkant else _wunsch_feld.end.x + 12
	x = _pille(x, _o + 3, "pidi", str(dorf.freie_pidis()), "frei", Mal.CREME)
	var grenze := _re - (104.0 + zb) - 8
	# Planet 2: Turmuhr und Kasse stehen links neben den Sternen
	if dorf.hat_uhr() and dorf.zahl_bauten("uhr") > 0:
		grenze -= 62
		_male_uhr(Vector2(grenze + 31, _o + 30), 27, dorf.stunde())
		if Stand.linse:
			var st := dorf.stunde()
			Mal.schild(self, "%d:%02d" % [int(st), int(fmod(st, 1.0) * 60) / 5 * 5], Vector2(grenze + 31, _o + 74), 17)
	if Daten.planet >= 2 and (dorf.frei.has("laden") or dorf.taler > 0):
		var tb := 72.0 + Mal.breite(str(dorf.taler), 27)
		grenze -= tb + 8
		_pille(grenze + 8, _o + 3, "d_taler", str(dorf.taler), "", Color(1, .93, .62) if dorf.taler < int(P2.KASSE) else Color(1, .8, .76))
	for e: Array in _bedarf_jetzt:
		var bild := "pidi" if e[0] == "pidi" else "d_" + str(e[0])
		var fehlt := int(e[1]) < int(e[2])
		var zusatz := "/ %d" % int(e[2]) if fehlt else ""
		if x + 72 + Mal.breite(str(e[1]), 27) + (Mal.breite(zusatz, 19, Mal.text_) + 6 if fehlt else 26.0) > grenze: break
		if fehlt: x = _pille(x, _o + 3, bild, str(e[1]), zusatz, Color(1, .8, .76), Mal.ROT)
		else: x = _pille(x, _o + 3, bild, str(e[1]), "", Mal.CREME, Mal.TINTE, true)

## Uhr mit Zeigern: Der Tag läuft von 7 bis 19 Uhr. Ist der Laden offen, hat sie einen grünen Rand
func _male_uhr(m: Vector2, r: float, stunde: float) -> void:
	draw_circle(m + Vector2(0, 3), r + 1, Color(.45, .33, .22, .5))
	draw_circle(m, r, Color(.3, .62, .25) if dorf.laden_offen() else BRAUN)
	draw_circle(m, r - 4, Mal.CREME)
	for i in 12:
		var v := Vector2.UP.rotated(i * TAU / 12)
		draw_line(m + v * (r - 9 if i % 3 == 0 else r - 7), m + v * (r - 5), Mal.TINTE, 2.5 if i % 3 == 0 else 1.5, true)
	var kl := Vector2.UP.rotated(fmod(stunde, 12.0) / 12.0 * TAU)
	var gr := Vector2.UP.rotated(fmod(stunde, 1.0) * TAU)
	draw_line(m, m + gr * (r - 8), Mal.BLAU, 3, true)
	draw_line(m, m + kl * (r - 14), Mal.TINTE, 4.5, true)
	draw_circle(m, 3.5, Mal.ROT)

## Wunsch-Band: Pidi, ein Satz, Fortschritt, Stern als Lohn. Darunter eine Sprechblase, wenn etwas klemmt
func _male_wunsch() -> void:
	var s := insel
	var f := _wunsch_feld
	var blitz := wunsch_blitz > 0
	Mal.kasten(self, Rect2(f.position + Vector2(26, 4), f.size - Vector2(26, 8)).grow(4 * sin(wunsch_blitz * 12) if blitz else 0.0), Color(1, .9, .4) if blitz else Mal.CREME, 32, 4, 5)
	Mal.kasten(self, Rect2(f.position, Vector2(72, 72)), Color(.98, .9, .72), 36, 4, 5)
	Mal.mitte(self, "pidi", f.position + Vector2(36, 37), 56)
	var w := {}
	if dorf.wunsch < Daten.WUENSCHE.size(): w = Daten.WUENSCHE[dorf.wunsch]
	var text := _wunsch_text()
	var tb := f.size.x - 84 - 62
	var gr := 25
	while gr > 18 and Mal.breite(text, gr, Mal.text_) > tb: gr -= 1
	var soll := dorf.ziel(w) if not w.is_empty() else 0
	if Mal.breite(text, gr, Mal.text_) > tb:
		var hoch := Mal.text_.get_multiline_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, tb, 19, 2).y
		draw_multiline_string(Mal.text_, f.position + Vector2(84, 33 - hoch / 2 + Mal.text_.get_ascent(19)), text, HORIZONTAL_ALIGNMENT_LEFT, tb, 19, 2, Mal.TINTE)
	else: _links(text, f.position + Vector2(84, 28 if soll > 0 else 36), gr)
	# Fortschritt als Balken, bei Zahlen mit „hat von soll“ daneben
	if soll > 0 and Mal.breite(text, gr, Mal.text_) <= tb:
		var hat := dorf.stand(w)
		Mal.balken(self, Rect2(f.position + Vector2(84, 50), Vector2(minf(150, tb), 9)), hat / float(soll), Mal.GELB)
		if soll > 1: _links("%d von %d" % [hat, soll], f.position + Vector2(84 + minf(150, tb) + 10, 54), 17, BRAUN)
	Mal.mitte(self, "stern" if w.is_empty() else "stern_leer", Vector2(f.end.x - 36, f.position.y + 36), 44)
	var tipp := _tipp_jetzt
	if tipp.is_empty() or _tipp_feld.size.x == 0 or s.liste or s.jubel: return
	var tf := _tipp_feld
	# Sprechblase: kleine Spitze nach oben zum Pidi
	draw_colored_polygon(PackedVector2Array([tf.position + Vector2(22, 2), tf.position + Vector2(46, 2), tf.position + Vector2(26, -12)]), Color(1, .9, .8))
	Mal.kasten(self, tf, Color(1, .9, .8), 24, 3, 4)
	Mal.mitte(self, tipp[0], tf.position + Vector2(30, 24), 34)
	_links(tipp[1], tf.position + Vector2(54, 24), 21)
	# Pfeil: antippen, dann zeigt die Kamera die Stelle
	if tipp[2] != null:
		Mal.kasten(self, Rect2(tf.end.x - 44, tf.position.y + 6, 36, 36), Color(1, .6, .2), 18, 2, 2)
		s.male_pfeil(self, Vector2(tf.end.x - 25, tf.position.y + 24), 8, Color.WHITE)

func _gibt(knopf: String) -> bool:
	return insel.knoepfe.any(func(k: Dictionary) -> bool: return k.name == knopf)

func _male_zu() -> void:
	if not _gibt("zu"): return
	var k := _k if insel.gewaehlt != null and not insel.menue and not insel.liste else 1.0
	var m := insel.male_knopf(self, "zu", Color(1, .52, .4), int(27 * k))
	draw_line(m - Vector2(9, 9) * k, m + Vector2(9, 9) * k, Color.WHITE, 6 * k, true)
	draw_line(m - Vector2(9, -9) * k, m + Vector2(9, -9) * k, Color.WHITE, 6 * k, true)

func _male_tafel(titel := "", links := 0.0) -> void:
	Mal.kasten(self, tafel, Mal.CREME, 28, 5, 0)
	if titel != "": _links(titel, tafel.position + Vector2(_l + 14 + links, 40), 30, Mal.TINTE, Mal.titel)
	_male_zu()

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
		var einmal := (typ == Daten.WAHRZEICHEN or typ == "rampe") and dorf.zahl_alle(typ) > 0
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

## Kleine Karte direkt am Gebäude (auch für Bäume, Geschenke und Wolken): Bild, Name, eine Bildzeile, höchstens ein Satz, Knöpfe mit Bild
func _male_karte() -> void:
	var s := insel
	var k := _k
	var breit := float(_plan.breit)
	# Zeiger zum Gebäude: Dreieck von der Kartenkante, die dem Gebäude am nächsten liegt
	var a := s.bild_von(_plan.anker) + Vector2(0, -34 * s.zoom)
	var innen := Vector2(clampf(a.x, tafel.position.x + 34, tafel.end.x - 34), clampf(a.y, tafel.position.y + 34, tafel.end.y - 34))
	if not tafel.has_point(a):
		var v := (a - innen).normalized()
		var spitze := innen + v * minf((a - innen).length(), 52 * k)
		draw_colored_polygon(PackedVector2Array([innen + v.orthogonal() * 17 * k, spitze, innen - v.orthogonal() * 17 * k]), Mal.CREME)
	Mal.kasten(self, tafel, Mal.CREME, int(24 * k), 5, 8)
	Mal.basis = Transform2D(0.0, Vector2(k, k), 0.0, tafel.position)
	draw_set_transform_matrix(Mal.basis)
	# Kopf: Bild in einem grünen Feld, Name, eine Zeile in Bildern
	Mal.flaeche(self, Rect2(14, 14, 72, 72), Color(.66, .85, .5), 16)
	var name_ := ""
	var y := float(_plan.kopf)
	if s.gewaehlt is int:
		name_ = "Wolke"
		Mal.mitte(self, "wolke", Vector2(50, 50), 34)
		# Darunter: was dort wächst, und ein Geschenk
		var kx := 100.0
		for d in dorf.unter_wolke(int(s.gewaehlt)):
			Mal.mitte(self, "d_" + d, Vector2(kx + 15, 64), 30)
			kx += 34
		draw_texture_rect(Mal.bild("n_geschenk"), Rect2(kx - 8, 28, 48, 64), false)
	elif s.gewaehlt is Dorf.Natur:
		var o: Dorf.Natur = s.gewaehlt
		name_ = str(Daten.NATUR[o.typ].name)
		draw_texture_rect(Mal.bild("n_" + o.typ), Rect2(20, 2, 60, 80), false)
		if o.typ == "teich": _links("Hier schwimmen Enten", Vector2(100, 64), 18, BRAUN)
		elif o.typ != "geschenk": _links("Wächst nach", Vector2(100, 64), 18, BRAUN)
	else:
		var b: Dorf.Bau = s.gewaehlt
		var D: Dictionary = Daten.BAUTEN[b.typ]
		name_ = str(D.name)
		_male_haus(b.typ, b.stufe, Vector2(50, 50), 66, Color.WHITE if b.fertig else Color(1, 1, 1, .5))
		_male_kopfzeile(b, D)
	var gr := 25
	while gr > 17 and Mal.breite(name_, gr) > breit - 100 - 34: gr -= 1
	_links(name_, Vector2(100, 34), gr, Mal.TINTE, Mal.titel)
	# Höchstens ein Satz, nur wenn etwas klemmt. Der Pfeil führt zur Ursache
	if not _klemmt_jetzt.is_empty():
		var farbe: Color = _klemmt_jetzt[3]
		Mal.flaeche(self, Rect2(12, y, breit - 24, 44), Color(farbe, .16), 22)
		var tx := 28.0
		if str(_klemmt_jetzt[0]) != "":
			Mal.mitte(self, str(_klemmt_jetzt[0]), Vector2(36, y + 22), 30)
			tx = 58.0
		_links(str(_klemmt_jetzt[1]), Vector2(tx, y + 22), 20, farbe.darkened(.15))
		if _klemmt_jetzt[2] != null:
			Mal.flaeche(self, Rect2(breit - 52, y + 5, 34, 34), Color(1, .6, .2), 17)
			s.male_pfeil(self, Vector2(breit - 34, y + 22), 8, Color.WHITE)
		y += float(_plan.klemmt)
	_male_inhalt(y)
	Mal.basis = Transform2D.IDENTITY
	draw_set_transform_matrix(Mal.basis)
	_male_zu()
	if s.gewaehlt is int:
		var geht := dorf.kann_entdecken(int(s.gewaehlt))
		var m := s.male_knopf(self, "t_wolke", Mal.GRUEN if geht else Color(.82, .82, .8), int(22 * k))
		Mal.schreib(self, "Wegpusten", m, int(28 * k), Color.WHITE, int(7 * k))
	elif s.gewaehlt is Dorf.Bau:
		_male_bleche(s.gewaehlt)
		_male_taten(s.gewaehlt, Daten.BAUTEN[(s.gewaehlt as Dorf.Bau).typ])

## Zeile unter dem Namen: Rezept, was die Hütte sammelt, Stufe als Sterne
func _male_kopfzeile(b: Dorf.Bau, D: Dictionary) -> void:
	var x := 100.0
	var y := 64.0
	if not b.fertig: _links("Baustelle", Vector2(x, y), 18, BRAUN)
	elif dorf.ist_werk(b):
		var re := dorf.rezept(b)
		var teile := 0
		for d: String in re.rein: teile += int(re.rein[d])
		var z := 27.0 if teile <= 5 else 22.0
		for d: String in re.rein:
			for i in int(re.rein[d]):
				Mal.mitte(self, "d_" + d, Vector2(x + z / 2, y), z, Color.WHITE if int(b.rein.get(d, 0)) > i else Color(1, 1, 1, .4))
				x += z
			x += 4
		draw_line(Vector2(x + 2, y), Vector2(x + 18, y), BRAUN, 4)
		insel.male_pfeil(self, Vector2(x + 22, y), 7, BRAUN)
		x += 36
		for d: String in re.raus:
			if int(re.raus[d]) > 3:
				# ein ganzes Blech: Zahl und Bild
				Mal.schreib(self, str(int(re.raus[d])), Vector2(x + 14, y), 24, Mal.TINTE)
				Mal.mitte(self, "d_" + d, Vector2(x + 44, y), 27)
				continue
			for i in int(re.raus[d]):
				Mal.mitte(self, "d_" + d, Vector2(x + 13, y), 27)
				x += 27
	elif dorf.ist_laden(b):
		# Preisschild: 1 Keks kostet 2 Taler
		Mal.schreib(self, "1", Vector2(x + 8, y), 22, Mal.TINTE)
		Mal.mitte(self, "d_" + str(D.verkauft), Vector2(x + 32, y), 27)
		Mal.schreib(self, "=", Vector2(x + 58, y), 22, BRAUN)
		Mal.schreib(self, str(int(D.preis)), Vector2(x + 80, y), 22, Mal.TINTE)
		Mal.mitte(self, "d_taler", Vector2(x + 104, y), 27)
	elif b.typ == "uhr": _links("Zeigt, wie spät es ist", Vector2(x, y), 18, BRAUN)
	elif dorf.ist_sammler(b):
		var da := {}
		for o in dorf.sammelbar(b): da[Daten.NATUR[o.typ].gibt] = true
		for d: String in D.sammelt:
			Mal.mitte(self, "d_" + d, Vector2(x + 14, y), 28, Color.WHITE if da.has(d) else Color(1, 1, 1, .3))
			x += 32
	elif b.typ == "haus" or b.typ == Daten.WAHRZEICHEN:
		for i in dorf.hoechste_stufe(b.typ):
			Mal.mitte(self, "stern" if i < b.stufe else "stern_leer", Vector2(x + 14, y), 30)
			x += 32
	elif dorf.ist_lager(b) and b != dorf.kapsel:
		var frei := maxi(dorf.kisten_gesamt() - dorf.kisten_benutzt(), 0)
		Mal.mitte(self, "z_kiste", Vector2(x + 13, y), 26)
		_links(("%d Reihen frei" if Daten.GRENZE > 20 else "%d frei") % frei, Vector2(x + 32, y), 19, BRAUN if frei > 0 else Mal.ROT)
	elif D.has("schmuck"): _links("Macht das Dorf schön", Vector2(x, y), 18, BRAUN)
	elif D.has("quelle"): _links("Kommt von selbst", Vector2(x, y), 18, BRAUN)
	elif b.typ == "rampe": _links("Die Rakete ist unterwegs" if dorf.gestartet else "Auf zu Planet %d" % (Daten.planet + 1), Vector2(x, y), 18, BRAUN)

## Mittelteil der Karte, ab der Höhe y (in Kartenmaßen)
func _male_inhalt(y: float) -> void:
	var s := insel
	var x := 16.0
	var breit := float(_plan.breit)
	if s.gewaehlt is int:
		# Preis als Stücke: volle sind schon im Lager
		var k := dorf.kosten_wolke(int(s.gewaehlt))
		for d: String in k:
			Mal.stuecke(self, Vector2(x + 4, y + 2), d, int(k[d]), dorf.verfuegbar(d), 27)
			y += Mal.stuecke_gr(int(k[d]), 27).y + 8
		return
	if s.gewaehlt is Dorf.Natur:
		var o: Dorf.Natur = s.gewaehlt
		var N: Dictionary = Daten.NATUR[o.typ]
		if o.typ == "geschenk":
			var inhalt: Dictionary = Daten.WOLKEN[dorf.zone[o.feld.y * Dorf.G + o.feld.x] - 1].fund
			var kx := x
			for d: String in inhalt:
				Mal.kiste(self, Vector2(kx + 58, y + 28), {d: int(inhalt[d])}, 20)
				kx += 124
		elif str(N.gibt) != "": Mal.stuecke(self, Vector2(x + 4, y + 2), N.gibt, int(N.voll), o.stueck, 38)
		return
	var b: Dorf.Bau = s.gewaehlt
	var D: Dictionary = Daten.BAUTEN[b.typ]
	if b.baustelle:
		# Was liegt schon da, was fehlt noch?
		var ko := dorf.kosten(b)
		for d: String in ko:
			Mal.stuecke(self, Vector2(x + 4, y + 2), d, int(ko[d]), int(b.geliefert.get(d, 0)), 27)
			y += Mal.stuecke_gr(int(ko[d]), 27).y + 8
		if not b.fertig: return
	if dorf.ist_haus(b):
		# Bewohner, darunter der Korb: Früchte, ab Stufe 2 Saft, ab Stufe 3 Kuchen
		for i in dorf.plaetze(b): Mal.mitte(self, "pidi", Vector2(x + 24 + i * 46, y + 22), 44, Color.WHITE if i < b.bewohner else Color(1, 1, 1, .25))
		var soll := dorf.korb_soll(b)
		Mal.flaeche(self, Rect2(12, y + 48, breit - 24, 40), Color(.93, .84, .66), 14)
		var kx := x + 4
		# Früchte der Reihe nach: erst die erste Sorte, dann die zweite. Leere Plätze zeigen blass die erste Sorte
		var a := int(b.rein.get(Daten.FRUCHT[0], 0))
		var be := int(b.rein.get(Daten.FRUCHT[1], 0)) if Daten.FRUCHT.size() > 1 else 0
		var zahl := 0
		for art: String in soll: zahl += int(soll[art])
		var z := minf(28, (breit - 44 - 10.0 * (soll.size() - 1)) / zahl)
		for i in int(soll.frucht):
			var bild := "d_" + (Daten.FRUCHT[0] if i < a or i >= a + be else Daten.FRUCHT[1])
			draw_texture_rect(Mal.bild(bild), Rect2(kx, y + 68 - z / 2, z, z), false, Color.WHITE if i < a + be else Color(1, 1, 1, .28))
			kx += z
		kx += 10
		for art: String in Daten.KORB:
			if not soll.has(art): continue
			Mal.stuecke(self, Vector2(kx, y + 68 - z / 2), art, int(soll[art]), int(b.rein.get(art, 0)), z)
			kx += int(soll[art]) * z + 10
		y += 92
	if dorf.ist_lager(b):
		# Alle Waren des Dorfes als Zwanzigerfeld: zwei Zehnerkisten je Sorte
		var dinge := _lagerdinge()
		for i in dinge.size():
			var d := dinge[i]
			var n := dorf.vorrat(d)
			if Daten.GRENZE > 20:
				# Hunderterfeld: zehn Reihen zu zehn, jede volle Reihe ist ein Zehner
				var o2 := Vector2(x + (i % 3) * (breit - 24) / 3, y + floorf(i / 3.0) * 54)
				Mal.mitte(self, "d_" + d, o2 + Vector2(14, 16), 30)
				Mal.schreib(self, str(n), o2 + Vector2(22, 40), 20, Mal.TINTE)
				_male_hunderter(o2 + Vector2(50, 2), n)
				continue
			var o := Vector2(x + (i % 2) * (breit - 24) / 2, y + floorf(i / 2.0) * 36)
			Mal.mitte(self, "d_" + d, o + Vector2(14, 16), 30)
			Mal.schreib(self, str(n), o + Vector2(46, 16), 22, Mal.TINTE)
			Mal.kiste(self, o + Vector2(96, 16), {d: mini(n, 10)}, 10)
			Mal.kiste(self, o + Vector2(155, 16), {d: maxi(n - 10, 0)}, 10)
	elif dorf.ist_sammler(b):
		# Je Sorte eine Kiste, leer und blass, wenn noch nichts da ist
		var kx := x
		var z := 17.0
		for d: String in D.sammelt:
			Mal.mitte(self, "d_" + d, Vector2(kx + 46, y + 14), 26, Color.WHITE if b.lager.has(d) else Color(1, 1, 1, .4))
			Mal.kiste(self, Vector2(kx + 46, y + 52), {d: b.lager.get(d, 0)}, z)
			kx += 5 * z + 6 + 8
	elif dorf.ist_werk(b):
		# Fortschritt, darunter die fertige Ware als Zehnerkiste mit Zahl
		if D.has("bleche"): y += 92      # darüber liegen die Knöpfe für die Bleche
		Mal.balken(self, Rect2(x, y + 2, breit - 32, 10), b.uhr / float(dorf.rezept(b).dauer), Mal.GRUEN)
		if dorf.fasst(b) > Dorf.KISTE:
			# Backstube: drei Zehnerkisten, 30 Kekse passen hinein
			var n := dorf.ware(b)
			var ding := str(D.backt)
			for i in 3: Mal.kiste(self, Vector2(x + 40 + i * 82, y + 46), {ding: clampi(n - i * 10, 0, 10)}, 14)
		else: Mal.kiste(self, Vector2(x + 62, y + 46), b.lager, 22)
		Mal.schreib(self, str(dorf.ware(b)), Vector2(breit - 44, y + 46), 30, Mal.TINTE)
	elif dorf.ist_laden(b):
		# Auslage als Zehnerkiste, daneben die Kasse. Darunter rechnet der Laden den letzten Verkauf vor
		var ding := str(D.verkauft)
		var da := int(b.rein.get(ding, 0))
		Mal.kiste(self, Vector2(x + 44, y + 26), {ding: mini(da, 10)}, 15)
		Mal.schreib(self, str(da), Vector2(x + 106, y + 26), 24, Mal.TINTE)
		Mal.mitte(self, "d_taler", Vector2(x + 158, y + 26), 36)
		Mal.schreib(self, str(dorf.taler), Vector2(x + 204, y + 19), 26, Mal.TINTE)
		Mal.balken(self, Rect2(x + 180, y + 38, breit - 32 - 180, 8), dorf.taler / float(P2.KASSE), Mal.GELB)
		Mal.flaeche(self, Rect2(12, y + 60, breit - 24, 54), Color(.93, .84, .66), 14)
		var v: Dictionary = s.verkauf.get(b.id, {})
		if v.is_empty(): _links("Offen von %d bis %d Uhr" % [int(P2.LADEN_AUF), int(P2.LADEN_ZU)], Vector2(x + 12, y + 87), 19, BRAUN)
		else:
			var zwei := Stand.linse and int(v.zurueck) > 0
			var zy := y + (75.0 if zwei else 87.0)
			Mal.mitte(self, "d_" + ding, Vector2(x + 22, zy), 26)
			_links("%d · %d = %d" % [v.zahl, v.einzel, v.preis], Vector2(x + 42, zy), 22, Mal.TINTE, Mal.titel)
			Mal.mitte(self, "d_taler", Vector2(x + 52 + Mal.breite("%d · %d = %d" % [v.zahl, v.einzel, v.preis], 22), zy), 26)
			if zwei: _links("Rückgeld: %d − %d = %d" % [v.gezahlt, v.preis, v.zurueck], Vector2(x + 12, y + 100), 18, BRAUN)
	elif D.has("quelle"): Mal.stuecke(self, Vector2(x + 4, y + 2), D.quelle, 5, int(b.lager.get(D.quelle, 0)), 40)
	elif b.typ == "rampe":
		var tank: Dictionary = D.tank
		var kx := x
		for d: String in tank:
			Mal.kiste(self, Vector2(kx + 58, y + 30), {d: int(b.rein.get(d, 0))}, 20)
			kx += 124

## Hunderterfeld im Kleinen: 10 Reihen zu 10, gefüllt von oben links
func _male_hunderter(o: Vector2, n: int) -> void:
	Mal.flaeche(self, Rect2(o - Vector2(3, 3), Vector2(52, 52)), Color(.82, .7, .5), 6)
	for i in 100:
		var p := o + Vector2((i % 10) * 4.6 + (1.0 if i % 10 >= 5 else 0.0), (i / 10) * 4.6)
		draw_rect(Rect2(p, Vector2(3.8, 3.8)), Color(.96, .55, .2) if i < n else Color(.97, .9, .74))

## Backbleche zur Wahl: Jedes zeigt sein Feld aus Reihen und Spalten, darunter die Malaufgabe. Mit der Mathe-Linse auch das Ergebnis
func _male_bleche(b: Dorf.Bau) -> void:
	if not _gibt("blech0"): return
	var k := _k
	var l: Array = Daten.BAUTEN[b.typ].bleche
	for i in l.size():
		var t: Dictionary = l[i]
		var frei := dorf.blech_frei(b, i)
		var m := insel.male_knopf(self, "blech%d" % i, Color(1, .86, .3) if b.blech == i else (Color(.99, .93, .78) if frei else Color(.87, .85, .8)), int(14 * k))
		var z := minf(11.0, 44.0 / int(t.reihen)) * k
		var feld := Vector2(int(t.spalten), int(t.reihen)) * z
		Mal.flaeche(self, Rect2(m + Vector2(-feld.x / 2 - 4 * k, -14 * k - feld.y / 2 - 4 * k), feld + Vector2(8, 8) * k), Color(.55, .58, .64) if frei else Color(.7, .7, .7), int(5 * k))
		for r in int(t.reihen):
			for sp in int(t.spalten):
				Mal.mitte(self, "d_" + str(Daten.BAUTEN[b.typ].backt), m + Vector2(-feld.x / 2 + (sp + .5) * z, -14 * k - feld.y / 2 + (r + .5) * z), z * 1.05, Color.WHITE if frei else Color(1, 1, 1, .35))
		var text := "%d · %d" % [int(t.reihen), int(t.spalten)]
		if Stand.linse and frei: text += " = %d" % (int(t.reihen) * int(t.spalten))
		Mal.schreib(self, text, m + Vector2(0, 27 * k), int(17 * k), Mal.TINTE if frei else Color(.5, .5, .5))
		if not frei: Mal.mitte(self, "z_schloss", m + Vector2(0, -14 * k), 34 * k)

## Knöpfe der Karte mit Bild: Ausbauen mit Preis, Pause, Versetzen, Abreißen
func _male_taten(b: Dorf.Bau, D: Dictionary) -> void:
	var s := insel
	var k := _k
	for n in _taten:
		var farbe := Color(.99, .93, .78)
		if n == "start": farbe = Mal.GRUEN
		if n == "ausbau": farbe = Color(1, .86, .3) if dorf.kann_ausbauen(b) == "" else Color(.87, .85, .8)
		if n == "abriss" and _abriss > 0: farbe = Color(1, .5, .45)
		var m := s.male_knopf(self, "t_" + n, farbe, int(18 * k))
		match n:
			"start": Mal.schreib(self, "Start!", m, int(28 * k), Color.WHITE, int(7 * k))
			"ausbau":
				# Hammer mit Pfeil nach oben, darunter der Preis der nächsten Stufe
				Mal.mitte(self, "z_hammer", m + Vector2(-12, -14) * k, 36 * k)
				draw_colored_polygon(PackedVector2Array([m + Vector2(10, -16) * k, m + Vector2(26, -16) * k, m + Vector2(18, -30) * k]), Mal.TINTE)
				draw_line(m + Vector2(18, -17) * k, m + Vector2(18, -2) * k, Mal.TINTE, 5 * k)
				Mal.basis = Transform2D(0.0, Vector2(k, k), 0.0, m)
				draw_set_transform_matrix(Mal.basis)
				_male_kosten((D.stufen as Array)[b.stufe - 1], Vector2(0, 20), 17)
				Mal.basis = Transform2D.IDENTITY
				draw_set_transform_matrix(Mal.basis)
			"an":
				if b.an:
					draw_rect(Rect2(m + Vector2(-13, -15) * k, Vector2(9, 30) * k), BRAUN)
					draw_rect(Rect2(m + Vector2(4, -15) * k, Vector2(9, 30) * k), BRAUN)
				else: s.male_pfeil(self, m + Vector2(2, 0), 17 * k, Mal.GRUEN)
			"versetzen":
				for w in 4:
					var v := Vector2.RIGHT.rotated(w * PI / 2)
					draw_line(m, m + v * 17 * k, BRAUN, 5 * k)
					draw_colored_polygon(PackedVector2Array([m + v * 26 * k, m + (v * 15 + v.orthogonal() * 8) * k, m + (v * 15 - v.orthogonal() * 8) * k]), BRAUN)
			"abriss":
				Mal.mitte(self, "z_schaufel", m, 46 * k)
				if _abriss > 0: Mal.schreib(self, "?", m + Vector2(24, -18) * k, int(28 * k), Color.WHITE, int(7 * k))

## Hinter den Sternen: Wünsche, Knobelziele, Ton, Mathe-Linse, Planetenkarte
func _male_liste() -> void:
	_male_tafel()
	var x := tafel.position.x + 28
	var y := tafel.position.y + 44
	_links("Sterne: %d" % dorf.sterne, Vector2(x, y), 30, Mal.TINTE, Mal.titel)
	y += 52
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
	insel.male_ton(self)
	var m := insel.male_knopf(self, "lupe", Color(.6, .9, 1) if Stand.linse else Color(.99, .93, .78), 18)
	Mal.mitte(self, "z_lupe", m, 44)
	m = insel.male_knopf(self, "karte", Color(.6, .9, 1), 22)
	Mal.schreib(self, "Zur Planetenkarte", m, 24, Mal.TINTE)

func _male_jubel() -> void:
	Mal.kasten(self, tafel, Mal.CREME, 30, 6, 8)
	var m := tafel.get_center()
	Mal.schreib(self, "Geschafft!", Vector2(m.x, tafel.position.y + 64), 56, Mal.GELB, 12)
	for i in 3: Mal.mitte(self, "stern", Vector2(m.x - 80 + i * 80, tafel.position.y + 150 - (14 if i == 1 else 0)), 76, Color.WHITE, Vector2.ONE, (i - 1) * .2)
	Mal.schreib(self, "Die Rakete fliegt zu Planet %d." % (Daten.planet + 1), Vector2(m.x, tafel.position.y + 222), 24, Mal.TINTE, 0, Mal.text_)
	Mal.schreib(self, "Dein Dorf bleibt. Bau weiter!", Vector2(m.x, tafel.position.y + 258), 24, Mal.TINTE, 0, Mal.text_)
	var k := insel.male_knopf(self, "weiter", Mal.GRUEN, 24)
	Mal.schreib(self, "Weiter bauen", k, 30, Color.WHITE, 8)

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
			var rein: Dictionary = dorf.rezept(b).rein
			for d: String in rein:
				if int(b.rein.get(d, 0)) >= int(rein[d]): continue
				if d == "wasser" and dorf.zahl_bauten("brunnen") == 0: knapp = ["d_wasser", "Wasser fehlt. Baue einen Brunnen!"]
				elif d != "wasser" and dorf.vorrat(d) == 0: knapp = ["d_" + d, "%s. %s" % [Daten.fehlt(d), "Sammle mehr davon!" if dorf.ist_roh(d) else "Stell mehr davon her!"]]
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
			if zu: return ["weg", "Zugebaut: %s. Versetze ein Gebäude!" % Daten.fehlt(d), zu.feld]
	if hunger:
		# Wo wächst noch Obst, an das keine Sammelhütte heranreicht?
		for d in Daten.FRUCHT:
			var o := dorf.ohne_huette(d)
			if o and dorf.frei.has("sammler"): return ["d_" + d, "Hunger! Hier fehlt noch eine Sammelhütte.", o.feld]
		if Daten.planet == 1: return ["d_apfel", "Die Pidis haben Hunger. Sammle mehr Früchte!"]
		return ["d_keks", "Die Pidis haben Hunger. Backe mehr Kekse!" if dorf.zahl_bauten("back") > 0 else "Die Pidis haben Hunger. Kekse backt die Backstube."]
	if voll and dorf.stau() and dorf.frei.has("lager"): return ["z_kiste", "Das Lager ist voll. Baue noch ein Lager!"]
	if voll and dorf.stau() and dorf.frei.has("regal"): return ["z_kiste", "Das Regal ist voll. Baue noch ein Regal!"]
	# Nur wenn wirklich niemand frei ist: Kurz nach dem Laden sind die freien Pidis noch auf dem Weg zur Arbeit
	if pidi and dorf.freie_pidis() == 0 and dorf.frei.has("haus"): return ["pidi", "Es fehlen Pidis. Baue ein Haus!"]
	if pidi and dorf.freie_pidis() == 0: return ["pidi", "Es fehlen Pidis. Tippe auf eine Hütte: Pause"]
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
			if dorf.verfuegbar(kd) < int(k[kd]): return ["d_" + kd, "Die Wolke kostet %d %s." % [int(k[kd]), Daten.DING_NAME[kd]]]
	return []
