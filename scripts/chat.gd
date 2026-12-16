extends CanvasLayer
## El chat del juego en línea, en la Sala y en la partida. T abre la barra: se escribe y Enter manda,
## o se toca un mensaje rápido; Esc la cierra. Los mensajes salen abajo a la izquierda, con el nombre
## en el color de cada uno, y se van solos al rato (con la barra abierta se ven todos).

const Config = preload("res://scripts/config.gd")
const Estilo = preload("res://scripts/estilo.gd")
const Sonidos = preload("res://scripts/sonidos.gd")
const SalaRed = preload("res://scripts/sala_red.gd")

const RAPIDOS := ["¡Buena!", "¡Nooo!", "Jajaja", "¡Bien jugado!", "Ups", "¡Apúrate!"]
const DURA := 10.0        # segundos que se ve un mensaje con la barra cerrada
const GUARDA := 8         # mensajes que quedan en pantalla

var red: Node
var barra: PanelContainer
var campo: LineEdit
var botones := {}         # nombre -> Button (pruebas)
var _lineas := VBoxContainer.new()
var _vida := {}           # Label -> segundos que le quedan
var _mouse_antes := Input.MOUSE_MODE_VISIBLE


func _init(la_red: Node) -> void:
	red = la_red
	name = "Chat"
	layer = 60   # encima de la Sala (50) y del juego


func _ready() -> void:
	var raiz := VBoxContainer.new()
	raiz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	raiz.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	raiz.grow_vertical = Control.GROW_DIRECTION_BEGIN
	raiz.position = Vector2(14, 0)
	raiz.offset_bottom = -106   # sobre la ficha del insecto
	raiz.add_theme_constant_override("separation", 6)
	add_child(raiz)
	_lineas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_lineas.add_theme_constant_override("separation", 2)
	raiz.add_child(_lineas)
	var pista := Label.new()
	pista.text = "T: chat"
	pista.add_theme_font_size_override("font_size", 12)
	pista.add_theme_color_override("font_color", Estilo.GRIS)
	pista.mouse_filter = Control.MOUSE_FILTER_IGNORE
	raiz.add_child(pista)
	barra = PanelContainer.new()
	barra.add_theme_stylebox_override("panel", Estilo.panel(10))
	barra.visible = false
	raiz.add_child(barra)
	var columna := VBoxContainer.new()
	columna.add_theme_constant_override("separation", 8)
	barra.add_child(columna)
	var rapidos := HBoxContainer.new()
	rapidos.add_theme_constant_override("separation", 6)
	columna.add_child(rapidos)
	for k in RAPIDOS.size():
		var b := Button.new()
		b.text = RAPIDOS[k]
		b.focus_mode = Control.FOCUS_NONE
		b.add_theme_font_size_override("font_size", 15)
		Estilo.boton(b, "rapido")
		b.pressed.connect(_mandar.bind(RAPIDOS[k]))
		rapidos.add_child(b)
		botones["rapido%d" % k] = b
	var fila := HBoxContainer.new()
	fila.add_theme_constant_override("separation", 6)
	columna.add_child(fila)
	campo = LineEdit.new()
	campo.placeholder_text = "Escribe y aprieta Enter (Esc cierra)"
	campo.max_length = 80
	campo.custom_minimum_size.x = 420
	campo.add_theme_font_size_override("font_size", 16)
	campo.text_submitted.connect(_mandar)
	fila.add_child(campo)
	var enviar := Button.new()
	enviar.text = "Enviar"
	enviar.focus_mode = Control.FOCUS_NONE
	enviar.add_theme_font_size_override("font_size", 16)
	Estilo.boton(enviar, "enviar")
	enviar.pressed.connect(func() -> void: _mandar(campo.text))
	fila.add_child(enviar)
	botones["enviar"] = enviar
	red.mensaje.connect(recibir)


func abierto() -> bool:
	return barra.visible


func abrir() -> void:
	if abierto():
		return
	_mouse_antes = Input.mouse_mode
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE   # para tocar los mensajes rápidos
	barra.visible = true
	campo.grab_focus.call_deferred()


func cerrar() -> void:
	if not abierto():
		return
	barra.visible = false
	campo.text = ""
	campo.release_focus()
	Input.mouse_mode = _mouse_antes


func _input(evento: InputEvent) -> void:
	if not evento is InputEventKey or not evento.pressed or evento.echo:
		return
	if abierto() and evento.physical_keycode == KEY_ESCAPE:
		cerrar()
		get_viewport().set_input_as_handled()
	elif not abierto() and evento.physical_keycode == KEY_T and not _escribiendo_en_otro_lado():
		abrir()
		get_viewport().set_input_as_handled()   # la T no se escribe ni llega al juego


func _escribiendo_en_otro_lado() -> bool:
	return get_viewport().gui_get_focus_owner() is LineEdit


func _mandar(texto: String) -> void:
	if texto.strip_edges() != "":
		red.decir(texto)
	cerrar()


## Llega un mensaje (también el propio, de vuelta del anfitrión).
func recibir(id: int, texto: String) -> void:
	var quien := SalaRed.lugar_de(red.sala, id)   # con el color que eligió en la sala
	var color: Color = Config.PALETA_COLORES[red.sala.partida.jugadores[quien].color] if quien >= 0 else Estilo.GRIS
	var linea := RichTextLabel.new()
	linea.bbcode_enabled = true
	linea.fit_content = true
	linea.autowrap_mode = TextServer.AUTOWRAP_OFF
	linea.scroll_active = false
	linea.mouse_filter = Control.MOUSE_FILTER_IGNORE
	linea.add_theme_font_size_override("normal_font_size", 16)
	linea.add_theme_font_size_override("bold_font_size", 16)
	linea.add_theme_constant_override("outline_size", 5)
	linea.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	linea.text = "[b][color=#%s]%s:[/color][/b] %s" % [Estilo.legible(color).to_html(false),
		str(red.nombres.get(id, "?")).replace("[", "("), texto.replace("[", "(")]
	_lineas.add_child(linea)
	_vida[linea] = DURA
	while _lineas.get_child_count() > GUARDA:
		var vieja := _lineas.get_child(0)
		_vida.erase(vieja)
		_lineas.remove_child(vieja)
		vieja.queue_free()
	if id != red.mi_id():
		Sonidos.tocar("clic")


func lineas() -> int:
	return _lineas.get_child_count()


func _process(delta: float) -> void:
	for linea: Control in _vida:
		_vida[linea] -= delta
		linea.modulate.a = 1.0 if abierto() else clampf(_vida[linea], 0.0, 1.0)
