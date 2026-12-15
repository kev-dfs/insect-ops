extends CanvasLayer
## El aviso de un trofeo recién ganado: una tarjeta a la derecha, sobre el radar, por 4 segundos.
## No pausa ni tapa la mira. Si se ganan varios juntos, salen uno detrás del otro.

const Trofeos = preload("res://scripts/trofeos.gd")
const Estilo = preload("res://scripts/estilo.gd")
const Iconos = preload("res://scripts/iconos.gd")
const Sonidos = preload("res://scripts/sonidos.gd")

const DURA := 4.0

var _cola: Array[String] = []
var _queda := 0.0
var tarjeta: PanelContainer
var _icono := TextureRect.new()
var _nombre := Label.new()
var _como := Label.new()
var vistos: Array[String] = []   # los que ya mostró (pruebas)


func _init() -> void:
	name = "TrofeoAviso"
	layer = 80


func _ready() -> void:
	tarjeta = PanelContainer.new()
	tarjeta.add_theme_stylebox_override("panel", Estilo.panel(14))
	tarjeta.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tarjeta.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT, Control.PRESET_MODE_MINSIZE, 16)
	tarjeta.offset_bottom = -180   # sobre el radar
	tarjeta.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	tarjeta.grow_vertical = Control.GROW_DIRECTION_BEGIN
	tarjeta.visible = false
	add_child(tarjeta)
	var fila := HBoxContainer.new()
	fila.add_theme_constant_override("separation", 12)
	tarjeta.add_child(fila)
	_icono.custom_minimum_size = Vector2(44, 44)
	_icono.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	fila.add_child(_icono)
	var textos := VBoxContainer.new()
	textos.add_theme_constant_override("separation", 0)
	fila.add_child(textos)
	textos.add_child(Estilo.encabezado("¡Trofeo!", 12))
	_nombre.add_theme_font_size_override("font_size", 19)
	textos.add_child(_nombre)
	_como.add_theme_font_size_override("font_size", 13)
	_como.add_theme_color_override("font_color", Estilo.GRIS)
	textos.add_child(_como)


func mostrar(id: String) -> void:
	_cola.append(id)


func _process(delta: float) -> void:
	if _queda > 0.0:
		_queda -= delta
		tarjeta.modulate.a = clampf(_queda / 0.5, 0.0, 1.0) * clampf((DURA - _queda) / 0.3, 0.0, 1.0)
		tarjeta.visible = _queda > 0.0
		return
	if _cola.is_empty():
		return
	var id: String = _cola.pop_front()
	var t := Trofeos.datos_de(id)
	if t.is_empty():
		return
	vistos.append(id)
	_icono.texture = Iconos.grande(t[3], 44)
	_nombre.text = t[1]
	_como.text = t[2]
	_queda = DURA
	tarjeta.visible = true
	Sonidos.tocar("fin")
