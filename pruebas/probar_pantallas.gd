extends SceneTree
## Pruebas de que nada se sale de la pantalla: abre cada pantalla del menú y de la partida en sus
## casos más llenos (8 jugadores, 4 insectos, 13 armas, ventanas abiertas) y revisa que todo lo
## visible quede dentro de los 1280 × 720 del juego. El juego se estira a cualquier ventana sin
## reacomodar (canvas_items), así que basta con revisar ese tamaño.

const Menu = preload("res://scripts/menu.gd")
const Historia = preload("res://scripts/historia.gd")
const Partida = preload("res://scripts/partida.gd")

var fallas := 0
var p


func _initialize() -> void:
	_correr()


func revisar(condicion: bool, texto: String) -> void:
	if condicion:
		print("  ok    ", texto)
	else:
		fallas += 1
		print("  FALLA ", texto)


func _cuadros(n := 3) -> void:
	for k in n:
		await process_frame


## Lo que se sale de la pantalla bajo `nodo` (solo lo de más arriba: sus hijos no se repiten).
func fuera(nodo: Node, pantalla: Rect2, malos: Array) -> void:
	if nodo is CanvasItem and not (nodo as CanvasItem).visible:
		return
	if nodo is Control:
		var c := nodo as Control
		var r := c.get_global_rect()
		if r.size.x > 1.0 and r.size.y > 1.0 and not pantalla.grow(2.0).encloses(r):
			malos.append("%s %s" % [c.name if c.name != "" else c.get_class(), r])
			return
		if nodo is ScrollContainer:
			return   # lo de adentro se mueve con la barra: puede quedar fuera
	for h in nodo.get_children():
		fuera(h, pantalla, malos)


func _revisar_pantalla(nombre: String) -> void:
	await _cuadros()
	var malos := []
	fuera(root, Rect2(Vector2.ZERO, Vector2(1280, 720)), malos)
	revisar(malos.is_empty(), "%s: todo dentro de la pantalla%s" % [nombre, "" if malos.is_empty() else "  " + str(malos.slice(0, 4))])


func _correr() -> void:
	await process_frame
	Historia.ruta = "user://pruebas/historia_pantallas.json"
	p = load("res://scripts/principal.gd").new()
	root.add_child(p)
	await _cuadros(10)
	p.mostrar_menu()
	await _cuadros()
	await _menu()
	await _partida()
	print("RESULTADO: ", "TODO BIEN" if fallas == 0 else "%d FALLAS" % fallas)
	quit(0 if fallas == 0 else 1)


func _menu() -> void:
	print("Menú")
	var m = p.menu
	var antes: Dictionary = m.partida.duplicate(true)
	await _revisar_pantalla("inicio")
	m._ver_ajustes()
	await _revisar_pantalla("ajustes")
	m.abrir_trofeos()
	await _revisar_pantalla("trofeos")
	m.abrir_historia()
	await _revisar_pantalla("historia")
	m._en_linea()
	await _revisar_pantalla("en línea")
	for cuantos in [2, 8]:
		m.partida.jugadores = [{"bot": false, "nivel": 1, "color": 0}, {"bot": true, "nivel": 1, "color": 1}]
		m._jugadores()
		while m.partida.jugadores.size() < cuantos:
			m._agregar_jugador()
		m._jugadores()
		await _revisar_pantalla("paso 1 con %d jugadores" % cuantos)
		for insectos in [1, 4]:
			m.partida.insectos = insectos
			for pestana in ["armas", "reglas", "mapa"]:
				m.pestana = pestana
				m._reglas()
				await _revisar_pantalla("paso 2 (%s) con %d jugadores y %d insectos" % [pestana, cuantos, insectos])
			m.abrir_usos()
			await _revisar_pantalla("Munición")
			m._reglas()
			m._elegir_insectos()
			await _revisar_pantalla("paso 3 con %d jugadores y %d insectos" % [cuantos, insectos])
			m._batalla()
			await _revisar_pantalla("¡A la batalla! con %d jugadores y %d insectos" % [cuantos, insectos])
	for final in ["agua", "subita", "nada"]:
		m.partida.final = final
		m.pestana = "mapa"
		m._reglas()
		await _revisar_pantalla("Mapa y agua con final %s" % final)
	m.partida = antes
	m.pestana = "armas"


func _partida() -> void:
	print("Partida con 8 jugadores")
	var o: Dictionary = Menu.por_defecto()
	o.jugadores = []
	for k in 8:
		o.jugadores.append({"bot": k > 0, "nivel": 1, "color": k})
	o.insectos = 4
	o.semilla = 4242
	p.jugar(o)
	var j = p.juego
	j.presentacion = false
	while j.partida.fase != Partida.Fase.APUNTAR or j.es_turno_bot():
		await process_frame
		if j.reloj_partida > 120.0:
			break
	await _revisar_pantalla("jugando")
	j.ver_controles = true
	await _revisar_pantalla("con la ayuda F1")
	j.ver_controles = false
	j._dibujar_barra_armas(false)
	j.selector.abrir()
	await _revisar_pantalla("selector de armas")
	j.selector.cerrar()
	j.abrir_historial("lista")
	await _revisar_pantalla("historial")
	j.abrir_historial("estadisticas")
	await _revisar_pantalla("estadísticas")
	j._pausar(false)
	j._pausar(true)
	await _revisar_pantalla("pausa")
	j._pausar(false)
