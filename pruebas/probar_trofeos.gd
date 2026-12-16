extends SceneTree
## Pruebas de los trofeos: guardado por perfil, contadores, los que se ganan en la partida (y que los
## bots no ganan), los de la historia y la pantalla.

const Config = preload("res://scripts/config.gd")
const Juego = preload("res://scripts/juego.gd")
const Insecto = preload("res://scripts/insecto.gd")
const Registro = preload("res://scripts/registro.gd")
const Partida = preload("res://scripts/partida.gd")
const Trofeos = preload("res://scripts/trofeos.gd")
const TrofeosPartida = preload("res://scripts/trofeos_partida.gd")
const TrofeosVista = preload("res://scripts/trofeos_vista.gd")
const Historia = preload("res://scripts/historia.gd")
const Misiones = preload("res://scripts/misiones.gd")

var fallas := 0


func _initialize() -> void:
	_correr()


func revisar(condicion: bool, que: String) -> void:
	print(("  ok    " if condicion else "  FALLA ") + que)
	if not condicion:
		fallas += 1


func _limpiar() -> void:
	Trofeos.carpeta = "user://pruebas/trofeos_%d" % OS.get_process_id()
	if FileAccess.file_exists(Trofeos.ruta()):
		DirAccess.remove_absolute(Trofeos.ruta())


func _correr() -> void:
	await process_frame
	_limpiar()
	_guardado()
	_limpiar()
	await _partida()
	_limpiar()
	await _autogol()
	_limpiar()
	_historia()
	_limpiar()
	await _pantalla()
	_limpiar()
	print("RESULTADO: ", "TODO BIEN" if fallas == 0 else "%d FALLAS" % fallas)
	quit(1 if fallas > 0 else 0)


func _guardado() -> void:
	print("Guardado y contadores")
	var avisados: Array[String] = []
	Trofeos.servicios = [func(id: String) -> void: avisados.append(id)]
	revisar(Trofeos.ganar("AUTOGOL") and not Trofeos.ganar("AUTOGOL"), "se gana una vez; la segunda no cuenta")
	revisar(avisados == ["AUTOGOL"], "y se avisa una sola vez (al aviso en pantalla y, más adelante, a Steam)")
	revisar(Trofeos.ruta().contains("/pc/") and Trofeos.ganado("AUTOGOL"), "queda guardado en el perfil del PC")
	revisar(not Trofeos.ganar("NO_EXISTE"), "un trofeo que no existe no se gana")
	for mapa in [0, 1, 1, 2, 3, 4]:
		Trofeos.juntar("MOCHILERO", mapa)
	revisar(Trofeos.avance_de("MOCHILERO") == 5 and not Trofeos.ganado("MOCHILERO"), "los mapas se cuentan sin repetir (5 de 6)")
	Trofeos.juntar("MOCHILERO", 5)
	revisar(Trofeos.ganado("MOCHILERO"), "con el sexto mapa se gana Mochilero")
	Trofeos.sumar("HORMIGA_FORZUDA", 200)
	Trofeos.sumar("HORMIGA_FORZUDA", 100)
	revisar(Trofeos.ganado("HORMIGA_FORZUDA"), "200 + 100 de daño con la fuerza: Hormiga forzuda")
	var archivo := FileAccess.open(Trofeos.ruta(), FileAccess.WRITE)
	archivo.store_string("{roto")
	archivo.close()
	revisar(Trofeos.cargar().ganados.is_empty(), "un archivo roto parte de cero sin caerse")
	Trofeos.servicios = []


func _juego() -> Juego:
	Config.ANCHO = 48
	Config.POR_EQUIPO = 3
	var juego := Juego.new()
	juego.equipos_bot = [false, true]
	juego.niveles_bot = [1, 2]
	juego.tipos_elegidos = [2, 1, 1, 6, 7, 3]
	root.add_child(juego)
	juego.set_physics_process(false)
	juego.set_process(false)
	return juego


func _autogol() -> void:
	print("Autogol")
	var j := _juego()
	await process_frame
	var t := TrofeosPartida.new(j)
	j.add_child(t)
	var mios := j.insectos.filter(func(i: Insecto) -> bool: return i.equipo == 0)
	# Se daña con su bazuca y, mucho después, se tira al agua: no es autogol.
	j.registro.dano(5.0, mios[0], mios[0], 10, "bazuca")
	mios[0].vivo = false
	j.registro.baja(20.0, mios[0], "agua")
	revisar(not Trofeos.ganado("AUTOGOL"), "dañarse y tirarse al agua después no da Autogol")
	# Su propia granada lo lanza al agua al tiro: sí.
	j.registro.dano(30.0, mios[1], mios[1], 20, "granada")
	mios[1].vivo = false
	j.registro.baja(31.0, mios[1], "agua")
	revisar(Trofeos.ganado("AUTOGOL"), "su propio golpe lo lanza al agua al tiro: Autogol")
	j.queue_free()
	await process_frame


func _partida() -> void:
	print("Trofeos en la partida")
	var j := _juego()
	await process_frame
	var t := TrofeosPartida.new(j)
	j.add_child(t)
	var mios := j.insectos.filter(func(i: Insecto) -> bool: return i.equipo == 0)
	var suyos := j.insectos.filter(func(i: Insecto) -> bool: return i.equipo == 1)
	var hormiga: Insecto = mios.filter(func(i: Insecto) -> bool: return i.tipo == Config.Tipo.HORMIGA)[0]
	# Una mordida de la hormiga que deja fuera a un rival.
	j.registro.dano(1.0, hormiga, suyos[0], 30, "mordida")
	suyos[0].vivo = false
	j.registro.baja(1.0, suyos[0], "fuera")
	revisar(Trofeos.ganado("MORDIDA_DE_GRACIA"), "la mordida que deja fuera da Mordida de gracia")
	# Lo mismo hecho por el bot no da nada.
	j.registro.dano(2.0, suyos[1], mios[1], 30, "patada")
	mios[1].vivo = false
	j.registro.baja(2.0, mios[1], "agua")
	revisar(not Trofeos.ganado("AL_AGUA_PATO"), "la patada de un bot no da Al agua, pato")
	# Dos bajas en el mismo turno, una de ellas en el aire.
	j.registro.turno(3.0, hormiga)
	suyos[1].en_suelo = false
	j.registro.dano(3.0, hormiga, suyos[1], 50, "bazuca")
	suyos[1].vivo = false
	j.registro.baja(3.0, suyos[1], "fuera")
	revisar(Trofeos.ganado("TIRO_AL_PLATILLO") and not Trofeos.ganado("DOS_PAJAROS"), "baja en el aire: Tiro al platillo")
	j.registro.dano(3.5, hormiga, suyos[2], 50, "granada")
	suyos[2].vivo = false
	j.registro.baja(3.5, suyos[2], "fuera")
	revisar(Trofeos.ganado("DOS_PAJAROS"), "dos bajas en el mismo turno: Dos pájaros de un tiro")
	revisar(not Trofeos.ganado("FRANCOTIRADOR") or hormiga.pos.distance_to(suyos[1].pos) >= 15.0,
		"Francotirador solo con la bazuca a 15 bloques o más")
	j.registro.anotar(4.0, "¡Explotaron 3 TNT en cadena!", Registro.EXPLOSION, {"cuantas": 3, "autor": hormiga})
	revisar(not Trofeos.ganado("FUEGOS_ARTIFICIALES"), "la cadena sola ya no da Fuegos artificiales")
	j.registro.dano(4.0, hormiga, suyos[0], 55, "tnt")
	suyos[0].vivo = false
	j.registro.baja(4.0, suyos[0], "fuera")
	revisar(Trofeos.ganado("FUEGOS_ARTIFICIALES"), "baja con una TNT escondida: Fuegos artificiales")
	# Caparazón de acero: el daño anotado ya viene a la mitad (19 = golpe de 38; 20 = golpe de 40).
	mios[0].caparazon = true
	j.registro.dano(4.5, suyos[2], mios[0], 19, "bazuca")
	revisar(not Trofeos.ganado("CAPARAZON_DE_ACERO"), "un golpe de 38 con caparazón no basta")
	j.registro.dano(4.6, suyos[2], mios[0], 20, "bazuca")
	revisar(Trofeos.ganado("CAPARAZON_DE_ACERO"), "un golpe de 40 con caparazón: Caparazón de acero")
	mios[0].caparazon = false
	# Termina: gana el equipo 0 con 2 de 3 insectos (Intocable no), contra un bot difícil (Domador no).
	j.partida.resultado = 0
	j.partida.fase = Partida.Fase.FIN
	t._process(0.0)
	revisar(Trofeos.ganado("PRIMERAS_PATITAS") and Trofeos.ganado("BANDERA_EN_ALTO"), "al ganar: Primeras patitas y Bandera en alto")
	revisar(not Trofeos.ganado("INTOCABLE") and not Trofeos.ganado("DOMADOR_DE_BOTS"), "Intocable y Domador piden más")
	revisar(Trofeos.avance_de("ZOOLOGICO_COMPLETO") == 3, "el zoológico suma los insectos del equipo ganador (hormiga, saltamontes y luciérnaga)")
	revisar(Trofeos.avance_de("MOCHILERO") == 1, "y el mapa jugado")
	j.queue_free()
	await process_frame


func _historia() -> void:
	print("Trofeos de la historia")
	var datos := {"misiones": {"1-1": {"estrellas": 3}, "1-2": {"estrellas": 1}, "1-3": {"estrellas": 2}}, "mudas": {}}
	Historia.dar_trofeos(datos, "1-1", true)
	revisar(Trofeos.ganado("HORMIGUERO_EN_PIE") and not Trofeos.ganado("MEDIO_CAMINO"), "capítulo 1 terminado: Hormiguero en pie")
	revisar(Trofeos.ganado("TRES_DE_TRES") and Trofeos.ganado("NI_UN_RASGUNO"), "3 estrellas y sin bajas")
	revisar(not Trofeos.ganado("COLECCIONISTA") and not Trofeos.ganado("LA_ISLA_ES_NUESTRA"), "faltan misiones para lo demás")
	for m in Misiones.orden():
		datos.misiones[m] = {"estrellas": 3}
	Historia.dar_trofeos(datos, "6-3", false)
	revisar(Trofeos.ganado("LA_ISLA_ES_NUESTRA") and Trofeos.ganado("COLECCIONISTA") and Trofeos.ganado("DESHIELO"),
		"todo con 3 estrellas: La isla es nuestra, Deshielo y Coleccionista")


func _pantalla() -> void:
	print("Pantalla de trofeos")
	Trofeos.ganar("PRIMERAS_PATITAS")
	Trofeos.sumar("HORMIGA_FORZUDA", 30)
	var v := TrofeosVista.new()
	root.add_child(v)
	await process_frame
	revisar(v.tarjetas.size() == Trofeos.LISTA.size(), "una tarjeta por trofeo (%d)" % v.tarjetas.size())
	var textos := _textos(v)
	revisar(textos.contains("1 de %d ganados" % Trofeos.LISTA.size()), "arriba dice cuántos llevas")
	revisar(textos.contains("???") and not textos.contains("Autogol"), "los ocultos sin ganar dicen ???")
	revisar(not textos.contains("30 / 100"), "el avance de un oculto tampoco se ve")
	revisar(textos.contains("0 / 6"), "los que se juntan de a poco muestran su avance (Mochilero 0 / 6)")
	v.queue_free()
	await process_frame


func _textos(nodo: Node) -> String:
	var todo := ""
	if nodo is Label:
		todo += nodo.text + "\n"
	for hijo in nodo.get_children():
		todo += _textos(hijo)
	return todo
