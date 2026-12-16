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


# La Sala en línea: cada uno elige sus insectos, el anfitrión pone las reglas y empieza con todos listos.
func _sala(red_a: Node, red_b: Node) -> void:
	print("Sala en línea")
	revisar(Red.MAXIMO == 5 and SalaRed.MAXIMO == 6, "en línea caben 6 en total: el anfitrión y 5 invitados")
	var seis := {1: "a", 2: "b", 3: "c", 4: "d", 5: "e", 6: "f"}
	var sala_llena := SalaRed.nueva()
	sala_llena.bots = 3
	revisar(SalaRed.bots(sala_llena, seis) == 0 and SalaRed.bots(sala_llena, {1: "a", 2: "b", 3: "c", 4: "d"}) == 2,
		"  y los bots solo llenan hasta 6")
	# Las reglas de la partida: las elige el anfitrión y van a la partida.
	var con_reglas := SalaRed.nueva(3, 1, {"vida": 150, "final": "subita", "agua": 300})
	revisar(con_reglas.reglas.vida == 150 and con_reglas.reglas.final == "subita", "la sala parte con las reglas del anfitrión")
	var dos := {1: "a", 2: "b"}
	var otras: Dictionary = con_reglas.reglas.duplicate(true)
	otras.segundos = 45
	otras.armas[Armas.Arma.BAZUCA] = false
	revisar(SalaRed.aplicar(con_reglas, dos, 2, {"que": "reglas", "reglas": otras}).reglas.segundos == 30,
		"  un invitado no las puede cambiar")
	var cambiada := SalaRed.aplicar(con_reglas, dos, 1, {"que": "reglas", "reglas": otras})
	revisar(cambiada.reglas.segundos == 45 and not cambiada.reglas.armas[Armas.Arma.BAZUCA], "  el anfitrión sí")
	var sin_armas: Dictionary = otras.duplicate(true)
	sin_armas.armas = sin_armas.armas.map(func(_a: bool) -> bool: return false)
	revisar(SalaRed.aplicar(cambiada, dos, 1, {"que": "reglas", "reglas": sin_armas}).reglas.armas == cambiada.reglas.armas,
		"  sin ninguna arma no vale")
	var con := SalaRed.opciones(cambiada, dos, {"vida": 100, "segundos": 30, "armas": [], "usos": []}, 7)
	revisar(con.vida == 150 and con.segundos == 45 and con.final == "subita" and con.agua == 300 and not con.armas[Armas.Arma.BAZUCA],
		"  y la partida se arma con ellas")
	var id_b: int = red_b.mi_id()
	await _esperar()
	revisar(red_b.sala.get("insectos", 0) == 3, "al entrar, el invitado recibe la sala del anfitrión")
	for tipo in [2, 2, 5, 1]:
		red_b.pedir_sala({"que": "agregar", "tipo": tipo})
	await _esperar()
	revisar(red_a.sala.elecciones.get(id_b, []) == [2, 2, 5], "el invitado elige 3 (el cuarto no cabe)")
	red_b.pedir_sala({"que": "regla", "clave": "bots", "valor": 5})
	await _esperar()
	revisar(red_a.sala.bots == 1, "el invitado no puede cambiar las reglas")
	red_b.pedir_sala({"que": "listo"})
	for tipo in [0, 3, 7]:
		red_a.pedir_sala({"que": "agregar", "tipo": tipo})
	await _esperar()
	revisar(not SalaRed.se_puede_empezar(red_a.sala, red_a.nombres), "con el anfitrión sin marcar Listo, no se puede empezar")
	red_a.pedir_sala({"que": "regla", "clave": "bots", "valor": 0})
	red_a.pedir_sala({"que": "listo"})
	await _esperar()
	revisar(SalaRed.se_puede_empezar(red_b.sala, red_b.nombres), "todos listos: se puede empezar (y el invitado lo ve)")
	var o := SalaRed.opciones(red_a.sala, red_a.nombres, {"armas": [true], "vida": 100}, 42)
	revisar(o.jugadores.size() == 2 and o.equipos == [[0, 3, 7], [2, 2, 5]] and o.jugadores[1].nombre == "Beto"
		and o.duenos == ["1", str(id_b)], "la partida sale con los nombres y equipos elegidos, sin bots")
	red_a.pedir_sala({"que": "regla", "clave": "insectos", "valor": 2})
	await _esperar()
	revisar(red_b.sala.elecciones[id_b] == [2, 2] and red_b.sala.listos.is_empty(),
		"con menos insectos, los equipos se recortan y hay que marcar Listo de nuevo")
	revisar(SalaRed.aplicar(red_a.sala, red_a.nombres, 99, {"que": "agregar", "tipo": 1}) == red_a.sala,
		"alguien que no está en la sala no cambia nada")
	# Votación del mapa: personas por la red; los bots traen su voto.
	red_b.pedir_sala({"que": "votar", "mapa": 4})
	red_a.pedir_sala({"que": "votar", "mapa": 4})
	red_b.pedir_sala({"que": "votar", "mapa": 99})
	await _esperar()
	revisar(red_a.sala.votos.get(id_b) == 4 and red_b.sala.votos.get(1) == 4, "cada uno vota y todos ven los votos (un mapa que no existe no vale)")
	revisar(SalaRed.opciones(red_a.sala, red_a.nombres, {"armas": [true], "vida": 100}, 5).mapa == 4,
		"la partida sale en el mapa más votado")
	var falsa := {1: "Ana", 7: "Beto"}
	var s := SalaRed.nueva(2, 1)
	s.bots = 2
	s.votos_bots = [2, 0, 5, 5, 5, 5]
	s = SalaRed.aplicar(s, falsa, 1, {"que": "votar", "mapa": 0})
	s = SalaRed.aplicar(s, falsa, 7, {"que": "votar", "mapa": 2})
	var conteo := SalaRed.conteo(s, falsa)
	revisar(conteo[0] == 2 and conteo[2] == 2 and conteo[5] == 0, "cuentan solo los bots que juegan (los 2 primeros): %s" % [conteo])
	var salen := {}
	for semilla in 20:
		salen[SalaRed.ganador(s, falsa, semilla)] = true
	revisar(salen.keys().size() == 2 and salen.has(0) and salen.has(2), "con empate sale uno de los empatados, según la semilla")
	var sin_votos := SalaRed.nueva(2, 3)
	sin_votos.bots = 0
	revisar(SalaRed.ganador(sin_votos, falsa, 1) == 3, "sin votos queda el mapa de la sala")
	revisar(not SalaRed.sacar(s, 7).votos.has(7), "si alguien se va, su voto también")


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
