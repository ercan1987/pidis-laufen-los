extends SceneTree
## Gibt alle Sätze, die die Probe sprechen kann, als eine Zeile JSON aus (für tools/stimme.py):
## godot --headless --path . -s tools/stimme_liste.gd
func _init() -> void:
	var saetze := {}
	for t in Sprache.alle():
		for s in Sprache.saetze(t): saetze[s] = s.md5_text().left(12)
	print("STIMME " + JSON.stringify(saetze))
	quit()
