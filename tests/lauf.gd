extends SceneTree
## Prüft das Minispiel: alle 260 Level lösbar, Rechenregel, Schriftzeichen, und die laufende Horde kommt auf dieselbe Zahl wie die Rechnung.
## Aufruf: godot --headless --path . -s tests/lauf.gd
const GROESSTE := [20, 100, 1000, 9999, 2000, 1000, 2000, 3000, 5000, 9999, 9999, 9999, 9999]
var fehler := 0

func pruef(ok: bool, text: String) -> void:
	if ok: return
	fehler += 1
	print("FEHLER ", text)

func _init() -> void:
	Level.lade()
	pruef(Level.ALLE.size() == 260, "260 Level erwartet, es sind %d" % Level.ALLE.size())
	# Rechenregel an Beispielen, von Hand nachgerechnet
	for e: Array in [["+5", 3, 8], ["-3", 5, 2], ["-3", 3, 0], ["x4", 6, 24], ["/4", 12, 3], ["/4", 10, 0], ["q", 7, 49], ["k", 3, 27], ["w", 49, 7], ["w", 50, 0],
			["%25", 80, 20], ["%25", 10, 0], ["p:20", 50, 60], ["p:-25", 80, 60], ["b:3:4", 12, 9], ["b:3:4", 10, 0], ["l:2:3", 5, 13], ["l:3:-5", 4, 7], ["l:3:-5", 1, 0],
			["t:2:3", 4, 18], ["B:1", 4, 25], ["B:-2", 5, 9], ["Q:-4:5", 6, 17], ["e:2", 10, 1024], ["e:3", 4, 81], ["g:2", 64, 6], ["g:2", 48, 0], ["g:10", 1000, 3],
			["!", 5, 120], ["s", 10, 55], ["c:2", 6, 15], ["c:3", 7, 35], ["a:12", 5, 7], ["a:12", 20, 8], ["m:5", 17, 2], ["m:5", 15, 0], ["d:3", 4, 48], ["d:2", 9, 18],
			["i:3", 4, 64], ["i:2", 7, 49], ["W:9", 4, 5], ["W:144", 5, 13], ["W:9", 5, 0], ["x100", 100, 0]]:
		pruef(Level.wende(e[0], e[1]) == e[2], "%s mit %d ergibt %d statt %d" % [Level.schoen(e[0]), e[1], Level.wende(e[0], e[1]), e[2]])
	# Erklärung nach dem Flug (28.12.2026): Für jede Maschine aus allen Leveln und jede Zahl bis 150 gibt es einen Satz und eine Rechnung.
	# Geht die Maschine auf, endet die Rechnung mit genau dem Ergebnis. Geht sie nicht auf, steht kein „= Zahl“ am Ende: nie falsche Mathe
	var letzte_zahl := RegEx.new()
	letzte_zahl.compile("(\\d+)\\D*$")
	var endet_mit_ergebnis := RegEx.new()
	endet_mit_ergebnis.compile("= −?\\d+\\.?$")
	var arten := {}
	var erklaert := 0
	for lv: Dictionary in Level.ALLE:
		for teil: String in (lv.weg as Array) + (lv.teile as Array):
			if teil == "" or arten.has(teil): continue
			arten[teil] = true
			for x in range(1, 151):
				var y := Level.wende(teil, x)
				var e := Level.erklaere(teil, x)
				erklaert += 1
				var m := letzte_zahl.search(e[1])
				if e[0] == "" or e[1] == "": pruef(false, "Erklärung fehlt: %s mit %d" % [Level.schoen(teil), x])
				elif y > 0 and (m == null or m.get_string(1).to_int() != y): pruef(false, "Erklärung endet nicht mit %d: %s mit %d: %s" % [y, Level.schoen(teil), x, e[1]])
				elif y == 0 and endet_mit_ergebnis.search(e[1]) != null: pruef(false, "Panne mit Ergebnis erklärt: %s mit %d: %s" % [Level.schoen(teil), x, e[1]])
	pruef(arten.size() > 100 and erklaert > 15000, "Erklärungen geprüft: %d Maschinen, %d Rechnungen" % [arten.size(), erklaert])
	pruef(Level.rechne(4, ["", "x2", "-6", "+5", "x3"]) == 21 and Level.rechne(4, ["+5", "", "-6", "x2", "x3"]) == 18, "Altes Level 5 rechnet wie früher")
	# Die fünf Level des ersten Prototyps sind noch da
	pruef(Level.ALLE[0].start == 3 and Level.ALLE[0].teile == ["+2", "+5"] and _zahlen(0) == [5, 8, 10], "Klasse 1 Level 1 ist das alte Level 1")
	pruef(Level.ALLE[21].weg == ["", "-3", "", ""] and _zahlen(21) == [7, 11, 12], "Klasse 2 Level 2 ist das alte Level 4")
	pruef(Level.ALLE[22].teile == ["+5", "x2", "x3"] and _zahlen(22) == [18, 23, 42], "Klasse 2 Level 3 ist das alte Level 5")
	var laeufe := 0
	var formeln := {}
	for nr in Level.ALLE.size():
		var l := Level.ALLE[nr]
		var name_ := "Klasse %d Level %d" % [Level.klasse(nr), nr % Level.JE_KLASSE + 1]
		var ziele := _zahlen(nr)
		pruef(ziele[0] < ziele[1] and ziele[1] < ziele[2], "%s: Planeten nicht aufsteigend: %s" % [name_, ziele])
		pruef(ziele[2] <= GROESSTE[Level.klasse(nr) - 1] and ziele[0] >= 1, "%s: Planet außerhalb des Zahlenraums: %s" % [name_, ziele])
		# Jeder Planet braucht mindestens einen Aufbau, der ihn trifft
		var loesung := {}
		for a: Array in Level.aufbauten(l):
			var v := Level.rechne(l.start, a)
			if v in ziele and not loesung.has(v): loesung[v] = a
		pruef(loesung.size() == 3, "%s: nur %d von 3 Planeten erreichbar" % [name_, loesung.size()])
		# Aufschriften: Jedes Zeichen muss in der Schrift vorhanden sein
		for t: String in l.teile + l.weg:
			if t == "": continue
			formeln[Level.schoen(t)] = true
			for i in Level.schoen(t).length():
				pruef(Mal.schrift_teil(t).has_char(Level.schoen(t).unicode_at(i)), "%s: Zeichen %s fehlt in der Schrift (%s)" % [name_, Level.schoen(t)[i], Level.schoen(t)])
		# Die laufende Horde muss auf dieselbe Zahl kommen wie die Rechnung: jede Lösung und ein Aufbau mit allen Teilen der Reihe nach
		var proben: Array = loesung.values()
		var reihe: Array = []
		var k := 0
		for i in l.weg.size():
			if l.weg[i] != "": reihe.append(l.weg[i])
			elif k < l.teile.size():
				reihe.append(l.teile[k])
				k += 1
			else: reihe.append("")
		proben.append(reihe)
		for a: Array in proben:
			var soll := Level.rechne(l.start, a)
			var ist := _laufe(l.start, a)
			laeufe += 1
			pruef(ist == soll, "%s: Horde kommt bei %s auf %d, Rechnung auf %d" % [name_, a, ist, soll])
	print("%d Level, %d Läufe der Horde, %d verschiedene Maschinen" % [Level.ALLE.size(), laeufe, formeln.size()])
	print("FEHLER: %d" % fehler)
	quit(1 if fehler else 0)

func _zahlen(nr: int) -> Array:
	var l: Array = []
	for z: Array in Level.ALLE[nr].ziele: l.append(int(z[0]))
	return l

## Lässt die Horde wirklich laufen und gibt zurück, wie viele Pidis in der Rakete ankommen (0 = Panne)
func _laufe(start: int, stationen: Array) -> int:
	var k := Curve2D.new()
	k.bake_interval = 6
	for p: Vector2 in [Vector2(60, 400), Vector2(400, 250), Vector2(800, 520), Vector2(1150, 380)]: k.add_point(p)
	var orte: Array[float] = []
	var n := stationen.size()
	for i in n: orte.append(lerpf(175, k.get_baked_length() - 130, (i + .5) / n))
	var h := Horde.new()
	h.aufstellen(k, stationen, orte, start)
	h.los()
	var t := 0.0
	while h.ergebnis < 0 and t < 240:
		h.schritt(1 / 30.0)
		t += 1 / 30.0
	return h.ergebnis
