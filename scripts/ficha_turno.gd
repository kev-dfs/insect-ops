extends PanelContainer
## Tarjeta del insecto que juega, abajo a la izquierda: retrato quieto y chico,
## nombre con el color del jugador, barra de vida y la habilidad (Q).

const Config = preload("res://scripts/config.gd")
const Insecto = preload("res://scripts/insecto.gd")
const Retrato = preload("res://scripts/retrato.gd")
const Estilo = preload("res://scripts/estilo.gd")
const Nuevas = preload("res://scripts/habilidades_nuevas.gd")

const VERDE := Color(0.36, 0.78, 0.36)
const NARANJO := Color(1.0, 0.62, 0.15)
const ROJO := Color(0.92, 0.3, 0.25)

var insecto: Insecto                  # el que se está mostrando
var nombre := Label.new()
var equipo := Label.new()
var vida := Label.new()
var habilidad := Label.new()
var estado := Label.new()
var _barra := ProgressBar.new()
var _relleno := StyleBoxFlat.new()
var _marco_retrato := PanelContainer.new()
var _vista := SubViewport.new()
var _modelo: Node3D
var _tecla := Label.new()
var _estilo := Estilo.panel(9)


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_theme_stylebox_override("panel", _estilo)
	custom_minimum_size = Vector2(270, 0)
	var fila := HBoxContainer.new()
	fila.add_theme_constant_override("separation", 10)
	add_child(fila)

	# Retrato.
	_marco_retrato.add_theme_stylebox_override("panel", Estilo.tarjeta(Estilo.BORDE, Color(0.05, 0.07, 0.1)))
	fila.add_child(_marco_retrato)
	var contenedor := SubViewportContainer.new()
	contenedor.custom_minimum_size = Vector2(56, 56)
	contenedor.stretch = true
	_marco_retrato.add_child(contenedor)
	_vista.size = Vector2i(56, 56)
	_vista.render_target_update_mode = SubViewport.UPDATE_DISABLED   # se dibuja una vez por insecto
	contenedor.add_child(_vista)

	# Datos.
	var datos := VBoxContainer.new()
	datos.add_theme_constant_override("separation", 3)
	datos.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	fila.add_child(datos)
	var arriba := HBoxContainer.new()
	arriba.add_theme_constant_override("separation", 8)
	datos.add_child(arriba)
	_letra(nombre, 18, Color.WHITE)
	arriba.add_child(nombre)
	_letra(equipo, 13, Color.WHITE)
	equipo.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	arriba.add_child(equipo)

	_barra.show_percentage = false
	_barra.custom_minimum_size = Vector2(0, 10)
	var fondo := StyleBoxFlat.new()
	fondo.bg_color = Color(0.23, 0.27, 0.35)
	fondo.set_corner_radius_all(2)
	_relleno.set_corner_radius_all(2)
	_barra.add_theme_stylebox_override("background", fondo)
	_barra.add_theme_stylebox_override("fill", _relleno)
	datos.add_child(_barra)
	_letra(vida, 14, Estilo.GRIS)
	datos.add_child(vida)

	var abajo := HBoxContainer.new()
	abajo.add_theme_constant_override("separation", 8)
	datos.add_child(abajo)
	var tecla := PanelContainer.new()
	var caja := Estilo.tarjeta(Estilo.AMARILLO, Estilo.ENCENDIDO)
	caja.set_content_margin_all(1)
	caja.content_margin_left = 7
	caja.content_margin_right = 7
	tecla.add_theme_stylebox_override("panel", caja)
	_letra(_tecla, 13, Estilo.AMARILLO)
	_tecla.text = "Q"
	tecla.add_child(_tecla)
	abajo.add_child(tecla)
	_letra(habilidad, 15, Color.WHITE)
	abajo.add_child(habilidad)
	_letra(estado, 13, Estilo.GRIS)
	estado.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	estado.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	abajo.add_child(estado)


## `estado_habilidad`: "disponible", "usada", "quedan 2.1 s"... Con `bot`, dice que juega el computador.
func mostrar(i: Insecto, estado_habilidad: String, bot: bool) -> void:
	var color := _legible(Config.COLORES_EQUIPO[i.equipo])
	if i != insecto:
		insecto = i
		for n in _vista.get_children():
			n.queue_free()
		_modelo = Retrato.armar(_vista, i.tipo, i.equipo, Vector3(0, 1.05, -1.85), Vector3(0, 0.4, 0), 34.0).cuerpo
		_vista.render_target_update_mode = SubViewport.UPDATE_ONCE   # una foto fija, sin girar
		_estilo.border_color = color
		(_marco_retrato.get_theme_stylebox("panel") as StyleBoxFlat).border_color = Color(color, 0.6)
	nombre.text = Config.NOMBRES[i.tipo]
	equipo.text = Config.NOMBRES_EQUIPO[i.equipo].to_upper()
	equipo.add_theme_color_override("font_color", color)
	var maximo := maxi(Config.vida_de(i.tipo), i.vida)
	_barra.max_value = maximo
	_barra.value = i.vida
	var parte := float(i.vida) / maximo
	_relleno.bg_color = VERDE if parte > 0.5 else (NARANJO if parte > 0.25 else ROJO)
	vida.text = "%d / %d" % [i.vida, maximo]
	habilidad.text = Config.NOMBRES_HABILIDAD[i.tipo]
	estado.text = "juega el computador" if bot else estado_habilidad
	var efectos := Nuevas.efectos(i)   # veneno, pegado, encandilado
	if not efectos.is_empty():
		estado.text += " · " + ", ".join(efectos).to_lower()
	var apagada := bot or estado_habilidad == "usada"
	habilidad.modulate = Color(1, 1, 1, 0.5 if apagada else 1.0)
	_tecla.get_parent().modulate = Color(1, 1, 1, 0.4 if apagada else 1.0)


## Lo que dice la tarjeta, en una línea (para pruebas y registros).
func texto() -> String:
	return "%s %s %s %s %s" % [nombre.text, equipo.text, vida.text, habilidad.text, estado.text]


func _letra(l: Label, tam: int, color: Color) -> void:
	l.add_theme_font_size_override("font_size", tam)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_outline_color", Color.BLACK)
	l.add_theme_constant_override("outline_size", 3)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE


static func _legible(color: Color) -> Color:
	return color if color.get_luminance() > 0.25 else Color(0.68, 0.68, 0.74)
