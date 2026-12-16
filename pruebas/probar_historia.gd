extends SceneTree
## Pruebas del modo historia: progreso guardado, misiones con sus reglas, objetivos (eliminar, botar al
## agua, proteger, sobrevivir, destruir, llegar, rescatar, jefe), eventos por turno, estrellas,
## mudas, diálogos, panel de resultado y la pantalla del menú.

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
	await _con_mudas()
	await _todas_arman()
	await _objetivos_nuevos()
	await _eventos()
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
	revisar(Misiones.siguiente("1-1") == "1-2" and Misiones.siguiente("1-3") == "2-1"
		and Misiones.siguiente("6-3") == "" and Misiones.orden().size() == 18, "el orden de las 18 misiones")
	var bien := true
	for id: String in Misiones.orden():
		var m := Misiones.mision(id)
		if m.tuyos.size() != m.rivales.size() or m.estrellas.size() != 2 or m.antes.is_empty() or m.despues.is_empty():
			bien = false
			print("    mal armada: ", id)
	revisar(bien, "todas las misiones tienen equipos parejos, 2 desafíos y diálogos")
	print("Mudas")
	revisar(Historia.mudas_libres(Historia.cargar()) == 0 and not Historia.dar_muda(2), "sin estrellas no hay mudas")
	Historia.registrar("1-1", 3)
	Historia.registrar("1-2", 3)
	revisar(Historia.mudas_libres(Historia.cargar()) == 2, "6 estrellas dan 2 mudas")
	revisar(Historia.dar_muda(2) and Historia.dar_muda(2) and not Historia.dar_muda(2), "se dan de a una, mientras queden")
	revisar(Historia.vida_extra(Historia.cargar(), 2) == 20 and Historia.estrellas(Historia.cargar(), "1-1") == 3,
		"la hormiga queda con +20 de vida y el progreso no se pierde")
	revisar(Historia.insectos_ganados(Historia.cargar()) == [1, 2], "los insectos ganados: los de las misiones ganadas")
	_borrar_progreso()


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
	revisar(Config.ARMAS_ACTIVAS == [true, false, false, false, false, false, false, false, false, false, false, false, false], "solo la bazuca (y el ataque sin arma)")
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
	revisar(m.bloques.size() == 55 and m.en_pie() == 55, "hay un hormiguero búnker de 5 × 5 con techo (55 bloques)")
	var adentro := Vector3i.ZERO
	for c: Vector3i in m.bloques:
		adentro += c
	adentro /= m.bloques.size()
	revisar(not j.mapa.solido(Vector3i(adentro.x, m.bloques[0].y, adentro.z)), "  hueco por dentro, para entrar")
	revisar(j.bot.estructura == m.bloques, "los bots saben dónde está el hormiguero (van por él)")
	var lejos := true
	for i in j.insectos:
		for c: Vector3i in m.bloques:
			if Vector2(i.pos.x, i.pos.z).distance_to(Vector2(c.x + 0.5, c.z + 0.5)) < 1.0:
				lejos = false
	revisar(lejos, "el hormiguero no queda encima de ningún insecto")
	# Aguantar 6 turnos (los rivales pasan solos para que la prueba sea corta).
	j.bots_quietos = true
	await _hasta_fin(m, true)
	revisar(m.ganada and m.turnos == 6, "aguantar 6 turnos gana la misión")
	revisar(m.estrellas == [true, true, true], "hormiguero intacto y sin bajas: 3 estrellas")
	# Si queda menos de un cuarto, se pierde.
	m = await _empezar("1-3")
	j = p.juego
	m._dialogo.cerrar()
	for k in m.bloques.size() - 13:
		j.mapa.poner(m.bloques[k], Mapa.AIRE)
	await _pasos(3)
	j.partida.pasar()
	await _hasta_fin(m)
	revisar(not m.ganada and m.motivo == "Rompieron el hormiguero", "si rompen casi todo el hormiguero (quedan 13 de 55), se pierde")
	await _hasta_panel(m)
	revisar(not m.botones.siguiente_mision.visible and m.botones.reintentar.visible, "al perder: reintentar, sin siguiente")


func _con_mudas() -> void:
	print("Mudas en la partida")
	_borrar_progreso()
	Historia.registrar("1-1", 3)
	Historia.dar_muda(2)
	var m := await _empezar("1-1")
	m._dialogo.cerrar()
	var hormiga = p.juego.insectos.filter(func(i) -> bool: return i.equipo == 0 and i.tipo == 2)[0]
	revisar(hormiga.vida == Config.VIDA[2] + 10, "la hormiga con una muda parte con +10 de vida")
	_borrar_progreso()


# Cada misión se arma con lo que pide, sin avisos de "no hubo lugar".
# Subiendo de a un escalón (lo que se sube caminando), ¿se llega de `desde` a `hasta`?
func _se_llega_caminando(mapa: Mapa, desde: Vector3, hasta: Vector3) -> bool:
	var inicio := Vector2i(floori(desde.x), floori(desde.z))
	var fin := Vector2i(floori(hasta.x), floori(hasta.z))
	var vistos := {inicio: true}
	var cola: Array[Vector2i] = [inicio]
	while not cola.is_empty():
		var a: Vector2i = cola.pop_back()
		if a == fin:
			return true
		for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var b := a + d
			if vistos.has(b) or b.x < 0 or b.y < 0 or b.x >= Config.ANCHO or b.y >= Config.ANCHO:
				continue
			if mapa.altura(b.x, b.y) - mapa.altura(a.x, a.y) <= 1 and mapa.altura(b.x, b.y) > mapa.superficie():
				vistos[b] = true
				cola.append(b)
	return false


func _todas_arman() -> void:
	print("Las 18 misiones se arman")
	for id: String in Misiones.orden():
		var datos := Misiones.mision(id)
		var m := await _empezar(id)
		m._dialogo.cerrar()
		var j = p.juego
		var o: Dictionary = datos.objetivo
		var bien: bool = j.insectos.filter(func(i) -> bool: return i.equipo == 0).size() == datos.tuyos.size()
		var que := ""
		match o.tipo:
			"proteger", "destruir":
				bien = bien and m.bloques.size() >= (18 if o.tipo == "proteger" else o.cuantos * 2) and m.en_pie() == m.bloques.size()
				que = "%d bloques" % m.bloques.size()
			"llegar", "rescatar":
				bien = bien and m.meta != Vector3.INF and not m.llego(j.insectos[0]) and (o.tipo != "llegar" or (m._poste != null and m._anillo != null))
				if o.get("jaula", false):
					bien = bien and m.bloques.size() == 25
				que = "meta a %.0f bloques" % Vector2(m.meta.x, m.meta.z).distance_to(m._centro(m.tuyos()))
				if o.tipo == "llegar":
					bien = bien and _se_llega_caminando(j.mapa, m.tuyos()[0].pos, m.meta)
					que += ", se llega caminando"
					# Al pie, dos bloques más abajo, no cuenta.
					var al_pie := Insecto.new(2, 0, m.meta + Vector3(1.0, -2.0, 0))
					bien = bien and not m.llego(al_pie)
			"jefe":
				bien = bien and m.jefe != null and m.jefe.vida == datos.jefe.vida
				que = "jefe con %d de vida" % m.jefe.vida
		for e: Dictionary in datos.get("eventos", []):
			if e.turno == 0 and e.tipo == "refuerzos":
				bien = bien and m.rivales().size() == datos.rivales.size() + e.tipos.size()
				que += " · %d rivales" % m.rivales().size()
			if e.turno == 0 and e.tipo == "minas":
				bien = bien and j.mapa.minas.size() >= e.cuantas / 2
				que += " · %d minas" % j.mapa.minas.size()
		revisar(bien, "%s %s (%s) %s" % [id, datos.titulo, o.tipo, que])


func _objetivos_nuevos() -> void:
	print("Objetivos nuevos")
	# Llegar: un insecto en la meta gana.
	var m := await _empezar("2-1")
	var j = p.juego
	m._dialogo.cerrar()
	var tuyo = m.tuyos()[0]
	tuyo.pos = m.meta + Vector3(0.3, 0.001, 0.0)
	await _pasos(3)
	revisar(m.en_la_meta() == 1 and j.partida.forzar == 0, "llegar: pisar la meta gana")
	await _hasta_fin(m)
	revisar(m.ganada, "y la misión queda ganada")
	# Llegar con 2: uno solo no basta.
	m = await _empezar("3-2")
	j = p.juego
	m._dialogo.cerrar()
	m.tuyos()[0].pos = m.meta + Vector3(0.0, 0.001, 0.3)
	await _pasos(3)
	revisar(j.partida.forzar == Partida.SIN_RESULTADO, "si piden 2 en la meta, con 1 no basta")
	m.tuyos()[1].pos = m.meta + Vector3(0.3, 0.001, 0.0)
	await _pasos(3)
	revisar(j.partida.forzar == 0, "con 2 sí")
	# Si quedan menos vivos de los que hay que llevar, se pierde al tiro.
	m = await _empezar("3-2")
	j = p.juego
	m._dialogo.cerrar()
	var vivos := m.tuyos()
	for k in vivos.size() - 1:
		vivos[k].vivo = false
	await _pasos(3)
	revisar(j.partida.forzar == 1 and m.motivo.begins_with("Quedan menos insectos"),
		"si piden 2 y queda 1 vivo, la misión se pierde sin esperar")
	# Destruir: sin depósitos, ganas.
	m = await _empezar("4-3")
	j = p.juego
	m._dialogo.cerrar()
	revisar(m.bloques.size() == 6, "sabotaje: 3 depósitos de 2 bloques")
	for c: Vector3i in m.bloques:
		j.mapa.poner(c, Mapa.AIRE)
	await _pasos(3)
	revisar(j.partida.forzar == 0, "destruir los depósitos gana")
	# Rescatar en jaula: romper el hielo.
	m = await _empezar("5-1")
	j = p.juego
	m._dialogo.cerrar()
	revisar(j.mapa.tipo(m.bloques[0]) == Mapa.HIELO, "la libélula está en una jaula de hielo")
	for k in m.bloques.size() - 1:
		j.mapa.poner(m.bloques[k], Mapa.AIRE)
	await _pasos(3)
	revisar(j.partida.forzar == Partida.SIN_RESULTADO, "con un bloque de hielo en pie, sigue atrapada")
	j.mapa.poner(m.bloques[-1], Mapa.AIRE)
	await _pasos(3)
	revisar(j.partida.forzar == 0, "sin hielo, queda libre y se gana")
	# Rescatar sin jaula: llegar hasta ella.
	m = await _empezar("3-1")
	j = p.juego
	var arana: Insecto = m.tuyos().filter(func(i: Insecto) -> bool: return i.tipo == Config.Tipo.ARANA)[0]
	var mira: Vector3 = -j.camara.global_transform.basis.z
	revisar(m._dialogo.titulo == "Misión 3-1 · Atrapada" and mira.angle_to(arana.pos - j.camara.global_position) < 0.3,
		"el diálogo dice la misión, y cuando habla la Araña la cámara la mira")
	m._dialogo.cerrar()
	await _pasos(1)
	revisar(j._radar.meta == m.meta, "el radar marca dónde está la meta")
	m.tuyos()[0].pos = m.meta + Vector3(1.2, 1.001, 0.0)   # a su lado, un escalón más arriba
	await _pasos(3)
	revisar(j.partida.forzar == 0, "rescatar: llegar al lado de la abeja (aunque sea un escalón más arriba) gana")
	# Si una explosión le quita el suelo, la meta baja con él.
	m = await _empezar("3-1")
	j = p.juego
	m._dialogo.cerrar()
	var celda := Vector3i(floori(m.meta.x), int(m.meta.y) - 1, floori(m.meta.z))
	var alto_antes := m.meta.y
	j.mapa.explotar(Vector3(celda) + Vector3(0.5, 0.5, 0.5), 0.6, 999)
	await _pasos(2)
	revisar(m.meta.y < alto_antes and m.meta.y == maxi(j.mapa.altura(celda.x, celda.z), j.mapa.superficie()),
		"sin suelo bajo la abeja, baja con él (%.0f → %.0f)" % [alto_antes, m.meta.y])
	# Jefe: vencerlo gana, aunque queden otros.
	m = await _empezar("5-3")
	j = p.juego
	m._dialogo.cerrar()
	revisar(m.jefe.tipo == 1 and j.vistas[j.insectos.find(m.jefe)].scale.x > 1.5, "la Langosta es un saltamontes grande")
	revisar(m._objetivo.text.contains("Vence a la Langosta"), "el objetivo nombra al jefe")
	m.jefe.vida = 0
	m.jefe.vivo = false
	await _pasos(3)
	revisar(j.partida.forzar == 0, "vencer al jefe gana")
	# La Reina: en su casa de metal y quieta.
	m = await _empezar("6-3")
	j = p.juego
	m._dialogo.cerrar()
	var casa := 0
	for dx in range(-1, 2):
		for dz in range(-1, 2):
			for dy in 3:
				var c := Vector3i(floori(m.jefe.pos.x) + dx, floori(m.jefe.pos.y) + dy, floori(m.jefe.pos.z) + dz)
				if j.mapa.tipo(c) == Mapa.METAL:
					casa += 1
	revisar(casa >= 20, "la Reina está encerrada en metal (%d bloques)" % casa)
	# Sobrevivir: aguantar 5 turnos gana; derribar pide eliminar rivales.
	m = await _empezar("2-3")
	j = p.juego
	m._dialogo.cerrar()
	j.bots_quietos = true
	await _hasta_fin(m, true)
	revisar(m.ganada and m.turnos == 5, "emboscada: aguantar 5 turnos gana")
	revisar(m.estrellas == [true, true, false], "sin eliminar a nadie, falta la 3.ª estrella")


func _eventos() -> void:
	print("Eventos por turno")
	var m := await _empezar("5-3")
	var j = p.juego
	m._dialogo.cerrar()
	var antes: int = j.insectos.size()
	m._evento({"tipo": "refuerzos", "tipos": [1]})
	revisar(j.insectos.size() == antes + 1 and j.vistas.size() == antes + 1 and j.partida.insectos.size() == antes + 1,
		"llega un refuerzo a la partida, con su vista")
	var nuevo = j.insectos[-1]
	revisar(nuevo.equipo == 1 and nuevo.vivo and not j.mapa.solido(Vector3i(floori(nuevo.pos.x), floori(nuevo.pos.y), floori(nuevo.pos.z))),
		"de la Colonia, parado sobre el suelo")
	j.bots_quietos = true
	var le_toco := false
	for k in 6000:
		if j.activo == antes:
			le_toco = true
			break
		if m.hablando():
			m._dialogo.cerrar()
		if j.partida.fase == Partida.Fase.APUNTAR:
			j.partida.pasar()
		await _pasos(1)
	revisar(le_toco, "el refuerzo también juega su turno")
	# Que los refuerzos lleguen en el turno que dice la misión.
	m = await _empezar("5-3")
	j = p.juego
	m._dialogo.cerrar()
	antes = j.insectos.size()
	for t in 6:
		m._empieza_tu_turno()
	revisar(j.insectos.size() == antes + 2, "la Langosta llama refuerzos en los turnos 3 y 6")
	# Fuego.
	m = await _empezar("6-2")
	j = p.juego
	m._dialogo.cerrar()
	m._empieza_tu_turno()
	revisar(not j.mapa.fuego.is_empty(), "incendio: en el turno 1 se prende fuego la madera")


func _menu() -> void:
	print("Menú")
	_borrar_progreso()
	p.mostrar_menu(true)
	await process_frame
	await process_frame
	var menu: Menu = p.menu
	revisar(menu.botones.has("mision_1-1") and not menu.botones["mision_1-1"].disabled, "la pantalla Historia muestra la 1-1 abierta")
	revisar(menu.botones["mision_1-2"].disabled, "y la 1-2 cerrada")
	revisar(menu.botones.has("mision_6-3") and menu.botones["mision_6-3"].disabled, "están los 6 capítulos, cerrados")
	Historia.registrar("1-1", 3)
	menu.abrir_historia()
	await process_frame
	var vista = menu._pantalla   # la pantalla Historia arma de nuevo sus botones al cambiar de vista
	vista.botones["mudas"].pressed.emit()
	await process_frame
	revisar(vista.botones.has("muda_2") and not vista.botones["muda_2"].disabled, "la ventana de mudas deja darle una a la hormiga")
	vista.botones["muda_2"].pressed.emit()
	await process_frame
	revisar(Historia.mudas(Historia.cargar(), 2) == 1 and vista.botones["muda_2"].disabled, "se da y no quedan más")
	vista.botones["volver_historia"].pressed.emit()
	await process_frame
	revisar(vista.botones.has("mision_1-1") and vista.is_inside_tree(), "Volver deja la ventana de mudas y muestra los capítulos")
	_borrar_progreso()
	menu.abrir_historia()
	await process_frame
	menu.botones["volver_historia"].pressed.emit()
	await process_frame
	revisar(menu.botones.has("historia") and menu.botones.has("nueva"), "Volver lleva al inicio, que tiene el botón Historia")
	menu.botones["historia"].pressed.emit()
	await process_frame
	revisar(menu.botones.has("jugar_mision") and menu._pantalla.elegida == "1-1",
		"al abrir ya está elegida la que toca, con su botón Jugar")
	Historia.registrar("1-1", 1)
	menu.abrir_historia()
	await process_frame
	vista = menu._pantalla
	revisar(vista.elegida == "1-2", "ganada la 1-1, la elegida pasa a la 1-2")
	vista.botones["mision_1-1"].pressed.emit()
	await process_frame
	revisar(p.juego == null and vista.elegida == "1-1" and vista.botones.has("jugar_mision"),
		"tocar una misión muestra su detalle y no la empieza")
	vista.botones["jugar_mision"].pressed.emit()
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
