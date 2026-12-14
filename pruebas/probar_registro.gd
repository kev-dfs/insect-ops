extends SceneTree
## Pruebas de la TNT al excavar y del historial de la partida.

const Config = preload("res://scripts/config.gd")
const Mapa = preload("res://scripts/mapa.gd")
const Insecto = preload("res://scripts/insecto.gd")
const Armas = preload("res://scripts/armas.gd")
const Bot = preload("res://scripts/bot.gd")
const Ajustes = preload("res://scripts/ajustes.gd")
const Juego = preload("res://scripts/juego.gd")
const Partida = preload("res://scripts/partida.gd")
const Registro = preload("res://scripts/registro.gd")
const Conquista = preload("res://scripts/conquista.gd")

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
	await _pantalla()
	await _estadisticas()
	await _conquista()
	await _muerte_al_final()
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
	var h := InputEventKey.new()
	h.physical_keycode = KEY_H
	h.pressed = true
	juego._unhandled_input(h)
	var vista := juego.historial
	for k in 8:
		juego.registro.anotar(20.0 + k, "Pasó algo %d" % k, Registro.FALLO)
	vista._process(0.0)
	var filas := vista._avisos.get_children().filter(func(n: Node) -> bool: return not n.is_queued_for_deletion())
	revisar(vista.corto and not vista.abierta() and not paused, "H muestra el historial corto sin pausar")
	revisar(filas.size() == vista.CORTO + 1,
		"  con las últimas 5 líneas y la ayuda (%d filas)" % filas.size())
	revisar(vista._avisos.modulate.a < 0.9, "  medio transparente")
	revisar(filas[vista.CORTO - 1].get_child(0).get_child(-1).text.contains("Pasó algo 7"), "  la última abajo")
	juego._unhandled_input(h)
	vista._process(0.0)
	revisar(not vista.corto and vista._avisos.modulate.a == 1.0, "H otra vez lo oculta")
	var e := InputEventKey.new()
	e.physical_keycode = KEY_J
	e.pressed = true
	juego._unhandled_input(e)
	revisar(juego.historial.abierta() and paused, "J abre el historial completo y detiene la partida")
	juego.historial._input(e)
	revisar(not juego.historial.abierta() and not paused, "J lo cierra y sigue")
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

	# Ayuda de controles: completa solo en el primer turno de una persona; después, una línea y F1.
	juego._ayuda_en_este_turno = true
	juego._process(0.0)
	revisar("WASD" in juego._ayuda.text and juego._ayuda.text.count("\n") <= 3, "primer turno: los controles, en 4 líneas")
	Juego.ayuda_vista = true
	juego._ayuda_en_este_turno = false
	juego._process(0.0)
	revisar(juego._ayuda.text == "F1: controles", "después: solo «F1: controles»")
	var f1 := InputEventKey.new()
	f1.physical_keycode = KEY_F1
	f1.pressed = true
	juego._unhandled_input(f1)
	juego._process(0.0)
	revisar("WASD" in juego._ayuda.text, "F1 los vuelve a mostrar")

	# Ficha del turno: retrato, vida y habilidad del que juega.
	juego._process(0.0)
	var actual := juego.partida.actual()
	revisar(juego.ficha.insecto == actual and Config.NOMBRES[actual.tipo] in juego.ficha.texto()
		and ("%d /" % actual.vida) in juego.ficha.texto(), "ficha: nombre y vida del que juega (%s)" % juego.ficha.texto())
	revisar(Config.NOMBRES_HABILIDAD[actual.tipo] in juego.ficha.texto() and "disponible" in juego.ficha.texto(),
		"  y su habilidad, disponible")
	juego.partida.habilidad_usada = true
	juego._process(0.0)
	revisar("usada" in juego.ficha.texto(), "  al usarla dice «usada»")
	actual.herir(30)
	juego._process(0.0)
	revisar(("%d /" % actual.vida) in juego.ficha.texto(), "  la vida baja en la ficha")
	juego.partida.pasar()
	_avanzar(juego, 4.0)
	juego._process(0.0)
	revisar(juego.ficha.insecto == juego.partida.actual() and juego.ficha.insecto != actual,
		"  al cambiar el turno muestra al nuevo insecto")
	juego.queue_free()
	await process_frame


# La pantalla de juego despejada: radar chico, pantalla limpia, recuadros que se apartan y F2.
func _pantalla() -> void:
	print("Pantalla de juego")
	var juego := _plana()
	for k in 20:
		juego._process(0.1)
	revisar(juego._radar.size.x == 150.0 and is_equal_approx(juego._radar.modulate.a, 0.75),
		"radar de 150 px al 75 %")
	juego.carga = 0.3
	for k in 10:
		juego._process(0.1)
	revisar(is_equal_approx(juego._radar.modulate.a, 1.0), "  al apuntar se ve entero")
	juego.carga = -1.0
	revisar(juego._marcador.size.y < 100.0, "marcador más bajo: tiempo y agua en una línea (%d px)" % juego._marcador.size.y)

	# Un recuadro que tapa la mira se vuelve casi transparente.
	var centro := juego.get_viewport().get_visible_rect().size / 2.0
	var antes := juego.ficha.position
	juego.ficha.global_position = centro - juego.ficha.size / 2.0
	for k in 10:
		juego._process(0.1)
	revisar(juego.ficha.modulate.a < 0.4, "la tarjeta encima de la mira se vuelve transparente")
	juego.ficha.position = antes
	for k in 10:
		juego._process(0.1)
	revisar(is_equal_approx(juego.ficha.modulate.a, 1.0), "  y vuelve al apartarse")

	# Pantalla limpia: marcador, tarjeta y radar solo un momento cuando pasa algo.
	Ajustes.cambiar_pantalla(true, false)
	for k in 50:
		juego._process(0.1)
	revisar(not juego._marcador.visible and not juego.ficha.visible and not juego._radar.visible,
		"pantalla limpia: marcador, tarjeta y radar escondidos")
	var rival: Insecto = juego.insectos.filter(func(i: Insecto) -> bool: return i.equipo != juego.partida.actual().equipo)[0]
	rival.herir(20)
	juego._process(0.1)
	revisar(juego._marcador.visible and juego.ficha.visible and juego._radar.visible, "  con daño aparecen")
	for k in 50:
		juego._process(0.1)
	revisar(not juego._marcador.visible, "  y se esconden de nuevo")
	juego.partida.pasar()
	_avanzar(juego, 4.0)
	juego._process(0.1)
	revisar(juego._marcador.visible, "  al cambiar de turno aparecen")
	Ajustes.cambiar_pantalla(false, false)
	juego._process(0.1)

	# F2 apretada: solo la isla.
	var f2 := InputEventKey.new()
	f2.physical_keycode = KEY_F2
	f2.pressed = true
	juego._unhandled_input(f2)
	juego._process(0.1)
	revisar(not juego._ayuda.is_visible_in_tree() and not juego._marcador.is_visible_in_tree()
		and not juego.vistas[0].etiqueta.visible, "F2: no se ve ningún texto ni recuadro")
	f2.pressed = false
	juego._unhandled_input(f2)
	juego._process(0.1)
	revisar(juego._ayuda.is_visible_in_tree() and juego._marcador.is_visible_in_tree()
		and juego.vistas[0].etiqueta.visible, "  al soltarla vuelve todo")
	juego.queue_free()
	await process_frame


func _estadisticas() -> void:
	print("Estadísticas")
	Config.ANCHO = 48
	var juego := _plana()
	var reg := juego.registro
	var yo := juego.partida.actual()
	var rival: Insecto
	for i: Insecto in juego.insectos:
		if i.equipo != yo.equipo:
			rival = i
	var vida_rival := rival.vida
	var e := reg.estadisticas(2)
	revisar(e.vida.size() >= 2 and e.vida[0][rival.equipo] == e.vida[-1][rival.equipo],
		"la vida de cada jugador queda anotada al empezar cada turno")
	revisar(e.jugadores[yo.equipo].en_pie == 2 and e.jugadores[rival.equipo].en_pie == 2, "cuenta los insectos en pie")
	rival.vida -= 30
	reg.dano(5.0, yo, rival, 30, "bazuca")
	reg.dano(6.0, yo, rival, 12, "metralleta")
	reg.dano(7.0, yo, rival, 20, "bazuca")
	reg.dano(8.0, yo, yo, 9, "granada")     # a sí mismo: no cuenta como daño a rivales
	reg.turno(9.0, rival)
	e = reg.estadisticas(2)
	var mio: Dictionary = e.jugadores[yo.equipo]
	revisar(mio.hecho == 62 and mio.mejor == 30, "hizo 62 a rivales, mejor golpe 30 (sin contar el propio)")
	revisar(e.armas.size() == 2 and e.armas[0] == ["bazuca", 50] and e.armas[1] == ["metralleta", 12],
		"daño por arma, de mayor a menor: %s" % [e.armas])
	revisar(e.vida[-2][rival.equipo] == e.vida[0][rival.equipo] - 30, "el turno siguiente muestra la vida que perdió")
	revisar(Registro.nombre_causa("aereo") == "Ataque aéreo" and Registro.nombre_causa("tnt") == "TNT",
		"nombres de armas legibles")
	rival.vivo = false
	revisar(reg.estadisticas(2).jugadores[rival.equipo].en_pie == 1, "uno fuera: queda 1 en pie")
	rival.vivo = true
	rival.vida = vida_rival

	# La pestaña dibuja los gráficos.
	var vista := juego.historial
	juego.abrir_historial("estadisticas")
	vista._process(0.0)
	revisar(vista.pestana == "estadisticas" and vista._desplazar_estadisticas.visible and not vista._desplazar.visible,
		"se abre directo en Estadísticas")
	var est := vista.estadisticas
	revisar(est._por_jugador.filas.size() == 2 and est._por_jugador.filas[0].nombre == Config.NOMBRES_EQUIPO[yo.equipo],
		"barras de daño: primero el que hizo más")
	revisar(est._vida.series.size() == 2 and est._tabla.get_child_count() == 6 * 3, "líneas de vida y tabla completa")
	vista.botones["pestana_lista"].pressed.emit()
	revisar(vista.pestana == "lista" and vista._desplazar.visible, "se vuelve a la lista")
	vista.cerrar()
	paused = false
	revisar(juego.botones.has("estadisticas_final"), "la pantalla final tiene el botón Estadísticas")
	juego.queue_free()
	await process_frame


func _conquista() -> void:
	print("Conquista al ganar")
	Config.ANCHO = 48
	var juego := _plana()
	juego.insectos[0].vida = 40
	for i: Insecto in juego.insectos:
		if i.equipo == 1:
			i.herir(999)
	juego.partida.tiempo = 0.1
	for k in 900:
		if juego.partida.fase == juego.Partida.Fase.FIN:
			break
		_avanzar(juego, PASO * 10)
	revisar(juego.partida.resultado == 0 and juego.conquista != null, "gana Rojo: aparece la bandera")
	var mejor: Insecto = juego.insectos.filter(func(i: Insecto) -> bool: return i.equipo == 0 and i.vivo) \
		.reduce(func(a: Insecto, b: Insecto) -> Insecto: return a if a.vida >= b.vida else b)
	revisar(juego.abanderado == mejor, "la lleva el rojo con más vida (%d)" % mejor.vida)
	revisar(juego.conquista.position.distance_to(Vector3(mejor.pos.x, juego.conquista.position.y, mejor.pos.z)) < 1.6,
		"  y queda a su lado")
	juego._process(PASO)
	revisar(juego.espera_final > 0.0 and not juego._panel_final.visible, "el panel final espera a la celebración")
	juego.conquista._process(Conquista.SUBE + Conquista.IZA)
	revisar(juego.conquista.izada(), "la bandera llega arriba")
	var clic := InputEventMouseButton.new()
	clic.button_index = MOUSE_BUTTON_LEFT
	clic.pressed = true
	juego._unhandled_input(clic)
	juego._process(PASO)
	revisar(juego.espera_final == 0.0 and juego._panel_final.visible, "un clic muestra el panel")
	revisar(juego._final.text.begins_with("¡%s\nconquistó" % Config.NOMBRES_EQUIPO[0]), "título: %s" % juego._final.text.replace("\n", " "))
	juego.nueva_partida(4, juego.tipos_elegidos.duplicate())
	revisar(juego.conquista == null and juego.abanderado == null, "la partida nueva quita la bandera")
	juego.queue_free()
	await process_frame

	juego = _plana()
	for i: Insecto in juego.insectos:
		i.herir(999)
	juego.partida.tiempo = 0.1
	for k in 900:
		if juego.partida.fase == juego.Partida.Fase.FIN:
			break
		_avanzar(juego, PASO * 10)
	revisar(juego.partida.resultado == juego.Partida.EMPATE and juego.conquista == null and juego.viendo_mapa,
		"empate: sin bandera, se ve el mapa")
	juego.queue_free()
	await process_frame


func _muerte_al_final() -> void:
	print("Daño completo y muerte al final del ataque")
	Config.ANCHO = 48
	var juego := _plana()
	var i: Insecto = juego.insectos[1]
	i.vida = 1
	revisar(i.herir(40) == 40 and i.vida == 0, "el golpe muestra su daño completo (40) aunque le quedaba 1")
	revisar(i.herir(10) == 0, "  y al que ya quedó fuera no se le suma más")
	juego._impacto = 5.0   # como si el ataque siguiera
	juego._revisar_bajas()
	_avanzar(juego, 2.0)
	revisar(i.por_explotar, "mientras sigue el ataque, espera en pie")
	juego._impacto = 0.0
	_avanzar(juego, 2.0)
	revisar(not i.por_explotar, "  terminado el ataque, explota")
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
