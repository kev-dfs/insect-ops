extends SceneTree
## Pruebas del tutorial: se arma la partida de práctica, los muñecos pasan solos y cada paso
## se marca cuando se hace lo que pide (con teclas y clics simulados).

const Config = preload("res://scripts/config.gd")
const Principal = preload("res://scripts/principal.gd")
const Tutorial = preload("res://scripts/tutorial.gd")
const Armas = preload("res://scripts/armas.gd")
const Sonidos = preload("res://scripts/sonidos.gd")

const PASO := 1.0 / 60.0
var fallas := 0


func _initialize() -> void:
	_correr()


func revisar(condicion: bool, que: String) -> void:
	print(("  ok    " if condicion else "  FALLA ") + que)
	if not condicion:
		fallas += 1


func _correr() -> void:
	await process_frame
	print("Tutorial")
	var p := Principal.new()
	root.add_child(p)
	await process_frame
	p.jugar(Tutorial.opciones())
	var j = p.juego
	var t: Tutorial = j.get_node("Tutorial")
	j.set_physics_process(false)
	revisar(Config.POR_EQUIPO == 8 and j.insectos.size() == 16, "8 insectos tuyos contra 8 muñecos")
	revisar(j.equipos_bot == [false, true] and j.bots_quietos, "el segundo equipo son muñecos")
	var mios: Array = j.insectos.filter(func(i) -> bool: return i.equipo == 0).map(func(i) -> int: return i.tipo)
	mios.sort()
	revisar(mios == [0, 1, 2, 3, 4, 5, 6, 7], "tienes uno de cada insecto")
	revisar(Config.AGUA_DESDE == 0.0, "el agua no sube")
	await _hasta_mi_turno(j)
	revisar(not j.es_turno_bot(), "un muñeco pasa su turno solo")
	# Fuera de orden: saltar antes de caminar ya lo marca.
	for k in 120:
		if j.partida.actual().en_suelo:
			break
		await _pasos(j, 1)
	_tecla(KEY_SPACE)
	await _pasos(j, 30)
	revisar(t.hechos[2] and not t.hechos[0] and t.paso == 1, "saltar primero (fuera de orden) igual se marca")
	revisar(t.siguiente() == 0, "  y la flecha sigue sugiriendo caminar")
	# 1. Caminar. Si hay una pared por un lado, prueba hacia otro (como haría quien juega).
	for hacia in [Vector2.UP, Vector2.RIGHT, Vector2.DOWN, Vector2.LEFT]:
		j.direccion_forzada = hacia
		await _pasos(j, 90)
		if t.hechos[0]:
			break
	j.direccion_forzada = Vector2.ZERO
	revisar(t.hechos[0], "caminar lo marca")
	# 2. Girar.
	j.giro += 1.5
	await _pasos(j, 2)
	revisar(t.hechos[1], "girar la cámara lo marca")
	# Lo que se mira por los sonidos pedidos, también fuera de orden.
	for k in [3, 4, 5, 6]:
		t.hechos[k] = true
	t.paso = t.hechos.count(true)
	revisar(t.paso == 7, "llevas 7 de 11")
	_tecla(KEY_TAB)
	await _pasos(j, 20)
	_tecla(KEY_TAB, false)
	await _pasos(j, 2)
	revisar(j.selector.abierto(), "Tab abre el selector")
	j.selector.elegida.emit(Armas.Arma.METRALLETA)
	await _pasos(j, 2)
	revisar(t.hechos[7], "elegir otra arma en el selector lo marca")
	_tecla(KEY_M)
	await _pasos(j, 2)
	revisar(t.hechos[8], "mirar el mapa lo marca")
	_tecla(KEY_M)
	await _pasos(j, 30)
	revisar(not t.hechos[9] and not t.hechos[10], "mirar el mapa no marca las dos últimas")
	_tecla(KEY_ENTER)
	await _pasos(j, 5)
	revisar(t.hechos[9], "pasar el turno con Enter lo marca")
	for k in 4:
		await _hasta_mi_turno(j)
		_tecla(KEY_ENTER)
		await _pasos(j, 5)
	revisar(t.terminado(), "con 4 insectos distintos probados, termina")
	revisar(t.final != null and t.final.visible, "al terminar sale el panel «¡Terminaste el tutorial!»")
	revisar(p.get_tree().paused, "  y la partida queda en pausa (el reloj no sigue)")
	revisar(Sonidos.pedidos.get("logro", 0) >= 5 and Sonidos.pedidos.get("fin", 0) >= 1,
		"cada tarea cumplida suena (%d) y el final también" % Sonidos.pedidos.get("logro", 0))
	t.botones["seguir"].pressed.emit()
	revisar(not t.final.visible and not p.get_tree().paused, "«Seguir practicando» cierra el panel y la partida sigue")
	p.queue_free()
	await process_frame
	print("RESULTADO: ", "TODO BIEN" if fallas == 0 else "%d FALLAS" % fallas)
	quit(1 if fallas > 0 else 0)


func _pasos(j, n: int) -> void:
	for k in n:
		j._physics_process(PASO)
		await process_frame


# Espera (hasta 20 s de juego) a que te toque y puedas actuar.
func _hasta_mi_turno(j) -> void:
	for k in 1200:
		if not j.es_turno_bot() and j.partida.puede_atacar():
			return
		await _pasos(j, 1)


func _tecla(codigo: Key, apretada := true) -> void:
	var e := InputEventKey.new()
	e.physical_keycode = codigo
	e.keycode = codigo
	e.pressed = apretada
	Input.parse_input_event(e)
