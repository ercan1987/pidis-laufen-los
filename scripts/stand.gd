extends Node
## Spielstand: Einstellungen und das Dorf von Planet 1
const DATEI := "user://pidis_welt.json"
var ton := true
var linse := false
var _dorf: Variant = null      # gespeichertes Dorf als Dictionary

func _ready() -> void:
	if not FileAccess.file_exists(DATEI): return
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(DATEI))
	if d is Dictionary:
		ton = d.get("ton", true)
		linse = d.get("linse", false)
		_dorf = d.get("dorf")

func sichern() -> void:
	var f := FileAccess.open(DATEI, FileAccess.WRITE)
	if f: f.store_string(JSON.stringify({ton = ton, linse = linse, dorf = _dorf}))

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
