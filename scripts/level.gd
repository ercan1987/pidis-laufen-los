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

## Erklärung nach dem Flug: was die Maschine tut, in einfachen Worten, und die Rechnung mit der Zahl x. [Satz, Rechnung]
## Steht in der Rechnung kein Ergebnis, ging es an dieser Maschine nicht auf (Panne).
static func erklaere(teil: String, x: int) -> Array[String]:
	var t := teil.split(":")
	var a := t[1].to_int() if t.size() > 1 else teil.substr(1).to_int()
	var b := t[2].to_int() if t.size() > 2 else 0
	var y := wende(teil, x)
	var satz := ""
	var rechnung := ""
	match teil[0]:
		"+":
			satz = "%d kommen dazu." % a if a != 1 else "Einer kommt dazu."
			rechnung = "%d + %d = %d" % [x, a, y]
		"-":
			satz = "%d bleiben zurück." % a if a != 1 else "Einer bleibt zurück."
			rechnung = "%d − %d = %d" % [x, a, y] if y > 0 else "Es sind nur %d da, %d sollen zurückbleiben." % [x, a]
		"x":
			satz = "Aus jedem Pidi werden %d." % a
			rechnung = "%d · %d = %d" % [x, a, y]
		"/":
			satz = "Die Horde teilt sich in %d gleich große Gruppen. Eine Gruppe läuft weiter." % a
			rechnung = "%d : %d = %d" % [x, a, y] if y > 0 else "%d lässt sich nicht ohne Rest durch %d teilen." % [x, a]
		"q":
			satz = "x² heißt: die Zahl mal sich selbst."
			rechnung = "%d · %d = %d" % [x, x, y]
		"k":
			satz = "x³ heißt: die Zahl dreimal miteinander malnehmen."
			rechnung = "%d · %d · %d = %d" % [x, x, x, y]
		"w":
			satz = "Die Wurzel fragt: Welche Zahl mal sich selbst ergibt %d?" % x
			rechnung = "%d · %d = %d, also √%d = %d" % [y, y, x, x, y] if y > 0 else "Keine ganze Zahl mal sich selbst ergibt %d." % x
		"%":
			satz = "%d %% davon: Die Zahl mal %d nehmen und durch 100 teilen." % [a, a]
			rechnung = "%d · %d : 100 = %d" % [x, a, y] if y > 0 else "%d %% von %d ist keine ganze Zahl." % [a, x]
		"p":
			satz = "%d %% %s: Der Teil wird ausgerechnet und kommt %s." % [absi(a), "mehr" if a > 0 else "weniger", "dazu" if a > 0 else "weg"]
			rechnung = "%d %% von %d sind %d. %d %s %d = %d" % [absi(a), x, absi(y - x), x, "+" if a > 0 else "−", absi(y - x), y] if y > 0 else "%d %% von %d ist keine ganze Zahl." % [absi(a), x]
		"b":
			satz = "Mal %d/%d: mal %d nehmen, dann durch %d teilen." % [a, b, a, b]
			rechnung = "%d · %d : %d = %d" % [x, a, b, y] if y > 0 else "%d · %d lässt sich nicht ohne Rest durch %d teilen." % [x, a, b]
		"l":
			satz = "Für x die Zahl einsetzen. Erst mal %d, dann %s." % [a, ("plus %d" % b if b >= 0 else "minus %d" % -b)] if b != 0 else "Für x die Zahl einsetzen: mal %d." % a
			rechnung = "%d · %d %s = %d" % [a, x, _vz(b), y] if b != 0 else "%d · %d = %d" % [a, x, y]
		"t":
			satz = "Erst die Klammer ausrechnen, dann mal %d nehmen." % b
			rechnung = "(%d %s) · %d = %d · %d = %d" % [x, _vz(a), b, x + a, b, y]
		"B":
			satz = "Erst die Klammer ausrechnen, dann das Ergebnis mal sich selbst."
			rechnung = "(%d %s)² = %d · %d = %d" % [x, _vz(a), x + a, x + a, y]
		"Q":
			satz = "Überall für x die Zahl einsetzen. Erst x² und das Malnehmen, dann plus und minus."
			rechnung = "%d · %d" % [x, x]
			if a != 0: rechnung += " %s · %d" % [_vz(a), x]
			if b != 0: rechnung += " " + _vz(b)
			rechnung += " = %d" % (x * x + a * x + b)
		"e":
			satz = "%d hoch %d heißt: Die %d wird %d-mal miteinander malgenommen." % [a, x, a, x]
			var kette := PackedStringArray()
			for i in mini(x, 6): kette.append(str(a))
			rechnung = "%d hoch %d = %s%s = %d" % [a, x, " · ".join(kette), " · …" if x > 6 else "", y] if y > 0 else "%d hoch %d wird zu groß." % [a, x]
			if x == 1: rechnung = "%d hoch 1 = %d" % [a, y]
		"g":
			satz = "Der Logarithmus fragt: Wie oft muss man die %d miteinander malnehmen, bis %d herauskommt?" % [a, x]
			rechnung = "%d hoch %d = %d, also %d-mal" % [a, y, x, y] if y > 0 else "Mit der %d kommt nie genau %d heraus." % [a, x]
		"!":
			satz = "%d! (Fakultät) heißt: alle Zahlen von 1 bis %d miteinander malnehmen." % [x, x]
			var kette := PackedStringArray()
			for i in range(1, mini(x, 7) + 1): kette.append(str(i))
			rechnung = "%s = %d" % [" · ".join(kette), y] if y > 0 else "%d! wird zu groß." % x
			if x == 1: rechnung = "1! = 1"
		"s":
			satz = "Alle Zahlen von 1 bis %d zusammenzählen." % x if x <= 6 else "Alle Zahlen von 1 bis %d zusammenzählen. Schneller Weg: %d mal %d, dann halbieren." % [x, x, x + 1]
			var kette := PackedStringArray()
			for i in range(1, mini(x, 6) + 1): kette.append(str(i))
			rechnung = "%s = %d" % [" + ".join(kette), y] if x <= 6 else "1 + 2 + … + %d = %d · %d : 2 = %d" % [x, x, x + 1, y]
			if x == 1: rechnung = "Nur die 1: Es bleibt 1."
		"c":
			satz = "%d über %d fragt: Auf wie viele Arten kann man aus %d Pidis %d auswählen?" % [x, a, x, a]
			var oben := PackedStringArray()
			var unten := PackedStringArray()
			for i in a:
				oben.append(str(x - i))
				unten.append(str(i + 1))
			rechnung = "(%s) : (%s) = %d" % [" · ".join(oben), " · ".join(unten), y] if y > 0 else "Aus %d Pidis kann man keine %d auswählen." % [x, a]
		"a":
			satz = "Der Betrag ist der Abstand zwischen zwei Zahlen. Er hat nie ein Minus."
			rechnung = "Von %d bis %d sind es %d." % [x, a, y] if y > 0 else "Von %d bis %d sind es 0: Keiner läuft weiter." % [x, a]
		"m":
			satz = "Teilen mit Rest: Nur was beim Teilen durch %d übrig bleibt, läuft weiter." % a
			rechnung = "%d : %d = %d Rest %d" % [x, a, x / a, y] if y > 0 else "%d : %d = %d ohne Rest: Keiner bleibt übrig." % [x, a, x / a]
		"d":
			satz = "Die Ableitung sagt, wie steil die Kurve x%s an der Stelle x ansteigt. Regel: Die Hochzahl kommt nach vorn und wird um 1 kleiner. Aus x%s wird %dx%s." % [HOCH[str(a)], HOCH[str(a)], a, "" if a == 2 else HOCH[str(a - 1)]]
			rechnung = "%d · %d%s = %d" % [a, x, "" if a == 2 else HOCH[str(a - 1)], y] if y > 0 else "Das wird zu groß."
		"i":
			satz = "Das Integral misst die Fläche unter der Kurve %dt%s von 0 bis x. Es ist die Ableitung rückwärts: Aus %dt%s wird t%s." % [a, "" if a == 2 else HOCH[str(a - 1)], a, "" if a == 2 else HOCH[str(a - 1)], HOCH[str(a)]]
			rechnung = "%d%s − 0%s = %d" % [x, HOCH[str(a)], HOCH[str(a)], y] if y > 0 else "Das wird zu groß."
		"W":
			satz = "Erst x mal x, dann %d dazu, dann die Wurzel daraus." % a
			rechnung = "%d · %d + %d = %d, und √%d = %d" % [x, x, a, x * x + a, x * x + a, y] if y > 0 else "%d · %d + %d = %d. Daraus gibt es keine glatte Wurzel." % [x, x, a, x * x + a]
	if y == 0:
		# Panne. Wäre die Rechnung selbst glatt, liegt es an der Größe: zu viele für die Wiese, zu groß für die Maschine oder keiner übrig.
		# wert = das wahre Ergebnis. KEINER = die Erklärung von oben stimmt schon (zum Beispiel „lässt sich nicht teilen“)
		const KEINER := -1e9
		var wert := KEINER
		match teil[0]:
			"+": wert = x + a
			"-": if x == a: wert = 0
			"x": wert = float(x) * a
			"q": wert = float(x) * x
			"k": wert = pow(x, 3)
			"%": if x * a % 100 == 0: wert = float(x) * a / 100
			"p": if x * (100 + a) % 100 == 0: wert = float(x) * (100 + a) / 100
			"b": if x * a % b == 0: wert = float(x) * a / b
			"l": wert = float(a) * x + b
			"t": wert = float(x + a) * b
			"B": wert = pow(x + a, 2) if x + a > 0 else 0.0
			"Q": wert = float(x) * x + float(a) * x + b
			"g": if x == 1: wert = 0
			"s": wert = float(x) * (x + 1) / 2
			"c":
				if x >= a:
					wert = 1.0
					for i in a: wert = wert * (x - i) / (i + 1)
			"d": wert = a * pow(x, a - 1)
			"i": wert = pow(x, a)
			"W": if x > 99: wert = 100
		if wert > HOECHST: rechnung = "Das werden mehr als %d. So viele passen nicht auf die Wiese." % HOECHST
		elif wert >= 1: rechnung = "Mit so großen Zahlen kommt diese Maschine nicht zurecht."
		elif wert != KEINER: rechnung = "Dabei bleibt kein Pidi übrig."
	return [satz, rechnung]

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
