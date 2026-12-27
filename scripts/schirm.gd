class_name Schirm
extends Node2D
## Grundlage jedes Bildschirms: Größe, Knöpfe, Zeiger
var main: Main
var g := Vector2(1280, 720)
var r := Vector4.ZERO
var hochkant := false
var zeit := 0.0
var knoepfe: Array[Dictionary] = []   # {name, flaeche, tat}
var _druck := ""

func passe(groesse: Vector2, rand: Vector4) -> void:
	g = groesse
	r = rand
	hochkant = g.y > g.x
	ordne()

func ordne() -> void: pass

func knopf(name_: String, flaeche: Rect2, tat: Callable) -> void:
	knoepfe.append({name = name_, flaeche = flaeche, tat = tat})

func _treffer(p: Vector2) -> String:
	for i in range(knoepfe.size() - 1, -1, -1):
		if (knoepfe[i].flaeche as Rect2).grow(8).has_point(p): return knoepfe[i].name
	return ""

func gedrueckt(p: Vector2) -> void:
	_druck = _treffer(p)
	if _druck == "": beginn(p)

func losgelassen(p: Vector2) -> void:
	if _druck == "":
		ende(p)
		return
	var n := _druck
	_druck = ""
	if _treffer(p) != n: return
	for k in knoepfe:
		if k.name == n:
			Klang.spiele("klick")
			(k.tat as Callable).call()
			return

func bewegt(p: Vector2) -> void:
	if _druck == "": zug(p)

## Mausrad oder zwei Finger: f > 1 heißt näher ran
func rad(_f: float, _um: Vector2) -> void: pass

## Ein zweiter Finger kommt dazu: angefangenes Tippen oder Ziehen gilt nicht mehr
func abbruch() -> void: _druck = ""

func beginn(_p: Vector2) -> void: pass
func zug(_p: Vector2) -> void: pass
func ende(_p: Vector2) -> void: pass

## Knopfkasten, der beim Drücken einsinkt; gibt die Mitte zurück
func male_knopf(c: CanvasItem, name_: String, farbe: Color, rund := 24) -> Vector2:
	for k in knoepfe:
		if k.name != name_: continue
		var f: Rect2 = k.flaeche
		var tief := _druck == name_
		if tief: f.position.y += 5
		Mal.kasten(c, f, farbe, rund, 5, 2 if tief else 7)
		return f.get_center()
	return Vector2.ZERO

## Ton an/aus, oben rechts auf jedem Bildschirm
func ton_knopf() -> void: knopf("ton", Rect2(g.x - r.z - 84, r.y + 16, 66, 62), func() -> void: Klang.umschalten())
func male_ton(c: CanvasItem) -> void:
	var m := male_knopf(c, "ton", Mal.CREME, 18)
	c.draw_colored_polygon(PackedVector2Array([m + Vector2(-18, -7), m + Vector2(-9, -7), m + Vector2(2, -17), m + Vector2(2, 17), m + Vector2(-9, 7), m + Vector2(-18, 7)]), Mal.TINTE)
	if Stand.ton:
		for q in 2: c.draw_arc(m + Vector2(4, 0), 8 + q * 8, -.9, .9, 12, Mal.TINTE, 4, true)
	else:
		c.draw_line(m + Vector2(8, -7), m + Vector2(21, 7), Mal.ROT, 5, true)
		c.draw_line(m + Vector2(8, 7), m + Vector2(21, -7), Mal.ROT, 5, true)

func male_pfeil(c: CanvasItem, m: Vector2, gr: float, farbe: Color, links := false) -> void:
	var v := -1.0 if links else 1.0
	c.draw_colored_polygon(PackedVector2Array([m + Vector2(-gr * .7 * v, -gr), m + Vector2(gr * v, 0), m + Vector2(-gr * .7 * v, gr)]), farbe)
