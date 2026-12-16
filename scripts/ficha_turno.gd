extends PanelContainer
## Tarjeta del insecto que juega, abajo a la izquierda, en una fila: retrato chico, nombre con el
## color del jugador, barra de vida, barra de aliento (para correr con Shift) y la tecla Q a la derecha (se apaga al usar la habilidad).
## El nombre de la habilidad sale solo en los 2 primeros turnos de cada insecto, o cuando hay
## algo que decir (vuela, veneno, pegado...).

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
var _aliento := ProgressBar.new()     # cuánto puede correr todavía en este turno (Shift)
var aliento := Label.new()
var _marco_retrato := PanelContainer.new()
var _vista := SubViewport.new()
var _modelo: Node3D
var _tecla := Label.new()
var _estilo := Estilo.panel(9)
var _abajo := HBoxContainer.new()
var _turnos := {}   # insecto -> cuántas veces le ha tocado (para mostrar la habilidad los 2 primeros)


var _mostrado: Array = []     # lo último que se mostró (para no rearmar igual)

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_theme_stylebox_override("panel", _estilo)
	custom_minimum_size = Vector2(250, 0)
	var fila := HBoxContainer.new()
	fila.add_theme_constant_override("separation", 10)
	add_child(fila)

	# Retrato.
	_marco_retrato.add_theme_stylebox_override("panel", Estilo.tarjeta(Estilo.BORDE, Color(0.05, 0.07, 0.1)))
	fila.add_child(_marco_retrato)
	# La foto se saca al triple y se achica suave: así no se ve pixelada.
	var foto := TextureRect.new()
	foto.custom_minimum_size = Vector2(40, 40)
	foto.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	foto.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	foto.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_marco_retrato.add_child(foto)
	_marco_retrato.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_vista.size = Vector2i(120, 120)
	_vista.msaa_3d = Viewport.MSAA_4X
	_vista.render_target_update_mode = SubViewport.UPDATE_DISABLED   # se dibuja una vez por insecto
	foto.add_child(_vista)
	foto.texture = _vista.get_texture()

	# Datos.
	var datos := VBoxContainer.new()
	datos.add_theme_constant_override("separation", 3)
	datos.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	fila.add_child(datos)
	var arriba := HBoxContainer.new()
	arriba.add_theme_constant_override("separation", 8)
	datos.add_child(arriba)
	_letra(nombre, 17, Color.WHITE)
	arriba.add_child(nombre)
	_letra(equipo, 12, Color.WHITE)
	equipo.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	equipo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	arriba.add_child(equipo)
	_letra(vida, 13, Estilo.GRIS)
	vida.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	arriba.add_child(vida)

	_barra.show_percentage = false
	_barra.custom_minimum_size = Vector2(0, 8)
	var fondo := StyleBoxFlat.new()
	fondo.bg_color = Color(0.23, 0.27, 0.35)
	fondo.set_corner_radius_all(2)
	_relleno.set_corner_radius_all(2)
	_barra.add_theme_stylebox_override("background", fondo)
	_barra.add_theme_stylebox_override("fill", _relleno)
	datos.add_child(_barra)
	# El aliento, bajo la vida: más delgado, celeste, con su nombre y los segundos que quedan.
	var fila_aliento := HBoxContainer.new()
	fila_aliento.add_theme_constant_override("separation", 6)
	datos.add_child(fila_aliento)
	_aliento.show_percentage = false
	_aliento.custom_minimum_size = Vector2(0, 5)
	_aliento.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_aliento.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_aliento.max_value = Config.ALIENTO
	var fondo_aliento := StyleBoxFlat.new()
	fondo_aliento.bg_color = Color(0.23, 0.27, 0.35)
	fondo_aliento.set_corner_radius_all(2)
	var relleno_aliento := StyleBoxFlat.new()
	relleno_aliento.bg_color = Color(0.55, 0.9, 1.0)
	relleno_aliento.set_corner_radius_all(2)
	_aliento.add_theme_stylebox_override("background", fondo_aliento)
	_aliento.add_theme_stylebox_override("fill", relleno_aliento)
	_aliento.tooltip_text = "Aliento: lo que puede correr con Shift en este turno"
	fila_aliento.add_child(_aliento)
	_letra(aliento, 11, Color(0.55, 0.9, 1.0))
	aliento.custom_minimum_size = Vector2(78, 0)
	aliento.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	fila_aliento.add_child(aliento)

	_abajo.add_theme_constant_override("separation", 8)
	datos.add_child(_abajo)
	# La tecla Q, a la derecha de la fila: encendida si la habilidad se puede usar.
	var tecla := PanelContainer.new()
	tecla.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	tecla.tooltip_text = "Q: habilidad"
	var caja := Estilo.tarjeta(Estilo.AMARILLO, Estilo.ENCENDIDO)
	caja.set_content_margin_all(1)
	caja.content_margin_left = 7
	caja.content_margin_right = 7
	tecla.add_theme_stylebox_override("panel", caja)
	_letra(_tecla, 13, Estilo.AMARILLO)
	_tecla.text = "Q"
	tecla.add_child(_tecla)
	fila.add_child(tecla)
	_letra(habilidad, 13, Color.WHITE)
	_abajo.add_child(habilidad)
	_letra(estado, 12, Estilo.GRIS)
	estado.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	estado.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_abajo.add_child(estado)


## `estado_habilidad`: "disponible", "usada", "quedan 2.1 s"... Con `bot`, dice que juega el computador.
func mostrar(i: Insecto, estado_habilidad: String, bot: bool) -> void:
	# Se llama en cada cuadro: solo se rearma si cambió algo de lo que muestra.
	var ahora := [i, estado_habilidad, bot, i.vida, Nuevas.efectos(i), _turnos.get(i, 0), snappedf(i.aliento, 0.1)]
	if ahora == _mostrado:
		return
	_mostrado = ahora
	var color := Estilo.legible(Config.COLORES_EQUIPO[i.equipo])
	if i != insecto:
		insecto = i
		_turnos[i] = _turnos.get(i, 0) + 1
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
	_aliento.value = i.aliento
	aliento.text = "aliento %.1f s" % i.aliento
	habilidad.text = Config.NOMBRES_HABILIDAD[i.tipo]
	estado.text = "juega el computador" if bot else estado_habilidad
	var efectos := Nuevas.efectos(i)   # veneno, pegado, encandilado
	if not efectos.is_empty():
		estado.text += " · " + ", ".join(efectos).to_lower()
	# El nombre de la habilidad, los 2 primeros turnos de cada insecto; después solo si hay algo que decir.
	_abajo.visible = _turnos.get(i, 0) <= 2 or estado_habilidad.begins_with("quedan") or not efectos.is_empty()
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

