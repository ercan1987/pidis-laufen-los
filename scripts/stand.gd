extends Node
## Spielstand: welche Planeten je Level schon getroffen wurden
const DATEI := "user://pidis.json"
var treffer: Dictionary = {}   # "1" -> [5, 8]
var ton := true

func _ready() -> void:
	if not FileAccess.file_exists(DATEI): return
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(DATEI))
	if d is Dictionary:
		treffer = d.get("treffer", {})
		ton = d.get("ton", true)

func sichern() -> void:
	var f := FileAccess.open(DATEI, FileAccess.WRITE)
	if f: f.store_string(JSON.stringify({treffer = treffer, ton = ton}))

func hat(level: int, zahl: int) -> bool:
	for z: Variant in treffer.get(str(level), []):
		if int(z) == zahl: return true
	return false

func sterne(level: int) -> int: return (treffer.get(str(level), []) as Array).size()

func melde(level: int, zahl: int) -> void:
	if hat(level, zahl): return
	var l: Array = treffer.get(str(level), [])
	l.append(zahl)
	treffer[str(level)] = l
	sichern()

func offen(level: int) -> bool: return level == 0 or sterne(level - 1) > 0

func weiter() -> int:
	for i in Level.ALLE.size():
		if sterne(i) == 0: return i
	for i in Level.ALLE.size():
		if sterne(i) < 3: return i
	return Level.ALLE.size() - 1
