extends CanvasLayer
## Una misión del modo historia en curso. Se cuelga de la partida (como el tutorial) y:
## - prepara lo propio de la misión (vida de los rivales, hormiguero que proteger);
## - muestra el objetivo arriba a la izquierda y lo va contando;
## - decide si se ganó o se perdió (y le pide a la partida que termine);
## - cuenta las estrellas, guarda el progreso y muestra los diálogos y el resultado.

signal pedir_partida(opciones: Dictionary)   # reintentar o pasar a la siguiente misión
signal volver                                # a la pantalla de la historia

const Config = preload("res://scripts/config.gd")
const Mapa = preload("res://scripts/mapa.gd")
const Partida = preload("res://scripts/partida.gd")
const Insecto = preload("res://scripts/insecto.gd")
const Estilo = preload("res://scripts/estilo.gd")
const Sonidos = preload("res://scripts/sonidos.gd")
const Misiones = preload("res://scripts/misiones.gd")
const Historia = preload("res://scripts/historia.gd")
const Dialogo = preload("res://scripts/dialogo.gd")

const TUYO := 0
const COLONIA := 1
const ALTO_HORMIGUERO := 2

var juego: Node
var id := ""
var datos := {}                 # la misión, de misiones.gd
var turnos := 0                 # turnos tuyos que han empezado
var ahogados := 0               # rivales que cayeron al agua
var hormiguero: Array[Vector3i] = []
var ganada := false
var motivo := ""                # por qué se perdió
var estrellas: Array[bool] = [] # una por estrella: ganar y los dos desafíos
var botones := {}
var terminada := false          # ya se decidió el resultado
var _activo := -1
var _dialogo: Dialogo
var _despues_visto := false
var _cuadro: Control
var _detalle_cuadro := VBoxContainer.new()
var _reloj_detalle := 0.0       # segundos que quedan mostrando el detalle tras un avance
var _progreso_antes := ""
var _titulo_panel := Label.new()
var _estrellas_panel := Label.new()
var _detalle := VBoxContainer.new()
var _objetivo := Label.new()
var _desafios: Array[Label] = []
var _panel: Control
var _marcas: Array[MeshInstance3D] = []
var _rotulo: Label3D


func _init(el_juego: Node, la_mision: String) -> void:
	juego = el_juego
	id = la_mision
	datos = Misiones.mision(id)
	name = "Mision"
	layer = 5


func _ready() -> void:
	juego.mision = self
	_preparar_rivales()
	if datos.has("rivales_orilla"):
		_rivales_a_la_orilla(datos.rivales_orilla)
	if datos.objetivo.tipo == "proteger":
		_armar_hormiguero()
	_crear_cuadro()
	_crear_panel()
	_refrescar_cuadro()
	# Un momento para que la cámara llegue a tu insecto antes de que empiece a hablar.
	await get_tree().create_timer(0.6).timeout
	if juego.partida.fase != Partida.Fase.FIN:
		hablar(datos.get("antes", []))


## Muestra un diálogo (la partida queda en pausa mientras se lee).
func hablar(lineas: Array, al_terminar := Callable()) -> void:
	if lineas.is_empty():
		if al_terminar.is_valid():
			al_terminar.call()
		return
	if _dialogo != null:
		_dialogo.cerrar()
	_dialogo = Dialogo.new(lineas)
	if al_terminar.is_valid():
		_dialogo.terminado.connect(al_terminar)
	add_child(_dialogo)


func hablando() -> bool:
	return _dialogo != null and is_instance_valid(_dialogo) and _dialogo.is_inside_tree()


# --- Preparación ---

func _preparar_rivales() -> void:
	var porcentaje: int = datos.get("vida_rivales", 100)
	for i in juego.insectos:
		if i.equipo == COLONIA:
			i.vida = maxi(1, roundi(i.vida * porcentaje / 100.0))
	juego._marcador.preparar(juego.insectos)   # las barras, con la vida nueva como máximo


# Los rivales parten cerca del agua (para las misiones de botarlos al mar), separados entre sí
# y lejos de tus insectos.
func _rivales_a_la_orilla(distancia: int) -> void:
	var mapa: Mapa = juego.mapa
	var orilla := Insecto.distancia_al_agua(mapa)
	var tuyos: Array = juego.insectos.filter(func(i) -> bool: return i.equipo == TUYO)
	var puestos: Array[Vector2] = []
	var azar := RandomNumberGenerator.new()
	azar.seed = datos.semilla
	var lugares: Array[Vector2i] = []
	for x in range(2, Config.ANCHO - 2):
		for z in range(2, Config.ANCHO - 2):
			if orilla[x + z * Config.ANCHO] == distancia and not mapa.inundada(x, z) and mapa.altura(x, z) > mapa.superficie():
				lugares.append(Vector2i(x, z))
	for k in range(lugares.size() - 1, 0, -1):   # en un orden al azar, pero siempre el mismo
		var otro := azar.randi_range(0, k)
		var aux := lugares[k]
		lugares[k] = lugares[otro]
		lugares[otro] = aux
	for i in juego.insectos:
		if i.equipo != COLONIA:
			continue
		for c: Vector2i in lugares:
			var p := Vector2(c.x + 0.5, c.y + 0.5)
			if puestos.any(func(q: Vector2) -> bool: return q.distance_to(p) < 8.0) \
					or tuyos.any(func(t) -> bool: return Vector2(t.pos.x, t.pos.z).distance_to(p) < 8.0):
				continue
			puestos.append(p)
			i.pos = Vector3(p.x, mapa.altura(c.x, c.y) + 0.001, p.y)
			i.vel = Vector3.ZERO
			break


# Un hormiguero de 2 × 2 columnas y 2 de alto, cerca de tus insectos y sin pisar a nadie.
func _armar_hormiguero() -> void:
	var mapa: Mapa = juego.mapa
	var centro := Vector2.ZERO
	var tuyos: Array = juego.insectos.filter(func(i) -> bool: return i.equipo == TUYO)
	for i in tuyos:
		centro += Vector2(i.pos.x, i.pos.z)
	centro /= maxf(tuyos.size(), 1.0)
	var mejor := Vector2i(-1, -1)
	var mejor_distancia := INF
	for x in range(2, Config.ANCHO - 3):
		for z in range(2, Config.ANCHO - 3):
			var d := Vector2(x + 1, z + 1).distance_to(centro)
			if d >= mejor_distancia or not _sirve_hormiguero(mapa, x, z):
				continue
			mejor = Vector2i(x, z)
			mejor_distancia = d
	if mejor.x < 0:
		push_warning("No hubo dónde poner el hormiguero")
		return
	for dx in 2:
		for dz in 2:
			var h := mapa.altura(mejor.x + dx, mejor.y + dz)
			for dy in ALTO_HORMIGUERO:
				var celda := Vector3i(mejor.x + dx, h + dy, mejor.y + dz)
				mapa.poner(celda, Mapa.TIERRA)
				hormiguero.append(celda)
	_dibujar_hormiguero(mejor)


# Suelo parejo, seco, en la isla y a más de 2 bloques de cualquier insecto.
func _sirve_hormiguero(mapa: Mapa, x: int, z: int) -> bool:
	var h := mapa.altura(x, z)
	if h <= mapa.superficie() + 1:
		return false
	for dx in 2:
		for dz in 2:
			if mapa.altura(x + dx, z + dz) != h or mapa.inundada(x + dx, z + dz):
				return false
	for i in juego.insectos:
		if Vector2(i.pos.x, i.pos.z).distance_to(Vector2(x + 1, z + 1)) < 3.0:
			return false
	return true


func _dibujar_hormiguero(esquina: Vector2i) -> void:
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.albedo_color = Color(Estilo.AMARILLO, 0.28)
	var caja := BoxMesh.new()
	caja.size = Vector3.ONE * 1.06
	caja.material = material
	for celda in hormiguero:
		var m := MeshInstance3D.new()
		m.mesh = caja
		m.position = Vector3(celda) + Vector3.ONE * 0.5
		juego.add_child(m)
		_marcas.append(m)
	_rotulo = Label3D.new()
	_rotulo.text = "HORMIGUERO"
	_rotulo.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_rotulo.no_depth_test = true
	_rotulo.font_size = 48
	_rotulo.outline_size = 10
	_rotulo.modulate = Estilo.AMARILLO
	var alto := 0
	for celda in hormiguero:
		alto = maxi(alto, celda.y)
	_rotulo.position = Vector3(esquina.x + 1, alto + 2.4, esquina.y + 1)
	juego.add_child(_rotulo)


func en_pie() -> int:
	return hormiguero.filter(func(c: Vector3i) -> bool: return juego.mapa.solido(c)).size()


# --- Durante la partida ---

func _process(delta: float) -> void:
	_reloj_detalle = maxf(_reloj_detalle - delta, 0.0)
	if juego.partida == null:
		return
	var partida: Partida = juego.partida
	for k in _marcas.size():
		_marcas[k].visible = juego.mapa.solido(hormiguero[k])
	ahogados = juego.insectos.filter(func(i) -> bool: return i.equipo == COLONIA and not i.vivo and i.al_agua).size()
	if partida.fase == Partida.Fase.FIN:
		_al_terminar()
	else:
		if juego.activo != _activo and juego.activo >= 0:
			_activo = juego.activo
			if juego.insectos[_activo].equipo == TUYO:
				_empieza_tu_turno()
		_revisar_objetivo()
	_refrescar_cuadro()


func _empieza_tu_turno() -> void:
	turnos += 1
	var objetivo: Dictionary = datos.objetivo
	if objetivo.tipo == "proteger" and turnos > objetivo.turnos:
		turnos = objetivo.turnos   # aguantó todos: no cuenta el que ya no se juega
		_forzar(TUYO)
		return
	var durante: Dictionary = datos.get("durante", {})
	if durante.has(turnos):
		hablar(durante[turnos])


func _revisar_objetivo() -> void:
	var objetivo: Dictionary = datos.objetivo
	match objetivo.tipo:
		"ahogar":
			if ahogados >= objetivo.cuantos:
				_forzar(TUYO)
		"proteger":
			if not hormiguero.is_empty() and en_pie() == 0:
				motivo = "Rompieron el hormiguero entero"
				_forzar(COLONIA)


# La partida termina en el próximo cambio de turno (no a mitad de un disparo).
func _forzar(ganador: int) -> void:
	if juego.partida.forzar == Partida.SIN_RESULTADO:
		juego.partida.forzar = ganador


# --- Resultado ---

func _al_terminar() -> void:
	if not terminada:
		terminada = true
		_decidir()
	if juego.espera_final > 0.0 or hablando() or _panel.visible:
		return
	if ganada and not _despues_visto:
		_despues_visto = true
		hablar(datos.get("despues", []), _mostrar_panel)
		return
	_mostrar_panel()


func _decidir() -> void:
	var resultado: int = juego.partida.resultado
	var objetivo: Dictionary = datos.objetivo
	ganada = resultado == TUYO
	if ganada and objetivo.tipo == "ahogar" and ahogados < objetivo.cuantos:
		ganada = false
		motivo = "Te faltó botar %d al agua" % (objetivo.cuantos - ahogados)
	if not ganada and motivo == "":
		motivo = "La Gran Colonia acabó con tu equipo"
	estrellas = [ganada]
	for d: Dictionary in datos.estrellas:
		estrellas.append(ganada and cumple(d))
	if ganada:
		Historia.registrar(id, estrellas.count(true))


func cumple(desafio: Dictionary) -> bool:
	match desafio.tipo:
		"sin_bajas":
			return juego.insectos.all(func(i) -> bool: return i.equipo != TUYO or i.vivo)
		"turnos":
			return turnos <= desafio.max
		"intacto":
			return en_pie() == hormiguero.size()
	return false


static func texto_desafio(desafio: Dictionary) -> String:
	match desafio.tipo:
		"sin_bajas":
			return "Sin perder insectos"
		"turnos":
			return "En %d turnos tuyos o menos" % desafio.max
		"intacto":
			return "El hormiguero sin un rasguño"
	return ""


static func texto_objetivo(objetivo: Dictionary) -> String:
	match objetivo.tipo:
		"eliminar":
			return "Elimina a la Gran Colonia"
		"ahogar":
			return "Bota a %d rivales al agua" % objetivo.cuantos
		"proteger":
			return "Protege el hormiguero %d turnos" % objetivo.turnos
	return ""


func reintentar() -> void:
	pedir_partida.emit(Historia.opciones(id))


func siguiente() -> void:
	var otra := Misiones.siguiente(id)
	if otra != "":
		pedir_partida.emit(Historia.opciones(otra))


# --- Pantalla ---

# El objetivo va arriba al centro, bajo el reloj: una línea de texto sin fondo, para tapar poco.
# Los desafíos y la pista se ven solo un momento: al cambiar de turno, en tu primer turno
# y unos segundos cuando el objetivo avanza.
func _crear_cuadro() -> void:
	var caja := VBoxContainer.new()
	caja.add_theme_constant_override("separation", 0)
	caja.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(caja)
	caja.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	caja.offset_top = 96   # bajo el turno y el reloj
	caja.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_cuadro = caja
	_texto_hud(_objetivo, 17, Color.WHITE)
	caja.add_child(_objetivo)
	_detalle_cuadro.add_theme_constant_override("separation", 0)
	_detalle_cuadro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	caja.add_child(_detalle_cuadro)
	for d: Dictionary in datos.estrellas:
		var fila := Label.new()
		_texto_hud(fila, 14, Estilo.GRIS)
		_detalle_cuadro.add_child(fila)
		_desafios.append(fila)
	if datos.has("pista"):
		var pista := Label.new()
		pista.text = datos.pista
		_texto_hud(pista, 14, Color(0.75, 0.9, 1.0))
		_detalle_cuadro.add_child(pista)


func _texto_hud(l: Label, tamano: int, color: Color) -> void:
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", tamano)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_outline_color", Color.BLACK)
	l.add_theme_constant_override("outline_size", 5)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE


## ¿Se ven los desafíos y la pista bajo el objetivo?
func detalle_visible() -> bool:
	if juego.partida == null or juego.partida.fase == Partida.Fase.FIN:
		return false
	var tuyo: bool = juego.activo >= 0 and juego.insectos[juego.activo].equipo == TUYO
	return juego.partida.fase == Partida.Fase.CAMBIO or (tuyo and turnos <= 1) or _reloj_detalle > 0.0


func _refrescar_cuadro() -> void:
	var objetivo: Dictionary = datos.objetivo
	var progreso := ""
	match objetivo.tipo:
		"eliminar":
			var quedan: int = juego.insectos.filter(func(i) -> bool: return i.equipo == COLONIA and i.vivo).size()
			progreso = "quedan %d" % quedan
		"ahogar":
			progreso = "%d de %d" % [mini(ahogados, objetivo.cuantos), objetivo.cuantos]
		"proteger":
			progreso = "turno %d de %d · bloques %d de %d" % [mini(turnos, objetivo.turnos), objetivo.turnos,
				en_pie(), hormiguero.size()]
	_objetivo.text = "▶ %s (%s)" % [texto_objetivo(objetivo), progreso]
	if progreso != _progreso_antes:
		if _progreso_antes != "":
			_reloj_detalle = 4.0
		_progreso_antes = progreso
	_detalle_cuadro.visible = detalle_visible()
	for k in _desafios.size():
		var d: Dictionary = datos.estrellas[k]
		var extra := " (vas %d)" % turnos if d.tipo == "turnos" else ""
		var va_bien := cumple(d)
		_desafios[k].text = "%s %s%s" % ["★" if va_bien else "☆", texto_desafio(d), extra]
		_desafios[k].add_theme_color_override("font_color", Estilo.AMARILLO if va_bien else Estilo.GRIS)


func _crear_panel() -> void:
	var capa := CanvasLayer.new()
	capa.layer = 4
	add_child(capa)
	var centro := CenterContainer.new()
	centro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	centro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	capa.add_child(centro)
	_panel = centro
	var fondo := PanelContainer.new()
	fondo.add_theme_stylebox_override("panel", Estilo.panel(28))
	fondo.custom_minimum_size.x = 440
	centro.add_child(fondo)
	var columna := VBoxContainer.new()
	columna.add_theme_constant_override("separation", 12)
	fondo.add_child(columna)
	columna.add_child(Estilo.encabezado("Misión %s · %s" % [id, datos.titulo]))
	for t: Label in [_titulo_panel, _estrellas_panel]:
		t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		columna.add_child(t)
	_titulo_panel.add_theme_font_size_override("font_size", 40)
	_estrellas_panel.add_theme_font_size_override("font_size", 44)
	_estrellas_panel.add_theme_color_override("font_color", Estilo.AMARILLO)
	columna.add_child(_detalle)
	var opciones := [["siguiente_mision", "Siguiente misión", siguiente],
		["reintentar", "Reintentar", reintentar],
		["volver_historia", "Volver a la historia", func() -> void: volver.emit()]]
	for o: Array in opciones:
		var b := Button.new()
		b.text = o[1]
		b.add_theme_font_size_override("font_size", 24)
		b.pressed.connect(Sonidos.tocar.bind("clic"))
		b.pressed.connect(o[2])
		columna.add_child(b)
		botones[o[0]] = b
	centro.visible = false


func _mostrar_panel() -> void:
	_titulo_panel.text = "¡Misión cumplida!" if ganada else "Misión fallida"
	_titulo_panel.add_theme_color_override("font_color", Estilo.AMARILLO if ganada else Color(1.0, 0.45, 0.4))
	_estrellas_panel.text = " ".join(estrellas.map(func(e: bool) -> String: return "★" if e else "☆"))
	_estrellas_panel.visible = ganada
	for hijo in _detalle.get_children():
		hijo.queue_free()
	var lineas: Array[String] = []
	if ganada:
		lineas.append("✔  Misión ganada")
		for k in datos.estrellas.size():
			lineas.append(("✔  " if estrellas[k + 1] else "✖  ") + texto_desafio(datos.estrellas[k]))
		var mejor := Historia.estrellas(Historia.cargar(), id)
		if mejor > estrellas.count(true):
			lineas.append("Tu mejor resultado: %d estrellas" % mejor)
	else:
		lineas.append(motivo)
	for texto in lineas:
		var l := Label.new()
		l.text = texto
		l.add_theme_font_size_override("font_size", 18)
		_detalle.add_child(l)
	var hay_otra := ganada and Misiones.siguiente(id) != ""
	botones.siguiente_mision.visible = hay_otra
	Estilo.boton(botones.siguiente_mision, "siguiente")
	Estilo.boton(botones.reintentar, "reintentar" if hay_otra else "otra")
	Estilo.boton(botones.volver_historia, "volver_historia")
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_cuadro.visible = false
	# Con bandera, el panel va a la derecha para no taparla (como en una partida suelta).
	_panel.anchor_left = 0.5 if juego.conquista != null else 0.0
	_panel.visible = true
