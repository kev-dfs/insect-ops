extends Node3D
## Visor para decidir el tamaño del mapa con la partida más llena
## (8 jugadores con 4 insectos). No es parte del juego.

const Config = preload("res://scripts/config.gd")
const Mapa = preload("res://scripts/mapa.gd")
const MapaVista = preload("res://scripts/mapa_vista.gd")
const Escenario = preload("res://scripts/escenario.gd")
const Insecto = preload("res://scripts/insecto.gd")
const InsectoVista = preload("res://scripts/insecto_vista.gd")
const Camara = preload("res://scripts/camara_seguimiento.gd")
const AguaVista = preload("res://scripts/agua_vista.gd")

const LADOS := [80, 96, 112, 128]
const JUGADORES := 8
const POR_JUGADOR := 4
const TIRO := 23.0       # bazuca nueva (20) más la explosión (3)
const CAMINATA := 60.0   # 2 bloques por segundo durante 30 segundos
const VISTAS := ["desde arriba", "volando", "como se juega"]

var mapa: Mapa
var insectos: Array = []
var vistas: Array = []
var lado := 112
var estilo: int = Mapa.Estilo.COLINAS
var semilla := 7
var vista := 0
var elegido := 0
var giro := 0.6
var inclinacion := 0.75
var zoom := 1.0
var _mundo: Node3D
var _camara := Camera3D.new()
var _dibujo := Control.new()
var _texto := Label.new()
var _resumen := ""


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	add_child(_camara)
	var capa := CanvasLayer.new()
	add_child(capa)
	_dibujo.set_anchors_preset(Control.PRESET_FULL_RECT)
	_dibujo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dibujo.draw.connect(_dibujar)
	capa.add_child(_dibujo)
	_texto.position = Vector2(14, 10)
	_texto.add_theme_font_size_override("font_size", 18)
	_texto.add_theme_color_override("font_outline_color", Color.BLACK)
	_texto.add_theme_constant_override("outline_size", 6)
	capa.add_child(_texto)
	_armar()
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--ver-mapa-captura="):
			_capturar(a.trim_prefix("--ver-mapa-captura="))


func _armar() -> void:
	var inicio := Time.get_ticks_msec()
	if _mundo:
		_mundo.queue_free()
	_mundo = Node3D.new()
	add_child(_mundo)
	Config.ANCHO = lado
	Config.ESTILO_MAPA = estilo
	Config.TNT_ENTERRADA = true
	mapa = Mapa.new()
	mapa.generar(semilla)
	_mundo.add_child(Escenario.new())
	var dibujo_mapa := MapaVista.new(mapa)
	_mundo.add_child(dibujo_mapa)
	_mundo.add_child(AguaVista.new(mapa))
	dibujo_mapa.actualizar()

	var tierra := 0
	for x in lado:
		for z in lado:
			if mapa.altura(x, z) > 0:
				tierra += 1
	var cuantos := JUGADORES * POR_JUGADOR
	var azar := RandomNumberGenerator.new()
	azar.seed = semilla
	var lugares := Insecto.posiciones_iniciales(mapa, cuantos, azar)
	insectos.clear()
	vistas.clear()
	for k in lugares.size():
		var i := Insecto.new((k / JUGADORES) % 4, k % JUGADORES, lugares[k])
		insectos.append(i)
		var v := InsectoVista.new(i)
		v.cuerpo.rotation.y = atan2(i.pos.x - lado / 2.0, i.pos.z - lado / 2.0)
		_mundo.add_child(v)
		vistas.append(v)
	elegido = 0
	_resumen = "Mapa de %d x %d  ·  %d insectos  ·  %d bloques de tierra por insecto" % [
		lado, lado, insectos.size(), tierra / maxi(insectos.size(), 1)]
	print(_resumen, "  ·  armado en %.1f s" % ((Time.get_ticks_msec() - inicio) / 1000.0))


func _process(delta: float) -> void:
	giro += delta * (float(Input.is_physical_key_pressed(KEY_LEFT)) - float(Input.is_physical_key_pressed(KEY_RIGHT)))
	inclinacion += delta * (float(Input.is_physical_key_pressed(KEY_UP)) - float(Input.is_physical_key_pressed(KEY_DOWN)))
	inclinacion = clampf(inclinacion, 0.15, 1.4)
	var centro := Vector3(lado / 2.0, 1.0, lado / 2.0)
	var yo: Insecto = insectos[elegido]
	_camara.fov = 70.0
	_camara.projection = Camera3D.PROJECTION_PERSPECTIVE
	match vista:
		0:
			_camara.projection = Camera3D.PROJECTION_ORTHOGONAL
			_camara.size = lado * 1.04 * zoom
			_camara.position = centro + Vector3.UP * 150.0
			_camara.rotation = Vector3(-PI / 2.0, 0, 0)
		1:
			var hacia := Vector3(sin(giro) * cos(inclinacion), sin(inclinacion), cos(giro) * cos(inclinacion))
			_camara.position = centro + hacia * lado * 0.85 * zoom
			_camara.look_at(centro)
		2:
			var toma := Camara.calcular(mapa, yo.pos, giro, -0.2)
			_camara.position = toma.posicion
			_camara.look_at(toma.mirar)
	for k in vistas.size():
		vistas[k].actualizar(delta, false, vista == 1, k == elegido)
		vistas[k].etiqueta.visible = vista != 0
	_texto.text = "%s\nVista: %s   ·   marcado: jugador %s\n\n1 2 3 4: mapa de %s\nV: cambiar vista   Tab: otro insecto   N: otro mapa\nT: tipo de mapa (%s)   U: subir el agua\nFlechas: girar   Rueda: acercar y alejar   Esc: salir" % [
		_resumen, VISTAS[vista], Config.NOMBRES_EQUIPO[yo.equipo], ", ".join(LADOS.map(func(l): return str(l))),
		Config.NOMBRES_MAPA[estilo]]
	if vista == 0:
		_texto.text += "\n\nCírculo amarillo: alcance del tiro sin moverse\nCírculo blanco: caminando 30 segundos y disparando"
	_dibujo.queue_redraw()


# En la vista desde arriba: un punto por insecto y los círculos de alcance.
func _dibujar() -> void:
	if vista != 0 or insectos.is_empty():
		return
	var por_bloque: float = _dibujo.size.y / _camara.size
	for k in insectos.size():
		var p := _camara.unproject_position(insectos[k].pos)
		_dibujo.draw_circle(p, 7.0, Color.BLACK)
		_dibujo.draw_circle(p, 5.0, Config.COLORES_EQUIPO[insectos[k].equipo])
		if k == elegido:
			_dibujo.draw_arc(p, 10.0, 0, TAU, 24, Color.WHITE, 2.0)
			_dibujo.draw_arc(p, TIRO * por_bloque, 0, TAU, 96, Color(1.0, 0.85, 0.1), 3.0)
			_dibujo.draw_arc(p, (CAMINATA + TIRO) * por_bloque, 0, TAU, 160, Color.WHITE, 2.0)


func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed:
		if e.button_index == MOUSE_BUTTON_WHEEL_UP:
			zoom = maxf(zoom * 0.9, 0.3)
		elif e.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			zoom = minf(zoom * 1.1, 2.0)
	if not (e is InputEventKey and e.pressed and not e.echo):
		return
	match e.physical_keycode:
		KEY_1, KEY_2, KEY_3, KEY_4:
			lado = LADOS[e.physical_keycode - KEY_1]
			_armar()
		KEY_V:
			vista = (vista + 1) % VISTAS.size()
			zoom = 1.0
		KEY_TAB:
			elegido = (elegido + 1) % insectos.size()
		KEY_T:
			estilo = (estilo + 1) % Mapa.Estilo.AL_AZAR
			_armar()
		KEY_U:
			mapa.subir_agua()
		KEY_N:
			semilla += 1
			_armar()
		KEY_ESCAPE:
			get_tree().quit()


# Fotos de cada tipo de mapa, seco y con el agua arriba.
func _capturar(carpeta: String) -> void:
	lado = 72
	for e in Mapa.Estilo.AL_AZAR:
		estilo = e
		_armar()
		vista = 1
		zoom = 1.0
		inclinacion = 0.7
		for nivel in [0, 3]:
			while mapa.nivel_agua < nivel:
				mapa.subir_agua()
			await get_tree().create_timer(5.0 if nivel > 0 else 0.8).timeout
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("%s/%s_agua%d.png" % [
				carpeta, Config.NOMBRES_MAPA[e].to_lower(), nivel])
		zoom = 0.45
		await get_tree().create_timer(0.5).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s_cerca.png" % [
			carpeta, Config.NOMBRES_MAPA[e].to_lower()])
	get_tree().quit()
