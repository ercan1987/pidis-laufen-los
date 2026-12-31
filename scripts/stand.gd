extends Node
## Spielstand: Einstellungen und je Planet ein Dorf (in der Datei: „dorf“ für Planet 1, „dorf2“ für Planet 2)
const DATEI := "user://pidis_welt.json"
var ton := true
var stimme := true             # die Sprachausgabe der Probe (Klang.sprich); ohne Ton schweigt sie ohnehin
var linse := false
var treffer: Dictionary = {}    # Minispiel: "3-7" (Klasse-Level) -> getroffene Planeten
var lauf_klasse := 1           # zuletzt gewählte Klasse im Minispiel
var _doerfer := {}             # Planet (Zahl) -> gespeichertes Dorf als Dictionary
var _probe: Variant = null     # Spielstand der Probe (neues Spielprinzip): {dorf, probe}

func _ready() -> void:
	if not FileAccess.file_exists(DATEI): return
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(DATEI))
	if d is Dictionary:
		ton = d.get("ton", true)
		stimme = d.get("stimme", true)
		linse = d.get("linse", false)
		for n in range(1, Daten.PLANETEN + 1):
			if d.get(_name(n)) is Dictionary: _doerfer[n] = d[_name(n)]
		if d.get("probe") is Dictionary: _probe = d.probe
		treffer = d.get("treffer", {})
		lauf_klasse = int(d.get("lauf_klasse", 1))

func sichern() -> void:
	var f := FileAccess.open(DATEI, FileAccess.WRITE)
	if not f: return
	var d := {ton = ton, stimme = stimme, linse = linse, treffer = treffer, lauf_klasse = lauf_klasse}
	for n: int in _doerfer: d[_name(n)] = _doerfer[n]
	if _probe is Dictionary: d["probe"] = _probe
	f.store_string(JSON.stringify(d))

static func _name(planet: int) -> String: return "dorf" if planet <= 1 else "dorf%d" % planet

func hat_dorf(planet := 1) -> bool: return _doerfer.get(planet) is Dictionary

func dorf_laden(planet := 1) -> Dorf:
	if not hat_dorf(planet): return null
	var d: Dictionary = _doerfer[planet]
	if not d.has("p"): d["p"] = planet
	return Dorf.laden(d)

## Das Dorf gehört zu dem Planeten, dessen Tabellen gerade gelten. Die Probe hat ihren eigenen Platz und überschreibt nie ein Dorf
func dorf_sichern(d: Dorf) -> void:
	if Daten.planet < 1: return
	_doerfer[Daten.planet] = d.sichern()
	sichern()

func hat_probe() -> bool: return _probe is Dictionary
func probe_laden() -> Dictionary: return _probe if hat_probe() else {}
func probe_sichern(d: Dictionary) -> void:
	_probe = d
	sichern()
func probe_loeschen() -> void:
	_probe = null
	sichern()

func dorf_loeschen(planet := 1) -> void:
	_doerfer.erase(planet)
	sichern()

## Kurzinfo für die Planetenkarte: [Sterne, Wünsche erfüllt, Rakete gestartet]
func dorf_info(planet := 1) -> Array:
	if not hat_dorf(planet): return [0, 0, false]
	var d: Dictionary = _doerfer[planet]
	return [int(d.get("sterne", 0)), int(d.get("wunsch", 0)), bool(d.get("gestartet", false))]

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
