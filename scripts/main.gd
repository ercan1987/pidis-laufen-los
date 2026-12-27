class_name Main
extends Node2D
## Bildschirmwechsel, Fenstergröße und Zeiger. Jeder Bildschirm erbt von Schirm.
var schirm: Schirm
var _blende := 0.0        # 0 offen, 1 zu
var _ziel: Callable
var _zu := false
var _decke := Node2D.new()

func _ready() -> void:
	get_window().size_changed.connect(_passe)
	_decke.z_index = 100
	_decke.draw.connect(_male_blende)
	add_child(_decke)
	_passe()
	var start := _adresse("level")
	if start > 0: zeige_wiese(clampi(start, 1, Level.ALLE.size()) - 1)
	else: zeige_karte(true)

## ?level=3 in der Adresse springt direkt in ein Level
func _adresse(name_: String) -> int:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--%s=" % name_): return a.get_slice("=", 1).to_int()
	if OS.has_feature("web"):
		var v: Variant = JavaScriptBridge.eval("new URLSearchParams(location.search).get('%s')||''" % name_)
		return str(v).to_int()
	return 0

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

func zeige_karte(titel := false) -> void: _wechsel(func() -> Schirm: return Karte.neu(self, titel))
func zeige_wiese(level: int) -> void: _wechsel(func() -> Schirm: return Wiese.neu(self, level))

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
	if _blende <= 0: return
	var g := feld()
	var r := g.length() * .5 * (1 - ease(_blende, .6))
	_decke.draw_arc(g / 2, r + g.length() * .5, 0, TAU, 64, Color(.1, .2, .5), g.length())

func _unhandled_input(e: InputEvent) -> void:
	if _zu or not schirm: return
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		Klang.musik_an()
		if e.pressed: schirm.gedrueckt(e.position)
		else: schirm.losgelassen(e.position)
	elif e is InputEventMouseMotion: schirm.bewegt(e.position)
