extends CanvasLayer
## Muestra el registro: las últimas líneas durante la partida y, con H, una
## ventana con todo lo que ha pasado.

signal cerrada

const Registro = preload("res://scripts/registro.gd")
const Sonidos = preload("res://scripts/sonidos.gd")
const Estilo = preload("res://scripts/estilo.gd")

const RECIENTES := 5

var registro: Registro
var boton_cerrar := Button.new()
var _fondo_recientes := PanelContainer.new()
var _recientes := RichTextLabel.new()
var _ventana := CenterContainer.new()
var _todo := RichTextLabel.new()
var _mostradas := -1


func _init(r: Registro) -> void:
	registro = r
	layer = 3
	process_mode = Node.PROCESS_MODE_ALWAYS   # se lee con el juego en pausa


func _ready() -> void:
	_fondo_recientes.position = Vector2(12, 166)
	_fondo_recientes.add_theme_stylebox_override("panel", _caja(0.55, 8))
	_fondo_recientes.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_fondo_recientes)
	_texto(_recientes, 14)
	_recientes.custom_minimum_size.x = 430
	_recientes.fit_content = true
	_recientes.scroll_active = false
	_recientes.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fondo_recientes.add_child(_recientes)

	add_child(_ventana)
	_ventana.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var fondo := PanelContainer.new()
	fondo.add_theme_stylebox_override("panel", _caja(0.95, 20))
	_ventana.add_child(fondo)
	var columna := VBoxContainer.new()
	columna.add_theme_constant_override("separation", 12)
	fondo.add_child(columna)
	var titulo := Label.new()
	titulo.text = "HISTORIAL"
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titulo.add_theme_font_size_override("font_size", 32)
	columna.add_child(titulo)
	_texto(_todo, 18)
	_todo.custom_minimum_size = Vector2(760, 500)
	_todo.scroll_following = true   # parte mostrando lo más reciente
	columna.add_child(_todo)
	boton_cerrar.text = "Cerrar (H)"
	boton_cerrar.add_theme_font_size_override("font_size", 24)
	boton_cerrar.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	boton_cerrar.pressed.connect(Sonidos.tocar.bind("clic"))
	boton_cerrar.pressed.connect(cerrar)
	Estilo.boton(boton_cerrar, "cerrar_historial")
	columna.add_child(boton_cerrar)
	_ventana.visible = false


func abierta() -> bool:
	return _ventana.visible


func abrir() -> void:
	_ventana.visible = true
	_mostradas = -1


func cerrar() -> void:
	_ventana.visible = false
	_mostradas = -1
	cerrada.emit()


func _process(_delta: float) -> void:
	if registro.lineas.size() == _mostradas:
		return
	_mostradas = registro.lineas.size()
	var lineas := registro.lineas.map(Registro.con_hora)
	_fondo_recientes.visible = not abierta() and not lineas.is_empty()
	_recientes.text = "\n".join(lineas.slice(-RECIENTES))
	if abierta():
		_todo.text = "\n".join(lineas)


func _input(evento: InputEvent) -> void:
	if abierta() and evento is InputEventKey and evento.pressed and not evento.echo \
			and evento.physical_keycode in [KEY_H, KEY_ESCAPE]:
		get_viewport().set_input_as_handled()
		cerrar()


func _texto(t: RichTextLabel, tamano: int) -> void:
	t.bbcode_enabled = true
	t.add_theme_font_size_override("normal_font_size", tamano)


func _caja(opacidad: float, margen: int) -> StyleBoxFlat:
	var estilo := StyleBoxFlat.new()
	estilo.bg_color = Color(0.05, 0.07, 0.1, opacidad)
	estilo.set_corner_radius_all(10)
	estilo.set_content_margin_all(margen)
	return estilo
