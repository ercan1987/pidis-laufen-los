extends SceneTree
## Prüft jedes Level: Planeten erreichbar, und die laufende Horde kommt in JEDEM Aufbau auf die gerechnete Zahl.
## godot --headless --path . --script tests/regeln.gd
func _init() -> void:
	var fehler := 0
	var laeufe := 0
	for nr in Level.ALLE.size():
		var l: Dictionary = Level.ALLE[nr]
		var zahlen: Dictionary = {}
		for form in 2:
			var k := _strecke(form == 1)
			var orte: Array[float] = []
			var n: int = l.weg.size()
			for i in n: orte.append(lerpf(175, k.get_baked_length() - 130, (i + .5) / n))
			for a: Array in Level.aufbauten(l):
				var soll := Level.rechne(l.start, a)
				zahlen[soll] = true
				var h := Horde.new()
				h.aufstellen(k, a, orte, l.start)
				h.los()
				var t := 0.0
				while h.ergebnis < 0 and t < 60:
					h.schritt(1.0 / 60)
					t += 1.0 / 60
				laeufe += 1
				if h.ergebnis != soll:
					fehler += 1
					print("FEHLER Level %d %s: soll %d, ist %d nach %.1f s" % [nr + 1, a, soll, h.ergebnis, t])
		for z: Array in l.ziele:
			if not zahlen.has(z[0]):
				fehler += 1
				print("FEHLER Level %d: Planet %d unerreichbar" % [nr + 1, z[0]])
		var s := zahlen.keys()
		s.sort()
		print("Level %d erreichbar: %s" % [nr + 1, s])
	print("%d Läufe, %d Fehler" % [laeufe, fehler])
	quit(1 if fehler else 0)

func _strecke(hochkant: bool) -> Curve2D:
	var k := Curve2D.new()
	k.bake_interval = 6
	for p: Vector2 in ([Vector2(60, 430), Vector2(600, 440), Vector2(640, 600), Vector2(80, 700), Vector2(120, 850), Vector2(600, 950)] if hochkant else [Vector2(60, 440), Vector2(340, 340), Vector2(600, 520), Vector2(900, 350), Vector2(1150, 500)]): k.add_point(p)
	return k
