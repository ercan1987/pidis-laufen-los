class_name Dorf
extends RefCounted
## Die Wirtschaft von Planet 1 ohne Bild: Karte, Vorkommen, Gebäude, Pidis, Wünsche.
## Läuft auch im Test ohne Fenster (tests/dorf.gd).

const G := 26               # Kartengröße in Feldern
const KISTE := 10           # Zehnerkiste
const NACHBARN: Array[Vector2i] = [Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(0, -1)]
const ZONEN := 6            # so viele Gebiete liegen am Anfang unter Wolken

class Natur:
	var typ := ""
	var feld := Vector2i.ZERO
	var stueck := 0
	var uhr := 0.0

class Bau:
	var id := 0
	var typ := ""
	var feld := Vector2i.ZERO
	var stufe := 1
	var fertig := false
	var baustelle := true      # wartet auf Material oder Hammer (Neubau oder Ausbau)
	var geliefert := {}        # Material auf der Baustelle
	var unterwegs := {}        # was Träger gerade herbringen
	var lager := {}            # Lagerbestand oder fertige Ware
	var vergeben := {}         # davon schon einem Träger versprochen
	var rein := {}             # Zutaten der Werkstatt, Korb im Haus, Tank der Rampe
	var bewohner := 0
	var hungrig := false
	var an := true
	var betankt := false
	var arbeiter: Pidi
	var bauer: Pidi
	var uhr := 0.0
	var bauuhr := 0.0
	var weg := false           # abgerissen
	var blech := 0             # Backstube: Nummer der gewählten Blechform
	var guete := 3             # Probe: so gut wurde der Hütte das Sammeln gezeigt (1 bis 3). Ihr Pidi trägt entsprechend 3, 4 oder 5

## Gast von einem anderen Planeten: landet an der Kapsel, kauft im Laden, geht wieder
class Gast:
	var id := 0
	var pos := Vector2.ZERO
	var pfad: Array[Vector2i] = []
	var tat := "hin"           # hin, wartet, kauft, weg
	var will := 1              # so viele Stück möchte er
	var hat := 0               # so viele hat er gekauft und trägt sie heim
	var laden: Bau
	var uhr := 0.0
	var blick := 1.0
	var hoch := false

class Pidi:
	var id := 0
	var pos := Vector2.ZERO
	var pfad: Array[Vector2i] = []
	var heim: Bau
	var arbeit: Bau
	var tat := "frei"          # frei, schlendern, hole, bringe, zur_arbeit, da, zu_natur, pfluecke, zurueck, zum_bau, baue
	var ding := ""
	var zahl := 0              # in der Hand
	var plan := 0              # versprochene Menge
	var von: Bau
	var zu: Bau
	var natur: Natur
	var uhr := 0.0
	var blick := 1.0
	var hoch := false          # läuft im Bild nach oben: Man sieht den Rücken

var land := PackedByteArray()
var zone := PackedByteArray()  # je Feld: 0 = Lichtung am Landeplatz, 1 bis 6 = Gebiet unter einer Wolke
var auf: Array[bool] = []      # je Gebiet: Wolke schon weg?
var zmitte: Array[Vector2i] = []   # je Gebiet: Feld in der Mitte, dort schwebt das Schild
var natur: Array[Natur] = []
var bauten: Array[Bau] = []
var pidis: Array[Pidi] = []
var gaeste: Array[Gast] = []
var taler := 0                 # Kasse (Planet 2): höchstens KASSE Taler
var bleche_fertig := {}        # Blechform (Nummer) -> so oft gebacken
var verkauft := 0              # Stück, die der Laden schon verkauft hat
var _halbe_zuletzt := -1       # letzte halbe Stunde des Tages, zu der schon Gäste kamen
var wege := {}                 # Vector2i -> true
var belegt := {}               # Vector2i -> Natur oder Bau
var netz := AStarGrid2D.new()
var kapsel: Bau
var zeit := 0.0
var tag := 1
var tagzeit := 0.0             # 0 bis Daten.TAG
var wunsch := 0                # Nummer des offenen Wunsches
var sterne := 0
var gestartet := false
var tuefteln: Array = []       # je Knobelziel: geschafft?
var satte_tage := 0
var frei := {}                 # was im Baumenü offen ist
var gesehen := {}              # Dinge, die schon einmal im Lager lagen
var ereignisse: Array[Dictionary] = []
var _naechste := 1
var _takt := 0.0
var gebiet := {}                # Vector2i -> Nummer des zusammenhängenden begehbaren Gebiets
var _gebiet_alt := true
var _zufall := RandomNumberGenerator.new()


func _init(saat := 7, leer := false) -> void:
	Daten.sicher()
	_zufall.seed = saat
	netz.region = Rect2i(0, 0, G, G)
	netz.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
	netz.update()
	land.resize(G * G)
	zone.resize(G * G)
	var m := Vector2(G, G) / 2.0
	var summe: Array[Vector2] = []
	var zahl: Array[int] = []
	for z in ZONEN + 1:
		auf.append(z == 0)
		summe.append(Vector2.ZERO)
		zahl.append(0)
		zmitte.append(Vector2i(G / 2, G / 2))
	for y in G:
		for x in G:
			var d := Vector2(x + .5, y + .5) - m
			var w := d.angle()
			var rad := G * .42 + sin(w * 3 + 1.0) * 1.3 + sin(w * 5 + 2.0) * .8
			land[y * G + x] = 1 if d.length() < rad else 0
			var z := zone_von(Vector2i(x, y))
			zone[y * G + x] = z
			if land[y * G + x] == 1:
				summe[z] += Vector2(x, y)
				zahl[z] += 1
	for z in range(1, ZONEN + 1):
		# Schild in die Mitte des Gebiets, auf ein Feld, das auch dazugehört
		var ziel := summe[z] / maxf(zahl[z], 1)
		var nah := INF
		for y in G:
			for x in G:
				var f := Vector2i(x, y)
				if not ist_land(f) or zone[y * G + x] != z or Vector2(f).distance_to(ziel) >= nah: continue
				nah = Vector2(f).distance_to(ziel)
				zmitte[z] = f
	for t in Daten.TUEFTELN: tuefteln.append(false)
	if leer:
		_netz_neu()
		return
	var c := Vector2i(G / 2, G / 2)
	# Die Lichtung am Landeplatz: Essen und Baustoff. Alles andere liegt unter Wolken.
	for e: Array in Daten.LICHTUNG: _hain(e[0], c + Vector2i(int(e[1]), int(e[2])), int(e[3]), int(e[4]), 0)
	for e: Array in Daten.HAINE: _hain(e[1], c + Vector2i(int(e[2]), int(e[3])), int(e[4]), int(e[5]), int(e[0]))
	for z in range(1, ZONEN + 1): _lege_geschenk(z)
	_netz_neu()
	kapsel = _neuer_bau("landeplatz", c)
	kapsel.fertig = true
	kapsel.baustelle = false
	kapsel.lager = (Daten.START.lager as Dictionary).duplicate()
	for d: String in kapsel.lager: gesehen[d] = true
	kapsel.rein = (Daten.START.rein as Dictionary).duplicate()
	kapsel.bewohner = int(Daten.START.get("pidis", 3))
	for i in kapsel.bewohner: _neuer_pidi(kapsel)
	_schalte_frei()


## Welches Gebiet? 0 ist die Lichtung um den Landeplatz samt Apfelhain und Waldrand, drumherum sechs Stücke wie bei einer Torte
static func zone_von(f: Vector2i) -> int:
	var d := Vector2(f) + Vector2(.5, .5) - Vector2(G, G) / 2.0
	if d.length() < 4.9 or (d - Vector2(5.5, -1.5)).length() < 3.3 or (d - Vector2(-1.5, -5.5)).length() < 3.9: return 0
	var stueck := int(fposmod(rad_to_deg(d.angle()) + 30, 360) / 60)
	return int([5, 3, 4, 1, 6, 2][stueck])

func sichtbar(f: Vector2i) -> bool:
	return f.x >= 0 and f.y >= 0 and f.x < G and f.y < G and auf[zone[f.y * G + f.x]]

## Land, das nicht unter einer Wolke liegt: Nur hier wird gebaut und gelaufen
func frei_land(f: Vector2i) -> bool: return ist_land(f) and auf[zone[f.y * G + f.x]]

func _netz_neu() -> void:
	_gebiet_alt = true
	for y in G:
		for x in G:
			var f := Vector2i(x, y)
			netz.set_point_solid(f, not frei_land(f) or belegt.has(f))

func _lege_geschenk(z: int) -> void:
	var bestes := Vector2i(-1, -1)
	var nah := INF
	for y in G:
		for x in G:
			var f := Vector2i(x, y)
			if not ist_land(f) or zone[y * G + x] != z or belegt.has(f): continue
			var frei := 0
			for n in NACHBARN:
				if ist_land(f + n) and not belegt.has(f + n): frei += 1
			var s := Vector2(f).distance_to(Vector2(zmitte[z])) + (0.0 if frei >= 3 else 3.0)
			if s < nah:
				nah = s
				bestes = f
	if bestes.x < 0: return
	var o := Natur.new()
	o.typ = "geschenk"
	o.feld = bestes
	o.stueck = 1
	natur.append(o)
	belegt[bestes] = o

func _hain(typ: String, mitte: Vector2i, zahl: int, streu: int, z := -1) -> void:
	var gesetzt := 0
	for versuch in 300:
		if gesetzt >= zahl: return
		var f := mitte + Vector2i(_zufall.randi_range(-streu, streu), _zufall.randi_range(-streu, streu))
		if not ist_land(f) or belegt.has(f) or (f - Vector2i(G / 2, G / 2)).length() < 2.5: continue
		if z >= 0 and zone[f.y * G + f.x] != z: continue
		# Lücken lassen, damit Pidis an jedes Vorkommen herankommen
		var nah := 0
		for n in NACHBARN:
			if belegt.has(f + n): nah += 1
		if nah > 1: continue
		var o := Natur.new()
		o.typ = typ
		o.feld = f
		o.stueck = int(Daten.NATUR[typ].voll)
		natur.append(o)
		belegt[f] = o
		gesetzt += 1


# ---------- Gebiete: Was ist zu Fuß erreichbar? ----------
## Nummeriert alle zusammenhängenden begehbaren Flächen. Ein zugebautes Gebäude hat kein Nachbarfeld im Gebiet der Kapsel
func _gebiete() -> void:
	gebiet.clear()
	var nr := 0
	for y in G:
		for x in G:
			var s := Vector2i(x, y)
			if gebiet.has(s) or not frei_land(s) or belegt.has(s): continue
			nr += 1
			var offene: Array[Vector2i] = [s]
			gebiet[s] = nr
			while not offene.is_empty():
				var c: Vector2i = offene.pop_back()
				for n in NACHBARN:
					var k := c + n
					if gebiet.has(k) or not frei_land(k) or belegt.has(k): continue
					gebiet[k] = nr
					offene.append(k)
	_gebiet_alt = false

func gebiet_bei(pos: Vector2) -> int:
	if _gebiet_alt: _gebiete()
	return int(gebiet.get(Vector2i(pos.floor()), 0))

func hat_zugang(ziel: Array[Vector2i], nr: int) -> bool:
	if _gebiet_alt: _gebiete()
	if nr <= 0: return false
	for f in ziel:
		for n in NACHBARN:
			if int(gebiet.get(f + n, 0)) == nr: return true
	return false

## Das Gebiet, in dem die Kapsel steht: Von dort kommen alle Pidis
func hauptgebiet() -> int:
	if _gebiet_alt: _gebiete()
	for f in felder(kapsel):
		for n in NACHBARN:
			if gebiet.has(f + n): return int(gebiet[f + n])
	return 0

## Wie viele Gebäude sind zugebaut, also von der Kapsel aus nicht mehr zu erreichen?
func zugebaut() -> int:
	var nr := hauptgebiet()
	var n := 0
	for b in bauten:
		if not hat_zugang(felder(b), nr): n += 1
	return n

## Kommt ein Pidi von der Kapsel aus an dieses Vorkommen heran? Unter einer Wolke oder hinter einer Häuserreihe nicht
func erreichbar(o: Natur) -> bool: return sichtbar(o.feld) and hat_zugang(felder_ab(o.feld, 1), hauptgebiet())

## Alles, was gerade zugebaut ist: Gebäude und Vorkommen, an die von der Kapsel aus niemand herankommt
func _zu_liste() -> Array:
	var nr := hauptgebiet()
	var l: Array = []
	for b in bauten:
		if not hat_zugang(felder(b), nr): l.append(b)
	for o in natur:
		if Daten.NATUR[o.typ].gibt != "" and sichtbar(o.feld) and not hat_zugang(felder_ab(o.feld, 1), nr): l.append(o)
	return l

## Würde ein Gebäude auf diesem Feld sich selbst, ein anderes Gebäude oder ein Vorkommen (Baum, Wiese, Fels) zubauen?
func sperrt(typ: String, f: Vector2i, ausser: Bau = null) -> bool:
	if typ == "weg": return false
	var vorher := _zu_liste()
	var alt := {}
	var probe := ausser
	var alt_feld := f
	if ausser:
		for k in felder(ausser):
			alt[k] = belegt[k]
			belegt.erase(k)
		alt_feld = ausser.feld
		ausser.feld = f
	else:
		probe = Bau.new()
		probe.typ = typ
		probe.feld = f
	for k in felder(probe): belegt[k] = probe
	_gebiet_alt = true
	var neu := not ausser and not hat_zugang(felder(probe), hauptgebiet())
	for x: Variant in _zu_liste():
		if not vorher.has(x): neu = true
	for k in felder(probe): belegt.erase(k)
	if ausser: ausser.feld = alt_feld
	for k: Vector2i in alt: belegt[k] = alt[k]
	_gebiet_alt = true
	return neu


# ---------- Auskunft ----------
func ist_land(f: Vector2i) -> bool:
	return f.x >= 0 and f.y >= 0 and f.x < G and f.y < G and land[f.y * G + f.x] == 1

func felder(b: Bau) -> Array[Vector2i]: return felder_ab(b.feld, Daten.gross(b.typ))

func felder_ab(f: Vector2i, gross: int) -> Array[Vector2i]:
	var l: Array[Vector2i] = []
	for y in gross:
		for x in gross: l.append(f + Vector2i(x, y))
	return l

func mitte(b: Bau) -> Vector2: return Vector2(b.feld) + Vector2.ONE * Daten.gross(b.typ) * .5

func ist_lager(b: Bau) -> bool: return Daten.BAUTEN[b.typ].has("kisten")
func ist_haus(b: Bau) -> bool: return Daten.BAUTEN[b.typ].has("plaetze")
func ist_werk(b: Bau) -> bool: return Daten.BAUTEN[b.typ].has("raus") or Daten.BAUTEN[b.typ].has("bleche")
func ist_laden(b: Bau) -> bool: return Daten.BAUTEN[b.typ].has("verkauft")

## Was diese Werkstatt gerade macht: {rein, raus, dauer}. In der Backstube bestimmt das gewählte Blech: Reihen mal Spalten Stück
func rezept(b: Bau) -> Dictionary:
	var D: Dictionary = Daten.BAUTEN[b.typ]
	if not D.has("bleche"): return D
	var t: Dictionary = (D.bleche as Array)[clampi(b.blech, 0, (D.bleche as Array).size() - 1)]
	return {rein = t.rein, raus = {D.backt: int(t.reihen) * int(t.spalten)}, dauer = t.dauer}

## So viel fertige Ware passt in das Gebäude (eine Kiste, in der Backstube drei Bleche)
func fasst(b: Bau) -> int: return int(Daten.BAUTEN[b.typ].get("platz", KISTE))

## Darf dieses Blech schon gewählt werden?
func blech_frei(b: Bau, i: int) -> bool:
	var l: Array = Daten.BAUTEN[b.typ].get("bleche", [])
	return i >= 0 and i < l.size() and (not (l[i] as Dictionary).has("frei") or frei.has(l[i].frei))

func setze_blech(b: Bau, i: int) -> bool:
	if not blech_frei(b, i) or b.blech == i: return false
	b.blech = i
	b.uhr = 0
	ereignisse.append({art = "blech", bau = b})
	return true

## Uhrzeit auf Planeten mit Uhr: Der Tag läuft von 7 bis 19 Uhr
func stunde() -> float: return 7.0 + tagzeit / Daten.TAG * 12.0
func hat_uhr() -> bool: return Daten.planet >= 2
func laden_offen() -> bool: return hat_uhr() and stunde() >= float(P2.LADEN_AUF) and stunde() < float(P2.LADEN_ZU)
func ist_sammler(b: Bau) -> bool: return Daten.BAUTEN[b.typ].has("sammelt")
func braucht_pidi(b: Bau) -> bool: return ist_werk(b) or ist_sammler(b) or ist_laden(b)

func plaetze(b: Bau) -> int:
	var l: Array = Daten.BAUTEN[b.typ].plaetze
	return int(l[mini(b.stufe, l.size()) - 1])

func hoechste_stufe(typ: String) -> int: return 1 + (Daten.BAUTEN[typ].get("stufen", []) as Array).size()

## Material, das die Baustelle gerade braucht (Neubau oder nächste Stufe)
func kosten(b: Bau) -> Dictionary:
	if not b.baustelle: return {}
	if not b.fertig: return Daten.BAUTEN[b.typ].kosten
	return (Daten.BAUTEN[b.typ].stufen as Array)[b.stufe - 1]

func material_da(b: Bau) -> bool:
	var k := kosten(b)
	for d: String in k:
		if int(b.geliefert.get(d, 0)) < int(k[d]): return false
	return true

## Was im Korb eines Hauses liegen soll: Früchte für zwei Tage, ab Stufe 2 Saft, ab Stufe 3 Kuchen
func korb_soll(b: Bau) -> Dictionary:
	var s := {frucht = plaetze(b) * 2}
	if b.typ == "haus" and b.stufe >= 2: s[Daten.KORB[0]] = 2
	if b.typ == "haus" and b.stufe >= 3: s[Daten.KORB[1]] = 2
	return s

func im_korb(b: Bau, art: String) -> int:
	if art != "frucht": return int(b.rein.get(art, 0))
	var n := 0
	for d in Daten.FRUCHT: n += int(b.rein.get(d, 0))
	return n

## Was ein Haus für n Pidis an einem Tag isst
func mahlzeit(b: Bau, n: int) -> Dictionary:
	var m := {frucht = n}
	if b.typ == "haus" and b.stufe >= 2: m[Daten.KORB[0]] = 1
	if b.typ == "haus" and b.stufe >= 3: m[Daten.KORB[1]] = 1
	return m

func fehlt_essen(b: Bau) -> Dictionary:
	var f := {}
	var m := mahlzeit(b, b.bewohner)
	for art: String in m:
		var n := int(m[art]) - im_korb(b, art)
		if n > 0: f[art] = n
	return f

func vorrat(ding: String) -> int:
	if ding == "taler": return taler
	var n := 0
	for b in bauten:
		if ist_lager(b) and b.fertig: n += int(b.lager.get(ding, 0))
	return n

func _kommt_ins_lager(ding: String) -> int:
	var n := 0
	for b in bauten:
		if ist_lager(b) and b.fertig: n += int(b.unterwegs.get(ding, 0))
	return n

## Wie viel von einem Ding noch in dieses Lager passt (Kisten zu je 10, eine Sorte je Kiste)
func platz(b: Bau, ding: String) -> int:
	# Die Kapsel hat für jede Sorte genau eine Kiste. So ist für alles Neue immer Platz.
	if b.typ == "landeplatz": return maxi(0, Daten.KAPSELKISTE - int(b.lager.get(ding, 0)) - int(b.unterwegs.get(ding, 0)))
	var benutzt := 0
	for d: String in b.lager:
		benutzt += ceili((int(b.lager[d]) + int(b.unterwegs.get(d, 0))) / float(KISTE))
	for d: String in b.unterwegs:
		if not b.lager.has(d): benutzt += ceili(int(b.unterwegs[d]) / float(KISTE))
	var n := int(b.lager.get(ding, 0)) + int(b.unterwegs.get(ding, 0))
	var teil := (KISTE - n % KISTE) % KISTE
	return teil + maxi(0, int(Daten.BAUTEN[b.typ].kisten) - benutzt) * KISTE

func kisten_gesamt() -> int:
	var n := 0
	for b in bauten:
		if ist_lager(b) and b.fertig: n += int(Daten.BAUTEN[b.typ].kisten)
	return n

func kisten_benutzt() -> int:
	var n := 0
	for b in bauten:
		if not ist_lager(b) or not b.fertig or b == kapsel: continue
		for d: String in b.lager: n += ceili(int(b.lager[d]) / float(KISTE))
	return n

## Stau: Eine Hütte oder Werkstatt ist voll, und im Lager ist für diese Sorte kein Platz mehr (obwohl noch keine 20 da sind)
func stau() -> bool:
	for b in bauten:
		if not b.fertig or ist_lager(b): continue
		for d: String in b.lager:
			if int(b.lager[d]) >= KISTE and vorrat(d) + _kommt_ins_lager(d) < Daten.GRENZE and not _lager_fuer(b, d): return true
	return false

func ware(b: Bau) -> int:
	var n := 0
	for d: String in b.lager: n += int(b.lager[d])
	return n

func offen(b: Bau, ding: String) -> int: return int(b.lager.get(ding, 0)) - int(b.vergeben.get(ding, 0))

func zahl_bauten(typ: String, ab_stufe := 1) -> int:
	var n := 0
	for b in bauten:
		if b.typ == typ and b.fertig and b.stufe >= ab_stufe: n += 1
	return n

func freie_pidis() -> int:
	var n := 0
	for p in pidis:
		if not p.arbeit: n += 1
	return n

func schmuck_nah(b: Bau) -> bool:
	for s in bauten:
		if s.fertig and Daten.BAUTEN[s.typ].has("schmuck") and (s.feld - b.feld).length() <= 2.9: return true
	return false

## Warum ein Gebäude gerade nichts tut: "" oder zu (zugebaut), pidi, voll, leer, aus, fern (nichts zu sammeln in Reichweite)
func sorge(b: Bau) -> String:
	if not hat_zugang(felder(b), hauptgebiet()): return "zu"
	if not b.fertig: return ""
	if not b.an: return "aus"
	if ist_sammler(b) and sammelbar(b).is_empty(): return "fern"
	if ist_werk(b) and _ware_voll(b): return "voll"
	if ist_sammler(b):
		for d: String in b.lager:
			if int(b.lager[d]) >= KISTE: return "voll"
	# Ein Gebäude ohne Pidi, das gerade Pause hat (halb voll, sein Pidi trägt solange), braucht keinen
	if braucht_pidi(b) and not b.arbeiter: return "pidi" if _arbeit_da(b, true) else ""
	if ist_werk(b) and not _zutaten_da(b): return "leer"
	return ""

## Die Vorkommen, die der Pidi dieser Hütte wirklich holen kann: in Reichweite und zu Fuß zu erreichen
func sammelbar(b: Bau) -> Array[Natur]:
	var l: Array[Natur] = []
	for o in natur_in_reichweite(b.feld, b.typ):
		if erreichbar(o): l.append(o)
	return l

## Gibt es in diesem Gebäude für einen Pidi etwas zu tun? Eine volle Hütte oder Werkstatt schickt ihren Pidi zum Tragen.
## neu = true: Ein neuer Pidi kommt erst, wenn höchstens noch eine halbe Kiste da ist. So läuft keiner ständig hin und her
func _arbeit_da(b: Bau, neu: bool) -> bool:
	if ist_laden(b): return true
	if ist_werk(b): return ware(b) <= fasst(b) / 2 if neu else not _ware_voll(b)
	for o in sammelbar(b):
		if int(b.lager.get(Daten.NATUR[o.typ].gibt, 0)) < (KISTE / 2 + 1 if neu else KISTE): return true
	return false

func natur_in_reichweite(f: Vector2i, typ: String) -> Array[Natur]:
	var l: Array[Natur] = []
	var D: Dictionary = Daten.BAUTEN[typ]
	if not D.has("sammelt"): return l
	for o in natur:
		var d := o.feld - f
		if maxi(absi(d.x), absi(d.y)) <= int(D.weite) and (D.sammelt as Array).has(Daten.NATUR[o.typ].gibt) and sichtbar(o.feld): l.append(o)
	return l


# ---------- Befehle des Spielers ----------
func kann_bauen(typ: String, f: Vector2i, ausser: Bau = null) -> bool:
	for k in felder_ab(f, Daten.gross(typ)):
		if not frei_land(k): return false
		if belegt.has(k) and belegt[k] != ausser: return false
	return true

func baue(typ: String, f: Vector2i) -> Bau:
	if not frei.has(typ) or not kann_bauen(typ, f) or sperrt(typ, f): return null
	if typ == "weg":
		if wege.has(f): return null
		wege[f] = true
		netz.set_point_weight_scale(f, .4)
		ereignisse.append({art = "weg", feld = f})
		return null
	if (typ == Daten.WAHRZEICHEN or typ == "rampe") and zahl_alle(typ) > 0: return null
	var b := _neuer_bau(typ, f)
	_plane_neu()
	ereignisse.append({art = "gesetzt", bau = b})
	return b

## Ein Gebäude steht sofort fertig da (Probe: Es kommt fertig vom Händler)
func baue_fertig(typ: String, f: Vector2i) -> Bau:
	var b := baue(typ, f)
	if b: _fertig(b)
	return b

## Waren von außen ins Lager legen (Probe: ein gefüllter Korb). Was nicht passt, kullert davon
func gib_ins_lager(ding: String, n: int) -> void:
	gesehen[ding] = true
	_notlager(ding, n)

## Waren aus dem Lager nehmen, wenn genug da ist
func nimm_aus_lager(ding: String, n: int) -> bool:
	if verfuegbar(ding) < n: return false
	var rest := n
	for b in bauten:
		if rest <= 0 or not ist_lager(b) or not b.fertig: continue
		var m := mini(rest, maxi(0, offen(b, ding)))
		if m <= 0: continue
		b.lager[ding] = int(b.lager[ding]) - m
		rest -= m
	return true

func zahl_alle(typ: String) -> int:
	var n := 0
	for b in bauten:
		if b.typ == typ: n += 1
	return n

func weg_weg(f: Vector2i) -> void:
	if not wege.has(f): return
	wege.erase(f)
	netz.set_point_weight_scale(f, 1)

func _neuer_bau(typ: String, f: Vector2i) -> Bau:
	var b := Bau.new()
	b.id = _naechste
	_naechste += 1
	b.typ = typ
	b.feld = f
	bauten.append(b)
	_belege(b, true)
	return b

func _belege(b: Bau, an: bool) -> void:
	_gebiet_alt = true
	for k in felder(b):
		if an:
			belegt[k] = b
			weg_weg(k)
		else: belegt.erase(k)
		netz.set_point_solid(k, an)
	if not an: return
	# Pidis, die hier stehen, treten zur Seite
	for p in pidis:
		if belegt.get(Vector2i(p.pos.floor())) == b:
			var z := _freies_feld_bei(Vector2i(p.pos.floor()))
			p.pos = Vector2(z) + Vector2(.5, .5)
			p.pfad.clear()

func _freies_feld_bei(f: Vector2i) -> Vector2i:
	for r in range(1, G):
		for y in range(-r, r + 1):
			for x in range(-r, r + 1):
				var k := f + Vector2i(x, y)
				if maxi(absi(x), absi(y)) == r and frei_land(k) and not belegt.has(k): return k
	return f

func kann_ausbauen(b: Bau) -> String:
	## "" = geht, sonst der Grund: fertig, zu, schmuck
	if not b.fertig or b.baustelle or b.stufe >= hoechste_stufe(b.typ): return "fertig"
	if not frei.has("%s%d" % [b.typ, b.stufe + 1]): return "zu"
	if b.typ == "haus" and b.stufe == 2 and not schmuck_nah(b): return "schmuck"
	return ""

func baue_aus(b: Bau) -> bool:
	if kann_ausbauen(b) != "": return false
	b.baustelle = true
	b.geliefert = {}
	b.bauuhr = 0
	ereignisse.append({art = "gesetzt", bau = b})
	return true

func schalte(b: Bau) -> void:
	b.an = not b.an
	if not b.an and b.arbeiter: _entlasse(b)

func versetze(b: Bau, f: Vector2i) -> bool:
	if not kann_bauen(b.typ, f, b) or sperrt(b.typ, f, b): return false
	_belege(b, false)
	b.feld = f
	_belege(b, true)
	if b.arbeiter:
		_gib_zurueck(b.arbeiter)
		b.arbeiter.tat = "zur_arbeit"
	if b.bauer and b.bauer.tat == "baue": b.bauer.tat = "zum_bau"
	_plane_neu()
	ereignisse.append({art = "gesetzt", bau = b})
	return true

func kann_abreissen(b: Bau) -> bool:
	return b != kapsel and b.bewohner == 0 and not ((b.typ == Daten.WAHRZEICHEN or b.typ == "rampe") and b.fertig)

func reisse_ab(b: Bau) -> bool:
	if not kann_abreissen(b): return false
	b.weg = true
	for p in pidis:
		if p.von == b or p.zu == b: _abbruch(p)
	if b.arbeiter: _entlasse(b)
	# Alles Material kommt zurück ins Lager, solange dort Platz ist
	var zurueck := b.geliefert.duplicate()
	if b.fertig:
		for d: String in Daten.BAUTEN[b.typ].kosten: zurueck[d] = int(zurueck.get(d, 0)) + int(Daten.BAUTEN[b.typ].kosten[d])
	for quelle: Dictionary in [b.lager, b.rein]:
		for d: String in quelle: zurueck[d] = int(zurueck.get(d, 0)) + int(quelle[d])
	_belege(b, false)
	bauten.erase(b)
	for d: String in zurueck: _notlager(d, int(zurueck[d]))
	_plane_neu()
	return true

# ---------- Wolken und Geschenke ----------
func kosten_wolke(z: int) -> Dictionary: return Daten.WOLKEN[z - 1].kosten

## Was unter einer Wolke liegt, als Liste von Dingen (das Häufigste zuerst). Teiche zählen als Wasser.
func unter_wolke(z: int) -> Array[String]:
	var n := {}
	for o in natur:
		if zone[o.feld.y * G + o.feld.x] != z or o.typ == "geschenk": continue
		var d: String = Daten.NATUR[o.typ].gibt
		if d == "": d = "wasser"
		n[d] = int(n.get(d, 0)) + (1 if d == "wasser" else 3)
	var l: Array[String] = []
	l.assign(n.keys())
	l.sort_custom(func(a: String, b: String) -> bool: return int(n[a]) > int(n[b]))
	return l

## Was im Lager liegt und noch keinem Träger versprochen ist
func verfuegbar(ding: String) -> int:
	if ding == "taler": return taler
	var n := 0
	for b in bauten:
		if ist_lager(b) and b.fertig: n += maxi(0, offen(b, ding))
	return n

func kann_entdecken(z: int) -> bool:
	if z < 1 or z > ZONEN or auf[z] or not frei.has("wolke"): return false
	var k := kosten_wolke(z)
	for d: String in k:
		if verfuegbar(d) < int(k[d]): return false
	return true

## Die Wolke wegschicken: kostet Waren aus dem Lager, deckt das Gebiet auf
func entdecke(z: int, umsonst := false) -> bool:
	if z < 1 or z > ZONEN or auf[z] or not (umsonst or kann_entdecken(z)): return false
	if not umsonst:
		var k := kosten_wolke(z)
		for d: String in k:
			var rest := int(k[d])
			var vorher := vorrat(d)
			for b in bauten:
				if rest <= 0 or not ist_lager(b) or not b.fertig: continue
				var m := mini(rest, maxi(0, offen(b, d)))
				if m <= 0: continue
				b.lager[d] = int(b.lager[d]) - m
				rest -= m
				ereignisse.append({art = "minus", bau = b, ding = d, zahl = m, vorher = vorher})
				vorher -= m
	auf[z] = true
	_netz_neu()
	_plane_neu()
	ereignisse.append({art = "wolke", zone = z})
	return true

func wolken_weg() -> int:
	var n := 0
	for z in range(1, ZONEN + 1):
		if auf[z]: n += 1
	return n

## Passt der Inhalt eines Geschenks ins Lager?
func geschenk_passt(o: Natur) -> bool:
	var inhalt: Dictionary = Daten.WOLKEN[zone[o.feld.y * G + o.feld.x] - 1].fund
	for d: String in inhalt:
		var frei := 0
		for b in bauten:
			if ist_lager(b) and b.fertig: frei += platz(b, d)
		if mini(frei, Daten.GRENZE - vorrat(d) - _kommt_ins_lager(d)) < int(inhalt[d]): return false
	return true

## Ein Geschenk auspacken: Der Inhalt kommt ins Lager
func oeffne(o: Natur) -> bool:
	if o.typ != "geschenk" or not natur.has(o) or not sichtbar(o.feld) or not geschenk_passt(o): return false
	var inhalt: Dictionary = Daten.WOLKEN[zone[o.feld.y * G + o.feld.x] - 1].fund
	natur.erase(o)
	belegt.erase(o.feld)
	netz.set_point_solid(o.feld, false)
	_gebiet_alt = true
	for d: String in inhalt:
		_notlager(d, int(inhalt[d]))
		gesehen[d] = true
	ereignisse.append({art = "fund", feld = o.feld, inhalt = inhalt})
	return true

## Ein sichtbares Vorkommen dieser Sorte, an das keine Sammelhütte heranreicht (oder null)
func ohne_huette(ding: String) -> Natur:
	for o in natur:
		if Daten.NATUR[o.typ].gibt != ding or not erreichbar(o): continue
		var erreicht := false
		for b in bauten:
			if not ist_sammler(b) or not (Daten.BAUTEN[b.typ].sammelt as Array).has(ding): continue
			var d := o.feld - b.feld
			if maxi(absi(d.x), absi(d.y)) <= int(Daten.BAUTEN[b.typ].weite): erreicht = true
		if not erreicht: return o
	return null

## Holt irgendeine Hütte diese Sorte? Ein zugebautes Vorkommen zählt nicht: Dort kommt kein Pidi hin
func wird_gesammelt(ding: String) -> bool:
	for b in bauten:
		if not ist_sammler(b) or not b.an: continue      # auch eine Hütte, die noch gebaut wird: Gleich sammelt sie
		for o in sammelbar(b):
			if Daten.NATUR[o.typ].gibt == ding: return true
	return false

## Ein Vorkommen dieser Sorte, das zu sehen, aber zugebaut ist
func verbaut(ding: String) -> Natur:
	for o in natur:
		if Daten.NATUR[o.typ].gibt == ding and sichtbar(o.feld) and not erreichbar(o): return o
	return null

## Wächst diese Sorte in der Natur (und kommt nicht aus einer Werkstatt)?
func ist_roh(ding: String) -> bool:
	for n: String in Daten.NATUR:
		if Daten.NATUR[n].gibt == ding: return true
	return false

## Gibt es dieses Ding irgendwo zu sammeln, wo keine Wolke liegt?
func waechst_sichtbar(ding: String) -> bool:
	for o in natur:
		if Daten.NATUR[o.typ].gibt == ding and sichtbar(o.feld): return true
	return false

## Unter welcher Wolke liegt dieses Ding? 0 = unter keiner
func wolke_mit(ding: String) -> int:
	for o in natur:
		if Daten.NATUR[o.typ].gibt == ding and not sichtbar(o.feld): return zone[o.feld.y * G + o.feld.x]
	return 0


func starte() -> bool:
	for b in bauten:
		if b.typ == "rampe" and b.betankt and not gestartet:
			gestartet = true
			ereignisse.append({art = "start", bau = b})
			return true
	return false


# ---------- Ablauf ----------
func tick(dt: float) -> void:
	zeit += dt
	tagzeit += dt
	if tagzeit >= Daten.TAG:
		tagzeit -= Daten.TAG
		tag += 1
		if Daten.ESSEN: _fruehstueck()
		else: ereignisse.append({art = "morgen"})
	for o in natur:
		var D: Dictionary = Daten.NATUR[o.typ]
		if o.stueck >= int(D.voll): continue
		o.uhr += dt
		if o.uhr >= float(D.wachsen):
			o.uhr = 0
			o.stueck += 1
	_takt += dt
	if _takt >= 1.5:
		_takt = 0
		if Daten.ESSEN:
			_fuelle_kapselkorb()
			_nachessen()
			_einzug()
		_teile_arbeit()
		_zahle_bau()
		_pruefe_tuefteln()
	for b in bauten: _bau_tick(b, dt)
	for p in pidis: _pidi_tick(p, dt)
	if hat_uhr():
		_gaeste_kommen()
		for i in range(gaeste.size() - 1, -1, -1):
			if _gast_tick(gaeste[i], dt): gaeste.remove_at(i)
	_pruefe_wunsch()

# ---------- Kasse, Laden, Gäste (ab Planet 2) ----------
## Taler in den Baukosten zahlt die Kasse von selbst, sobald genug da ist. Dafür braucht es keinen Träger
func _zahle_bau() -> void:
	for b in bauten:
		if not b.baustelle: continue
		var fehlt := int(kosten(b).get("taler", 0)) - int(b.geliefert.get("taler", 0))
		var n := mini(fehlt, taler)
		if n <= 0: continue
		taler -= n
		b.geliefert["taler"] = int(b.geliefert.get("taler", 0)) + n
		ereignisse.append({art = "geliefert", bau = b, ding = "taler", zahl = n})

## Der Laden, der am ehesten etwas zu verkaufen hat
func _laden_fuer_gast() -> Bau:
	var bester: Bau
	for b in bauten:
		if not ist_laden(b) or not b.fertig or not b.an or not b.arbeiter or not hat_zugang(felder(b), hauptgebiet()): continue
		if not bester or int(b.rein.get(Daten.BAUTEN[b.typ].verkauft, 0)) > int(bester.rein.get(Daten.BAUTEN[bester.typ].verkauft, 0)): bester = b
	return bester

## Jede volle Stunde kommt ein Gast, solange der Laden offen hat. Um halb 3 landet die Ausflugsrakete mit mehreren Gästen
func _gaeste_kommen() -> void:
	var halbe := int(floor((stunde() - 7.0) * 2.0))
	if halbe == _halbe_zuletzt: return
	_halbe_zuletzt = halbe
	var uhr := 7.0 + halbe * .5
	if uhr < float(P2.LADEN_AUF) or uhr >= float(P2.LADEN_ZU): return
	var zahl := 0
	if is_equal_approx(uhr, float(P2.AUSFLUG)): zahl = int(P2.AUSFLUG_GAESTE)
	elif is_equal_approx(fmod(uhr, 1.0), 0.0): zahl = 1
	var l := _laden_fuer_gast()
	if zahl == 0 or not l: return
	if zahl > 1: ereignisse.append({art = "ausflug", zahl = zahl})
	for i in zahl:
		var g := Gast.new()
		g.id = _naechste
		_naechste += 1
		g.pos = Vector2(_freies_feld_bei(kapsel.feld)) + Vector2(.5, .5)
		g.will = _zufall.randi_range(1, 5)
		g.laden = l
		g.uhr = i * .7
		var start := Vector2i(g.pos.floor())
		var kand: Array[Vector2i] = []
		for f in felder(l):
			for n in NACHBARN:
				if frei_land(f + n) and not belegt.has(f + n): kand.append(f + n)
		kand.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return (a - start).length_squared() < (b - start).length_squared())
		for k in kand:
			var w := netz.get_id_path(start, k)
			if w.size() > 0:
				g.pfad.assign(w.slice(1))
				break
		gaeste.append(g)
		ereignisse.append({art = "gast", gast = g})

func _gast_laeuft(g: Gast, dt: float) -> bool:
	if g.pfad.is_empty(): return true
	var rest := (3.0 if wege.has(Vector2i(g.pos.floor())) else 1.9) * dt
	while rest > 0 and not g.pfad.is_empty():
		var z := Vector2(g.pfad[0]) + Vector2(.5, .5)
		var d := z - g.pos
		var l := d.length()
		if absf(d.x - d.y) > .01: g.blick = signf(d.x - d.y)
		if absf(d.x + d.y) > .01: g.hoch = d.x + d.y < 0
		if l <= rest:
			g.pos = z
			rest -= l
			g.pfad.pop_front()
		else:
			g.pos += d / l * rest
			rest = 0
	return g.pfad.is_empty()

## Ein Gast kauft: so viele Stück, wie er will und da sind. Er zahlt mit der kleinsten Münze oder dem kleinsten Schein, der reicht,
## und bekommt den Rest zurück. Ist die Kasse voll, wird nichts verkauft (mehr als KASSE Taler passen nicht hinein)
func _verkaufe(g: Gast) -> bool:
	var l := g.laden
	if not l or l.weg or not l.fertig or not l.an or not l.arbeiter: return false
	var D: Dictionary = Daten.BAUTEN[l.typ]
	var ding: String = D.verkauft
	var n := mini(g.will, int(l.rein.get(ding, 0)))
	n = mini(n, (int(P2.KASSE) - taler) / int(D.preis))
	if n <= 0: return false
	var preis := n * int(D.preis)
	var gezahlt := preis
	for m: int in [1, 2, 5, 10, 20, 50]:
		if m >= preis:
			gezahlt = m
			break
	l.rein[ding] = int(l.rein[ding]) - n
	g.hat = n
	taler += preis
	verkauft += n
	ereignisse.append({art = "verkauf", bau = l, ding = ding, zahl = n, einzel = int(D.preis), preis = preis, gezahlt = gezahlt, zurueck = gezahlt - preis})
	return true

## true = der Gast ist wieder weg
func _gast_tick(g: Gast, dt: float) -> bool:
	match g.tat:
		"hin":
			g.uhr -= dt
			if g.uhr > 0: return false
			if _gast_laeuft(g, dt):
				g.tat = "wartet"
				g.uhr = 14.0
		"wartet":
			# Sind keine Kekse da, wartet der Gast eine Weile und singt. Dann geht er, ohne böse zu sein
			if _verkaufe(g):
				g.tat = "kauft"
				g.uhr = 1.6
			else:
				g.uhr -= dt
				if g.uhr <= 0 or not laden_offen(): g.tat = "kauft"
		"kauft":
			g.uhr -= dt
			if g.uhr > 0: return false
			g.tat = "weg"
			var start := Vector2i(g.pos.floor())
			var w := netz.get_id_path(start, _freies_feld_bei(kapsel.feld))
			g.pfad.assign(w.slice(1) if w.size() > 0 else [])
		"weg":
			if _gast_laeuft(g, dt): return true
	return false

func _bau_tick(b: Bau, dt: float) -> void:
	var D: Dictionary = Daten.BAUTEN[b.typ]
	if b.baustelle and b.bauer and b.bauer.tat == "baue":
		b.bauuhr += dt
		var n := 0
		for d: String in kosten(b): n += int(kosten(b)[d])
		if b.bauuhr >= 2.0 + n * .2: _fertig(b)
	if not b.fertig: return
	if D.has("quelle"):
		if int(b.lager.get(D.quelle, 0)) < 5:
			b.uhr += dt
			if b.uhr >= float(D.dauer):
				b.uhr = 0
				b.lager[D.quelle] = int(b.lager.get(D.quelle, 0)) + 1
	elif ist_werk(b) and b.an and b.arbeiter and b.arbeiter.tat == "da" and _zutaten_da(b) and not _ware_voll(b):
		var R := rezept(b)
		b.uhr += dt
		if b.uhr >= float(R.dauer):
			b.uhr = 0
			for d: String in R.rein: b.rein[d] = int(b.rein[d]) - int(R.rein[d])
			for d: String in R.raus: b.lager[d] = int(b.lager.get(d, 0)) + int(R.raus[d])
			if D.has("bleche"): bleche_fertig[b.blech] = int(bleche_fertig.get(b.blech, 0)) + 1
			ereignisse.append({art = "werk", bau = b})

func _ware_voll(b: Bau) -> bool:
	var n := ware(b)
	var R := rezept(b)
	for d: String in R.raus: n += int(R.raus[d])
	return n > fasst(b)

func _zutaten_da(b: Bau) -> bool:
	var r: Dictionary = rezept(b).rein
	for d: String in r:
		if int(b.rein.get(d, 0)) < int(r[d]): return false
	return true

func _fertig(b: Bau) -> void:
	if b.fertig: b.stufe += 1
	b.fertig = true
	b.baustelle = false
	b.geliefert = {}
	b.bauuhr = 0
	if b.bauer:
		b.bauer.tat = "frei"
		b.bauer.zu = null
		b.bauer = null
	ereignisse.append({art = "fertig", bau = b})

func _fruehstueck() -> void:
	var alle := true
	for b in bauten:
		if not ist_haus(b) or b.bewohner == 0: continue
		if _iss(b):
			b.hungrig = false
			ereignisse.append({art = "satt", bau = b})
		else:
			b.hungrig = true
			alle = false
			ereignisse.append({art = "hunger", bau = b})
	satte_tage = satte_tage + 1 if alle else 0
	ereignisse.append({art = "morgen"})

func _iss(b: Bau) -> bool:
	if not fehlt_essen(b).is_empty(): return false
	var m := mahlzeit(b, b.bewohner)
	for art: String in m:
		for i in int(m[art]):
			var d := art
			if art == "frucht":
				# von der Frucht nehmen, von der am meisten im Korb liegt
				d = Daten.FRUCHT[0]
				for f in Daten.FRUCHT:
					if int(b.rein.get(f, 0)) > int(b.rein.get(d, 0)): d = f
			b.rein[d] = int(b.rein[d]) - 1
	return true

func _nachessen() -> void:
	for b in bauten:
		if b.hungrig and _iss(b):
			b.hungrig = false
			ereignisse.append({art = "satt", bau = b})

## Die Kapsel ist Lager und Haus zugleich: Früchte wandern ohne Träger in ihren Korb
func _fuelle_kapselkorb() -> void:
	var fehlt := int(korb_soll(kapsel).frucht) - im_korb(kapsel, "frucht")
	for d in Daten.FRUCHT:
		var n := mini(fehlt, offen(kapsel, d))
		if n <= 0: continue
		kapsel.lager[d] = int(kapsel.lager[d]) - n
		kapsel.rein[d] = int(kapsel.rein.get(d, 0)) + n
		fehlt -= n

## Ein neuer Pidi zieht ein, wenn im Haus Platz ist und der Korb auch für ihn reicht
func _einzug() -> void:
	if pidis.size() >= Daten.PIDIS: return      # mehr Pidis gibt es auf diesem Planeten nicht
	for b in bauten:
		if not ist_haus(b) or not b.fertig or b.hungrig or b.bewohner >= plaetze(b): continue
		var reicht := true
		var m := mahlzeit(b, b.bewohner + 1)
		for art: String in m:
			if im_korb(b, art) < int(m[art]): reicht = false
		if not reicht: continue
		b.bewohner += 1
		var p := _neuer_pidi(b)
		ereignisse.append({art = "einzug", bau = b, pidi = p})
		return

func _neuer_pidi(heim: Bau) -> Pidi:
	var p := Pidi.new()
	p.id = _naechste
	_naechste += 1
	p.heim = heim
	p.pos = Vector2(_freies_feld_bei(kapsel.feld if kapsel else heim.feld)) + Vector2(.5, .5)
	p.uhr = _zufall.randf()
	pidis.append(p)
	return p

## Offene Arbeitsplätze besetzen. Ein Pidi bleibt immer frei zum Tragen und Bauen.
## Holz zuerst: Ohne Stämme kann das Dorf nicht wachsen.
## Wo nichts zu tun ist (Hütte oder Werkstatt voll, nichts zu sammeln), geht der Pidi tragen und kommt wieder, wenn Platz ist.
func _teile_arbeit() -> void:
	var offene: Array[Bau] = []
	for b in bauten:
		if b.arbeiter and b.arbeiter.tat == "da" and b.arbeiter.zahl == 0 and not _arbeit_da(b, false): _entlasse(b)
	for b in bauten:
		if braucht_pidi(b) and b.fertig and b.an and not b.arbeiter and hat_zugang(felder(b), hauptgebiet()) and _arbeit_da(b, true): offene.append(b)
	offene.sort_custom(func(a: Bau, b: Bau) -> bool: return _rang(a) * 10000 + a.id < _rang(b) * 10000 + b.id)
	for b in offene:
		if freie_pidis() < 2:
			# Arbeitet noch keine Holzhütte, holt sie sich einen Pidi von einem anderen Gebäude
			if b.typ != Daten.FREIHUETTE or _besetzt(Daten.FREIHUETTE) > 0: continue
			var opfer: Bau
			for o in bauten:
				if not o.arbeiter or o.typ == Daten.FREIHUETTE or (ist_sammler(o) and _sammler_besetzt() < 2): continue
				if not opfer or _rang(o) >= _rang(opfer): opfer = o
			if not opfer: continue
			_entlasse(opfer)
		var bester: Pidi
		var bd := INF
		for p in pidis:
			if p.arbeit or p.zahl > 0 or p.tat == "baue" or p.tat == "zum_bau" or not hat_zugang(felder(b), gebiet_bei(p.pos)): continue
			var d := p.pos.distance_to(mitte(b)) + (0.0 if p.tat == "frei" or p.tat == "schlendern" else 50.0)
			if d < bd:
				bd = d
				bester = p
		if not bester: return
		_abbruch(bester)
		bester.arbeit = b
		b.arbeiter = bester
		bester.tat = "zur_arbeit"
		if not _pfad_zu(bester, felder(b)): bester.pfad.clear()

## Wer zuerst einen Pidi bekommt: die Hütte für den Baustoff, dann die Hütte fürs Essen, dann die anderen Sammler, dann Werkstätten
func _rang(b: Bau) -> int:
	if b.typ == Daten.FREIHUETTE: return 0
	if not ist_sammler(b): return 3
	for d: String in Daten.BAUTEN[b.typ].sammelt:
		if Daten.FRUCHT.has(d): return 1
	return 2

func _sammler_besetzt() -> int:
	var n := 0
	for b in bauten:
		if ist_sammler(b) and b.typ != Daten.FREIHUETTE and b.arbeiter: n += 1
	return n

func _besetzt(typ: String) -> int:
	var n := 0
	for b in bauten:
		if b.typ == typ and b.arbeiter: n += 1
	return n

func _entlasse(b: Bau) -> void:
	var p := b.arbeiter
	b.arbeiter = null
	if not p: return
	_gib_zurueck(p)
	p.arbeit = null
	p.tat = "frei"
	p.pfad.clear()

## Was ein Sammler gerade in der Hand hat, landet in seiner Hütte
func _gib_zurueck(p: Pidi) -> void:
	if p.zahl > 0 and p.arbeit and not p.arbeit.weg: p.arbeit.lager[p.ding] = int(p.arbeit.lager.get(p.ding, 0)) + p.zahl
	elif p.zahl > 0: _notlager(p.ding, p.zahl)
	p.zahl = 0
	p.natur = null


# ---------- Pidis ----------
func _pidi_tick(p: Pidi, dt: float) -> void:
	match p.tat:
		"frei", "schlendern":
			p.uhr -= dt
			if p.uhr <= 0:
				p.uhr = .5
				if _suche_auftrag(p): return
				if p.tat == "frei" and _zufall.randf() < .3: _schlendere(p)
			if p.tat == "schlendern" and _laufe(p, dt * .5): p.tat = "frei"
		"hole":
			if not _laufe(p, dt): return
			var n := mini(p.plan, int(p.von.lager.get(p.ding, 0)))
			var vorher := vorrat(p.ding)
			p.von.lager[p.ding] = int(p.von.lager.get(p.ding, 0)) - n
			p.von.vergeben[p.ding] = int(p.von.vergeben.get(p.ding, 0)) - p.plan
			p.zu.unterwegs[p.ding] = int(p.zu.unterwegs.get(p.ding, 0)) - p.plan + n
			if int(p.von.lager[p.ding]) <= 0: p.von.lager.erase(p.ding)
			if ist_lager(p.von) and n > 0: ereignisse.append({art = "minus", bau = p.von, ding = p.ding, zahl = n, vorher = vorher})
			p.plan = n
			p.zahl = n
			p.von = null
			if n == 0:
				p.zu = null
				p.tat = "frei"
			else:
				p.tat = "bringe"
				if not _pfad_zu(p, felder(p.zu)): _abbruch(p)
		"bringe":
			if _laufe(p, dt): _gib_ab(p)
		"zur_arbeit":
			if _laufe(p, dt): p.tat = "da"
		"da":
			if not ist_sammler(p.arbeit): return
			p.uhr -= dt
			if p.uhr > 0: return
			p.uhr = .7
			var beste: Natur
			var bw := -INF
			for o in sammelbar(p.arbeit):
				if o.stueck <= 0 or int(p.arbeit.lager.get(Daten.NATUR[o.typ].gibt, 0)) >= KISTE or not hat_zugang(felder_ab(o.feld, 1), gebiet_bei(p.pos)): continue
				var w := mini(o.stueck, Daten.TRAGEN) * 3.0 - Vector2(o.feld - p.arbeit.feld).length()
				if w > bw:
					bw = w
					beste = o
			if not beste: return
			p.natur = beste
			p.tat = "zu_natur"
			var ziel: Array[Vector2i] = [beste.feld]
			if not _pfad_zu(p, ziel):
				p.natur = null
				p.tat = "da"
		"zu_natur":
			if _laufe(p, dt):
				p.tat = "pfluecke"
				p.uhr = .5
		"pfluecke":
			p.uhr -= dt
			if p.uhr > 0: return
			if not p.arbeit:
				# Freier Pidi pflückt für eine Baustelle (siehe _auftrag_pfluecken)
				if p.natur.stueck > 0 and p.zahl < p.plan:
					p.natur.stueck -= 1
					p.zahl += 1
					p.uhr = .5
					ereignisse.append({art = "pflueck", pidi = p})
					return
				# Fertig oder weniger gefunden als gedacht: Die Baustelle wartet nur auf das, was wirklich kommt
				p.zu.unterwegs[p.ding] = int(p.zu.unterwegs.get(p.ding, 0)) - p.plan + p.zahl
				if int(p.zu.unterwegs[p.ding]) <= 0: p.zu.unterwegs.erase(p.ding)
				p.plan = p.zahl
				p.natur = null
				if p.zahl == 0:
					p.zu = null
					p.tat = "frei"
				else:
					p.tat = "bringe"
					if not _pfad_zu(p, felder(p.zu)): _abbruch(p)
				return
			if p.natur.stueck > 0 and p.zahl < Daten.TRAGEN - (3 - clampi(p.arbeit.guete, 1, 3)) and p.zahl + int(p.arbeit.lager.get(Daten.NATUR[p.natur.typ].gibt, 0)) < KISTE:
				p.natur.stueck -= 1
				p.zahl += 1
				p.ding = Daten.NATUR[p.natur.typ].gibt
				p.uhr = .5
				ereignisse.append({art = "pflueck", pidi = p})
			else:
				p.natur = null
				p.tat = "zurueck"
				if not _pfad_zu(p, felder(p.arbeit)): p.pfad.clear()
		"zurueck":
			if _laufe(p, dt):
				_gib_zurueck(p)
				p.tat = "da"
				p.uhr = .3
		"zum_bau":
			if _laufe(p, dt): p.tat = "baue"

func _schlendere(p: Pidi) -> void:
	var um := Vector2i(mitte(p.heim).floor())
	var f := um + Vector2i(_zufall.randi_range(-3, 3), _zufall.randi_range(-3, 3))
	if not frei_land(f) or belegt.has(f): return
	var w := netz.get_id_path(Vector2i(p.pos.floor()), f)
	if w.size() < 2 or w.size() > 8: return
	p.pfad.assign(w.slice(1))
	p.tat = "schlendern"

func _laufe(p: Pidi, dt: float) -> bool:
	if p.pfad.is_empty(): return true
	var tempo := 3.2 if wege.has(Vector2i(p.pos.floor())) else 1.8
	if p.heim and p.heim.hungrig: tempo *= .6
	var rest := tempo * dt
	while rest > 0 and not p.pfad.is_empty():
		var z := Vector2(p.pfad[0]) + Vector2(.5, .5)
		var d := z - p.pos
		var l := d.length()
		if absf(d.x - d.y) > .01: p.blick = signf(d.x - d.y)
		if absf(d.x + d.y) > .01: p.hoch = d.x + d.y < 0
		if l <= rest:
			p.pos = z
			rest -= l
			p.pfad.pop_front()
		else:
			p.pos += d / l * rest
			rest = 0
	return p.pfad.is_empty()

## Weg zu einem freien Feld neben dem Ziel
func _pfad_zu(p: Pidi, ziel: Array[Vector2i]) -> bool:
	var start := Vector2i(p.pos.floor())
	var kand: Array[Vector2i] = []
	for f in ziel:
		for n in NACHBARN:
			var k := f + n
			if frei_land(k) and not belegt.has(k) and not kand.has(k): kand.append(k)
	p.pfad.clear()
	if kand.has(start): return true
	kand.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return (a - start).length_squared() < (b - start).length_squared())
	for k in kand:
		var w := netz.get_id_path(start, k)
		if w.size() > 0:
			p.pfad.assign(w.slice(1))
			return true
	return false

## Nach jedem Umbau suchen laufende Pidis ihren Weg neu
func _plane_neu() -> void:
	for p in pidis:
		var ziel: Array[Vector2i] = []
		match p.tat:
			"hole": ziel = felder(p.von)
			"bringe", "zum_bau": ziel = felder(p.zu)
			"zur_arbeit", "zurueck": ziel = felder(p.arbeit)
			"zu_natur": ziel = felder_ab(p.natur.feld, 1)
			"schlendern": p.tat = "frei"
		if ziel.is_empty(): continue
		if _pfad_zu(p, ziel): continue
		if p.arbeit:
			p.pfad.clear()
			if p.tat == "zu_natur":
				p.natur = null
				p.tat = "zurueck"
		else: _abbruch(p)

func _abbruch(p: Pidi) -> void:
	if p.tat == "hole":
		p.von.vergeben[p.ding] = int(p.von.vergeben.get(p.ding, 0)) - p.plan
		p.zu.unterwegs[p.ding] = int(p.zu.unterwegs.get(p.ding, 0)) - p.plan
	elif p.tat == "bringe":
		p.zu.unterwegs[p.ding] = int(p.zu.unterwegs.get(p.ding, 0)) - p.plan
		_notlager(p.ding, p.zahl)
	elif p.tat == "zum_bau" or p.tat == "baue":
		if p.zu and p.zu.bauer == p: p.zu.bauer = null
	elif (p.tat == "zu_natur" or p.tat == "pfluecke") and not p.arbeit and p.zu:
		# freier Pidi beim Pflücken für eine Baustelle
		p.zu.unterwegs[p.ding] = int(p.zu.unterwegs.get(p.ding, 0)) - p.plan
		if p.zahl > 0: _notlager(p.ding, p.zahl)
		p.natur = null
	if p.arbeit: return
	p.zahl = 0
	p.plan = 0
	p.von = null
	p.zu = null
	p.tat = "frei"
	p.pfad.clear()

## Dinge ohne Träger zurück ins Lager legen (nach Abriss oder abgebrochenem Gang)
func _notlager(ding: String, n: int) -> void:
	for b in bauten:
		if n <= 0: return
		if not ist_lager(b) or not b.fertig: continue
		var m := mini(n, mini(platz(b, ding), Daten.GRENZE - vorrat(ding)))
		if m <= 0: continue
		b.lager[ding] = int(b.lager.get(ding, 0)) + m
		n -= m
	# Was nirgends hinpasst, kullert davon: Mehr als 20 passt nicht ins Dorf
	if n > 0: ereignisse.append({art = "kullert", ding = ding, zahl = n})

func _gib_ab(p: Pidi) -> void:
	var b := p.zu
	var d := p.ding
	b.unterwegs[d] = int(b.unterwegs.get(d, 0)) - p.plan
	if int(b.unterwegs[d]) <= 0: b.unterwegs.erase(d)
	if b.baustelle and kosten(b).has(d):
		b.geliefert[d] = int(b.geliefert.get(d, 0)) + p.zahl
		ereignisse.append({art = "geliefert", bau = b, ding = d, zahl = p.zahl})
	elif ist_lager(b):
		var vorher := vorrat(d)
		b.lager[d] = int(b.lager.get(d, 0)) + p.zahl
		gesehen[d] = true
		ereignisse.append({art = "plus", bau = b, ding = d, zahl = p.zahl, vorher = vorher})
		if b == kapsel: _fuelle_kapselkorb()
	else:
		b.rein[d] = int(b.rein.get(d, 0)) + p.zahl
		ereignisse.append({art = "geliefert", bau = b, ding = d, zahl = p.zahl})
		if b.typ == "rampe" and not b.betankt:
			var voll := true
			var t: Dictionary = Daten.BAUTEN.rampe.tank
			for k: String in t:
				if int(b.rein.get(k, 0)) < int(t[k]): voll = false
			if voll:
				b.betankt = true
				ereignisse.append({art = "betankt", bau = b})
	p.zahl = 0
	p.plan = 0
	p.zu = null
	p.tat = "frei"
	p.uhr = .15


# ---------- Aufträge für freie Pidis ----------
func _suche_auftrag(p: Pidi) -> bool:
	# Erst wer heute sonst hungert, dann bauen und Werkstätten, zuletzt Körbe für morgen auffüllen und aufräumen.
	# So essen die Häuser den Werkstätten nicht alles weg
	return _auftrag_essen(p, true) or _auftrag_hammer(p) or _auftrag_bau(p) or _auftrag_pfluecken(p) or _auftrag_werk(p) or _auftrag_essen(p, false) or _auftrag_raeumen(p)

## Schickt den Pidi zur nächsten Quelle für eines der Dinge und dann zum Ziel
func _liefere(p: Pidi, ziel: Bau, dinge: Array, menge: int) -> bool:
	# Nur Quellen und Ziele, zu denen dieser Pidi auch hinkommt. Ein zugebautes Gebäude hält sonst alle auf
	var nr := gebiet_bei(p.pos)
	if not hat_zugang(felder(ziel), nr): return false
	var beste: Bau
	var bding := ""
	var bd := INF
	for q in bauten:
		if q == ziel or not q.fertig: continue
		for d: String in dinge:
			if offen(q, d) <= 0: continue
			var s := p.pos.distance_to(mitte(q)) + mitte(q).distance_to(mitte(ziel))
			if s < bd and hat_zugang(felder(q), nr):
				bd = s
				beste = q
				bding = d
	if not beste: return false
	var n := mini(mini(Daten.TRAGEN, menge), offen(beste, bding))
	p.von = beste
	p.zu = ziel
	p.ding = bding
	p.plan = n
	p.tat = "hole"
	beste.vergeben[bding] = int(beste.vergeben.get(bding, 0)) + n
	ziel.unterwegs[bding] = int(ziel.unterwegs.get(bding, 0)) + n
	if _pfad_zu(p, felder(beste)): return true
	_abbruch(p)
	return false

## dringend = true: nur Häuser, deren Korb nicht für die nächste Mahlzeit reicht. false: Körbe für den Tag danach auffüllen
func _auftrag_essen(p: Pidi, dringend: bool) -> bool:
	if not Daten.ESSEN: return false
	var liste: Array = []      # [Dringlichkeit, Haus, Dinge, Menge]
	for b in bauten:
		if not ist_haus(b) or not b.fertig: continue
		var soll := korb_soll(b)
		var heute := mahlzeit(b, mini(b.bewohner + 1, plaetze(b)))
		for art: String in soll:
			var dinge: Array = Daten.FRUCHT.duplicate() if art == "frucht" else [art]
			# Von der Frucht nehmen, von der mehr da ist: Die knappe bleibt für die Werkstätten
			if art == "frucht" and dinge.size() > 1 and vorrat(dinge[1]) > vorrat(dinge[0]): dinge.reverse()
			var hat := im_korb(b, art)
			for d: String in dinge: hat += int(b.unterwegs.get(d, 0))
			# Die Kapsel füllt ihren Korb aus der eigenen Kiste. Liegt dort nichts, bringt ein Träger Früchte aus dem Dorf
			if b == kapsel:
				for d: String in dinge: hat += offen(b, d)
			var grenze := int(heute.get(art, 0)) if dringend else int(soll[art])
			var fehlt := grenze - hat
			if fehlt > 0: liste.append([fehlt + (100 if b.hungrig else 0) + (50 if hat == 0 else 0), b, dinge, fehlt])
	liste.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0])
	for e: Array in liste:
		for d: String in e[2]:
			if _liefere(p, e[1], [d], e[3]): return true
	return false

func _auftrag_bau(p: Pidi) -> bool:
	for b in bauten:
		var soll := kosten(b)
		var hat := b.geliefert
		if b.typ == "rampe" and b.fertig and not b.betankt:
			soll = Daten.BAUTEN.rampe.tank
			hat = b.rein
		for d: String in soll:
			if d == "taler": continue      # zahlt die Kasse von selbst
			var fehlt := int(soll[d]) - int(hat.get(d, 0)) - int(b.unterwegs.get(d, 0))
			if fehlt > 0 and _liefere(p, b, [d], fehlt): return true
	return false

## Kann ein freier Pidi dieses Ding für eine Baustelle selbst pflücken? Ja, wenn es wächst, nirgends herumliegt und keine Hütte es sammelt.
## So wartet kein Beet für immer auf Blumen, nur weil an der Wiese keine Sammelhütte steht (Ercan, 28.12.2026: „keiner kümmert sich um die Blumenbeete“)
func von_hand(ding: String) -> bool:
	if not ist_roh(ding) or wird_gesammelt(ding): return false
	for q in bauten:
		if q.fertig and offen(q, ding) > 0: return false
	return true

## Wie viele Stücke an diesem Vorkommen noch niemandem versprochen sind
func _frei_an(o: Natur) -> int:
	var n := o.stueck
	for p in pidis:
		if p.natur == o and not p.arbeit: n -= p.plan - p.zahl
	return n

func _auftrag_pfluecken(p: Pidi) -> bool:
	var nr := gebiet_bei(p.pos)
	for b in bauten:
		if not b.baustelle or not hat_zugang(felder(b), nr): continue
		var soll := kosten(b)
		for d: String in soll:
			var fehlt := int(soll[d]) - int(b.geliefert.get(d, 0)) - int(b.unterwegs.get(d, 0))
			if fehlt <= 0 or not von_hand(d): continue
			# das nächste Vorkommen auf dem Weg zur Baustelle
			var beste: Natur
			var bd := INF
			for o in natur:
				if Daten.NATUR[o.typ].gibt != d or not sichtbar(o.feld) or not hat_zugang(felder_ab(o.feld, 1), nr) or _frei_an(o) <= 0: continue
				var m := Vector2(o.feld) + Vector2(.5, .5)
				var weit := p.pos.distance_to(m) + m.distance_to(mitte(b))
				if weit < bd:
					bd = weit
					beste = o
			if not beste: continue
			var n := mini(mini(Daten.TRAGEN, fehlt), _frei_an(beste))
			p.zu = b
			p.ding = d
			p.plan = n
			p.zahl = 0
			p.natur = beste
			p.tat = "zu_natur"
			b.unterwegs[d] = int(b.unterwegs.get(d, 0)) + n
			var ziel: Array[Vector2i] = [beste.feld]
			if _pfad_zu(p, ziel): return true
			_abbruch(p)
	return false

func _auftrag_hammer(p: Pidi) -> bool:
	for b in bauten:
		if not b.baustelle or b.bauer or not material_da(b) or not hat_zugang(felder(b), gebiet_bei(p.pos)): continue
		p.zu = b
		p.tat = "zum_bau"
		b.bauer = p
		if _pfad_zu(p, felder(b)): return true
		_abbruch(p)
	return false

## Zutaten für die Werkstätten. Die leerste zuerst: So bekommt jede etwas ab, auch wenn eine Zutat knapp ist
func _auftrag_werk(p: Pidi) -> bool:
	var liste: Array = []      # [Füllstand, Werkstatt, Ding, Menge]
	for b in bauten:
		if not (ist_werk(b) or ist_laden(b)) or not b.fertig or not b.an: continue
		var r: Dictionary = Daten.BAUTEN[b.typ].rein if ist_laden(b) else rezept(b).rein
		for d: String in r:
			var hat := int(b.rein.get(d, 0)) + int(b.unterwegs.get(d, 0))
			var fehlt := int(r[d]) * 2 - hat
			if fehlt > 0: liste.append([hat / float(int(r[d]) * 2) + _zufall.randf() * .01, b, d, fehlt])
	liste.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	for e: Array in liste:
		if _liefere(p, e[1], [e[2]], e[3]): return true
	return false

## Fertige Ware aus Hütten und Werkstätten ins nächste Lager tragen
func _auftrag_raeumen(p: Pidi) -> bool:
	var beste: Bau
	var bding := ""
	var bn := 0
	var nr := gebiet_bei(p.pos)
	for q in bauten:
		if not q.fertig or ist_lager(q) or Daten.BAUTEN[q.typ].has("quelle") or not hat_zugang(felder(q), nr): continue
		for d: String in q.lager:
			var n := offen(q, d)
			if n > bn and Daten.GRENZE - vorrat(d) - _kommt_ins_lager(d) > 0 and _lager_fuer(q, d):
				bn = n
				beste = q
				bding = d
	if not beste: return false
	var ziel := _lager_fuer(beste, bding)
	var n := mini(mini(Daten.TRAGEN, bn), mini(platz(ziel, bding), Daten.GRENZE - vorrat(bding) - _kommt_ins_lager(bding)))
	p.von = beste
	p.zu = ziel
	p.ding = bding
	p.plan = n
	p.tat = "hole"
	beste.vergeben[bding] = int(beste.vergeben.get(bding, 0)) + n
	ziel.unterwegs[bding] = int(ziel.unterwegs.get(bding, 0)) + n
	if _pfad_zu(p, felder(beste)): return true
	_abbruch(p)
	return false

func _lager_fuer(von: Bau, ding: String) -> Bau:
	var ziel: Bau
	var zd := INF
	var nr := hauptgebiet()
	for l in bauten:
		if not ist_lager(l) or not l.fertig or platz(l, ding) <= 0 or not hat_zugang(felder(l), nr): continue
		var s := mitte(von).distance_to(mitte(l))
		if s < zd:
			zd = s
			ziel = l
	return ziel


# ---------- Wünsche ----------
func erfuellt(w: Dictionary) -> bool: return stand(w) >= ziel(w)

func ziel(w: Dictionary) -> int: return int(w.get("zahl", 1))

## Wie weit ein Wunsch ist, als Zahl von 0 bis ziel
func stand(w: Dictionary) -> int:
	var n := 0
	match str(w.art):
		"bau": n = zahl_bauten(w.typ)
		"vorrat": n = vorrat(w.ding)
		"weg": n = wege.size()
		"pidis": n = pidis.size()
		"stufe": n = zahl_bauten(w.typ, int(w.stufe))
		"satt": n = satte_tage
		"sicht": n = 1 if waechst_sichtbar(w.ding) else 0
		"blech": n = int(bleche_fertig.get(int(w.blech), 0))
		"wolke": n = wolken_weg()
		"tank":
			for b in bauten:
				if b.typ == "rampe" and b.betankt: n = 1
		"start": n = 1 if gestartet else 0
	return mini(n, ziel(w))

func _pruefe_wunsch() -> void:
	if wunsch >= Daten.WUENSCHE.size() or not erfuellt(Daten.WUENSCHE[wunsch]): return
	wunsch += 1
	sterne += 1
	_schalte_frei()
	ereignisse.append({art = "wunsch", nummer = wunsch})

func _pruefe_tuefteln() -> void:
	for i in Daten.TUEFTELN.size():
		if tuefteln[i] or not erfuellt(Daten.TUEFTELN[i]): continue
		tuefteln[i] = true
		sterne += 1
		ereignisse.append({art = "tuefteln", nummer = i})

func _schalte_frei() -> void:
	for i in mini(wunsch + 1, Daten.WUENSCHE.size()):
		for t: String in Daten.WUENSCHE[i].get("frei", []):
			if not frei.has(t): ereignisse.append({art = "neu", typ = t})
			frei[t] = true


# ---------- Speichern ----------
func sichern() -> Dictionary:
	var d := {v = 2, auf = auf.slice(1), zeit = zeit, tag = tag, tagzeit = tagzeit, wunsch = wunsch, sterne = sterne, gestartet = gestartet, tuefteln = tuefteln, satte_tage = satte_tage, gesehen = gesehen.keys(), natur = [], wege = [], bauten = []}
	for o in natur: d.natur.append([o.typ, o.feld.x, o.feld.y, o.stueck])
	for f: Vector2i in wege: d.wege.append([f.x, f.y])
	var hand := {}             # was Träger gerade tragen, kommt beim Laden in die Kapsel
	for p in pidis:
		if p.zahl > 0 and not p.arbeit: hand[p.ding] = int(hand.get(p.ding, 0)) + p.zahl
	for b in bauten:
		var l := b.lager.duplicate()
		if b.arbeiter and b.arbeiter.zahl > 0: l[b.arbeiter.ding] = int(l.get(b.arbeiter.ding, 0)) + b.arbeiter.zahl
		if b == kapsel:
			# nur so viel, wie in die Kiste der Kapsel und ins Dorf passt
			for k: String in hand: l[k] = int(l.get(k, 0)) + clampi(int(hand[k]), 0, mini(KISTE - int(l.get(k, 0)), Daten.GRENZE - vorrat(k)))
		d.bauten.append({typ = b.typ, x = b.feld.x, y = b.feld.y, stufe = b.stufe, fertig = b.fertig, baustelle = b.baustelle, geliefert = b.geliefert, lager = l, rein = b.rein, bewohner = b.bewohner, hungrig = b.hungrig, an = b.an, betankt = b.betankt, blech = b.blech})
	d.p = Daten.planet
	d.taler = taler
	d.verkauft = verkauft
	d.bleche = {}
	for k: int in bleche_fertig: d.bleche[str(k)] = bleche_fertig[k]
	return d

static func laden(d: Dictionary) -> Dorf:
	var v := int(d.get("v", 0))
	if v != 1 and v != 2: return null
	Daten.waehle(int(d.get("p", 1)))
	var o := Dorf.new(7, true)
	o.taler = int(d.get("taler", 0))
	o.verkauft = int(d.get("verkauft", 0))
	for k: String in d.get("bleche", {}): o.bleche_fertig[int(k)] = int(d.bleche[k])
	o.zeit = float(d.zeit)
	o.tag = int(d.tag)
	o.tagzeit = float(d.tagzeit)
	o.wunsch = int(d.wunsch)
	o.sterne = int(d.sterne)
	if v == 1:
		# Stand von vor den Wolken: Drei Wünsche sind dazugekommen
		var dazu := 0
		for i: int in Daten.NEU_V2:
			if int(d.wunsch) > i: dazu += 1
		o.wunsch += dazu
		o.sterne += dazu
	else:
		var a: Array = d.get("auf", [])
		for z in range(1, ZONEN + 1): o.auf[z] = z - 1 < a.size() and bool(a[z - 1])
	o.gestartet = bool(d.gestartet)
	o.satte_tage = int(d.get("satte_tage", 0))
	for k: Variant in d.get("gesehen", []): o.gesehen[str(k)] = true
	for i in mini(o.tuefteln.size(), (d.tuefteln as Array).size()): o.tuefteln[i] = bool(d.tuefteln[i])
	for e: Array in d.natur:
		var n := Natur.new()
		n.typ = str(e[0])
		n.feld = Vector2i(int(e[1]), int(e[2]))
		n.stueck = int(e[3])
		if not Daten.NATUR.has(n.typ) or not o.ist_land(n.feld): continue
		o.natur.append(n)
		o.belegt[n.feld] = n
	for e: Dictionary in d.bauten:
		if not Daten.BAUTEN.has(e.typ): continue
		var b := o._neuer_bau(str(e.typ), Vector2i(int(e.x), int(e.y)))
		b.stufe = int(e.stufe)
		b.fertig = bool(e.fertig)
		b.baustelle = bool(e.baustelle)
		b.geliefert = _zahlen(e.geliefert)
		b.lager = _zahlen(e.lager)
		b.rein = _zahlen(e.rein)
		b.bewohner = int(e.bewohner)
		b.hungrig = bool(e.hungrig)
		b.an = bool(e.an)
		b.betankt = bool(e.betankt)
		b.blech = int(e.get("blech", 0))
		if b.typ == "landeplatz": o.kapsel = b
	if not o.kapsel: return null
	# Wo schon gebaut, gesammelt oder ein Weg gelegt ist, liegt keine Wolke (wichtig für Stände von vor den Wolken)
	var offen_ := o.auf.duplicate()
	for z in range(1, ZONEN + 1): o.auf[z] = true
	for b in o.bauten:
		for k in o.felder(b): offen_[o.zone[k.y * G + k.x]] = true
		if v == 1:
			for n in o.natur_in_reichweite(b.feld, b.typ): offen_[o.zone[n.feld.y * G + n.feld.x]] = true
	for e: Array in d.wege: offen_[o.zone[clampi(int(e[1]), 0, G - 1) * G + clampi(int(e[0]), 0, G - 1)]] = true
	o.auf = offen_
	if v == 1:
		for z in range(1, ZONEN + 1):
			if not o.auf[z]: o._lege_geschenk(z)
	o._netz_neu()
	for e: Array in d.wege:
		var f := Vector2i(int(e[0]), int(e[1]))
		if o.ist_land(f) and not o.belegt.has(f):
			o.wege[f] = true
			o.netz.set_point_weight_scale(f, .4)
	for b in o.bauten:
		for i in b.bewohner:
			var p := o._neuer_pidi(b)
			p.pos = Vector2(o._freies_feld_bei(b.feld)) + Vector2(.5, .5)
	o._schalte_frei()
	o.ereignisse.clear()
	return o

static func _zahlen(v: Variant) -> Dictionary:
	var d := {}
	if v is Dictionary:
		for k: Variant in v:
			if int(v[k]) > 0: d[str(k)] = int(v[k])
	return d
