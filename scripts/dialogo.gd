extends CanvasLayer
## Cuadro de diálogo del modo historia: retrato, nombre y texto, abajo al centro.
## Clic, Enter o Espacio pasan a la línea siguiente; Esc salta el diálogo entero.
## Mientras se ve, la partida queda en pausa.

signal terminado
signal habla(quien: String)   # al mostrar cada línea: la misión mueve la cámara hacia quien habla

const Config = preload("res://scripts/config.gd")
const Estilo = preload("res://scripts/estilo.gd")
const Retrato = preload("res://scripts/retrato.gd")
const Sonidos = preload("res://scripts/sonidos.gd")

const COLOR_CIGARRA := Color(0.86, 0.80, 0.64)   # beige: la narradora no es de ningún equipo

var lineas: Array = []     # [quién, texto]
var titulo := ""           # arriba, en amarillo: "MISIÓN 3-1 · ATRAPADA" (vacío: sin título)
var actual := 0
var _pausado_antes := false
var _mouse_antes := Input.MOUSE_MODE_VISIBLE
var _nombre := Label.new()
var _texto := Label.new()
var _pista := Label.new()
var _marco := PanelContainer.new()
var _vista := SubViewport.new()
var _cigarra := Label.new()
var _colores := {}         # quién -> [tipo, equipo] del retrato


## `lineas`: [quién, texto]. Quién es "cigarra", "colonia", "reina", "langosta" o el nombre de un insecto (tuyo).
func _init(las_lineas: Array) -> void:
	lineas = las_lineas
	layer = 6
	name = "Dialogo"
	process_mode = Node.PROCESS_MODE_ALWAYS


func _ready() -> void:
	var caja := PanelContainer.new()
	caja.add_theme_stylebox_override("panel", Estilo.panel(18))
	caja.custom_minimum_size = Vector2(620, 150)
	add_child(caja)
	caja.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM, Control.PRESET_MODE_MINSIZE, 96)   # sobre el arma elegida
	caja.grow_horizontal = Control.GROW_DIRECTION_BOTH
	caja.grow_vertical = Control.GROW_DIRECTION_BEGIN
	var fila := HBoxContainer.new()
	fila.add_theme_constant_override("separation", 16)
	caja.add_child(fila)
	_marco.add_theme_stylebox_override("panel", Estilo.tarjeta(Estilo.BORDE, Color(0.05, 0.07, 0.1)))
	_marco.custom_minimum_size = Vector2(110, 110)
	fila.add_child(_marco)
	var contenedor := SubViewportContainer.new()
	contenedor.stretch = true
	_marco.add_child(contenedor)
	_vista.size = Vector2i(110, 110)
	_vista.render_target_update_mode = SubViewport.UPDATE_DISABLED
	contenedor.add_child(_vista)
	_cigarra.text = "♪"   # la cigarra no tiene modelo: una nota musical
	_cigarra.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_cigarra.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_cigarra.add_theme_font_size_override("font_size", 64)
	_cigarra.add_theme_color_override("font_color", COLOR_CIGARRA)
	_marco.add_child(_cigarra)
	var columna := VBoxContainer.new()
	columna.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	fila.add_child(columna)
	if titulo != "":
		columna.add_child(Estilo.encabezado(titulo, 14))
	_nombre.add_theme_font_size_override("font_size", 20)
	columna.add_child(_nombre)
	_texto.add_theme_font_size_override("font_size", 19)
	_texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_texto.custom_minimum_size.x = 430
	_texto.size_flags_vertical = Control.SIZE_EXPAND_FILL
	columna.add_child(_texto)
	_pista.text = "Clic o Enter: seguir · Esc: saltar"
	_pista.add_theme_font_size_override("font_size", 12)
	_pista.add_theme_color_override("font_color", Estilo.GRIS)
	_pista.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	columna.add_child(_pista)
	_pausado_antes = get_tree().paused
	_mouse_antes = Input.mouse_mode
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_mostrar()


func _mostrar() -> void:
	if actual >= lineas.size():
		cerrar()
		return
	var quien: String = lineas[actual][0]
	_texto.text = lineas[actual][1]
	habla.emit(quien)
	var es_cigarra := quien == "cigarra"
	_cigarra.visible = false
	_vista.get_parent().visible = true
	if es_cigarra:
		_nombre.text = "La Cigarra"
		_nombre.add_theme_color_override("font_color", COLOR_CIGARRA)
		for hijo in _vista.get_children():
			hijo.queue_free()
		Retrato.cigarra(_vista, Vector3(0, 1.05, -1.85), Vector3(0, 0.4, 0), 34.0)
		_vista.render_target_update_mode = SubViewport.UPDATE_ONCE
		return
	var tipo := Config.NOMBRES.find(quien)
	var equipo := 0
	var rivales := {"colonia": ["Hormiga", "Gran Colonia"], "reina": ["Hormiga", "La Reina"],
		"langosta": ["Saltamontes", "La Langosta"]}
	if rivales.has(quien):
		tipo = Config.NOMBRES.find(rivales[quien][0])
		equipo = 1
		_nombre.text = rivales[quien][1]
	else:
		_nombre.text = quien
	_nombre.add_theme_color_override("font_color", Estilo.legible(Config.COLORES_EQUIPO[equipo]))
	for hijo in _vista.get_children():
		hijo.queue_free()
	if tipo >= 0:
		Retrato.armar(_vista, tipo, equipo, Vector3(0, 1.05, -1.85), Vector3(0, 0.4, 0), 34.0)
		_vista.render_target_update_mode = SubViewport.UPDATE_ONCE


func seguir() -> void:
	actual += 1
	Sonidos.tocar("clic")
	_mostrar()


func cerrar() -> void:
	if not is_inside_tree():
		return
	get_tree().paused = _pausado_antes
	Input.mouse_mode = _mouse_antes
	terminado.emit()
	queue_free()


func _input(evento: InputEvent) -> void:
	if not evento.is_pressed() or evento.is_echo():
		return
	if evento is InputEventKey and evento.physical_keycode == KEY_ESCAPE:
		cerrar()
	elif evento is InputEventMouseButton and evento.button_index == MOUSE_BUTTON_LEFT:
		seguir()
	elif evento is InputEventKey and evento.physical_keycode in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]:
		seguir()
	else:
		return
	get_viewport().set_input_as_handled()
