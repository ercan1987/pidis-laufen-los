class_name Regeln
extends RefCounted
## Regeln der weiteren Spielzeuge der Probe, ohne Bild (tests/probe.gd): Blumenbeet (Muster), Brücke (Längen), Hüpfsteine (Zahlenstrahl),
## Aufstellen (Ordnen und Zahlenreihen), Schatzweg (Wege planen), Spiegelbrunnen (Symmetrie), Vorratslager (Vergleichen).
## Korb, Wippe und Tisch stehen in probe.gd. Jede Klasse baut sich mit aus(aufgabe) aus einer Zeile der Leitern in aufgaben.gd.


# ---------- Blumenbeet: das Muster weiterpflanzen ----------
class Muster:
	var folge: Array[int] = []      # so sieht das Beet am Ende aus (Blumenfarben ab 0)
	var steht: Array[int] = []      # -1 = hier fehlt noch eine Blume
	var einheit: Array[int] = []
	var farben := 2
	var pannen := 0

	static func aus(a: Dictionary) -> Muster:
		var m := Muster.new()
		m.einheit.assign(a.einheit)
		if a.has("folge"): m.folge.assign(a.folge)
		else:
			for i in int(a.laenge): m.folge.append(m.einheit[i % m.einheit.size()])
		m.steht = m.folge.duplicate()
		for i: int in a.offen: m.steht[i] = -1
		for f in m.folge: m.farben = maxi(m.farben, f + 1)
		return m

	func luecke() -> int: return steht.find(-1)
	func fertig() -> bool: return luecke() < 0
	func tipp() -> int: return folge[luecke()] if luecke() >= 0 else -1

	## Eine Blume in die nächste Lücke. Passt sie nicht ins Muster, bleibt die Lücke offen
	func setze(farbe: int) -> bool:
		var i := luecke()
		if i < 0: return false
		if folge[i] != farbe:
			pannen += 1
			return false
		steht[i] = farbe
		return true


# ---------- Brücke: Bretter legen, bis sie genau reicht ----------
class Bruecke:
	var laenge := 7
	var erlaubt: Array[int] = [1, 2, 3, 4, 5]
	var vorrat := {}                # Brettlänge -> Stück. Fehlt die Länge, gibt es beliebig viele
	var genau := 0                  # genau so viele Bretter (0 = egal)
	var gleich := false             # alle Bretter gleich lang
	var liegt: Array[int] = []
	var pannen := 0

	static func aus(a: Dictionary) -> Bruecke:
		var b := Bruecke.new()
		b.laenge = int(a.laenge)
		if a.has("erlaubt"): b.erlaubt.assign(a.erlaubt)
		for k: Variant in a.get("vorrat", {}): b.vorrat[int(k)] = int(a.vorrat[k])
		if not b.vorrat.is_empty(): b.erlaubt.assign(b.vorrat.keys())
		b.erlaubt.sort()
		b.genau = int(a.get("genau", 0))
		b.gleich = bool(a.get("gleich", false))
		return b

	func summe() -> int:
		var s := 0
		for n in liegt: s += n
		return s
	func uebrig(n: int) -> int: return int(vorrat.get(n, 99)) - liegt.count(n)
	func kann(n: int) -> bool: return erlaubt.has(n) and uebrig(n) > 0 and summe() < laenge and (not gleich or liegt.is_empty() or liegt[0] == n)
	func drueben() -> bool: return summe() == laenge
	func wie_gewuenscht() -> bool: return drueben() and (genau == 0 or liegt.size() == genau)

	## Ein Brett anlegen: "nein", "lang" (ragt über und fällt ins Wasser), "ok" oder "drueben"
	func lege(n: int) -> String:
		if not kann(n): return "nein"
		if summe() + n > laenge:
			pannen += 1
			return "lang"
		liegt.append(n)
		return "drueben" if drueben() else "ok"

	func nimm() -> bool:
		if liegt.is_empty(): return false
		liegt.pop_back()
		return true

	## Bretter, mit denen es von hier aus genau reicht (leer, wenn es so nicht mehr geht)
	func rest_loesung() -> Array[int]:
		var l: Array[int] = []
		return l if _suche(laenge - summe(), liegt.duplicate(), l) else ([] as Array[int])

	func _suche(rest: int, bisher: Array, weg: Array[int]) -> bool:
		if rest == 0: return genau == 0 or bisher.size() == genau
		if genau > 0 and bisher.size() >= genau: return false
		for i in range(erlaubt.size() - 1, -1, -1):
			var n := erlaubt[i]
			if n > rest or int(vorrat.get(n, 99)) - bisher.count(n) <= 0: continue
			if gleich and not bisher.is_empty() and bisher[0] != n: continue
			bisher.append(n)
			weg.append(n)
			if _suche(rest - n, bisher, weg): return true
			bisher.pop_back()
			weg.pop_back()
		return false

	## Das nächste Brett auf einem Weg, der aufgeht. 0: Hier geht es nicht mehr auf, ein Brett muss wieder weg
	func tipp() -> int:
		var l := rest_loesung()
		return l[0] if not l.is_empty() else 0


# ---------- Hüpfsteine: mit Sprüngen genau ankommen ----------
class Huepfen:
	var laenge := 10                # Nummer des letzten Steins, Start ist Stein 0
	var luecken: Array[int] = []    # hier fehlt der Stein
	var alle_ziele: Array[int] = []
	var ziele: Array[int] = []      # dort liegt noch ein Apfel
	var spruenge: Array[int] = [1, 2, 5]
	var hoechstens := 0             # höchstens so viele Sprünge (0 = egal)
	var pos := 0
	var weg: Array[int] = []
	var platsch := 0

	static func aus(a: Dictionary) -> Huepfen:
		var h := Huepfen.new()
		h.laenge = int(a.laenge)
		h.luecken.assign(a.get("luecken", []))
		h.alle_ziele.assign(a.ziele)
		h.ziele = h.alle_ziele.duplicate()
		h.spruenge.assign(a.spruenge)
		h.hoechstens = int(a.get("hoechstens", 0))
		return h

	func kann(d: int) -> bool: return spruenge.has(d) and pos + d >= 0 and pos + d <= laenge and not ziele.is_empty()
	func fertig() -> bool: return ziele.is_empty()
	func wie_gewuenscht() -> bool: return fertig() and (hoechstens == 0 or weg.size() <= hoechstens)

	## Ein Sprung: "nein", "platsch" (kein Stein, Pidi bleibt, wo er war), "ok", "apfel" oder "fertig"
	func springe(d: int) -> String:
		if not kann(d): return "nein"
		if luecken.has(pos + d):
			platsch += 1
			return "platsch"
		pos += d
		weg.append(d)
		if ziele.has(pos):
			ziele.erase(pos)
			return "fertig" if ziele.is_empty() else "apfel"
		return "ok"

	func zurueck() -> void:
		pos = 0
		weg.clear()
		ziele = alle_ziele.duplicate()

	## Kürzeste Folge von Sprüngen von hier aus, die alle Äpfel holt (leer: geht nicht)
	func kuerzester() -> Array[int]:
		var maske0 := 0
		for i in alle_ziele.size():
			if not ziele.has(alle_ziele[i]): maske0 |= 1 << i
		var fertig_ := (1 << alle_ziele.size()) - 1
		var vor := {Vector2i(pos, maske0): [Vector2i(-1, -1), 0]}
		var reihe: Array[Vector2i] = [Vector2i(pos, maske0)]
		var k := 0
		while k < reihe.size():
			var z := reihe[k]
			k += 1
			if z.y == fertig_:
				var l: Array[int] = []
				while vor[z][0] != Vector2i(-1, -1):
					l.push_front(int(vor[z][1]))
					z = vor[z][0]
				return l
			for d in spruenge:
				var p := z.x + d
				if p < 0 or p > laenge or luecken.has(p): continue
				var m := z.y
				var i := alle_ziele.find(p)
				if i >= 0: m |= 1 << i
				var n := Vector2i(p, m)
				if vor.has(n): continue
				vor[n] = [z, d]
				reihe.append(n)
		return [] as Array[int]


# ---------- Aufstellen: der Reihe nach, vom Kleinsten zum Größten ----------
class Reihe:
	var werte: Array[int] = []
	var ab := false                 # der Größte steht vorn
	var zuege := 0

	static func aus(a: Dictionary) -> Reihe:
		var r := Reihe.new()
		r.werte.assign(a.werte)
		r.ab = bool(a.get("ab", false))
		return r

	func tausche(i: int, j: int) -> void:
		if i == j or i < 0 or j < 0 or i >= werte.size() or j >= werte.size(): return
		var t := werte[i]
		werte[i] = werte[j]
		werte[j] = t
		zuege += 1

	## Stehen die Nachbarn i und i + 1 richtig herum?
	func passt(i: int) -> bool: return (werte[i] > werte[i + 1]) if ab else (werte[i] < werte[i + 1])
	func sortiert() -> bool:
		for i in werte.size() - 1:
			if not passt(i): return false
		return true

	## Zwei Plätze, deren Tausch einen Pidi an die richtige Stelle bringt
	func tipp() -> Array[int]:
		var ziel := werte.duplicate()
		ziel.sort()
		if ab: ziel.reverse()
		for i in werte.size():
			if werte[i] != ziel[i]: return [i, werte.find(ziel[i])]
		return [] as Array[int]


# ---------- Durchzählen: Wer fehlt in der Reihe? ----------
class Folge:
	var folge: Array[int] = []
	var offen: Array[int] = []      # Plätze, die noch leer sind, von links
	var karten: Array[int] = []     # wer unten wartet
	var pannen := 0

	static func aus(a: Dictionary) -> Folge:
		var f := Folge.new()
		f.folge.assign(a.folge)
		f.offen.assign(a.offen)
		f.offen.sort()
		f.karten.assign(a.karten)
		return f

	func luecke() -> int: return offen[0] if not offen.is_empty() else -1
	func fertig() -> bool: return offen.is_empty()
	func tipp() -> int: return folge[luecke()] if luecke() >= 0 else -1
	func setze(karte: int) -> bool:
		if offen.is_empty() or not karten.has(karte): return false
		if folge[offen[0]] != karte:
			pannen += 1
			return false
		offen.pop_front()
		karten.erase(karte)
		return true


# ---------- Schatzweg: Pfeile legen, dann läuft Pidi los ----------
class Weg:
	const RICHTUNG: Array[Vector2i] = [Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(0, -1)]      # rechts, runter, links, hoch
	const LAENGSTENS := 14
	var b := 5
	var h := 4
	var fest := {}                  # Vector2i -> 0 Busch, 1 Fels, 2 Tanne
	var start := Vector2i.ZERO
	var ziel := Vector2i.ZERO
	var aepfel: Array[Vector2i] = []
	var befehle: Array[int] = []
	var hoechstens := 0
	var vorschau := true
	var pannen := 0

	## Die Karte wird aus der Saat gewürfelt, bis sie zu den Wünschen der Aufgabe passt (immer dieselbe für dieselbe Aufgabe)
	static func aus(a: Dictionary) -> Weg:
		var saat := int(a.saat)
		for versuch in 400:
			var w := Weg.new()
			var z := RandomNumberGenerator.new()
			z.seed = saat * 1000 + versuch
			w.b = int(a.b)
			w.h = int(a.h)
			w.vorschau = bool(a.get("vorschau", true))
			w.start = Vector2i(0, z.randi_range(0, w.h - 1))
			w.ziel = Vector2i(w.b - 1, z.randi_range(0, w.h - 1))
			var n := 0
			while n < int(a.busch):
				var f := Vector2i(z.randi_range(0, w.b - 1), z.randi_range(0, w.h - 1))
				if f == w.start or f == w.ziel or w.fest.has(f): continue
				w.fest[f] = z.randi_range(0, 2)
				n += 1
			n = 0
			var wache := 0
			while n < int(a.get("aepfel", 0)) and wache < 200:
				wache += 1
				var f := Vector2i(z.randi_range(1, w.b - 2), z.randi_range(0, w.h - 1))
				if f == w.start or f == w.ziel or w.fest.has(f) or w.aepfel.has(f): continue
				w.aepfel.append(f)
				n += 1
			var k := w.kuerzester()
			if k.is_empty() or k.size() < int(a.lang) or k.size() > mini(int(a.lang) + 3, LAENGSTENS - 2): continue
			# ein Weg ohne Kurve ist keiner
			var kurven := 0
			for i in range(1, k.size()):
				if k[i] != k[i - 1]: kurven += 1
			if kurven < int(a.get("kurven", 1)): continue
			if bool(a.get("knapp", false)): w.hoechstens = k.size()
			return w
		return null

	func drin(f: Vector2i) -> bool: return f.x >= 0 and f.y >= 0 and f.x < b and f.y < h
	func frei(f: Vector2i) -> bool: return drin(f) and not fest.has(f)
	func kann() -> bool: return befehle.size() < LAENGSTENS
	func fuege(r: int) -> bool:
		if not kann(): return false
		befehle.append(r)
		return true

	## Wohin die Pfeile führen: {orte, bumm (Nummer des Pfeils, der anstößt, sonst -1), gesammelt (Äpfel), am_ziel}
	func spur() -> Dictionary:
		var orte: Array[Vector2i] = []
		var p := start
		var bumm := -1
		var gesammelt: Array[Vector2i] = []
		for i in befehle.size():
			var n := p + RICHTUNG[befehle[i]]
			if not frei(n):
				bumm = i
				break
			p = n
			orte.append(p)
			if aepfel.has(p) and not gesammelt.has(p): gesammelt.append(p)
			if p == ziel and gesammelt.size() == aepfel.size(): break
		return {orte = orte, bumm = bumm, gesammelt = gesammelt, am_ziel = p == ziel and bumm < 0}

	func geschafft() -> bool:
		var s := spur()
		return bool(s.am_ziel) and (s.gesammelt as Array).size() == aepfel.size()
	func wie_gewuenscht() -> bool: return geschafft() and (hoechstens == 0 or (spur().orte as Array).size() <= hoechstens)

	## Kürzester Weg vom Start über alle Äpfel zum Geschenk, als Pfeile
	func kuerzester() -> Array[int]:
		var voll := (1 << aepfel.size()) - 1
		var anfang := Vector3i(start.x, start.y, 0)
		var vor := {anfang: [Vector3i(-1, -1, -1), 0]}
		var reihe: Array[Vector3i] = [anfang]
		var k := 0
		while k < reihe.size():
			var z := reihe[k]
			k += 1
			if Vector2i(z.x, z.y) == ziel and z.z == voll:
				var l: Array[int] = []
				while vor[z][0] != Vector3i(-1, -1, -1):
					l.push_front(int(vor[z][1]))
					z = vor[z][0]
				return l
			for r in 4:
				var f := Vector2i(z.x, z.y) + RICHTUNG[r]
				if not frei(f): continue
				var m := z.z
				var i := aepfel.find(f)
				if i >= 0: m |= 1 << i
				var n := Vector3i(f.x, f.y, m)
				if vor.has(n): continue
				vor[n] = [z, r]
				reihe.append(n)
		return [] as Array[int]


# ---------- Spiegelbrunnen: auf der anderen Seite genauso legen ----------
class Spiegel:
	var b := 3                      # Felder einer Hälfte, von der Mitte nach außen
	var h := 3
	var quer := false               # false: Spiegel steht senkrecht (links und rechts), true: liegt waagerecht (oben und unten)
	var vorlage := {}               # Vector2i -> Farbe (1, 2), x = 0 liegt an der Achse
	var gelegt := {}
	var farben := 1
	var pannen := 0

	static func aus(a: Dictionary) -> Spiegel:
		var s := Spiegel.new()
		var z := RandomNumberGenerator.new()
		z.seed = int(a.saat) * 7919 + 13
		s.b = int(a.b)
		s.h = int(a.h)
		s.quer = bool(a.get("quer", false))
		s.farben = int(a.get("farben", 1))
		var n := 0
		while n < mini(int(a.zahl), s.b * s.h):
			var f := Vector2i(z.randi_range(0, s.b - 1), z.randi_range(0, s.h - 1))
			if s.vorlage.has(f): continue
			s.vorlage[f] = z.randi_range(1, s.farben)
			n += 1
		return s

	func stimmt(f: Vector2i) -> bool: return gelegt.has(f) and int(vorlage.get(f, 0)) == int(gelegt[f])
	func fertig() -> bool:
		if gelegt.size() != vorlage.size(): return false
		for f: Vector2i in gelegt:
			if not stimmt(f): return false
		return true

	## Ein Feld antippen: "weg" (lag schon etwas), "passt" oder "daneben"
	func tippe(f: Vector2i, farbe := 1) -> String:
		if f.x < 0 or f.y < 0 or f.x >= b or f.y >= h: return ""
		if gelegt.has(f):
			gelegt.erase(f)
			return "weg"
		gelegt[f] = farbe
		if stimmt(f): return "passt"
		pannen += 1
		return "daneben"

	## Ein Feld, das noch nicht stimmt: [Feld, Farbe] (Farbe 0: dort liegt etwas zu viel)
	func tipp() -> Array:
		for f: Vector2i in gelegt:
			if not stimmt(f): return [f, 0]
		for f: Vector2i in vorlage:
			if not gelegt.has(f): return [f, int(vorlage[f])]
		return []


# ---------- Vorratslager: Wo ist mehr drin? ----------
class Blick:
	var frage := "mehr"             # mehr, weniger, gleich
	var runden: Array = []          # je Runde die Schalen, jede Schale eine Liste von Häufchen ([5] oder [3, 4])
	var nr := 0
	var fehl := 0
	var blitz := 0.0                # nach so vielen Sekunden gehen die Deckel zu (0 = nie)
	var wild := false               # Äpfel liegen durcheinander statt wie auf dem Würfel

	static func aus(a: Dictionary) -> Blick:
		var k := Blick.new()
		k.frage = str(a.get("frage", "mehr"))
		k.blitz = float(a.get("blitz", 0))
		k.wild = bool(a.get("wild", false))
		for r: Array in a.runden:
			var schalen: Array = []
			for s: Variant in r: schalen.append(s if s is Array else [int(s)])
			k.runden.append(schalen)
		return k

	func schalen() -> Array: return runden[mini(nr, runden.size() - 1)]
	static func menge(schale: Array) -> int:
		var n := 0
		for t: int in schale: n += t
		return n
	func fertig() -> bool: return nr >= runden.size()

	## Ist diese Schale die gesuchte?
	func passt(i: int) -> bool:
		var l := schalen()
		var m := menge(l[i])
		var gleiche := 0
		for s: Array in l:
			var n := menge(s)
			if frage == "mehr" and n > m: return false
			if frage == "weniger" and n < m: return false
			if n == m: gleiche += 1
		return gleiche >= 2 if frage == "gleich" else true

	func waehle(i: int) -> bool:
		var ok := passt(i)
		if not ok: fehl += 1
		return ok
	func weiter() -> void: nr += 1
	func tipp() -> int:
		for i in schalen().size():
			if passt(i): return i
		return -1
