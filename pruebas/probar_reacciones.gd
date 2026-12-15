extends SceneTree
## Pruebas del dinamismo: gritos al atacar ("¡Aleluya!" con la granada), caras de enojo y de risa
## al recibir daño, la nube de pensar y el tic de los últimos segundos del turno.

const Config = preload("res://scripts/config.gd")
const Juego = preload("res://scripts/juego.gd")
const Insecto = preload("res://scripts/insecto.gd")
const Partida = preload("res://scripts/partida.gd")
const Armas = preload("res://scripts/armas.gd")
const Reacciones = preload("res://scripts/reacciones.gd")
const Sonidos = preload("res://scripts/sonidos.gd")
const InsectoVista = preload("res://scripts/insecto_vista.gd")

const PASO := 1.0 / 60.0

var fallas := 0


func _initialize() -> void:
	_correr()


func revisar(condicion: bool, que: String) -> void:
	print(("  ok    " if condicion else "  FALLA ") + que)
	if not condicion:
		fallas += 1


func _juego() -> Juego:
	Config.ANCHO = 48
	Config.POR_EQUIPO = 2
	var juego := Juego.new()
	juego.equipos_bot = [false, false]
	juego.niveles_bot = [1, 1]
	juego.tipos_elegidos = [2, 1, 3, 5]
	root.add_child(juego)
	return juego


func _correr() -> void:
	await process_frame
	root.add_child(Sonidos.new())
	var j := _juego()
	await process_frame
	var r := Reacciones.new(j)
	j.add_child(r)
	j.partida.fase = Partida.Fase.APUNTAR
	j.partida.tiempo = 30.0
	await _caras(j, r)
	await _gritos(j, r)
	await _pensar(j, r)
	await _apuro(j)
	_animaciones()
	print("RESULTADO: ", "TODO BIEN" if fallas == 0 else "%d FALLAS" % fallas)
	quit(1 if fallas > 0 else 0)


func _caras(j: Juego, r: Reacciones) -> void:
	print("Caras")
	var a: Insecto = j.insectos.filter(func(i: Insecto) -> bool: return i.equipo == 0)[0]
	var companero: Insecto = j.insectos.filter(func(i: Insecto) -> bool: return i.equipo == 0)[1]
	var v: Insecto = j.insectos.filter(func(i: Insecto) -> bool: return i.equipo == 1)[0]
	j.registro.dano(1.0, a, v, 20, "bazuca")
	revisar(r._globos.has(v) and r.caras_puestas.has("cara_enojada"), "el que recibe daño pone cara de enojo")
	revisar(r._globos.has(companero) and r.caras_puestas.has("cara_risa"), "el compañero del que atacó se ríe")
	revisar(not r._globos.has(a), "el que atacó no se pone cara (va a gritar)")
	for k in int(Reacciones.DURA / PASO) + 5:
		r._process(PASO)
	revisar(r._globos.is_empty(), "los globos se van solos")
	j.registro.dano(2.0, a, a, 10, "bazuca")
	revisar(r._globos.has(a) and not r._globos.has(companero), "si se daña solo: enojo, y nadie se ríe")
	r.quitar(a)


func _gritos(j: Juego, r: Reacciones) -> void:
	print("Gritos")
	var antes: int = Sonidos.pedidos.get("coro", 0)
	r.gritar(j.partida.actual(), Armas.Arma.GRANADA)
	revisar(r.gritos_dados.back() == "¡Aleluya!", "con la granada grita «¡Aleluya!»")
	revisar(Sonidos.yo._sonidos.has("coro"), "y suena un coro (existe el sonido)")
	r.gritar(j.partida.actual(), Armas.Arma.CUERPO)
	revisar(r.gritos_dados.back() == "¡%s!" % Config.NOMBRES_ATAQUE[j.partida.actual().tipo], "sin arma grita su ataque")
	revisar(Reacciones.GRITOS.size() == Armas.NOMBRES.size(), "cada arma tiene su grito")
	# Al pasar de apuntar a disparar grita solo.
	r.quitar(j.partida.actual())
	var cuantos := r.gritos_dados.size()
	j.arma = Armas.Arma.BAZUCA
	r._process(PASO)
	j.partida.fase = Partida.Fase.DISPARO
	r._process(PASO)
	revisar(r.gritos_dados.size() == cuantos + 1 and r.gritos_dados.back() == "¡Fuego!", "al disparar la bazuca: «¡Fuego!»")
	j.partida.fase = Partida.Fase.APUNTAR
	r.quitar(j.partida.actual())
	await process_frame


func _pensar(j: Juego, r: Reacciones) -> void:
	print("Pensar")
	var yo: Insecto = j.partida.actual()
	r._quieto = 0.0
	for k in int((Reacciones.PENSAR_DESDE - 1.0) / PASO):
		r._process(PASO)
	revisar(not r._globos.has(yo), "a los 4 segundos quieto todavía no piensa")
	for k in int(1.5 / PASO):
		r._process(PASO)
	revisar(r._globos.has(yo) and r._globos[yo].get("pensando", false), "a los 5 segundos quieto: nube de «mmm…»")
	j.giro += 0.5   # mueve el mouse
	r._process(PASO)
	revisar(not r._globos.has(yo), "al moverse, la nube se va")
	await process_frame


func _apuro(j: Juego) -> void:
	print("Últimos segundos")
	var tic: int = Sonidos.pedidos.get("tic", 0)
	var tac: int = Sonidos.pedidos.get("tac", 0)
	j.partida.fase = Partida.Fase.APUNTAR
	for t in [6.5, 5.5, 4.5, 3.5, 2.5, 1.5, 0.5]:
		j.partida.tiempo = t
		j._apuro(false)
	revisar(Sonidos.pedidos.get("tic", 0) - tic == 2, "a los 5 y 4: tic (%d)" % (Sonidos.pedidos.get("tic", 0) - tic))
	revisar(Sonidos.pedidos.get("tac", 0) - tac == 3, "a los 3, 2 y 1: tac, más agudo")
	revisar(j._reloj.get_theme_color("font_color") == Color(1.0, 0.3, 0.25), "el número se pone rojo")
	j.partida.tiempo = 20.0
	j._apuro(false)
	revisar(j._reloj.get_theme_color("font_color") == Color.WHITE and j._reloj.scale == Vector2.ONE, "con tiempo, vuelve a blanco")
	await process_frame


func _animaciones() -> void:
	print("Animaciones del cuerpo")
	var i := Insecto.new(Config.Tipo.HORMIGA, 0, Vector3(5, 1, 5))
	i.en_suelo = true
	var v := InsectoVista.new(i)
	root.add_child(v)
	v.actualizar(0.016, false)
	i.herir(10)
	v.actualizar(0.016, false)
	revisar(v.golpes_vistos == 1,
		"al recibir daño reacciona (golpes: %d)" % v.golpes_vistos)
	for k in 60:
		v.actualizar(0.016, false)
	revisar(v.cuerpo.position.x == 0.0, "y al rato se le pasa")
	i.corriendo = true
	for k in 30:
		v.actualizar(0.016, true)
	revisar(v.cuerpo.rotation.x < -0.1, "al correr se inclina hacia adelante (%.2f)" % v.cuerpo.rotation.x)
	i.corriendo = false
	for k in 60:
		v.actualizar(0.016, true)
	revisar(absf(v.cuerpo.rotation.x) < 0.02, "caminando vuelve a ir derecho")
	v.queue_free()
