class_name Horde
## Die laufende Horde. Rechnet nur, zeichnet nichts: So lässt sie sich ohne Bild testen.
signal passiert(was: String, wo: int, zahl: int)

enum {LAUF, SPRUNG, HALT}

class Pidi:
	var s := 0.0          # Weg entlang der Strecke
	var spur := 0.0       # seitlicher Versatz
	var tempo := 1.0
	var takt := 0.0
	var station := 0      # nächste Station
	var art := LAUF
	var pos := Vector2.ZERO
	var links := false
	var helm := false
	var von := Vector2.ZERO
	var nach := Vector2.ZERO
	var t := 0.0
	var dauer := 0.4
	var hoch := 60.0
	var danach := ""      # was nach dem Sprung geschieht
	var platz := 0

const TEMPO := 235.0
const SICHTBAR := 30              # mehr Pidis laufen nie gleichzeitig; die Zahl darüber stimmt trotzdem
var kurve: Curve2D
var laenge := 0.0
var teile: Array = []             # Teil je Station ("" = leer)
var orte: Array[float] = []       # Weg je Station
var pidis: Array[Pidi] = []
var wartend: Array[Dictionary] = []   # Pidis, die gleich erscheinen
var benutzt: Array[bool] = []     # Höhle schon ausgelöst?
var halter: Array[int] = []       # Pidis auf dem Weg zur Brücke
var steht: Array[int] = []        # Pidis, die schon halten
var an_bord := 0
var zahl := 0                     # Pidis, die noch mitlaufen oder an Bord sind
var laeuft := false
var ergebnis := -1                # -1 läuft noch, 0 an der Brücke gescheitert
var werte: Array[int] = []        # Zahl nach jeder Station (0 = Panne)
var genau: Array[bool] = []       # Station, an der jeder Pidi einzeln zu sehen ist (kleine Zahlen, + − ×)
var drin: Array[int] = []         # Pidis, die schon in der Maschine stecken
var panne := -1                   # Station, an der es nicht aufging
var endwert := 0
var _bord := 0
var zufall := RandomNumberGenerator.new()

func aufstellen(k: Curve2D, stationen: Array, wege: Array[float], anzahl: int) -> void:
	kurve = k
	laenge = k.get_baked_length()
	teile = stationen.duplicate()
	orte = wege
	pidis.clear()
	wartend.clear()
	benutzt.clear()
	halter.clear()
	steht.clear()
	werte = Level.schritte(anzahl, teile)
	genau.clear()
	drin.clear()
	var vor := anzahl
	for i in teile.size():
		benutzt.append(false)
		halter.append(0)
		steht.append(0)
		drin.append(0)
		genau.append(teile[i] == "" or (Level.schlicht(teile[i]) and vor <= SICHTBAR and werte[i] <= SICHTBAR))
		if werte[i] > 0: vor = werte[i]
	endwert = werte[-1] if not werte.is_empty() else anzahl
	panne = -1
	_bord = 0
	an_bord = 0
	zahl = anzahl
	laeuft = false
	ergebnis = -1
	zufall.seed = 11
	for i in mini(anzahl, SICHTBAR):
		var p := Pidi.new()
		p.s = 92.0 - i * 24.0 if anzahl < 5 else 100.0 - i * 21.0
		p.spur = [-20.0, 16.0, -6.0, 24.0, -14.0][i % 5]
		p.tempo = zufall.randf_range(.94, 1.06)
		p.takt = zufall.randf() * TAU
		p.pos = punkt(p.s, p.spur)
		pidis.append(p)

func punkt(s: float, spur: float) -> Vector2:
	var q := kurve.sample_baked(clampf(s, 0, laenge), true)
	if s < 0: q += -richtung(0) * -s
	var r := richtung(s)
	return q + Vector2(-r.y, r.x) * spur

func richtung(s: float) -> Vector2:
	var a := kurve.sample_baked(clampf(s - 6, 0, laenge - 12), true)
	var b := kurve.sample_baked(clampf(s + 6, 12, laenge), true)
	return (b - a).normalized()

func los() -> void: laeuft = true

func schritt(dt: float) -> void:
	for p in pidis: p.takt += dt * (11.0 if laeuft else 5.0) * p.tempo
	if not laeuft: return
	for i in range(wartend.size() - 1, -1, -1):
		wartend[i].zeit -= dt
		if wartend[i].zeit <= 0:
			var w := wartend[i]
			wartend.remove_at(i)
			_erscheinen(w)
	for p: Pidi in pidis.duplicate():
		match p.art:
			LAUF: _laufen(p, dt)
			SPRUNG: _springen(p, dt)
	_maschinen()
	if ergebnis < 0: _fertig()

## Formel-Maschinen und große Zahlen: Erst wenn die ganze Horde drin ist, kommt das Ergebnis heraus
func _maschinen() -> void:
	for i in teile.size():
		if teile[i] == "" or genau[i] or benutzt[i] or drin[i] == 0: continue
		var noch := false
		for p in pidis:
			if p.art != HALT and p.station <= i: noch = true
		for w in wartend:
			if int(w.station) < i: noch = true
		if noch: continue
		benutzt[i] = true
		if werte[i] == 0:
			panne = i
			zahl = 0
			passiert.emit("panne", i, 0)
			continue
		zahl = werte[i]
		var n := mini(werte[i], SICHTBAR)
		for k in n: wartend.append({zeit = .2 + k * minf(.11, 1.5 / n), art = "rohr", station = i})
		passiert.emit("maschine", i, zahl)

func _laufen(p: Pidi, dt: float) -> void:
	p.s += TEMPO * p.tempo * dt
	# leere Plätze überspringen
	while p.station < teile.size() and teile[p.station] == "": p.station += 1
	if p.station < teile.size():
		var i := p.station
		var teil: String = teile[i]
		var w := teil.substr(1).to_int()
		var rand := orte[i] - (74.0 if teil[0] == "-" and genau[i] else 52.0 if teil[0] != "+" or not genau[i] else 0.0)
		if p.s >= rand and not genau[i]:
			_sprung(p, punkt(orte[i], 0) + Vector2(0, -92), .34, 70, "rein")
			return
		if p.s >= rand:
			match teil[0]:
				"+":
					if not benutzt[i]:
						benutzt[i] = true
						for k in w: wartend.append({zeit = .06 + k * .11, art = "hoehle", station = i})
					p.station += 1
				"x":
					if not benutzt[i]: benutzt[i] = true
					_sprung(p, punkt(orte[i], 0) + Vector2(0, -92), .34, 70, "rohr")
					return
				"-":
					if halter[i] < w:
						p.platz = halter[i]
						halter[i] += 1
						p.helm = true
						_sprung(p, halteplatz(i, p.platz), .42, 80, "halten")
						return
					if steht[i] < w:
						p.s = minf(p.s, rand + 1)   # warten, bis die Brücke hält
					elif p.s > orte[i] + 74:
						p.station += 1
	if p.s >= laenge - 46:
		_sprung(p, ziel(), .4, 90, "rakete")
		return
	p.pos = punkt(p.s, p.spur)
	p.links = richtung(p.s).x < -.15

func ziel() -> Vector2: return kurve.sample_baked(laenge, true) + Vector2(0, -78)

func halteplatz(i: int, k: int) -> Vector2:
	var n: int = maxi(1, (teile[i] as String).substr(1).to_int())
	var je := ceili(n / 2.0)
	var reihe := k % 2
	var stelle := floori(k / 2.0)
	var breit := 42.0 if je > 1 else 0.0
	return punkt(orte[i] + lerpf(-breit, breit, float(stelle) / maxf(1, je - 1)), -40.0 if reihe == 0 else 44.0)

func _sprung(p: Pidi, wohin: Vector2, dauer: float, hoch: float, danach: String) -> void:
	p.art = SPRUNG
	p.von = p.pos
	p.nach = wohin
	p.t = 0
	p.dauer = dauer
	p.hoch = hoch
	p.danach = danach
	passiert.emit("huepf", p.station, zahl)

func _springen(p: Pidi, dt: float) -> void:
	p.t += dt / p.dauer
	var x := minf(1, p.t)
	p.pos = p.von.lerp(p.nach, x) + Vector2(0, -sin(x * PI) * p.hoch)
	if p.t < 1: return
	match p.danach:
		"weg":
			p.art = LAUF
			p.pos = p.nach
		"rohr":
			pidis.erase(p)
			var w: int = (teile[p.station] as String).substr(1).to_int()
			zahl -= 1
			for k in w: wartend.append({zeit = .1 + k * .13, art = "rohr", station = p.station})
		"rein":
			pidis.erase(p)
			drin[p.station] += 1
		"halten":
			p.art = HALT
			p.pos = p.nach
			steht[p.station] += 1
			zahl -= 1
			passiert.emit("halten", p.station, zahl)
		"rakete":
			pidis.erase(p)
			_bord += 1
			var alle := mini(endwert, SICHTBAR)
			an_bord = endwert if _bord >= alle else maxi(1, roundi(float(endwert) * _bord / alle))
			passiert.emit("rakete", -1, an_bord)

func _erscheinen(w: Dictionary) -> void:
	var p := Pidi.new()
	var i: int = w.station
	var rohr: bool = w.art == "rohr"
	p.station = i + 1
	p.tempo = zufall.randf_range(.92, 1.08)
	p.takt = zufall.randf() * TAU
	p.spur = zufall.randf_range(-27, 27)
	p.s = minf(orte[i] + (zufall.randf_range(62, 104) if rohr else zufall.randf_range(12, 52)), laenge - 50)
	p.pos = punkt(orte[i], 0) + (Vector2(0, -100) if rohr else Vector2(0, -46))
	pidis.append(p)
	if genau[i]: zahl += 1
	_sprung(p, punkt(p.s, p.spur), .46 if rohr else .36, 95 if rohr else 42, "weg")
	p.links = richtung(p.s).x < -.15
	passiert.emit(w.art, i, zahl)

func _fertig() -> void:
	if not wartend.is_empty(): return
	var frei := 0
	for p in pidis:
		if p.art == SPRUNG: return
		if p.art != HALT: frei += 1
	if frei > 0: return
	ergebnis = an_bord
	passiert.emit("fertig", -1, an_bord)
