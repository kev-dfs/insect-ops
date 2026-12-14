extends SceneTree
## Pruebas del agua, los materiales, la TNT y los tipos de mapa.

const Config = preload("res://scripts/config.gd")
const Mapa = preload("res://scripts/mapa.gd")
const Insecto = preload("res://scripts/insecto.gd")
const Armas = preload("res://scripts/armas.gd")
const Bot = preload("res://scripts/bot.gd")

var fallas := 0


func _init() -> void:
	_agua()
	_materiales()
	_hielo()
	_goma()
	_madera()
	_tnt()
	_mapas()
	_bot_sube()
	print("RESULTADO: ", "TODO BIEN" if fallas == 0 else "%d FALLAS" % fallas)
	quit(1 if fallas > 0 else 0)


func revisar(condicion: bool, que: String) -> void:
	print(("  ok    " if condicion else "  FALLA ") + que)
	if not condicion:
		fallas += 1


func _suelo(tipo: int, alto := 1) -> Mapa:
	var m := Mapa.new()
	for x in range(4, 28):
		for z in range(4, 28):
			for y in alto:
				m.poner(Vector3i(x, y, z), tipo)
	return m


func _en(x: float, y: float, z: float, equipo := 0) -> Insecto:
	var i := Insecto.new(Config.Tipo.HORMIGA, equipo, Vector3(x, y, z))
	i.en_suelo = true
	return i


# Un valle: fondo de 1 bloque rodeado por un muro de 4 (con 3 en un punto).
func _valle() -> Mapa:
	var m := _suelo(Mapa.TIERRA)
	for k in range(10, 21):
		for y in range(1, 4):
			for p in [Vector3i(k, y, 10), Vector3i(k, y, 20), Vector3i(10, y, k), Vector3i(20, y, k)]:
				m.poner(p, Mapa.TIERRA)
	m.poner(Vector3i(20, 3, 15), Mapa.AIRE)   # el punto más bajo del borde: altura 3
	return m


func _agua() -> void:
	print("El agua sigue el terreno")
	Config.ANCHO = 32
	var m := _valle()
	var dentro := Vector3(15.5, 1.001, 15.5)
	var fuera := Vector3(7.5, 1.001, 15.5)
	m.subir_agua()
	revisar(m.hay_agua(fuera) and not m.hay_agua(dentro), "nivel 1: fuera hay agua, el valle sigue seco")
	m.subir_agua()
	revisar(not m.hay_agua(dentro + Vector3.UP * 0.0), "nivel 2: el valle sigue seco aunque el mar está más alto")
	var seco := _en(15.5, 1.001, 15.5)
	seco.avanzar(0.1, m)
	revisar(seco.vivo, "  y un insecto en el fondo sigue vivo")
	m.subir_agua()
	revisar(m.hay_agua(dentro) and m.hay_agua(Vector3(15.5, 3.2, 15.5)), "nivel 3: rebalsa por el punto bajo y lo llena")
	seco.avanzar(0.1, m)
	revisar(not seco.vivo and seco.al_agua, "  y el insecto del fondo se ahoga")

	m = _valle()
	m.subir_agua()
	m.subir_agua()
	m.poner(Vector3i(10, 1, 15), Mapa.AIRE)
	revisar(m.hay_agua(dentro), "si se rompe el muro bajo el nivel del mar, el agua entra")
	m = _valle()
	m.subir_agua()
	m.poner(Vector3i(10, 3, 15), Mapa.AIRE)
	revisar(not m.hay_agua(dentro), "romper el muro sobre el nivel del mar no lo inunda")

	var t := Armas.Proyectil.new(Vector3(7.5, 6, 7.5), Vector3.ZERO)
	var impacto: Variant = null
	while not t.terminado:
		impacto = t.avanzar(0.05, m, [])
	revisar(impacto == null and t.al_agua, "el cohete que cae al agua subida no explota")


func _materiales() -> void:
	print("Materiales")
	var huecos: Array = []
	for tipo in [Mapa.ARENA, Mapa.TIERRA, Mapa.PIEDRA, Mapa.CONCRETO]:
		var m := _suelo(tipo, 4)
		huecos.append(m.explotar(Vector3(16.5, 3.9, 16.5)).size())
	revisar(huecos[0] > huecos[1] and huecos[1] > huecos[2] and huecos[2] > huecos[3] and huecos[3] >= 1,
		"hueco de la bazuca en arena, tierra, piedra y concreto: %s bloques" % str(huecos))
	var duro := _suelo(Mapa.CONCRETO, 4)
	duro.explotar(Vector3(16.5, 3.9, 16.5))
	var trizado := Vector3i(17, 3, 17)   # a 1,5 del golpe: no alcanza a romperse
	revisar(duro.solido(trizado) and duro.golpes_de(trizado) > 0,
		"lo que queda al borde se triza (%d de %d balas)" % [duro.golpes_de(trizado), Config.BALAS_CONCRETO])
	var antes := duro.golpes_de(trizado)
	var faltan := 0
	while duro.solido(trizado):
		duro.golpear(trizado)
		faltan += 1
	revisar(faltan == Config.BALAS_CONCRETO - antes, "y esas balas se descuentan (%d para terminarlo)" % faltan)
	var balas: Array = []
	for tipo in [Mapa.ARENA, Mapa.TIERRA, Mapa.PIEDRA, Mapa.CONCRETO, Mapa.HIELO, Mapa.MADERA, Mapa.GOMA, Mapa.METAL]:
		var m := _suelo(tipo)
		var n := 1
		while not m.golpear(Vector3i(10, 0, 10)):
			n += 1
		balas.append(n)
	revisar(balas == [2, 3, 5, 10, 2, 4, 6, 20], "balas para romper cada uno: %s" % str(balas))

	# Un cohete de verdad contra un muro de metal, desde varios ángulos.
	var rotos := 0
	var tiros := 0
	for dz in [-4.0, -1.5, 0.0, 2.0, 5.0]:
		for dy in [1.0, 3.0, 5.0]:
			var m := _suelo(Mapa.PIEDRA)
			for y in range(1, 5):
				for z in range(10, 23):
					m.poner(Vector3i(18, y, z), Mapa.METAL)
			var origen := Vector3(12.0, 1.6, 16.3)
			var tiro := Armas.Proyectil.new(origen, Vector3(16.0, dy, dz))
			var impacto: Variant = null
			while not tiro.terminado:
				impacto = tiro.avanzar(0.05, m, [])
			if impacto == null or m.tipo(Vector3i(Vector3(impacto).floor())) != Mapa.METAL:
				continue
			tiros += 1
			var golpeado := Vector3i(Vector3(impacto).floor())
			Armas.explotar(m, [], impacto, Vector3.RIGHT, tiro.previo)
			rotos += int(not m.solido(golpeado))
	revisar(tiros >= 10 and rotos == tiros, "bazucazo directo en metal lo rompe (%d de %d)" % [rotos, tiros])

	# Un techo a 2 bloques del suelo y la explosión encima.
	var danos: Array = []
	for tipo in [Mapa.AIRE, Mapa.ARENA, Mapa.TIERRA, Mapa.PIEDRA, Mapa.CONCRETO]:
		var m := _suelo(Mapa.PIEDRA)
		for x in range(14, 19):
			for z in range(14, 19):
				m.poner(Vector3i(x, 2, z), tipo)
		var yo := _en(16.5, 1.001, 16.5)
		var arriba := Vector3(16.5, 3.05, 16.5)
		Armas.explotar(m, [yo], arriba - Vector3.UP * 0.1, Vector3.ZERO, arriba)
		danos.append(100 - yo.vida)
	revisar(danos[0] > danos[1] and danos[1] > danos[2] and danos[2] > danos[3] and danos[3] > 0 and danos[4] == 0,
		"daño bajo un techo de nada, arena, tierra, piedra y concreto: %s" % str(danos))


func _hielo() -> void:
	print("Hielo")
	var avances: Array = []
	var vuelos: Array = []
	for tipo in [Mapa.PIEDRA, Mapa.HIELO]:
		var m := _suelo(tipo)
		var yo := _en(8.5, 1.001, 16.5)
		for k in 60:
			yo.avanzar(1.0 / 60.0, m, Vector2.RIGHT)
		var solto := yo.pos.x
		for k in 120:
			yo.avanzar(1.0 / 60.0, m)
		avances.append(yo.pos.x - solto)
		yo = _en(8.5, 1.001, 16.5)
		yo.empujar(Vector3(6.0, 6.0, 0.0))
		for k in 240:
			yo.avanzar(1.0 / 60.0, m)
		vuelos.append(yo.pos.x - 8.5)
	revisar(avances[0] < 0.05 and avances[1] > 0.3, "al soltar la tecla: en piedra %.1f, en hielo %.1f" % avances)
	revisar(vuelos[1] > vuelos[0] + 2.0, "lanzado, termina más lejos: %.1f contra %.1f" % [vuelos[1], vuelos[0]])


func _goma() -> void:
	print("Goma")
	var m := _suelo(Mapa.GOMA)
	var yo := _en(16.5, 9.0, 16.5)
	yo.en_suelo = false
	var subio := 0.0
	var toco := false
	for k in 400:
		yo.avanzar(1.0 / 60.0, m)
		toco = toco or yo.pos.y < 1.1
		if toco:
			subio = maxf(subio, yo.pos.y)
	revisar(subio > 3.0 and yo.vida == 100 and yo.en_suelo,
		"cae 8 bloques: rebota hasta altura %.1f, queda con %d de vida" % [subio, yo.vida])
	m = _suelo(Mapa.PIEDRA)
	for y in range(1, 5):
		for z in range(14, 19):
			m.poner(Vector3i(18, y, z), Mapa.GOMA)
	yo = _en(15.5, 1.001, 16.5)
	yo.empujar(Vector3(12.0, 5.0, 0.0))
	var minimo := 0.0
	for k in 30:
		yo.avanzar(1.0 / 60.0, m)
		minimo = minf(minimo, yo.vel.x)
	revisar(minimo < -6.0, "lanzado contra un muro de goma, vuelve (%.1f)" % minimo)


func _madera() -> void:
	print("Madera y fuego")
	var m := _suelo(Mapa.PIEDRA)
	for x in range(10, 22):
		m.poner(Vector3i(x, 1, 16), Mapa.MADERA)
	for k in 3:
		m.golpear(Vector3i(10, 1, 16))
	revisar(m.fuego.is_empty() and m.solido(Vector3i(10, 1, 16)), "las balas no la prenden")
	Armas.explotar(m, [], Vector3(10.5, 1.5, 16.5))
	var ardiendo := m.fuego.size()
	revisar(ardiendo >= 1, "un cohete rompe lo cercano y prende lo del borde (%d ardiendo)" % ardiendo)
	var borde: Vector3i = m.fuego.keys()[0]
	var yo := _en(borde.x + 0.5, 1.001, 17.3)
	var res := Armas.avanzar_fuego(m, [yo])
	revisar(yo.vida == 90 and res.heridos.size() == 1, "el que está pegado pierde 10 (vida %d)" % yo.vida)
	revisar(not m.solido(borde) and m.fuego.has(borde + Vector3i.RIGHT),
		"lo que ardía se consume y el fuego pasa al de al lado")
	for k in 12:
		Armas.avanzar_fuego(m, [])
	revisar(m.fuego.is_empty() and not m.solido(Vector3i(21, 1, 16)), "termina quemando toda la fila")

	m = _suelo(Mapa.PIEDRA)
	m.poner(Vector3i(16, 1, 16), Mapa.MADERA)
	m.poner(Vector3i(17, 1, 16), Mapa.TNT)
	m.incendiar(Vector3i(16, 1, 16))
	Armas.avanzar_fuego(m, [])
	revisar(m.detonadas == [Vector3i(17, 1, 16)], "el fuego enciende la TNT vecina")


func _tnt() -> void:
	print("TNT")
	var m := _suelo(Mapa.PIEDRA)
	m.poner(Vector3i(16, 1, 16), Mapa.TNT)
	m.poner(Vector3i(18, 1, 16), Mapa.TNT)
	var tirador := _en(8.5, 1.001, 16.5)
	var cerca := _en(16.5, 1.001, 18.5, 1)
	var res := Armas.bala(m, [tirador, cerca], tirador, Vector3(8.5, 1.5, 16.5), Vector3.RIGHT)
	Armas.bala(m, [tirador], tirador, Vector3(8.5, 1.5, 16.5), Vector3.RIGHT)
	revisar(res.encendio, "una bala la enciende")
	var cadena := Armas.encadenar(m, [tirador, cerca])
	revisar(cadena.tnt.size() == 2, "y una alcanza a la otra (%d estallidos)" % cadena.tnt.size())
	revisar(cerca.vida < 100, "daña a quien está cerca (quedó con %d)" % cerca.vida)

	m = _suelo(Mapa.TIERRA, 4)
	m.poner(Vector3i(16, 2, 16), Mapa.TNT)   # enterrada bajo un bloque
	Armas.explotar(m, [], Vector3(16.5, 3.9, 16.5))
	res = Armas.encadenar(m, [])
	revisar(res.tnt.size() == 1, "un bazucazo encima detona la que está enterrada")


func _mapas() -> void:
	print("Tipos de mapa")
	Config.ANCHO = 72
	Config.TNT_ENTERRADA = true
	var azar := RandomNumberGenerator.new()
	for estilo in Mapa.Estilo.AL_AZAR:
		Config.ESTILO_MAPA = estilo
		var m := Mapa.new()
		m.generar(5)
		var tierra := 0
		for h in m.alturas:
			tierra += int(h > 0)
		var isla := m.isla_principal().size()
		azar.seed = 5
		var lugares := Insecto.posiciones_iniciales(m, 12, azar)
		var orilla := Insecto.distancia_al_agua(m)
		var expuestos := lugares.filter(func(p: Vector3) -> bool:
			return orilla[floori(p.x) + floori(p.z) * Config.ANCHO] < Config.ORILLA_MARGEN).size()
		revisar(expuestos == 0, "%s: nadie parte a menos de %d bloques del agua" % [Config.NOMBRES_MAPA[estilo],
			Config.ORILLA_MARGEN])
		revisar(isla * 100 / tierra >= 80 and lugares.size() == 12 and m.bloques.count(Mapa.TNT) >= 5,
			"%s: %d %% caminable, %d TNT, 12 insectos ubicados" % [Config.NOMBRES_MAPA[estilo],
			isla * 100 / tierra, m.bloques.count(Mapa.TNT)])
		revisar((m.bloques.count(Mapa.CONCRETO) > 0) == (estilo == Mapa.Estilo.RUINAS),
			"  concreto solo en Ruinas")
		if estilo == Mapa.Estilo.NEVADO:
			revisar(m.bloques.count(Mapa.HIELO) > 100, "  hielo en Nevado (%d)" % m.bloques.count(Mapa.HIELO))
		if estilo == Mapa.Estilo.PUEBLO:
			var cuantos := [m.bloques.count(Mapa.MADERA), m.bloques.count(Mapa.GOMA), m.bloques.count(Mapa.METAL)]
			revisar(cuantos.all(func(n: int) -> bool: return n >= 4), "  madera, goma y metal en Pueblo: %s" % str(cuantos))
	Config.TNT_ENTERRADA = false
	Config.ESTILO_MAPA = Mapa.Estilo.COLINAS
	Config.ANCHO = 32


# Terreno bajo con una escalera hacia un cerro: con el agua encima, el bot sube.
func _bot_sube() -> void:
	print("El bot busca altura")
	var m := _suelo(Mapa.TIERRA)
	for k in 5:
		for x in range(14 + k, 24):
			for z in range(8, 20):
				m.poner(Vector3i(x, 1 + k, z), Mapa.TIERRA)
	var alturas: Array = []
	for viene in [false, true]:
		var yo := _en(9.5, 1.001, 13.5)
		var rival := _en(9.5, 1.001, 24.5, 1)
		var bot := Bot.new()
		bot.nivel = 0
		bot.agua_viene = viene
		bot.nuevo_turno()
		for paso in 1500:
			var o := bot.actualizar(1.0 / 60.0, yo, m, [yo, rival])
			if o.has("bazuca") or o.has("metralleta") or o.get("pasar", false):
				break
			yo.avanzar(1.0 / 60.0, m, o.get("direccion", Vector2.ZERO), o.get("saltar", false))
		alturas.append(yo.pos.y)
	revisar(alturas[1] >= 3.0 and alturas[0] < 2.0,
		"sin aviso queda a altura %.0f; si viene el agua sube a %.0f" % alturas)

