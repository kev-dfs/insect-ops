extends Control
## La pantalla "Trofeos" del menú: cuántos llevas y una tarjeta por trofeo. Los ganados van en color
## con su fecha; los que faltan, en gris; los ocultos dicen "???" hasta ganarlos. Los que se juntan
## de a poco (mapas, insectos, bloques) muestran su avance.

signal cerrar

const Trofeos = preload("res://scripts/trofeos.gd")
const Estilo = preload("res://scripts/estilo.gd")
const Iconos = preload("res://scripts/iconos.gd")
const Sonidos = preload("res://scripts/sonidos.gd")

const HISTORIA_DESDE := 24   # los trofeos de la historia van desde el 25.º

var botones := {}
var tarjetas: Array[PanelContainer] = []


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var centro := CenterContainer.new()
	centro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(centro)
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", Estilo.panel(22))
	centro.add_child(panel)
	var columna := VBoxContainer.new()
	columna.add_theme_constant_override("separation", 10)
	panel.add_child(columna)
	var datos := Trofeos.cargar()
	var titulo := Label.new()
	titulo.text = "Trofeos"
	titulo.add_theme_font_size_override("font_size", 34)
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	columna.add_child(titulo)
	var total := Label.new()
	total.text = "%d de %d ganados" % [datos.ganados.size(), Trofeos.LISTA.size()]
	total.add_theme_color_override("font_color", Estilo.AMARILLO)
	total.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	columna.add_child(total)
	var barra := ProgressBar.new()
	barra.max_value = Trofeos.LISTA.size()
	barra.value = datos.ganados.size()
	barra.show_percentage = false
	barra.custom_minimum_size = Vector2(0, 8)
	var lleno := StyleBoxFlat.new()
	lleno.bg_color = Estilo.AMARILLO
	lleno.set_corner_radius_all(4)
	barra.add_theme_stylebox_override("fill", lleno)
	columna.add_child(barra)
	var desliza := ScrollContainer.new()
	desliza.custom_minimum_size = Vector2(1060, 470)
	desliza.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	columna.add_child(desliza)
	var lista := VBoxContainer.new()
	lista.add_theme_constant_override("separation", 8)
	lista.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	desliza.add_child(lista)
	for grupo in [["Partidas", 0, HISTORIA_DESDE], ["Historia", HISTORIA_DESDE, Trofeos.LISTA.size()]]:
		lista.add_child(Estilo.encabezado(grupo[0], 15))
		var grilla := GridContainer.new()
		grilla.columns = 3
		grilla.add_theme_constant_override("h_separation", 8)
		grilla.add_theme_constant_override("v_separation", 8)
		lista.add_child(grilla)
		for k in range(grupo[1], grupo[2]):
			grilla.add_child(_tarjeta(Trofeos.LISTA[k], datos))
	var volver := Button.new()
	volver.text = "Volver"
	volver.add_theme_font_size_override("font_size", 20)
	volver.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	Estilo.boton(volver, "volver_trofeos")
	volver.pressed.connect(Sonidos.tocar.bind("clic"))
	volver.pressed.connect(func() -> void: cerrar.emit())
	columna.add_child(volver)
	botones["volver_trofeos"] = volver


func _unhandled_input(evento: InputEvent) -> void:
	if evento is InputEventKey and evento.pressed and not evento.echo and evento.physical_keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		cerrar.emit()


func _tarjeta(t: Array, datos: Dictionary) -> PanelContainer:
	var ganado: bool = datos.ganados.has(t[0])
	var tapado: bool = t[4] and not ganado
	var tarjeta := PanelContainer.new()
	tarjeta.add_theme_stylebox_override("panel", Estilo.tarjeta(Estilo.AMARILLO if ganado else Estilo.BORDE))
	tarjeta.custom_minimum_size = Vector2(340, 74)
	tarjeta.name = t[0]
	var fila := HBoxContainer.new()
	fila.add_theme_constant_override("separation", 10)
	tarjeta.add_child(fila)
	var icono := TextureRect.new()
	icono.texture = Iconos.grande("candado" if tapado else t[3], 40)
	icono.custom_minimum_size = Vector2(44, 44)
	icono.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icono.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	if not ganado:
		icono.modulate = Color(0.45, 0.45, 0.5)
	fila.add_child(icono)
	var textos := VBoxContainer.new()
	textos.add_theme_constant_override("separation", 0)
	textos.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	fila.add_child(textos)
	textos.add_child(_texto("???" if tapado else t[1], 16, Color.WHITE if ganado else Color(0.75, 0.77, 0.82)))
	var como := _texto("Trofeo oculto: se descubre al ganarlo" if tapado else t[2], 12, Estilo.GRIS)
	como.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	como.custom_minimum_size.x = 260
	textos.add_child(como)
	if ganado:
		textos.add_child(_texto("✔ " + str(datos.ganados[t[0]]), 11, Estilo.AMARILLO))
	elif t[5] > 0 and not tapado:
		textos.add_child(_texto("%d / %d" % [mini(Trofeos.avance_de(t[0], datos), t[5]), t[5]], 11, Estilo.AMARILLO))
	tarjetas.append(tarjeta)
	return tarjeta


func _texto(contenido: String, tamano: int, color: Color) -> Label:
	var t := Label.new()
	t.text = contenido
	t.add_theme_font_size_override("font_size", tamano)
	t.add_theme_color_override("font_color", color)
	return t
