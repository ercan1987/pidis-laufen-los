class_name Reihenspiel
extends Spielzeug
## Spielzeug 7: Aufstellen. Zwei Arten: Die Pidis stellen sich der Reihe nach auf (zwei antippen: Sie tauschen den Platz),
## oder sie zählen durch und es fehlen welche (einen Wartenden antippen: Er hüpft in die nächste Lücke). Regeln: Regeln.Reihe, Regeln.Folge
const TOENE: Array[String] = ["tueftel", "naschi", "mimi", "neu0", "neu1", "neu2", "neu3", "neu4"]
var o: Regeln.Reihe
var f: Regeln.Folge
var groesse := false              # der Größe nach, ohne Karten
var ab := 150.0                   # Abstand der Plätze
var _wahl := -1
var _x := {}                      # Wert -> wo dieser Pidi gerade steht (läuft weich zum neuen Platz)
var _welle := -1.0
var _nein := {}                   # Karte -> Sekunden, seit sie nicht gepasst hat

func _ready() -> void:
	super()
	stelle_aufgabe("reihe")
	var r_: Variant = probe.regel("reihe")
	if r_ is Regeln.Folge: f = r_
	else: o = r_
	groesse = str(probe.aufgabe("reihe").art).begins_with("groesse")

func ordne() -> void:
	var n := o.werte.size() if o else f.folge.size()
	ab = minf(180, (g.x - r.x - r.z - 40) / n)
	_x.clear()

func _platz(i: int) -> Vector2:
	var n := o.werte.size() if o else f.folge.size()
	return Vector2(g.x / 2 + (i - (n - 1) / 2.0) * ab, g.y * (.56 if hochkant else (.66 if o else .56)))

func _warte(i: int) -> Rect2:
	var n := f.karten.size()
	var breit := minf(170, (g.x - r.x - r.z - 60) / maxi(n, 1))
	return Rect2(g.x / 2 + (i - n / 2.0) * breit + 6, g.y - r.w - 190, breit - 12, 176)

func sprech_art() -> String: return "folge" if f else ""

func schritt(dt: float) -> void:
	for k: int in _nein.keys(): _nein[k] += dt
	if _welle >= 0:
		_welle += dt
		if _welle > 1.1:
			_welle = -1.0
			if o: melde(o, {art = "reihe", teile = o.werte.duplicate(), summe = -1 if o.ab else 1} if not groesse else {})
			else: melde(f, {art = "folge", teile = f.folge.duplicate(), summe = 0})
		return
	if not laeuft(): return
	if o:
		for i in o.werte.size():
			var m := _platz(i)
			knopf("p%d" % i, Rect2(m.x - ab * .46, m.y - 190, ab * .92, 230), _tippe.bind(i))
	else:
		for i in f.karten.size(): knopf("k%d" % i, _warte(i), _setze.bind(f.karten[i], _warte(i).get_center()))

func _tippe(i: int) -> void:
	if not laeuft() or _welle >= 0: return
	if _wahl < 0: _wahl = i
	elif _wahl == i: _wahl = -1
	else:
		o.tausche(_wahl, i)
		_wahl = -1
		Klang.spiele("huepf", -6)
		if o.sortiert():
			_welle = 0.0
			Klang.spiele("stern", -4)

func _setze(karte: int, von: Vector2) -> void:
	if not laeuft() or _welle >= 0: return
	var platz := f.luecke()
	if f.setze(karte):
		_x[karte] = von.x
		Klang.spiele("huepf", -5)
		if f.fertig():
			_welle = 0.0
			Klang.spiele("stern", -4)
	else:
		_nein[karte] = 0.0
		Klang.spiele("boing", -6, 1.2)
		if platz >= 0: funke(_platz(platz) + Vector2(0, -60), 3, Color(.8, .85, 1))

## Karte über dem Kopf: die Zahl, und beim Aufstellen die Äpfel dazu in Zehnerreihen (Lücke nach fünf)
func _male_karte(m: Vector2, wert: int, mit_aepfeln: bool, hell := 1.0) -> void:
	if mit_aepfeln:
		var z := clampf((ab - 34) / 10.4, 8, 14)
		var gr := Mal.stuecke_gr(wert, z)
		var breit := maxf(gr.x + 18, 62)
		var fl := Rect2(m.x - breit / 2, m.y - gr.y - 52, breit, gr.y + 52)
		Mal.kasten(self, fl, Color(Mal.CREME, hell), 12, 3, 3)
		Mal.schreib(self, str(wert), Vector2(m.x, fl.position.y + 21), 30, Color(Mal.TINTE, hell))
		Mal.stuecke(self, Vector2(m.x - gr.x / 2, fl.position.y + 42), "apfel", wert, wert, z)
	else:
		var fl := Rect2(m.x - 42, m.y - 64, 84, 64)
		Mal.kasten(self, fl, Color(Mal.CREME, hell), 16, 3, 3)
		Mal.schreib(self, str(wert), fl.get_center(), 40, Color(Mal.TINTE, hell))

func _draw() -> void:
	male_grund(Color(.62, .86, .98), Color(.9, .97, .95), .44 if hochkant else .46, Color(.54, .8, .4))
	var boden := _platz(0).y
	if o:
		var n := o.werte.size()
		var groesster := 1
		for w in o.werte: groesster = maxi(groesster, w)
		# Keil am Boden: von wenig nach viel (oder umgekehrt). So sieht man ohne Worte, wie herum
		var a := _platz(0) + Vector2(-ab * .4, 34)
		var e := _platz(n - 1) + Vector2(ab * .4, 34)
		draw_colored_polygon(PackedVector2Array([a + Vector2(0, 40), e + Vector2(0, 40), e + Vector2(0, 40 - (6.0 if o.ab else 34.0)), a + Vector2(0, 40 - (34.0 if o.ab else 6.0))]), Color(1, .86, .3, .75))
		for i in n:
			var w := o.werte[i]
			var ziel := _platz(i).x
			_x[w] = lerpf(float(_x.get(w, ziel)), ziel, .22)
			var k := (1.0 + .26 * w if groesse else 1.7) * minf(1, ab / 150)
			var hupf := 1.0 if (_welle >= 0 and _welle > i * .12) or fertig_seit >= 0 else (.5 if i == _wahl else 0.0)
			var fuss := Vector2(float(_x[w]), boden + (0.0 if i != _wahl else -14.0))
			if i == _wahl: Mal.punkt(self, fuss + Vector2(0, 8), 54, Color(1, .92, .4, .55))
			Spielbild.pidi(self, fuss, k, Probe.ton_von(TOENE[(w * 3) % TOENE.size()]), zeit + w * .7, "", hupf, true, 1.0 if fertig_seit >= 0 else 0.0)
			if not groesse: _male_karte(fuss + Vector2(0, -150 * minf(1, ab / 150)), w, true)
			# Nachbarn, die richtig stehen, halten sich an den Händen
			if i < n - 1 and o.passt(i) and absf(float(_x[w]) - ziel) < 6: Mal.flaeche(self, Rect2(ziel + ab * .32, boden - 46, ab * .36, 10), Color(.3, .75, .3, .8), 5)
	else:
		var n := f.folge.size()
		var naechste := f.luecke()
		for i in n:
			var m := _platz(i)
			var w := f.folge[i]
			var k := 1.7 * minf(1, ab / 150)
			if f.offen.has(i):
				# freier Platz in der Reihe
				Mal.punkt(self, m + Vector2(0, 4), 40, Color(.3, .5, .25, .3))
				if i == naechste and laeuft():
					draw_arc(m + Vector2(0, -70 * k), 42 + sin(zeit * 5) * 3, 0, TAU, 28, Color(1, .92, .3, .9), 6, true)
					Mal.schreib(self, "?", m + Vector2(0, -70 * k), 46, Color(1, 1, 1, .95), 7)
				continue
			_x[w] = lerpf(float(_x.get(w, m.x)), m.x, .2)
			var hupf := 1.0 if (_welle >= 0 and _welle > i * .12) or fertig_seit >= 0 else 0.0
			Spielbild.pidi(self, Vector2(float(_x[w]), m.y), k, Probe.ton_von(TOENE[i % TOENE.size()]), zeit + i * .7, "", hupf, true, 1.0 if fertig_seit >= 0 else 0.0)
			_male_karte(Vector2(float(_x[w]), m.y - 88 * k), w, false)
		# wer unten wartet
		if laeuft() and _welle < 0:
			for i in f.karten.size():
				var karte := f.karten[i]
				var fl := _warte(i)
				var nein := float(_nein.get(karte, 9.0))
				var wackel := sin(nein * 30) * 10 * maxf(0, 1 - nein * 2.5)
				var m := male_knopf(self, "k%d" % i, Color(1, 1, 1, .45), 26)
				Spielbild.pidi(self, m + Vector2(wackel, 70), 1.05, Probe.ton_von(TOENE[(i + 4) % TOENE.size()]), zeit + i, "", 0, false)
				_male_karte(m + Vector2(wackel, -22), karte, false)
				if still > 9 and karte == f.tipp(): male_zeiger(fl.get_center() + Vector2(0, -96))
	if o and laeuft() and _welle < 0 and still > 9:
		var t := o.tipp()
		if not t.is_empty(): male_zeiger(_platz(t[0] if _wahl != t[0] else t[1]) + Vector2(0, -230))
	male_fluege()
	male_satz()
	male_ende()
	male_rahmen(false)

func selbst() -> void:
	if f:
		var i := f.karten.find(f.tipp())
		if i >= 0: _setze(f.karten[i], _warte(i).get_center())
		return
	var t := o.tipp()
	if not t.is_empty(): _tippe(t[0] if _wahl != t[0] else t[1])
