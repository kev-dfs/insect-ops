extends Control
## La pantalla de la Sala en línea: las reglas (las cambia el anfitrión), una columna por persona con
## su equipo, el catálogo de insectos para elegir el tuyo y los botones Listo / Empezar.
## Todo lo que se toca se pide a la red (red.pedir_sala); se vuelve a dibujar cuando llega la sala nueva.

signal volver
signal empezar   # el anfitrión apretó "¡Empezar!" con todos listos

const Config = preload("res://scripts/config.gd")
const Estilo = preload("res://scripts/estilo.gd")
const Retrato = preload("res://scripts/retrato.gd")
const Sonidos = preload("res://scripts/sonidos.gd")
const SalaRed = preload("res://scripts/sala_red.gd")
const Armas = preload("res://scripts/armas.gd")
const Iconos = preload("res://scripts/iconos.gd")

const FICHA := Vector2(104, 128)

var red: Node
var anfitrion := false
var direcciones := ""          # lo que se le dicta a un amigo (solo el anfitrión)
var botones := {}              # nombre -> Button (pruebas)
var aviso: Label               # "Conectando…", las direcciones o lo que falló
var problema := ""             # si algo falló ("No se pudo conectar…"), se muestra en vez de la Sala
var _caja: VBoxContainer
var _estudio := Node.new()     # donde se sacan las fotos de los insectos
var _fotos := {}
var _ventana_reglas: Control   # "Reglas de la partida" (solo el anfitrión); se rehace con cada sala nueva


func _init(la_red: Node, es_anfitrion: bool, texto_direcciones := "") -> void:
	red = la_red
	anfitrion = es_anfitrion
	direcciones = texto_direcciones
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func _ready() -> void:
	add_child(_estudio)
	var centro := CenterContainer.new()
	centro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(centro)
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", Estilo.panel(22))
	centro.add_child(panel)
	_caja = VBoxContainer.new()
	_caja.add_theme_constant_override("separation", 10)
	_caja.custom_minimum_size.x = 900
	panel.add_child(_caja)
	red.sala_cambio.connect(func(_s: Dictionary) -> void:
		dibujar()
		if _ventana_reglas != null:
			_abrir_reglas())
	dibujar()


func _unhandled_input(evento: InputEvent) -> void:
	if evento is InputEventKey and evento.pressed and not evento.echo and evento.physical_keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		volver.emit()


## Vuelve a armar todo con la sala que hay ahora.
func dibujar() -> void:
	for hijo in _caja.get_children():
		_caja.remove_child(hijo)
		hijo.queue_free()
	botones.clear()
	_caja.add_child(_texto("Sala en línea", 34, Color.WHITE))
	aviso = _texto("", 15, Estilo.GRIS)
	aviso.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_caja.add_child(aviso)
	var sala: Dictionary = red.sala
	if problema != "":
		aviso.text = problema
		aviso.add_theme_color_override("font_color", Color(1.0, 0.55, 0.45))
		aviso.add_theme_font_size_override("font_size", 20)
		_pie({})
		return
	if sala.is_empty() or red.multiplayer.multiplayer_peer == null or not red.nombres.has(red.mi_id()):
		aviso.text = "Conectando…"
		_pie({})
		return
	if anfitrion:
		aviso.text = direcciones
	_caja.add_child(_reglas(sala))
	_caja.add_child(_fila_reglas(sala))
	_caja.add_child(_votacion(sala))
	_caja.add_child(_separador())
	_caja.add_child(_jugadores(sala))
	_caja.add_child(_separador())
	var mios: Array = sala.elecciones.get(red.mi_id(), [])
	var listo: bool = sala.listos.get(red.mi_id(), false)
	var pista := "Listo: espera a los demás" if listo else \
		("Elige tus %d insectos: toca uno para agregarlo" % sala.insectos if mios.size() < sala.insectos
		else "Tu equipo está completo: aprieta ¡Listo!")
	_caja.add_child(_texto(pista, 15, Estilo.AMARILLO if not listo else Estilo.GRIS))
	_caja.add_child(_catalogo(mios.size() >= sala.insectos or listo))
	_pie(sala)


# El mapa se vota: un botón por mapa con sus votos y los puntos de color de quienes lo votaron
# (bots incluidos). El tuyo queda marcado; si empatan, sale uno de los empatados al azar.
func _votacion(sala: Dictionary) -> Control:
	var columna := VBoxContainer.new()
	columna.add_theme_constant_override("separation", 4)
	var votos := SalaRed.conteo(sala, red.nombres)
	var mas: int = votos.max()
	var lideres: Array = range(votos.size()).filter(func(k: int) -> bool: return votos[k] == mas and mas > 0)
	var titulo := "Vota el mapa (toca uno)"
	if mas > 0:
		titulo += " · va ganando " + " o ".join(lideres.map(func(k: int) -> String: return Config.NOMBRES_MAPA[k]))
	columna.add_child(_texto(titulo, 14, Estilo.GRIS))
	var fila := HBoxContainer.new()
	fila.alignment = BoxContainer.ALIGNMENT_CENTER
	fila.add_theme_constant_override("separation", 6)
	columna.add_child(fila)
	var mio: int = sala.get("votos", {}).get(red.mi_id(), -1)
	var quienes := _quienes_votaron(sala)
	for k in Config.NOMBRES_MAPA.size():
		var b := _boton("votar%d" % k, "%s  %d" % [Config.NOMBRES_MAPA[k], votos[k]],
			func() -> void: red.pedir_sala({"que": "votar", "mapa": k}), 14)
		Estilo.ficha(b, k == mio)
		b.tooltip_text = ", ".join(quienes[k]) if not quienes[k].is_empty() else "Sin votos"
		if k in lideres:
			b.add_theme_color_override("font_color", Estilo.AMARILLO)
		fila.add_child(b)
	return columna


# Por mapa, los nombres de quienes lo votaron (para el texto al pasar el mouse).
func _quienes_votaron(sala: Dictionary) -> Array:
	var quienes: Array = []
	for k in Config.NOMBRES_MAPA.size():
		quienes.append([])
	var personas := SalaRed.personas(red.nombres)
	for n in personas.size():
		var voto: int = sala.get("votos", {}).get(personas[n], -1)
		if voto >= 0:
			quienes[voto].append(red.nombres[personas[n]])
	var de_bots: Array = sala.get("votos_bots", [])
	for n in mini(SalaRed.bots(sala, red.nombres), de_bots.size()):
		quienes[de_bots[n]].append("Bot (%s)" % Config.PALETA_NOMBRES[personas.size() + n])
	return quienes


# Insectos por jugador, bots y su nivel. Solo el anfitrión los cambia (el mapa se vota).
func _reglas(sala: Dictionary) -> Control:
	var fila := HBoxContainer.new()
	fila.alignment = BoxContainer.ALIGNMENT_CENTER
	fila.add_theme_constant_override("separation", 18)
	var datos := [
		["insectos", "Insectos", str(sala.insectos)],
		["bots", "Bots", str(SalaRed.bots(sala, red.nombres))],
		["nivel", "Nivel bots", Config.NIVELES[sala.nivel]],
	]
	var tope := {"insectos": [1, 4], "mapa": [0, Config.NOMBRES_MAPA.size() - 1], "bots": [0, SalaRed.BOTS_MAXIMO],
		"nivel": [0, Config.NIVELES.size() - 1]}
	for d in datos:
		var caja := HBoxContainer.new()
		caja.add_theme_constant_override("separation", 4)
		fila.add_child(caja)
		caja.add_child(_texto(d[1] + ":", 15, Estilo.GRIS))
		if anfitrion:
			var valor: int = sala[d[0]]
			caja.add_child(_flecha("menos_" + d[0], "‹", d[0], wrapi(valor - 1, tope[d[0]][0], tope[d[0]][1] + 1)))
			caja.add_child(_texto(d[2], 17, Color.WHITE))
			caja.add_child(_flecha("mas_" + d[0], "›", d[0], wrapi(valor + 1, tope[d[0]][0], tope[d[0]][1] + 1)))
		else:
			caja.add_child(_texto(d[2], 17, Color.WHITE))
	return fila


# Las reglas de la partida en una línea; el anfitrión además tiene el botón para cambiarlas.
func _fila_reglas(sala: Dictionary) -> Control:
	var fila := HBoxContainer.new()
	fila.alignment = BoxContainer.ALIGNMENT_CENTER
	fila.add_theme_constant_override("separation", 12)
	if SalaRed.reglas_validas(sala.get("reglas")):
		fila.add_child(_texto(SalaRed.resumen_reglas(sala.reglas), 14, Estilo.GRIS))
	if anfitrion:
		var b := _boton("reglas", "Reglas de la partida…", _abrir_reglas, 15)
		b.custom_minimum_size = Vector2(0, 30)
		fila.add_child(b)
	return fila


## La ventana del anfitrión: armas y munición, vida, segundos, cómo termina y TNT escondida.
## Cada cambio se pide a la red como el resto de la sala.
func _abrir_reglas() -> void:
	if _ventana_reglas != null:
		_ventana_reglas.queue_free()
	var r: Dictionary = red.sala.get("reglas", {})
	if not SalaRed.reglas_validas(r):
		return
	var fondo := ColorRect.new()
	fondo.color = Color(0, 0, 0, 0.6)
	fondo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fondo.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(fondo)
	_ventana_reglas = fondo
	var centro := CenterContainer.new()
	centro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fondo.add_child(centro)
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", Estilo.panel(20))
	centro.add_child(panel)
	var columna := VBoxContainer.new()
	columna.add_theme_constant_override("separation", 8)
	panel.add_child(columna)
	columna.add_child(_texto("Reglas de la partida", 26, Color.WHITE))
	columna.add_child(_texto("Toca un arma para encenderla o apagarla; ‹ › cambia cuántas veces se puede usar", 13, Estilo.GRIS))
	var grilla := GridContainer.new()
	grilla.columns = 2
	grilla.add_theme_constant_override("h_separation", 24)
	grilla.add_theme_constant_override("v_separation", 4)
	columna.add_child(grilla)
	for k in r.armas.size():
		grilla.add_child(_fila_arma(r, k))
	columna.add_child(_separador())
	var tabla := GridContainer.new()
	tabla.columns = 2
	tabla.add_theme_constant_override("h_separation", 16)
	tabla.add_theme_constant_override("v_separation", 4)
	tabla.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	columna.add_child(tabla)
	var nombres_final := {"agua": "Sube el agua", "subita": "Muerte súbita", "nada": "Nada"}
	_regla(tabla, "vida", "Vida base", str(r.vida),
		func(s: int) -> Variant: return clampi(r.vida + s * SalaRed.VIDA[2], SalaRed.VIDA[0], SalaRed.VIDA[1]))
	_regla(tabla, "segundos", "Segundos por turno", str(r.segundos),
		func(s: int) -> Variant: return clampi(r.segundos + s * SalaRed.SEGUNDOS[2], SalaRed.SEGUNDOS[0], SalaRed.SEGUNDOS[1]))
	_regla(tabla, "final", "Cómo termina", nombres_final[r.final],
		func(s: int) -> Variant: return SalaRed.FINALES[posmod(SalaRed.FINALES.find(r.final) + s, SalaRed.FINALES.size())])
	if r.final != "nada":
		_regla(tabla, "agua", "Muerte súbita a los" if r.final == "subita" else "El agua sube a los", "%d s" % r.agua,
			func(s: int) -> Variant: return SalaRed.AGUA[clampi(SalaRed.AGUA.find(r.agua) + s, 0, SalaRed.AGUA.size() - 1)])
	if r.final == "agua":
		_regla(tabla, "cada", "Y vuelve a subir cada", "%d s" % r.cada,
			func(s: int) -> Variant: return SalaRed.CADA[clampi(SalaRed.CADA.find(r.cada) + s, 0, SalaRed.CADA.size() - 1)])
	var tnt := _boton("regla_tnt", "TNT escondida en el mapa: %s" % ("sí" if r.tnt else "no"),
		_pedir_regla.bind("tnt", not r.tnt), 15)
	tnt.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	Estilo.ficha(tnt, r.tnt)
	columna.add_child(tnt)
	var listo := _boton("reglas_listo", "Listo", func() -> void:
		_ventana_reglas.queue_free()
		_ventana_reglas = null, 18)
	listo.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	Estilo.principal(listo)
	columna.add_child(listo)


func _fila_arma(r: Dictionary, k: int) -> HBoxContainer:
	var fila := HBoxContainer.new()
	fila.add_theme_constant_override("separation", 6)
	var icono := TextureRect.new()
	icono.texture = Iconos.textura(Iconos.DE_ARMA[k])
	icono.custom_minimum_size = Vector2(24, 24)
	icono.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icono.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	fila.add_child(icono)
	var prendida: bool = r.armas[k]
	var nombre := _boton("arma_%d" % k, ("✓ " if prendida else "   ") + Armas.NOMBRES[k], func() -> void:
		var armas: Array = r.armas.duplicate()
		armas[k] = not armas[k]
		_pedir_regla("armas", armas), 14)
	nombre.custom_minimum_size = Vector2(190, 28)
	nombre.alignment = HORIZONTAL_ALIGNMENT_LEFT
	Estilo.ficha(nombre, prendida)
	fila.add_child(nombre)
	for s in [[-1, "‹"], [1, "›"]]:
		var b := _boton("usos%d_%s" % [k, "menos" if s[0] < 0 else "mas"], s[1], func() -> void:
			var usos: Array = r.usos.duplicate()
			usos[k] = SalaRed.USOS[posmod(SalaRed.USOS.find(usos[k]) + s[0], SalaRed.USOS.size())]
			_pedir_regla("usos", usos), 15)
		b.custom_minimum_size = Vector2(26, 28)
		b.disabled = not prendida
		fila.add_child(b)
		if s[0] < 0:
			var valor := _texto("∞" if r.usos[k] < 0 else str(r.usos[k]), 16, Estilo.AMARILLO if prendida else Estilo.GRIS)
			valor.custom_minimum_size.x = 30
			fila.add_child(valor)
	return fila


# Una fila "Nombre  ‹ valor ›"; `siguiente` da el valor nuevo hacia un lado (-1) o el otro (1).
func _regla(tabla: GridContainer, clave: String, nombre: String, valor: String, siguiente: Callable) -> void:
	var rotulo := _texto(nombre, 15, Estilo.GRIS)
	rotulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	tabla.add_child(rotulo)
	var caja := HBoxContainer.new()
	caja.add_theme_constant_override("separation", 4)
	tabla.add_child(caja)
	caja.add_child(_boton("menos_" + clave, "‹", func() -> void: _pedir_regla(clave, siguiente.call(-1)), 15))
	var texto := _texto(valor, 16, Color.WHITE)
	texto.custom_minimum_size.x = 120
	caja.add_child(texto)
	caja.add_child(_boton("mas_" + clave, "›", func() -> void: _pedir_regla(clave, siguiente.call(1)), 15))


# Pide la sala con una regla cambiada (si no vale, por ejemplo sin armas, el anfitrión la ignora).
func _pedir_regla(clave: String, valor: Variant) -> void:
	var reglas: Dictionary = red.sala.reglas.duplicate(true)
	reglas[clave] = valor
	red.pedir_sala({"que": "reglas", "reglas": reglas})


func _flecha(nombre: String, signo: String, clave: String, valor: int) -> Button:
	var b := _boton(nombre, signo, func() -> void: red.pedir_sala({"que": "regla", "clave": clave, "valor": valor}), 16)
	b.custom_minimum_size = Vector2(28, 28)
	return b


# Una columna por persona (nombre, color, equipo y si está lista) y una por bot.
func _jugadores(sala: Dictionary) -> Control:
	var fila := HBoxContainer.new()
	fila.alignment = BoxContainer.ALIGNMENT_CENTER
	fila.add_theme_constant_override("separation", 8)
	var personas := SalaRed.personas(red.nombres)
	var total := personas.size() + SalaRed.bots(sala, red.nombres)
	for k in total:
		var es_persona := k < personas.size()
		var id: int = personas[k] if es_persona else 0
		var color: Color = Config.PALETA_COLORES[k]
		var panel := PanelContainer.new()
		panel.add_theme_stylebox_override("panel", Estilo.panel(8, color))
		panel.custom_minimum_size.x = clampf(860.0 / total - 8.0, 100.0, 210.0)
		fila.add_child(panel)
		var dentro := VBoxContainer.new()
		dentro.add_theme_constant_override("separation", 4)
		panel.add_child(dentro)
		# El nombre en una línea y el color abajo: con 8 personas las columnas son angostas.
		var nombre := _texto(str(red.nombres[id]) if es_persona else "Bot", 15, color)
		nombre.clip_text = true
		nombre.tooltip_text = nombre.text
		nombre.mouse_filter = Control.MOUSE_FILTER_PASS
		dentro.add_child(nombre)
		var detalle := _texto(Config.PALETA_NOMBRES[k] + (" · tú" if es_persona and id == red.mi_id() else ""), 12, color)
		detalle.clip_text = true
		dentro.add_child(detalle)
		var fotos := HBoxContainer.new()
		fotos.alignment = BoxContainer.ALIGNMENT_CENTER
		fotos.add_theme_constant_override("separation", 3)
		dentro.add_child(fotos)
		if es_persona:
			var elegidos: Array = sala.elecciones.get(id, [])
			for n in sala.insectos:
				if n < elegidos.size():
					var foto := _foto(elegidos[n], k, Vector2(40, 30))
					if id == red.mi_id() and not sala.listos.get(id, false):
						# Los tuyos se quitan tocándolos.
						var quitar := _boton("quitar%d" % n, "", func() -> void: red.pedir_sala({"que": "quitar", "cual": n}), 12)
						quitar.custom_minimum_size = Vector2(42, 32)
						quitar.tooltip_text = "Quitar " + Config.NOMBRES[elegidos[n]]
						foto.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
						quitar.add_child(foto)
						fotos.add_child(quitar)
					else:
						fotos.add_child(foto)
				else:
					var hueco := _texto("+", 16, Estilo.GRIS)
					hueco.custom_minimum_size = Vector2(40, 30)
					fotos.add_child(hueco)
			var listo: bool = sala.listos.get(id, false)
			dentro.add_child(_texto("✓ Listo" if listo else "Eligiendo…", 13, Estilo.AMARILLO if listo else Estilo.GRIS))
		else:
			fotos.add_child(_texto("Equipo al azar", 13, Estilo.GRIS))
			dentro.add_child(_texto(Config.NIVELES[sala.nivel], 13, Estilo.GRIS))
	return fila


# Los 8 insectos con vida y habilidad, como en la Sala del menú. Tocar uno lo agrega a tu equipo.
func _catalogo(lleno: bool) -> Control:
	var fila := HBoxContainer.new()
	fila.alignment = BoxContainer.ALIGNMENT_CENTER
	fila.add_theme_constant_override("separation", 6)
	var mi_color := SalaRed.personas(red.nombres).find(red.mi_id())
	var vida_max := 0
	for tipo in Config.NOMBRES.size():
		vida_max = maxi(vida_max, Config.vida_de(tipo))
	for tipo in Config.NOMBRES.size():
		var b := _boton("insecto%d" % tipo, "", func() -> void: red.pedir_sala({"que": "agregar", "tipo": tipo}), 12)
		b.custom_minimum_size = FICHA
		b.disabled = lleno
		fila.add_child(b)
		var dentro := VBoxContainer.new()
		dentro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		dentro.add_theme_constant_override("separation", 1)
		dentro.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(dentro)
		dentro.add_child(_foto(tipo, maxi(mi_color, 0), Vector2(FICHA.x - 4, 62)))
		for linea in [[Config.NOMBRES[tipo], 14, Color.WHITE], ["Vida %d" % Config.vida_de(tipo), 12, Estilo.GRIS],
				[Config.NOMBRES_HABILIDAD[tipo], 11, Estilo.AMARILLO]]:
			var t := _texto(linea[0], linea[1], linea[2])
			t.clip_text = true
			t.mouse_filter = Control.MOUSE_FILTER_IGNORE
			dentro.add_child(t)
	return fila


func _pie(sala: Dictionary) -> void:
	_caja.add_child(_separador())
	var fila := HBoxContainer.new()
	fila.alignment = BoxContainer.ALIGNMENT_CENTER
	fila.add_theme_constant_override("separation", 16)
	_caja.add_child(fila)
	fila.add_child(_boton("volver_red", "Volver al menú", func() -> void: volver.emit(), 20))
	if sala.is_empty() or not red.nombres.has(red.mi_id()):
		return
	var mios: Array = sala.elecciones.get(red.mi_id(), [])
	var listo: bool = sala.listos.get(red.mi_id(), false)
	var faltan: int = sala.insectos - mios.size()
	var boton_listo := _boton("listo", "✓ ¡Listo!" if listo else ("¡Listo!" if faltan <= 0 else "Elige %d más" % faltan),
		func() -> void: red.pedir_sala({"que": "listo"}), 20)
	boton_listo.disabled = faltan > 0
	if faltan <= 0 and not listo:
		Estilo.principal(boton_listo)
	else:
		Estilo.ficha(boton_listo, listo)
	fila.add_child(boton_listo)
	if anfitrion:
		var personas: int = red.nombres.size()
		var b := _boton("empezar", "¡Empezar con %d %s!" % [personas, "persona" if personas == 1 else "personas"],
			func() -> void: empezar.emit(), 20)
		b.disabled = not SalaRed.se_puede_empezar(sala, red.nombres)
		b.tooltip_text = "Se puede cuando todos marcaron ¡Listo!"
		Estilo.principal(b)
		fila.add_child(b)
	else:
		fila.add_child(_texto("El anfitrión empieza cuando todos estén listos", 14, Estilo.GRIS))


func _foto(tipo: int, k: int, tam: Vector2) -> TextureRect:
	var clave := "%d_%d" % [tipo, k]
	if not _fotos.has(clave):
		var vista := SubViewport.new()
		vista.size = Vector2i(208, 144)
		vista.render_target_update_mode = SubViewport.UPDATE_ONCE
		_estudio.add_child(vista)
		Retrato.armar(vista, tipo, k, Vector3(0, 1.3, -2.4), Vector3(0, 0.38, 0), 36.0)
		_fotos[clave] = vista.get_texture()
	var foto := TextureRect.new()
	foto.texture = _fotos[clave]
	foto.custom_minimum_size = tam
	foto.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	foto.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	foto.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return foto


func _texto(contenido: String, tamano: int, color: Color) -> Label:
	var t := Label.new()
	t.text = contenido
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.add_theme_font_size_override("font_size", tamano)
	t.add_theme_color_override("font_color", color)
	return t


func _boton(nombre: String, contenido: String, accion: Callable, tamano: int) -> Button:
	var b := Button.new()
	b.text = contenido
	b.add_theme_font_size_override("font_size", tamano)
	b.pressed.connect(Sonidos.tocar.bind("clic"))
	b.pressed.connect(accion)
	Estilo.boton(b, nombre)
	botones[nombre] = b
	return b


func _separador() -> HSeparator:
	var linea := HSeparator.new()
	var caja := StyleBoxLine.new()
	caja.color = Estilo.BORDE
	caja.thickness = 1
	linea.add_theme_stylebox_override("separator", caja)
	return linea
