class_name Main
extends Node2D
## Bildschirmwechsel, Fenstergröße und Zeiger. Jeder Bildschirm erbt von Schirm.
var schirm: Schirm
var _blende := 0.0        # 0 offen, 1 zu
var _ziel: Callable
var _zu := false
var _decke := Node2D.new()
static var nackt := false      # ?nackt=1: Insel ohne Bedienung, für Bilder und Entwürfe
static var spiel_start := 0    # ?probe=1&spiel=1 bis 10: öffnet in der Probe sofort dieses Spielzeug (zum Prüfen), &stufe=7 seine achte Aufgabe
static var stufe_start := -1
static var hoer := 0           # ?hoer=1: schreibt jeden Satz, den die Stimme spricht, in die Konsole (zum Prüfen). ?hoer=2: dazu eine Hörprobe (alle Lobworte) nach dem ersten Griff
static var selbst := 0         # ?selbst=1: das Spielzeug spielt sich zum Prüfen selbst, ?selbst=2: danach gleich die nächste Aufgabe, bis die Leiter zu Ende ist

func _ready() -> void:
	get_window().size_changed.connect(_passe)
	_decke.z_index = 100
	_decke.draw.connect(_male_blende)
	add_child(_decke)
	_passe()
	Level.lade()
	# Die Knetwelt aus gerenderten Modellen ist seit dem 28.12.2026 das Aussehen des Spiels (von Ercan gewählt und freigegeben).
	# ?knete=1: frühe Probe aus ausgeschnittenen Bildern, ?knete=3: das alte gezeichnete Aussehen
	var kn := _adresse("knete")
	Mal.stil = "knete" if kn == 1 else ("" if kn == 3 else "k4")
	Mal.bildsatz = clampi(_adresse("bilder"), 0, 2)
	_tast_an = _adresse("tast") > 0
	nackt = _adresse("nackt") > 0
	spiel_start = _adresse("spiel")
	stufe_start = _adresse("stufe") if _hat_adresse("stufe") else -1
	selbst = _adresse("selbst")
	hoer = _adresse("hoer")
	if _adresse("probe") > 0: zeige_probe()
	elif _adresse("insel") > 0: zeige_insel(clampi(_adresse("insel"), 1, Daten.PLANETEN))
	elif _adresse("level") > 0: zeige_wiese(clampi(_adresse("level"), 1, Level.ALLE.size()) - 1)
	elif _adresse("lauf") > 0: zeige_lauf(_adresse("lauf"))
	else: zeige_karte()

## ?insel=1 in der Adresse springt direkt auf Planet 1, ?insel=2 auf Planet 2
func _adresse(name_: String) -> int:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--%s=" % name_): return a.get_slice("=", 1).to_int()
	if OS.has_feature("web"):
		var v: Variant = JavaScriptBridge.eval("new URLSearchParams(location.search).get('%s')||''" % name_)
		return str(v).to_int()
	return 0

func _hat_adresse(name_: String) -> bool:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--%s=" % name_): return true
	if OS.has_feature("web"): return str(JavaScriptBridge.eval("new URLSearchParams(location.search).has('%s')?'1':''" % name_)) == "1"
	return false

func _passe() -> void:
	var w := get_window()
	w.content_scale_size = Vector2i(720, 1280) if w.size.y > w.size.x else Vector2i(1280, 720)
	if schirm: schirm.passe(feld(), rand())

func feld() -> Vector2: return get_viewport().get_visible_rect().size

## Aussparungen am Handy (links, oben, rechts, unten)
func rand() -> Vector4:
	if not OS.has_feature("web"): return Vector4.ZERO
	var v: Variant = JavaScriptBridge.eval("(()=>{const i=window.pidis.info();return [i.l,i.t,i.r,i.b,innerWidth].join(',')})()")
	var z := str(v).split_floats(",")
	if z.size() < 5 or z[4] <= 0: return Vector4.ZERO
	var f := feld().x / z[4]
	return Vector4(z[0], z[1], z[2], z[3]) * f

func zeige_karte() -> void: _wechsel(func() -> Schirm: return Karte.neu(self))
func zeige_insel(planet := 1) -> void: _wechsel(func() -> Schirm: return Insel.neu(self, planet))
## Probe des neuen Spielprinzips (konzept/SPIELPRINZIP.md): eigener Spielstand neben den Dörfern. Adresse: ?probe=1
func zeige_probe() -> void: _wechsel(func() -> Schirm: return Insel.neu(self, 0))
## Minispiel „Pidis laufen los“: Levelwahl einer Klasse und ein einzelnes Level
func zeige_lauf(klasse := 0) -> void: _wechsel(func() -> Schirm: return Laufkarte.neu(self, klasse))
func zeige_wiese(nr: int) -> void: _wechsel(func() -> Schirm: return Wiese.neu(self, nr))

func _wechsel(bau: Callable) -> void:
	if _zu: return
	if not schirm:
		_setze(bau)
		return
	_ziel = bau
	_zu = true

func _setze(bau: Callable) -> void:
	if schirm: schirm.queue_free()
	schirm = bau.call()
	add_child(schirm)
	schirm.passe(feld(), rand())

func _process(dt: float) -> void:
	if _zu:
		_blende = minf(1, _blende + dt * 4)
		if _blende >= 1:
			_zu = false
			_setze(_ziel)
	elif _blende > 0: _blende = maxf(0, _blende - minf(dt, .04) * 3.4)
	else: return
	_decke.queue_redraw()

func _male_blende() -> void:
	for i in _tast.size(): Mal.schreib(_decke, _tast[i], Vector2(feld().x / 2, feld().y * .3 + i * 30), 17, Color(1, 1, .4), 6, Mal.text_)
	if _blende <= 0: return
	var g := feld()
	var r := g.length() * .5 * (1 - ease(_blende, .6))
	_decke.draw_arc(g / 2, r + g.length() * .5, 0, TAU, 64, Color(.1, .2, .5), g.length())

var _finger := {}            # Nummer -> Ort
var _finger_zeit := {}       # Nummer -> letzte Meldung in Millisekunden
var _kneifen := false
var _haupt := -1             # der Finger, der gerade tippt oder zieht
var _tast_an := false        # ?tast=1: zeigt die letzten Eingaben auf dem Bild, zur Fehlersuche am Handy
var _tast: Array[String] = []

## Fehlersuche am Handy: schreibt mit, was an Fingern und Maus ankommt
func _input(e: InputEvent) -> void:
	if not _tast_an: return
	var art := ""
	if e is InputEventScreenTouch: art = "Finger %d %s%s" % [e.index, "ab" if e.pressed else "auf", " (abgebrochen)" if e.canceled else ""]
	elif e is InputEventMouseButton: art = "Maus %s%s" % ["ab" if e.pressed else "auf", " (aus Finger)" if e.device == InputEvent.DEVICE_ID_EMULATION else ""]
	else: return
	_tast.append("%s | Finger %d | Kneifen %s | Haupt %d | zu %s" % [art, _finger.size(), "ja" if _kneifen else "nein", _haupt, "ja" if _zu else "nein"])
	if _tast.size() > 9: _tast.pop_front()
	_decke.queue_redraw()

func _unhandled_input(e: InputEvent) -> void:
	if _zu or not schirm: return
	# Finger werden direkt gelesen, nicht über die Maus, die die Engine daraus nachbildet. Vorher hing alles Tippen an dieser
	# Nachbildung und an einem Merker fürs Kneifen: Ging am Handy einmal ein Loslassen verloren, blieb jedes weitere Tippen ohne Wirkung
	if e is InputEventMouse and e.device == InputEvent.DEVICE_ID_EMULATION: return
	if e is InputEventScreenTouch:
		var jetzt := Time.get_ticks_msec()
		if e.pressed:
			for n: int in _finger.keys():      # ein Finger, von dem lange nichts kam, gilt als losgelassen
				if jetzt - int(_finger_zeit.get(n, 0)) > 3000:
					_finger.erase(n)
					if n == _haupt: _haupt = -1
			_finger[e.index] = e.position
			_finger_zeit[e.index] = jetzt
			if _finger.size() == 1:
				_kneifen = false
				_haupt = e.index
				Klang.musik_an()
				schirm.gedrueckt(e.position)
			else:
				_kneifen = true
				_haupt = -1
				schirm.abbruch()
		else:
			_finger.erase(e.index)
			if e.index == _haupt:
				_haupt = -1
				if e.canceled: schirm.abbruch()
				elif not _kneifen: schirm.losgelassen(e.position)
			if _finger.is_empty(): _kneifen = false
	elif e is InputEventScreenDrag:
		_finger_zeit[e.index] = Time.get_ticks_msec()
		if _finger.size() >= 2 and _finger.has(e.index):
			var andere: Vector2 = e.position
			for n: int in _finger:
				if n != e.index:
					andere = _finger[n]
					break
			var vorher := andere.distance_to(_finger[e.index])
			var jetzt := andere.distance_to(e.position)
			if vorher > 20 and jetzt > 20: schirm.rad(jetzt / vorher, (andere + e.position) / 2)
		elif e.index == _haupt and not _kneifen: schirm.bewegt(e.position)
		if _finger.has(e.index): _finger[e.index] = e.position
	elif e is InputEventMouseButton and e.pressed and (e.button_index == MOUSE_BUTTON_WHEEL_UP or e.button_index == MOUSE_BUTTON_WHEEL_DOWN):
		schirm.rad(1.12 if e.button_index == MOUSE_BUTTON_WHEEL_UP else 1 / 1.12, e.position)
	elif e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		Klang.musik_an()
		if e.pressed: schirm.gedrueckt(e.position)
		else: schirm.losgelassen(e.position)
	elif e is InputEventMouseMotion: schirm.bewegt(e.position)
