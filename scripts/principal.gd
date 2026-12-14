extends Node
## Pasa del menú a la partida y de vuelta.

const Menu = preload("res://scripts/menu.gd")
const Juego = preload("res://scripts/juego.gd")
const Config = preload("res://scripts/config.gd")
const Sonidos = preload("res://scripts/sonidos.gd")
const VistaMapa = preload("res://scripts/vista_mapa.gd")
const Bitacora = preload("res://scripts/bitacora.gd")

var menu: Menu
var juego: Juego


func _ready() -> void:
	Bitacora.iniciar()
	if not OS.get_cmdline_user_args().is_empty():
		Bitacora.anotar("Opciones: %s" % " ".join(OS.get_cmdline_user_args()))
	add_child(Sonidos.new())
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--ver-mapa"):   # visor para decidir el tamaño del mapa
			add_child(VistaMapa.new())
			return
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--captura="):
			var opciones := Menu.por_defecto()
			opciones.jugadores[1].bot = false
			jugar(opciones)   # sin equipos elegidos: se arman al azar
			return
	if "--espectar" in OS.get_cmdline_user_args():
		espectar()
		return
	mostrar_menu()
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--captura-menu="):
			_recorrer_menu(a.trim_prefix("--captura-menu="))


func mostrar_menu() -> void:
	get_tree().paused = false
	Bitacora.contexto = "menú"
	Bitacora.anotar("Menú principal")
	if juego:
		remove_child(juego)   # ya no procesa: el menú cambia las medidas del mapa
		juego.queue_free()
		juego = null
	menu = Menu.new()
	menu.comenzar.connect(jugar)
	add_child(menu)


func jugar(opciones: Dictionary) -> void:
	opciones = validar(opciones)
	Bitacora.anotar("Partida nueva: %s" % JSON.stringify(opciones))
	if menu:
		remove_child(menu)    # ídem: la partida tiene otras medidas
		menu.queue_free()
		menu = null
	Config.POR_EQUIPO = opciones.insectos
	Config.VIDA_BASE = opciones.vida
	Config.TURNO_SEGUNDOS = float(opciones.segundos)
	Config.ARMAS_ACTIVAS = opciones.armas.duplicate()
	Config.usar_colores(range(opciones.jugadores.size()).map(
		func(k: int) -> int: return opciones.jugadores[k].get("color", k)))
	Config.ESTILO_MAPA = opciones.mapa
	Config.TNT_ENTERRADA = opciones.tnt
	Config.AGUA_DESDE = float(opciones.agua)
	Config.AGUA_CADA = float(opciones.cada)
	juego = Juego.new()
	juego.equipos_bot = opciones.jugadores.map(func(j: Dictionary) -> bool: return j.bot)
	juego.niveles_bot = opciones.jugadores.map(func(j: Dictionary) -> int: return j.nivel)
	# En la partida van alternados: un insecto de cada jugador, y de nuevo.
	var equipos: Array = opciones.get("equipos", [])
	for k in opciones.insectos:
		for equipo in equipos:
			juego.tipos_elegidos.append(equipo[k])
	juego.salir_al_menu.connect(mostrar_menu)
	add_child(juego)


## Revisa las opciones de la partida. Lo que venga mal se anota en la bitácora
## y se reemplaza por el valor por defecto, en vez de seguir con un dato roto.
static func validar(opciones: Dictionary) -> Dictionary:
	var bien := Menu.por_defecto()
	var malas: Array[String] = []
	var o := opciones.duplicate(true)
	var jugadores = o.get("jugadores")
	if not (jugadores is Array and jugadores.size() >= 2 and jugadores.size() <= Menu.MAXIMO_JUGADORES
			and jugadores.all(func(j) -> bool: return j is Dictionary and j.has("bot") and j.has("nivel"))):
		malas.append("jugadores")
		o.jugadores = bien.jugadores
	var armas = o.get("armas")
	if not (armas is Array and armas.size() == bien.armas.size() and armas.has(true)):
		malas.append("armas")
		o.armas = bien.armas
	for clave in ["insectos", "vida", "segundos", "mapa", "agua", "cada"]:
		var v = o.get(clave)
		var rango: Vector2i = {"insectos": Vector2i(1, 4), "vida": Vector2i(10, 1000), "segundos": Vector2i(5, 300),
			"mapa": Vector2i(0, Config.NOMBRES_MAPA.size() - 1), "agua": Vector2i(0, 36000),
			"cada": Vector2i(1, 3600)}[clave]
		if not (v is int or v is float) or v < rango.x or v > rango.y:
			malas.append(clave)
			o[clave] = bien[clave]
	if not o.get("tnt") is bool:
		malas.append("tnt")
		o.tnt = bien.tnt
	if not malas.is_empty():
		Bitacora.anotar("AVISO opciones con valores raros, se usan los de por defecto: %s" % ", ".join(malas))
	return o


## Parte de inmediato una partida de puros bots, para mirar y escuchar.
func espectar() -> void:
	var opciones := Menu.por_defecto()
	opciones.jugadores = []
	for k in 4:
		opciones.jugadores.append({"bot": true, "nivel": 1})
	opciones.insectos = 2
	opciones.mapa = Menu.Mapa.Estilo.AL_AZAR
	opciones.agua = 90     # pronto, para alcanzar a verla
	opciones.cada = 30
	jugar(opciones)


# Recorre el menú con clics de verdad y saca fotos: -- --captura-menu=carpeta
func _recorrer_menu(carpeta: String) -> void:
	await _foto(carpeta, "0_inicio")
	await _pulsar(["ajustes"])
	await _foto(carpeta, "0_ajustes")
	await _pulsar(["volver_ajustes", "nueva"])
	await _foto(carpeta, "1_jugadores")
	await _pulsar(["agregar", "agregar"])
	await _pulsar(["control2_mas"])                 # el jugador 3 pasa a ser persona
	await _pulsar(["nivel1_mas", "insectos_menos", "color0_menos", "color1_mas"])
	await _foto(carpeta, "2_jugadores_listos")
	await _pulsar(["siguiente", "segundos_mas", "vida_mas"])
	for n in Menu.Mapa.Estilo.AL_AZAR + 1:   # el fondo de cada tipo; termina donde partió
		await _foto(carpeta, "mapa_%d" % n, 1.2)
		await _pulsar(["mapa_mas"])
	await _pulsar(["mapa_menos", "mapa_menos"])   # "Al azar": el fondo va cambiando solo
	await get_tree().create_timer(2.0).timeout
	var peor_fondo := 0.0
	var marca := Time.get_ticks_usec()
	var desde := Time.get_ticks_msec()
	while Time.get_ticks_msec() - desde < 11000:
		await get_tree().process_frame
		peor_fondo = maxf(peor_fondo, (Time.get_ticks_usec() - marca) / 1000.0)
		marca = Time.get_ticks_usec()
	print("fondo al azar: el peor cuadro %.0f ms" % peor_fondo)
	await _pulsar(["mapa_mas", "mapa_mas", "arma1"])
	await _pulsar(["arma0"])                        # no deja quedar sin armas
	print("armas tras desmarcar las dos: ", menu.partida.armas, "  colores ",
		menu.partida.jugadores.map(func(j): return Config.PALETA_NOMBRES[j.color]))
	await _pulsar(["arma1"])
	await _foto(carpeta, "2_configurada")
	print("jugadores: ", menu.partida.jugadores.map(func(j): return "bot %d" % j.nivel if j.bot else "persona"),
		"  insectos ", menu.partida.insectos, "  vida ", menu.partida.vida, "  segundos ", menu.partida.segundos)
	await _pulsar(["jugar"])
	await _foto(carpeta, "3_eleccion")
	await _pulsar(["tipo0", "tipo2", "seguir"])      # primera persona
	await _pulsar(["tipo3", "tipo1"])
	await _pulsar(["seguir"])                        # segunda persona
	await _esperar_juego()
	print("partida: ", juego.equipos_bot, "  mapa ", Config.ANCHO, "  turno ", Config.TURNO_SEGUNDOS)
	print("insectos: ", juego.insectos.map(func(i): return "%d:%s %d" % [i.equipo, Config.NOMBRES[i.tipo], i.vida]))
	# Las personas dejan pasar su turno hasta que juega un bot.
	while not (juego.es_turno_bot() and juego.partida.fase == juego.Partida.Fase.APUNTAR):
		if juego.partida.fase == juego.Partida.Fase.APUNTAR:
			juego.partida.tiempo = minf(juego.partida.tiempo, 0.1)
		await get_tree().physics_frame
	var inicio := Time.get_ticks_msec()
	while juego.proyectil == null and juego.rafaga == null and juego.partida.fase == juego.Partida.Fase.APUNTAR:
		await get_tree().physics_frame
	print("el bot resolvió en %.1f s" % ((Time.get_ticks_msec() - inicio) / 1000.0))
	await _foto(carpeta, "4_bot", 0.4)
	_escape()
	await _foto(carpeta, "5_pausa", 0.5)
	print("en pausa: ", get_tree().paused)
	await _pulsar(["seguir"], juego)
	for i in juego.insectos:
		if i.equipo != 2:
			i.herir(9999)
	juego.partida.tiempo = 0.1
	while juego.partida.fase != juego.Partida.Fase.FIN:   # explotan de a uno
		await get_tree().physics_frame
	await _foto(carpeta, "6_final")
	print("ganador: ", juego.partida.resultado)
	await _pulsar(["otra"], juego)
	print("otra vez: ", juego.insectos.size(), " insectos, resultado ", juego.partida.resultado)
	_escape()
	await _pulsar(["salir_menu"], juego)
	print("volvió al menú: ", menu != null and juego == null, "  recuerda: ", menu.partida.jugadores.size(), " jugadores")

	# Partida rápida: directo desde el inicio; el historial y los ajustes en pausa.
	await _pulsar(["rapida"])
	await _esperar_juego()
	print("partida rápida: ", juego.insectos.size(), " insectos")
	while juego.registro.lineas.size() < 6 and juego.partida.fase != juego.Partida.Fase.FIN:
		if juego.partida.fase == juego.Partida.Fase.APUNTAR and not juego.es_turno_bot():
			juego.partida.tiempo = minf(juego.partida.tiempo, 0.1)
		await get_tree().physics_frame
	await _foto(carpeta, "6b_registro", 0.3)
	_tecla(KEY_H)
	await _foto(carpeta, "6c_historial", 0.5)
	print("historial abierto: ", juego.historial.abierta(), ", en pausa: ", get_tree().paused)
	_tecla(KEY_H)
	await get_tree().process_frame
	print("historial cerrado: ", not juego.historial.abierta(), ", en pausa: ", get_tree().paused)
	_escape()
	await _pulsar(["ajustes"], juego)
	await _foto(carpeta, "6d_ajustes_en_pausa", 0.3)
	await _pulsar(["volver_ajustes", "historial", "cerrar_historial"], juego)
	print("vuelve a la pausa: ", get_tree().paused)
	await _pulsar(["salir_menu"], juego)
	await _pulsar(["nueva"])

	# La partida más grande: 8 bots con 4 insectos.
	await _pulsar(["control0_mas", "control2_mas", "agregar", "agregar", "agregar", "agregar", "insectos_mas", "insectos_mas"])
	await _foto(carpeta, "7_ocho")
	await _pulsar(["siguiente", "jugar"])
	inicio = Time.get_ticks_msec()
	await _esperar_juego()
	print("8 jugadores: ", juego.insectos.size(), " insectos, mapa ", Config.ANCHO,
		", armado en %.1f s" % ((Time.get_ticks_msec() - inicio) / 1000.0))
	await _foto(carpeta, "8_grande", 2.0)
	var cuadros := Engine.get_process_frames()
	var peor := 0.0
	var antes := Time.get_ticks_usec()
	inicio = Time.get_ticks_msec()
	while Time.get_ticks_msec() - inicio < 40000:
		await get_tree().process_frame
		var ahora := Time.get_ticks_usec()
		peor = maxf(peor, (ahora - antes) / 1000.0)
		antes = ahora
	print("40 s de bots: %d cuadros por segundo, el peor cuadro %.0f ms" % [
		(Engine.get_process_frames() - cuadros) / 40, peor])
	await _foto(carpeta, "9_jugando", 0.1)
	var m := InputEventKey.new()
	m.physical_keycode = KEY_M
	m.keycode = KEY_M
	m.pressed = true
	get_viewport().push_input(m, true)
	await _foto(carpeta, "10_mapa", 1.0)
	print("sonidos pedidos en el recorrido: ", Sonidos.pedidos)
	await get_tree().create_timer(1.5).timeout
	var silencio := AudioServer.get_bus_peak_volume_left_db(0, 0)
	Sonidos.tocar("explosion")
	var pico := -200.0
	for k in 30:
		await get_tree().process_frame
		pico = maxf(pico, AudioServer.get_bus_peak_volume_left_db(0, 0))
	print("salida de audio: %.0f dB antes, %.0f dB con la explosión (dispositivo: %s)" % [
		silencio, pico, AudioServer.output_device])
	get_tree().quit()


func _esperar_juego() -> void:
	while juego == null:
		await get_tree().process_frame


func _escape() -> void:
	_tecla(KEY_ESCAPE)


func _tecla(codigo: Key) -> void:
	var e := InputEventKey.new()
	e.physical_keycode = codigo
	e.keycode = codigo
	e.pressed = true
	get_viewport().push_input(e, true)


func _pulsar(nombres: Array, donde: Node = null) -> void:
	for nombre in nombres:
		var pantalla: Node = donde if donde != null else menu
		await get_tree().process_frame
		await _clic(pantalla.botones[nombre])


func _clic(boton: Button) -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	for abajo in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = abajo
		e.position = boton.get_global_rect().get_center()
		e.global_position = e.position
		get_viewport().push_input(e, true)
	await get_tree().process_frame


func _foto(carpeta: String, nombre: String, espera: float = 1.0) -> void:
	await get_tree().create_timer(espera).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [carpeta, nombre])
