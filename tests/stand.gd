extends SceneTree
## Spielt einen gespeicherten Spielstand ohne Fenster weiter und schreibt auf, was im Dorf geschieht: für die Fehlersuche,
## wenn es bei jemandem nicht mehr weitergeht. Aufruf: godot --headless --path . -s tests/stand.gd -- stand.json [Minuten]
func _init() -> void:
	var a := OS.get_cmdline_user_args()
	var d := Dorf.laden(JSON.parse_string(FileAccess.get_file_as_string(a[0])))
	var minuten := int(a[1]) if a.size() > 1 else 10
	_bericht(d, "Anfang")
	var bewegt := {}
	for sek in minuten * 60:
		for i in 10: d.tick(.1)
		for p: Dorf.Pidi in d.pidis:
			var k := "%s %s" % [p.tat, p.ding]
			bewegt[k] = int(bewegt.get(k, 0)) + 1
		if (sek + 1) % 300 == 0: _bericht(d, "nach %d Minuten" % ((sek + 1) / 60))
	var zeilen: Array = bewegt.keys()
	zeilen.sort_custom(func(x, y): return int(bewegt[x]) > int(bewegt[y]))
	print("Womit die Pidis ihre Zeit verbracht haben (Pidi-Sekunden): ", ", ".join(zeilen.slice(0, 14).map(func(k): return "%s %d" % [k, bewegt[k]])))
	quit()

func _bericht(d: Dorf, wann: String) -> void:
	var w: Dictionary = Daten.WUENSCHE[d.wunsch] if d.wunsch < Daten.WUENSCHE.size() else {}
	print("=== %s: Wunsch %d „%s“ %d von %d | Pidis %d, frei %d | Tag %d | Stau %s | Kisten %d von %d" % [wann, d.wunsch, w.get("text", "-"), d.stand(w) if not w.is_empty() else 0, d.ziel(w) if not w.is_empty() else 0, d.pidis.size(), d.freie_pidis(), d.tag, d.stau(), d.kisten_benutzt(), d.kisten_gesamt()])
	var vor := {}
	for ding: String in Daten.DING_NAME: vor[ding] = d.vorrat(ding)
	print("  Vorrat im Lager: ", vor)
	var z: Array[String] = []
	for b: Dorf.Bau in d.bauten:
		if b.typ in ["laterne", "bank", "lager"]: continue
		var s := d.sorge(b)
		var t := "%s(%d,%d)" % [b.typ, b.feld.x, b.feld.y]
		if not b.fertig: t += " Baustelle geliefert %s unterwegs %s" % [b.geliefert, b.unterwegs]
		if d.ist_haus(b): t += " %d Pidis%s Korb %s" % [b.bewohner, " HUNGRIG" if b.hungrig else "", b.rein]
		elif b.fertig: t += " %s Ware %s Zutaten %s%s" % ["mit Pidi" if b.arbeiter else "OHNE Pidi", b.lager, b.rein, " vergeben %s" % b.vergeben if not b.vergeben.is_empty() else ""]
		if s != "": t += " SORGE: " + s
		z.append(t)
	print("  " + "\n  ".join(z))
	var taten := {}
	for p: Dorf.Pidi in d.pidis:
		var k := "%s%s" % [p.tat, (" " + p.ding) if p.ding != "" else ""]
		taten[k] = int(taten.get(k, 0)) + 1
	print("  Pidis gerade: ", taten)
