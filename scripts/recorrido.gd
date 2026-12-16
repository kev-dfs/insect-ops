extends Node
## Juega solo, con teclas y clics simulados, y saca fotos para revisar.
## Se usa con: -- --captura=carpeta

const Config = preload("res://scripts/config.gd")
const Partida = preload("res://scripts/partida.gd")
const Armas = preload("res://scripts/armas.gd")
const Seguimiento = preload("res://scripts/camara_seguimiento.gd")

var juego
var carpeta := ""


func correr(j, donde: String) -> void:
	juego = j
	carpeta = donde
	# Rojos: libélula, saltamontes, hormiga. Amarillos: escarabajo, hormiga, libélula.
	juego.equipo_inicial = 0
	juego.nueva_partida(12345, [0, 3, 1, 2, 2, 0])
	await _foto("1_inicio")
	await _esperar_apuntar()
	var yo = juego.partida.actual()
	var antes: Vector3 = yo.pos
	_pulsar(KEY_W, true)
	await _segundos(0.8)
	_pulsar(KEY_W, false)
	print("libélula camina con W: %.2f bloques" % antes.distance_to(yo.pos))
	_tocar(KEY_Q)
	_pulsar(KEY_SPACE, true)
	await _segundos(1.0)
	_pulsar(KEY_SPACE, false)
	print("vuela: está %.2f bloques más arriba" % (yo.pos.y - antes.y))
	await _foto("2_vuelo", 0.1)
	await _segundos(3.0)
	print("aterriza: ", yo.en_suelo, "  sigue vivo: ", yo.vivo, "  vida ", yo.vida)

	# Deja que se acabe el turno y sigue el escarabajo amarillo.
	juego.partida.tiempo = 0.5
	await _esperar_turno()
	yo = juego.partida.actual()
	_tocar(KEY_Q)
	await _segundos(0.2)
	print("turno de %s %s, caparazón: %s" % [Config.NOMBRES[yo.tipo], Config.NOMBRES_EQUIPO[yo.equipo], yo.caparazon])
	await _foto("3_caparazon")
	_tocar(KEY_TAB)
	await _foto("3b_selector", 0.4)
	_tocar(KEY_ESCAPE)
	_tocar(KEY_2)
	_clic(true)
	_clic(false)
	await _segundos(1.7)
	print("tras disparar queda en retirada: ", juego.partida.fase == Partida.Fase.RETIRADA)
	await _foto("4_retirada", 0.1)
	await _esperar_turno()

	yo = juego.partida.actual()
	antes = yo.pos
	_tocar(KEY_Q)
	await _segundos(0.45)
	await _foto("5_gran_salto", 0.0)
	await _segundos(1.8)
	print("%s salta: avanzó %.1f bloques, sigue vivo %s" % [Config.NOMBRES[yo.tipo],
		Vector2(yo.pos.x - antes.x, yo.pos.z - antes.z).length(), yo.vivo])

	# Lanzallamas: chorro de 3 s hacia el rival más cercano.
	await _esperar_apuntar()
	if juego.partida.puede_atacar():
		juego._elegir_arma(Armas.Arma.LANZALLAMAS)
		# Mira al rival más cercano, como haría el jugador.
		var yo2 = juego.partida.actual()
		var cerca = null
		for i in juego.insectos:
			if i.vivo and i.equipo != yo2.equipo and (cerca == null or yo2.pos.distance_to(i.pos) < yo2.pos.distance_to(cerca.pos)):
				cerca = i
		yo2.pos = cerca.pos - (cerca.pos - yo2.pos).normalized() * 3.5
		yo2.pos.y = cerca.pos.y
		juego.giro = Seguimiento.giro_hacia(cerca.pos - yo2.pos)
		juego.inclinacion = -0.1
		await _segundos(0.5)
		_clic(true)
		_clic(false)
		await _segundos(1.4)
		await _foto("5b_llamas", 0.0)
		print("lanzallamas encendido a 1,4 s: ", not juego.chorro.is_empty())
	await _esperar_turno()

	# Ataque aéreo: marca, flecha y avión de muestra.
	juego._elegir_arma(Armas.Arma.AEREO)
	await _segundos(0.3)
	juego._rumbo_aereo += PI / 12.0 * 2.0
	await _foto("5c_aereo", 1.2)
	juego._elegir_arma(Armas.Arma.CUERPO)

	_tocar(KEY_M)
	await _foto("6_mapa")
	_tocar(KEY_M)
	juego.abrir_historial()
	await _foto("6b_historial", 0.3)
	juego.historial.cerrar()

	# Final de partida: caen todos los amarillos.
	for i in juego.insectos:
		if i.equipo == 1:
			i.herir(999)
	juego.partida.tiempo = 0.1
	while juego.partida.fase != juego.Partida.Fase.FIN:
		await _segundos(0.1)
	await _foto("6c_conquista", 2.6)
	print("bandera: ", juego.conquista != null and juego.conquista.izada(), "  panel esperando: ", juego.espera_final > 0.0)
	await _segundos(1.0)
	print("resultado: ", juego.partida.resultado, "  (0 = gana rojo)")
	_clic(true)
	await _segundos(0.3)
	_clic(false)
	print("después del final no se puede disparar: ",
		juego.proyectil == null and juego.rafaga == null and juego.carga < 0.0)
	await _foto("7_final")
	juego.abrir_historial("estadisticas")
	await _segundos(0.2)
	var vida = juego.historial.estadisticas._vida
	vida._guia = vida._puntos() / 2   # como si el mouse estuviera encima
	vida.queue_redraw()
	await _foto("7b_estadisticas", 0.3)
	get_tree().quit()


# Espera a que se pueda jugar en el turno actual.
func _esperar_apuntar() -> void:
	while juego.partida.fase != Partida.Fase.APUNTAR:
		await get_tree().physics_frame


# Espera al turno siguiente.
func _esperar_turno() -> void:
	while juego.partida.fase != Partida.Fase.CAMBIO:
		await get_tree().physics_frame
	await _esperar_apuntar()


func _segundos(s: float) -> void:
	await get_tree().create_timer(s).timeout


func _pulsar(codigo: Key, abajo: bool) -> void:
	var e := InputEventKey.new()
	e.physical_keycode = codigo
	e.keycode = codigo
	e.pressed = abajo
	Input.parse_input_event(e)
	Input.flush_buffered_events()


func _tocar(codigo: Key) -> void:
	_pulsar(codigo, true)
	_pulsar(codigo, false)


func _clic(abajo: bool) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = abajo
	get_viewport().push_input(e, true)


func _foto(nombre: String, espera: float = 1.0) -> void:
	if espera > 0.0:
		await _segundos(espera)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [carpeta, nombre])
