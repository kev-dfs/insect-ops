extends SceneTree
## Pruebas de lo que pasa entre turnos y al final (de "mas-pruebas"):
## - avisos de veneno, pegado y encandilado al empezar el turno;
## - la línea del historial por caída;
## - fin de partida y "jugar otra vez".

const Config = preload("res://scripts/config.gd")
const Juego = preload("res://scripts/juego.gd")
const Insecto = preload("res://scripts/insecto.gd")
const Partida = preload("res://scripts/partida.gd")
const Mapa = preload("res://scripts/mapa.gd")
const Registro = preload("res://scripts/registro.gd")
const AvisosNuevos = preload("res://scripts/avisos_nuevos.gd")

const PASO := 1.0 / 60.0

var fallas := 0


func _initialize() -> void:
	_correr()


func revisar(condicion: bool, que: String) -> void:
	print(("  ok    " if condicion else "  FALLA ") + que)
	if not condicion:
		fallas += 1


func _juego() -> Juego:
	Config.ANCHO = 48
	Config.POR_EQUIPO = 2
	var juego := Juego.new()
	juego.equipos_bot = [false, false]
	juego.niveles_bot = [1, 1]
	juego.tipos_elegidos = [2, 1, 3, 5]
	juego.presentacion = false
	root.add_child(juego)
	juego.set_process(false)
	juego.set_physics_process(false)
	return juego


func _textos(j: Juego) -> String:
	return "\n".join(j.registro.lineas.map(func(l: Dictionary) -> String: return l.texto))


func _correr() -> void:
	await process_frame
	await _efectos_al_empezar()
	await _caida()
	await _fin_y_otra_vez()
	await _muerte_subita()
	await _secretos_de_luz()
	await _golpes_que_se_sienten()
	await _pantalla_quieta()
	await _mouse_fuera()
	print("RESULTADO: ", "TODO BIEN" if fallas == 0 else "%d FALLAS" % fallas)
	quit(1 if fallas > 0 else 0)


func _efectos_al_empezar() -> void:
	print("Veneno, pegado y encandilado al empezar el turno")
	var j := _juego()
	await process_frame
	var otro := (j.partida.activo + 1) % j.insectos.size()   # uno que no esté jugando ahora
	var i: Insecto = j.insectos[otro]
	i.veneno = 2
	i.pegado = true
	i.encandilado = true
	var vida := i.vida
	j.partida._tomar(otro)
	AvisosNuevos.al_empezar_turno(j)
	revisar(i.vida == vida - Config.VENENO_DANO and i.veneno == 1, "el veneno quita %d y descuenta un turno" % Config.VENENO_DANO)
	revisar(j.partida.tiempo < Config.TURNO_SEGUNDOS, "encandilado: el turno dura menos (%.0f s)" % j.partida.tiempo)
	var textos := _textos(j)
	revisar(textos.contains("por el veneno") and textos.contains("encandilado") and textos.contains("pegado"),
		"los tres quedan en el historial")
	revisar(j._aviso.text.contains("pegado"), "y se avisa en pantalla (el último: pegado)")
	j.partida._tomar((otro + 1) % j.insectos.size())
	revisar(not i.pegado and not i.encandilado, "al terminar su turno se le pasan el pegado y el encandilado")
	j.queue_free()
	await process_frame


func _caida() -> void:
	print("Caída")
	var j := _juego()
	await process_frame
	var i: Insecto = j.partida.actual()
	for x in range(1, 47):
		for z in range(1, 47):
			for y in range(1, Config.ALTO):
				j.mapa.poner(Vector3i(x, y, z), Mapa.AIRE)
			j.mapa.poner(Vector3i(x, 0, z), Mapa.PIEDRA)
	for o: Insecto in j.insectos:   # todos en el suelo, lejos
		o.pos = Vector3(5.5 + o.equipo * 3.0, 1.001, 5.5 + j.insectos.find(o) * 2.0)
	i.pos = Vector3(20.5, 9.0, 20.5)
	i.vel = Vector3.ZERO
	i.en_suelo = false
	i._altura_salida = i.pos.y   # cae desde aquí (como al salir de una orilla)
	var vida := i.vida
	for k in 240:
		j.paso(PASO, {})
		if i.en_suelo:
			break
	revisar(i.vida < vida and _textos(j).contains("al caer"), "caer 8 bloques quita vida y queda en el historial (%d)" % (vida - i.vida))
	j.queue_free()
	await process_frame


func _fin_y_otra_vez() -> void:
	print("Fin de partida y jugar otra vez")
	var j := _juego()
	await process_frame
	for i: Insecto in j.insectos:
		if i.equipo == 1:
			i.vida = 0
			i.vivo = false
	for k in 600:
		j.paso(PASO, {})
		if j.partida.fase == Partida.Fase.FIN:
			break
	revisar(j.partida.fase == Partida.Fase.FIN and j.partida.resultado == 0, "sin insectos del rival, gana el otro")
	revisar(j.registro.lineas.back().texto.begins_with("Gana"), "y el historial termina con quién ganó")
	j._jugar_otra_vez()
	await process_frame
	revisar(j.partida.fase != Partida.Fase.FIN and j.insectos.all(func(i: Insecto) -> bool: return i.vivo),
		"«jugar otra vez» arma una partida nueva con todos vivos")
	revisar(j.insectos.size() == 4, "con los mismos 4 insectos")
	j.queue_free()
	await process_frame


func _muerte_subita() -> void:
	print("Cómo termina: agua o muerte súbita")
	var agua := Config.AGUA_DESDE
	for final in ["subita", "agua"]:
		Config.SUBITA_DESDE = 2.0 if final == "subita" else 0.0
		Config.AGUA_DESDE = 2.0 if final == "agua" else 0.0
		var j := _juego()
		await process_frame
		j.insectos[0].vida = 0
		j.insectos[0].vivo = false   # uno ya fuera: sigue fuera
		var k := 0
		var turnos := 0
		while turnos < 3 and k < 60 * 120:
			var antes: int = j.partida.activo
			j.paso(PASO, {})
			if j.partida.activo != antes:
				turnos += 1
			if j.partida.fase == Partida.Fase.APUNTAR and j.reloj_partida > 2.5:
				j.partida.pasar()
			k += 1
		var vivos: Array = j.insectos.filter(func(i: Insecto) -> bool: return i.vivo)
		if final == "subita":
			revisar(vivos.all(func(i: Insecto) -> bool: return i.vida <= Config.SUBITA_VIDA) and not j.insectos[0].vivo,
				"muerte súbita: a su hora todos los vivos quedan con %d de vida" % Config.SUBITA_VIDA)
			revisar(j.mapa.nivel_agua == 0, "y el agua no sube")
			revisar(_textos(j).contains("Muerte súbita") and j._texto_agua() == "¡Muerte súbita!",
				"queda en el historial y en el marcador")
		else:
			revisar(j.mapa.nivel_agua > 0 and vivos.all(func(i: Insecto) -> bool: return i.vida > Config.SUBITA_VIDA),
				"con el agua: sube y nadie pierde vida por eso")
		j.queue_free()
		await process_frame
	Config.AGUA_DESDE = agua
	Config.SUBITA_DESDE = 0.0


func _mouse_fuera() -> void:
	print("Ventana: salir del juego no deja un disparo cargado")
	var j := _juego()
	await process_frame
	j.carga = 0.5
	j._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	revisar(j.carga < 0.0, "al salir de la ventana se cancela la carga")
	j._refrescar_pantalla(0.0)
	revisar(j._mouse_suelto.visible, "y avisa que el mouse está fuera (el clic para volver no dispara)")
	j.queue_free()
	await process_frame


func _golpes_que_se_sienten() -> void:
	print("Golpes que se sienten (solo se ve: no cambia la partida)")
	var j := _juego()
	await process_frame
	var escala := Engine.time_scale
	j.congelar(0.1)
	revisar(j._pausa_golpe > 0.0, "un golpe congela un instante jugando en este PC")
	j._mostrar_dano(j.insectos[0], 50)
	revisar(j._temblor > 0.5, "un golpe fuerte hace temblar la cámara")
	j.camara_lenta(0.5)
	revisar(is_equal_approx(Engine.time_scale, escala * 0.35), "una baja pone cámara lenta")
	j._sentir_golpes(1.0)
	revisar(is_equal_approx(Engine.time_scale, escala), "la cámara lenta termina sola y vuelve a la velocidad de antes")
	j._pausa_golpe = 0.0
	j.red = Node.new()
	j.congelar(0.1)
	j.camara_lenta(0.5)
	revisar(j._pausa_golpe == 0.0 and Engine.time_scale == escala, "en línea no se congela ni va lento")
	j.red.free()
	j.red = null
	j.queue_free()
	await process_frame
	revisar(Engine.time_scale == escala, "al cerrar la partida la velocidad queda normal")


func _secretos_de_luz() -> void:
	print("Luciérnaga: lo que marca lo ve solo su dueño")
	var j := _juego()
	await process_frame
	j.equipos_bot = [false, true]
	revisar(j.equipos_que_ven() == [0], "persona contra bot: solo se ve lo de la persona, nunca lo del bot")
	j.equipos_bot = [false, false]
	var turno: int = j.partida.actual().equipo
	revisar(j.equipos_que_ven() == [turno], "dos personas en el mismo PC: solo lo del equipo del turno")
	j.equipos_bot = [true, true]
	revisar(j.equipos_que_ven().is_empty(), "solo bots: no se ve nada")
	j.queue_free()
	await process_frame


func _pantalla_quieta() -> void:
	print("Pantalla: se rearma solo si algo cambia")
	var j := _juego()
	await process_frame
	j.partida.fase = Partida.Fase.APUNTAR
	j._refrescar_pantalla(0.016)
	var armas_antes: int = j.selector.rearmados
	var marcador_antes: int = j._marcador.dibujos
	for k in 60:
		j._refrescar_pantalla(0.016)
	revisar(j.selector.rearmados == armas_antes and j._marcador.dibujos == marcador_antes,
		"60 cuadros sin cambios: la barra de armas y el marcador no se rearman")
	j.insectos[1].herir(10)
	j._refrescar_pantalla(0.016)
	revisar(j._marcador.dibujos == marcador_antes + 1, "un insecto pierde vida: el marcador se dibuja de nuevo")
	j._elegir_arma(3)
	j._refrescar_pantalla(0.016)
	revisar(j.selector.rearmados == armas_antes + 1, "cambias de arma: la barra se rearma")
	j.queue_free()
	await process_frame
