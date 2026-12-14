extends CenterContainer
## Pantalla del modo historia en el menú: los 6 capítulos con sus misiones, candados y estrellas,
## y la ventana de mudas (cada 3 estrellas, +10 de vida para un insecto, solo en la historia).

signal jugar(id: String)
signal cerrar

const Config = preload("res://scripts/config.gd")
const Estilo = preload("res://scripts/estilo.gd")
const Sonidos = preload("res://scripts/sonidos.gd")
const Misiones = preload("res://scripts/misiones.gd")
const Historia = preload("res://scripts/historia.gd")
const Mision = preload("res://scripts/mision.gd")

var botones := {}   # "mision_1-1", "mudas", "muda_2" (por tipo), "volver_historia" -> Button
var viendo_mudas := false


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_armar()


func _armar() -> void:
	for hijo in get_children():
		remove_child(hijo)
		hijo.queue_free()
	botones.clear()
	var progreso := Historia.cargar()
	var fondo := PanelContainer.new()
	fondo.add_theme_stylebox_override("panel", Estilo.panel(26))
	fondo.custom_minimum_size.x = 720
	add_child(fondo)
	var columna := VBoxContainer.new()
	columna.add_theme_constant_override("separation", 8)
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
	if viendo_mudas:
		_mudas(columna, progreso)
	else:
		for capitulo: Dictionary in Misiones.CAPITULOS:
			columna.add_child(_capitulo(capitulo, progreso))
		var libres := Historia.mudas_libres(progreso)
		var mudas := Button.new()
		mudas.text = "Mudas (%d para dar)" % libres if libres > 0 else "Mudas"
		mudas.add_theme_font_size_override("font_size", 20)
		mudas.pressed.connect(Sonidos.tocar.bind("clic"))
		mudas.pressed.connect(func() -> void:
			viendo_mudas = true
			_armar())
		Estilo.boton(mudas, "jugar" if libres > 0 else "mision")
		columna.add_child(mudas)
		botones["mudas"] = mudas
	var volver := Button.new()
	volver.text = "Volver"
	volver.add_theme_font_size_override("font_size", 22)
	volver.pressed.connect(Sonidos.tocar.bind("clic"))
	volver.pressed.connect(func() -> void:
		if viendo_mudas:
			viendo_mudas = false
			_armar()
		else:
			cerrar.emit())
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
		var jefe: String = m.jefe.nombre if m.has("jefe") else ""
		b.tooltip_text = Mision.texto_objetivo(m.objetivo, jefe) if abierta else "Gana la misión anterior para abrirla"
		b.custom_minimum_size = Vector2(186, 54)
		b.add_theme_font_size_override("font_size", 16)
		b.disabled = not abierta
		b.pressed.connect(Sonidos.tocar.bind("clic"))
		b.pressed.connect(func() -> void: jugar.emit(id))
		# La primera abierta sin ganar va en amarillo: es la que toca.
		Estilo.boton(b, "jugar" if abierta and not Historia.ganada(progreso, id) else "mision")
		fila.add_child(b)
		botones["mision_" + id] = b
	return fila


# Los insectos que ya se sumaron, con sus mudas y un botón para darles una más.
func _mudas(columna: VBoxContainer, progreso: Dictionary) -> void:
	var libres := Historia.mudas_libres(progreso)
	var explica := Label.new()
	explica.text = "Los insectos crecen mudando su caparazón. Cada %d estrellas ganas una muda: +%d de vida para un insecto (hasta %d cada uno). Solo vale en la historia.\nMudas para dar: %d" \
		% [Historia.ESTRELLAS_POR_MUDA, Historia.VIDA_POR_MUDA, Historia.MUDAS_POR_INSECTO, libres]
	explica.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	explica.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	explica.add_theme_font_size_override("font_size", 16)
	columna.add_child(explica)
	var tipos := Historia.insectos_ganados(progreso)
	if tipos.is_empty():
		var nada := Label.new()
		nada.text = "Gana la primera misión para sumar insectos."
		nada.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		nada.add_theme_color_override("font_color", Estilo.GRIS)
		columna.add_child(nada)
		return
	var grilla := GridContainer.new()
	grilla.columns = 2
	grilla.add_theme_constant_override("h_separation", 24)
	grilla.add_theme_constant_override("v_separation", 6)
	columna.add_child(grilla)
	for t: int in tipos:
		var fila := HBoxContainer.new()
		fila.add_theme_constant_override("separation", 8)
		var nombre := Label.new()
		var tiene := Historia.mudas(progreso, t)
		nombre.text = "%s  %s  vida %d" % [Config.NOMBRES[t], "●".repeat(tiene) + "○".repeat(Historia.MUDAS_POR_INSECTO - tiene),
			Config.VIDA[t] + tiene * Historia.VIDA_POR_MUDA]
		nombre.custom_minimum_size.x = 230
		nombre.add_theme_font_size_override("font_size", 17)
		fila.add_child(nombre)
		var dar := Button.new()
		dar.text = "+ Muda"
		dar.disabled = libres <= 0 or tiene >= Historia.MUDAS_POR_INSECTO
		dar.add_theme_font_size_override("font_size", 16)
		dar.pressed.connect(Sonidos.tocar.bind("clic"))
		dar.pressed.connect(func() -> void:
			Historia.dar_muda(t)
			_armar())
		fila.add_child(dar)
		botones["muda_%d" % t] = dar
		grilla.add_child(fila)
