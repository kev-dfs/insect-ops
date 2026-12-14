extends SceneTree
## Pruebas de la TNT al excavar y del historial de la partida.

const Config = preload("res://scripts/config.gd")
const Mapa = preload("res://scripts/mapa.gd")
const Insecto = preload("res://scripts/insecto.gd")
const Armas = preload("res://scripts/armas.gd")
const Bot = preload("res://scripts/bot.gd")
const Juego = preload("res://scripts/juego.gd")
const Partida = preload("res://scripts/partida.gd")
const Registro = preload("res://scripts/registro.gd")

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
	await _grafico()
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


func _grafico() -> void:
	print("Historial gráfico")
	Config.ANCHO = 48
	var juego := _plana()
	var yo := juego.partida.actual()
	var rival: Insecto = juego.insectos[1]
	var reg := juego.registro
	juego.partida.atacar()
	juego._lanzar(Vector3.ZERO)
	juego.explotar(rival.pos + Vector3.UP * 0.4)
	var dano: Dictionary = reg.lineas.filter(func(l: Dictionary) -> bool: return l.tipo == Registro.DANO)[0]
	revisar(dano.autor == yo and dano.victima == rival and dano.causa == "bazuca" and dano.cuanto > 0,
		"el daño guarda quién, a quién, cuánto y con qué")
	revisar(reg.lineas.any(func(l: Dictionary) -> bool: return l.tipo == Registro.TURNO), "los turnos quedan marcados")
	reg.baja(10.0, rival, "agua")
	var baja: Dictionary = reg.lineas[-1]
	revisar(baja.tipo == Registro.BAJA and baja.autor == yo, "la baja recuerda quién le pegó al último")
	var r := reg.resumen(2)
	revisar(r[0].hecho == dano.cuanto and r[1].recibido == dano.cuanto and r[0].bajas == 1,
		"resumen: hizo %d, recibió %d, 1 baja" % [dano.cuanto, dano.cuanto])

	# Avisos: solo lo importante, como filas con íconos, a lo más 4.
	var vista := juego.historial
	vista._process(0.0)
	var filas := vista._avisos.get_children().filter(func(n: Node) -> bool: return not n.is_queued_for_deletion())
	var importantes := reg.lineas.filter(func(l: Dictionary) -> bool: return l.tipo in Registro.IMPORTANTES).size()
	revisar(filas.size() == mini(importantes, 4), "los avisos muestran solo daño, bajas, estallidos y agua")
	revisar(filas.size() > 0 and _tiene_icono(filas[0]), "  cada aviso lleva su ícono")
	for k in 6:
		reg.dano(11.0, yo, rival, 5, "metralleta")
	vista._process(0.0)
	filas = vista._avisos.get_children().filter(func(n: Node) -> bool: return not n.is_queued_for_deletion())
	revisar(filas.size() == 4, "  nunca más de 4 a la vez")
	reg.anotar(12.0, "Pasa algo menor", Registro.FALLO)
	var antes := vista._avisos.get_child_count()
	vista._process(0.0)
	revisar(vista._avisos.get_child_count() == antes, "  los tiros fallados no salen en los avisos")
	vista._process(7.0)
	filas = vista._avisos.get_children().filter(func(n: Node) -> bool: return not n.is_queued_for_deletion())
	revisar(filas.is_empty(), "  y se borran solos a los pocos segundos")

	# Ventana con filtros.
	juego.abrir_historial()
	vista._process(0.0)
	var todas := _filas_ventana(vista)
	vista.elegir_filtro("bajas")
	vista._process(0.0)
	var solo_bajas := _filas_ventana(vista)
	vista.elegir_filtro("j1")
	vista._process(0.0)
	var del_amarillo := _filas_ventana(vista)
	revisar(todas > solo_bajas and solo_bajas == 1, "filtro Bajas: queda solo la baja (%d de %d)" % [solo_bajas, todas])
	revisar(del_amarillo > 0 and del_amarillo < todas, "filtro por jugador")
	revisar(vista._filtros.get_child_count() == 5, "botones: Todo, Daño, Bajas y uno por jugador")
	vista.cerrar()
	paused = false

	# Ayuda de controles: los primeros turnos, después con F1.
	juego._turnos = 1
	juego._process(0.0)
	revisar("WASD" in juego._ayuda.text, "turno 1: se ven los controles")
	juego._turnos = 3
	juego._process(0.0)
	revisar(not "WASD" in juego._ayuda.text and "F1" in juego._ayuda.text, "turno 3: solo queda «F1: controles»")
	var f1 := InputEventKey.new()
	f1.physical_keycode = KEY_F1
	f1.pressed = true
	juego._unhandled_input(f1)
	juego._process(0.0)
	revisar("WASD" in juego._ayuda.text, "F1 los vuelve a mostrar")
	juego.queue_free()
	await process_frame


func _tiene_icono(n: Node) -> bool:
	if n is TextureRect and n.texture != null:
		return true
	return n.get_children().any(_tiene_icono)


# Filas de la ventana que no son encabezados de turno.
func _filas_ventana(vista: Node) -> int:
	var cuenta := 0
	for bloque in vista._lista.get_children():
		if bloque.is_queued_for_deletion() or bloque.get_child_count() < 2:
			continue
		cuenta += bloque.get_child(1).get_child_count() - 1
	return cuenta
