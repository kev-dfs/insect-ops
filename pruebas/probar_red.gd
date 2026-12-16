extends SceneTree
## Pruebas del juego en red: dos partidas en el mismo programa (anfitrión e invitado) conectadas por
## ENet en este computador. Cada una tiene su propia red (dos "ramas" del árbol), como si fueran dos PC.

const Chat = preload("res://scripts/chat.gd")
const Config = preload("res://scripts/config.gd")
const Juego = preload("res://scripts/juego.gd")
const Partida = preload("res://scripts/partida.gd")
const Armas = preload("res://scripts/armas.gd")
const Red = preload("res://scripts/red.gd")
const PartidaRed = preload("res://scripts/partida_red.gd")
const SalaRed = preload("res://scripts/sala_red.gd")
const Menu = preload("res://scripts/menu.gd")

const PASO := 1.0 / 60.0
const PUERTO := 24699
var fallas := 0


func _initialize() -> void:
	_correr_todo()


func _correr_todo() -> void:
	await process_frame
	var redes := await _conectar()
	if redes.is_empty():
		_fin()
		return
	await _sala(redes[0], redes[1])
	await _chat(redes[0], redes[1])
	await _partida(redes[0], redes[1])
	await _menus(redes[0], redes[1])   # al final: el menú cambia las medidas del mapa
	redes[0].cerrar()
	redes[1].cerrar()
	_fin()


func _fin() -> void:
	print("RESULTADO: ", "TODO BIEN" if fallas == 0 else "%d FALLAS" % fallas)
	quit(1 if fallas > 0 else 0)


func revisar(condicion: bool, que: String) -> void:
	print(("  ok    " if condicion else "  FALLA ") + que)
	if not condicion:
		fallas += 1


# Una rama del árbol con su propia red, como un computador aparte.
func _rama(nombre: String) -> Node:
	var rama := Node.new()
	rama.name = nombre
	root.add_child(rama)
	set_multiplayer(SceneMultiplayer.new(), rama.get_path())
	return rama


func _conectar() -> Array:
	print("Conexión")
	var red_a := Red.new()
	red_a.name = "Red"
	_rama("Anfitrion").add_child(red_a)
	var red_b := Red.new()
	red_b.name = "Red"
	_rama("Invitado").add_child(red_b)
	revisar(red_a.crear("Ana", PUERTO) == OK, "el anfitrión crea la partida")
	var entraron := []
	red_a.entro.connect(func(id: int, nombre: String) -> void: entraron.append([id, nombre]))
	# Lo que se escribe en "Unirse": con o sin puerto, con nombre (como el de playit.gg) o con IP.
	revisar(Red.separar("100.64.1.2") == ["100.64.1.2", Red.PUERTO], "sin puerto, usa el del juego")
	revisar(Red.separar(" algo.playit.gg:12345 ") == ["algo.playit.gg", 12345], "nombre con puerto")
	revisar(Red.separar("https://algo.gg:80/") == ["algo.gg", 80], "aunque lo peguen con https://")
	var donde := Red.separar("localhost:%d" % PUERTO)
	revisar(red_b.unirse("Beto", donde[0], donde[1]) == OK, "el invitado se une a localhost:%d (con nombre)" % PUERTO)
	for k in 300:
		await process_frame
		if not entraron.is_empty() and red_b.nombres.size() == 2:
			break
	revisar(entraron.size() == 1 and entraron[0][1] == "Beto", "el anfitrión ve entrar a Beto")
	revisar(red_b.nombres.get(1, "") == "Ana" and red_a.es_anfitrion() and not red_b.es_anfitrion(),
		"el invitado sabe que el anfitrión es Ana")
	return [red_a, red_b] if entraron.size() == 1 else []


func _esperar(segundos := 0.3) -> void:
	for k in int(segundos * 60):
		await process_frame


# La partida en línea se arma con los mismos pasos de "Nueva partida": quiénes juegan, reglas,
# votar el mapa, elegir insectos y a la batalla. El anfitrión lleva los pasos y pone las reglas.
func _sala(red_a: Node, red_b: Node) -> void:
	print("Sala en línea (los pasos de Nueva partida)")
	revisar(Red.MAXIMO == 5 and SalaRed.MAXIMO == 6, "en línea caben 6 en total: el anfitrión y 5 invitados")
	var id_b: int = red_b.mi_id()
	await _esperar()
	var jugadores: Array = red_b.sala.partida.jugadores
	revisar(jugadores.size() == 3 and jugadores[0].dueno == 1 and jugadores[1].dueno == id_b and jugadores[2].bot
		and jugadores[1].nombre == "Beto", "al conectarse, Beto aparece solo como jugador (antes del bot)")
	revisar(jugadores.map(func(j: Dictionary) -> int: return j.color) == [0, 2, 1], "cada uno con un color distinto")
	# Paso 1: colores y bots.
	red_b.pedir_sala({"que": "color", "k": 1, "color": 0})
	red_b.pedir_sala({"que": "color", "k": 2, "color": 5})
	await _esperar()
	revisar(red_a.sala.partida.jugadores[1].color == 0 and red_a.sala.partida.jugadores[0].color == 2,
		"cada uno cambia su color (si otro lo tenía, se lo cambian)")
	revisar(red_a.sala.partida.jugadores[2].color == 1, "  pero no el de otro")
	var otra: Dictionary = red_a.sala.partida.duplicate(true)
	otra.jugadores.append({"bot": true, "nivel": 2, "color": 7})
	otra.vida = 150
	otra.final = "subita"
	red_b.pedir_sala({"que": "partida", "partida": otra})
	await _esperar()
	revisar(red_a.sala.partida.jugadores.size() == 3 and red_a.sala.partida.vida == 100,
		"un invitado no puede agregar bots ni cambiar las reglas")
	red_a.pedir_sala({"que": "partida", "partida": otra})
	await _esperar()
	jugadores = red_b.sala.partida.jugadores
	revisar(jugadores.size() == 4 and jugadores[3].bot and jugadores[3].nivel == 2 and jugadores[3].equipo.size() == 3
		and red_b.sala.partida.vida == 150 and red_b.sala.partida.final == "subita",
		"el anfitrión agrega un bot difícil (con equipo al azar) y pone las reglas; el invitado lo ve")
	var sin_armas: Dictionary = red_a.sala.partida.duplicate(true)
	sin_armas.armas = sin_armas.armas.map(func(_a: bool) -> bool: return false)
	var sin_beto: Dictionary = red_a.sala.partida.duplicate(true)
	sin_beto.jugadores.remove_at(1)
	revisar(SalaRed.aplicar(red_a.sala, 1, {"que": "partida", "partida": sin_armas}) == red_a.sala
		and SalaRed.aplicar(red_a.sala, 1, {"que": "partida", "partida": sin_beto}) == red_a.sala,
		"  sin armas no vale, y a una persona no se la puede quitar")
	# Los pasos los lleva el anfitrión.
	red_b.pedir_sala({"que": "paso", "paso": "mapa"})
	await _esperar()
	revisar(red_a.sala.paso == "jugadores", "el invitado no cambia de paso")
	red_a.pedir_sala({"que": "paso", "paso": "mapa"})
	red_b.pedir_sala({"que": "votar", "mapa": 4})
	red_a.pedir_sala({"que": "votar", "mapa": 4})
	red_b.pedir_sala({"que": "votar", "mapa": 99})
	await _esperar()
	revisar(red_b.sala.paso == "mapa" and SalaRed.conteo(red_a.sala)[4] >= 2,
		"todos votan el mapa y todos ven los votos (un mapa que no existe no vale)")
	red_a.pedir_sala({"que": "paso", "paso": "insectos"})
	await _esperar()
	revisar(red_b.sala.partida.mapa == 4 or SalaRed.conteo(red_b.sala)[red_b.sala.partida.mapa] >= 2,
		"al pasar a elegir insectos queda el mapa más votado (%s)" % Config.NOMBRES_MAPA[red_b.sala.partida.mapa])
	# Paso de insectos: cada uno arma solo su columna.
	for tipo in [2, 2, 5, 1]:
		red_b.pedir_sala({"que": "elegir", "tipo": tipo})
	await _esperar()
	revisar(red_a.sala.partida.jugadores[1].equipo == [2, 2, 5], "el invitado elige 3 (el cuarto no cabe)")
	red_b.pedir_sala({"que": "listo"})
	for tipo in [0, 3, 7]:
		red_a.pedir_sala({"que": "elegir", "tipo": tipo})
	await _esperar()
	revisar(not SalaRed.todos_listos(red_a.sala), "con el anfitrión sin marcar Listo, no se puede seguir")
	red_a.pedir_sala({"que": "paso", "paso": "batalla"})
	red_a.pedir_sala({"que": "listo"})
	await _esperar()
	revisar(red_a.sala.paso == "insectos" and SalaRed.todos_listos(red_b.sala),
		"no se pasa a la batalla sin todos listos; ya listos, el invitado lo ve")
	red_a.pedir_sala({"que": "paso", "paso": "batalla"})
	await _esperar()
	var o := SalaRed.opciones(red_a.sala, 42)
	revisar(red_b.sala.paso == "batalla" and o.jugadores.size() == 4 and o.equipos[0] == [0, 3, 7]
		and o.equipos[1] == [2, 2, 5] and o.jugadores[1].nombre == "Beto" and o.duenos == ["1", str(id_b), "", ""]
		and o.vida == 150 and o.final == "subita" and o.semilla == 42,
		"la partida sale con los nombres, colores, equipos, bots y reglas de la sala")
	revisar(SalaRed.aplicar(red_a.sala, 99, {"que": "elegir", "tipo": 1}) == red_a.sala,
		"alguien que no está en la sala no cambia nada")
	var menos: Dictionary = red_a.sala.partida.duplicate(true)
	menos.insectos = 2
	red_a.pedir_sala({"que": "partida", "partida": menos})
	await _esperar()
	jugadores = red_b.sala.partida.jugadores
	revisar(jugadores[1].equipo == [2, 2] and jugadores[3].equipo.size() == 2,
		"con menos insectos, los equipos se recortan (y los bots sortean de nuevo)")
	# Quien se va, sale de la lista; si cabe alguien más y está lleno de bots, sale un bot.
	var s := SalaRed.sincronizar(red_a.sala, {1: "Ana"})
	revisar(s.partida.jugadores.size() == 3 and SalaRed.lugar_de(s, id_b) < 0, "si Beto se va, sale de la lista")
	var lleno: Dictionary = SalaRed.nueva({}, "Ana")
	lleno = SalaRed.sincronizar(lleno, {1: "Ana", 2: "B", 3: "C", 4: "D", 5: "E"})
	revisar(lleno.partida.jugadores.size() == 6, "con 5 personas y un bot son 6")
	lleno = SalaRed.sincronizar(lleno, {1: "Ana", 2: "B", 3: "C", 4: "D", 5: "E", 6: "F"})
	revisar(lleno.partida.jugadores.size() == 6 and lleno.partida.jugadores.all(func(j: Dictionary) -> bool: return not j.bot),
		"  y si entra una sexta persona, el bot le deja el lugar")
	# Empates en la votación: sale uno de los empatados.
	var votos: Dictionary = SalaRed.nueva({}, "Ana")
	votos.partida.jugadores[0].voto = 0
	votos.partida.jugadores[1].voto = 2
	var salen := {}
	for suerte in 20:
		salen[SalaRed.ganador(votos, suerte)] = true
	revisar(salen.keys().size() == 2 and salen.has(0) and salen.has(2), "con empate sale uno de los empatados")
	votos.partida.jugadores[0].voto = -1
	votos.partida.jugadores[1].voto = -1
	votos.partida.mapa = 3
	revisar(SalaRed.ganador(votos, 1) == 3, "sin votos queda el mapa que traía")
	# Lo que el anfitrión eligió la vez anterior sirve de partida (si vale).
	var base := SalaRed.nueva({"vida": 175, "segundos": 7, "final": "nada"}, "Ana")
	revisar(base.partida.vida == 175 and base.partida.segundos == 30 and base.partida.final == "nada",
		"la sala parte con las reglas de la última partida del anfitrión (lo que no vale, como siempre)")


# Las pantallas: en línea se ven las mismas de "Nueva partida"; el invitado ve todo pero solo toca lo suyo.
func _menus(red_a: Node, red_b: Node) -> void:
	print("Pantallas en línea (las de Nueva partida)")
	red_a.pedir_sala({"que": "paso", "paso": "jugadores"})
	await _esperar()
	var menu_a := Menu.new()
	red_a.get_parent().add_child(menu_a)
	var menu_b := Menu.new()
	red_b.get_parent().add_child(menu_b)
	var avisos := []
	menu_a.jugar_en_red.connect(func() -> void: avisos.append("jugar"))
	menu_a.abrir_en_red(red_a, true, "Se conectan a 1.2.3.4")
	menu_b.abrir_en_red(red_b, false)
	await process_frame
	var yo_b := SalaRed.lugar_de(red_b.sala, red_b.mi_id())
	revisar(menu_b.botones.has("color%d_mas" % yo_b) and not menu_b.botones["color%d_mas" % yo_b].disabled
		and menu_b.botones["agregar"].disabled and not menu_b.botones.has("siguiente"),
		"paso 1 igual que en local: el invitado cambia su color, pero no agrega bots ni sigue")
	revisar(not menu_a.botones["agregar"].disabled and not menu_a.botones["siguiente"].disabled
		and menu_a.botones["color%d_mas" % yo_b].disabled, "el anfitrión agrega bots y sigue, pero no cambia el color de otro")
	menu_a.botones["agregar"].pressed.emit()
	await _esperar()
	revisar(red_b.sala.partida.jugadores.size() == 5 and menu_b.partida.jugadores.size() == 5,
		"el anfitrión agrega un bot desde su pantalla y el invitado lo ve")
	menu_b.botones["color%d_mas" % yo_b].pressed.emit()
	await _esperar()
	revisar(red_a.sala.partida.jugadores[yo_b].color != menu_a.partida.jugadores[0].color, "el invitado cambia su color")
	menu_a.botones["siguiente"].pressed.emit()
	await _esperar()
	revisar(red_b.sala.paso == "reglas" and menu_b.botones.has("vida_mas") and menu_b.botones["vida_mas"].disabled
		and menu_b.botones["arma0"].disabled, "paso 2: el invitado ve las reglas sin poder tocarlas")
	var vida: int = red_a.sala.partida.vida
	menu_a.botones["vida_mas"].pressed.emit()
	await _esperar()
	revisar(red_b.sala.partida.vida == vida + 25 and menu_b.partida.vida == vida + 25,
		"el anfitrión sube la vida en su pantalla y le llega al invitado")
	menu_a.botones["siguiente"].pressed.emit()
	await _esperar()
	revisar(menu_b.botones.has("voto2") and not menu_b.botones["voto2"].disabled, "paso 3: votar el mapa")
	menu_b.botones["voto2"].pressed.emit()
	await _esperar()
	revisar(red_a.sala.partida.jugadores[yo_b].voto == 2, "  el voto del invitado llega")
	menu_a.botones["siguiente"].pressed.emit()
	await _esperar()
	revisar(red_b.sala.paso == "insectos" and not menu_b.botones["quitar%d_0" % yo_b].disabled
		and not menu_b.botones["listo%d" % yo_b].disabled and menu_b.botones["listo0"].disabled,
		"paso 4: cada uno elige sus insectos en su columna (la del anfitrión no la toca)")
	for n in 2:
		while not red_b.sala.partida.jugadores[yo_b].equipo.is_empty():
			menu_b.botones["quitar%d_0" % yo_b].pressed.emit()
			await _esperar(0.1)
	for n in red_b.sala.partida.insectos:
		menu_b.botones["tipo3"].pressed.emit()
		await _esperar(0.1)
	menu_b.botones["listo%d" % yo_b].pressed.emit()
	await _esperar()
	revisar(red_a.sala.partida.jugadores[yo_b].equipo.all(func(t: int) -> bool: return t == 3)
		and red_a.sala.partida.jugadores[yo_b].listo, "el invitado arma su equipo desde su pantalla y marca ¡Listo!")
	if not red_a.sala.partida.jugadores[0].listo:
		while red_a.sala.partida.jugadores[0].equipo.size() < red_a.sala.partida.insectos:
			menu_a.botones["tipo0"].pressed.emit()
			await _esperar(0.1)
		menu_a.botones["listo0"].pressed.emit()
		await _esperar()
	menu_a.botones["batalla"].pressed.emit()
	await _esperar()
	revisar(red_b.sala.paso == "batalla" and not menu_a.botones["jugar"].disabled, "paso 5: a la batalla, todos ven los equipos")
	menu_a.botones["jugar"].pressed.emit()
	revisar(avisos == ["jugar"] and Menu.ultima.vida == vida + 25, "¡Jugar! avisa para empezar y guarda las reglas del anfitrión")
	menu_a.queue_free()
	menu_b.queue_free()
	await process_frame


# El chat: lo que escribe uno le llega a todos con su nombre, también la ventana con la barra y sus botones.
func _chat(red_a: Node, red_b: Node) -> void:
	print("Chat")
	var oidos := {"a": [], "b": []}
	red_a.mensaje.connect(func(id: int, t: String) -> void: oidos.a.append([id, t]))
	red_b.mensaje.connect(func(id: int, t: String) -> void: oidos.b.append([id, t]))
	var chat_b := Chat.new(red_b)
	root.add_child(chat_b)
	red_b.decir("  hola  ")
	red_a.decir("¡Buena!")
	red_b.decir("   ")
	red_b.decir("x".repeat(200))
	await _esperar()
	var id_b: int = red_b.mi_id()
	revisar(oidos.a.size() == 3 and oidos.a.has([id_b, "hola"]) and oidos.a.has([1, "¡Buena!"]),
		"el mensaje del invitado y el del anfitrión les llegan a los dos, con quién lo dijo")
	revisar(oidos.b == oidos.a, "y en el mismo orden")
	revisar(oidos.a.back()[1].length() == Red.LARGO_MENSAJE, "los mensajes vacíos no salen y los largos se cortan")
	revisar(chat_b.lineas() == 3, "la ventana del chat muestra los 3")
	chat_b.abrir()
	await process_frame
	revisar(chat_b.abierto() and chat_b.get_viewport().gui_get_focus_owner() == chat_b.campo, "T abre la barra lista para escribir")
	chat_b.botones["rapido2"].pressed.emit()
	await _esperar()
	revisar(not chat_b.abierto() and oidos.a.back() == [id_b, "Jajaja"], "un mensaje rápido se manda con un clic y cierra la barra")
	chat_b.queue_free()


func _juego(rama: Node, red: Node, duenos: Array) -> Juego:
	var juego := Juego.new()
	juego.name = "Juego"
	juego.equipos_bot = duenos.map(func(d: String) -> bool: return d == "")
	juego.niveles_bot = [1, 1, 1]
	juego.semilla = 77
	var pr := PartidaRed.new(juego, duenos)
	juego.red = pr
	juego.add_child(pr)
	rama.add_child(juego)
	juego.set_physics_process(false)
	juego.set_process(false)
	return juego


func _partida(red_a: Node, red_b: Node) -> void:
	print("Partida paso a paso a la par (anfitrión, invitado y un bot)")
	Config.POR_EQUIPO = 1
	Config.TURNO_SEGUNDOS = 12.0
	Config.ARMAS_ACTIVAS = [true, true, true, true, true, true, true, true, true, true, true, true, true]
	var duenos := ["1", str(red_b.mi_id()), ""]
	var a := _juego(red_a.get_parent(), red_a, duenos)
	var b := _juego(red_b.get_parent(), red_b, duenos)
	revisar(a.huella() == b.huella(), "las dos islas y los insectos parten iguales")
	var pr_a: PartidaRed = a.red
	var pr_b: PartidaRed = b.red
	# Cada persona, en su turno: camina, elige bazuca, carga y dispara.
	var turnos_vistos := {}
	var movio_invitado := false
	var inicio_invitado := Vector3.ZERO
	var reloj := 0.0
	var tiro := 0
	for k in 60 * 60:
		var juegos := [a, b]
		var quien: Juego = null
		for j: Juego in juegos:
			if j.me_toca():
				quien = j
		if quien != null and quien.partida.puede_atacar():
			var yo := quien.partida.actual()
			if not turnos_vistos.has(quien.activo):
				turnos_vistos[quien.activo] = true
				reloj = 0.0
				tiro = 0
				if quien == b:
					inicio_invitado = yo.pos
			reloj += PASO
			quien.direccion_forzada = Vector2.UP if reloj < 1.0 else Vector2.ZERO
			if reloj >= 1.2 and tiro == 0:
				tiro = 1
				quien.pedir(["arma", Armas.Arma.BAZUCA])
				quien.pedir(["apretar"])
			elif reloj >= 1.8 and tiro == 1:
				tiro = 2
				quien.pedir(["soltar"])
		a._physics_process(PASO)
		b._physics_process(PASO)
		if b.me_toca() and b.partida.actual().pos.distance_to(inicio_invitado) > 1.0:
			movio_invitado = true
		await process_frame
		if turnos_vistos.size() >= 3 and a.partida.fase == Partida.Fase.APUNTAR and a.activo == 0 \
				and a.registro.lineas.size() > 6:
			break
	# El invitado se pone al día con todo lo que le llegó.
	for k in 120:
		await process_frame
		b._physics_process(PASO)
		if pr_b.pasos == pr_a.pasos:
			break
	revisar(pr_a.pasos > 300 and pr_b.pasos == pr_a.pasos, "el invitado dio los mismos pasos que el anfitrión (%d)" % pr_a.pasos)
	revisar(movio_invitado, "el insecto del invitado caminó con su mando, en las dos pantallas")
	var disparos_a := a.registro.lineas.filter(func(l: Dictionary) -> bool: return l.texto.contains("bazuca")).size()
	revisar(disparos_a >= 1, "hubo disparos de bazuca (%d líneas en el historial)" % disparos_a)
	revisar(a.huella() == b.huella() and pr_b.desfases == 0,
		"las dos partidas calcularon exactamente lo mismo (huella igual, %d desfases)" % pr_b.desfases)
	revisar(a.registro.lineas.map(func(l: Dictionary) -> String: return l.texto)
		== b.registro.lineas.map(func(l: Dictionary) -> String: return l.texto),
		"el historial es igual en las dos pantallas (%d líneas)" % a.registro.lineas.size())
	var vidas_a := a.insectos.map(func(i) -> int: return i.vida)
	var vidas_b := b.insectos.map(func(i) -> int: return i.vida)
	revisar(vidas_a == vidas_b, "las vidas coinciden: %s" % [vidas_a])
	# El invitado "se va": desde el próximo paso su equipo lo juega un bot, igual en las dos pantallas.
	pr_a._se_fue(red_b.mi_id())
	var turnos_bot := {}
	for k in 60 * 40:
		a._physics_process(PASO)
		b._physics_process(PASO)
		if a.partida.actual().equipo == 1 and a.partida.fase == Partida.Fase.APUNTAR:
			turnos_bot[a.activo] = true
		await process_frame
		if turnos_bot.size() >= 1 and a.partida.actual().equipo == 0 and a.partida.fase == Partida.Fase.APUNTAR:
			break
	for k in 120:
		await process_frame
		b._physics_process(PASO)
		if pr_b.pasos == pr_a.pasos:
			break
	revisar(a.equipos_bot[1] and b.equipos_bot[1] and pr_b.duenos[1] == "", "el equipo del que se fue pasa a ser bot en las dos pantallas")
	revisar(not b.me_toca() and turnos_bot.size() >= 1, "el bot jugó su turno y el invitado ya no lo controla")
	revisar(a.registro.lineas.any(func(l: Dictionary) -> bool: return l.texto.contains("se desconectó")),
		"el historial dice que se desconectó")
	revisar(a.huella() == b.huella() and pr_b.desfases == 0, "y siguen calculando lo mismo (%d desfases)" % pr_b.desfases)
	a.queue_free()
	b.queue_free()
	await process_frame
