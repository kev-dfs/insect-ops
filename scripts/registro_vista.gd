extends CanvasLayer
## Muestra el registro de dos formas:
## - Avisos breves arriba a la izquierda: solo daño, bajas, estallidos y agua,
##   como filas cortas con íconos, de a lo más 4, que se desvanecen.
## - Con H, una ventana con todo, agrupado por turno, con un resumen por
##   jugador y filtros.

signal cerrada

const Registro = preload("res://scripts/registro.gd")
const Insecto = preload("res://scripts/insecto.gd")
const Config = preload("res://scripts/config.gd")
const Sonidos = preload("res://scripts/sonidos.gd")
const Estilo = preload("res://scripts/estilo.gd")
const Iconos = preload("res://scripts/iconos.gd")

const AVISOS := 4                     # filas a la vez
const DURA := 6.0                     # segundos que se ve cada aviso
const ROJO_DANO := Color(1.0, 0.45, 0.4)
const GRIS := Color(0.6, 0.64, 0.7)

var registro: Registro
var jugadores := 2                    # lo fija el juego
var arriba := 12.0                    # dónde parten los avisos (bajan si se ve la ayuda)
var boton_cerrar := Button.new()
var filtro := "todo"                  # "todo", "dano", "bajas" o "j0", "j1"...
var _avisos := VBoxContainer.new()
var _vistas := 0                      # líneas del registro ya revisadas para avisos
var _ventana := CenterContainer.new()
var _filtros := HBoxContainer.new()
var _resumen := GridContainer.new()
var _lista := VBoxContainer.new()
var _desplazar := ScrollContainer.new()
var _mostradas := -1


func _init(r: Registro) -> void:
	registro = r
	layer = 3
	process_mode = Node.PROCESS_MODE_ALWAYS   # se lee con el juego en pausa


func _ready() -> void:
	_avisos.position = Vector2(12, arriba)
	_avisos.add_theme_constant_override("separation", 4)
	_avisos.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_avisos)
	_armar_ventana()


func abierta() -> bool:
	return _ventana.visible


func abrir() -> void:
	_ventana.visible = true
	_avisos.visible = false
	_armar_filtros()
	_mostradas = -1


func cerrar() -> void:
	_ventana.visible = false
	_avisos.visible = true
	_mostradas = -1
	cerrada.emit()


func elegir_filtro(cual: String) -> void:
	filtro = cual
	_mostradas = -1
	_armar_filtros()


func _process(delta: float) -> void:
	_avisos.position.y = arriba
	if registro.lineas.size() < _vistas:   # partida nueva
		_vistas = 0
		for n in _avisos.get_children():
			n.queue_free()
	while _vistas < registro.lineas.size():
		var linea: Dictionary = registro.lineas[_vistas]
		_vistas += 1
		if linea.tipo in Registro.IMPORTANTES:
			_agregar_aviso(linea)
	for fila: Control in _avisos.get_children():
		var edad: float = fila.get_meta("edad", 0.0) + delta
		fila.set_meta("edad", edad)
		fila.modulate.a = clampf((DURA - edad) / 0.8, 0.0, 1.0)
		if edad > DURA:
			fila.queue_free()
	if abierta() and registro.lineas.size() != _mostradas:
		_mostradas = registro.lineas.size()
		_llenar_ventana()


func _input(evento: InputEvent) -> void:
	if abierta() and evento is InputEventKey and evento.pressed and not evento.echo \
			and evento.physical_keycode in [KEY_H, KEY_ESCAPE]:
		get_viewport().set_input_as_handled()
		cerrar()


# --- Avisos breves ---

func _agregar_aviso(linea: Dictionary) -> void:
	var fila := _fila_aviso(linea)
	fila.set_meta("edad", 0.0)
	_avisos.add_child(fila)
	var sobran := _avisos.get_child_count() - AVISOS
	for k in sobran:
		var vieja := _avisos.get_child(k)
		_avisos.remove_child(vieja)
		vieja.queue_free()


## Una fila: [autor] [ícono] [víctima]  −25, o [ícono] texto para lo demás.
func _fila_aviso(linea: Dictionary) -> PanelContainer:
	var es_baja: bool = linea.tipo == Registro.BAJA
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _caja(Color(0.35, 0.06, 0.05, 0.82) if es_baja
		else Color(0.05, 0.07, 0.1, 0.72), 6))
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var fila := HBoxContainer.new()
	fila.add_theme_constant_override("separation", 8)
	panel.add_child(fila)
	var autor: Insecto = linea.get("autor")
	var victima: Insecto = linea.get("victima")
	match linea.tipo:
		Registro.DANO:
			if autor != null and autor != victima:
				fila.add_child(_nombre(autor, 17))
			fila.add_child(_icono(Iconos.DE_CAUSA.get(linea.causa, "explosion"), 26))
			fila.add_child(_nombre(victima, 17))
			fila.add_child(_texto("−%d" % linea.cuanto, 18, ROJO_DANO))
		Registro.BAJA:
			fila.add_child(_icono("gota" if linea.como == "agua" else "calavera", 26))
			fila.add_child(_nombre(victima, 17))
			fila.add_child(_texto("se ahogó" if linea.como == "agua" else "quedó fuera", 17, Color(1.0, 0.8, 0.78)))
		Registro.AGUA:
			fila.add_child(_icono("ola", 26))
			fila.add_child(_texto(Registro._sin_colores(linea.texto), 17, Color(0.7, 0.85, 1.0)))
		_:
			fila.add_child(_icono(Iconos.DE_CAUSA.get(linea.get("causa", ""), "explosion"), 26))
			fila.add_child(_texto(Registro._sin_colores(linea.texto), 17, Color(1.0, 0.85, 0.5)))
	return panel


# --- Ventana completa ---

func _armar_ventana() -> void:
	add_child(_ventana)
	_ventana.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var fondo := PanelContainer.new()
	fondo.add_theme_stylebox_override("panel", _caja(Color(0.05, 0.07, 0.1, 0.95), 20))
	_ventana.add_child(fondo)
	var columna := VBoxContainer.new()
	columna.add_theme_constant_override("separation", 10)
	fondo.add_child(columna)
	var titulo := Label.new()
	titulo.text = "HISTORIAL"
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titulo.add_theme_font_size_override("font_size", 30)
	columna.add_child(titulo)
	_filtros.add_theme_constant_override("separation", 6)
	_filtros.alignment = BoxContainer.ALIGNMENT_CENTER
	columna.add_child(_filtros)
	_resumen.columns = 4
	_resumen.add_theme_constant_override("h_separation", 8)
	_resumen.add_theme_constant_override("v_separation", 6)
	columna.add_child(_resumen)
	_desplazar.custom_minimum_size = Vector2(820, 420)
	_desplazar.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_lista.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lista.add_theme_constant_override("separation", 10)
	_desplazar.add_child(_lista)
	columna.add_child(_desplazar)
	boton_cerrar.text = "Cerrar (H)"
	boton_cerrar.add_theme_font_size_override("font_size", 22)
	boton_cerrar.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	boton_cerrar.pressed.connect(Sonidos.tocar.bind("clic"))
	boton_cerrar.pressed.connect(cerrar)
	Estilo.boton(boton_cerrar, "cerrar_historial")
	columna.add_child(boton_cerrar)
	_ventana.visible = false


func _armar_filtros() -> void:
	_vaciar(_filtros)
	var opciones := [["todo", "Todo"], ["dano", "Daño"], ["bajas", "Bajas"]]
	for k in jugadores:
		opciones.append(["j%d" % k, Config.NOMBRES_EQUIPO[k]])
	for o in opciones:
		var b := Button.new()
		b.text = o[1]
		b.toggle_mode = true
		b.button_pressed = o[0] == filtro
		b.focus_mode = Control.FOCUS_NONE
		b.add_theme_font_size_override("font_size", 16)
		Estilo.boton(b, "filtro")
		if o[0] == filtro:
			b.add_theme_stylebox_override("normal", _caja(Color(0.3, 0.24, 0.05, 0.95), 6, Estilo.AMARILLO))
			b.add_theme_stylebox_override("hover", _caja(Color(0.36, 0.29, 0.07, 0.95), 6, Estilo.AMARILLO))
		if o[0].begins_with("j"):
			b.add_theme_color_override("font_color", Registro.color_de(int(o[0].substr(1))))
		b.pressed.connect(func() -> void:
			Sonidos.tocar("clic")
			elegir_filtro(o[0]))
		_filtros.add_child(b)


func _llenar_ventana() -> void:
	# Resumen por jugador.
	_vaciar(_resumen)
	var resumen := registro.resumen(jugadores)
	for k in jugadores:
		var caja := PanelContainer.new()
		caja.add_theme_stylebox_override("panel", _caja(Color(0.1, 0.12, 0.17, 0.9), 6))
		var fila := HBoxContainer.new()
		fila.add_theme_constant_override("separation", 6)
		caja.add_child(fila)
		fila.add_child(_texto(Config.NOMBRES_EQUIPO[k], 15, Registro.color_de(k)))
		fila.add_child(_texto("hizo %d · recibió %d · %s" % [resumen[k].hecho, resumen[k].recibido,
			"1 baja" if resumen[k].bajas == 1 else "%d bajas" % resumen[k].bajas], 15, Color(0.85, 0.87, 0.9)))
		_resumen.add_child(caja)
	# Lo que pasó, por turno.
	_vaciar(_lista)
	var grupo: VBoxContainer = null
	var hay_algo := false
	for linea in registro.lineas:
		if linea.tipo == Registro.TURNO:
			_soltar_vacio(grupo)
			grupo = _nuevo_turno(linea)
			continue
		if not _pasa_filtro(linea):
			continue
		if grupo == null:
			grupo = _nuevo_turno({"segundos": linea.segundos})
		if not grupo.is_inside_tree():
			_lista.add_child(grupo.get_parent())
		grupo.add_child(_fila_completa(linea))
		hay_algo = true
	_soltar_vacio(grupo)
	if not hay_algo:
		_lista.add_child(_texto("Nada con este filtro todavía.", 16, GRIS))
	await get_tree().process_frame
	_desplazar.scroll_vertical = int(_desplazar.get_v_scroll_bar().max_value)   # lo más reciente


# Un turno que no quedó en la lista (nada pasó el filtro) se libera.
func _soltar_vacio(grupo: VBoxContainer) -> void:
	if grupo != null and not grupo.get_parent().is_inside_tree():
		grupo.get_parent().free()


func _pasa_filtro(linea: Dictionary) -> bool:
	match filtro:
		"todo": return true
		"dano": return linea.tipo == Registro.DANO
		"bajas": return linea.tipo == Registro.BAJA
	return Registro.de_jugador(linea, int(filtro.substr(1)))


# Un bloque por turno: barra del color del jugador y encabezado. Se agrega a la
# lista recién cuando tiene algo que mostrar.
func _nuevo_turno(linea: Dictionary) -> VBoxContainer:
	var bloque := HBoxContainer.new()
	bloque.add_theme_constant_override("separation", 10)
	var barra := ColorRect.new()
	barra.custom_minimum_size = Vector2(4, 0)
	var autor: Insecto = linea.get("autor")
	barra.color = Registro.color_de(autor.equipo) if autor != null else GRIS
	bloque.add_child(barra)
	var grupo := VBoxContainer.new()
	grupo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grupo.add_theme_constant_override("separation", 3)
	bloque.add_child(grupo)
	var encabezado := HBoxContainer.new()
	encabezado.add_child(_texto(Registro.hora(linea.segundos), 15, GRIS))
	if autor != null:
		encabezado.add_child(_texto("  Turno de ", 16, Color.WHITE))
		encabezado.add_child(_texto("%s (%s)" % [registro.corto(autor), Config.NOMBRES_EQUIPO[autor.equipo]], 16,
			Registro.color_de(autor.equipo)))
	else:
		encabezado.add_child(_texto("  Inicio", 16, Color.WHITE))
	grupo.add_child(encabezado)
	return grupo


func _fila_completa(linea: Dictionary) -> HBoxContainer:
	var fila := HBoxContainer.new()
	fila.add_theme_constant_override("separation", 8)
	var icono := "fallo"
	match linea.tipo:
		Registro.DANO, Registro.EXPLOSION, Registro.OTRO, Registro.FALLO:
			icono = Iconos.DE_CAUSA.get(linea.get("causa", ""), "explosion" if linea.tipo == Registro.EXPLOSION else "fallo")
		Registro.BAJA: icono = "gota" if linea.como == "agua" else "calavera"
		Registro.AGUA: icono = "ola"
		Registro.HABILIDAD: icono = "habilidad"
	fila.add_child(_texto(Registro.hora(linea.segundos), 13, GRIS))
	fila.add_child(_icono(icono, 22))
	var texto := RichTextLabel.new()
	texto.bbcode_enabled = true
	texto.fit_content = true
	texto.scroll_active = false
	texto.autowrap_mode = TextServer.AUTOWRAP_OFF
	texto.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	texto.add_theme_font_size_override("normal_font_size", 16)
	texto.text = linea.texto if linea.tipo != Registro.FALLO else "[color=#9aa4b8]%s[/color]" % Registro._sin_colores(linea.texto)
	fila.add_child(texto)
	if linea.tipo == Registro.DANO:
		fila.add_child(_texto("−%d" % linea.cuanto, 17, ROJO_DANO))
	return fila


# --- Piezas ---

func _vaciar(caja: Node) -> void:
	for n in caja.get_children():
		caja.remove_child(n)
		n.queue_free()


func _nombre(i: Insecto, tam: int) -> Label:
	return _texto(registro.corto(i), tam, Registro.color_de(i.equipo))


func _texto(t: String, tam: int, color: Color) -> Label:
	var l := Label.new()
	l.text = t
	l.add_theme_font_size_override("font_size", tam)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_outline_color", Color.BLACK)
	l.add_theme_constant_override("outline_size", 4)
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


func _icono(nombre: String, tam: int) -> TextureRect:
	return Iconos.poner(TextureRect.new(), nombre, tam)


func _caja(color: Color, margen: int, borde := Color(0, 0, 0, 0)) -> StyleBoxFlat:
	var estilo := StyleBoxFlat.new()
	estilo.bg_color = color
	estilo.set_corner_radius_all(8)
	estilo.set_content_margin_all(margen)
	if borde.a > 0.0:
		estilo.border_color = borde
		estilo.set_border_width_all(2)
	return estilo
