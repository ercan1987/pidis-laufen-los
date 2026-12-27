extends Node
## Klänge und Musik
var _spieler: Array[AudioStreamPlayer] = []
var _musik := AudioStreamPlayer.new()
var _schub := AudioStreamPlayer.new()
var _i := 0
var _cache: Dictionary = {}
var _zuletzt: Dictionary = {}

func _ready() -> void:
	for i in 12:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_spieler.append(p)
	add_child(_musik)
	add_child(_schub)
	_musik.volume_db = -17
	_schub.volume_db = -9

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
