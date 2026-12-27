extends SceneTree
## Schreibt das Feindesign von Planet 1 als Tabellen, direkt aus den Spieldaten (scripts/daten.gd).
## Aufruf: godot --headless --path . -s tools/feindesign.gd > konzept/PLANET1_TABELLEN.md

func _init() -> void:
	print("<!-- Erzeugt mit tools/feindesign.gd aus scripts/daten.gd. Nicht von Hand ändern. -->\n")
	print("### Vorkommen\n\n| Vorkommen | gibt | Stücke höchstens | ein Stück wächst nach in |\n| --- | --- | --- | --- |")
	for n: String in Daten.NATUR:
		var D: Dictionary = Daten.NATUR[n]
		if n == "geschenk": continue
		if str(D.gibt) == "": print("| %s | nichts (Schmuck der Insel) | – | – |" % D.name)
		else: print("| %s | %s | %d | %d s |" % [D.name, Daten.DING_NAME[D.gibt], D.voll, D.wachsen])
	print("\n### Gebäude\n\n| Gebäude | Kosten | braucht Pidi | Was es tut |\n| --- | --- | --- | --- |")
	for typ: String in ["landeplatz"] + Daten.MENUE:
		var D: Dictionary = Daten.BAUTEN[typ]
		var tut := ""
		if D.has("sammelt"): tut = "sammelt %s im Umkreis von %d Feldern, je Sorte eine Zehnerkiste" % [_liste(D.sammelt), D.weite]
		elif D.has("raus"): tut = "%s → %s in %d s" % [_menge(D.rein), _menge(D.raus), D.dauer]
		elif D.has("quelle"): tut = "1 %s alle %d s, hält 5" % [Daten.DING_NAME[D.quelle], D.dauer]
		elif typ == "landeplatz": tut = "Start: Wohnung für 3 Pidis, Lager mit einer Zehnerkiste je Sorte"
		elif D.has("kisten"): tut = "%d Zehnerkisten, je Kiste eine Sorte" % D.kisten
		elif typ == "haus": tut = "Wohnung für 2, 3, 4 Pidis (Stufe 1, 2, 3)"
		elif D.has("schmuck"): tut = "Schmuck: Ein Haus braucht Schmuck in der Nähe für Stufe 3"
		elif typ == "weg": tut = "Pidis laufen darauf fast doppelt so schnell"
		elif typ == "baumhaus": tut = "Wahrzeichen in 3 Stufen (2 x 2 Felder)"
		elif typ == "rampe": tut = "Rakete, Proviant: %s (2 x 2 Felder)" % _menge(D.tank)
		print("| %s | %s | %s | %s |" % [D.name, _menge(D.kosten), "ja" if D.has("sammelt") or D.has("raus") else "nein", tut])
	print("\n### Ausbau\n\n| Gebäude | auf Stufe 2 | auf Stufe 3 |\n| --- | --- | --- |")
	for typ: String in ["haus", "baumhaus"]:
		var st: Array = Daten.BAUTEN[typ].stufen
		print("| %s | %s | %s |" % [Daten.BAUTEN[typ].name, _menge(st[0]), _menge(st[1]) + (" und Schmuck in der Nähe" if typ == "haus" else "")])
	print("\n### Wolken\n\nAm Anfang liegt alles außer der Lichtung am Landeplatz (133 von 376 Feldern) unter sechs Wolken.\n\n| Wolke | Wegpusten kostet | darunter wächst | im Geschenk |\n| --- | --- | --- | --- |")
	var d := Dorf.new()
	for z in range(1, Dorf.ZONEN + 1):
		var unter: Array = []
		for k in d.unter_wolke(z): unter.append("Teich" if k == "wasser" else Daten.DING_NAME[k])
		print("| %d | %s | %s | %s |" % [z, _menge(Daten.WOLKEN[z - 1].kosten), ", ".join(unter), _menge(Daten.WOLKEN[z - 1].fund)])
	print("\n### Die Geschichte: %d Wünsche\n\n| Nr. | Wunsch | schaltet frei |\n| --- | --- | --- |" % Daten.WUENSCHE.size())
	for i in Daten.WUENSCHE.size():
		var w: Dictionary = Daten.WUENSCHE[i]
		var frei: Array = []
		for f: String in w.get("frei", []):
			if f == "wolke": frei.append("Wolken wegpusten")
			else: frei.append(Daten.BAUTEN[f].name if Daten.BAUTEN.has(f) else "%s Stufe %s" % [Daten.BAUTEN[f.left(-1)].name, f.right(1)])
		print("| %d | %s | %s |" % [i + 1, w.text, ", ".join(frei)])
	print("\n### Knobelziele\n")
	for w in Daten.TUEFTELN: print("- %s" % w.text)
	quit()

const EINS := {apfel = "Apfel", beere = "Beere", blume = "Blume", stamm = "Stamm", stein = "Stein", brett = "Brett"}

func _menge(d: Dictionary) -> String:
	if d.is_empty(): return "nichts"
	var l: Array = []
	for k: String in d: l.append("%d %s" % [d[k], EINS.get(k, Daten.DING_NAME[k]) if int(d[k]) == 1 else Daten.DING_NAME[k]])
	return " + ".join(l)

func _liste(a: Array) -> String:
	var l: Array = []
	for k: String in a: l.append(Daten.DING_NAME[k])
	return ", ".join(l)
