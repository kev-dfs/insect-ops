extends SceneTree
## Pruebas de la granada, la escopeta, la mina, el lanzallamas, el ataque aéreo,
## los ataques sin arma y los usos limitados.

const Config = preload("res://scripts/config.gd")
const Mapa = preload("res://scripts/mapa.gd")
const Insecto = preload("res://scripts/insecto.gd")
const Armas = preload("res://scripts/armas.gd")
const Partida = preload("res://scripts/partida.gd")
const Juego = preload("res://scripts/juego.gd")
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
	await _en_partida()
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
	revisar(danos == Config.ATAQUE_DANO, "picada, patada, mordida y cornada quitan %s" % str(danos))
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


func _en_partida() -> void:
	print("En una partida")
	var juego := _plana()
	var yo := juego.partida.actual()
	var rival: Insecto = juego.insectos[1]
	juego._elegir_arma(Armas.Arma.AEREO)
	revisar(juego.apuntando_aereo() and juego._marca.distance_to(rival.pos) < 1.5,
		"tecla 8: la marca parte sobre el rival más cercano")
	var antes := juego._marca
	juego._mover_marca(Vector2(0, 3.0))
	revisar(juego._marca.z > antes.z + 2.9, "y se puede mover")
	juego._mover_marca(Vector2(0, -3.0))
	juego._apretar_disparo()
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


func _turno(bot: Bot, yo: Insecto, m: Mapa, insectos: Array) -> Dictionary:
	bot.nuevo_turno()
	for k in int(30.0 / PASO):
		var orden := bot.actualizar(PASO, yo, m, insectos)
		for clave in ["bazuca", "metralleta", "aereo", "granada", "escopeta", "llamas", "mina", "tnt", "cuerpo", "pasar"]:
			if orden.has(clave):
				return orden
		yo.avanzar(PASO, m, orden.get("direccion", Vector2.ZERO), orden.get("saltar", false))
	return {}
