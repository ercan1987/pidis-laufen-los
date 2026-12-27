extends SceneTree
## Baut die 260 Level des Minispiels (13 Klassen x 20) und schreibt assets/lauf.json.
## Jedes Level wird durchprobiert: drei verschiedene Zahlen müssen erreichbar sein, eine leichte, eine mittlere, eine schwere.
## Aufruf: godot --headless --path . -s tools/lauf_level.gd

## max = größte Zahl der Klasse, start = Bereich der Startzahl, arten = Maschinen ({a..b} Bereich, {a|b} Auswahl), bruecke = Brücke als festes Hindernis
const KLASSEN: Array[Dictionary] = [
	{max = 20, start = [1, 8], arten = ["+{1..9}"], bruecke = "-{1..4}"},
	{max = 100, start = [2, 12], arten = ["+{1..30}", "+{1..9}", "x2", "x5", "x10", "x{2..4}"], bruecke = "-{2..9}"},
	{max = 1000, start = [2, 20], arten = ["+{2..60}", "x{2..9}", "x{2..9}", "/{2..5}"], bruecke = "-{2..12}"},
	{max = 9999, start = [3, 60], arten = ["+{10..500}", "x{2..12}", "x10", "x100", "/{2..10}"], bruecke = "-{5..12}"},
	{max = 2000, start = [2, 15], arten = ["t:{1..9}:{2..5}", "q", "x{2..9}", "/{2..6}", "+{1..40}"], bruecke = "-{2..12}"},
	{max = 1000, start = [4, 48], arten = ["b:{1:2|3:4|2:3|3:2|1:4|1:3|5:2}", "b:{1:2|3:4|2:3|3:2}", "x{2..6}", "+{2..30}", "/{2..5}"], bruecke = "-{2..12}"},
	{max = 2000, start = [10, 200], arten = ["%{10|20|25|50|75}", "p:{10|20|25|50|-10|-20|-25|-50}", "p:{10|20|25|50|-10|-20|-25|-50}", "x{2..5}", "+{5..60}"], bruecke = "-{5..12}"},
	{max = 3000, start = [1, 15], arten = ["l:{2..6}:{-9..12}", "l:{2..6}:{-9..12}", "t:{1..6}:{2..4}", "B:{-4..4}", "+{1..20}"], bruecke = "-{2..9}"},
	{max = 5000, start = [1, 20], arten = ["q", "w", "Q:{-8..6}:{0..12}", "W:{9|16|25|36|64|81|144|225}", "l:{2..4}:{-6..6}", "+{1..25}"], bruecke = "-{2..9}"},
	{max = 9999, start = [1, 12], arten = ["e:{2|3}", "e:2", "g:{2|3|10}", "g:2", "q", "x{2..8}", "+{1..30}", "/{2..4}"], bruecke = "-{2..9}"},
	{max = 9999, start = [1, 12], arten = ["d:{2|3|4}", "d:{2|3}", "Q:{-8..6}:{0..12}", "a:{5..40}", "l:{2..5}:{-9..9}", "q", "w"], bruecke = "-{2..9}"},
	{max = 9999, start = [1, 10], arten = ["i:{2|3|4}", "i:{2|3}", "d:{2|3}", "e:2", "g:2", "c:2", "l:{2..4}:{-6..6}", "w"], bruecke = "-{2..9}"},
	{max = 9999, start = [2, 10], arten = ["c:{2|3}", "s", "!", "i:{2|3}", "d:{2|3|4}", "e:{2|3}", "g:{2|3}", "m:{3..9}", "a:{3..30}", "w", "Q:{-6..6}:{0..9}"], bruecke = "-{2..9}"},
]
## Die fünf Level des ersten Prototyps bleiben erhalten: zwei in Klasse 1, drei in Klasse 2
const ALT := {
	"1-1": {start = 3, weg = ["", ""], teile = ["+2", "+5"], ziele = [5, 8, 10]},
	"1-2": {start = 4, weg = ["", "", ""], teile = ["+1", "+3", "+6"], ziele = [7, 10, 13]},
	"2-1": {start = 4, weg = ["", ""], teile = ["+6", "x2"], ziele = [8, 14, 20]},
	"2-2": {start = 5, weg = ["", "-3", "", ""], teile = ["x2", "+4"], ziele = [7, 11, 12]},
	"2-3": {start = 4, weg = ["", "", "-6", "", ""], teile = ["+5", "x2", "x3"], ziele = [18, 23, 42]},
}
var z := RandomNumberGenerator.new()

func _init() -> void:
	var alle: Array = []
	var schwach := 0
	for k in KLASSEN.size():
		for j in Level.JE_KLASSE:
			z.seed = k * 1000 + j * 7 + 5
			var l: Dictionary = ALT.get("%d-%d" % [k + 1, j + 1], {})
			if l.is_empty():
				var e := _suche(KLASSEN[k], j)
				l = e[0]
				if e[1] > 0: schwach += 1
			alle.append(l)
			if j in [0, 7, 19]: print("Klasse %2d Level %2d: Start %d, Weg %s, Teile %s, Planeten %s" % [k + 1, j + 1, l.start, _namen(l.weg), _namen(l.teile), l.ziele])
	FileAccess.open("res://assets/lauf.json", FileAccess.WRITE).store_string(JSON.stringify(alle))
	print("%d Level geschrieben, davon %d mit gelockerten Ansprüchen" % [alle.size(), schwach])
	quit()

func _namen(a: Array) -> Array:
	var l: Array = []
	for t: String in a: l.append(Level.schoen(t) if t != "" else "_")
	return l

## Muster wie "+{1..9}" oder "b:{1:2|3:4}" mit Zufallswerten füllen
func _fuelle(muster: String) -> String:
	var s := muster
	while s.contains("{"):
		var a := s.find("{")
		var b := s.find("}")
		var innen := s.substr(a + 1, b - a - 1)
		var wert := ""
		if innen.contains(".."):
			var w := innen.split("..")
			wert = str(z.randi_range(w[0].to_int(), w[1].to_int()))
		else:
			var w := innen.split("|")
			wert = w[z.randi_range(0, w.size() - 1)]
		s = s.substr(0, a) + wert + s.substr(b + 1)
	return s

## Sucht ein gutes Level. Ergebnis: [Level, Stufe der Lockerung (0 = alle Ansprüche erfüllt)]
func _suche(K: Dictionary, j: int) -> Array:
	var plaetze := 2 + (1 if j >= 6 else 0) + (1 if j >= 14 else 0)
	var zahl_teile := 2 + (1 if j >= 4 else 0) + (1 if j >= 12 else 0)
	for locker in 4:
		for versuch in 2500:
			var l := {start = z.randi_range(K.start[0], K.start[1]), weg = [], teile = [], ziele = []}
			for i in plaetze: l.weg.append("")
			if j >= 8 and z.randf() < .5:
				# ein festes Hindernis mitten auf dem Weg: Brücke oder Maschine
				var fest := _fuelle(K.bruecke if z.randf() < .6 else K.arten[z.randi_range(0, K.arten.size() - 1)])
				l.weg.insert(z.randi_range(1, plaetze - 1), fest)
			while l.teile.size() < zahl_teile:
				var t := _fuelle(K.arten[z.randi_range(0, K.arten.size() - 1)])
				if t not in l.teile and t != "l:1:0" and t != "B:0" and t != "x1" and t != "+0": l.teile.append(t)
			if _waehle_ziele(l, int(K.max), locker, j): return [l, locker]
	push_error("Kein Level gefunden")
	return [{}, 9]

## Wählt drei Planeten: leicht (wenige Teile), mittel, schwer (alle Plätze nötig, kaum andere Wege). false = Level taugt nicht
func _waehle_ziele(l: Dictionary, hoechst: int, locker: int, j: int) -> bool:
	var wege := {}          # Zahl -> {teile: wenigste Teile, arten: verschiedene Teilmengen, nutzt: Teile der kürzesten Lösung}
	var frei := 0
	for t: String in l.weg:
		if t == "": frei += 1
	var pannen := 0
	var alle := Level.aufbauten(l)
	for a: Array in alle:
		var v := Level.rechne(l.start, a)
		var benutzt: Array = []
		for i in a.size():
			if l.weg[i] == "" and a[i] != "": benutzt.append(a[i])
		if v == 0:
			pannen += 1
			continue
		if v > hoechst or benutzt.is_empty(): continue
		# Zwischenwerte dürfen die größte Zahl der Klasse auch nicht sprengen
		var zu_gross := false
		for w in Level.schritte(l.start, a):
			if w > hoechst: zu_gross = true
		if zu_gross: continue
		var menge := benutzt.duplicate()
		menge.sort()
		if not wege.has(v): wege[v] = {teile = 99, arten = {}, nutzt = []}
		wege[v].arten[str(menge)] = true
		if benutzt.size() < int(wege[v].teile):
			wege[v].teile = benutzt.size()
			wege[v].nutzt = benutzt
	if wege.size() < 3: return false
	if locker < 3 and pannen > alle.size() * .6: return false      # zu viele Aufbauten enden in einer Panne
	var zahlen: Array = wege.keys()
	var voll := mini(frei, l.teile.size())
	# schwer: braucht alle Plätze, möglichst nur ein Weg dorthin
	zahlen.sort_custom(func(a: int, b: int) -> bool: return int(wege[a].teile) * 100 - (wege[a].arten as Dictionary).size() > int(wege[b].teile) * 100 - (wege[b].arten as Dictionary).size())
	var schwer: int = zahlen[0]
	if locker < 2 and (int(wege[schwer].teile) < voll or (wege[schwer].arten as Dictionary).size() > 1): return false
	# leicht: ein einziges Teil genügt
	zahlen.sort_custom(func(a: int, b: int) -> bool: return int(wege[a].teile) * 100000 + a < int(wege[b].teile) * 100000 + b)
	var leicht: int = zahlen[0]
	if leicht == schwer or (locker < 1 and int(wege[leicht].teile) > 1): return false
	# mittel: was dazwischen liegt
	var mittel := 0
	for v: int in zahlen:
		if v == leicht or v == schwer: continue
		if mittel == 0 or absi(int(wege[v].teile) * 2 - int(wege[leicht].teile) - int(wege[schwer].teile)) < absi(int(wege[mittel].teile) * 2 - int(wege[leicht].teile) - int(wege[schwer].teile)): mittel = v
	if mittel == 0: return false
	# Kein Teil soll überflüssig sein (erst in den letzten Leveln darf eines in die Irre führen)
	if locker < 1 and j < 15:
		for t: String in l.teile:
			if t not in wege[leicht].nutzt and t not in wege[mittel].nutzt and t not in wege[schwer].nutzt: return false
	var ziele: Array = [leicht, mittel, schwer]
	ziele.sort()
	l.ziele = ziele
	return true
