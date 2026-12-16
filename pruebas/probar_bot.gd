extends SceneTree
## Pruebas del bot, sus niveles y partidas completas.

const Config = preload("res://scripts/config.gd")
const Mapa = preload("res://scripts/mapa.gd")
const Insecto = preload("res://scripts/insecto.gd")
const Armas = preload("res://scripts/armas.gd")
const Partida = preload("res://scripts/partida.gd")
const Bot = preload("res://scripts/bot.gd")
const Juego = preload("res://scripts/juego.gd")
const Radar = preload("res://scripts/radar.gd")

const PASO := 1.0 / 60.0
var fallas := 0


func _initialize() -> void:
	_correr_todo()


func _correr_todo() -> void:
	await process_frame
	# Las pruebas del bot miran bazuca, metralleta y TNT; las armas nuevas se prueban en probar_arsenal.gd.
	Config.ARMAS_ACTIVAS = [true, true, true]
	_decisiones()
	_hormiguero()
	_niveles()
	_habilidades()
	_caminata()
	_radar()
	await _sorteo()
	await _partidas()
	await _dos_jugadores()
	await _grandes()
	await _tecla_pasar()
	await _con_agua()
	await _sin_armas()
	_armas_nuevas()
	print("RESULTADO: ", "TODO BIEN" if fallas == 0 else "%d FALLAS" % fallas)
	quit(1 if fallas > 0 else 0)


func revisar(condicion: bool, que: String) -> void:
	print(("  ok    " if condicion else "  FALLA ") + que)
	if not condicion:
		fallas += 1


func _llano() -> Mapa:
	var m := Mapa.new()
	for x in range(2, 30):
		for z in range(2, 30):
			m.poner(Vector3i(x, 0, z), Mapa.PIEDRA)
	return m


func _muro(m: Mapa, x: int, alto: int, z0 := 2, z1 := 30, ancho := 1) -> void:
	for dx in ancho:
		for y in range(1, alto + 1):
			for z in range(z0, z1):
				m.poner(Vector3i(x + dx, y, z), Mapa.TIERRA)


func _en(x: float, z: float, equipo: int, tipo: int = Config.Tipo.HORMIGA) -> Insecto:
	var i := Insecto.new(tipo, equipo, Vector3(x, 1.001, z))
	i.en_suelo = true
	return i


func _bot(nivel: int, semilla := 3) -> Bot:
	var b := Bot.new()
	b.nivel = nivel
	b.azar.seed = semilla
	return b


# Deja al bot jugar su turno, igual que el juego, hasta que ataca.
func _turno(bot: Bot, yo: Insecto, m: Mapa, insectos: Array) -> Dictionary:
	bot.nuevo_turno()
	var habilidad := false
	var frente := Vector2.UP
	var alza := 0.0
	for k in int(30.0 / PASO):
		var orden := bot.actualizar(PASO, yo, m, insectos)
		if orden.has("giro_ya"):
			frente = Vector2(-sin(orden.giro_ya), -cos(orden.giro_ya))
			alza = orden.inclinacion_ya
		if orden.get("habilidad", false):
			habilidad = yo.usar_habilidad(m, frente, alza)
		yo.avanzar(PASO, m, orden.get("direccion", Vector2.ZERO), orden.get("saltar", false), orden.get("subir", 0.0))
		if orden.has("bazuca") or orden.has("metralleta"):
			orden.uso_habilidad = habilidad
			orden.segundos = k * PASO
			return orden
	return {}


func _caida(m: Mapa, yo: Insecto, velocidad: Vector3, insectos: Array) -> Variant:
	var tiro := Armas.Proyectil.new(yo.pos + Vector3.UP * Armas.BOCA, velocidad, yo)
	while not tiro.terminado:
		var impacto: Variant = tiro.avanzar(PASO, m, insectos)
		if impacto != null:
			return impacto
	return null


func _decisiones() -> void:
	print("Decisiones del bot")
	var m := _llano()
	var yo := _en(10.5, 10.5, 1)
	var rival := _en(16.5, 10.5, 0)
	var orden := _turno(_bot(0), yo, m, [rival, yo])
	revisar(orden.has("metralleta"), "rival cerca y a la vista: metralleta")
	_muro(m, 13, 3, 7, 15)
	yo = _en(10.5, 10.5, 1)
	orden = _turno(_bot(0), yo, m, [rival, yo])
	revisar(orden.has("bazuca"), "rival detrás de un muro: bazuca por arriba")
	revisar(orden.segundos < 20.0, "decide a tiempo (%.1f s)" % orden.segundos)


# Historia: el bot elige entre el hormiguero que defiendes y tus insectos.
func _hormiguero() -> void:
	print("El bot y el hormiguero")
	var m := _llano()
	var hormiguero: Array[Vector3i] = []
	for x in [20, 21]:
		for z in [10, 11]:
			for y in [1, 2]:
				var c := Vector3i(x, y, z)
				m.poner(c, Mapa.TIERRA)
				hormiguero.append(c)
	var yo := _en(8.5, 10.5, 1)
	var lejano := _en(8.5, 27.5, 0)   # tu insecto, lejos y fuera de tiro
	var b := _bot(1)
	b.estructura = hormiguero
	var orden := _turno(b, yo, m, [lejano, yo])
	var impacto: Variant = _caida(m, yo, orden.get("bazuca", Vector3.ZERO), [lejano, yo]) if orden.has("bazuca") else null
	revisar(orden.has("bazuca") and impacto != null and (impacto as Vector3).distance_to(Vector3(21, 1.5, 11)) < 3.5,
		"sin rivales a tiro, le dispara al hormiguero (cae a %s)" % str(impacto))
	# Con un insecto tuyo débil a tiro, prefiere dejarlo fuera.
	var debil := _en(14.5, 10.5, 0)
	debil.vida = 20
	yo = _en(8.5, 10.5, 1)
	b = _bot(1)
	b.estructura = hormiguero
	orden = _turno(b, yo, m, [debil, lejano, yo])
	impacto = _caida(m, yo, orden.get("bazuca", Vector3.ZERO), [debil, lejano, yo]) if orden.has("bazuca") else null
	revisar(orden.has("metralleta") or (impacto != null and (impacto as Vector3).distance_to(debil.pos) < 2.5),
		"con un insecto débil a tiro, va por el insecto")
	# Valor: romper el hormiguero entero vale más que un rasguño.
	revisar(b.valor_estructura(Vector3(21, 1.5, 11), m, Config.BAZUCA_CRATER, Config.BAZUCA_DANO) >= 4 * Bot.VALOR_BLOQUE[1],
		"un bazucazo al centro rompe varios bloques del hormiguero")
	var sin := _bot(1)
	revisar(sin.valor_estructura(Vector3(21, 1.5, 11), m, Config.BAZUCA_CRATER, Config.BAZUCA_DANO) == 0.0,
		"fuera de la historia (sin estructura) no cambia nada")


# Cuánto daño esperan hacer 12 tiros por encima de un muro, en cada nivel.
func _niveles() -> void:
	print("Niveles de dificultad (12 tiros de bazuca por nivel)")
	var promedio := []
	for nivel in 3:
		var bot := _bot(nivel, 7)
		var m := _llano()
		_muro(m, 13, 3, 7, 15)
		var total := 0.0
		var distintos := {}
		for k in 12:
			var yo := _en(10.5, 10.5, 1, Config.Tipo.ESCARABAJO)
			var rival := _en(18.5, 11.5, 0)
			var orden := _turno(bot, yo, m.duplicar(), [rival, yo])
			if orden.has("bazuca"):
				var impacto: Variant = _caida(m, yo, orden.bazuca, [rival, yo])
				if impacto != null:
					total += maxf(Bot.valorar(impacto, yo, [rival, yo]), 0.0)
					distintos[impacto.snappedf(0.2)] = true
		promedio.append(total / 12.0)
		print("        %s: daño promedio %.0f, %d puntos de impacto distintos" % [Config.NIVELES[nivel], promedio[nivel], distintos.size()])
	revisar(promedio[0] < promedio[2] and promedio[1] <= promedio[2] + 3.0, "difícil pega más que fácil")
	revisar(promedio[0] > 10.0, "en fácil igual le apunta al rival")


	print("Niveles de dificultad (40 ráfagas de metralleta a 8 bloques)")
	var rafagas := []
	for nivel in 3:
		var bot := _bot(nivel, 9)
		var azar := RandomNumberGenerator.new()
		azar.seed = 9
		var total := 0
		for k in 40:
			var m := _llano()
			var yo := _en(10.5, 10.5, 1, Config.Tipo.ESCARABAJO)
			var rival := _en(18.5, 10.5, 0)
			var orden := _turno(bot, yo, m, [rival, yo])
			var origen := yo.pos + Vector3.UP * Armas.BOCA
			for b in Config.METRALLETA_BALAS:
				Armas.bala(m, [rival, yo], yo, origen, Armas.dispersar(orden.metralleta - origen, azar))
			total += 100 - rival.vida
		rafagas.append(total / 40.0)
		print("        %s: daño promedio %.0f de 60" % [Config.NIVELES[nivel], rafagas[nivel]])
	revisar(rafagas[0] < rafagas[1] and rafagas[1] < rafagas[2], "cada nivel acierta más que el anterior")


func _habilidades() -> void:
	print("Habilidades del bot")
	var nombres := {Config.Tipo.SALTAMONTES: "el saltamontes", Config.Tipo.LIBELULA: "la libélula", Config.Tipo.HORMIGA: "la hormiga"}
	for tipo: int in nombres:
		for nivel in [0, 2]:
			var m := _llano()
			# Muro ancho que tapa al rival.
			_muro(m, 13, 3 if tipo != Config.Tipo.HORMIGA else 2)
			var yo := _en(11.5, 10.5, 1, tipo)
			var rival := _en(19.5, 10.5, 0)
			var antes := yo.pos
			var orden := _turno(_bot(nivel), yo, m, [rival, yo])
			if nivel == 0:
				revisar(not orden.get("uso_habilidad", true), "fácil: %s no usa su habilidad" % nombres[tipo])
			else:
				var acerco := antes.distance_to(rival.pos) - yo.pos.distance_to(rival.pos)
				# La hormiga no se mueve con su fuerza: solo tiene que usarla.
				var se_acerca := acerco > 1.0 or tipo == Config.Tipo.HORMIGA
				revisar(orden.get("uso_habilidad", false) and yo.vivo and se_acerca,
					"difícil: %s usa su habilidad, sigue vivo y se acerca %.1f bloques" % [nombres[tipo], acerco])
	for nivel in 3:
		var yo := _en(10.5, 10.5, 1, Config.Tipo.ESCARABAJO)
		var orden := _turno(_bot(nivel), yo, _llano(), [_en(16.5, 10.5, 0), yo])
		revisar(orden.get("uso_habilidad", false) and yo.caparazon, "%s: el escarabajo cierra el caparazón" % Config.NIVELES[nivel])


func _caminata() -> void:
	print("Caminata del bot")
	var bot := _bot(1)
	var m := _llano()
	for z in range(2, 30):
		for x in range(14, 18):
			m.poner(Vector3i(x, 0, z), Mapa.AIRE)
	var yo := _en(12.9, 10.5, 1)
	for k in 360:
		yo.avanzar(PASO, m, bot.camino_seguro(m, yo, Vector3(24.5, 1, 10.5)))
	revisar(yo.vivo and yo.pos.x < 14.3 and yo.pos.y > 0.9, "con el rival al otro lado del agua, no se cae")
	yo = _en(12.9, 10.5, 1)
	revisar(bot.camino_seguro(m, yo, Vector3(5.5, 1, 10.5)) == Vector2.LEFT, "por tierra firme va derecho")


func _radar() -> void:
	print("Radar")
	revisar(Radar.altura_relativa(0.0) == 0 and Radar.altura_relativa(1.0) == 0, "a la misma altura: círculo")
	revisar(Radar.altura_relativa(3.0) == 1 and Radar.altura_relativa(-3.0) == -1, "arriba o abajo: triángulo")


func _nuevo_juego(semilla: int, bots: Array, nivel: int) -> Juego:
	var juego := Juego.new()
	juego.equipos_bot = bots
	juego.nivel_bot = nivel
	root.add_child(juego)
	juego.set_physics_process(false)
	juego.set_process(false)
	juego._azar.seed = semilla
	juego.bot.azar.seed = semilla
	juego.nueva_partida(semilla)
	return juego


func _quien(r: int) -> String:
	if r == Partida.EMPATE:
		return "empate"
	return "sin terminar" if r < 0 else "gana %s" % Config.NOMBRES_EQUIPO[r]


func _sorteo() -> void:
	print("Sorteo de quién parte")
	var juego := _nuevo_juego(1, [false, false], 1)
	var veces := [0, 0]
	for semilla in 40:
		juego.nueva_partida(semilla)
		veces[juego.partida.actual().equipo] += 1
	revisar(veces[0] >= 10 and veces[1] >= 10, "en 40 partidas parte Rojo %d veces y Amarillo %d" % veces)
	juego.queue_free()
	await process_frame


func _partidas() -> void:
	print("Partidas completas de bot contra bot")
	for caso in [[11, 0], [22, 0], [33, 1], [44, 1], [55, 2], [66, 2], [77, 2]]:
		var juego := _nuevo_juego(caso[0], [true, true], caso[1])
		var pasos := 0
		var turnos := 0
		var habilidades := 0
		var accidentes := 0
		var anterior := -1
		var usada := false
		while juego.partida.fase != Partida.Fase.FIN and pasos < 200000:
			juego._physics_process(PASO)
			pasos += 1
			var p: Partida = juego.partida
			if p.fase == Partida.Fase.APUNTAR and anterior != Partida.Fase.APUNTAR:
				turnos += 1
			if p.habilidad_usada and not usada:
				habilidades += 1
			# Murió usando la habilidad, antes de disparar.
			if anterior == Partida.Fase.APUNTAR and p.fase == Partida.Fase.RESOLVER and not p.actual().vivo:
				accidentes += 1
			usada = p.habilidad_usada
			anterior = p.fase
			if pasos % 240 == 0:
				await process_frame
		var r: int = juego.partida.resultado
		revisar(r >= 0 and accidentes == 0, "%s, partida %d: %s en %d turnos; %d habilidades, %d accidentes" % [
			Config.NIVELES[caso[1]], caso[0], _quien(r), turnos, habilidades, accidentes])
		juego.queue_free()
		await process_frame


# Una partida entera en modo 2 jugadores: cada turno se juega con los mismos
# controles que una persona (arma, mira, apretar y soltar).
func _dos_jugadores() -> void:
	print("Partida completa en modo 2 jugadores")
	var juego := _nuevo_juego(5, [false, false], 1)
	var cerebro := _bot(2, 5)
	var pasos := 0
	var turnos := 0
	var anterior := -1
	var orden := {}
	while juego.partida.fase != Partida.Fase.FIN and pasos < 200000:
		var p: Partida = juego.partida
		if p.fase == Partida.Fase.APUNTAR:
			if anterior != Partida.Fase.APUNTAR:
				turnos += 1
				cerebro.nuevo_turno()
			_tecla_w(false)
			var o := cerebro.actualizar(PASO, p.actual(), juego.mapa, juego.insectos)
			if o.has("direccion"):
				var hacia: Vector2 = o.direccion
				juego.giro = atan2(-hacia.x, -hacia.y)
				juego._quiere_saltar = o.get("saltar", false)
				_tecla_w(true)
			if o.get("pasar", false):
				p.pasar()
			if o.has("bazuca"):
				juego._elegir_arma(Armas.Arma.BAZUCA)
				juego.giro = o.giro
				var v: Vector3 = o.bazuca
				juego.inclinacion = asin(v.normalized().y) - Config.BAZUCA_ELEVACION
				juego._apretar_disparo()
				juego.carga = inverse_lerp(Config.BAZUCA_VEL_MIN, Config.BAZUCA_VEL_MAX, v.length())
				juego._soltar_bazuca()
			elif o.has("metralleta"):
				var d: Vector3 = o.metralleta - juego._boca()
				juego.giro = atan2(-d.x, -d.z)
				juego.inclinacion = clampf(asin(d.normalized().y), -1.1, 1.0)
				juego._elegir_arma(Armas.Arma.METRALLETA)
				juego._mover_camara(PASO)
				juego._apretar_disparo()
		anterior = p.fase
		juego._physics_process(PASO)
		if juego.rafaga != null:
			juego._mover_camara(PASO)
		pasos += 1
		if pasos % 240 == 0:
			await process_frame
	_tecla_w(false)
	var r: int = juego.partida.resultado
	revisar(r >= 0, "%s en %d turnos" % [_quien(r), turnos])
	juego.queue_free()
	await process_frame


func _tecla_w(apretada: bool) -> void:
	var e := InputEventKey.new()
	e.physical_keycode = KEY_W
	e.keycode = KEY_W
	e.pressed = apretada
	Input.parse_input_event(e)
	Input.flush_buffered_events()


# Partidas más grandes, con armas desactivadas y turnos cortos.
func _grandes() -> void:
	print("Partidas de varios jugadores")
	for caso in [[4, 2, [true, true, true], 30, 1], [8, 4, [true, true, true], 30, 1],
			[3, 2, [true, false, false], 15, 2], [2, 2, [false, true, false], 30, 2]]:
		Config.POR_EQUIPO = caso[1]
		Config.ARMAS_ACTIVAS = caso[2]
		Config.TURNO_SEGUNDOS = caso[3]
		var bots: Array = range(caso[0]).map(func(_k: int) -> bool: return true)
		var juego := _nuevo_juego(9, bots, caso[4])
		var pasos := 0
		var turnos := 0
		var tiros := 0
		var sin_tiro := 0
		var anterior := -1
		var atacado := false
		var armas_usadas := {}
		var inicio := Time.get_ticks_msec()
		while juego.partida.fase != Partida.Fase.FIN and turnos < 600:
			juego._physics_process(PASO)
			pasos += 1
			var p: Partida = juego.partida
			if p.fase == Partida.Fase.APUNTAR and anterior != Partida.Fase.APUNTAR:
				turnos += 1
				atacado = false
			if not atacado and p.fase in [Partida.Fase.DISPARO, Partida.Fase.RETIRADA]:
				atacado = true
				tiros += 1
				armas_usadas[juego.arma] = true
			if anterior == Partida.Fase.APUNTAR and p.fase == Partida.Fase.RESOLVER and p.tiempo <= 0.0:
				sin_tiro += 1
			anterior = p.fase
			if pasos % 600 == 0:
				await process_frame
			# Con solo metralleta nadie garantiza el final: basta ver que respeta el arma.
			if caso[2] == [false, true, false] and turnos >= 40:
				break
		var vivos := juego.insectos.filter(func(i: Insecto) -> bool: return i.vivo).size()
		# El ataque sin arma no tiene casilla: se puede usar siempre.
		var prohibida := armas_usadas.keys().any(func(a: int) -> bool:
			return a != Armas.Arma.CUERPO and (a >= caso[2].size() or not caso[2][a]))
		var termina: bool = juego.partida.fase == Partida.Fase.FIN or caso[2] == [false, true, false]
		revisar(termina and not prohibida and sin_tiro <= turnos / 10,
			"%d jugadores x %d, mapa %d, %d s: %s en %d turnos (%d con disparo, %d se quedaron sin tiempo, %d vivos; %.0f s de cálculo)" % [
			caso[0], caso[1], Config.ANCHO, caso[3], _quien(juego.partida.resultado), turnos, tiros, sin_tiro,
			vivos, (Time.get_ticks_msec() - inicio) / 1000.0])
		juego.queue_free()
		await process_frame
	Config.POR_EQUIPO = 3
	Config.ARMAS_ACTIVAS = [true, true, true]
	Config.TURNO_SEGUNDOS = 30.0


func _tecla_pasar() -> void:
	print("Tecla Enter")
	for con_bot in [false, true]:
		var juego := _nuevo_juego(3, [con_bot, con_bot], 1)
		while juego.partida.fase != Partida.Fase.APUNTAR:
			juego._physics_process(PASO)
		var e := InputEventKey.new()
		e.physical_keycode = KEY_ENTER
		e.pressed = true
		juego._unhandled_input(e)
		var paso: bool = juego.partida.fase == Partida.Fase.RESOLVER
		revisar(paso != con_bot, "en el turno de un bot no hace nada" if con_bot else "la persona termina su turno al instante")
		juego.queue_free()
		await process_frame


# Con el agua subiendo y TNT: las partidas tienen que terminar pronto, en los 4 mapas.
func _con_agua() -> void:
	print("Partidas con el agua subiendo (empieza a los 120 s, sube cada 30 s)")
	Config.POR_EQUIPO = 4
	Config.VIDA_BASE = 200
	Config.TNT_ENTERRADA = true
	Config.AGUA_DESDE = 120.0
	Config.AGUA_CADA = 30.0
	Config.ARMAS_ACTIVAS = [true, true, true, true, true, true, true, true, true, true, true, true, true]
	for estilo in Mapa.Estilo.AL_AZAR:
		Config.ESTILO_MAPA = estilo
		var juego := _nuevo_juego(4, [true, true, true, true], 1)
		var pasos := 0
		var ahogados := {}
		var maximo := 0
		while juego.partida.fase != Partida.Fase.FIN and juego.reloj_partida < 1200.0:
			juego._physics_process(PASO)
			pasos += 1
			maximo = maxi(maximo, juego.mapa.nivel_agua)
			for i: Insecto in juego.insectos:
				if i.al_agua:
					ahogados[i] = true
			if pasos % 600 == 0:
				await process_frame
		revisar(juego.partida.fase == Partida.Fase.FIN and maximo > 0,
			"%s: %s a los %d:%02d, agua nivel %d, %d ahogados" % [Config.NOMBRES_MAPA[estilo],
			_quien(juego.partida.resultado), int(juego.reloj_partida) / 60, int(juego.reloj_partida) % 60,
			maximo, ahogados.size()])
		juego.queue_free()
		await process_frame
	Config.POR_EQUIPO = 3
	Config.VIDA_BASE = 100
	Config.TNT_ENTERRADA = false
	Config.AGUA_DESDE = 0.0
	Config.ESTILO_MAPA = Mapa.Estilo.COLINAS



# Juega un turno entero y devuelve cómo terminó: cuerpo, pasar, tnt, mina o {} si se acabó el tiempo.
func _turno_final(bot: Bot, yo: Insecto, m: Mapa, insectos: Array) -> Dictionary:
	bot.nuevo_turno()
	for k in int(Config.TURNO_SEGUNDOS / PASO):
		var orden := bot.actualizar(PASO, yo, m, insectos)
		yo.avanzar(PASO, m, orden.get("direccion", Vector2.ZERO), orden.get("saltar", false), orden.get("subir", 0.0))
		for fin in ["cuerpo", "ramazo", "espina", "pasar", "tnt", "mina", "aereo", "bazuca", "metralleta"]:
			if orden.has(fin):
				orden.fin = fin
				orden.segundos = k * PASO
				return orden
	return {"fin": "tiempo"}


func _sin_armas() -> void:
	print("Sin armas a distancia (solo ataque aéreo, ya gastado)")
	var antes: Array = Config.ARMAS_ACTIVAS
	Config.ARMAS_ACTIVAS = [false, false, false, false, false, false, false, true]
	var m := _llano()
	var bot := _bot(1)
	bot.quedan[Armas.Arma.AEREO] = 0
	revisar(bot.sin_distancia(), "el bot sabe que no le queda nada a distancia")
	var yo := _en(6.5, 10.5, 1)
	var rival := _en(18.5, 12.5, 0)
	var orden := _turno_final(bot, yo, m, [rival, yo])
	revisar(orden.fin == "cuerpo" and orden.cuerpo == rival and Armas.alcanza(yo, rival),
		"camina %.0f bloques y le pega sin arma (%s, %.1f s)" % [Vector2(12, 2).length(), orden.fin, orden.get("segundos", 0.0)])
	# Lejos: no pasa al verlo, se acerca; al turno siguiente llega.
	yo = _en(3.5, 3.5, 1)
	rival = _en(28.5, 28.5, 0)
	var antes_lejos := yo.pos.distance_to(rival.pos)
	var segundos := Config.TURNO_SEGUNDOS
	Config.TURNO_SEGUNDOS = 12.0   # turno corto: no alcanza a llegar en uno
	var turnos := 0
	orden = {}
	while turnos < 4 and orden.get("fin", "") != "cuerpo":
		orden = _turno_final(bot, yo, m, [rival, yo])
		turnos += 1
	revisar(orden.get("fin", "") == "cuerpo" and turnos >= 2,
		"rival a %.0f bloques y turnos de 12 s: se acerca turno a turno y le pega en el turno %d" % [antes_lejos, turnos])
	Config.TURNO_SEGUNDOS = segundos
	# Pegado: siempre pega (antes era la mitad de las veces).
	var siempre := true
	for semilla in 12:
		var b := _bot(1, semilla)
		b.quedan[Armas.Arma.AEREO] = 0
		var cerca := _en(10.5, 10.5, 1)
		var otro := _en(11.6, 10.5, 0)
		otro.vida = 300   # que no lo bote ni lo remate
		siempre = siempre and _turno_final(b, cerca, m, [otro, cerca]).fin == "cuerpo"
	revisar(siempre, "pegado a un rival, pega las 12 veces")
	# Sin camino (agua al medio): pasa, sin trabarse.
	for z in range(2, 30):
		for x in range(14, 18):
			m.poner(Vector3i(x, 0, z), Mapa.AIRE)
	yo = _en(6.5, 10.5, 1)
	rival = _en(24.5, 10.5, 0)
	orden = _turno_final(bot, yo, m, [rival, yo])
	revisar(orden.fin == "pasar" and yo.vivo and yo.pos.x < 14.0, "con agua al medio no se tira: pasa (%s)" % orden.fin)

	# La partida que se trababa: bots con solo un ataque aéreo cada uno.
	var juego := _nuevo_juego(8, [true, true, true, true], 1)
	var vida_inicial: int = juego.insectos.reduce(func(t: int, i: Insecto) -> int: return t + i.vida, 0)
	var pasos := 0
	var turnos_jugados := 0
	var anterior := -1
	while turnos_jugados < 16 and juego.partida.fase != Partida.Fase.FIN and pasos < 200000:
		juego._physics_process(PASO)
		pasos += 1
		if juego.partida.fase == Partida.Fase.APUNTAR and anterior != Partida.Fase.APUNTAR:
			turnos_jugados += 1
		anterior = juego.partida.fase
		if pasos % 240 == 0:
			await process_frame
	var vida_final: int = juego.insectos.reduce(func(t: int, i: Insecto) -> int: return t + maxi(i.vida, 0), 0)
	var golpes := juego.registro.lineas.filter(func(l: Dictionary) -> bool:
		return l.get("causa", "") in Config.NOMBRES_ATAQUE.map(func(n: String) -> String: return n.to_lower())).size()
	revisar(golpes >= 4 and vida_final < vida_inicial,
		"4 bots, solo ataque aéreo: en %d turnos hubo %d golpes sin arma (vida total %d -> %d)" % [
			turnos_jugados, golpes, vida_inicial, vida_final])
	juego.queue_free()
	await process_frame
	Config.ARMAS_ACTIVAS = antes


func _armas_nuevas() -> void:
	print("Espina y Ramazo")
	var antes: Array = Config.ARMAS_ACTIVAS
	# Solo la espina: rival lejos (25 bloques) pero a la vista.
	Config.ARMAS_ACTIVAS = [false, false, false, false, false, false, false, false, true, false, false, false, false]
	var m := _llano()
	var aciertos := 0
	for semilla in 10:
		var b := _bot(1, semilla)
		var yo := _en(3.5, 15.5, 1)
		var rival := _en(28.5, 15.5, 0)
		var orden := _turno_final(b, yo, m, [rival, yo])
		if orden.fin == "espina":
			var origen := yo.pos + Vector3.UP * Armas.BOCA
			var res := Armas.espinazo(m, [rival, yo], yo, origen, orden.espina - origen)
			if not res.heridos.is_empty():
				aciertos += 1
	revisar(aciertos >= 5, "con un rival a la vista a 25 bloques, el bot normal usa la espina y acierta %d de 10" % aciertos)
	# Detrás de un muro alto no hay tiro recto: no la usa.
	_muro(m, 15, 4)
	var b2 := _bot(1)
	revisar(b2.blanco_espina(_en(3.5, 15.5, 1), m, [_en(28.5, 15.5, 0)]) == null, "tras un muro no hay blanco para la espina")
	# Ramazo: pegado a un rival en la orilla, lo empuja al agua.
	Config.ARMAS_ACTIVAS = [false, false, false, false, false, false, false, false, false, true, false, false, false]
	m = _llano()
	var yo := _en(26.5, 15.5, 1)
	var rival := _en(27.6, 15.5, 0)
	rival.vida = 300
	var orden := _turno_final(_bot(1), yo, m, [rival, yo])
	revisar(orden.fin == "ramazo" and orden.ramazo == rival, "pegado a un rival en la orilla, usa el ramazo (%s)" % orden.fin)
	# En medio de la isla, el golpe de siempre (el ramazo se guarda para botar).
	yo = _en(12.5, 15.5, 1)
	rival = _en(13.6, 15.5, 0)
	rival.vida = 300
	orden = _turno_final(_bot(1), yo, m, [rival, yo])
	revisar(orden.fin == "cuerpo", "en medio de la isla, el golpe sin arma (%s)" % orden.fin)
	Config.ARMAS_ACTIVAS = antes
