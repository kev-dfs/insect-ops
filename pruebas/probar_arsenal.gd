extends SceneTree
## Pruebas de la granada, la escopeta, la mina, el lanzallamas, el ataque aéreo,
## los ataques sin arma y los usos limitados.

const Iconos = preload("res://scripts/iconos.gd")
const Config = preload("res://scripts/config.gd")
const Mapa = preload("res://scripts/mapa.gd")
const Insecto = preload("res://scripts/insecto.gd")
const Armas = preload("res://scripts/armas.gd")
const Partida = preload("res://scripts/partida.gd")
const Juego = preload("res://scripts/juego.gd")
const SelectorArmas = preload("res://scripts/selector_armas.gd")
const Bot = preload("res://scripts/bot.gd")

const PASO := 1.0 / 60.0

var fallas := 0


func _init() -> void:
	_correr.call_deferred()


func _correr() -> void:
	Config.ANCHO = 48
	_usos()
	_granada()
	_escopeta()
	_mina()
	_llamas()
	_aereo()
	_cuerpo()
	_nuevas()
	_tres_nuevas()
	_danos()
	await _en_partida()
	await _selector()
	await _gastan_todas()
	await _nuevas_en_partida()
	_bot()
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


func _en(x: float, z: float, equipo := 0, tipo := Config.Tipo.HORMIGA, y := 1.001) -> Insecto:
	var i := Insecto.new(tipo, equipo, Vector3(x, y, z))
	i.en_suelo = true
	return i


func _usos() -> void:
	print("Usos por jugador")
	var p := Partida.new([_en(10, 10), _en(20, 10, 1)])
	p.empezar(0)
	revisar(p.quedan(Armas.Arma.BAZUCA) == -1 and p.quedan(Armas.Arma.CUERPO) == -1
		and p.quedan(Armas.Arma.AEREO) == 1, "bazuca y golpe sin límite; un solo ataque aéreo")
	p.gastar(Armas.Arma.AEREO)
	revisar(p.quedan(Armas.Arma.AEREO) == 0 and p.quedan(Armas.Arma.AEREO, 1) == 1,
		"al gastarlo se le acaba a ese jugador, no al otro")


func _granada() -> void:
	print("Granada")
	var m := _piso()
	for y in range(1, 3):
		for z in range(14, 27):
			m.poner(Vector3i(20, y, z), Mapa.CONCRETO)
	var g := Armas.Granada.new(Vector3(14.5, 1.6, 20.5), Vector3(8.0, 3.0, 0.0))
	var punto: Variant = null
	while not g.terminado:
		punto = g.avanzar(PASO, m)
	revisar(punto != null and absf(g.tiempo - Config.GRANADA_MECHA) < 0.05 and punto.x < 20.0 and punto.y < 1.6,
		"rebota en el muro, queda en el suelo y explota a los 3 s (en %s)" % str(punto))
	var yo := _en(punto.x + 1.0, punto.z)
	var res := Armas.explotar_granada(m, [yo], punto)
	revisar(res.heridos.size() == 1 and yo.vida < 80, "daña a quien está al lado (vida %d)" % yo.vida)


func _escopeta() -> void:
	print("Escopeta")
	var m := _piso()
	var yo := _en(10.5, 20.5)
	var rival := _en(15.5, 20.5, 1)
	var boca := yo.pos + Vector3.UP * Armas.BOCA
	var res := Armas.escopetazo(m, [yo, rival], yo, boca, rival.caja().get_center() - boca)
	revisar(rival.vida == 75 and res.heridos.size() == 1 and rival.vel.x > 3.0, "25 de daño y lo empuja")
	rival = _en(22.5, 20.5, 1)
	Armas.escopetazo(m, [yo, rival], yo, boca, rival.caja().get_center() - boca)
	revisar(rival.vida == 100, "a 12 bloques no llega")
	m.poner(Vector3i(14, 1, 20), Mapa.PIEDRA)
	res = Armas.escopetazo(m, [yo], yo, boca, Vector3.RIGHT)
	revisar(not m.solido(Vector3i(14, 1, 20)), "rompe de un tiro un bloque de piedra")


func _mina() -> void:
	print("Mina")
	var m := _piso()
	var dueno := _en(10.5, 20.5)
	var rival := _en(20.5, 20.5, 1)
	var celda := Vector3i(15, 1, 20)
	Armas.poner_mina(m, celda, dueno)
	rival.pos = Vector3(15.5, 1.001, 21.0)
	Armas.revisar_minas(m, [dueno, rival])
	revisar(m.detonadas.is_empty(), "recién puesta no salta")
	Armas.armar_minas(m)
	rival.pos = Vector3(18.5, 1.001, 20.5)
	Armas.revisar_minas(m, [dueno, rival])
	revisar(m.detonadas.is_empty(), "armada, con el rival a 3 bloques, tampoco")
	rival.pos = Vector3(16.5, 1.001, 20.5)
	Armas.revisar_minas(m, [dueno, rival])
	var res := Armas.estallar_tnt(m, [dueno, rival])
	revisar(rival.vida < 80 and m.minas.is_empty() and res.heridos[0].causa == "mina",
		"salta cuando se acerca (quedó con %d)" % rival.vida)
	Armas.poner_mina(m, celda, dueno)
	Armas.explotar(m, [], Vector3(16.0, 1.2, 20.5))
	revisar(m.detonadas == [celda], "una explosión también la hace saltar")
	# Recién dejada y armada al tiro: no salta con quien la dejó hasta que se aleja; con el rival, sí.
	m = _piso()
	Armas.poner_mina(m, celda, dueno)
	dueno.pos = Vector3(15.5, 1.001, 21.0)
	rival.vivo = true
	rival.pos = Vector3(30.5, 1.001, 30.5)
	Armas.armar_mina(m, celda, dueno)
	Armas.revisar_minas(m, [dueno, rival])
	revisar(m.detonadas.is_empty(), "armada con quien la dejó encima, no salta")
	dueno.pos = Vector3(19.5, 1.001, 20.5)
	Armas.revisar_minas(m, [dueno, rival])
	dueno.pos = Vector3(15.5, 1.001, 21.0)
	Armas.revisar_minas(m, [dueno, rival])
	revisar(m.detonadas == [celda], "  pero si se aleja y vuelve, salta")


func _llamas() -> void:
	print("Lanzallamas")
	var m := _piso()
	var yo := _en(10.5, 20.5)
	var rival := _en(13.5, 20.5, 1)
	var lejos := _en(18.5, 20.5, 1)
	var atras := _en(7.5, 20.5, 1)
	m.poner(Vector3i(14, 1, 21), Mapa.MADERA)
	m.poner(Vector3i(13, 1, 19), Mapa.TNT)
	var boca := yo.pos + Vector3.UP * Armas.BOCA
	Armas.lanzallamas(m, [yo, rival, lejos, atras], yo, boca, Vector3.RIGHT)
	revisar(rival.vida == 65 and lejos.vida == 100 and atras.vida == 100 and yo.vida == 100,
		"quema 35 al que tiene al frente y cerca, no al de atrás ni al lejano")
	revisar(m.fuego.has(Vector3i(14, 1, 21)), "prende la madera")
	revisar(Vector3i(13, 1, 19) in m.detonadas, "enciende la TNT")
	_chorro()


# El chorro de 3 segundos, en tramos, como lo corre el juego.
func _chorro() -> void:
	print("Lanzallamas continuo")
	var m := _piso()
	var yo := _en(10.5, 20.5)
	var rival := _en(13.5, 20.5, 1)
	var escapa := _en(13.0, 21.5, 1)
	var tras_muro := _en(13.5, 18.5, 1)
	m.poner(Vector3i(12, 1, 18), Mapa.PIEDRA)
	m.poner(Vector3i(12, 2, 18), Mapa.PIEDRA)
	var todos := [yo, rival, escapa, tras_muro]
	var total := Config.LLAMA_PULSOS
	var quemado := {}
	var partida_x := rival.pos.x
	var dano_escapa := 0
	for k in total:
		var boca := yo.pos + Vector3.UP * Armas.BOCA
		# La primera mitad apunta entre los dos; después, hacia el otro lado.
		var hacia := Vector3(1.0, 0.0, 0.35) if k < total / 2 else Vector3(1.0, 0.0, -0.35)
		Armas.lanzallamas(m, todos, yo, boca, hacia, 1.0 / total, quemado)
		for paso in roundi(Config.LLAMA_DURACION / total / PASO):
			for i: Insecto in todos:
				i.avanzar(PASO, m)
		if k == total / 2 - 1:
			dano_escapa = 100 - escapa.vida
	revisar(rival.vida == 100 - Config.LLAMA_DANO, "todo el chorro dentro de la llama: pierde %d (vida %d)" % [Config.LLAMA_DANO, rival.vida])
	var corrido := rival.pos.x - partida_x
	revisar(corrido > 0.5 and corrido < 3.5 and rival.vivo, "lo empuja suave: se corrió %.1f bloques" % corrido)
	revisar(escapa.vida == 100 - dano_escapa and dano_escapa > 0 and dano_escapa < Config.LLAMA_DANO,
		"el que sale de la llama deja de quemarse (perdió %d)" % dano_escapa)
	revisar(tras_muro.vida == 100, "detrás de un muro no se quema")


func _aereo() -> void:
	print("Ataque aéreo")
	var m := _piso()
	var centro := Vector3(24.0, 1.0, 24.0)
	var rival := _en(24.0, 24.0, 1)
	var bombas := Armas.bombas_aereas(m, centro, Vector2.RIGHT)
	revisar(bombas.size() == 5 and bombas[0].pos.y == Config.AEREO_ALTURA, "5 bombas desde el aire")
	var caidas: Array = []
	var previos: Array = []
	for b: Dictionary in bombas:
		var tiro := Armas.Proyectil.new(b.pos, b.vel)
		var impacto: Variant = null
		while not tiro.terminado:
			impacto = tiro.avanzar(PASO, m, [])
		caidas.append(impacto)
		previos.append(tiro.previo)
	var error := 0.0
	for k in 5:
		var blanco := Armas.blanco_aereo(m, centro, Vector3.RIGHT, k)
		error = maxf(error, Vector2(caidas[k].x - blanco.x, caidas[k].z - blanco.z).length())
	revisar(error < 0.6, "caen donde marca, en fila (error máximo %.2f bloques)" % error)
	var recibido := {}
	for k in 5:
		Armas.explotar_bomba(m, [rival], caidas[k], previos[k], recibido)
	revisar(rival.vida <= 50 and rival.vida >= 100 - Config.AEREO_TOPE,
		"al que está en el centro le pega duro, sin pasar del tope (quedó con %d)" % rival.vida)


func _cuerpo() -> void:
	print("Ataques sin arma")
	var m := _piso()
	var danos: Array = []
	var empujes: Array = []
	for tipo in 4:
		var yo := _en(20.5, 20.5, 0, tipo)
		var rival := _en(21.7, 20.5, 1)
		Armas.atacar_cuerpo(yo, rival)
		danos.append(100 - rival.vida)
		for k in 200:
			rival.avanzar(PASO, m)
		empujes.append(rival.pos.x - 21.7)
	# Los 4 primeros; los de los insectos nuevos se prueban en probar_insectos_nuevos.gd.
	revisar(danos == Config.ATAQUE_DANO.slice(0, 4), "picada, patada, mordida y cornada quitan %s" % str(danos))
	revisar(empujes[1] > empujes[0] and empujes[1] > empujes[2] and empujes[1] > empujes[3] and empujes[1] > 6.0,
		"la patada es la que más lejos manda (%.1f bloques)" % empujes[1])
	var yo := _en(20.5, 20.5)
	var rival := _en(21.5, 20.5, 1)
	var amigo := _en(20.5, 21.5, 0)
	var lejos := _en(24.5, 20.5, 1)
	revisar(Armas.objetivo_cuerpo([yo, rival, amigo, lejos], yo, Vector2.RIGHT) == rival,
		"elige al rival pegado, no al compañero ni al lejano")
	revisar(Armas.objetivo_cuerpo([yo, lejos], yo, Vector2.RIGHT) == null, "sin nadie a mano no hay a quién pegar")
	var libelula := _en(20.5, 20.5, 0, Config.Tipo.LIBELULA, 4.0)
	revisar(Armas.alcanza(libelula, rival) and not Armas.alcanza(_en(20.5, 20.5, 0, 2, 4.0), rival),
		"la libélula alcanza desde arriba; los otros no")


# Partida de 2 personas sobre un piso plano.
func _nuevas() -> void:
	print("Espina y ramazo")
	var m := _piso()
	var yo := _en(8.5, 20.5)
	var rival := _en(38.5, 20.5, 1)
	var boca := yo.pos + Vector3.UP * Armas.BOCA
	var res := Armas.espinazo(m, [yo, rival], yo, boca, rival.caja().get_center() - boca)
	revisar(rival.vida == 100 - Config.ESPINA_DANO and res.heridos[0].causa == "espina", "la espina pega 35 a 30 bloques")
	rival = _en(8.5 + Config.ESPINA_ALCANCE + 2.0, 21.5, 1)
	m = _piso()
	Config.ANCHO = 64
	Armas.espinazo(m, [yo, rival], yo, boca, rival.caja().get_center() - boca)
	revisar(rival.vida == 100, "más allá de 40 bloques no llega")
	m = _piso()
	m.poner(Vector3i(14, 1, 20), Mapa.TIERRA)
	m.poner(Vector3i(14, 2, 20), Mapa.TIERRA)
	rival = _en(20.5, 20.5, 1)
	res = Armas.espinazo(m, [yo, rival], yo, boca, rival.caja().get_center() - boca)
	revisar(rival.vida == 100 and res.borrados.size() <= 1, "un muro la para: no atraviesa (rompe a lo más 1 bloque)")
	var victima := _en(9.5, 20.5, 1)
	res = Armas.ramazo(yo, victima)
	revisar(victima.vida == 100 - Config.RAMAZO_DANO and victima.vel.x > 7.0 and victima.vel.x < 11.0 and victima.vel.y > 4.0,
		"el ramazo quita 15 y lo lanza, sin exagerar")


# Piña, gota de rocío y hormiga kamikaze, sin partida.
func _tres_nuevas() -> void:
	print("Piña, gota de rocío y hormiga kamikaze")
	var m := _piso()
	var yo := _en(10.5, 20.5)
	var cerca := _en(21.5, 20.5, 1)
	var res := Armas.explotar_pina(m, [yo, cerca], Vector3(20.5, 1.2, 20.5), yo)
	revisar(res.semillas.size() == Config.PINA_SEMILLAS and cerca.vida < 100 and cerca.vida > 100 - Config.PINA_DANO - 1,
		"la piña estalla chico y suelta %d semillas" % Config.PINA_SEMILLAS)
	var caidas := 0
	var vida_antes := cerca.vida
	for semilla: Armas.Granada in res.semillas:
		var punto: Variant = null
		while not semilla.terminado:
			punto = semilla.avanzar(1.0 / 60.0, m)
		if punto != null:
			caidas += 1
			Armas.explotar_semilla(m, [yo, cerca], punto)
		revisar(semilla.mecha < Config.GRANADA_MECHA, "cada semilla estalla antes que una granada")
	revisar(caidas == Config.PINA_SEMILLAS and cerca.vida < vida_antes, "las semillas caen alrededor y estallan")
	# La gota: empuja, no daña, apaga.
	m = _piso()
	var mojado := _en(20.5, 20.5, 1)
	m.poner(Vector3i(21, 1, 21), Mapa.MADERA)
	m.fuego[Vector3i(21, 1, 21)] = true
	res = Armas.salpicar(m, [yo, mojado], Vector3(19.6, 1.3, 20.5))
	revisar(mojado.vida == 100 and mojado.vel.x > 5.0 and res.empujados == [mojado], "la gota no quita vida pero empuja fuerte")
	revisar(mojado.mojado and not yo.mojado, "  y deja mojado al que alcanza")
	revisar(m.fuego.is_empty() and res.apagados == 1, "y apaga el fuego que moja")
	revisar(yo.vel.length() < 0.1, "al que está lejos no lo toca")
	# La hormiga: camina derecho, sube un escalón y explota al llegar.
	m = _piso()
	m.poner(Vector3i(14, 1, 20), Mapa.TIERRA)   # un escalón
	var lejos := _en(22.5, 20.5, 1, Config.Tipo.HORMIGA, 2.001)
	m.poner(Vector3i(22, 1, 20), Mapa.TIERRA)
	for x in range(15, 26):
		m.poner(Vector3i(x, 1, 20), Mapa.TIERRA)
	var hormiga := Armas.Kamikaze.new(yo.pos + Vector3.RIGHT * 0.6, Vector3.RIGHT, yo)
	var donde: Variant = null
	while not hormiga.terminado:
		donde = hormiga.avanzar(1.0 / 60.0, m, [yo, lejos])
	revisar(donde != null and (donde as Vector3).distance_to(lejos.pos) < 1.5, "la hormiga sube el escalón y llega al rival")
	res = Armas.explotar_kamikaze(m, [yo, lejos], donde)
	revisar(lejos.vida <= 100 - Config.KAMIKAZE_DANO + 5, "y explota fuerte (%d)" % (100 - lejos.vida))
	m = _piso()
	for y in range(1, 3):
		m.poner(Vector3i(16, y, 20), Mapa.PIEDRA)   # un muro de dos
	hormiga = Armas.Kamikaze.new(yo.pos + Vector3.RIGHT * 0.6, Vector3.RIGHT, yo)
	while not hormiga.terminado:
		donde = hormiga.avanzar(1.0 / 60.0, m, [yo])
	revisar(donde != null and (donde as Vector3).x < 16.0 and (donde as Vector3).x > 14.5, "un muro de dos bloques la hace explotar ahí")
	m = _piso()
	hormiga = Armas.Kamikaze.new(Vector3(40.5, 1.001, 20.5), Vector3.RIGHT, yo)
	while not hormiga.terminado:
		donde = hormiga.avanzar(1.0 / 60.0, m, [yo])
	revisar(donde == null and hormiga.al_agua, "si se sale de la isla, se ahoga")
	# El bot: la manda si llega caminando.
	m = _piso()
	var bot := Bot.new()
	bot.quedan = Config.USOS_NORMALES.duplicate()
	var rival := _en(18.5, 20.5, 1)
	revisar(bot.blanco_kamikaze(yo, m, [yo, rival]) == rival, "el bot ve que la hormiga llega al rival")
	for y in range(1, 3):
		m.poner(Vector3i(14, y, 20), Mapa.PIEDRA)
	revisar(bot.blanco_kamikaze(yo, m, [yo, rival]) == null, "con un muro de por medio, no la manda")


# En partida: se eligen, se usan, gastan su uso y el turno sigue cuando terminan.
func _nuevas_en_partida() -> void:
	print("Armas nuevas en partida")
	for cual in [Armas.Arma.PINA, Armas.Arma.GOTA, Armas.Arma.KAMIKAZE]:
		var juego := _plana()
		var antes := juego.partida.quedan(cual)
		juego._elegir_arma(cual)
		juego.punto_mira = juego.insectos[1].pos
		juego._apretar_disparo()
		if juego.carga >= 0.0:
			juego.carga = 0.5
			juego._soltar_bazuca()
		revisar(juego.partida.quedan(cual) == antes - 1 and juego._ocupado(), "%s: sale y gasta un uso" % Armas.NOMBRES[cual])
		var k := 0
		while juego._ocupado() and k < 60 * 15:
			juego.paso(PASO, {})
			k += 1
		revisar(not juego._ocupado(), "%s: termina sola (%.1f s)" % [Armas.NOMBRES[cual], k * PASO])
		juego.queue_free()
		await process_frame


# Que el daño de cada arma tenga sentido con lo que es.
func _danos() -> void:
	print("Daños con sentido")
	revisar(Config.TNT_DANO > Config.BAZUCA_DANO, "la TNT (hay que acercarse, son pocas) pega más que la bazuca")
	revisar(Config.ESPINA_DANO < Config.BAZUCA_DANO and Config.ESPINA_DANO > Config.ESCOPETA_DANO,
		"la espina (un tiro, sin explosión) entre la escopeta y la bazuca")
	revisar(Config.ESCOPETA_DANO * 2 >= Config.BAZUCA_DANO, "los dos escopetazos juntos valen una bazuca")
	revisar(Config.RAMAZO_DANO < Config.ESCOPETA_DANO and Config.RAMAZO_EMPUJE > Config.BAZUCA_EMPUJE,
		"el ramazo quita poco pero empuja más que todo")
	revisar(Config.GRANADA_DANO <= Config.BAZUCA_DANO and Config.MINA_DANO <= Config.TNT_DANO,
		"granada no más que bazuca; mina no más que TNT")
	revisar(Config.METRALLETA_DANO * Config.METRALLETA_BALAS <= 60, "la metralleta entera no pasa de 60")
	for k in Config.USOS_NORMALES.size():
		revisar(Config.ARMAS_ACTIVAS.size() == Config.USOS_NORMALES.size() and Armas.NOMBRES.size() == Config.USOS_NORMALES.size()
			and Iconos.DE_ARMA.size() == Config.USOS_NORMALES.size(), "%s: nombre, ícono y usos" % Armas.NOMBRES[k])


# Toda arma gasta un uso al atacar, también la bazuca y la metralleta (si se les puso límite).
func _gastan_todas() -> void:
	print("Toda arma gasta su uso")
	Config.ARMAS_USOS = [1, 1, 3, 4, 4, 2, 2, 1, 3, 2, 2, 2, 2]
	for cual in [Armas.Arma.BAZUCA, Armas.Arma.METRALLETA]:
		var juego := _plana()
		juego._elegir_arma(cual)
		juego.punto_mira = juego.insectos[1].pos
		if cual == Armas.Arma.BAZUCA:
			juego.carga = 0.5
			juego._soltar_bazuca()
		else:
			juego._apretar_disparo()
		revisar(juego.partida.quedan(cual) == 0, "%s con 1 uso: al dispararla queda en 0" % Armas.NOMBRES[cual])
		juego.queue_free()
		await process_frame
	Config.ARMAS_USOS = Config.USOS_NORMALES.duplicate()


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


func _avanzar(juego: Juego, segundos: float) -> void:
	for k in int(segundos / PASO):
		juego._physics_process(PASO)


func _historial(juego: Juego) -> String:
	var sin := RegEx.create_from_string("\\[/?color[^\\]]*\\]")
	return "\n".join(juego.registro.lineas.map(
		func(l: Dictionary) -> String: return sin.sub(l.texto, "", true)))


func _tecla(juego: Juego, codigo: Key, abajo := true) -> void:
	var e := InputEventKey.new()
	e.physical_keycode = codigo
	e.pressed = abajo
	juego._unhandled_input(e)


func _selector() -> void:
	print("Selector de armas")
	var juego := _plana()
	juego._dibujar_barra_armas(false)
	revisar(juego.selector._indicador.visible and not juego.selector.abierto(), "abajo se ve el arma elegida")
	# El ataque sin arma tiene descripción para los 8 insectos (antes fallaba con los nuevos).
	var textos := []
	for tipo in Config.NOMBRES.size():
		juego.selector._tipo = tipo
		juego.selector._describir(juego.selector.CASILLAS - 1)
		textos.append(juego.selector._descripcion.text)
	revisar(textos.all(func(t: String) -> bool: return t.contains("de daño")),
		"el ataque sin arma se describe para los 8 insectos (%s)" % textos[5])
	_tecla(juego, KEY_TAB)
	_tecla(juego, KEY_TAB, false)
	revisar(juego.selector.abierto(), "un toque de Tab lo deja abierto")
	var antes := juego.partida.tiempo
	_avanzar(juego, 1.0)
	revisar(juego.partida.tiempo < antes - 0.9, "el tiempo del turno sigue corriendo")
	juego.selector._elegir(Armas.Arma.ESCOPETA)
	revisar(juego.arma == Armas.Arma.ESCOPETA and not juego.selector.abierto(), "clic en la escopeta: elegida y se cierra")
	_tecla(juego, KEY_TAB)
	_tecla(juego, KEY_2)
	revisar(juego.arma == Armas.Arma.GRANADA and not juego.selector.abierto(), "con el selector abierto, la tecla 2 elige la granada y cierra")
	_tecla(juego, KEY_1)
	revisar(juego.arma == Armas.Arma.BAZUCA, "la tecla 1: bazuca, la primera de los disparos")
	_tecla(juego, KEY_1)
	_tecla(juego, KEY_1)
	revisar(juego.arma == Armas.Arma.METRALLETA, "1 otra vez baja: escopeta y después metralleta")
	_tecla(juego, KEY_4)
	revisar(juego.arma == Armas.Arma.CUERPO, "la tecla 4: el ataque sin arma, el primero de los de cerca")
	_tecla(juego, KEY_5)
	_tecla(juego, KEY_5)
	revisar(juego.arma == Armas.Arma.AEREO, "la 5 tiene solo el ataque aéreo: apretarla otra vez lo deja")
	revisar(SelectorArmas.del_grupo(0, Armas.Arma.ESPINA, [true, true, true, true, false, true, true, true, true, true, true, true, true, true]) == Armas.Arma.BAZUCA
		and SelectorArmas.del_grupo(0, Armas.Arma.BAZUCA, [true, true, true, true, false, true, true, true, true, true, true, true, true, true]) == Armas.Arma.METRALLETA,
		"después de la última vuelve arriba, y se salta las que no quedan (sin escopeta: bazuca → metralleta)")
	_tecla(juego, KEY_TAB)
	juego.selector._desde -= 1.0          # como si se hubiera mantenido Tab un segundo
	juego.selector._bajo_mouse = Armas.Arma.GRANADA
	_tecla(juego, KEY_TAB, false)
	revisar(juego.arma == Armas.Arma.GRANADA and not juego.selector.abierto(), "Tab mantenido: al soltar elige lo que está bajo el mouse")
	juego.partida.gastar(Armas.Arma.MINA)
	juego.partida.gastar(Armas.Arma.MINA)
	juego._dibujar_barra_armas(false)
	_tecla(juego, KEY_TAB)
	juego.selector._elegir(Armas.Arma.MINA)
	revisar(juego.arma == Armas.Arma.GRANADA and juego.selector.abierto(), "una agotada no se elige")
	revisar(juego.selector._usos[Armas.Arma.MINA].text == "○○" and juego.selector._usos[0].text == "∞",
		"usos con puntitos: mina %s, bazuca %s" % [juego.selector._usos[Armas.Arma.MINA].text, juego.selector._usos[0].text])
	_tecla(juego, KEY_ESCAPE)
	revisar(not juego.selector.abierto() and not juego.get_tree().paused, "Esc lo cierra sin pausar")
	juego.queue_free()
	await process_frame


func _en_partida() -> void:
	print("En una partida")
	var juego := _plana()
	var yo := juego.partida.actual()
	var rival: Insecto = juego.insectos[1]
	juego._elegir_arma(Armas.Arma.AEREO)
	revisar(juego.apuntando_aereo() and juego._marca.distance_to(rival.pos) < 1.5,
		"tecla 5: la marca parte sobre el rival más cercano")
	var antes := juego._marca
	juego._mover_marca(Vector2(0, 3.0))
	revisar(juego._marca.z > antes.z + 2.9, "y se puede mover")
	juego._mover_marca(Vector2(0, -3.0))
	var rumbo := juego._rumbo_aereo
	juego.capturando = true   # como si el mouse ya estuviera tomado
	var rueda := InputEventMouseButton.new()
	rueda.button_index = MOUSE_BUTTON_WHEEL_UP
	rueda.pressed = true
	juego._unhandled_input(rueda)
	juego.capturando = false
	revisar(is_equal_approx(juego._rumbo_aereo - rumbo, PI / 12.0) and juego.arma == Armas.Arma.AEREO,
		"la rueda gira la pasada 15° y no cambia de arma")
	juego._dibujar_marcas()
	var punta: Vector3 = juego._flecha[-1].position
	var cola: Vector3 = juego._flecha[0].position
	var sentido := Vector3(-sin(juego._rumbo_aereo), 0, -cos(juego._rumbo_aereo))
	var adelante: Vector3 = -juego._flecha[2].global_transform.basis.z
	revisar(juego._flecha[2].visible and (punta - cola).normalized().dot(sentido) > 0.95
		and adelante.dot(sentido) > 0.95, "las flechitas van en la línea y apuntan hacia donde pasa el avión")
	var zona: MeshInstance3D = juego._zonas[0]
	revisar(zona.visible and is_equal_approx((zona.mesh as CylinderMesh).top_radius, Config.AEREO_ALCANCE_DANO)
		and Vector2(zona.position.x, zona.position.z).distance_to(Vector2(juego._marcas[0].position.x,
		juego._marcas[0].position.z)) < 0.01, "cada bomba muestra su zona de daño real")
	revisar(juego._avion_fantasma != null and (juego._marca - juego._avion_fantasma.position).dot(sentido) > 5.0,
		"y el avión se ve en el lado por donde entra")
	juego._rumbo_aereo = -PI / 2.0   # hacia el este (+x)
	juego._apretar_disparo()
	var primeras: Array = juego.aereo.pendientes
	revisar(primeras.size() == Config.AEREO_BOMBAS and primeras[-1].pos.x > primeras[0].pos.x + 5.0
		and juego.aereo.avion.position.x < juego._marca.x - 20.0,
		"con la flecha al este, el avión entra por el oeste y suelta las bombas hacia el este")
	revisar(not juego.aereo.is_empty() and juego.partida.quedan(Armas.Arma.AEREO) == 0, "clic: viene el avión")
	_avanzar(juego, 2.0)
	revisar(juego.partida.fase == Partida.Fase.DISPARO, "  la partida espera a las bombas")
	_avanzar(juego, 3.5)
	revisar(juego.aereo.is_empty() and rival.vida < 100 and "pidió un ataque aéreo" in _historial(juego),
		"  caen, hieren (vida %d) y queda en el historial" % rival.vida)
	revisar(yo.vida == yo.vida and juego.partida.fase != Partida.Fase.DISPARO, "  y el turno sigue")
	juego.queue_free()
	await process_frame

	juego = _plana()
	juego._elegir_arma(Armas.Arma.ESCOPETA)
	juego._apretar_disparo()
	revisar(juego.partida.fase == Partida.Fase.APUNTAR and juego.partida.escopetazos == 1,
		"escopeta: tras el primer tiro queda otro")
	juego._elegir_arma(Armas.Arma.BAZUCA)
	revisar(juego.arma == Armas.Arma.ESCOPETA and not juego.partida.puede_habilidad(),
		"  sin poder cambiar de arma ni usar la habilidad")
	juego._apretar_disparo()
	revisar(juego.partida.fase == Partida.Fase.RETIRADA and juego.partida.quedan(Armas.Arma.ESCOPETA) == 3,
		"  el segundo cierra el ataque y gasta un solo uso")
	juego.queue_free()
	await process_frame

	juego = _plana()
	juego._elegir_arma(Armas.Arma.LANZALLAMAS)
	juego._apretar_disparo()
	_avanzar(juego, 1.5)
	revisar(not juego.chorro.is_empty() and juego.partida.fase == Partida.Fase.DISPARO,
		"lanzallamas: a 1,5 s el chorro sigue y el turno espera")
	_avanzar(juego, 1.7)
	revisar(juego.chorro.is_empty() and juego.partida.fase == Partida.Fase.RETIRADA
		and juego.partida.quedan(Armas.Arma.LANZALLAMAS) == 1, "  a los 3 s termina, gasta un uso y viene la retirada")
	juego.queue_free()
	await process_frame

	# Cargando la bazuca se puede usar Q (el Saltamontes salta) y soltar en el aire.
	juego = _plana()
	var salta: Insecto = juego.partida.actual()
	salta.tipo = Config.Tipo.SALTAMONTES
	juego._elegir_arma(Armas.Arma.BAZUCA)
	juego.accion(["apretar"])
	_avanzar(juego, 0.3)
	juego.accion(["habilidad"])
	revisar(juego.carga >= 0.0 and salta.gran_salto, "cargando la bazuca, Q hace el gran salto y la carga sigue")
	_avanzar(juego, 0.3)
	juego.accion(["soltar"])
	revisar(juego.proyectil != null and not salta.en_suelo, "  y se dispara en el aire")
	juego.queue_free()
	await process_frame

	# Caminando con el chorro encendido, y la llama sigue a la mira.
	juego = _plana()
	var tira: Insecto = juego.partida.actual()
	var blanco: Insecto = juego.insectos.filter(func(i: Insecto) -> bool: return i.equipo != tira.equipo)[0]
	blanco.pos = tira.pos + Vector3(0, 0, 3.0)   # a un costado de donde se apunta al principio
	var vida_blanco := blanco.vida
	var desde := tira.pos
	juego._elegir_arma(Armas.Arma.LANZALLAMAS)
	juego.punto_mira = tira.pos + Vector3(4, 0.5, 0)
	juego._apretar_disparo()
	for k in int(1.5 / PASO):
		juego.paso(PASO, {"giro": juego.giro, "inclinacion": 0.0, "direccion": Vector2(-1, 0), "subir": 0.0,
			"correr": false, "acciones": [], "marca": juego._marca, "rumbo": 0.0, "mira": blanco.caja().get_center()})
	revisar(tira.pos.distance_to(desde) > 1.0, "con el lanzallamas encendido se puede caminar")
	revisar(blanco.vida < vida_blanco, "y la llama sigue a la mira: quema al que se apuntó después")
	var numeros := juego.efectos.get_children().filter(func(n: Node) -> bool:
		return n is Label3D and (n as Label3D).text.begins_with("-"))
	revisar(numeros.size() >= 2, "  y cada quemada muestra su daño (%d números)" % numeros.size())
	juego.queue_free()
	await process_frame

	# En tu turno, al terminar la retirada, la cámara sigue a la hormiga kamikaze.
	juego = _plana()
	var lanza: Insecto = juego.partida.actual()
	juego._elegir_arma(Armas.Arma.KAMIKAZE)
	juego.giro = -PI / 2.0
	juego._apretar_disparo()
	revisar(juego.kamikaze != null, "kamikaze soltada")
	juego.partida.pasar()   # sin esperar la retirada
	_avanzar(juego, 1.0)
	var toma: Dictionary = juego._elegir_toma()
	revisar(juego.kamikaze != null and (toma.mirar as Vector3).distance_to(juego.kamikaze.pos) < 0.5,
		"  la cámara la sigue en tu turno")
	for k in int(Config.KAMIKAZE_TIEMPO / PASO):
		if juego.kamikaze == null:
			break
		juego._physics_process(PASO)
	revisar(juego.kamikaze == null and juego._impacto > 0.0 and juego._resolviendo(), "  y muestra donde terminó")
	revisar(lanza.vivo, "  (el que la tiró sigue vivo)")
	juego.queue_free()
	await process_frame

	# Mojado por la gota: su próximo turno, sin Q ni estamina; después se le pasa.
	juego = _plana()
	var empapado: Insecto = juego.insectos[1]
	empapado.mojado = true
	juego.partida._tomar(1)
	juego.partida.fase = Partida.Fase.APUNTAR
	revisar(empapado.aliento == 0.0 and not juego.partida.puede_habilidad() and juego.partida.al_empezar.mojado,
		"mojado: en su turno no tiene Q ni estamina")
	juego.partida._tomar(0)
	revisar(not empapado.mojado, "  y al terminar su turno se seca")
	juego.queue_free()
	await process_frame

	juego = _plana()
	juego._elegir_arma(Armas.Arma.CUERPO)
	juego._apretar_disparo()
	revisar(juego.partida.fase == Partida.Fase.APUNTAR, "golpe sin nadie cerca: no gasta el turno")
	yo = juego.partida.actual()
	rival = juego.insectos[1]
	rival.pos = yo.pos + Vector3(1.2, 0, 0)
	juego.giro = -PI / 2.0
	juego._apretar_disparo()
	revisar(rival.vida == 65 and "con su mordida" in _historial(juego) and juego.partida.fase == Partida.Fase.RETIRADA,
		"con el rival pegado: mordida")
	juego.queue_free()
	await process_frame

	juego = _plana()
	juego._elegir_arma(Armas.Arma.GRANADA)
	juego.inclinacion = 0.2
	juego.carga = 0.5
	juego._soltar_bazuca()
	revisar(juego.granada != null and juego.partida.quedan(Armas.Arma.GRANADA) == 3, "granada lanzada")
	_avanzar(juego, 3.2)
	revisar(juego.granada == null, "  y explota")
	juego.queue_free()
	await process_frame


func _bot() -> void:
	print("El bot")
	var m := _piso()
	var yo := _en(10.5, 20.5)
	var rivales := [_en(30.5, 20.5, 1), _en(32.5, 20.5, 1), _en(34.5, 20.5, 1)]
	var bot := Bot.new()
	bot.azar.seed = 3
	var orden := _turno(bot, yo, m, [yo] + rivales)
	revisar(orden.has("aereo"), "con tres rivales juntos y lejos, pide el ataque aéreo")
	bot.quedan[Armas.Arma.AEREO] = 0
	yo = _en(10.5, 20.5)
	orden = _turno(bot, yo, m, [yo] + rivales)
	revisar(not orden.is_empty() and not orden.has("aereo"), "gastado, ya no lo pide (usa %s)" % str(orden.keys()))
	# Solo con piñas: las lanza como granadas.
	var activas := Config.ARMAS_ACTIVAS
	Config.ARMAS_ACTIVAS = Config.USOS_NORMALES.map(func(_u: int) -> bool: return false)
	Config.ARMAS_ACTIVAS[Armas.Arma.PINA] = true
	bot = Bot.new()
	bot.azar.seed = 5
	yo = _en(10.5, 20.5)
	orden = _turno(bot, yo, m, [yo] + rivales)
	revisar(orden.has("pina"), "con solo piñas, el bot las lanza (usa %s)" % str(orden.keys()))
	Config.ARMAS_ACTIVAS = activas


func _turno(bot: Bot, yo: Insecto, m: Mapa, insectos: Array) -> Dictionary:
	bot.nuevo_turno()
	for k in int(30.0 / PASO):
		var orden := bot.actualizar(PASO, yo, m, insectos)
		for clave in ["bazuca", "metralleta", "aereo", "granada", "escopeta", "llamas", "mina", "tnt", "cuerpo", "pasar",
				"pina", "kamikaze", "espina", "ramazo"]:
			if orden.has(clave):
				return orden
		yo.avanzar(PASO, m, orden.get("direccion", Vector2.ZERO), orden.get("saltar", false))
	return {}
