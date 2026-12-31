class_name Daten
## Die Tabellen des Planeten, der gerade gespielt wird: Dinge, Vorkommen, Gebäude, Wünsche, Grenzen.
## Daten.waehle(1) stellt auf den Wiesenplaneten „Apfelrund“ (scripts/planet1.gd), Daten.waehle(2) auf den Keksplaneten „Krümel“ (planet2.gd).
## Daten.waehle(0) ist die Probe des neuen Spielprinzips: Planet 1 mit den Abweichungen aus planet0.gd.
## Dorf, Insel und Anzeige lesen nur von hier. Ein neuer Planet ist eine neue Tabelle und ein Eintrag in waehle().
const PLANETEN := 2             # so viele Planeten sind gebaut
static var planet := -1         # -1 = noch nichts gewählt
static var probe: bool:
	get: return planet == 0
static var ESSEN := true        # Häuser brauchen jeden Morgen ihren Korb. In der Probe aus
static var KAPSELKISTE := 10    # so viel passt von einer Sorte in die Kapsel
static var NAME := ""
static var UNTERTITEL := ""
static var DINGE: Array[String] = []
static var DING_NAME := {}
static var WARE: Array[String] = []       # was das Lager beim Antippen zeigt
static var FRUCHT: Array[String] = []
static var KORB: Array[String] = []
static var EINZAHL: Array[String] = []
static var GRENZE := 20
static var PIDIS := 20
static var TAG := 80.0
static var TRAGEN := 5
static var FREIHUETTE := ""
static var WAHRZEICHEN := ""
static var START := {}
static var LICHTUNG: Array = []
static var FARBEN := {}
static var NATUR := {}
static var WOLKEN: Array[Dictionary] = []
static var HAINE: Array = []
static var BAUTEN := {}
static var MENUE: Array[String] = []
static var WUENSCHE: Array[Dictionary] = []
static var NEU_V2: Array[int] = []
static var TUEFTELN: Array[Dictionary] = []

static func waehle(n: int) -> void:
	if n == planet: return
	planet = n
	var p: GDScript = [P1, P2][clampi(n, 1, PLANETEN) - 1]
	var k := p.get_script_constant_map()
	if n == 0:
		var probe_: GDScript = P0
		k.merge(probe_.get_script_constant_map(), true)
	ESSEN = k.get("ESSEN", true)
	KAPSELKISTE = k.get("KAPSELKISTE", 10)
	NAME = k.NAME
	UNTERTITEL = k.UNTERTITEL
	DINGE.assign(k.DINGE)
	DING_NAME = k.DING_NAME
	WARE.assign(k.WARE)
	FRUCHT.assign(k.FRUCHT)
	KORB.assign(k.KORB)
	EINZAHL.assign(k.EINZAHL)
	GRENZE = k.GRENZE
	PIDIS = k.PIDIS
	TAG = k.TAG
	TRAGEN = k.TRAGEN
	FREIHUETTE = k.FREIHUETTE
	WAHRZEICHEN = k.WAHRZEICHEN
	START = k.START
	LICHTUNG = k.LICHTUNG
	FARBEN = k.FARBEN
	NATUR = k.NATUR
	WOLKEN.assign(k.WOLKEN)
	HAINE = k.HAINE
	BAUTEN = k.BAUTEN
	MENUE.assign(k.MENUE)
	WUENSCHE.assign(k.WUENSCHE)
	NEU_V2.assign(k.NEU_V2)
	TUEFTELN.assign(k.TUEFTELN)

## Ohne Wahl gilt Planet 1 (Tests, alte Spielstände)
static func sicher() -> void:
	if planet < 0: waehle(1)

## „Äpfel fehlen“ oder „Milch fehlt“
static func fehlt(ding: String) -> String: return "%s %s" % [DING_NAME[ding], "fehlt" if EINZAHL.has(ding) else "fehlen"]
static func es_fehlt(ding: String) -> String: return "Es %s %s" % ["fehlt" if EINZAHL.has(ding) else "fehlen", DING_NAME[ding]]

## Name des Bildes: Gebäude von Planet 2 heißen k_…, wo es ein eigenes Modell gibt
static func bild(typ: String, stufe := 1) -> String:
	if typ == "weg": return "weg"
	# Orte der Probe, die ein vorhandenes Bild benutzen (Teich, Busch, Wiese, Baustelle)
	if (BAUTEN[typ] as Dictionary).has("bild"): return str(BAUTEN[typ].bild)
	var n := typ
	if (BAUTEN[typ] as Dictionary).has("stufen"): n = "%s%d" % [typ, stufe]
	if planet == 2 and Mal.gibt("k_" + n): return "k_" + n
	return "b_" + n

static func bild_natur(typ: String) -> String: return "n_" + typ

## Bild des ersten Schmuckstücks im Baumenü (für den Hinweis „erst Schmuck daneben“)
static func schmuck_bild() -> String:
	for t in MENUE:
		if t != "weg" and (BAUTEN[t] as Dictionary).has("schmuck"): return bild(t)
	return "stern"

static func gross(typ: String) -> int: return int(BAUTEN[typ].get("gross", 1))
