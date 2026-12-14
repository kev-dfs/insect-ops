extends SceneTree
## Pruebas de los insectos nuevos: termita, abeja, araña y luciérnaga.
## Sus habilidades, sus ataques sin arma, los efectos de varios turnos y el bot.

const Config = preload("res://scripts/config.gd")
const Mapa = preload("res://scripts/mapa.gd")
const Insecto = preload("res://scripts/insecto.gd")
const Armas = preload("res://scripts/armas.gd")
const Partida = preload("res://scripts/partida.gd")
const Bot = preload("res://scripts/bot.gd")
const Nuevas = preload("res://scripts/habilidades_nuevas.gd")
const Iconos = preload("res://scripts/iconos.gd")
const Registro = preload("res://scripts/registro.gd")

const PASO := 1.0 / 60.0
const T := Config.Tipo
var fallas := 0


func _init() -> void:
	Config.VIDA_BASE = 100
	_datos()
	_roer()
	_rasante()
	_tela()
	_destello()
	_ataques()
	_efectos()
	_luz()
	_bot()
	print("RESULTADO: ", "TODO BIEN" if fallas == 0 else "%d FALLAS" % fallas)
	quit(1 if fallas > 0 else 0)


func revisar(condicion: bool, que: String) -> void:
	print(("  ok    " if condicion else "  FALLA ") + que)
	if not condicion:
		fallas += 1


# Suelo plano de 1 bloque de alto (se camina a la altura 1).
func _llano() -> Mapa:
	var m := Mapa.new()
	for x in range(4, 40):
		for z in range(4, 28):
			m.poner(Vector3i(x, 0, z), Mapa.PIEDRA)
	return m


func _correr(i: Insecto, m: Mapa, segundos: float) -> void:
	for k in int(segundos / PASO):
		i.avanzar(PASO, m)


func _nuevo(tipo: int, pos := Vector3(10.5, 1.001, 10.5), equipo := 0) -> Insecto:
	var i := Insecto.new(tipo, equipo, pos)
	i.en_suelo = true
	return i


func _datos() -> void:
	print("Datos")
	revisar(Config.NOMBRES.size() == 8 and Config.NOMBRES[T.LUCIERNAGA] == "Luciérnaga", "hay 8 insectos")
	revisar([Config.vida_de(T.TERMITA), Config.vida_de(T.ABEJA), Config.vida_de(T.ARANA),
		Config.vida_de(T.LUCIERNAGA)] == [90, 70, 100, 70], "vidas: termita 90, abeja 70, araña 100, luciérnaga 70")
	for tabla in [Config.NOMBRES_HABILIDAD, Config.NOMBRES_ATAQUE, Config.ATAQUE_DANO, Config.ATAQUE_EMPUJE,
			Config.ATAQUE_ELEVACION, Iconos.DE_CUERPO]:
		if tabla.size() != 8:
			revisar(false, "una tabla no tiene 8: %s" % [tabla])
			return
	revisar(true, "todas las tablas por insecto tienen 8")
	for t in Nuevas.NUEVOS:
		var causa: String = Config.NOMBRES_ATAQUE[t].to_lower()
		if not Registro.CON.has(causa) or not Iconos.DE_CAUSA.has(causa):
			revisar(false, "falta «%s» en el historial o en los íconos" % causa)
			return
	revisar(true, "cada ataque nuevo tiene texto en el historial e ícono")


func _roer() -> void:
	print("Termita: roer")
	var m := _llano()
	for x in range(11, 15):
		m.poner(Vector3i(x, 1, 10), Mapa.MADERA)
	var i := _nuevo(T.TERMITA)
	i.vida = 50
	revisar(Nuevas.roer(i, m, Vector2.RIGHT), "roe frente a 4 bloques de madera")
	revisar(range(11, 15).all(func(x: int) -> bool: return m.tipo(Vector3i(x, 1, 10)) == Mapa.AIRE),
		"  los 4 desaparecen")
	revisar(i.vida == 62, "  recupera 12 de vida (quedó en %d)" % i.vida)
	revisar(absf(i.pos.x - 10.5) < 0.01, "  y no se mueve")

	m = _llano()
	for x in range(11, 18):
		m.poner(Vector3i(x, 1, 10), Mapa.MADERA)
	i = _nuevo(T.TERMITA)
	i.vida = 10
	Nuevas.roer(i, m, Vector2.RIGHT)
	revisar(i.vida == 25 and m.tipo(Vector3i(17, 1, 10)) == Mapa.MADERA,
		"con 7 de madera come 6 y se cura lo más 15 (quedó en %d)" % i.vida)

	m = _llano()
	m.poner(Vector3i(11, 1, 10), Mapa.PIEDRA)
	m.poner(Vector3i(12, 1, 10), Mapa.TIERRA)
	i = _nuevo(T.TERMITA)
	var partida := Partida.new([i, _nuevo(T.HORMIGA, Vector3(20.5, 1.001, 20.5), 1)])
	partida.empezar(0)
	partida.fase = Partida.Fase.APUNTAR
	revisar(not partida.usar_habilidad(m, Vector2.RIGHT, 0.0) and not partida.habilidad_usada,
		"frente a piedra no roe nada y la habilidad no se gasta")
	revisar(m.tipo(Vector3i(12, 1, 10)) == Mapa.TIERRA, "  lo de atrás de la piedra queda")
	i.vida = Config.vida_de(T.TERMITA)
	m.poner(Vector3i(11, 1, 10), Mapa.MADERA)
	Nuevas.roer(i, m, Vector2.RIGHT)
	revisar(i.vida == Config.vida_de(T.TERMITA), "con la vida llena no pasa de su máximo")


func _rasante() -> void:
	print("Abeja: vuelo rasante")
	# Tierra, 6 bloques sin suelo (agua) y tierra otra vez.
	var m := Mapa.new()
	for x in range(4, 30):
		if x >= 12 and x < 18:
			continue
		for z in range(4, 20):
			m.poner(Vector3i(x, 0, z), Mapa.PIEDRA)
	var i := _nuevo(T.ABEJA, Vector3(11.5, 1.001, 10.5))
	revisar(Nuevas.rasante(i, m, Vector2.RIGHT), "parte el vuelo rasante")
	_correr(i, m, 3.0)
	revisar(i.vivo and i.en_suelo and i.pos.x > 18.0 and absf(i.pos.y - 1.0) < 0.05,
		"cruza 6 bloques de vacío y llega a la otra orilla (x=%.1f, y=%.2f)" % [i.pos.x, i.pos.y])
	revisar(absf(i.pos.x - 11.5 - Config.RASANTE_LARGO) < 0.5, "  avanza unos 8 bloques")

	m = _llano()
	for z in range(4, 28):
		m.poner(Vector3i(14, 1, z), Mapa.PIEDRA)
		m.poner(Vector3i(14, 2, z), Mapa.PIEDRA)
	i = _nuevo(T.ABEJA)
	Nuevas.rasante(i, m, Vector2.RIGHT)
	_correr(i, m, 3.0)
	revisar(i.pos.x < 14.0 and i.pos.x > 13.0 and not Nuevas.moviendose(i), "si choca con un muro, se detiene ahí")


func _tela() -> void:
	print("Araña: tela")
	var m := _llano()
	for y in range(1, 6):
		for z in range(4, 28):
			m.poner(Vector3i(14, y, z), Mapa.PIEDRA)
	var i := _nuevo(T.ARANA)
	var vida := i.vida
	revisar(Nuevas.tela(i, m, Vector2.RIGHT, 0.75), "apunta a lo alto del muro y lanza la tela")
	_correr(i, m, 4.0)
	revisar(i.en_suelo and i.pos.y > 5.9 and floori(i.pos.x) == 14,
		"queda arriba del muro de 5 (x=%.1f, y=%.1f)" % [i.pos.x, i.pos.y])
	revisar(i.vida == vida, "  sin daño al llegar")

	m = _llano()
	i = _nuevo(T.ARANA)
	revisar(not Nuevas.tela(i, m, Vector2.RIGHT, 0.9), "sin bloques en la mira, no se activa")


func _destello() -> void:
	print("Luciérnaga: destello")
	var m := _llano()
	var yo := _nuevo(T.LUCIERNAGA)
	var cerca := _nuevo(T.HORMIGA, Vector3(14.5, 1.001, 10.5), 1)
	var tapado := _nuevo(T.HORMIGA, Vector3(10.5, 1.001, 15.5), 1)
	var lejos := _nuevo(T.HORMIGA, Vector3(25.5, 1.001, 10.5), 1)
	var amigo := _nuevo(T.HORMIGA, Vector3(12.5, 1.001, 10.5), 0)
	for x in range(8, 14):
		m.poner(Vector3i(x, 1, 13), Mapa.PIEDRA)
		m.poner(Vector3i(x, 2, 13), Mapa.PIEDRA)
	var todos := [yo, cerca, tapado, lejos, amigo]
	Nuevas.destello(yo, m, todos)
	revisar(cerca.encandilado, "encandila al rival que la ve a 4 bloques")
	revisar(not tapado.encandilado, "  no al que está a 5 bloques detrás de un muro")
	revisar(not lejos.encandilado and not amigo.encandilado, "  ni al lejano ni a los de su equipo")
	var partida := Partida.new(todos)
	partida.empezar(1)   # turno del rival encandilado
	revisar(partida.actual() == cerca and partida.tiempo == Config.TURNO_SEGUNDOS - Config.DESTELLO_MENOS,
		"su turno dura 10 segundos menos (%.0f)" % partida.tiempo)
	partida._tomar(0)
	revisar(not cerca.encandilado, "  y al terminar su turno se le pasa")
	var antes := Config.TURNO_SEGUNDOS
	Config.TURNO_SEGUNDOS = 12.0
	cerca.encandilado = true
	partida._tomar(1)
	revisar(partida.tiempo == Config.TURNO_MINIMO, "nunca menos de 5 segundos")
	Config.TURNO_SEGUNDOS = antes


func _ataques() -> void:
	print("Ataques sin arma")
	var m := _llano()
	var abeja := _nuevo(T.ABEJA)
	var rival := _nuevo(T.HORMIGA, Vector3(11.5, 1.001, 10.5), 1)
	rival.vida = 70
	var res := Armas.atacar_cuerpo(abeja, rival, m)
	revisar(rival.vida == 60 and rival.veneno == Config.VENENO_TURNOS and res.heridos[0].causa == "aguijón",
		"aguijón: de 70 queda en 60 y envenenado por 3 turnos")

	var arana := _nuevo(T.ARANA)
	rival = _nuevo(T.HORMIGA, Vector3(11.5, 1.001, 10.5), 1)
	Armas.atacar_cuerpo(arana, rival, m)
	revisar(rival.vida == Config.vida_de(T.HORMIGA) - 15 and rival.pegado and not rival.empujado,
		"atrapar: quita 15, lo deja pegado y no lo mueve")

	m = _llano()
	for z in range(8, 14):
		m.poner(Vector3i(13, 1, z), Mapa.MADERA)
	var luz := _nuevo(T.LUCIERNAGA)
	rival = _nuevo(T.HORMIGA, Vector3(11.5, 1.001, 10.5), 1)
	Armas.atacar_cuerpo(luz, rival, m)
	revisar(rival.vida == Config.vida_de(T.HORMIGA) - 20 and m.fuego.has(Vector3i(13, 1, 10)),
		"chispazo junto a una pared de madera: quita 20 y la madera se prende")

	m = _llano()
	for p in [Vector3i(12, 1, 10), Vector3i(11, 1, 11), Vector3i(11, 2, 9)]:
		m.poner(p, Mapa.TIERRA)
	var termita := _nuevo(T.TERMITA)
	rival = _nuevo(T.HORMIGA, Vector3(11.5, 1.001, 10.5), 1)
	Armas.atacar_cuerpo(termita, rival, m)
	revisar(rival.vida == Config.vida_de(T.HORMIGA) - 20, "mordisco: quita 20")
	var trizados := [Vector3i(12, 1, 10), Vector3i(11, 1, 11), Vector3i(11, 2, 9)].filter(
		func(p: Vector3i) -> bool: return m.tipo(p) == Mapa.AIRE or m.golpes[m._indice(p)] > 0)
	revisar(trizados.size() == 3, "  y triza los bloques que tiene alrededor el rival")


func _efectos() -> void:
	print("Efectos de varios turnos")
	var victima := _nuevo(T.HORMIGA, Vector3(11.5, 1.001, 10.5), 1)
	var otro := _nuevo(T.HORMIGA, Vector3(20.5, 1.001, 10.5), 0)
	var partida := Partida.new([otro, victima])
	partida.empezar(0)
	victima.veneno = Config.VENENO_TURNOS
	var vida := victima.vida
	for k in 4:
		partida._tomar(1)
		partida._tomar(0)
	revisar(victima.vida == vida - 15 and victima.veneno == 0, "el veneno quita 5 en cada uno de sus 3 turnos y se acaba")
	victima.veneno = 1
	victima.veneno = Config.VENENO_TURNOS   # otro aguijón: se renueva, no se suma
	revisar(victima.veneno == 3, "un segundo aguijón lo deja en 3 turnos, no en 4")
	victima.veneno = 1
	victima.vida = 4
	partida._tomar(1)
	revisar(not victima.vivo and partida.al_empezar.veneno == 5,
		"el veneno puede dejarlo fuera de juego (lo decidió el dueño)")

	var m := _llano()
	var pegado := _nuevo(T.HORMIGA, Vector3(11.5, 1.001, 10.5), 1)
	var yo := _nuevo(T.HORMIGA, Vector3(20.5, 1.001, 10.5), 0)
	partida = Partida.new([yo, pegado])
	partida.empezar(0)
	pegado.pegado = true
	partida._tomar(1)
	revisar(pegado.pegado, "el pegado dura su turno")
	for k in int(1.0 / PASO):
		pegado.avanzar(PASO, m, Vector2.RIGHT, k == 0)
	revisar(absf(pegado.pos.x - 11.5) < 0.01 and pegado.pos.y < 1.05, "  pegado no camina ni salta")
	partida.fase = Partida.Fase.APUNTAR
	revisar(partida.puede_atacar() and partida.puede_habilidad(), "  pero puede atacar y usar su habilidad")
	partida._tomar(0)
	revisar(not pegado.pegado, "  y al terminar su turno se despega")
	revisar(Nuevas.efectos(_con_todo()) == ["Envenenado (2)", "Pegado", "Encandilado"],
		"la tarjeta y la etiqueta dicen los efectos")


func _con_todo() -> Insecto:
	var i := _nuevo(T.HORMIGA)
	i.veneno = 2
	i.pegado = true
	i.encandilado = true
	return i


func _luz() -> void:
	print("Luciérnaga: minas y TNT a la vista")
	var m := _llano()
	m.poner(Vector3i(16, 0, 10), Mapa.TNT)   # enterrada a 6 bloques
	m.poner(Vector3i(30, 0, 10), Mapa.TNT)   # lejos
	m.minas[Vector3i(13, 1, 10)] = {"armada": true, "dueno": 1}
	var luz := _nuevo(T.LUCIERNAGA)
	var vistas := Nuevas.iluminadas(m, [luz])
	revisar(Vector3i(16, 0, 10) in vistas and Vector3i(13, 1, 10) in vistas, "marca la TNT enterrada a 6 bloques y la mina")
	revisar(not Vector3i(30, 0, 10) in vistas, "  pero no la que está a 20")
	luz.vivo = false
	revisar(Nuevas.iluminadas(m, [luz]).is_empty(), "sin luciérnaga en juego no marca nada")


func _bot() -> void:
	print("El bot usa las habilidades nuevas")
	var bot := Bot.new()
	# Termita frente a madera, con el rival al otro lado.
	var m := _llano()
	for x in range(12, 15):
		m.poner(Vector3i(x, 1, 10), Mapa.MADERA)
	var yo := _nuevo(T.TERMITA)
	bot.rival = _nuevo(T.HORMIGA, Vector3(17.5, 1.001, 10.5), 1)
	revisar(not bot.planear_habilidad(yo, m, [yo, bot.rival]).is_empty(), "la termita roe hacia su rival")
	# Abeja con agua entre medio.
	m = Mapa.new()
	for x in range(4, 36):
		if x >= 12 and x < 17:
			continue
		for z in range(4, 20):
			m.poner(Vector3i(x, 0, z), Mapa.PIEDRA)
	yo = _nuevo(T.ABEJA, Vector3(11.5, 1.001, 10.5))
	bot.rival = _nuevo(T.HORMIGA, Vector3(24.5, 1.001, 10.5), 1)
	var plan := bot.planear_habilidad(yo, m, [yo, bot.rival])
	revisar(not plan.is_empty() and plan.llega.x > 17.0, "la abeja cruza volando hacia su rival")
	# Araña al pie de un muro con el rival arriba.
	m = _llano()
	for x in range(14, 24):
		for y in range(1, 5):
			for z in range(4, 28):
				m.poner(Vector3i(x, y, z), Mapa.PIEDRA)
	yo = _nuevo(T.ARANA)
	bot.rival = _nuevo(T.HORMIGA, Vector3(18.5, 5.001, 10.5), 1)
	plan = bot.planear_habilidad(yo, m, [yo, bot.rival])
	revisar(not plan.is_empty() and plan.llega.y > 4.5, "la araña trepa con la tela hacia su rival")
	# Luciérnaga con 2 rivales cerca.
	m = _llano()
	yo = _nuevo(T.LUCIERNAGA)
	var r1 := _nuevo(T.HORMIGA, Vector3(13.5, 1.001, 10.5), 1)
	var r2 := _nuevo(T.HORMIGA, Vector3(10.5, 1.001, 14.5), 1)
	bot.rival = r1
	revisar(not bot.planear_habilidad(yo, m, [yo, r1, r2]).is_empty(), "la luciérnaga encandila si hay 2 rivales cerca")
	revisar(bot.planear_habilidad(yo, m, [yo, r1]).is_empty(), "  y con uno solo no la gasta")

