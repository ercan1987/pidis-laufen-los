extends Node
## Klänge und Musik
var _spieler: Array[AudioStreamPlayer] = []
var _musik := AudioStreamPlayer.new()
var _schub := AudioStreamPlayer.new()
var _i := 0
var _cache: Dictionary = {}
var _zuletzt: Dictionary = {}
# Sprachausgabe (siehe sprache.gd): eine Stimme, die Sätze nacheinander spricht
var _mund := AudioStreamPlayer.new()
var _worte: Array[String] = []        # Sätze, die noch dran sind
var _gesagt: Dictionary = {}          # Text -> wann zuletzt gesprochen (ms): Derselbe Text kommt nicht gleich noch einmal
var _stimmen: Dictionary = {}         # Satz -> Aufnahme
var wach := false                     # der erste Griff war da: Vorher gibt der Browser keinen Ton frei
var _wach_ab := -100000               # wann das war (ms)
var fehlt: Array[String] = []         # Sätze ohne Aufnahme (für die Prüfung)

func _ready() -> void:
	for i in 12:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_spieler.append(p)
	add_child(_musik)
	add_child(_schub)
	add_child(_mund)
	_musik.volume_db = -17
	_schub.volume_db = -9
	_mund.volume_db = 1
	wach = not OS.has_feature("web")
	_mund.finished.connect(_weiter)

func _input(e: InputEvent) -> void:
	if not wach and (e is InputEventMouseButton or e is InputEventScreenTouch or e is InputEventKey) and e.is_pressed():
		wach = true
		_wach_ab = Time.get_ticks_msec()

func _process(dt: float) -> void:
	# Solange gesprochen wird, tritt die Musik zurück
	_musik.volume_db = move_toward(_musik.volume_db, -27.0 if spricht() else -17.0, dt * 30)
	if Main.hoer == 2 and wach:
		Main.hoer = 1
		sprich(" ".join(Sprache.LOB), true)

# ---------- Sprachausgabe ----------
## Spricht einen Text, Satz für Satz. jetzt: was gerade gesprochen wird, bricht ab. nochmal: auch wenn derselbe Text eben erst dran war
func sprich(text: String, jetzt := false, nochmal := false) -> void:
	if not Stand.ton or not Stand.stimme or text == "": return
	if not wach and Main.selbst == 0: return      # im Browser vor dem ersten Griff: kein Ton. Im Prüflauf (?selbst) trotzdem, dort ist er freigegeben
	var zeit := Time.get_ticks_msec()
	if not nochmal and zeit - int(_gesagt.get(text, -99999)) < 6000: return
	_gesagt[text] = zeit
	if jetzt: schweig()
	elif _worte.size() > 12: return      # schon sehr viel in der Schlange: Das Neue wäre längst veraltet, bis es dran ist
	for s in Sprache.saetze(text):
		if _aufnahme(s): _worte.append(s)
	if _mund.playing: return
	# Gleich nach dem ersten Griff braucht der Browser einen Augenblick, bis der Ton läuft: so lange warten, sonst fehlt der Anfang
	if zeit - _wach_ab < 350: get_tree().create_timer(.4).timeout.connect(_weiter_wenn_still)
	else: _weiter()

func _weiter_wenn_still() -> void:
	if not _mund.playing: _weiter()

func _aufnahme(satz: String) -> AudioStream:
	if not _stimmen.has(satz):
		var pfad := Sprache.datei(satz)
		_stimmen[satz] = load(pfad) if ResourceLoader.exists(pfad) else null
		if not _stimmen[satz] and not fehlt.has(satz):
			fehlt.append(satz)
			print("STIMME FEHLT: ", satz)
	return _stimmen[satz]

func _weiter() -> void:
	if _worte.is_empty(): return
	var s: String = _worte.pop_front()
	if Main.hoer > 0: print("SPRICHT %d %s" % [Time.get_ticks_msec(), s])
	_mund.stream = _aufnahme(s)
	_mund.play()

func spricht() -> bool: return _mund.playing or not _worte.is_empty()

func schweig() -> void:
	_worte.clear()
	_mund.stop()

func stimme_umschalten() -> void:
	Stand.stimme = not Stand.stimme
	Stand.sichern()
	if not Stand.stimme: schweig()

func _hole(n: String) -> AudioStream:
	if not _cache.has(n): _cache[n] = load("res://assets/klang/%s.wav" % n)
	return _cache[n]

func spiele(n: String, db := 0.0, hoehe := 1.0) -> void:
	if not Stand.ton: return
	# Derselbe Klang nicht öfter als alle 45 ms, sonst wird die Horde zu Lärm
	var jetzt := Time.get_ticks_msec()
	if jetzt - int(_zuletzt.get(n, -999)) < 45: return
	_zuletzt[n] = jetzt
	_i = (_i + 1) % _spieler.size()
	var p := _spieler[_i]
	p.stream = _hole(n)
	p.volume_db = db - 6
	p.pitch_scale = hoehe
	p.play()

func musik_an() -> void:
	if _musik.playing or not Stand.ton: return
	var s := load("res://assets/klang/musik.ogg") as AudioStreamOggVorbis
	s.loop = true
	_musik.stream = s
	_musik.play()

func schub(an: bool) -> void:
	if an and Stand.ton:
		_schub.stream = _hole("schub")
		_schub.play()
	else: _schub.stop()

func umschalten() -> void:
	Stand.ton = not Stand.ton
	Stand.sichern()
	if Stand.ton: musik_an()
	else:
		_musik.stop()
		_schub.stop()
		schweig()
