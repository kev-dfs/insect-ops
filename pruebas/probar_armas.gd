extends SceneTree
## Pruebas de la bazuca y la metralleta.

const Config = preload("res://scripts/config.gd")
const Mapa = preload("res://scripts/mapa.gd")
const Insecto = preload("res://scripts/insecto.gd")
const Armas = preload("res://scripts/armas.gd")

const PASO := 1.0 / 60.0
var fallas := 0


func _init() -> void:
	_dano()
	_empuje()
	_tiro()
	_metralleta()
	_alcances()
	_muerte()
	print("RESULTADO: ", "TODO BIEN" if fallas == 0 else "%d FALLAS" % fallas)
	quit(1 if fallas > 0 else 0)


func revisar(condicion: bool, que: String) -> void:
	print(("  ok    " if condicion else "  FALLA ") + que)
	if not condicion:
		fallas += 1


# Al morir, el insecto explota y deja un hueco que se ve en la tierra.
func _muerte() -> void:
	print("Explosión al morir")
	var m := Mapa.new()
	for x in range(4, 18):
		for z in range(4, 18):
			for y in 3:
				m.poner(Vector3i(x, y, z), Mapa.TIERRA)
	var antes := _solidos(m)
	var res := Armas.explosion_muerte(m, [], Vector3(10.5, 3.2, 10.5))
	var rotos := antes - _solidos(m)
	revisar(rotos >= 8 and not m.solido(Vector3i(10, 2, 10)), "rompe la tierra bajo el insecto (%d bloques)" % rotos)
	revisar(not res.escombros.is_empty(), "y salen escombros")


func _solidos(m: Mapa) -> int:
	var n := 0
	for x in range(4, 18):
		for z in range(4, 18):
			for y in 3:
				if m.solido(Vector3i(x, y, z)):
					n += 1
	return n


func _llano() -> Mapa:
	var m := Mapa.new()
	for x in range(4, 28):
		for z in range(4, 28):
			m.poner(Vector3i(x, 0, z), Mapa.PIEDRA)
	return m


func _en(x: float, z: float, equipo := 0, tipo: int = Config.Tipo.HORMIGA) -> Insecto:
	var i := Insecto.new(tipo, equipo, Vector3(x, 1.001, z))
	i.en_suelo = true
	return i


func _correr(i: Insecto, m: Mapa, segundos: float) -> void:
	for k in int(segundos / PASO):
		i.avanzar(PASO, m)


func _dano() -> void:
	print("Daño de la bazuca")
	# El cuerpo llega 0,3 hacia cada lado y 0,8 hacia arriba.
	for caso in [[0.0, 50, "impacto directo"], [1.5, 25, "a 1,5 bloques"], [3.1, 0, "a más de 3 bloques"]]:
		var i := _en(10.5, 10.5)
		Armas.explotar(_llano(), [i], Vector3(10.8 + caso[0], 1.4, 10.5))
		revisar(i.vida == 100 - caso[1], "%s quita %d (quitó %d)" % [caso[2], caso[1], 100 - i.vida])
	var propio := _en(10.5, 10.5, 0)
	var amigo := _en(11.5, 10.5, 0)
	var rival := _en(9.5, 10.5, 1)
	var res := Armas.explotar(_llano(), [propio, amigo, rival], Vector3(10.5, 1.2, 10.5))
	revisar(res.heridos.size() == 3, "daña igual al que dispara, al compañero y al rival")
	var l := _en(10.5, 10.5, 0, Config.Tipo.LIBELULA)
	Armas.explotar(_llano(), [l], Vector3(10.5, 1.2, 10.5))
	Armas.explotar(_llano(), [l], Vector3(l.pos.x, l.pos.y + 0.2, l.pos.z))
	revisar(not l.vivo and l.vida == 0, "con dos impactos directos la libélula queda fuera")


func _empuje() -> void:
	print("Empuje")
	var cerca := _en(11.5, 10.5)
	var lejos := _en(12.8, 10.5)
	var m := _llano()
	Armas.explotar(m, [cerca, lejos], Vector3(10.0, 1.2, 10.5))
	revisar(cerca.vel.length() > lejos.vel.length() and lejos.vel.length() > 0.0, "empuja más fuerte al que está más cerca")
	var antes := cerca.pos.x
	_correr(cerca, m, 2.0)
	revisar(cerca.pos.x - antes > 1.0 and cerca.en_suelo and not cerca.empujado,
		"lo lanza lejos (%.1f bloques) y después se puede volver a mover" % (cerca.pos.x - antes))
	var borde := _en(27.2, 10.5)
	m = _llano()
	Armas.explotar(m, [borde], Vector3(25.8, 1.2, 10.5))
	_correr(borde, m, 3.0)
	revisar(not borde.vivo and borde.al_agua, "al borde de la isla lo tira al agua")


func _volar(p: Armas.Proyectil, m: Mapa, insectos: Array = []) -> Variant:
	while not p.terminado:
		var impacto: Variant = p.avanzar(PASO, m, insectos)
		if impacto != null:
			return impacto
	return null


func _tiro() -> void:
	print("Tiro de la bazuca")
	var m := _llano()
	var distancias := []
	for carga in [0.0, 0.3, 0.6]:
		var v := Vector3(1, 1, 0).normalized() * Armas.velocidad_bazuca(carga)
		var impacto: Variant = _volar(Armas.Proyectil.new(Vector3(5.0, 1.6, 10.5), v), m)
		distancias.append(impacto.x - 5.0 if impacto != null else 99.0)
	revisar(distancias[0] < distancias[1] and distancias[1] < distancias[2],
		"con más carga llega más lejos (%.1f, %.1f, %.1f bloques)" % distancias)
	var tirador := _en(10.5, 10.5)
	var blanco := _en(16.5, 10.5, 1)
	var p := Armas.Proyectil.new(Vector3(10.5, 1.6, 10.5), Vector3(20, 3.0, 0), tirador)
	var impacto: Variant = _volar(p, m, [tirador, blanco])
	revisar(impacto != null and blanco.caja().grow(0.2).has_point(impacto), "explota al tocar un insecto, no al salir")
	p = Armas.Proyectil.new(Vector3(20, 1.6, 10.5), Vector3(20, 5, 0))
	revisar(_volar(p, m) == null and p.al_agua, "si cae al agua se pierde sin explotar")


func _metralleta() -> void:
	print("Metralleta")
	var rafaga := Armas.Rafaga.new()
	var balas := 0
	var tiempo := 0.0
	while rafaga.restantes > 0:
		balas += rafaga.avanzar(PASO)
		tiempo += PASO
	revisar(balas == Config.METRALLETA_BALAS and absf(tiempo - Config.METRALLETA_DURACION) < 0.08,
		"%d balas en 1,5 segundos (%d en %.2f)" % [Config.METRALLETA_BALAS, balas, tiempo])
	var azar := RandomNumberGenerator.new()
	azar.seed = 4
	var m := _llano()
	var tirador := _en(10.5, 10.5)
	var blanco := _en(14.5, 10.5, 1)
	var origen := tirador.pos + Vector3.UP * Armas.BOCA
	var apunta := blanco.caja().get_center() - origen
	for k in Config.METRALLETA_BALAS:
		Armas.bala(m, [tirador, blanco], tirador, origen, Armas.dispersar(apunta, azar))
	revisar(blanco.vida == 100 - Config.METRALLETA_BALAS * Config.METRALLETA_DANO,
		"a 4 bloques entran todas las balas (vida %d)" % blanco.vida)
	# De lejos se abre: a 13 bloques entra menos de la mitad.
	var lejano := _en(23.5, 10.5, 1)
	apunta = lejano.caja().get_center() - origen
	for k in Config.METRALLETA_BALAS:
		Armas.bala(m, [tirador, lejano], tirador, origen, Armas.dispersar(apunta, azar))
	revisar(lejano.vida > 100 - Config.METRALLETA_BALAS * Config.METRALLETA_DANO / 2,
		"a 13 bloques la ráfaga se abre y quita menos de la mitad (%d)" % (100 - lejano.vida))
	revisar(tirador.vida == 100, "las balas no tocan al que dispara")
	blanco = _en(17.5, 10.5, 1)
	for y in range(1, 4):
		for z in range(9, 13):
			m.poner(Vector3i(14, y, z), Mapa.TIERRA)
	var antes := m.contar()
	var res := Armas.bala(m, [tirador, blanco], tirador, origen, apunta)
	revisar(res.insecto == null and res.bloque != null and blanco.vida == 100, "un bloque en medio protege al rival")
	for k in 29:
		Armas.bala(m, [tirador, blanco], tirador, origen, apunta)
	revisar(m.contar() < antes, "y las balas van rompiendo el bloque")


# Dónde cae un tiro a máxima potencia en terreno plano, con el mejor ángulo.
func _alcances() -> void:
	print("Alcances")
	Config.ANCHO = 48
	var m := Mapa.new()
	for x in range(1, 47):
		for z in range(20, 29):
			m.poner(Vector3i(x, 0, z), Mapa.PIEDRA)
	var yo := _en(4.5, 24.5)
	var mejor := 0.0
	for grados in range(20, 66, 3):
		var alza := deg_to_rad(grados)
		var tiro := Armas.Proyectil.new(yo.pos + Vector3.UP * Armas.BOCA,
			Vector3(cos(alza), sin(alza), 0) * Armas.velocidad_bazuca(1.0), yo)
		var impacto: Variant = null
		while not tiro.terminado:
			impacto = tiro.avanzar(0.02, m, [yo])
		if impacto != null:
			mejor = maxf(mejor, impacto.x - yo.pos.x)
	revisar(mejor >= 18.0 and mejor <= 23.0, "la bazuca llega a %.1f bloques" % mejor)
	for caso in [[14.0, true], [16.0, false]]:
		var blanco := _en(yo.pos.x + caso[0], 24.5, 1)
		var origen := yo.pos + Vector3.UP * Armas.BOCA
		Armas.bala(m, [yo, blanco], yo, origen, blanco.caja().get_center() - origen)
		revisar((blanco.vida < 100) == caso[1], "la bala %s a %d bloques" % [
			"llega" if caso[1] else "no llega", int(caso[0])])
	Config.ANCHO = 32
