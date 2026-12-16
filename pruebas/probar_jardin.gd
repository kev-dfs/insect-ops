extends SceneTree
## Pruebas del estilo jardín (jardin_vista.gd): las lomas siguen a los bloques, lo que no es tierra
## se dibuja con su forma, las explosiones rehacen solo lo suyo, los insectos se apoyan en la loma
## y el ajuste se guarda. El dibujo no cambia las reglas.

const Config = preload("res://scripts/config.gd")
const Mapa = preload("res://scripts/mapa.gd")
const JardinVista = preload("res://scripts/jardin_vista.gd")
const Insecto = preload("res://scripts/insecto.gd")
const InsectoVista = preload("res://scripts/insecto_vista.gd")
const Ajustes = preload("res://scripts/ajustes.gd")
const Juego = preload("res://scripts/juego.gd")
const Iconos = preload("res://scripts/iconos.gd")
const VidaMar = preload("res://scripts/vida_mar.gd")

var fallas := 0


func _initialize() -> void:
	_correr()


func revisar(condicion: bool, que: String) -> void:
	print(("  ok    " if condicion else "  FALLA ") + que)
	if not condicion:
		fallas += 1


func _mapa(estilo: int) -> Mapa:
	Config.ANCHO = 48
	Config.ESTILO_MAPA = estilo
	Config.TNT_ENTERRADA = false
	var m := Mapa.new()
	m.generar(21)
	return m


func _correr() -> void:
	await process_frame
	_lomas()
	_formas()
	_iconos()
	await _vida_mar()
	await _explosion()
	await _insecto_apoyado()
	await _ajuste()
	print("RESULTADO: ", "TODO BIEN" if fallas == 0 else "%d FALLAS" % fallas)
	quit(1 if fallas > 0 else 0)


# Los íconos son dibujos suaves (SVG): todos se dibujan, con color, y la bandera también.
func _iconos() -> void:
	print("Íconos suaves")
	var malos := []
	for nombre: String in Iconos.DIBUJOS:
		var img := Iconos.imagen(nombre, 48)
		var con_color := 0
		for y in range(0, 48, 3):
			for x in range(0, 48, 3):
				if img.get_pixel(x, y).a > 0.5:
					con_color += 1
		if img.get_width() != 48 or con_color < 12:
			malos.append(nombre)
	revisar(malos.is_empty(), "los %d íconos se dibujan (malos: %s)" % [Iconos.DIBUJOS.size(), malos])
	revisar(Iconos.grande("bazuca", 24).get_width() == 24 and Iconos.textura("mina").get_width() == Iconos.LADO,
		"  se piden a cualquier tamaño")
	var tela := Iconos.bandera(Color(0.2, 0.5, 0.9))
	revisar(tela.get_width() == 176 and tela.get_pixel(170, 4).b > 0.8 and tela.get_pixel(170, 4).r < 0.4,
		"  la tela de la bandera lleva el color del equipo")


# En el mar aparecen cosas de vez en cuando, y se van solas.
func _vida_mar() -> void:
	print("Vida en el mar")
	var m := _mapa(Mapa.Estilo.LLANURA)
	var vida := VidaMar.new(m)
	root.add_child(vida)
	for cual in ["pez", "hoja", "zapatero", "gotas", "pato"]:
		vida._algo(cual)
	revisar(vida.cuantos() >= 4, "aparecen el pez, la hoja, el zapatero y el pato (%d)" % vida.cuantos())
	var lejos := true
	for v: Dictionary in vida._vivos:
		var p: Vector3 = (v.nodo as Node3D).position
		if Vector2(p.x - Config.ANCHO / 2.0, p.z - Config.ANCHO / 2.0).length() < Config.ANCHO * 0.7:
			lejos = false
	revisar(lejos, "  todo en el agua de afuera, lejos de la isla")
	for k in 45 * 10:
		vida._process(0.1)
		vida._espera = 999.0
	revisar(vida.cuantos() == 0 and vida._luego.is_empty(), "  y al rato ya no queda nada")
	vida.free()


func _lomas() -> void:
	print("Lomas")
	var m := _mapa(Mapa.Estilo.COLINAS)
	var j := JardinVista.new(m)
	root.add_child(j)
	j.actualizar()
	revisar(m.trozos_sucios.is_empty() and j.trozos.size() == ceili(48 / 8.0) ** 2, "se dibujan todos los trozos")
	var peor := 0.0
	var bajo_roca := true
	for x in range(2, 46):
		for z in range(2, 46):
			var t := j.tierra_alto(x, z)
			if t > m.altura(x, z):
				bajo_roca = false
			if t > 0 and j.tierra_alto(x - 1, z) == t and j.tierra_alto(x + 1, z) == t \
					and j.tierra_alto(x, z - 1) == t and j.tierra_alto(x, z + 1) == t:
				peor = maxf(peor, absf(j.altura_suave(x + 0.5, z + 0.5) - t))
	revisar(bajo_roca, "la tierra de la loma nunca pasa lo alto de la columna")
	revisar(peor < 0.6, "en lo plano la loma queda pegada a los bloques (se aparta %.2f)" % peor)
	j.free()


func _formas() -> void:
	print("Lo que no es tierra, con su forma")
	var m := _mapa(Mapa.Estilo.PUEBLO)
	var j := JardinVista.new(m)
	root.add_child(j)
	j.actualizar()
	var formas := 0
	var tierra_alto_bien := true
	for x in 48:
		for z in 48:
			var t := j.tierra_alto(x, z)
			if t > 0 and not (m.tipo(Vector3i(x, t - 1, z)) in JardinVista.TIERRAS + [Mapa.PIEDRA]):
				tierra_alto_bien = false
			if m.altura(x, z) > t:
				formas += 1
	revisar(tierra_alto_bien, "la loma termina siempre en tierra, pasto, arena o la piedra del fondo")
	revisar(formas > 0, "en el pueblo hay columnas con casas encima de la loma (%d)" % formas)
	var dibujadas := 0
	for trozo: Node3D in j.trozos.values():
		for hijo in trozo.get_children():
			if hijo is MultiMeshInstance3D and (hijo as MultiMeshInstance3D).material_override is StandardMaterial3D:
				dibujadas += (hijo as MultiMeshInstance3D).multimesh.instance_count
	revisar(dibujadas > 0, "esas casas se dibujan bloque a bloque (%d bloques)" % dibujadas)
	j.free()


func _explosion() -> void:
	print("Explosiones")
	var m := _mapa(Mapa.Estilo.COLINAS)
	var j := JardinVista.new(m)
	root.add_child(j)
	j.actualizar()
	var x := 24
	var z := 24
	for k in range(4, 44):   # un lugar con tierra alta y nada encima, lejos del trozo (0, 0)
		if j.tierra_alto(k, k) >= 3 and m.altura(k, k) == j.tierra_alto(k, k) and k > 12:
			x = k
			z = k
			break
	var antes := j.tierra_alto(x, z)
	var trozo_lejos: Node3D = j.trozos[Vector2i(0, 0)]
	m.explotar(Vector3(x + 0.5, m.altura(x, z), z + 0.5), 3.0)
	var sucios := m.trozos_sucios.size()
	j.actualizar()
	await process_frame
	revisar(sucios <= 4, "una explosión ensucia pocos trozos (%d)" % sucios)
	revisar(j.tierra_alto(x, z) < antes, "la loma baja donde explotó (%d → %d, altura %d)" % [antes, j.tierra_alto(x, z), m.altura(x, z)])
	revisar(j.altura_suave(x + 0.5, z + 0.5) < antes, "y se ve el cráter")
	revisar(is_instance_valid(trozo_lejos), "los trozos lejanos no se rehacen")
	# Un túnel bajo tierra (como el de la hormiga): la loma sigue tapándolo.
	var tx := -1
	var tz := -1
	for k in range(44 * 44):
		var cx := 2 + k % 44
		var cz := 2 + k / 44
		if j.tierra_alto(cx, cz) >= 5 and not m.solido(Vector3i(cx, j.tierra_alto(cx, cz), cz)):
			tx = cx
			tz = cz
			break
	if tx < 0:
		var mx := 0
		for k in range(44 * 44):
			mx = maxi(mx, j.tierra_alto(2 + k % 44, 2 + k / 44))
		revisar(false, "hay un cerro para cavar un túnel (la más alta: %d)" % mx)
	else:
		var alto := j.tierra_alto(tx, tz)
		for dy in [3, 4]:
			m.poner(Vector3i(tx, alto - dy, tz), Mapa.AIRE)
			m._ensuciar(Vector3i(tx, alto - dy, tz))
		j.actualizar()
		revisar(j.tierra_alto(tx, tz) == alto, "un túnel bajo tierra no corta la loma (%d → %d)" % [alto, j.tierra_alto(tx, tz)])
		var adentro := Vector3(tx + 0.5, alto - 4, tz + 0.5)
		var encima := Vector3(tx + 0.5, alto, tz + 0.5)
		j.marcar_insectos([encima, adentro])
		var abiertos: PackedVector3Array = j._material_suelo.get_shader_parameter("tapados")
		revisar(abiertos[0] == adentro and abiertos[1].y < -100,
			"la loma se abre solo donde hay un insecto tapado (en el túnel), no sobre el que camina arriba")
	j.free()


func _insecto_apoyado() -> void:
	print("Insectos sobre la loma")
	var m := _mapa(Mapa.Estilo.COLINAS)
	var j := JardinVista.new(m)
	root.add_child(j)
	j.actualizar()
	# Un lugar en pendiente: tierra a un lado más alta que al otro.
	var lugar := Vector2i(-1, -1)
	for x in range(3, 45):
		for z in range(3, 45):
			var t := j.tierra_alto(x, z)
			if t > 1 and m.altura(x, z) == t and j.tierra_alto(x + 1, z) == t + 1:
				lugar = Vector2i(x, z)
	revisar(lugar.x >= 0, "hay una pendiente para probar")
	var i := Insecto.new(Config.Tipo.HORMIGA, 0, Vector3(lugar.x + 0.8, m.altura(lugar.x, lugar.y) + 0.001, lugar.y + 0.5))
	i.en_suelo = true
	var antes := i.pos
	var v := InsectoVista.new(i)
	v.jardin = j
	root.add_child(v)
	for k in 60:
		v.actualizar(1.0 / 60.0, false)
	revisar(i.pos == antes, "el dibujo no mueve al insecto de las reglas")
	revisar(absf(v.position.y - j.altura_suave(i.pos.x, i.pos.z)) < 0.05, "el dibujo queda tocando la loma")
	revisar(v.basis.y.angle_to(Vector3.UP) > 0.02, "y se inclina con la pendiente")
	revisar(j.desnivel(Vector3(i.pos.x, i.pos.y + 3.0, i.pos.z)) == 0.0, "en el aire, sobre la loma, no se corre")
	# Apoyado en el borde de la columna de al lado (más alta) con el centro sobre la baja: no flota.
	var borde := Vector3(lugar.x + 0.9, j.tierra_alto(lugar.x + 1, lugar.y) + 0.001, lugar.y + 0.5)
	var dibujo := borde.y + j.desnivel(borde)
	revisar(dibujo <= maxf(borde.y, j.altura_suave(borde.x, borde.z)) + 0.01,
		"apoyado en el borde de un bloque no flota (dibujo a %.2f, patas a %.2f)" % [dibujo, borde.y])
	v.free()
	j.free()


func _ajuste() -> void:
	print("Ajuste de estilo")
	var antes := Ajustes.jardin()
	Ajustes.cambiar_estilo("clasico", false)
	var juego := Juego.new()
	juego.equipos_bot = [false, false]
	juego.niveles_bot = [1, 1]
	juego.presentacion = false
	root.add_child(juego)
	juego.set_process(false)
	juego.set_physics_process(false)
	revisar(juego.jardin == null, "en clásico la partida dibuja bloques")
	juego.queue_free()
	await process_frame
	Ajustes.cambiar_estilo("jardin", false)
	juego = Juego.new()
	juego.equipos_bot = [false, false]
	juego.niveles_bot = [1, 1]
	juego.presentacion = false
	root.add_child(juego)
	juego.set_process(false)
	juego.set_physics_process(false)
	revisar(juego.jardin != null and juego.vistas.all(func(v: InsectoVista) -> bool: return v.jardin == juego.jardin),
		"en jardín la partida usa el jardín y los insectos se apoyan en él")
	revisar(InsectoVista.redondo, "y los insectos son redondeados")
	juego.queue_free()
	await process_frame
	Ajustes.cambiar_estilo("jardin" if antes else "clasico", false)
