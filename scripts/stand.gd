extends Node
## Spielstand: Einstellungen und das Dorf von Planet 1
const DATEI := "user://pidis_welt.json"
var ton := true
var linse := false
var treffer: Dictionary = {}    # Minispiel: "3-7" (Klasse-Level) -> getroffene Planeten
var lauf_klasse := 1           # zuletzt gewählte Klasse im Minispiel
var _dorf: Variant = null      # gespeichertes Dorf als Dictionary

func _ready() -> void:
	if not FileAccess.file_exists(DATEI): return
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(DATEI))
	if d is Dictionary:
		ton = d.get("ton", true)
		linse = d.get("linse", false)
		_dorf = d.get("dorf")
		treffer = d.get("treffer", {})
		lauf_klasse = int(d.get("lauf_klasse", 1))

func sichern() -> void:
	var f := FileAccess.open(DATEI, FileAccess.WRITE)
	if f: f.store_string(JSON.stringify({ton = ton, linse = linse, dorf = _dorf, treffer = treffer, lauf_klasse = lauf_klasse}))

func hat_dorf() -> bool: return _dorf is Dictionary

func dorf_laden() -> Dorf:
	if not hat_dorf(): return null
	return Dorf.laden(_dorf)

func dorf_sichern(d: Dorf) -> void:
	_dorf = d.sichern()
	sichern()

func dorf_loeschen() -> void:
	_dorf = null
	sichern()

## Kurzinfo für die Planetenkarte: [Sterne, Wünsche erfüllt, Rakete gestartet]
func dorf_info() -> Array:
	if not hat_dorf(): return [0, 0, false]
	return [int(_dorf.get("sterne", 0)), int(_dorf.get("wunsch", 0)), bool(_dorf.get("gestartet", false))]

# ---------- Minispiel „Pidis laufen los“: Sterne je Level ----------
func hat(nr: int, zahl: int) -> bool:
	for z: Variant in treffer.get(Level.schluessel(nr), []):
		if int(z) == zahl: return true
	return false

func sterne(nr: int) -> int: return (treffer.get(Level.schluessel(nr), []) as Array).size()

func melde(nr: int, zahl: int) -> void:
	if hat(nr, zahl): return
	var l: Array = treffer.get(Level.schluessel(nr), [])
	l.append(zahl)
	treffer[Level.schluessel(nr)] = l
	sichern()

## Das erste Level jeder Klasse ist immer offen, jedes weitere nach einem Stern im Level davor
func offen(nr: int) -> bool: return nr % Level.JE_KLASSE == 0 or sterne(nr - 1) > 0

func sterne_klasse(k: int) -> int:
	var n := 0
	for j in Level.JE_KLASSE: n += sterne((k - 1) * Level.JE_KLASSE + j)
	return n

func sterne_lauf() -> int:
	var n := 0
	for k in Level.KLASSEN: n += sterne_klasse(k + 1)
	return n
