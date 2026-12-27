class_name Level
## Minispiel „Pidis laufen los“: Level als Daten (assets/lauf.json aus tools/lauf_level.gd) und die Rechenregel.
## Eine Maschine ist eine Funktion: Horde mit x Pidis hinein, f(x) Pidis heraus. Geht es nicht auf, gibt es eine Panne.
## Teile: "+5" Höhle, "-3" Brücke, "x2" Kanone, "/4" teilen, "q" x², "k" x³, "w" Wurzel, "%50" Prozent davon,
## "p:20" um 20 % mehr, "b:3:4" mal 3/4, "l:2:3" 2x + 3, "t:2:3" (x + 2) · 3, "B:1" (x + 1)², "Q:-4:5" x² − 4x + 5,
## "e:2" 2 hoch x, "g:2" Logarithmus zur Basis 2, "!" Fakultät, "s" 1 + 2 + … + x, "c:2" x über 2, "a:12" Betrag,
## "m:5" Rest beim Teilen, "d:3" Ableitung von x³, "i:3" Integral von 3t² von 0 bis x, "W:9" Wurzel aus x² + 9
const JE_KLASSE := 20
const KLASSEN := 13
const HOECHST := 9999           # größer wird keine Horde
const PLANETEN: Array[String] = ["mond", "minze", "keks", "blau", "rot", "ring"]
const HOCH := {"2": "²", "3": "³", "4": "⁴"}
const BRUCH := {"1:2": "½", "1:3": "⅓", "2:3": "⅔", "1:4": "¼", "3:4": "¾"}
static var ALLE: Array[Dictionary] = []   # Klasse 1 Level 1 bis Klasse 13 Level 20, hintereinander

static func lade() -> void:
	if not ALLE.is_empty(): return
	var roh: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://assets/lauf.json"))
	for e: Dictionary in roh:
		var nr := ALLE.size()
		var ziele: Array = []
		for i in 3: ziele.append([int(e.ziele[i]), PLANETEN[(nr * 2 + i * (1 + nr % 2 * 4)) % 6]])
		var weg: Array = []
		for t: Variant in e.weg: weg.append(str(t))
		var teile: Array = []
		for t: Variant in e.teile: teile.append(str(t))
		ALLE.append({start = int(e.start), weg = weg, teile = teile, ziele = ziele})

static func klasse(nr: int) -> int: return nr / JE_KLASSE + 1
static func schluessel(nr: int) -> String: return "%d-%d" % [klasse(nr), nr % JE_KLASSE + 1]

static func _vz(n: int) -> String: return "+ %d" % n if n >= 0 else "− %d" % -n

## Aufschrift einer Maschine
static func schoen(teil: String) -> String:
	var t := teil.split(":")
	var a := t[1] if t.size() > 1 else ""
	var b := t[2] if t.size() > 2 else ""
	match teil[0]:
		"+": return teil
		"-": return "−" + teil.substr(1)
		"x": return "×" + teil.substr(1)
		"/": return ": " + teil.substr(1)
		"q": return "x²"
		"k": return "x³"
		"w": return "√x"
		"%": return teil.substr(1) + " % davon"
		"p": return ("+" if a.to_int() > 0 else "−") + str(absi(a.to_int())) + " %"
		"b": return "· " + str(BRUCH.get(a + ":" + b, a + "/" + b))
		"l": return (a if a != "1" else "") + "x" + ("" if b == "0" else " " + _vz(b.to_int()))
		"t": return "(x %s) · %s" % [_vz(a.to_int()), b]
		"B": return "(x %s)²" % _vz(a.to_int())
		"Q":
			var s := "x²"
			if a != "0": s += " " + _vz(a.to_int()).replace("1", "") + "x" if absi(a.to_int()) == 1 else " " + _vz(a.to_int()) + "x"
			if b != "0": s += " " + _vz(b.to_int())
			return s
		"e": return a + "ˣ"
		"g": return "lg x" if a == "10" else "log%s x" % {"2": "₂", "3": "₃"}[a]
		"!": return "x!"
		"s": return "1 + 2 + … + x"
		"c": return "(x über %s)" % a
		"a": return "|x − %s|" % a
		"m": return "Rest von x : " + a
		"d": return "(x%s)′" % HOCH[a]
		"i": return "∫₀ˣ %st%s dt" % [a, "" if a == "2" else HOCH[str(a.to_int() - 1)]]
		"W": return "√(x² + %s)" % a
	return teil

## Ist die Maschine eine einfache Rechenart, bei der man jedem Pidi zusehen kann?
static func schlicht(teil: String) -> bool: return teil != "" and teil[0] in "+-x"

## Eine Maschine anwenden. 0 = Panne (geht nicht auf, wird zu groß, wird zu klein)
static func wende(teil: String, x: int) -> int:
	if x <= 0: return 0
	var t := teil.split(":")
	var a := t[1].to_int() if t.size() > 1 else teil.substr(1).to_int()
	var b := t[2].to_int() if t.size() > 2 else 0
	var y := 0
	match teil[0]:
		"+": y = x + a
		"-": y = x - a
		"x": y = x * a
		"/": y = x / a if x % a == 0 else 0
		"q": y = x * x if x <= 99 else 0
		"k": y = x * x * x if x <= 21 else 0
		"w":
			var r := roundi(sqrt(x))
			y = r if r * r == x else 0
		"%": y = x * a / 100 if x * a % 100 == 0 else 0
		"p": y = x * (100 + a) / 100 if x * (100 + a) % 100 == 0 else 0
		"b": y = x * a / b if x * a % b == 0 else 0
		"l": y = a * x + b
		"t": y = (x + a) * b
		"B": y = (x + a) * (x + a) if x <= 99 and x + a > 0 else 0
		"Q": y = x * x + a * x + b if x <= 99 else 0
		"e": y = roundi(pow(a, x)) if x <= 13 else 0
		"g":
			var p := 1
			var n := 0
			while p < x:
				p *= a
				n += 1
			y = n if p == x else 0
		"!":
			if x <= 7:
				y = 1
				for i in range(2, x + 1): y *= i
		"s": y = x * (x + 1) / 2 if x <= 140 else 0
		"c":
			if x <= 60 and x >= a:
				y = 1
				for i in a: y = y * (x - i) / (i + 1)
		"a": y = absi(x - a)
		"m": y = x % a
		"d": y = a * roundi(pow(x, a - 1)) if x <= 40 else 0
		"i": y = roundi(pow(x, a)) if x <= 40 else 0
		"W":
			var r := roundi(sqrt(x * x + a)) if x <= 99 else 0
			y = r if r * r == x * x + a else 0
	return y if y >= 1 and y <= HOECHST else 0

## Werte nach jeder Station. Nach einer Panne stehen nur noch Nullen da.
static func schritte(start: int, stationen: Array) -> Array[int]:
	var l: Array[int] = []
	var n := start
	for teil: String in stationen:
		if teil != "" and n > 0: n = wende(teil, n)
		l.append(n)
	return l

## Rechnet einen Aufbau durch. Ergebnis 0: irgendwo gab es eine Panne.
static func rechne(start: int, stationen: Array) -> int:
	var n := start
	for teil: String in stationen:
		if teil != "": n = wende(teil, n)
		if n == 0: return 0
	return n

## Alle möglichen Belegungen eines Levels (für Tests und den Levelbau)
static func aufbauten(level: Dictionary) -> Array:
	var alle: Array = []
	_weiter(level, 0, [], [], alle)
	return alle

static func _weiter(level: Dictionary, i: int, bisher: Array, benutzt: Array, alle: Array) -> void:
	if i == level.weg.size():
		alle.append(bisher.duplicate())
		return
	if level.weg[i] != "":
		_weiter(level, i + 1, bisher + [level.weg[i]], benutzt, alle)
		return
	_weiter(level, i + 1, bisher + [""], benutzt, alle)
	for k in level.teile.size():
		if k in benutzt: continue
		_weiter(level, i + 1, bisher + [level.teile[k]], benutzt + [k], alle)
