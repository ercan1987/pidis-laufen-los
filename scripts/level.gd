class_name Level
## Alle Level als Daten. weg: "" ist ein freier Platz, "-3" eine Brücke, die 3 Pidis halten müssen.
## Neue Level hier eintragen; tests/regeln.gd prüft, ob jeder Planet erreichbar ist.
const ALLE: Array[Dictionary] = [
	{start = 3, weg = ["", ""], teile = ["+2", "+5"], ziele = [[5, "mond"], [8, "minze"], [10, "keks"]]},
	{start = 4, weg = ["", "", ""], teile = ["+1", "+3", "+6"], ziele = [[7, "blau"], [10, "rot"], [13, "ring"]]},
	{start = 4, weg = ["", ""], teile = ["+6", "x2"], ziele = [[8, "minze"], [14, "mond"], [20, "keks"]]},
	{start = 5, weg = ["", "-3", "", ""], teile = ["x2", "+4"], ziele = [[7, "rot"], [11, "blau"], [12, "ring"]]},
	{start = 4, weg = ["", "", "-6", "", ""], teile = ["+5", "x2", "x3"], ziele = [[18, "mond"], [23, "keks"], [42, "ring"]]},
]

static func schoen(teil: String) -> String:
	return teil.replace("x", "×").replace("-", "−")

## Rechnet einen Aufbau durch. Ergebnis 0: Die Brücke hatte zu wenige Pidis.
static func rechne(start: int, stationen: Array) -> int:
	var n := start
	for teil: String in stationen:
		if teil == "": continue
		var w := teil.substr(1).to_int()
		match teil[0]:
			"+": n += w
			"x": n *= w
			"-":
				if n <= w: return 0
				n -= w
	return n

## Alle möglichen Belegungen eines Levels (für Tests)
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
