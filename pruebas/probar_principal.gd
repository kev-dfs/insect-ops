extends SceneTree
## Pruebas de lo que une el menú con la partida y de piezas chicas que no tenían prueba:
## opciones de partida, equipos alternados, horario del agua, volumen guardado, marcador e historial.

const Armas = preload("res://scripts/armas.gd")
const Partida = preload("res://scripts/partida.gd")
const Config = preload("res://scripts/config.gd")
const Principal = preload("res://scripts/principal.gd")
const Menu = preload("res://scripts/menu.gd")
const Juego = preload("res://scripts/juego.gd")
const Insecto = preload("res://scripts/insecto.gd")
const Registro = preload("res://scripts/registro.gd")
const Marcador = preload("res://scripts/marcador.gd")
const Sonidos = preload("res://scripts/sonidos.gd")

var fallas := 0


func _initialize() -> void:
	_correr()


func _correr() -> void:
	await process_frame   # para que la pantalla ya exista
	_opciones_raras()
	_jugar()
	_agua()
	_volumen()
	_marcador()
	_historial()
	await _presentacion()
	await process_frame   # que se borre lo que quedó en la pantalla
	print("RESULTADO: ", "TODO BIEN" if fallas == 0 else "%d FALLAS" % fallas)
	quit(1 if fallas > 0 else 0)


func revisar(condicion: bool, que: String) -> void:
	print(("  ok    " if condicion else "  FALLA ") + que)
	if not condicion:
		fallas += 1


func _opciones_raras() -> void:
	print("Opciones de partida que llegan mal (del menú guardado o de la red)")
	var o := Menu.por_defecto()
	o.jugadores[0].nivel = 7
	o.jugadores[1].color = 99
	var bien := Principal.validar(o)
	revisar(bien.jugadores[0].nivel == 1, "un nivel de bot que no existe vuelve a Normal")
	revisar(bien.jugadores[1].color == 1, "un color que no existe vuelve al de su lugar")
	o = Menu.por_defecto()
	o.equipos = [[0, 1, 2], [3, 4]]
	revisar(not Principal.validar(o).has("equipos"), "si a un jugador le faltan insectos, los equipos se arman al azar")
	o.equipos = [[0, 1, 2], [3, 4, 8]]
	revisar(not Principal.validar(o).has("equipos"), "un insecto que no existe (el 9.º) no pasa")
	o.equipos = [[0, 1, 2], [5, 6, 7]]
	revisar(Principal.validar(o).equipos == o.equipos, "equipos bien elegidos se mantienen")
	o = Menu.por_defecto()
	o.usos = [-1, 0, 3]
	revisar(Principal.validar(o).usos == Config.USOS_NORMALES, "una cantidad de armas que no sirve vuelve a la normal")
	o.usos = [5, -1, -1, -1, -1, -1, -1, -1, 3, 2, 2, 2, 2]
	revisar(Principal.validar(o).usos == o.usos, "cantidades bien elegidas se mantienen")
	o = Menu.por_defecto()
	o.erase("final")
	o.agua = 0
	revisar(Principal.validar(o).final == "nada", "lo guardado antes con agua «nunca» queda sin final por tiempo")
	o = Menu.por_defecto()
	o.final = "volcán"
	revisar(Principal.validar(o).final == "agua", "un final que no existe vuelve al agua")


func _jugar() -> void:
	print("Del menú a la partida")
	var p := Principal.new()
	var o := Menu.por_defecto()
	o.jugadores = [{"bot": false, "nivel": 1, "color": 4}, {"bot": true, "nivel": 2, "color": 0},
		{"bot": true, "nivel": 0, "color": 7}]
	o.insectos = 2
	o.vida = 150
	o.segundos = 45
	o.agua = 300
	o.cada = 40
	o.equipos = [[0, 1], [2, 3], [4, 5]]
	o.semilla = 1234
	p.jugar(o)
	var j: Juego = p.juego
	revisar(Config.POR_EQUIPO == 2 and Config.VIDA_BASE == 150 and Config.TURNO_SEGUNDOS == 45.0,
		"las reglas elegidas pasan a la partida")
	revisar(Config.AGUA_DESDE == 300.0 and Config.AGUA_CADA == 40.0, "el agua sube cuando se eligió")
	revisar(Config.SUBITA_DESDE == 0.0, "con el agua, no hay muerte súbita")
	var o2 := o.duplicate(true)
	o2.final = "subita"
	var p2 := Principal.new()
	p2.jugar(o2)
	revisar(Config.SUBITA_DESDE == 300.0 and Config.AGUA_DESDE == 0.0, "con muerte súbita, el agua no sube")
	p2.free()
	# Automático: según jugadores, insectos y vida (aquí 3 jugadores, 2 insectos de 150).
	var o3 := o.duplicate(true)
	o3.agua = Config.AGUA_AUTO
	var p3 := Principal.new()
	p3.jugar(o3)
	revisar(Config.AGUA_DESDE == float(Config.agua_auto(3, 2, 150)) and Config.AGUA_DESDE == 150.0,
		"en automático el agua sube según la partida (%d s)" % Config.AGUA_DESDE)
	p3.free()
	revisar(Menu.por_defecto().agua == Config.AGUA_AUTO, "por defecto, el agua es automática")
	revisar(Config.agua_auto(2, 3, 100) == 90 and Config.agua_auto(4, 3, 100) == 180 and Config.agua_auto(6, 3, 100) == 300,
		"1 contra 1 a los 1:30, 4 jugadores a los 3:00 y 6 a los 5:00 (las partidas de bots duran ~4, ~8 y ~13 min)")
	revisar(Config.agua_auto(2, 3, 100, true) == 210, "la muerte súbita automática llega cerca del final (3:30 en 1 contra 1)")
	revisar(Config.COLORES_EQUIPO[0] == Config.PALETA_COLORES[4] and Config.COLORES_EQUIPO[2] == Config.PALETA_COLORES[7],
		"cada jugador tiene el color que eligió")
	revisar(j.equipos_bot == [false, true, true] and j.niveles_bot == [1, 2, 0], "quién es bot y su nivel")
	revisar(j.tipos_elegidos == [0, 2, 4, 1, 3, 5], "los insectos van alternados: uno de cada jugador, y de nuevo")
	revisar(j.semilla == 1234 and j.red == null, "la semilla elegida pasa a la partida (sin red)")
	revisar(Config.ARMAS_USOS == Config.USOS_NORMALES, "sin elegir cantidades, las armas traen las de siempre")
	p.free()
	# Solo ataque aéreo, infinito.
	p = Principal.new()
	o = Menu.por_defecto()
	o.armas = [false, false, false, false, false, false, false, true, false, false, false, false, false]
	o.usos = [-1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1]
	p.jugar(o)
	p.free()
	var a := Insecto.new(0, 0, Vector3.ZERO)
	var partida := Partida.new([a, Insecto.new(0, 1, Vector3.ZERO)])
	partida.empezar(0)
	partida.gastar(Armas.Arma.AEREO)
	partida.gastar(Armas.Arma.AEREO)
	revisar(partida.quedan(Armas.Arma.AEREO) == -1 and Config.activa(Armas.Arma.AEREO) and not Config.activa(Armas.Arma.BAZUCA),
		"solo ataque aéreo e infinito: se puede usar siempre y las demás no están")
	p = Principal.new()
	o = Menu.por_defecto()
	o.usos = [2, -1, 3, 4, 4, 2, 2, 1, 3, 2, 2, 2, 2]
	p.jugar(o)
	p.free()
	partida = Partida.new([a, Insecto.new(0, 1, Vector3.ZERO)])
	partida.empezar(0)
	partida.gastar(Armas.Arma.BAZUCA)
	revisar(partida.quedan(Armas.Arma.BAZUCA) == 1, "la bazuca con 2 usos: tras un tiro queda 1")
	Config.ARMAS_USOS = Config.USOS_NORMALES.duplicate()   # se lleva la partida, que es su hija


func _agua() -> void:
	print("Horario del agua")
	var j := Juego.new()
	root.add_child(j)
	Config.AGUA_DESDE = 300.0
	Config.AGUA_CADA = 10.0
	j.nueva_partida(2, [0, 0, 0, 0])
	j.reloj_partida = 299.0
	j._revisar_agua()
	revisar(j.mapa.nivel_agua == 0, "antes de los 5:00 no sube")
	j.reloj_partida = 330.0
	j._revisar_agua()
	revisar(j.mapa.nivel_agua == 1 and j._agua_proxima == 340.0,
		"a los 5:30 (turno largo) sube un solo bloque, y el siguiente cuenta desde ahí")
	j.reloj_partida = 335.0
	j._revisar_agua()
	revisar(j.mapa.nivel_agua == 1, "  antes de los 10 s no vuelve a subir")
	j.reloj_partida = 370.0
	j._revisar_agua()
	revisar(j.mapa.nivel_agua == 2, "  y en el siguiente cambio de turno, uno más (no se pone al día de golpe)")
	j.free()
	Config.AGUA_CADA = 60.0
	Config.AGUA_DESDE = 600.0


func _volumen() -> void:
	print("Volumen guardado")
	var antes := FileAccess.get_file_as_string(Sonidos.AJUSTES) if FileAccess.file_exists(Sonidos.AJUSTES) else ""
	var vol := Sonidos.volumen
	var mus := Sonidos.volumen_musica
	Sonidos.cambiar_volumen(130)
	revisar(Sonidos.volumen == 100, "el volumen no pasa de 100")
	Sonidos.cambiar_volumen(35)
	Sonidos.cambiar_musica(-5)
	revisar(Sonidos.volumen_musica == 0, "la música no baja de 0")
	var cfg := ConfigFile.new()
	cfg.load(Sonidos.AJUSTES)
	revisar(cfg.get_value("sonido", "volumen") == 35 and cfg.get_value("sonido", "musica") == 0,
		"queda guardado para la próxima vez")
	var s := Sonidos.new()
	revisar(s._leer(cfg, "volumen", 80) == 35, "al abrir el juego se lee lo guardado")
	cfg.set_value("sonido", "volumen", "fuerte")
	revisar(s._leer(cfg, "volumen", 80) == 80, "si lo guardado está roto, se usa el de antes")
	s.free()
	Sonidos.pedidos.clear()
	Sonidos.tocar("explosion")
	Sonidos.tocar("explosion")
	revisar(Sonidos.pedidos.get("explosion", 0) == 2, "se cuenta cada sonido pedido")
	# Deja todo como estaba.
	Sonidos.volumen = vol
	Sonidos.volumen_musica = mus
	if antes == "":
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Sonidos.AJUSTES))
	else:
		var f := FileAccess.open(Sonidos.AJUSTES, FileAccess.WRITE)
		f.store_string(antes)
		f.close()


func _equipo_de_prueba() -> Array:
	var lista := []
	for e in 3:
		for t in 2:
			var i := Insecto.new(t + e, e, Vector3(e * 4, 10, t * 4))
			i.vida = 100
			lista.append(i)
	return lista


func _marcador() -> void:
	print("Marcador")
	var lista := _equipo_de_prueba()
	var m := Marcador.new()
	root.add_child(m)   # se ubica en la pantalla
	m.preparar(lista)
	lista[0].vida = 40
	lista[1].vivo = false
	lista[3].vida = 0
	var filas := m.resumen()
	revisar(filas.size() == 3, "una fila por jugador")
	revisar(filas[0].total == 40 and filas[0].vivos == 1, "el jugador 1 tiene 40 de vida y un insecto en juego")
	revisar(filas[0].insectos == [[40, 100], [0, 100]], "cada tramo es [vida, máximo]; el que quedó fuera cuenta 0")
	revisar(filas[2].total == 200 and filas[2].vivos == 2, "el jugador 3 está entero")
	m.queue_free()


# Al empezar: paneo y equipos en el orden de los turnos, mientras la partida espera; se puede saltar.
func _presentacion() -> void:
	print("Presentación de la partida")
	var p := Principal.new()
	root.add_child(p)
	await process_frame
	var o := Menu.por_defecto()
	o.jugadores = [{"bot": false, "nivel": 1, "color": 0}, {"bot": true, "nivel": 2, "color": 1},
		{"bot": true, "nivel": 0, "color": 2}]
	o.insectos = 2
	o.equipos = [[0, 1], [2, 3], [4, 5]]
	o.semilla = 99
	p.jugar(o)
	var j: Juego = p.juego
	await create_timer(2.0).timeout
	revisar(j.presentando() and j.partida.fase == j.partida.Fase.CAMBIO, "a los 2 s sigue la presentación y la partida espera")
	var filas: Array[String] = j._intro_vista.filas
	revisar(filas.size() == 3 and filas[0].begins_with("J1 %s" % Config.NOMBRES_EQUIPO[j.parte]),
		"J1 es el que parte (%s)" % filas[0])
	revisar(filas.any(func(f: String) -> bool: return f.contains("Bot difícil")) and filas.any(func(f: String) -> bool: return f.contains("Persona")),
		"dice quién es persona y quién bot con su nivel")
	revisar(j._marcador.orden[0] == j.parte and j._marcador.bots == [false, true, true],
		"el marcador va en el orden de los turnos y sabe quién es bot")
	j.saltar_presentacion()
	await create_timer(1.0).timeout
	revisar(not j.presentando() and j.partida.fase != j.partida.Fase.CAMBIO, "una tecla la salta y empieza el turno")
	p.queue_free()
	await process_frame


func _historial() -> void:
	print("Historial")
	var lista := _equipo_de_prueba()
	var r := Registro.new()
	r.preparar(lista)
	lista[2].vida = 30
	lista[5].por_explotar = true
	revisar(r.vidas() == [200, 130, 100], "vida por jugador; quien está por explotar ya no cuenta")
	r.dano(12.0, lista[0], lista[2], 70, "bazuca")
	var linea: Dictionary = r.lineas.back()
	revisar(Registro.de_jugador(linea, 0) and Registro.de_jugador(linea, 1) and not Registro.de_jugador(linea, 2),
		"el daño tiene que ver con quien pega y con quien lo recibe, no con el tercero")
	revisar(Registro.hora(0) == "0:00" and Registro.hora(75) == "1:15" and Registro.hora(600) == "10:00", "la hora de la partida")
	Config.usar_colores([6, 1, 2])
	revisar(Registro.color_de(0).get_luminance() > 0.25, "el negro se cambia por gris para que se lea")
	revisar(Registro.color_de(1) == Config.PALETA_COLORES[1], "los demás colores quedan iguales")
	Config.usar_colores([0, 1, 2])
