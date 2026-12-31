class_name Korbspiel
extends Spielzeug
## Spielzeug 1: der Apfelkorb mit zehn Mulden (zwei Reihen zu fünf). Einen Ast antippen: Seine Äpfel fallen in den Korb.
## Was nicht mehr hineinpasst, kullert zum Igel. Genau gefüllt gibt es einen Zettel in Pidi-Schrift. Regeln: Probe.Korb
const C := .17                    # Abstand der Mulden im Modell
var k: Probe.Korb
var liegt: Array[bool] = []       # welche Mulden man schon belegt sieht
var plaetze: Array[Vector2] = []  # Mitte jedes Astes
var e := 300.0                    # Punkte je Einheit: Äste
var ek := 400.0                   # Korb
var korb_ort := Vector2.ZERO
var wuchs: Array[float] = []      # je Ast: Sekunden, seit er nachgewachsen ist
var ruck: Array[float] = []       # je Ast: Sekunden seit dem Schütteln
var _alt: Array[int] = []
var _fliegen := 0                 # Äpfel in der Luft
var _wartet := false              # Korb ist voll, die letzten Äpfel fliegen noch
var _voll := -1.0                 # Sekunden, seit alle Äpfel im vollen Korb liegen
var _zettel := {}
var _rein := 1.0                  # der neue Korb rutscht herein: 0 bis 1
var gefuellt := 0                 # Körbe in diesem Besuch

func _ready() -> void:
	super()
	stelle_aufgabe("korb")
	k = probe.korb_spiel()
	for i in Probe.Korb.PLAETZE:
		wuchs.append(9.0)
		ruck.append(9.0)
		_alt.append(k.aeste[i])
	_neuer_korb()

func _neuer_korb() -> void:
	liegt.clear()
	for i in 10: liegt.append(i < k.vor)

func ordne() -> void:
	plaetze.clear()
	if hochkant:
		e = 280
		ek = 400
		korb_ort = Vector2(g.x / 2, g.y - r.w - 270)
		var weit := clampf((korb_ort.y - C * ek - r.y - 190 - 170) / 2, 180, 260)      # die Äste verteilen sich über den Platz bis zum Korb
		for i in 6: plaetze.append(Vector2(g.x * (.27 + .46 * (i % 2)), r.y + 250 + (i / 2) * (weit - 30)))
	else:
		e = 290
		ek = 400
		korb_ort = Vector2(g.x / 2, g.y - r.w - 150)
		for i in 6: plaetze.append(Vector2(g.x * (.2 + .3 * (i % 3)), r.y + 162 + (i / 3) * 158.0))

func _mulde(i: int) -> Vector2: return korb_ort + Vector2((i % 5 - 2) * C, (i / 5 - .5) * C) * ek

func _apfel_am_ast(i: int, j: int, n: int) -> Vector2: return plaetze[i] + Vector2((j - (n - 1) / 2.0) * .16 * e, .055 * e + 19)

func schritt(dt: float) -> void:
	k.tick(dt)
	for i in Probe.Korb.PLAETZE:
		wuchs[i] += dt
		ruck[i] += dt
		if k.aeste[i] != _alt[i]:
			if k.aeste[i] > 0:
				wuchs[i] = 0.0
				Klang.spiele("plopp", -14, 1.7)
			_alt[i] = k.aeste[i]
	_rein = minf(1, _rein + dt * 3)
	if _wartet and _fliegen == 0 and _voll < 0:
		# Alle Äpfel sind gelandet
		_voll = 0.0
		_zettel = {}
		if k.sauber():
			var teile := k.teile.duplicate()
			teile.sort()
			teile.reverse()
			_zettel = {art = "korb", teile = teile, summe = 10}
			pruef("FERTIG")
			Klang.spiele("sieg", -7)
			funke(korb_ort + Vector2(0, -60), 16)
		else: Klang.spiele("boing", -4)
	if _voll >= 0:
		_voll += dt
		if _voll > (2.1 if not _zettel.is_empty() else .9): _weg_damit()

## Der volle Korb geht ins Lager, ein leerer rutscht herein
func _weg_damit() -> void:
	var gut := probe.korb_voll(k)
	gefuellt += 1
	flieg("s_korb_voll", korb_ort, Vector2(r.x + 60, r.y + 48), .5, 150, 2 * C * ek + 40, Callable(), 0, 44)
	Klang.spiele("plopp", -3, .8)
	k.stelle(probe.aufgabe("korb"), false)
	_neuer_korb()
	_voll = -1.0
	_wartet = false
	_rein = 0.0
	# geschafft: zuklappen. Sonst steht ein neuer Korb da, für denselben Wunsch noch einmal
	sprich_ende(gut)
	if gut: fertig_seit = .8
	else: nochmal_seit = 0.0

func beim_schliessen() -> void:
	# Ein voller Korb, der noch dasteht, zählt
	if k.voll(): probe.korb_voll(k)

func beginn(p: Vector2) -> void:
	if not laeuft() or _wartet or _rein < 1: return
	for i in Probe.Korb.PLAETZE:
		var n := k.aeste[i]
		if n <= 0: continue
		var breit := (n * .16 + .24) * e
		if not Rect2(plaetze[i] + Vector2(-breit / 2, -44), Vector2(breit, 126)).has_point(p): continue
		_schuettle(i)
		return

func _schuettle(i: int) -> void:
	var n := k.aeste[i]
	var vorher := k.mulden
	var orte: Array[Vector2] = []
	for j in n: orte.append(_apfel_am_ast(i, j, n))
	var erg := k.lege(i)
	if erg.is_empty(): return
	_alt[i] = 0
	ruck[i] = 0.0
	Klang.spiele("klick", -4, 1.2)
	var rein := int(erg.rein)
	for j in n:
		_fliegen += 1
		if j < rein:
			var ziel := vorher + j
			flieg("d_apfel", orte[j], _mulde(ziel), .42, 50, 46, _gelandet.bind(ziel), j * .1, C * ek * .86)
		else:
			# passt nicht mehr: hüpft vom Korbrand zum Igel
			var rand := korb_ort + Vector2((2.6 + (j - rein) * .25) * C * ek, -C * ek * .9)
			flieg("d_apfel", orte[j], rand, .42, 50, 46, _zum_igel.bind(rand, j - rein), j * .1)
	if bool(erg.voll): _wartet = true

func _gelandet(ziel: int) -> void:
	liegt[ziel] = true
	_fliegen -= 1
	Klang.spiele("plopp", -6, .9 + ziel * .07)

func _zum_igel(von: Vector2, nr: int) -> void:
	Klang.spiele("boing", -10, 1.5)
	flieg("d_apfel", von, igel_ort() + Vector2(-70 + nr * 6, -40), .6, 110, 46, _gefressen, 0, 34)

func _gefressen() -> void:
	_fliegen -= 1
	igel_freut_sich()

func _draw() -> void:
	male_grund(Color(.56, .82, .98), Color(.84, .95, .98), .74 if hochkant else .7)
	var klein := e * .8
	# Krone: Polster hinter und zwischen den Ästen, sie wiegen sich leicht
	var polster: Array[Vector2] = []
	for i in plaetze.size():
		polster.append(plaetze[i] + Vector2(0, -56))
		polster.append(plaetze[i] + Vector2(-.34 * e * (1 if i % 2 else -1), -112))
	polster.append(Vector2(g.x * .5, r.y + 40))
	for i in polster.size():
		var ton := Color.WHITE.darkened(.05 * (i % 3))
		Spielbild.teil(self, "s_laub", polster[i] + Vector2(sin(zeit * .7 + i) * 3, 0), klein * (1.15 if i % 2 == 0 else .95), sin(zeit * .8 + i * 1.7) * .025, ton, Vector2(-1 if i % 4 == 1 else 1, 1))
	var tipp := -1
	var erster := int(probe.statistik.koerbe) == 0 and gefuellt == 0
	if not _wartet and _rein >= 1 and still > (2.0 if erster else 7.0): tipp = k.tipp()
	for i in plaetze.size():
		var n := k.aeste[i]
		if n <= 0: continue
		var m := plaetze[i]
		var auf := ease(minf(1, wuchs[i] * 4), .4)
		var wipp := sin(zeit * 1.9 + i * 1.3) * .03
		if i == tipp:
			# Tüftels Wink: Dieser Ast passt gut
			var hof := Vector2((n * .16 + .5) * e, 150)
			draw_texture_rect(Mal.weich(), Rect2(m + Vector2(0, 22) - hof / 2, hof), false, Color(1, .96, .45, .62 + .2 * sin(zeit * 5)))
			wipp += sin(zeit * 9) * .03
		Spielbild.teil(self, "s_zweig%d" % n, m, e, wipp, Color.WHITE, Vector2.ONE * auf)
		draw_set_transform(m, wipp, Vector2.ONE * auf)
		for j in n: Spielbild.apfel(self, _apfel_am_ast(i, j, n) - m, 46)
		draw_set_transform(Vector2.ZERO)
		if i == tipp and erster: male_zeiger(m + Vector2(0, -36))
	# Korb: rutscht herein, hüpft, wenn er voll ist
	var kp := korb_ort + Vector2((1 - ease(_rein, .3)) * g.x * .7, 0)
	var hupf := 0.0
	if _voll >= 0: hupf = absf(sin(minf(_voll, .6) / .6 * PI * 2)) * 16 * (1 - minf(_voll, .6) / .6)
	Mal.schatten(self, kp + Vector2(0, C * ek * 1.5), 5.6 * C * ek, .18)
	Spielbild.teil(self, "s_korb", kp - Vector2(0, hupf), ek)
	for i in 10:
		if liegt[i]: Spielbild.apfel(self, _mulde(i) + kp - korb_ort - Vector2(0, hupf), C * ek * .86)
	# so viele Äste sollen es sein
	if k.regel_teile > 0:
		for i in maxi(k.regel_teile, k.gelegt()):
			var f := Rect2(korb_ort.x + (i - k.regel_teile / 2.0) * 44 + 4, korb_ort.y - C * ek - 44, 36, 14)
			Mal.flaeche(self, f, Color(.5, .32, .14) if i < k.gelegt() and i < k.regel_teile else (Color(1, .6, .5) if i >= k.regel_teile else Color(1, 1, 1, .6)), 6)
	# Igel und Tüftel
	male_igel()
	var jubel := 1.0 if _voll >= 0 and not _zettel.is_empty() else 0.0
	Spielbild.pidi(self, Vector2(r.x + (92.0 if hochkant else 120.0), g.y - r.w - 34), 1.7, Probe.ton_von("tueftel"), zeit, "hoch" if tipp >= 0 else "", jubel, true, jubel)
	male_fluege()
	if _voll >= 0: male_zettel(_zettel, korb_ort + Vector2(0, -C * ek - 130), _voll - .25)
	_male_lernen()
	male_satz()
	male_ende()
	male_rahmen()

## Oben in der Mitte: Die Sammelhütte schaut zu. Drei Körbe, dann kann sie es selbst
func _male_lernen() -> void:
	if insel.dorf.zahl_bauten("sammler") == 0: return
	var gel: Dictionary = probe.gelernt.sammler
	var breit := 250.0
	var m := Vector2(r.x + 16 + breit / 2, r.y + 124) if not hochkant else Vector2(g.x - r.z - 16 - breit / 2, oben() + 40)
	Mal.kasten(self, Rect2(m - Vector2(breit / 2, 32), Vector2(breit, 64)), Mal.CREME, 26, 4, 5)
	Mal.mitte(self, Daten.bild("sammler"), m + Vector2(-breit / 2 + 44, -4), 62)
	if bool(gel.fertig):
		var st := probe.sterne("sammler")
		for i in 3: Mal.mitte(self, "stern" if i < st else "stern_leer", m + Vector2(-18 + i * 46, 0), 40)
	else:
		for i in Probe.LERN_RUNDEN:
			var da := i < int(gel.zahl)
			Mal.mitte(self, "s_korb_voll" if da else "s_korb", m + Vector2(-14 + i * 50, 0), 26, Color.WHITE if da else Color(1, 1, 1, .55))

func selbst() -> void:
	if _wartet or _rein < 1 or _fliegen > 0 or _voll >= 0: return
	var i := k.tipp()
	if i >= 0: _schuettle(i)
