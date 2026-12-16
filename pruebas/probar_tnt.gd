extends SceneTree
## Pruebas de dejar TNT, la TNT que cae, la explosión del que queda fuera,
## los colores a elección y los bazucazos hasta el agua.

const Config = preload("res://scripts/config.gd")
const Mapa = preload("res://scripts/mapa.gd")
const Insecto = preload("res://scripts/insecto.gd")
const Armas = preload("res://scripts/armas.gd")
const Bot = preload("res://scripts/bot.gd")
const Juego = preload("res://scripts/juego.gd")
const Menu = preload("res://scripts/menu.gd")
const Partida = preload("res://scripts/partida.gd")

const PASO := 1.0 / 60.0

var fallas := 0


func _initialize() -> void:
	_correr_todo()


func _correr_todo() -> void:
	await process_frame
	_hasta_el_agua()
	_gravedad()
	_lugar()
	_bot()
	await _dejar()
	await _mina_en_orden()
	await _escopeta_final()
	await _muerte()
	await _camara_muertes()
	_camara_libre()
	await _cadena()
	await _colores()
	print("RESULTADO: ", "TODO BIEN" if fallas == 0 else "%d FALLAS" % fallas)
	quit(1 if fallas > 0 else 0)


func revisar(condicion: bool, que: String) -> void:
	print(("  ok    " if condicion else "  FALLA ") + que)
	if not condicion:
		fallas += 1


func _piso() -> Mapa:
	Config.ANCHO = 48
	var m := Mapa.new()
	for x in range(4, 44):
		for z in range(4, 44):
			m.poner(Vector3i(x, 0, z), Mapa.PIEDRA)
	return m


func _en(x: float, z: float, equipo := 0) -> Insecto:
	var i := Insecto.new(Config.Tipo.HORMIGA, equipo, Vector3(x, 1.001, z))
	i.en_suelo = true
	return i


func _nadie(_c: Vector3i) -> bool:
	return false


func _hasta_el_agua() -> void:
	print("La base no es indestructible")
	Config.ANCHO = 56
	for estilo in Mapa.Estilo.AL_AZAR:
		Config.ESTILO_MAPA = estilo
		var m := Mapa.new()
		m.generar(5)
		var alto := m.altura(28, 28)
		var tiros := 0
		while m.altura(28, 28) > 0 and tiros < 20:
			Armas.explotar(m, [], Vector3(28.5, m.altura(28, 28), 28.5))
			tiros += 1
		var i := _en(28.5, 28.5)
		i.pos.y = alto + 0.01
		for k in 600:
			i.avanzar(PASO, m)
		revisar(i.al_agua and tiros <= 8, "%s: %d bazucazos en el centro y el que está ahí cae al agua" % [
			Config.NOMBRES_MAPA[estilo], tiros])
	Config.ESTILO_MAPA = Mapa.Estilo.COLINAS


func _gravedad() -> void:
	print("La TNT no flota")
	var m := _piso()
	var arriba := Vector3i(10, 5, 10)
	m.poner(arriba, Mapa.TNT)
	m.poner(arriba + Vector3i.UP, Mapa.TNT)
	for k in 10:
		m.caer_tnt(_nadie)
	revisar(m.tipo(Vector3i(10, 1, 10)) == Mapa.TNT and m.tipo(Vector3i(10, 2, 10)) == Mapa.TNT
		and m.tnts.size() == 2, "baja hasta el suelo, y una queda sobre la otra")
	m.poner(Vector3i(10, 0, 10), Mapa.AIRE)
	var al_agua := 0
	for k in 10:
		al_agua += m.caer_tnt(_nadie).al_agua.size()
	revisar(al_agua == 2 and m.tnts.is_empty(), "si le sacan el piso, cae al agua")

	var yo := _en(20.5, 20.5)
	m.poner(Vector3i(20, 4, 20), Mapa.TNT)
	for k in 10:
		m.caer_tnt(func(c: Vector3i) -> bool: return Armas.hay_insecto([yo], c))
	revisar(m.tipo(Vector3i(20, 2, 20)) == Mapa.TNT, "sobre un insecto se queda encima, sin atraparlo")


func _lugar() -> void:
	print("Dónde se puede dejar")
	var m := _piso()
	var yo := _en(10.5, 10.5)
	var boca := yo.pos + Vector3.UP * Armas.BOCA
	var cerca: Variant = Armas.lugar_tnt(m, [yo], boca, Vector3(12.5, 1.0, 10.5) - boca)
	revisar(cerca == Vector3i(12, 1, 10), "apoyada en el suelo que se apunta (%s)" % str(cerca))
	var aire: Variant = Armas.lugar_tnt(m, [yo], boca, Vector3(1, 1, 0))
	revisar(aire != null and (aire as Vector3i).y >= 3, "o en el aire, para que caiga (%s)" % str(aire))
	revisar(Armas.lugar_tnt(m, [yo], boca, Vector3.DOWN) == null, "no sobre uno mismo")


func _bot() -> void:
	print("El bot y la TNT")
	var m := _piso()
	var yo := _en(10.5, 10.5)
	var rival := _en(20.5, 10.5, 1)
	var solo := Bot.valorar(Vector3(22.0, 1.2, 10.5), yo, [yo, rival], m, Vector3(22.0, 1.3, 10.5))
	m.poner(Vector3i(21, 1, 10), Mapa.TNT)
	var con := Bot.valorar(Vector3(22.0, 1.2, 10.5), yo, [yo, rival], m, Vector3(22.0, 1.3, 10.5))
	revisar(con > solo, "sabe que puede detonar la que está a la vista (%.0f contra %.0f)" % [con, solo])

	Config.ARMAS_ACTIVAS = [false, false, true, false, false, true]   # la TNT ya no se elige: deja la mina
	m = _piso()
	rival = _en(13.5, 10.5, 1)
	var bot := Bot.new()
	bot.nuevo_turno()
	var orden := {}
	for k in 900:
		orden = bot.actualizar(PASO, yo, m, [yo, rival])
		if orden.has("mina") or orden.has("tnt") or orden.get("pasar", false):
			break
		yo.avanzar(PASO, m, orden.get("direccion", Vector2.ZERO))
	revisar(orden.has("mina") and not orden.has("tnt"), "con el rival a mano y sin otra arma, le deja una mina (no TNT)")
	Config.ARMAS_ACTIVAS = [true, true, true]


# Partida de 2 personas sobre un piso plano.
func _plana() -> Juego:
	Config.ANCHO = 48
	Config.POR_EQUIPO = 2
	var juego := Juego.new()
	juego.equipos_bot = [false, false]
	juego.tipos_elegidos = [2, 2, 2, 2]
	juego.equipo_inicial = 0
	root.add_child(juego)
	juego.set_physics_process(false)
	juego.set_process(false)
	juego.nueva_partida(3, juego.tipos_elegidos.duplicate())
	for x in Config.ANCHO:
		for z in Config.ANCHO:
			for y in Config.ALTO:
				juego.mapa.poner(Vector3i(x, y, z), Mapa.PIEDRA if y == 0 else Mapa.AIRE)
	for k in juego.insectos.size():
		var i: Insecto = juego.insectos[k]
		i.pos = Vector3(10.5 + 8 * k, 1.001, 10.5)
		i.en_suelo = true
	_avanzar(juego, 2.0)
	return juego


# Un cerro entre la explosión y la toma de siempre: la cámara busca otro lado desde donde se vea.
func _camara_libre() -> void:
	print("Cámara sin cerros delante")
	var juego := _plana()
	var punto := Vector3(24.5, 1.0, 24.5)
	revisar(juego.vista_libre(punto, punto + Vector3(5, 6, 5)).is_equal_approx(punto + Vector3(5, 6, 5)),
		"sin nada delante, usa la toma pedida")
	for x in range(26, 31):
		for z in range(26, 31):
			for y in range(1, 12):
				juego.mapa.poner(Vector3i(x, y, z), Mapa.TIERRA)
	var p := juego.vista_libre(punto, punto + Vector3(5, 6, 5))
	var ojo := punto + Vector3.UP * 0.5
	revisar(juego.mapa.rayo(ojo, p - ojo, (p - ojo).length()).is_empty() and not juego.mapa.solido(Vector3i(p.floor())),
		"con un cerro delante, la cámara se va a otro lado y la explosión se ve (%s)" % str(p))
	juego.queue_free()


func _avanzar(juego: Juego, segundos: float) -> void:
	for k in int(segundos / PASO):
		juego._physics_process(PASO)


func _historial(juego: Juego) -> String:
	var sin := RegEx.create_from_string("\\[/?color[^\\]]*\\]")
	return "\n".join(juego.registro.lineas.map(
		func(l: Dictionary) -> String: return sin.sub(l.texto, "", true)))


func _dejar() -> void:
	print("Dejar la TNT en una partida")
	var juego := _plana()
	juego._elegir_arma(Armas.Arma.TNT)
	revisar(juego.arma != Armas.Arma.TNT, "la TNT ya no se elige como arma")
	var yo := juego.partida.actual()
	var celda := Vector3i(floori(yo.pos.x) + 2, 4, floori(yo.pos.z))
	juego.partida.atacar()
	juego._dejar_tnt(celda)
	revisar(juego.partida.fase == Partida.Fase.RETIRADA, "cuenta como el ataque del turno")
	_avanzar(juego, 1.0)
	revisar(juego.mapa.tipo(Vector3i(celda.x, 1, celda.z)) == Mapa.TNT, "dejada en el aire, cae al suelo")
	revisar("dejó una TNT" in _historial(juego), "queda en el historial")
	juego.queue_free()
	await process_frame


# La mina recién dejada: primero se arma (2 s) y, si hay un rival encima, salta y se mira;
# recién después parte la retirada. Mientras se arma, ya se puede ir alejando.
func _mina_en_orden() -> void:
	print("Mina: primero se arma, después la retirada")
	var juego := _plana()
	var yo := juego.partida.actual()
	var rival: Insecto = juego.insectos.filter(func(i: Insecto) -> bool: return i.equipo != yo.equipo)[0]
	var celda := Vector3i(floori(yo.pos.x) + 1, 1, floori(yo.pos.z))
	rival.pos = Vector3(celda.x + 0.5, 1.001, celda.z + 1.2)
	juego.partida.atacar()
	juego._dejar_mina(celda)
	_avanzar(juego, 1.0)
	revisar(juego.partida.fase == Partida.Fase.DISPARO and juego.mapa.minas.has(celda) and juego._suceso > 0.0
		and juego.partida.puede_moverse(), "al dejarla, la cámara la mira mientras se arma (sin retirada todavía; ya te puedes alejar)")
	var vida := rival.vida
	var vio_salto := false
	var en_retirada_antes := false
	for k in int(6.0 / PASO):
		juego._physics_process(PASO)
		if rival.vida < vida and not vio_salto:
			vio_salto = true
			en_retirada_antes = juego.partida.fase == Partida.Fase.RETIRADA
		if vio_salto and juego.partida.fase == Partida.Fase.RETIRADA:
			break
	revisar(vio_salto and not en_retirada_antes and yo.vivo,
		"con el rival encima salta antes de la retirada, y no por quien la dejó (rival: %d)" % rival.vida)
	revisar(juego.partida.fase == Partida.Fase.RETIRADA and juego.partida.retirada > Config.RETIRADA_SEGUNDOS - 0.1,
		"  y recién después vienen los 3 s para escapar")
	juego.queue_free()
	await process_frame


# Si el primer escopetazo deja fuera al último rival, la partida termina sin esperar el segundo.
func _escopeta_final() -> void:
	print("Escopeta: el primer tiro puede ganar la partida")
	var juego := _plana()
	var yo := juego.partida.actual()
	var rivales: Array = juego.insectos.filter(func(i: Insecto) -> bool: return i.equipo != yo.equipo)
	var ultimo: Insecto = rivales[0]
	for i: Insecto in rivales:
		if i != ultimo:
			i.vida = 0
			i.vivo = false
	ultimo.vida = 1
	ultimo.pos = yo.pos + Vector3(3.0, 0.0, 0.0)
	juego._ejecutar(Armas.Arma.ESCOPETA, ultimo.caja().get_center())
	for k in int(12.0 / PASO):
		juego._physics_process(PASO)
		if juego.partida.fase == Partida.Fase.FIN:
			break
	revisar(juego.partida.fase == Partida.Fase.FIN and juego.partida.escopetazos == 1,
		"un solo tiro dejó fuera al último y la partida terminó")
	juego.queue_free()
	await process_frame


func _muerte() -> void:
	print("El que queda fuera en tierra explota")
	var juego := _plana()
	var cae: Insecto = juego.insectos[1]
	var vecino: Insecto = juego.insectos[2]
	vecino.pos = cae.pos + Vector3(1.2, 0, 0)
	var antes := vecino.vida
	cae.herir(9999)
	_avanzar(juego, 2.0)
	revisar(vecino.vida < antes, "le quita vida al de al lado (%d)" % (antes - vecino.vida))
	revisar("con su explosión" in _historial(juego), "y queda en el historial")

	var ahogado: Insecto = juego.insectos[3]
	var otro: Insecto = juego.insectos[0]
	ahogado.pos = Vector3(30.5, 0.6, 30.5)
	otro.pos = Vector3(31.7, 1.001, 30.5)
	juego.mapa.poner(Vector3i(30, 0, 30), Mapa.AIRE)
	antes = otro.vida
	_avanzar(juego, 2.0)
	revisar(ahogado.al_agua and otro.vida == antes, "el que se ahoga no explota")
	juego.queue_free()
	await process_frame


# Lo que el dueño vio: tras tu ataque, la cámara volvía a tu insecto y las explosiones de los que
# quedaban fuera solo se escuchaban. Ahora va a cada uno, mira la explosión y recién después cambia el turno.
func _camara_muertes() -> void:
	print("La cámara muestra a los que explotan, también en tu turno")
	var juego := _plana()
	var yo: Insecto = juego.partida.actual()
	var cae: Insecto = juego.insectos[1]
	var vecino: Insecto = juego.insectos[3]
	vecino.pos = cae.pos + Vector3(1.2, 0, 0)
	vecino.vida = 5   # la explosión del primero lo deja fuera: explotan en cadena
	juego.partida.atacar()
	cae.herir(9999)
	juego.partida._cerrar()   # tu ataque terminó: se espera a que todo pase
	var vio_primero := false
	var vio_segundo := false
	var exploto_segundo := -1.0
	var cambio := -1.0
	var t := 0.0
	while t < 12.0 and cambio < 0.0:
		juego._physics_process(PASO)
		t += PASO
		var mira: Vector3 = juego._elegir_toma().mirar
		if not vecino.vivo and not vecino.por_explotar and exploto_segundo < 0.0:
			exploto_segundo = t
		if cae.por_explotar and mira.distance_to(cae.pos) < 1.5:
			vio_primero = true
		if vecino.por_explotar and mira.distance_to(vecino.pos) < 1.5:
			vio_segundo = true
		if juego.partida.fase in [Partida.Fase.CAMBIO, Partida.Fase.FIN]:   # (aquí no quedan rivales: gana)
			cambio = t
	revisar(vio_primero, "antes de explotar, la cámara mira al primero (no a tu insecto)")
	revisar(not vecino.vivo and vio_segundo, "la explosión alcanzó al vecino, y la cámara también fue a él")
	revisar(exploto_segundo > 0.0 and cambio > exploto_segundo + 1.0,
		"el turno (aquí, la partida) termina después de ver la última explosión (explotó a los %.1f s, cambió a los %.1f s)" % [exploto_segundo, cambio])
	revisar(yo.vivo, "tu insecto, lejos, no recibió nada")
	juego.queue_free()
	await process_frame


# Cinco TNT en fila con insectos encima: lo que el dueño vio raro.
func _cadena() -> void:
	print("Varias TNT juntas")
	var juego := _plana()
	for k in 5:
		juego.mapa.poner(Vector3i(20 + k, 1, 20), Mapa.TNT)
	for k in 4:
		var i: Insecto = juego.insectos[k]
		i.pos = Vector3(20.5 + k, 2.001, 20.5)
		if k < 2:
			i.vida = 20
	_avanzar(juego, 0.3)
	Armas.explotar(juego.mapa, juego.insectos, Vector3(19.8, 1.5, 20.5))
	var momentos: Array[float] = []
	var quedaban := juego.mapa.tnts.size()
	var salto := 0.0      # lo más alto que llegó alguno
	var lejos := 0.0      # lo más que se desplazó de lado
	var antes: Array = juego.insectos.map(func(i: Insecto) -> Vector3: return i.pos)
	for n in 600:
		juego._physics_process(PASO)
		if juego.mapa.tnts.size() < quedaban:
			momentos.append(n * PASO)
			quedaban = juego.mapa.tnts.size()
		for k in 4:
			var i: Insecto = juego.insectos[k]
			salto = maxf(salto, i.pos.y)
			lejos = maxf(lejos, Vector2(i.pos.x - antes[k].x, i.pos.z - antes[k].z).length())
	revisar(momentos.size() == 5 and momentos[4] - momentos[0] > 0.8,
		"explotan de a una (%d, en %.1f s)" % [momentos.size(), momentos[-1] - momentos[0]])
	revisar(salto > 3.0 and lejos > 1.5, "los insectos salen volando (suben a %.1f, se corren %.1f)" % [salto, lejos])
	var flotando := juego.insectos.filter(func(i: Insecto) -> bool:
		return i.por_explotar or (i.vivo and not i.en_suelo))
	revisar(flotando.is_empty(), "nadie queda flotando ni sin explotar")
	revisar("5 TNT en cadena" in _historial(juego), "la cadena queda en el historial")
	juego.queue_free()
	await process_frame

	var danos: Array = []
	for eslabon in [0, 2, 9]:
		var m := _piso()
		var yo := _en(10.5, 11.5)
		m.encender(Vector3i(10, 1, 9))
		m.poner(Vector3i(10, 1, 9), Mapa.TNT)
		Armas.estallar_tnt(m, [yo], eslabon)
		danos.append(Config.vida_de(yo.tipo) - yo.vida)
	revisar(danos[1] > danos[0] and danos[2] > danos[1] and danos[2] <= danos[0] * 3,
		"cada una de la cadena pega más, con tope: %s" % str(danos))


func _colores() -> void:
	print("Colores a elección")
	var menu := Menu.new()
	Menu.ultima = {}
	root.add_child(menu)
	menu._jugadores()
	menu._elegir_color(0, 7)
	menu._elegir_color(1, 7)   # se lo quita al primero
	revisar(menu.partida.jugadores[1].color == 7 and menu.partida.jugadores[0].color == 1,
		"si eliges uno ocupado, se intercambian")
	revisar(Config.NOMBRES_EQUIPO[1] == "Turquesa" and Config.NOMBRES_EQUIPO[0] == "Amarillo",
		"y la partida usa esos nombres")
	menu._agregar_jugador()
	revisar(menu.partida.jugadores[2].color == 0, "el jugador nuevo toma uno libre")
	menu._cambiar_color(1, 2)   # del rojo, la flecha salta el amarillo (ocupado)
	revisar(menu.partida.jugadores[2].color == 2 and menu.partida.jugadores[0].color == 1,
		"las flechas saltan los colores ocupados")
	Config.usar_colores([])
	menu.queue_free()
	await process_frame
