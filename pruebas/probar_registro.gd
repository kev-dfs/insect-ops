extends SceneTree
## Pruebas de la TNT al excavar y del historial de la partida.

const Config = preload("res://scripts/config.gd")
const Mapa = preload("res://scripts/mapa.gd")
const Insecto = preload("res://scripts/insecto.gd")
const Armas = preload("res://scripts/armas.gd")
const Bot = preload("res://scripts/bot.gd")
const Juego = preload("res://scripts/juego.gd")
const Partida = preload("res://scripts/partida.gd")

const PASO := 1.0 / 60.0

var fallas := 0


func _initialize() -> void:
	_correr_todo()


func _correr_todo() -> void:
	await process_frame
	await _excavar_tnt()
	_bot_no_pica()
	await _lineas()
	await _ventana()
	print("RESULTADO: ", "TODO BIEN" if fallas == 0 else "%d FALLAS" % fallas)
	quit(1 if fallas > 0 else 0)


func revisar(condicion: bool, que: String) -> void:
	print(("  ok    " if condicion else "  FALLA ") + que)
	if not condicion:
		fallas += 1


# Una partida de 2 personas sobre un piso plano, lista para actuar.
func _plana(semilla := 3) -> Juego:
	Config.POR_EQUIPO = 2
	var juego := Juego.new()
	juego.equipos_bot = [false, false]
	juego.tipos_elegidos = [Config.Tipo.HORMIGA, Config.Tipo.HORMIGA, Config.Tipo.HORMIGA, Config.Tipo.HORMIGA]
	juego.equipo_inicial = 0
	root.add_child(juego)
	juego.set_physics_process(false)
	juego.set_process(false)
	juego.nueva_partida(semilla, juego.tipos_elegidos.duplicate())
	var m: Mapa = juego.mapa
	for x in Config.ANCHO:
		for z in Config.ANCHO:
			for y in Config.ALTO:
				m.poner(Vector3i(x, y, z), Mapa.PIEDRA if y == 0 else Mapa.AIRE)
	for k in juego.insectos.size():
		var i: Insecto = juego.insectos[k]
		i.pos = Vector3(10.5 + 8 * k, 1.001, 10.5)
		i.en_suelo = true
	_avanzar(juego, 2.0)
	return juego


func _avanzar(juego: Juego, segundos: float) -> void:
	for k in int(segundos / PASO):
		juego._physics_process(PASO)


func _texto(juego: Juego) -> String:
	return "\n".join(juego.registro.lineas.map(func(l: Dictionary) -> String: return l.texto))


# Las líneas sin los colores, para leerlas en la consola.
func _plano(texto: String) -> String:
	var sin := RegEx.create_from_string("\\[/?color[^\\]]*\\]")
	return sin.sub(texto, "", true)


func _excavar_tnt() -> void:
	print("Excavar hacia la TNT")
	Config.ANCHO = 48
	var juego := _plana()
	var yo := juego.partida.actual()
	var x := floori(yo.pos.x)
	var z := floori(yo.pos.z)
	juego.mapa.poner(Vector3i(x + 1, 1, z), Mapa.TIERRA)
	juego.mapa.poner(Vector3i(x + 2, 1, z), Mapa.TNT)
	juego.giro = -PI / 2.0   # mira hacia +x
	juego.inclinacion = 0.0
	juego._usar_habilidad()
	revisar(not yo.tunel.is_empty(), "el túnel llega hasta la TNT")
	_avanzar(juego, 3.0)
	var texto := _plano(_texto(juego))
	revisar(juego.mapa.tipo(Vector3i(x + 2, 1, z)) == Mapa.AIRE and yo.vida < Config.vida_de(yo.tipo),
		"estalla y la daña (quedó con %d)" % yo.vida)
	revisar("hizo estallar TNT" in texto and "se quitó" in texto and "con una TNT" in texto, "queda en el historial")
	juego.queue_free()
	await process_frame


func _bot_no_pica() -> void:
	print("El bot y la TNT a la vista")
	Config.ANCHO = 48
	var m := Mapa.new()
	for x in range(4, 28):
		for z in range(4, 28):
			m.poner(Vector3i(x, 0, z), Mapa.PIEDRA)
	var yo := Insecto.new(Config.Tipo.HORMIGA, 0, Vector3(10.5, 1.001, 10.5))
	yo.en_suelo = true
	m.poner(Vector3i(11, 1, 10), Mapa.TIERRA)
	m.poner(Vector3i(12, 1, 10), Mapa.TNT)
	var bot := Bot.new()
	bot.rival = Insecto.new(Config.Tipo.HORMIGA, 1, Vector3(20.5, 1.001, 10.5))
	revisar(bot.planear_habilidad(yo, m, [yo, bot.rival]).is_empty(), "no excava contra ella")
	m.poner(Vector3i(12, 1, 10), Mapa.TIERRA)
	revisar(not bot.planear_habilidad(yo, m, [yo, bot.rival]).is_empty(), "sin TNT sí excava")


func _lineas() -> void:
	print("Lo que anota el historial")
	Config.ANCHO = 48
	var juego := _plana()
	var yo := juego.partida.actual()
	var rival: Insecto = juego.insectos[1]
	revisar("Hormiga 1 (Rojo)" in _plano(juego.registro.nombre(yo)), "los repetidos se numeran")
	juego.partida.atacar()
	juego._lanzar(Vector3.ZERO)
	juego.explotar(rival.pos + Vector3.UP * 0.4)
	var texto := _plano(_texto(juego))
	revisar("Hormiga 1 (Rojo) le quitó" in texto and "a Hormiga 1 (Amarillo) con la bazuca" in texto,
		"quién le quitó cuánto a quién, y con qué")
	juego.proyectil = null
	juego.explotar(Vector3(40.0, 1.0, 40.0))
	revisar("no hirió a nadie" in _plano(_texto(juego)), "también los tiros que fallan")
	rival.pos.y = 0.2
	for p in [Vector3i(floori(rival.pos.x), 0, floori(rival.pos.z))]:
		juego.mapa.poner(p, Mapa.AIRE)
	_avanzar(juego, 3.0)
	revisar("Hormiga 1 (Amarillo) se ahogó" in _plano(_texto(juego)), "los ahogados")
	for l: Dictionary in juego.registro.lineas:
		print("          %d s · %s" % [l.segundos, _plano(l.texto)])
	juego.queue_free()
	await process_frame


func _ventana() -> void:
	print("Ventana del historial")
	Config.ANCHO = 48
	var juego := _plana()
	var e := InputEventKey.new()
	e.physical_keycode = KEY_H
	e.pressed = true
	juego._unhandled_input(e)
	revisar(juego.historial.abierta() and paused, "H la abre y detiene la partida")
	juego.historial._input(e)
	revisar(not juego.historial.abierta() and not paused, "H la cierra y sigue")
	juego._pausar(true)
	juego.abrir_historial()
	juego.historial.cerrar()
	revisar(paused, "abierta desde la pausa, vuelve a la pausa")
	paused = false
	juego.queue_free()
	await process_frame
