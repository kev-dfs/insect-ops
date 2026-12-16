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
const Armas = preload("res://scripts/armas.gd")

var botones := {}   # "mision_1-1", "jugar_mision", "mudas", "muda_2" (por tipo), "volver_historia" -> Button
var viendo_mudas := false
var elegida := ""   # la misión que se ve en detalle y se juega con el botón amarillo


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
	fondo.add_theme_stylebox_override("panel", Estilo.panel(18))
	fondo.custom_minimum_size.x = 720
	add_child(fondo)
	var columna := VBoxContainer.new()
	columna.add_theme_constant_override("separation", 4)
	fondo.add_child(columna)
	columna.add_child(Estilo.encabezado("Historia"))
	var titulo := Label.new()
	titulo.text = "La Gran Colonia"
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titulo.add_theme_font_size_override("font_size", 30)
	columna.add_child(titulo)
	var total := 0
	var maximo := 0
	for id: String in Misiones.orden():
		total += Historia.estrellas(progreso, id)
		maximo += 3
	var resumen := Label.new()
	resumen.text = "Una ola de hormigas iguales llegó a la isla: recupérala, mapa por mapa.   ★ %d de %d" % [total, maximo]
	resumen.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	resumen.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	resumen.add_theme_font_size_override("font_size", 15)
	resumen.add_theme_color_override("font_color", Estilo.GRIS)
	columna.add_child(resumen)
	var abajo := HBoxContainer.new()   # Mudas y Volver, uno al lado del otro
	abajo.add_theme_constant_override("separation", 10)
	if viendo_mudas:
		_mudas(columna, progreso)
	else:
		if elegida == "" or not Historia.abierta(progreso, elegida):
			elegida = _la_que_toca(progreso)
		for capitulo: Dictionary in Misiones.CAPITULOS:
			columna.add_child(_capitulo(capitulo, progreso))
		columna.add_child(_detalle(progreso))
		var jugar_b := Button.new()
		jugar_b.text = "Iniciar misión"
		jugar_b.add_theme_font_size_override("font_size", 22)
		jugar_b.pressed.connect(Sonidos.tocar.bind("clic"))
		jugar_b.pressed.connect(func() -> void: jugar.emit(elegida))
		Estilo.boton(jugar_b, "jugar")
		columna.add_child(jugar_b)
		botones["jugar_mision"] = jugar_b
		var libres := Historia.mudas_libres(progreso)
		var mudas := Button.new()
		mudas.text = "Mudas: +vida (%d para dar)" % libres if libres > 0 else "Mudas: +vida"
		mudas.add_theme_font_size_override("font_size", 20)
		mudas.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		mudas.pressed.connect(Sonidos.tocar.bind("clic"))
		mudas.pressed.connect(func() -> void:
			viendo_mudas = true
			_armar())
		Estilo.boton(mudas, "mision")
		if libres > 0:
			mudas.add_theme_color_override("font_color", Estilo.AMARILLO)   # hay algo para dar
		abajo.add_child(mudas)
		botones["mudas"] = mudas
	columna.add_child(abajo)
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
	volver.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	abajo.add_child(volver)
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
		b.custom_minimum_size = Vector2(186, 46)
		b.add_theme_font_size_override("font_size", 15)
		b.disabled = not abierta
		b.pressed.connect(Sonidos.tocar.bind("clic"))
		b.pressed.connect(func() -> void:
			elegida = id   # tocarla muestra su detalle; se juega con el botón amarillo
			_armar())
		if id == elegida:
			Estilo.elegido(b)
		else:
			Estilo.boton(b, "mision")
		fila.add_child(b)
		botones["mision_" + id] = b
	return fila


# La primera abierta sin ganar; si están todas ganadas, la última abierta.
func _la_que_toca(progreso: Dictionary) -> String:
	var ultima := "1-1"
	for id: String in Misiones.orden():
		if not Historia.abierta(progreso, id):
			break
		ultima = id
		if not Historia.ganada(progreso, id):
			return id
	return ultima


# El cuadro con lo que pide la misión elegida: a la izquierda el objetivo, tus insectos y las armas;
# a la derecha las 3 estrellas, una por línea.
func _detalle(progreso: Dictionary) -> Control:
	var m := Misiones.mision(elegida)
	var caja := PanelContainer.new()
	caja.add_theme_stylebox_override("panel", Estilo.tarjeta(Estilo.AMARILLO.darkened(0.3)))
	var filas := HBoxContainer.new()
	filas.add_theme_constant_override("separation", 24)
	caja.add_child(filas)
	var izquierda := VBoxContainer.new()
	izquierda.add_theme_constant_override("separation", 2)
	izquierda.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	filas.add_child(izquierda)
	var jefe: String = m.jefe.nombre if m.has("jefe") else ""
	izquierda.add_child(_linea("%s %s · %s" % [elegida, m.titulo, Config.NOMBRES_MAPA[m.mapa]], 19, Estilo.AMARILLO))
	izquierda.add_child(_dato("Objetivo", Mision.texto_objetivo(m.objetivo, jefe)))
	var tuyos: Array[String] = []
	for tipo: int in m.tuyos:
		tuyos.append(Config.NOMBRES[tipo])
	izquierda.add_child(_dato("Juegas con", ", ".join(tuyos)))
	var armas: Array[String] = []
	var usos := Historia.usos(elegida)
	for a: int in m.armas:
		armas.append(Armas.NOMBRES[a] + (" (sin límite)" if usos[a] < 0 else " ×%d" % usos[a]))
	izquierda.add_child(_dato("Armas", ", ".join(armas) if not armas.is_empty() else "solo sus ataques"))
	var derecha := VBoxContainer.new()
	derecha.add_theme_constant_override("separation", 2)
	derecha.custom_minimum_size.x = 250
	filas.add_child(derecha)
	var cuantas := Historia.estrellas(progreso, elegida)
	derecha.add_child(_linea("Estrellas (tienes %d de 3)" % cuantas, 15, Estilo.GRIS))
	var desafios: Array[String] = ["Ganar la misión"]
	for d: Dictionary in m.estrellas:
		desafios.append(Mision.texto_desafio_de(m, d))
	for k in desafios.size():
		var l := _linea(("★  " if k < cuantas else "☆  ") + desafios[k], 16, Color.WHITE)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		derecha.add_child(l)
	return caja


func _linea(texto: String, tam: int, color: Color) -> Label:
	var l := Label.new()
	l.text = texto
	l.add_theme_font_size_override("font_size", tam)
	l.add_theme_color_override("font_color", color)
	return l


# "Objetivo: ..." con el nombre en gris y el dato en blanco.
func _dato(nombre: String, valor: String) -> RichTextLabel:
	var r := RichTextLabel.new()
	r.bbcode_enabled = true
	r.fit_content = true
	r.scroll_active = false
	r.add_theme_font_size_override("normal_font_size", 16)
	r.text = "[color=#9aa4b8]%s:[/color] %s" % [nombre, valor]
	return r


# Las mudas: qué son y a quién dárselas. Se ven los 8 insectos; los que todavía no se suman a tu
# equipo dicen en qué misión llegan.
func _mudas(columna: VBoxContainer, progreso: Dictionary) -> void:
	var libres := Historia.mudas_libres(progreso)
	var que := _linea("¿Qué es una muda?", 20, Estilo.AMARILLO)
	que.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	columna.add_child(que)
	var explica := Label.new()
	explica.text = ("Los insectos crecen cambiando su caparazón. Cada %d estrellas que ganas en la historia te dan una muda, " \
		+ "y cada muda le da +%d de vida a un insecto (hasta %d mudas por insecto).\n" \
		+ "Cada misión dice con qué insectos se juega: si uno tiene mudas, parte con más vida. Solo vale en la historia.") \
		% [Historia.ESTRELLAS_POR_MUDA, Historia.VIDA_POR_MUDA, Historia.MUDAS_POR_INSECTO]
	explica.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	explica.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	explica.add_theme_font_size_override("font_size", 16)
	explica.add_theme_color_override("font_color", Estilo.GRIS_LEGIBLE)
	columna.add_child(explica)
	var cuantas := _linea("Mudas para dar: %d" % libres if libres > 0 else "No tienes mudas para dar: gana más estrellas", 18,
		Estilo.AMARILLO if libres > 0 else Estilo.GRIS)
	cuantas.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	columna.add_child(cuantas)
	var ganados := Historia.insectos_ganados(progreso)
	var grilla := GridContainer.new()
	grilla.columns = 2
	grilla.add_theme_constant_override("h_separation", 10)
	grilla.add_theme_constant_override("v_separation", 8)
	columna.add_child(grilla)
	for t: int in Config.NOMBRES.size():
		var tarjeta := PanelContainer.new()
		tarjeta.add_theme_stylebox_override("panel", Estilo.tarjeta())
		tarjeta.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var fila := HBoxContainer.new()
		fila.add_theme_constant_override("separation", 10)
		tarjeta.add_child(fila)
		var textos := VBoxContainer.new()
		textos.add_theme_constant_override("separation", 0)
		textos.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		fila.add_child(textos)
		var esta := t in ganados
		var tiene := Historia.mudas(progreso, t)
		textos.add_child(_linea(Config.NOMBRES[t], 18, Color.WHITE if esta else Estilo.APAGADO))
		if esta:
			textos.add_child(_linea("Vida %d   %s" % [Config.VIDA[t] + tiene * Historia.VIDA_POR_MUDA,
				"●".repeat(tiene) + "○".repeat(Historia.MUDAS_POR_INSECTO - tiene)], 15, Estilo.GRIS))
			var dar := Button.new()
			dar.text = "+%d vida" % Historia.VIDA_POR_MUDA if tiene < Historia.MUDAS_POR_INSECTO else "Al máximo"
			dar.disabled = libres <= 0 or tiene >= Historia.MUDAS_POR_INSECTO
			dar.custom_minimum_size.x = 110
			dar.add_theme_font_size_override("font_size", 16)
			dar.pressed.connect(Sonidos.tocar.bind("clic"))
			dar.pressed.connect(func() -> void:
				Historia.dar_muda(t)
				_armar())
			if dar.disabled:
				Estilo.boton(dar, "mision")
			else:
				Estilo.principal(dar)
			fila.add_child(dar)
			botones["muda_%d" % t] = dar
		else:
			textos.add_child(_linea("Se suma en la misión %s" % _llega_en(t), 15, Estilo.APAGADO))
		grilla.add_child(tarjeta)


# La primera misión en la que juega ese insecto de tu lado.
func _llega_en(tipo: int) -> String:
	for id: String in Misiones.orden():
		if tipo in Misiones.mision(id).tuyos:
			return id
	return "—"
