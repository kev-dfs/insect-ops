extends SceneTree
## Pruebas de turnos, resultado, habilidades y radar.

const Config = preload("res://scripts/config.gd")
const Mapa = preload("res://scripts/mapa.gd")
const Seguimiento = preload("res://scripts/camara_seguimiento.gd")
const Insecto = preload("res://scripts/insecto.gd")
const Partida = preload("res://scripts/partida.gd")
const Radar = preload("res://scripts/radar.gd")

const PASO := 1.0 / 60.0
var fallas := 0


func _init() -> void:
	_turnos()
	_resultado()
	_una_habilidad()
	_vuelo()
	_gran_salto()
	_tunel()
	_caparazon()
	_radar()
	_varios_jugadores()
	_pasar()
	print("RESULTADO: ", "TODO BIEN" if fallas == 0 else "%d FALLAS" % fallas)
	quit(1 if fallas > 0 else 0)


func revisar(condicion: bool, que: String) -> void:
	print(("  ok    " if condicion else "  FALLA ") + que)
	if not condicion:
		fallas += 1


func _llano() -> Mapa:
	var m := Mapa.new()
	for x in range(4, 28):
		for z in range(4, 28):
			m.poner(Vector3i(x, 0, z), Mapa.PIEDRA)
	return m


func _en(x: float, z: float, tipo: int = Config.Tipo.HORMIGA, equipo := 0) -> Insecto:
	var i := Insecto.new(tipo, equipo, Vector3(x, 1.001, z))
	i.en_suelo = true
	return i


# 3 contra 3: índices pares rojos, impares amarillos.
func _equipos() -> Array:
	var lista: Array = []
	for k in 6:
		lista.append(_en(8.5 + k * 3, 10.5, Config.Tipo.HORMIGA, k % 2))
	return lista


func _correr(p: Partida, segundos: float, hay_disparos := false) -> void:
	for k in int(segundos / PASO):
		p.avanzar(PASO, hay_disparos)


func _mover(i: Insecto, m: Mapa, segundos: float, dir := Vector2.ZERO) -> void:
	for k in int(segundos / PASO):
		i.avanzar(PASO, m, dir)


func _hasta_apuntar(p: Partida) -> void:
	for k in 2000:
		p.avanzar(PASO, false)
		if p.fase == Partida.Fase.APUNTAR:
			return


func _terminar_turno(p: Partida) -> void:
	p.tiempo = 0.0
	p.avanzar(PASO, false)
	_hasta_apuntar(p)


func _turnos() -> void:
	print("Turnos")
	var lista := _equipos()
	var p := Partida.new(lista)
	p.empezar()
	_hasta_apuntar(p)
	var orden := [p.activo]
	for k in 6:
		_terminar_turno(p)
		orden.append(p.activo)
	revisar(orden == [0, 1, 2, 3, 4, 5, 0], "se alternan los equipos y rota cada uno: %s" % str(orden))
	lista[3].herir(999)
	orden = []
	for k in 6:
		_terminar_turno(p)
		orden.append(p.activo)
	revisar(orden == [1, 2, 5, 4, 1, 0], "se salta al que quedó fuera: %s" % str(orden))
	_correr(p, 29.0)
	revisar(p.fase == Partida.Fase.APUNTAR, "a los 29 segundos sigue el turno")
	_correr(p, 1.1)
	revisar(p.fase != Partida.Fase.APUNTAR, "a los 30 termina")
	_hasta_apuntar(p)
	p.actual().herir(999)
	p.avanzar(PASO, false)
	revisar(p.fase == Partida.Fase.RESOLVER, "si el que juega queda fuera, el turno termina")
	_hasta_apuntar(p)
	revisar(p.atacar() and not p.atacar(), "solo se puede atacar una vez")
	p.termino_disparo()
	revisar(p.puede_moverse() and not p.puede_atacar(), "después de disparar puede moverse, sin atacar")
	_correr(p, 2.9)
	revisar(p.fase == Partida.Fase.RETIRADA, "la retirada dura 3 segundos")
	_correr(p, 1.3, true)
	revisar(p.fase == Partida.Fase.RESOLVER, "no cambia de turno mientras el cohete sigue volando")
	p.actual().en_suelo = false
	_correr(p, 0.5)
	revisar(p.fase == Partida.Fase.RESOLVER, "ni mientras alguien está cayendo")


func _resultado() -> void:
	print("Resultado")
	for caso in [[[1, 3, 5], 0, "gana el rojo"], [[0, 2, 4], 1, "gana el amarillo"],
			[[0, 1, 2, 3, 4, 5], Partida.EMPATE, "empate si caen todos a la vez"]]:
		var lista := _equipos()
		var p := Partida.new(lista)
		p.empezar()
		_hasta_apuntar(p)
		for k in caso[0]:
			lista[k].herir(999)
		p.tiempo = 0.0
		_correr(p, 1.0)
		revisar(p.fase == Partida.Fase.FIN and p.resultado == caso[1], caso[2])
		revisar(not p.puede_atacar() and not p.puede_moverse(), "  y ya no se puede jugar")


func _una_habilidad() -> void:
	print("Una habilidad por turno, antes de atacar")
	var m := _llano()
	var lista := _equipos()
	for i: Insecto in lista:
		i.tipo = Config.Tipo.ESCARABAJO
	var p := Partida.new(lista)
	p.empezar()
	revisar(not p.usar_habilidad(m, Vector2.UP, 0.0), "no se usa antes de que parta el turno")
	_hasta_apuntar(p)
	revisar(p.usar_habilidad(m, Vector2.UP, 0.0), "se usa una vez")
	revisar(not p.usar_habilidad(m, Vector2.UP, 0.0), "la segunda vez no")
	_terminar_turno(p)
	p.atacar()
	p.termino_disparo()
	revisar(not p.usar_habilidad(m, Vector2.UP, 0.0), "después de atacar no")


func _vuelo() -> void:
	print("Libélula")
	var m := _llano()
	var i := _en(8.5, 10.5, Config.Tipo.LIBELULA)
	i.usar_habilidad(m, Vector2.RIGHT, 0.0)
	_mover(i, m, 2.9, Vector2.RIGHT)
	revisar(i.volando > 0.0 and i.pos.x > 20.0 and i.pos.y > 1.8, "vuela casi 3 segundos (x=%.1f, y=%.1f)" % [i.pos.x, i.pos.y])
	_mover(i, m, 1.0)
	revisar(i.volando == 0.0 and i.en_suelo and i.vida == 80, "después baja sin daño")
	i = _en(24.5, 10.5, Config.Tipo.LIBELULA)
	i.usar_habilidad(m, Vector2.RIGHT, 0.0)
	_mover(i, m, 3.0, Vector2.RIGHT)
	_mover(i, m, 1.0)
	revisar(not i.vivo and i.al_agua, "si termina sobre el agua queda fuera")


func _saltar(i: Insecto, m: Mapa) -> float:
	i.usar_habilidad(m, Vector2.RIGHT, 0.0)
	var alto := 0.0
	for k in 200:
		i.avanzar(PASO, m, Vector2.RIGHT if i.gran_salto else Vector2.ZERO)
		alto = maxf(alto, i.pos.y - 1.0)
	return alto


func _gran_salto() -> void:
	print("Saltamontes")
	var m := _llano()
	var i := _en(8.5, 10.5, Config.Tipo.SALTAMONTES)
	var alto := _saltar(i, m)
	revisar(alto > 6.0 and alto < 6.6, "sube unos 6 bloques (%.1f)" % alto)
	revisar(absf(i.pos.x - 8.5 - 8.0) < 0.3 and i.vida == 100, "avanza 8 sin hacerse daño (%.1f)" % (i.pos.x - 8.5))
	for x in range(12, 20):
		for y in range(1, 6):
			for z in range(8, 14):
				m.poner(Vector3i(x, y, z), Mapa.TIERRA)
	i = _en(10.5, 10.5, Config.Tipo.SALTAMONTES)
	_saltar(i, m)
	revisar(i.pos.y > 5.9 and i.en_suelo and i.vida == 100, "sube a un cerro de 5 bloques sin perder vida")


func _tunel() -> void:
	print("Hormiga")
	var m := _llano()
	for x in range(12, 15):
		for y in range(1, 4):
			for z in range(8, 14):
				m.poner(Vector3i(x, y, z), Mapa.TIERRA)
	var i := _en(11.5, 10.5)
	revisar(i.usar_habilidad(m, Vector2.RIGHT, 0.0), "excava frente a un muro de 3 de grosor")
	_mover(i, m, 2.0)
	revisar(i.pos.x > 15.0 and i.en_suelo and i.vida == 100, "queda al otro lado (x=%.1f)" % i.pos.x)
	revisar(not m.solido(Vector3i(13, 1, 10)) and not m.solido(Vector3i(13, 2, 10)) and m.solido(Vector3i(13, 3, 10)),
		"el túnel mide 2 bloques de alto (y deja el techo)")
	# Un cerro más ancho que el túnel normal: sigue hasta salir, no queda enterrada.
	for x in range(10, 18):
		for y in range(1, 5):
			for z in range(4, 7):
				m.poner(Vector3i(x, y, z), Mapa.TIERRA)
	i = _en(9.5, 5.5)
	revisar(i.usar_habilidad(m, Vector2.RIGHT, 0.0), "excava un cerro de 8 de ancho")
	_mover(i, m, 4.0)
	revisar(i.pos.x > 18.0 and i.en_suelo, "sale por el otro lado (x=%.1f)" % i.pos.x)
	# La cámara dentro del túnel: cabe detrás de la hormiga, sin quedar metida en la tierra.
	var en_medio := Vector3(14.5, 1.001, 5.5)
	var toma := Seguimiento.calcular(m, en_medio, Seguimiento.giro_hacia(Vector3.RIGHT), 0.0)
	revisar(not m.solido(Vector3i(toma.posicion.floor())) and toma.posicion.x < 13.0,
		"en el túnel, la cámara va detrás y fuera de la tierra (x=%.1f, y=%.1f)" % [toma.posicion.x, toma.posicion.y])
	i = _en(20.5, 20.5)
	revisar(not i.usar_habilidad(m, Vector2.RIGHT, 0.0), "sin nada que romper, no gasta la habilidad")
	for y in range(1, 6):
		for x in range(4, 28):
			for z in range(18, 24):
				m.poner(Vector3i(x, y, z), Mapa.TIERRA)
	i = Insecto.new(Config.Tipo.HORMIGA, 0, Vector3(10.5, 6.001, 20.5))
	i.en_suelo = true
	revisar(i.usar_habilidad(m, Vector2.RIGHT, -0.8), "mirando hacia abajo excava en bajada")
	_mover(i, m, 3.0)
	revisar(i.vivo and i.pos.y < 2.0 and i.pos.y >= 1.0 and i.pos.x > 14.0,
		"baja sin llegar al agua (x=%.1f, y=%.1f)" % [i.pos.x, i.pos.y])


func _caparazon() -> void:
	print("Escarabajo")
	var m := _llano()
	var lista := _equipos()
	lista[0].tipo = Config.Tipo.ESCARABAJO
	lista[0].vida = 125
	var p := Partida.new(lista)
	p.empezar()
	_hasta_apuntar(p)
	p.usar_habilidad(m, Vector2.UP, 0.0)
	revisar(lista[0].herir(50) == 25 and lista[0].vida == 100, "un bazucazo directo le quita 25")
	_terminar_turno(p)
	revisar(lista[0].caparazon, "sigue cerrado en el turno del rival")
	for k in 5:
		_terminar_turno(p)
	revisar(p.activo == 0 and not lista[0].caparazon, "se abre cuando vuelve a tocarle")


func _radar() -> void:
	print("Radar")
	for giro in [0.0, 1.2, -2.5]:
		var derecha := Vector2(cos(giro), -sin(giro))
		var frente := Vector2(-sin(giro), -cos(giro))
		var a := Radar.punto(derecha * 5.0, giro)
		var b := Radar.punto(frente * 5.0, giro)
		revisar(a.x > 0 and absf(a.y) < 0.01 and b.y < 0 and absf(b.x) < 0.01,
			"con la cámara en %.1f, la derecha sale a la derecha y lo de adelante arriba" % giro)


func _varios_jugadores() -> void:
	print("Varios jugadores")
	var lista: Array = []
	for k in 8:
		lista.append(_en(5.5 + k * 2, 10.5, Config.Tipo.HORMIGA, k % 4))
	var p := Partida.new(lista)
	p.empezar(2)
	_hasta_apuntar(p)
	lista[3].herir(999)   # el jugador 4 pierde un insecto
	lista[7].herir(999)   # y el otro: queda fuera
	var orden := [p.actual().equipo]
	for k in 4:
		_terminar_turno(p)
		orden.append(p.actual().equipo)
	revisar(orden == [2, 0, 1, 2, 0], "en orden, saltando al que quedó fuera: %s" % str(orden))
	for k in [0, 4, 1, 5]:
		lista[k].herir(999)
	p.tiempo = 0.0
	_correr(p, 1.0)
	revisar(p.fase == Partida.Fase.FIN and p.resultado == 2, "gana el único que queda (jugador 3)")
	Config.VIDA_BASE = 150
	revisar(Config.vida_de(Config.Tipo.LIBELULA) == 120 and Config.vida_de(Config.Tipo.ESCARABAJO) == 188,
		"la vida base 150 da 120 a la libélula y 188 al escarabajo")
	Config.VIDA_BASE = 100


func _pasar() -> void:
	print("Pasar el turno")
	var p := Partida.new(_equipos())
	p.empezar()
	_hasta_apuntar(p)
	var antes := p.actual().equipo
	revisar(p.pasar(), "se puede pasar sin atacar")
	_hasta_apuntar(p)
	revisar(p.actual().equipo != antes, "  y juega el siguiente")
	p.atacar()
	revisar(not p.pasar() and p.fase == Partida.Fase.DISPARO, "no se puede en pleno disparo")
	p.termino_disparo()
	revisar(p.pasar() and p.fase == Partida.Fase.RESOLVER, "en la retirada evita esperar los 3 segundos")
