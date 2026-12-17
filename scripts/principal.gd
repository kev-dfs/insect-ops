extends Node
## Pasa del menú a la partida y de vuelta.

const Menu = preload("res://scripts/menu.gd")
const Juego = preload("res://scripts/juego.gd")
const Config = preload("res://scripts/config.gd")
const Sonidos = preload("res://scripts/sonidos.gd")
const VistaMapa = preload("res://scripts/vista_mapa.gd")
const Bitacora = preload("res://scripts/bitacora.gd")
const Red = preload("res://scripts/red.gd")
const Estilo = preload("res://scripts/estilo.gd")
const SalaRed = preload("res://scripts/sala_red.gd")
const PartidaRed = preload("res://scripts/partida_red.gd")
const Chat = preload("res://scripts/chat.gd")
const Trofeos = preload("res://scripts/trofeos.gd")
const TrofeosPartida = preload("res://scripts/trofeos_partida.gd")
const TrofeoAviso = preload("res://scripts/trofeo_aviso.gd")
const Reacciones = preload("res://scripts/reacciones.gd")
const Tutorial = preload("res://scripts/tutorial.gd")
const Historia = preload("res://scripts/historia.gd")
const Mision = preload("res://scripts/mision.gd")

const FINALES := ["agua", "subita", "nada"]   # cómo termina la partida

var menu: Menu
var juego: Juego
var red: Red             # juego en red (null: en este computador)
var _espera: Label       # el aviso de que se cortó la partida en línea
var _caja_espera: CanvasLayer   # encima de todo: el aviso de que se cortó la partida en línea
var chat: Chat                  # el chat en línea (T), en la Sala y en la partida


func _ready() -> void:
	Bitacora.iniciar()
	if not OS.get_cmdline_user_args().is_empty():
		Bitacora.anotar("Opciones: %s" % " ".join(OS.get_cmdline_user_args()))
	add_child(Sonidos.new())
	var aviso_trofeo := TrofeoAviso.new()
	add_child(aviso_trofeo)
	Trofeos.servicios = Trofeos.servicios.filter(func(s: Callable) -> bool: return s.is_valid())
	Trofeos.servicios.append(aviso_trofeo.mostrar)   # con Steam, aquí se suma el que avisa a Steam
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
	# Prueba de juego en red con dos ventanas: una con --anfitrion y otra con --unirse=dirección.
	for a in OS.get_cmdline_user_args():
		if a == "--anfitrion":
			abrir_red("")
			return
		if a.begins_with("--unirse="):
			abrir_red(a.trim_prefix("--unirse="))
			return
	mostrar_menu()
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--captura-menu="):
			_recorrer_menu(a.trim_prefix("--captura-menu="))


## Con `historia`, el menú abre directo la pantalla del modo historia.
func mostrar_menu(historia := false) -> void:
	get_tree().paused = false
	Bitacora.contexto = "menú"
	Bitacora.anotar("Menú principal")
	if juego:
		remove_child(juego)   # ya no procesa: el menú cambia las medidas del mapa
		juego.queue_free()
		juego = null
	if menu:
		remove_child(menu)   # el de antes (por ejemplo, el de la partida en línea)
		menu.queue_free()
	menu = Menu.new()
	menu.comenzar.connect(jugar)
	menu.en_linea.connect(_entrar_en_linea)
	add_child(menu)
	if historia:
		menu.abrir_historia()


func jugar(opciones: Dictionary) -> void:
	# El tutorial trae sus propias opciones (8 insectos contra 8 muñecos), fuera de lo que deja el menú.
	var tutorial: bool = opciones.get("tutorial", false)
	# Las misiones de la historia también traen las suyas (ver historia.gd).
	var mision: String = opciones.get("historia", "")
	if not tutorial and mision == "":
		opciones = validar(opciones)
	Bitacora.anotar("Partida nueva: %s" % JSON.stringify(opciones))
	if menu:
		remove_child(menu)    # ídem: la partida tiene otras medidas
		menu.queue_free()
		menu = null
	if juego:
		remove_child(juego)   # reintentar o pasar a la siguiente misión
		juego.queue_free()
		juego = null
	Config.POR_EQUIPO = opciones.insectos
	Config.VIDA_BASE = opciones.vida
	Config.TURNO_SEGUNDOS = float(opciones.segundos)
	Config.ARMAS_ACTIVAS = opciones.armas.duplicate()
	Config.ARMAS_USOS = opciones.get("usos", Config.USOS_NORMALES).duplicate()
	Config.usar_colores(range(opciones.jugadores.size()).map(
		func(k: int) -> int: return opciones.jugadores[k].get("color", k)))
	# En línea cada persona tiene nombre: se ve "Kevin (Rojo)" en el turno, los avisos y el final.
	for k in opciones.jugadores.size():
		var nombre: String = opciones.jugadores[k].get("nombre", "")
		if nombre != "":
			Config.NOMBRES_EQUIPO[k] = "%s (%s)" % [nombre, Config.NOMBRES_EQUIPO[k]]
	if mision != "":
		Historia.nombrar_bandos()
	Config.ESTILO_MAPA = opciones.mapa
	Config.TNT_ENTERRADA = opciones.tnt
	# Cómo termina: el agua que sube, la muerte súbita o nada; las dos primeras "a los X segundos".
	var final: String = opciones.get("final", "agua")
	var cuando := int(opciones.agua)
	if cuando == Config.AGUA_AUTO:   # según cuánto suele durar una partida así
		cuando = Config.agua_auto(opciones.jugadores.size(), int(opciones.get("insectos", 3)), int(opciones.get("vida", 100)),
			final == "subita")
	Config.AGUA_DESDE = float(cuando) if final == "agua" else 0.0
	Config.SUBITA_DESDE = float(cuando) if final == "subita" else 0.0
	Config.AGUA_CADA = float(opciones.cada)
	juego = Juego.new()
	juego.name = "Juego"   # el mismo camino en todos los computadores (la red lo usa)
	if opciones.has("semilla"):
		juego.semilla = int(opciones.semilla)
	if red != null and opciones.has("duenos"):
		var pr := PartidaRed.new(juego, opciones.duenos)
		pr.desincronizado.connect(func(n: int) -> void:
			Bitacora.anotar("ERROR la partida en red se desincronizó en el paso %d" % n))
		juego.red = pr
		juego.add_child(pr)
	juego.equipos_bot = opciones.jugadores.map(func(j: Dictionary) -> bool: return j.bot)
	juego.niveles_bot = opciones.jugadores.map(func(j: Dictionary) -> int: return j.nivel)
	# En la partida van alternados: un insecto de cada jugador, y de nuevo.
	var equipos: Array = opciones.get("equipos", [])
	for k in opciones.insectos:
		for equipo in equipos:
			juego.tipos_elegidos.append(equipo[k])
	juego.salir_al_menu.connect(mostrar_menu)
	juego.bots_quietos = tutorial
	juego.presentacion = not tutorial and mision == ""   # paneo y equipos al empezar
	if mision != "":
		juego.equipo_inicial = 0   # en la historia partes tú
	add_child(juego)
	if tutorial:
		juego.add_child(Tutorial.new(juego))
	else:
		juego.add_child(TrofeosPartida.new(juego))
	juego.add_child(Reacciones.new(juego))   # globos, gritos y caras
	if mision != "":
		var m := Mision.new(juego, mision)
		# Diferido: el botón que lo pide es parte de la partida que se va a borrar.
		m.pedir_partida.connect(jugar, CONNECT_DEFERRED)
		m.volver.connect(mostrar_menu.bind(true), CONNECT_DEFERRED)
		juego.add_child(m)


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
	if armas is Array and armas.size() < bien.armas.size():   # de una versión anterior: las nuevas encendidas
		armas = armas + bien.armas.slice(armas.size())
		o.armas = armas
	if not (armas is Array and armas.size() == bien.armas.size() and Menu.hay_arma(armas)):
		malas.append("armas")
		o.armas = bien.armas
	var usos = o.get("usos", bien.usos)
	if usos is Array and usos.size() < bien.usos.size():
		usos = usos + bien.usos.slice(usos.size())
	if not (usos is Array and usos.size() == bien.usos.size()
			and usos.all(func(u) -> bool: return (u is int or u is float) and (u == -1 or (u >= 1 and u <= 99)))):
		malas.append("usos")
		usos = bien.usos
	o.usos = usos.map(func(u) -> int: return int(u))
	for clave in ["insectos", "vida", "segundos", "mapa", "agua", "cada"]:
		var v = o.get(clave)
		var rango: Vector2i = {"insectos": Vector2i(1, 4), "vida": Vector2i(10, 1000), "segundos": Vector2i(5, 300),
			"mapa": Vector2i(0, Config.NOMBRES_MAPA.size() - 1), "agua": Vector2i(Config.AGUA_AUTO, 36000),
			"cada": Vector2i(1, 3600)}[clave]
		if not (v is int or v is float) or v < rango.x or v > rango.y:
			malas.append(clave)
			o[clave] = bien[clave]
	if not o.get("tnt") is bool:
		malas.append("tnt")
		o.tnt = bien.tnt
	if not o.has("final"):
		o.final = "nada" if o.agua == 0 else "agua"   # lo guardado antes: agua 0 era "nunca"
	if not o.final in FINALES:
		malas.append("final")
		o.final = bien.final
	o.erase("subita")   # de la 0.13 en desarrollo
	# Cada jugador: nivel de bot y color que existan (si no, el de por defecto de su lugar).
	for k in o.jugadores.size():
		var j: Dictionary = o.jugadores[k]
		var nivel = j.get("nivel")
		if not nivel is int or nivel < 0 or nivel >= Config.NIVELES.size():
			malas.append("nivel del jugador %d" % (k + 1))
			j.nivel = 1
		var nombre = j.get("nombre", "")
		if not nombre is String:
			malas.append("nombre del jugador %d" % (k + 1))
			j.erase("nombre")
		elif nombre.length() > 12:
			j.nombre = nombre.left(12)
		var color = j.get("color", k)
		if not color is int or color < 0 or color >= Config.PALETA_COLORES.size():
			malas.append("color del jugador %d" % (k + 1))
			j.color = k
	# Los insectos elegidos: uno por insecto de cada jugador, y que existan. Si no, se arman al azar.
	if o.has("equipos"):
		var equipos = o.equipos
		var cuantos: int = o.insectos
		var tipos := Config.NOMBRES.size()
		if not (equipos is Array and equipos.size() == o.jugadores.size() and equipos.all(func(e) -> bool:
				return e is Array and e.size() == cuantos and e.all(func(t) -> bool: return t is int and t >= 0 and t < tipos))):
			malas.append("equipos")
			o.erase("equipos")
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
	opciones.final = "agua"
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
	await _pulsar(["nivel1_mas", "color0_menos", "color1_mas"])
	await _foto(carpeta, "2_jugadores_listos")
	await _pulsar(["siguiente", "pestana_reglas", "insectos_menos", "segundos_mas", "vida_tramo5"])
	await _foto(carpeta, "2_reglas")
	await _pulsar(["pestana_mapa"])
	await _foto(carpeta, "2_mapa", 0.4)
	for n in 3:   # "Cómo termina": agua, muerte súbita y nada; la página no debe cambiar de tamaño
		await _pulsar(["final_mas"])
		await _foto(carpeta, "2_final_%d" % n, 0.3)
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
	await _pulsar(["mapa_mas", "mapa_mas", "pestana_armas"])
	for k in [0, 1, 3, 5, 6, 7, 9, 10, 11, 12]:   # todas las que se eligen: queda sin armas
		await _pulsar(["arma%d" % k])
	print("armas tras desmarcar todas: ", menu.partida.armas, "  colores ",
		menu.partida.jugadores.map(func(j): return Config.PALETA_NOMBRES[j.color]))
	await _foto(carpeta, "2_sin_armas")
	for k in [0, 1, 3, 5, 6, 7, 9, 10, 11, 12]:
		await _pulsar(["arma%d" % k])
	await _foto(carpeta, "2_configurada")
	print("jugadores: ", menu.partida.jugadores.map(func(j): return "bot %d" % j.nivel if j.bot else "persona"),
		"  insectos ", menu.partida.insectos, "  vida ", menu.partida.vida, "  segundos ", menu.partida.segundos)
	await _pulsar(["jugar"])
	await _foto(carpeta, "3_eleccion")
	# El equipo Negro sobre el panel oscuro, para revisar el contraste.
	var color_antes: int = menu.partida.jugadores[0].color
	menu._elegir_color(0, Config.PALETA_NOMBRES.find("Negro"))
	Config.usar_colores(menu._colores())
	menu._elegir_insectos()
	await _foto(carpeta, "3b_eleccion_negro")
	menu._elegir_color(0, color_antes)
	Config.usar_colores(menu._colores())
	menu._elegir_insectos()
	# La Sala: las dos personas eligen en sus columnas; los bots ya están listos.
	await _pulsar(["tipo0", "tipo2"])
	await _foto(carpeta, "3c_sala_a_medias", 0.3)
	await _pulsar(["listo0"])                         # pasa sola a la otra persona
	print("después de Listo, la Sala elige para el jugador ", menu._foco + 1)
	await _pulsar(["tipo3", "tipo1", "listo2"])
	await _foto(carpeta, "3d_sala_lista", 0.3)
	await _pulsar(["batalla"])
	await _foto(carpeta, "3e_a_la_batalla", 1.0)
	var elegidos: Array = menu._sala.equipos()
	await _pulsar(["jugar"])
	await _esperar_juego()
	print("partida: ", juego.equipos_bot, "  mapa ", Config.ANCHO, "  turno ", Config.TURNO_SEGUNDOS)
	print("insectos: ", juego.insectos.map(func(i): return "%d:%s %d" % [i.equipo, Config.NOMBRES[i.tipo], i.vida]))
	var en_juego := []
	for k in elegidos.size():
		en_juego.append(juego.insectos.filter(func(i): return i.equipo == k).map(func(i): return i.tipo))
	print("la partida usa los equipos de la Sala: ", en_juego == elegidos)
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
	await _foto(carpeta, "6a_conquista", 2.6)
	while juego.espera_final > 0.0:   # el panel final aparece después de la celebración
		await get_tree().process_frame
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
	await _foto(carpeta, "6b2_corto", 0.3)
	print("historial corto sin pausa: ", not get_tree().paused)
	_tecla(KEY_H)
	await get_tree().process_frame
	_tecla(KEY_J)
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
	await _pulsar(["control0_mas", "control2_mas", "agregar", "agregar", "agregar", "agregar"])
	await _foto(carpeta, "7_ocho")
	await _pulsar(["siguiente", "pestana_reglas", "insectos_mas", "insectos_mas", "jugar"])
	await _foto(carpeta, "7b_batalla_ocho", 1.2)   # solo bots: directo a ver los equipos
	await _pulsar(["jugar"])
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
	# Si el botón quedó fuera de la pantalla, el clic no llegaría y el recorrido se quedaría esperando.
	if not boton.is_visible_in_tree() or not get_viewport().get_visible_rect().has_point(boton.get_global_rect().get_center()):
		push_error("El botón «%s» no se ve en pantalla" % boton.text)
		get_tree().quit(1)
		return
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


# --- Juego en red: "Jugar en línea" en el menú, o dos ventanas con JUGAR_RED.bat ---

func _entrar_en_linea(direccion: String, nombre: String) -> void:
	abrir_red(direccion, nombre)


## Con `direccion` vacía, este computador es el anfitrión; si no, se une a esa dirección.
## La dirección puede traer el puerto ("algo.playit.gg:12345"); si no, usa Red.PUERTO.
## Las dos cosas llevan a los mismos pasos de "Nueva partida", armados entre todos (menu.gd en red).
func abrir_red(direccion: String, nombre := "") -> void:
	_cerrar_red()
	red = Red.new()
	red.name = "Red"
	add_child(red)
	red.comenzar.connect(_partida_en_red)
	red.fallo.connect(_fallo_de_red)
	chat = Chat.new(red)
	add_child(chat)
	var anfitrion := direccion == ""
	var error := OK
	var texto := ""
	if anfitrion:
		var base := _base_en_red()
		red.sala = SalaRed.nueva(base, nombre if nombre != "" else "Anfitrión")
		error = red.crear(nombre if nombre != "" else "Anfitrión")
		texto = "Se conectan a %s en tu casa, o a la dirección de playit.gg (túnel UDP al puerto %d) desde otra casa." \
			% [", ".join(Red.direcciones()), Red.PUERTO]
	else:
		var donde := Red.separar(direccion)
		error = red.unirse(nombre if nombre != "" else "Invitado", donde[0], donde[1])
	if menu == null:
		mostrar_menu()
	menu.salir_red.connect(cancelar_red)
	menu.jugar_en_red.connect(_empezar_en_red)
	menu.abrir_en_red(red, anfitrion, texto)
	if error != OK:
		menu.problema_en_red("No se pudo abrir el puerto %d: ¿hay otro Insect Ops abierto?" % Red.PUERTO if anfitrion
			else "No se pudo conectar con %s" % direccion)


# Armas, vida y tiempos: los de la última partida del anfitrión (o los de siempre).
func _base_en_red() -> Dictionary:
	return (Menu.ultima if not Menu.ultima.is_empty() else Menu.por_defecto()).duplicate(true)


# Si se corta en la Sala, lo dice la Sala; si se corta jugando, sale un aviso encima de la partida.
func _fallo_de_red(texto: String) -> void:
	if juego == null:
		if menu != null:
			menu.problema_en_red(texto)
		return
	_armar_aviso("%s.\nLa partida en línea no puede seguir." % texto)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


# Un aviso encima de todo, con un botón para volver al menú (o Esc).
func _armar_aviso(texto: String) -> void:
	_caja_espera = CanvasLayer.new()
	_caja_espera.layer = 50
	add_child(_caja_espera)
	var centro := CenterContainer.new()
	centro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_caja_espera.add_child(centro)
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", Estilo.panel(28))
	centro.add_child(panel)
	var columna := VBoxContainer.new()
	columna.add_theme_constant_override("separation", 18)
	panel.add_child(columna)
	_espera = Label.new()
	_espera.text = texto
	_espera.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_espera.add_theme_font_size_override("font_size", 22)
	columna.add_child(_espera)
	var volver := Button.new()
	volver.text = "Volver al menú"
	volver.add_theme_font_size_override("font_size", 20)
	volver.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	Estilo.boton(volver, "volver_red")
	volver.pressed.connect(cancelar_red)
	columna.add_child(volver)


## Deja la Sala (o el aviso) y vuelve al menú, cerrando la conexión.
func cancelar_red() -> void:
	_cerrar_red()
	mostrar_menu()


func _cerrar_red() -> void:
	if chat != null:
		chat.queue_free()
		chat = null
	if _caja_espera != null:
		_caja_espera.queue_free()
		_caja_espera = null
		_espera = null
	if red != null:
		red.cerrar()
		remove_child(red)
		red.queue_free()
		red = null


func _unhandled_input(evento: InputEvent) -> void:
	if _espera != null and evento is InputEventKey and evento.pressed and not evento.echo \
			and evento.physical_keycode == KEY_ESCAPE:
		cancelar_red()


# El anfitrión empieza con lo que dice la Sala: las personas con sus equipos y los bots al azar.
func _empezar_en_red() -> void:
	if red == null or not red.es_anfitrion() or red.sala.get("paso") != "batalla" or not SalaRed.todos_listos(red.sala):
		return
	red.multiplayer.multiplayer_peer.refuse_new_connections = true   # ya empezó: nadie más entra
	red.empezar_partida(SalaRed.opciones(red.sala, randi()))


func _partida_en_red(opciones: Dictionary) -> void:
	if _caja_espera != null:
		_caja_espera.queue_free()
		_caja_espera = null
		_espera = null
	jugar(opciones)
