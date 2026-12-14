extends SceneTree
## Pruebas del modo historia (parte 1): progreso guardado, misiones con sus reglas, objetivos,
## estrellas, diálogos, panel de resultado y la pantalla del menú.

const Config = preload("res://scripts/config.gd")
const Mapa = preload("res://scripts/mapa.gd")
const Principal = preload("res://scripts/principal.gd")
const Menu = preload("res://scripts/menu.gd")
const Historia = preload("res://scripts/historia.gd")
const Misiones = preload("res://scripts/misiones.gd")
const Mision = preload("res://scripts/mision.gd")
const Partida = preload("res://scripts/partida.gd")
const Insecto = preload("res://scripts/insecto.gd")
const Armas = preload("res://scripts/armas.gd")

const PASO := 1.0 / 60.0
const PRUEBA := "user://pruebas/historia_prueba.json"
var fallas := 0
var p: Principal


func _initialize() -> void:
	_correr()


func revisar(condicion: bool, que: String) -> void:
	print(("  ok    " if condicion else "  FALLA ") + que)
	if not condicion:
		fallas += 1


func _correr() -> void:
	await process_frame
	Historia.ruta = PRUEBA   # nunca se toca el progreso de verdad
	_borrar_progreso()
	_progreso()
	p = Principal.new()
	root.add_child(p)
	await process_frame
	await _mision_1_1()
	await _reintentar()
	await _mision_1_2()
	await _mision_1_3()
	await _menu()
	p.queue_free()
	await process_frame
	_borrar_progreso()
	print("RESULTADO: ", "TODO BIEN" if fallas == 0 else "%d FALLAS" % fallas)
	quit(1 if fallas > 0 else 0)


func _borrar_progreso() -> void:
	if FileAccess.file_exists(PRUEBA):
		DirAccess.remove_absolute(PRUEBA)


func _progreso() -> void:
	print("Progreso")
	var datos := Historia.cargar()
	revisar(Historia.abierta(datos, "1-1") and not Historia.abierta(datos, "1-2"), "al partir, solo la primera misión está abierta")
	Historia.registrar("1-1", 2)
	datos = Historia.cargar()
	revisar(Historia.abierta(datos, "1-2") and not Historia.abierta(datos, "1-3"), "ganar la 1-1 abre la 1-2")
	Historia.registrar("1-1", 1)
	revisar(Historia.estrellas(Historia.cargar(), "1-1") == 2, "se queda con el mejor resultado")
	var roto := FileAccess.open(PRUEBA, FileAccess.WRITE)
	roto.store_string("{esto no es json")
	roto.close()
	revisar(Historia.cargar().misiones.is_empty(), "un archivo roto no traba el juego: se parte de cero")
	_borrar_progreso()
	revisar(Misiones.siguiente("1-1") == "1-2" and Misiones.siguiente("1-3") == "", "el orden de las misiones")


func _empezar(id: String) -> Mision:
	p.jugar(Historia.opciones(id))
	await process_frame
	p.juego.set_physics_process(false)
	var m: Mision = p.juego.get_node("Mision")
	await _esperar_dialogo(m)
	return m


# El diálogo de entrada aparece un momento después de armar la partida.
func _esperar_dialogo(m: Mision) -> void:
	for k in 240:
		if m.hablando():
			return
		await process_frame
	revisar(false, "aparece el diálogo de entrada")


func _mision_1_1() -> void:
	print("Misión 1-1: Exploradoras")
	var m := await _empezar("1-1")
	var j = p.juego
	revisar(j.insectos.size() == 4, "2 insectos tuyos contra 2 exploradoras")
	var tuyos: Array = j.insectos.filter(func(i) -> bool: return i.equipo == 0).map(func(i) -> int: return i.tipo)
	tuyos.sort()
	revisar(tuyos == [1, 2], "tu equipo: hormiga y saltamontes")
	var rival = j.insectos.filter(func(i) -> bool: return i.equipo == 1)[0]
	revisar(rival.vida == Config.vida_de(rival.tipo) / 2, "las exploradoras tienen la mitad de vida")
	revisar(Config.ARMAS_ACTIVAS == [true, false, false, false, false, false, false, false], "solo la bazuca (y el ataque sin arma)")
	revisar(Config.ESTILO_MAPA == Mapa.Estilo.LLANURA, "se juega en la Llanura")
	revisar(Config.NOMBRES_EQUIPO[1] == "Colonia", "el rival se llama Colonia")
	revisar(j.partida.actual().equipo == 0, "partes tú")
	revisar(m.hablando() and paused, "empieza con el diálogo y la partida en pausa")
	var dialogo = m._dialogo
	var antes: int = dialogo.actual
	_tecla(KEY_ENTER)
	await process_frame
	revisar(dialogo.actual == antes + 1, "Enter pasa a la línea siguiente")
	_tecla(KEY_ESCAPE)
	await process_frame
	revisar(not m.hablando() and not paused, "Esc salta el diálogo y la partida sigue")
	await _pasos(5)
	revisar(m.turnos == 1, "cuenta tu primer turno")
	for i in j.insectos:
		if i.equipo == 1:
			i.herir(9999)
	await _hasta_fin(m)
	revisar(m.ganada, "eliminar a las dos exploradoras gana la misión")
	revisar(m.estrellas == [true, true, true], "3 estrellas: ganar, sin bajas y en pocos turnos")
	revisar(Historia.estrellas(Historia.cargar(), "1-1") == 3, "el resultado queda guardado")
	await _hasta_panel(m)
	revisar(m._panel.visible and not j._panel_final.visible, "se ve el panel de la misión, no el de partida suelta")
	revisar(m.botones.siguiente_mision.visible, "ofrece la siguiente misión")


func _reintentar() -> void:
	print("Reintentar")
	var antes = p.juego
	var forma: Array = antes.insectos.map(func(i) -> Vector3: return i.pos)
	p.juego.mision.reintentar()
	await process_frame
	await process_frame
	revisar(p.juego != antes and p.juego.mision != null and p.juego.mision.id == "1-1", "reintentar arma la misma misión de nuevo")
	revisar(p.juego.insectos.map(func(i) -> Vector3: return i.pos) == forma, "con la misma isla y los mismos lugares")
	await _esperar_dialogo(p.juego.mision)
	p.juego.mision._dialogo.cerrar()


func _mision_1_2() -> void:
	print("Misión 1-2: Al agua, pato")
	var m := await _empezar("1-2")
	var j = p.juego
	m._dialogo.cerrar()
	var rivales: Array = j.insectos.filter(func(i) -> bool: return i.equipo == 1)
	var orilla := Insecto.distancia_al_agua(j.mapa)
	revisar(rivales.all(func(i) -> bool: return orilla[floori(i.pos.x) + floori(i.pos.z) * Config.ANCHO] == 3),
		"los rivales parten a 3 bloques del agua")
	# Una patada desde el lado de tierra lo bota al mar (lanza más de 8 bloques).
	var yo = j.insectos.filter(func(i) -> bool: return i.equipo == 0 and i.tipo == 1)[0]
	var blanco = rivales[0]
	var mar := _hacia_el_agua(j.mapa, blanco.pos)
	var guardado: Vector3 = yo.pos
	yo.pos = blanco.pos - mar * 1.2
	Armas.atacar_cuerpo(yo, blanco, j.mapa)
	for n in 600:
		blanco.avanzar(PASO, j.mapa)
		if not blanco.vivo or (blanco.en_suelo and blanco.vel.length() < 0.2):
			break
	revisar(blanco.al_agua, "una patada hacia el mar lo bota al agua")
	yo.pos = guardado
	m = await _empezar("1-2")
	j = p.juego
	m._dialogo.cerrar()
	rivales = j.insectos.filter(func(i) -> bool: return i.equipo == 1)
	# Si quedan todos fuera pero sin agua, no se cumple el objetivo.
	for i in rivales:
		i.herir(9999)
	await _hasta_fin(m)
	revisar(not m.ganada and m.motivo.begins_with("Te faltó botar"), "eliminarlos sin botarlos al agua no basta")
	m = await _empezar("1-2")
	j = p.juego
	m._dialogo.cerrar()
	rivales = j.insectos.filter(func(i) -> bool: return i.equipo == 1)
	for k in 2:
		rivales[k].vida = 0
		rivales[k].vivo = false
		rivales[k].al_agua = true
	await _pasos(3)
	revisar(m.ahogados == 2 and j.partida.forzar == 0, "con 2 al agua, la misión se da por ganada")
	await _hasta_fin(m)
	revisar(m.ganada and j.partida.resultado == 0, "termina al cerrar el turno, aunque quede un rival")


func _mision_1_3() -> void:
	print("Misión 1-3: El hormiguero")
	var m := await _empezar("1-3")
	var j = p.juego
	m._dialogo.cerrar()
	revisar(m.hormiguero.size() == 8 and m.en_pie() == 8, "hay un hormiguero de 8 bloques")
	var lejos := true
	for i in j.insectos:
		for c: Vector3i in m.hormiguero:
			if Vector2(i.pos.x, i.pos.z).distance_to(Vector2(c.x + 0.5, c.z + 0.5)) < 1.0:
				lejos = false
	revisar(lejos, "el hormiguero no queda encima de ningún insecto")
	# Aguantar 6 turnos (los rivales pasan solos para que la prueba sea corta).
	j.bots_quietos = true
	await _hasta_fin(m, true)
	revisar(m.ganada and m.turnos == 6, "aguantar 6 turnos gana la misión")
	revisar(m.estrellas == [true, true, true], "hormiguero intacto y sin bajas: 3 estrellas")
	# Si lo rompen entero, se pierde.
	m = await _empezar("1-3")
	j = p.juego
	m._dialogo.cerrar()
	for c: Vector3i in m.hormiguero:
		j.mapa.poner(c, Mapa.AIRE)
	await _pasos(3)
	j.partida.pasar()
	await _hasta_fin(m)
	revisar(not m.ganada and m.motivo == "Rompieron el hormiguero entero", "si rompen el hormiguero, se pierde")
	await _hasta_panel(m)
	revisar(not m.botones.siguiente_mision.visible and m.botones.reintentar.visible, "al perder: reintentar, sin siguiente")


func _menu() -> void:
	print("Menú")
	_borrar_progreso()
	p.mostrar_menu(true)
	await process_frame
	await process_frame
	var menu: Menu = p.menu
	revisar(menu.botones.has("mision_1-1") and not menu.botones["mision_1-1"].disabled, "la pantalla Historia muestra la 1-1 abierta")
	revisar(menu.botones["mision_1-2"].disabled, "y la 1-2 cerrada")
	menu.botones["volver_historia"].pressed.emit()
	await process_frame
	revisar(menu.botones.has("historia") and menu.botones.has("nueva"), "Volver lleva al inicio, que tiene el botón Historia")
	menu.botones["historia"].pressed.emit()
	await process_frame
	menu.botones["mision_1-1"].pressed.emit()
	await process_frame
	await process_frame
	revisar(p.juego != null and p.juego.mision != null and p.juego.mision.id == "1-1", "desde el menú se empieza la misión")
	await _esperar_dialogo(p.juego.mision)
	p.juego.mision._dialogo.cerrar()


# Hacia dónde queda el agua más cercana, en el suelo.
func _hacia_el_agua(mapa: Mapa, desde: Vector3) -> Vector3:
	var orilla := Insecto.distancia_al_agua(mapa)
	var mejor := Vector3.ZERO
	var menor := 1 << 30
	for x in Config.ANCHO:
		for z in Config.ANCHO:
			var d := Vector2(x + 0.5 - desde.x, z + 0.5 - desde.z).length()
			if orilla[x + z * Config.ANCHO] == 0 and d < menor:
				menor = int(d)
				mejor = Vector3(x + 0.5 - desde.x, 0.0, z + 0.5 - desde.z).normalized()
	return mejor


func _pasos(n: int) -> void:
	for k in n:
		p.juego._physics_process(PASO)
		await process_frame


# Avanza hasta que termina la partida (hasta 3 minutos de juego). Con `pasar`, tú pasas tus turnos.
func _hasta_fin(m: Mision, pasar := false) -> void:
	var j = p.juego
	for k in 10800:
		if j.partida.fase == Partida.Fase.FIN and m.terminada:
			return
		if m.hablando():
			m._dialogo.cerrar()
		if j.partida.fase == Partida.Fase.APUNTAR and not j.es_turno_bot():
			if pasar:
				j.partida.pasar()
			else:
				j.partida.tiempo = minf(j.partida.tiempo, 0.1)
		await _pasos(1)
	revisar(false, "la partida terminó a tiempo")


func _hasta_panel(m: Mision) -> void:
	p.juego.espera_final = 0.0
	for k in 120:
		if m.hablando():
			m._dialogo.cerrar()
		if m._panel.visible:
			return
		await process_frame


func _tecla(codigo: Key) -> void:
	var e := InputEventKey.new()
	e.physical_keycode = codigo
	e.keycode = codigo
	e.pressed = true
	root.get_viewport().push_input(e)
