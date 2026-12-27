class_name Standbild
extends TextureRect
## Zeichnet einen aufwendigen Hintergrund nur einmal in ein Bild, statt in jedem Frame neu
var leinwand := Node2D.new()
var _feld := SubViewport.new()

func _init(male: Callable) -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_feld.disable_3d = true
	_feld.render_target_update_mode = SubViewport.UPDATE_DISABLED
	_feld.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	add_child(_feld)
	_feld.add_child(leinwand)
	leinwand.draw.connect(male)
	texture = _feld.get_texture()

func neu(g: Vector2) -> void:
	size = g
	var f := minf(float(get_window().size.x) / g.x, 2560.0 / maxf(g.x, g.y))
	_feld.size = Vector2i((g * f).ceil())
	leinwand.scale = Vector2.ONE * f
	leinwand.queue_redraw()
	_feld.render_target_update_mode = SubViewport.UPDATE_ONCE
