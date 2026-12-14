extends CenterContainer
## Pantalla del modo historia en el menú: los 6 capítulos con sus misiones, candados y estrellas.
## (La isla con los capítulos dibujados viene en la parte 2 del modo historia.)

signal jugar(id: String)
signal cerrar

const Config = preload("res://scripts/config.gd")
const Estilo = preload("res://scripts/estilo.gd")
const Sonidos = preload("res://scripts/sonidos.gd")
const Misiones = preload("res://scripts/misiones.gd")
const Historia = preload("res://scripts/historia.gd")
const Mision = preload("res://scripts/mision.gd")

var botones := {}   # "mision_1-1" -> Button, "volver_historia" -> Button


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var progreso := Historia.cargar()
	var fondo := PanelContainer.new()
	fondo.add_theme_stylebox_override("panel", Estilo.panel(26))
	fondo.custom_minimum_size.x = 720
	add_child(fondo)
	var columna := VBoxContainer.new()
	columna.add_theme_constant_override("separation", 10)
	fondo.add_child(columna)
	columna.add_child(Estilo.encabezado("Historia"))
	var titulo := Label.new()
	titulo.text = "La Gran Colonia"
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titulo.add_theme_font_size_override("font_size", 36)
	columna.add_child(titulo)
	var total := 0
	var maximo := 0
	for id: String in Misiones.orden():
		total += Historia.estrellas(progreso, id)
		maximo += 3
	var resumen := Label.new()
	resumen.text = "Una ola de hormigas iguales llegó a la isla. Junta a los insectos y recupérala, mapa por mapa.\n★ %d de %d" % [total, maximo]
	resumen.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	resumen.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	resumen.add_theme_font_size_override("font_size", 16)
	resumen.add_theme_color_override("font_color", Estilo.GRIS)
	columna.add_child(resumen)
	for capitulo: Dictionary in Misiones.CAPITULOS:
		columna.add_child(_capitulo(capitulo, progreso))
	var volver := Button.new()
	volver.text = "Volver"
	volver.add_theme_font_size_override("font_size", 22)
	volver.pressed.connect(Sonidos.tocar.bind("clic"))
	volver.pressed.connect(func() -> void: cerrar.emit())
	Estilo.boton(volver, "volver_historia")
	columna.add_child(volver)
	botones["volver_historia"] = volver


func _capitulo(capitulo: Dictionary, progreso: Dictionary) -> Control:
	var fila := HBoxContainer.new()
	fila.add_theme_constant_override("separation", 10)
	var nombre := Label.new()
	nombre.text = "%d · %s" % [capitulo.numero, capitulo.titulo]
	nombre.custom_minimum_size.x = 150
	nombre.add_theme_font_size_override("font_size", 19)
	fila.add_child(nombre)
	if capitulo.misiones.is_empty():
		nombre.add_theme_color_override("font_color", Estilo.APAGADO)
		var pronto := Label.new()
		pronto.text = "Pronto"
		pronto.add_theme_font_size_override("font_size", 16)
		pronto.add_theme_color_override("font_color", Estilo.APAGADO)
		fila.add_child(pronto)
		return fila
	for id: String in capitulo.misiones:
		var m := Misiones.mision(id)
		var b := Button.new()
		var abierta := Historia.abierta(progreso, id)
		var cuantas := Historia.estrellas(progreso, id)
		var estrellas := "★".repeat(cuantas) + "☆".repeat(3 - cuantas)
		b.text = "%s %s\n%s" % [id, m.titulo, estrellas if abierta else "Cerrada"]
		b.tooltip_text = Mision.texto_objetivo(m.objetivo) if abierta else "Gana la misión anterior para abrirla"
		b.custom_minimum_size = Vector2(170, 58)
		b.add_theme_font_size_override("font_size", 16)
		b.disabled = not abierta
		b.pressed.connect(Sonidos.tocar.bind("clic"))
		b.pressed.connect(func() -> void: jugar.emit(id))
		# La primera abierta sin ganar va en amarillo: es la que toca.
		Estilo.boton(b, "jugar" if abierta and not Historia.ganada(progreso, id) else "mision")
		fila.add_child(b)
		botones["mision_" + id] = b
	return fila
