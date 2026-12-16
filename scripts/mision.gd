extends CanvasLayer
## Una misión del modo historia en curso. Se cuelga de la partida (como el tutorial) y:
## - prepara lo propio de la misión: vida de cada bando, mudas, bloques que proteger o romper,
##   la meta, minas, jefes;
## - muestra el objetivo bajo el reloj y lo va contando;
## - hace pasar lo que la misión trae por turno (refuerzos, fuego);
## - decide si se ganó o se perdió (y le pide a la partida que termine);
## - cuenta las estrellas, guarda el progreso y muestra los diálogos y el resultado.

signal pedir_partida(opciones: Dictionary)   # reintentar o pasar a la siguiente misión
signal volver                                # a la pantalla de la historia

const Config = preload("res://scripts/config.gd")
const Mapa = preload("res://scripts/mapa.gd")
const Partida = preload("res://scripts/partida.gd")
const Insecto = preload("res://scripts/insecto.gd")
const InsectoVista = preload("res://scripts/insecto_vista.gd")
const Armas = preload("res://scripts/armas.gd")
const Estilo = preload("res://scripts/estilo.gd")
const Sonidos = preload("res://scripts/sonidos.gd")
const Misiones = preload("res://scripts/misiones.gd")
const Historia = preload("res://scripts/historia.gd")
const Dialogo = preload("res://scripts/dialogo.gd")

const TUYO := 0
const COLONIA := 1
const EN_LA_META := 1.8        # bloques: a esta distancia (en el suelo) ya llegaste
const COLOR_META := Color(0.35, 0.95, 1.0)

var juego: Node
var id := ""
var datos := {}                 # la misión, de misiones.gd
var turnos := 0                 # turnos tuyos que han empezado
var ahogados := 0               # rivales que cayeron al agua
var bloques: Array[Vector3i] = []   # los que hay que proteger o romper (hormiguero, depósitos, jaula)
var meta := Vector3.INF         # adonde hay que llegar (llegar y rescatar)
var jefe: Insecto               # el rival que hay que vencer en las misiones de jefe
var refuerzos := 0              # insectos que han llegado a mitad de partida
var ganada := false
var motivo := ""                # por qué se perdió
var estrellas: Array[bool] = [] # una por estrella: ganar y los dos desafíos
var botones := {}
var terminada := false          # ya se decidió el resultado
var _activo := -1
var _dialogo: Dialogo
var _despues_visto := false
var _cuadro: Control
var _detalle_cuadro := VBoxContainer.new()
var _reloj_detalle := 0.0       # segundos que quedan mostrando el detalle tras un avance
var _progreso_antes := ""
var _titulo_panel := Label.new()
var _estrellas_panel := Label.new()
var _detalle := VBoxContainer.new()
var _objetivo := Label.new()
var _desafios: Array[Label] = []
var _panel: Control
var _marcas: Array[MeshInstance3D] = []   # una por bloque de `bloques`
var _decorado: Array[Node3D] = []         # meta, insecto atrapado, rótulos
var _atrapado: Node3D                     # el insecto que hay que rescatar (solo se ve)
var _poste: Node3D                        # el poste celeste de la meta
var _anillo: Node3D                       # y su anillo en el suelo
var _azar := RandomNumberGenerator.new()


func _init(el_juego: Node, la_mision: String) -> void:
	juego = el_juego
	id = la_mision
	datos = Misiones.mision(id)
	name = "Mision"
	layer = 5
	_azar.seed = datos.semilla


func _ready() -> void:
	juego.mision = self
	# En la historia nadie sortea quién parte, y los avisos van bajo el objetivo y sus estrellas.
	juego._reloj_aviso = 0.0
	juego._aviso.offset_top = 205
	_preparar_equipos()
	if datos.has("rivales_orilla"):
		_rivales_a_la_orilla(datos.rivales_orilla)
	if datos.has("jefe"):
		_preparar_jefe(datos.jefe)
	_preparar_objetivo(datos.objetivo)
	for e: Dictionary in datos.get("eventos", []):
		if e.get("turno", 0) == 0:
			_evento(e)
	_crear_cuadro()
	_crear_panel()
	_refrescar_cuadro()
	# Un momento para que la cámara llegue a tu insecto antes de que empiece a hablar.
	await get_tree().create_timer(0.6).timeout
	if juego.partida.fase != Partida.Fase.FIN:
		hablar(datos.get("antes", []))


## Muestra un diálogo (la partida queda en pausa mientras se lee).
func hablar(lineas: Array, al_terminar := Callable()) -> void:
	if lineas.is_empty():
		if al_terminar.is_valid():
			al_terminar.call()
		return
	if _dialogo != null:
		_dialogo.cerrar()
	_dialogo = Dialogo.new(lineas)
	_dialogo.titulo = "Misión %s · %s" % [id, datos.titulo]
	_dialogo.habla.connect(_mirar_al_que_habla)
	if al_terminar.is_valid():
		_dialogo.terminado.connect(al_terminar)
	add_child(_dialogo)
	# La partida queda en pausa: se ordena la pantalla ya, para que al hablar se vea solo el diálogo.
	if is_inside_tree() and juego.partida != null:
		_refrescar_cuadro()
		juego._refrescar_pantalla(0.0)


# La cámara apunta al insecto que habla (si está en la partida), así se sabe quién es.
# La partida está en pausa: se pone la cámara de una vez; al cerrar, vuelve sola al del turno.
func _mirar_al_que_habla(quien: String) -> void:
	if juego.partida == null or not juego.is_inside_tree():
		return
	var quien_es: Insecto = null
	var tipo := Config.NOMBRES.find(quien)
	if tipo >= 0:
		for i: Insecto in tuyos():
			if i.tipo == tipo and i.vivo:
				quien_es = i
				break
	elif quien in ["colonia", "reina", "langosta"]:
		quien_es = jefe if jefe != null and jefe.vivo else null
		if quien_es == null and not rivales().is_empty():
			quien_es = rivales()[0]
	if quien_es == null:
		return   # la Cigarra narra: la cámara se queda donde está
	var punto := quien_es.pos + Vector3.UP * 0.6
	var atras: Vector3 = juego.camara.global_position - punto
	atras.y = 0.0
	atras = atras.normalized() if atras.length() > 0.1 else Vector3.BACK
	var desde: Vector3 = punto + atras * 4.0 + Vector3.UP * 2.0
	juego.camara.global_position = juego.vista_libre(punto, desde)
	juego.camara.look_at(punto)


func hablando() -> bool:
	return _dialogo != null and is_instance_valid(_dialogo) and _dialogo.is_inside_tree()


func tuyos() -> Array:
	return juego.insectos.filter(func(i) -> bool: return i.equipo == TUYO)


func rivales() -> Array:
	return juego.insectos.filter(func(i) -> bool: return i.equipo == COLONIA)


# --- Preparación ---

# Vida de los rivales (% de la normal) y de los tuyos (con las mudas que les diste).
func _preparar_equipos() -> void:
	var porcentaje: int = datos.get("vida_rivales", 100)
	var progreso := Historia.cargar()
	for i in juego.insectos:
		if i.equipo == COLONIA:
			i.vida = maxi(1, roundi(i.vida * porcentaje / 100.0))
		else:
			i.vida += Historia.vida_extra(progreso, i.tipo)
	juego._marcador.preparar(juego.insectos, juego.equipos_bot, juego.parte)   # las barras, con la vida nueva como máximo


# Los rivales parten cerca del agua (para las misiones de botarlos al mar), separados entre sí
# y lejos de tus insectos.
func _rivales_a_la_orilla(distancia: int) -> void:
	var mapa: Mapa = juego.mapa
	var orilla := Insecto.distancia_al_agua(mapa)
	var puestos: Array[Vector2] = []
	var lugares: Array[Vector2i] = []
	for x in range(2, Config.ANCHO - 2):
		for z in range(2, Config.ANCHO - 2):
			if orilla[x + z * Config.ANCHO] == distancia and _seca(x, z):
				lugares.append(Vector2i(x, z))
	_barajar(lugares)
	for i in rivales():
		for c: Vector2i in lugares:
			var p := Vector2(c.x + 0.5, c.y + 0.5)
			if puestos.any(func(q: Vector2) -> bool: return q.distance_to(p) < 8.0) \
					or tuyos().any(func(t) -> bool: return Vector2(t.pos.x, t.pos.z).distance_to(p) < 8.0):
				continue
			puestos.append(p)
			_mover(i, c)
			break


# El jefe es el primer rival: más vida, más grande y su nombre encima.
func _preparar_jefe(d: Dictionary) -> void:
	jefe = rivales()[0]
	jefe.vida = d.vida
	var k: int = juego.insectos.find(jefe)
	juego._marcador.preparar(juego.insectos, juego.equipos_bot, juego.parte)
	var vista: Node3D = juego.vistas[k]
	vista.scale = Vector3.ONE * d.get("escala", 1.5)
	var rotulo := _rotulo(d.nombre.to_upper(), Color(1.0, 0.55, 0.3))
	rotulo.font_size = 72
	rotulo.position = Vector3(0, 1.9, 0)   # dentro de la vista agrandada: sube con ella
	vista.add_child(rotulo)
	if d.get("casa_metal", false):
		_casa_de_metal()


# La Reina se esconde en una casa de metal de 3 × 3 en la otra punta de la isla.
func _casa_de_metal() -> void:
	var c := _buscar_lugar("lejos", 3, 4.0)
	if c.x < 0:
		return
	var mapa: Mapa = juego.mapa
	var h := mapa.altura(c.x, c.y)
	_mover(jefe, c + Vector2i(1, 1))
	for dx in 3:
		for dz in 3:
			var borde := dx != 1 or dz != 1
			for dy in 3:
				if borde or dy == 2:
					mapa.poner(Vector3i(c.x + dx, h + dy, c.y + dz), Mapa.METAL)


func _preparar_objetivo(o: Dictionary) -> void:
	var mapa: Mapa = juego.mapa
	match o.tipo:
		"proteger":
			# Un búnker de 5 × 5 con techo y una puerta hacia tus insectos: se puede entrar a esconderse.
			# Si no hay un plano tan grande, un bloque macizo de 3 × 3 × 2 como antes.
			var material: int = o.get("material", Mapa.TIERRA)
			var c := _buscar_lugar("cerca_tuyos", 5, 3.0, 0, false)
			var lado := 5
			if c.x >= 0:
				_bunker(c, material)
			else:
				c = _buscar_lugar("cerca_tuyos", 3, 3.0)
				lado = 3
				if c.x >= 0:
					_construir(c, 3, 2, material)
			if c.x >= 0:
				_marcar(o.get("nombre", "hormiguero").to_upper(), Estilo.AMARILLO,
					Vector3(c.x + lado / 2.0, mapa.altura(c.x, c.y) + 3.4, c.y + lado / 2.0))
				juego.bot.estructura = bloques.duplicate()   # los bots también van por el hormiguero
		"destruir":
			var cuantos: int = o.get("cuantos", 3)
			for k in cuantos:
				var c := _buscar_lugar("cerca_rivales", 1, 2.5, k)
				if c.x < 0:
					continue
				_construir(c, 1, 2, o.get("material", Mapa.MADERA))
				var r := _rotulo("DEPÓSITO", Color(1.0, 0.45, 0.35))
				r.position = Vector3(c.x + 0.5, mapa.altura(c.x, c.y) + 1.6, c.y + 0.5)
				juego.add_child(r)
				_decorado.append(r)
		"llegar":
			# La meta va en un pedazo plano de 3 × 3: así todo el anillo queda a la misma altura.
			# Si se puede, tierra adentro: en la orilla un bazucazo te tiraba al agua desde la meta.
			var c := _buscar_lugar(o.get("lugar", "lejos"), 3, 4.0, 0, false, 2)
			if c.x < 0:
				c = _buscar_lugar(o.get("lugar", "lejos"), 3, 4.0, 0, false)
			if c.x >= 0:
				meta = Vector3(c.x + 1.5, mapa.altura(c.x + 1, c.y + 1), c.y + 1.5)
			else:   # sin un plano tan grande, en una sola columna
				c = _buscar_lugar(o.get("lugar", "lejos"), 1, 4.0)
				if c.x >= 0:
					meta = Vector3(c.x + 0.5, mapa.altura(c.x, c.y), c.y + 0.5)
			if meta != Vector3.INF:
				_poner_meta("META")
		"rescatar":
			var jaula: bool = o.get("jaula", false)
			var c := _lugar_de_meta(o.get("lugar", "lejos"), 3 if jaula else 1)
			if c.x < 0:
				return
			var h := mapa.altura(c.x, c.y)
			if jaula:   # una jaula de hielo de 3 × 3 × 3, hueca, con el insecto adentro
				for dx in 3:
					for dz in 3:
						for dy in 3:
							if dx != 1 or dz != 1 or dy == 2:
								var celda := Vector3i(c.x + dx, h + dy, c.y + dz)
								mapa.poner(celda, Mapa.HIELO)
								bloques.append(celda)
				_marcar_bloques(COLOR_META)
				c += Vector2i(1, 1)
			meta = Vector3(c.x + 0.5, h, c.y + 0.5)
			_atrapado = InsectoVista.new(Insecto.new(o.insecto, TUYO, meta))
			_atrapado.position = meta
			if juego.jardin != null:
				_atrapado.position.y += juego.jardin.desnivel(meta)
			juego.add_child(_atrapado)
			_decorado.append(_atrapado)
			_marcar("¡AUXILIO!", COLOR_META, meta + Vector3(0, 4.0 if jaula else 2.2, 0))
			if not jaula:
				_poner_meta("")


# --- Lugares en la isla ---

func _seca(x: int, z: int) -> bool:
	var mapa: Mapa = juego.mapa
	return x >= 1 and z >= 1 and x < Config.ANCHO - 1 and z < Config.ANCHO - 1 \
		and not mapa.inundada(x, z) and mapa.altura(x, z) > mapa.superficie() + 1


func _barajar(lista: Array) -> void:
	for k in range(lista.size() - 1, 0, -1):   # en un orden al azar, pero siempre el mismo
		var otro := _azar.randi_range(0, k)
		var aux = lista[k]
		lista[k] = lista[otro]
		lista[otro] = aux


func _centro(lista: Array) -> Vector2:
	var c := Vector2.ZERO
	for i in lista:
		c += Vector2(i.pos.x, i.pos.z)
	return c / maxf(lista.size(), 1.0)


## Un cuadrado de `tam` × `tam` columnas parejas y secas, a más de `lejos` bloques de todo insecto.
## regla: "cerca_tuyos", "cerca_rivales" (de su rival número `cual`), "lejos" (de tus insectos),
## "cima" (lo más alto) o "bajo" (lo más bajo, lejos de ti).
## Con `margen`, también tiene que haber tierra seca a esa distancia alrededor (lejos de la orilla).
func _buscar_lugar(regla: String, tam: int, lejos: float, cual := 0, avisar := true, margen := 0) -> Vector2i:
	var mapa: Mapa = juego.mapa
	var mios := _centro(tuyos())
	var otros: Array = rivales()
	var suyo := Vector2(otros[cual % otros.size()].pos.x, otros[cual % otros.size()].pos.z) if not otros.is_empty() else mios
	var mejor := Vector2i(-1, -1)
	var mejor_nota := INF
	for x in range(2, Config.ANCHO - 2 - tam):
		for z in range(2, Config.ANCHO - 2 - tam):
			var h := mapa.altura(x, z)
			var pareja := true
			for dx in tam:
				for dz in tam:
					if mapa.altura(x + dx, z + dz) != h or not _seca(x + dx, z + dz):
						pareja = false
			if not pareja:
				continue
			if margen > 0 and not _rodeado_de_tierra(x, z, tam, margen):
				continue
			var p := Vector2(x + tam / 2.0, z + tam / 2.0)
			if juego.insectos.any(func(i) -> bool: return Vector2(i.pos.x, i.pos.z).distance_to(p) < lejos + tam / 2.0):
				continue
			if bloques.any(func(b: Vector3i) -> bool: return Vector2(b.x + 0.5, b.z + 0.5).distance_to(p) < 3.0):
				continue
			# La cima es de un cerro de tierra, no una torre de piedra que nadie puede subir.
			if regla == "cima" and mapa.tipo(Vector3i(x, h - 1, z)) == Mapa.PIEDRA:
				continue
			var nota := 0.0
			match regla:
				"cerca_tuyos": nota = p.distance_to(mios)
				"cerca_rivales": nota = p.distance_to(suyo)
				"lejos": nota = -p.distance_to(mios)
				"cima": nota = -h * 100.0 + p.distance_to(mios) * 0.01
				"bajo":
					if p.distance_to(mios) < 15.0:
						continue
					nota = h * 100.0 - p.distance_to(mios) * 0.01
			if nota < mejor_nota:
				mejor_nota = nota
				mejor = Vector2i(x, z)
	if mejor.x < 0 and avisar:
		push_warning("Misión %s: no hubo lugar para «%s»" % [id, regla])
	return mejor


func _rodeado_de_tierra(x: int, z: int, tam: int, margen: int) -> bool:
	for dx in range(-margen, tam + margen):
		for dz in range(-margen, tam + margen):
			if not juego.mapa.dentro(Vector3i(x + dx, 0, z + dz)) or juego.mapa.altura(x + dx, z + dz) <= juego.mapa.superficie():
				return false
	return true


# Para la meta y el insecto atrapado: primero lejos de tus insectos y de la orilla; si no hay, más cerca.
func _lugar_de_meta(regla: String, tam: int) -> Vector2i:
	for intento: Array in [[14.0, 2], [4.0, 2], [4.0, 0]]:
		var c := _buscar_lugar(regla, tam, intento[0], 0, false, intento[1])
		if c.x >= 0:
			return c
	return _buscar_lugar(regla, tam, 4.0)


func _mover(i: Insecto, c: Vector2i) -> void:
	i.pos = Vector3(c.x + 0.5, juego.mapa.altura(c.x, c.y) + 0.001, c.y + 0.5)
	i.vel = Vector3.ZERO


# Paredes de 2 de alto, techo y una puerta de 1 × 2 en el lado que mira a tus insectos.
func _bunker(esquina: Vector2i, material: int) -> void:
	var mapa: Mapa = juego.mapa
	var h := mapa.altura(esquina.x, esquina.y)
	var hacia := _centro(tuyos()) - Vector2(esquina.x + 2.5, esquina.y + 2.5)
	var puerta := Vector2i(2, 4 if hacia.y > 0 else 0) if absf(hacia.y) >= absf(hacia.x) \
		else Vector2i(4 if hacia.x > 0 else 0, 2)
	for dx in 5:
		for dz in 5:
			var borde := dx == 0 or dz == 0 or dx == 4 or dz == 4
			for dy in 3:
				if dy == 2 or (borde and Vector2i(dx, dz) != puerta):
					var celda := Vector3i(esquina.x + dx, h + dy, esquina.y + dz)
					mapa.poner(celda, material)
					bloques.append(celda)
	# Sin la capa amarilla encima de cada bloque (se veía como un bloque de mantequilla): lo marca
	# solo el letrero de arriba.


func _construir(esquina: Vector2i, tam: int, alto: int, material: int) -> void:
	var mapa: Mapa = juego.mapa
	var desde := bloques.size()
	for dx in tam:
		for dz in tam:
			var h := mapa.altura(esquina.x + dx, esquina.y + dz)
			for dy in alto:
				var celda := Vector3i(esquina.x + dx, h + dy, esquina.y + dz)
				mapa.poner(celda, material)
				bloques.append(celda)
	_marcar_bloques(Estilo.AMARILLO if datos.objetivo.tipo == "proteger" else Color(1.0, 0.45, 0.35), desde)


func _marcar_bloques(color: Color, desde := 0) -> void:
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.albedo_color = Color(color, 0.28)
	var caja := BoxMesh.new()
	caja.size = Vector3.ONE * 1.06
	caja.material = material
	for k in range(desde, bloques.size()):
		var m := MeshInstance3D.new()
		m.mesh = caja
		m.position = Vector3(bloques[k]) + Vector3.ONE * 0.5
		juego.add_child(m)
		_marcas.append(m)


func _marcar(texto: String, color: Color, donde: Vector3) -> void:
	var r := _rotulo(texto, color)
	r.position = donde
	juego.add_child(r)
	_decorado.append(r)


func _rotulo(texto: String, color: Color) -> Label3D:
	var r := Label3D.new()
	r.text = texto
	r.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	r.no_depth_test = true
	r.font_size = 48
	r.outline_size = 10
	r.modulate = color
	return r


# Un poste alto con un rótulo, para verlo desde lejos.
func _poner_meta(texto: String) -> void:
	var poste := MeshInstance3D.new()
	var malla := CylinderMesh.new()
	malla.top_radius = 0.08
	malla.bottom_radius = 0.08
	malla.height = 4.0
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = COLOR_META
	malla.material = material
	poste.mesh = malla
	poste.position = meta + Vector3(0, 2.0, 0)
	juego.add_child(poste)
	_poste = poste
	_decorado.append(poste)
	var anillo := MeshInstance3D.new()
	var disco := CylinderMesh.new()
	disco.top_radius = EN_LA_META
	disco.bottom_radius = EN_LA_META
	disco.height = 0.05
	var transparente := material.duplicate()
	transparente.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	transparente.albedo_color = Color(COLOR_META, 0.25)
	disco.material = transparente
	anillo.mesh = disco
	anillo.position = meta + Vector3(0, 0.05, 0)
	juego.add_child(anillo)
	_anillo = anillo
	_decorado.append(anillo)
	if texto != "":
		_marcar(texto, COLOR_META, meta + Vector3(0, 4.6, 0))


func en_pie() -> int:
	return bloques.filter(func(c: Vector3i) -> bool: return juego.mapa.solido(c)).size()


func en_la_meta() -> int:
	if meta == Vector3.INF:
		return 0
	return tuyos().filter(func(i) -> bool: return llego(i)).size()


func llego(i: Insecto) -> bool:
	# Hay que estar arriba, en el anillo: al pie del cerro no cuenta.
	return i.vivo and Vector2(i.pos.x - meta.x, i.pos.z - meta.z).length() <= EN_LA_META \
		and absf(i.pos.y - meta.y) <= 1.2   # un escalón de diferencia vale; dos (al pie del cerro) no


# --- Durante la partida ---

func _process(delta: float) -> void:
	_reloj_detalle = maxf(_reloj_detalle - delta, 0.0)
	if juego.partida == null:
		return
	var partida: Partida = juego.partida
	for k in _marcas.size():
		_marcas[k].visible = juego.mapa.solido(bloques[k])
	ahogados = rivales().filter(func(i) -> bool: return not i.vivo and i.al_agua).size()
	if partida.fase == Partida.Fase.FIN:
		_al_terminar()
	else:
		if juego.activo != _activo and juego.activo >= 0:
			_activo = juego.activo
			if juego.insectos[_activo].equipo == TUYO:
				_empieza_tu_turno()
		# La Reina no sale de su casa: se queda quieta y manda a las demás.
		if jefe != null and datos.jefe.get("quieto", false) and partida.actual() == jefe \
				and partida.fase == Partida.Fase.APUNTAR:
			partida.pasar()
		_revisar_objetivo()
	_seguir_el_suelo()
	_refrescar_cuadro()


# La meta y el insecto atrapado siguen al suelo: si una explosión lo baja, bajan con él (no flotan),
# y en el jardín se apoyan en la loma, que se arma de a poco al empezar.
func _seguir_el_suelo() -> void:
	if meta == Vector3.INF:
		return
	var o: Dictionary = datos.objetivo
	if o.tipo in ["llegar", "rescatar"] and not o.get("jaula", false):
		# Si le volaron todo el suelo, queda flotando en el agua (a la altura del mar).
		var h := float(maxi(juego.mapa.altura(floori(meta.x), floori(meta.z)), juego.mapa.superficie()))
		if h < meta.y:
			meta.y = h
	var y: float = meta.y + (juego.jardin.desnivel(meta) if juego.jardin != null else 0.0)
	if _atrapado != null:
		_atrapado.position.y = y
	if _anillo != null:
		_anillo.position.y = y + 0.05
	if _poste != null:
		_poste.position.y = y + 2.0
	var radar = juego.get("_radar")
	if radar != null:
		radar.meta = meta


func _empieza_tu_turno() -> void:
	turnos += 1
	var objetivo: Dictionary = datos.objetivo
	if objetivo.tipo in ["proteger", "sobrevivir"] and turnos > objetivo.turnos:
		turnos = objetivo.turnos   # aguantó todos: no cuenta el que ya no se juega
		_forzar(TUYO)
		return
	for e: Dictionary in datos.get("eventos", []):
		var cada: int = e.get("cada", 0)
		var empieza: int = e.get("turno", 0)
		if empieza <= 0:
			continue
		if turnos == empieza or (cada > 0 and turnos > empieza and (turnos - empieza) % cada == 0
				and (turnos - empieza) / cada < e.get("veces", 99)):
			_evento(e)
	var durante: Dictionary = datos.get("durante", {})
	if durante.has(turnos):
		hablar(durante[turnos])


func _evento(e: Dictionary) -> void:
	match e.tipo:
		"refuerzos":
			var llegaron := 0
			for t: int in e.tipos:
				if _sumar_rival(t):
					llegaron += 1
			if llegaron > 0:
				Sonidos.tocar("turno")
				juego._avisar("¡Llegan %d refuerzos de la Colonia!" % llegaron)
		"minas":
			_sembrar_minas(e.cuantas)
		"fuego":
			_prender_fuego(e.get("focos", 4))


## Un rival nuevo a mitad de partida, cerca del jefe o de los otros rivales y lejos de los tuyos.
func _sumar_rival(tipo: int) -> bool:
	var c := _buscar_lugar("cerca_rivales", 1, 3.0, refuerzos)
	if c.x < 0:
		return false
	var i := Insecto.new(tipo, COLONIA, Vector3(c.x + 0.5, juego.mapa.altura(c.x, c.y) + 0.001, c.y + 0.5))
	i.vida = maxi(1, roundi(i.vida * datos.get("vida_rivales", 100) / 100.0))
	i.mirada = juego.insectos[0].mirada
	juego.insectos.append(i)
	var vista := InsectoVista.new(i)
	vista.jardin = juego.jardin
	juego.add_child(vista)
	juego.vistas.append(vista)
	juego._marcador._maximos.append(i.vida)
	refuerzos += 1
	return true


# Minas de la Colonia, ya armadas, entre tus insectos y la meta.
func _sembrar_minas(cuantas: int) -> void:
	var mapa: Mapa = juego.mapa
	if meta == Vector3.INF or rivales().is_empty():
		return
	var desde := _centro(tuyos())
	var hasta := Vector2(meta.x, meta.z)
	var dueno: Insecto = rivales()[0]
	var puestas := 0
	for intento in cuantas * 20:
		if puestas >= cuantas:
			break
		var t := _azar.randf_range(0.2, 0.9)
		var p := desde.lerp(hasta, t) + Vector2(_azar.randf_range(-4.0, 4.0), _azar.randf_range(-4.0, 4.0))
		var x := floori(p.x)
		var z := floori(p.y)
		if not _seca(x, z):
			continue
		var celda := Vector3i(x, mapa.altura(x, z), z)
		if mapa.minas.has(celda) or juego.insectos.any(func(i) -> bool: return Vector2(i.pos.x, i.pos.z).distance_to(p) < 2.5):
			continue
		Armas.poner_mina(mapa, celda, dueno)
		mapa.minas[celda].armada = true
		puestas += 1


# Prende madera a media distancia de tus insectos: el fuego viene hacia ti.
func _prender_fuego(focos: int) -> void:
	var mapa: Mapa = juego.mapa
	var mios := _centro(tuyos())
	var maderas: Array[Vector3i] = []
	for x in Config.ANCHO:
		for z in Config.ANCHO:
			var h := mapa.altura(x, z)
			var celda := Vector3i(x, h - 1, z)
			if h > 0 and mapa.tipo(celda) == Mapa.MADERA:
				var d := Vector2(x, z).distance_to(mios)
				if d >= 7.0 and d <= 16.0:
					maderas.append(celda)
	maderas.sort_custom(func(a: Vector3i, b: Vector3i) -> bool:
		return absf(Vector2(a.x, a.z).distance_to(mios) - 10.0) < absf(Vector2(b.x, b.z).distance_to(mios) - 10.0))
	for k in mini(focos, maderas.size()):
		mapa.incendiar(maderas[k])


func _revisar_objetivo() -> void:
	var o: Dictionary = datos.objetivo
	match o.tipo:
		"ahogar":
			if ahogados >= o.cuantos:
				_forzar(TUYO)
		"proteger":
			# Se pierde cuando queda menos de un cuarto: sin techo ni paredes ya no protege nada.
			if not bloques.is_empty() and en_pie() * 4 < bloques.size():
				motivo = "Rompieron %s" % _el(o.get("nombre", "hormiguero"))
				_forzar(COLONIA)
		"destruir":
			if not bloques.is_empty() and en_pie() == 0:
				_forzar(TUYO)
		"llegar":
			var cuantos: int = o.get("cuantos", 1)
			if en_la_meta() >= cuantos:
				_forzar(TUYO)
			elif tuyos().filter(func(i) -> bool: return i.vivo).size() < cuantos:
				# Ya no se puede: no esperar a que caigan todos.
				motivo = "Quedan menos insectos de los %d que había que llevar" % cuantos
				_forzar(COLONIA)
		"rescatar":
			var libre := en_pie() == 0 if o.get("jaula", false) else en_la_meta() >= 1
			if libre and meta != Vector3.INF:
				_forzar(TUYO)   # la abeja se queda a la vista: se suma a tu equipo
		"jefe":
			if jefe != null and not jefe.vivo:
				_forzar(TUYO)


static func _el(nombre: String) -> String:
	return ("la " if nombre.ends_with("a") else "el ") + nombre


# La partida termina en el próximo cambio de turno (no a mitad de un disparo).
func _forzar(ganador: int) -> void:
	if juego.partida.forzar == Partida.SIN_RESULTADO:
		juego.partida.forzar = ganador


# --- Resultado ---

func _al_terminar() -> void:
	if not terminada:
		terminada = true
		_decidir()
	if juego.espera_final > 0.0 or hablando() or _panel.visible:
		return
	if ganada and not _despues_visto:
		_despues_visto = true
		hablar(datos.get("despues", []), _mostrar_panel)
		return
	_mostrar_panel()


func _decidir() -> void:
	var resultado: int = juego.partida.resultado
	var objetivo: Dictionary = datos.objetivo
	ganada = resultado == TUYO
	if ganada and objetivo.tipo == "ahogar" and ahogados < objetivo.cuantos:
		ganada = false
		motivo = "Te faltó botar %d al agua" % (objetivo.cuantos - ahogados)
	if not ganada and motivo == "":
		motivo = "La Gran Colonia acabó con tu equipo"
	estrellas = [ganada]
	for d: Dictionary in datos.estrellas:
		estrellas.append(ganada and cumple(d))
	if ganada:
		var progreso := Historia.registrar(id, estrellas.count(true))
		Historia.dar_trofeos(progreso, id, tuyos().all(func(i) -> bool: return i.vivo))


func cumple(desafio: Dictionary) -> bool:
	match desafio.tipo:
		"sin_bajas":
			return tuyos().all(func(i) -> bool: return i.vivo)
		"turnos":
			return turnos <= desafio.max
		"intacto":
			return en_pie() == bloques.size()
		"derribar":
			return rivales().filter(func(i) -> bool: return not i.vivo).size() >= desafio.cuantos
	return false


func texto_desafio(desafio: Dictionary) -> String:
	return texto_desafio_de(datos, desafio)


## El desafío de una estrella, en palabras (también para la pantalla Historia, sin partida).
static func texto_desafio_de(datos: Dictionary, desafio: Dictionary) -> String:
	match desafio.tipo:
		"sin_bajas":
			return "Sin perder insectos"
		"turnos":
			return "En %d turnos tuyos o menos" % desafio.max
		"intacto":
			var el := _el(datos.objetivo.get("nombre", "hormiguero"))
			return "%s sin un rasguño" % (el.left(1).to_upper() + el.substr(1))
		"derribar":
			return "Elimina a %d rivales" % desafio.cuantos
	return ""


static func texto_objetivo(o: Dictionary, el_jefe := "") -> String:
	match o.tipo:
		"eliminar":
			return "Elimina a la Gran Colonia"
		"ahogar":
			return "Bota a %d rivales al agua" % o.cuantos
		"proteger":
			return "Protege %s %d turnos" % [_el(o.get("nombre", "hormiguero")), o.turnos]
		"sobrevivir":
			return "Aguanta %d turnos" % o.turnos
		"destruir":
			return "Destruye los %d depósitos" % o.get("cuantos", 3)
		"llegar":
			var cuantos: int = o.get("cuantos", 1)
			return "Llega a la meta" if cuantos == 1 else "Lleva %d insectos a la meta" % cuantos
		"rescatar":
			var nombre: String = Config.NOMBRES[o.insecto]
			return "Rompe el hielo y libera a la %s" % nombre if o.get("jaula", false) else "Rescata a la %s" % nombre
		"jefe":
			return "Vence a %s" % (el_jefe if el_jefe != "" else "al jefe")
	return ""


func reintentar() -> void:
	pedir_partida.emit(Historia.opciones(id))


func siguiente() -> void:
	var otra := Misiones.siguiente(id)
	if otra != "":
		pedir_partida.emit(Historia.opciones(otra))


# --- Pantalla ---

# El objetivo va arriba al centro, bajo el reloj: una línea de texto sin fondo, para tapar poco.
# Los desafíos y la pista se ven solo un momento: al cambiar de turno, en tu primer turno
# y unos segundos cuando el objetivo avanza.
func _crear_cuadro() -> void:
	var caja := VBoxContainer.new()
	caja.add_theme_constant_override("separation", 0)
	caja.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(caja)
	caja.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	caja.offset_top = 96   # bajo el turno y el reloj
	caja.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_cuadro = caja
	var nombre_mision := Label.new()   # siempre a la vista: qué misión se está jugando
	nombre_mision.text = "Misión %s · %s" % [id, datos.titulo]
	_texto_hud(nombre_mision, 14, Estilo.AMARILLO)
	caja.add_child(nombre_mision)
	_texto_hud(_objetivo, 17, Color.WHITE)
	caja.add_child(_objetivo)
	_detalle_cuadro.add_theme_constant_override("separation", 0)
	_detalle_cuadro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	caja.add_child(_detalle_cuadro)
	for d: Dictionary in datos.estrellas:
		var fila := Label.new()
		_texto_hud(fila, 14, Estilo.GRIS)
		_detalle_cuadro.add_child(fila)
		_desafios.append(fila)
	if datos.has("pista"):
		var pista := Label.new()
		pista.text = datos.pista
		_texto_hud(pista, 14, Color(0.75, 0.9, 1.0))
		_detalle_cuadro.add_child(pista)


func _texto_hud(l: Label, tamano: int, color: Color) -> void:
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", tamano)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_outline_color", Color.BLACK)
	l.add_theme_constant_override("outline_size", 5)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE


## ¿Se ven los desafíos y la pista bajo el objetivo?
func detalle_visible() -> bool:
	if juego.partida == null or juego.partida.fase == Partida.Fase.FIN:
		return false
	var tuyo: bool = juego.activo >= 0 and juego.insectos[juego.activo].equipo == TUYO
	return juego.partida.fase == Partida.Fase.CAMBIO or (tuyo and turnos <= 1) or _reloj_detalle > 0.0


func _refrescar_cuadro() -> void:
	var o: Dictionary = datos.objetivo
	var progreso := ""
	match o.tipo:
		"eliminar":
			progreso = "quedan %d" % rivales().filter(func(i) -> bool: return i.vivo).size()
		"ahogar":
			progreso = "%d de %d" % [mini(ahogados, o.cuantos), o.cuantos]
		"proteger":
			progreso = "turno %d de %d · bloques %d de %d" % [mini(turnos, o.turnos), o.turnos, en_pie(), bloques.size()]
		"sobrevivir":
			progreso = "turno %d de %d" % [mini(turnos, o.turnos), o.turnos]
		"destruir":
			progreso = "quedan %d bloques" % en_pie()
		"llegar":
			progreso = "%d de %d" % [mini(en_la_meta(), o.get("cuantos", 1)), o.get("cuantos", 1)]
		"rescatar":
			progreso = "hielo: %d bloques" % en_pie() if o.get("jaula", false) else "sigue el poste celeste"
		"jefe":
			progreso = "le queda %d de vida" % (jefe.vida if jefe != null else 0)
	var nombre_jefe: String = datos.jefe.nombre if datos.has("jefe") else ""
	_objetivo.text = "▶ %s (%s)" % [texto_objetivo(o, nombre_jefe), progreso]
	if progreso != _progreso_antes:
		if _progreso_antes != "":
			_reloj_detalle = 4.0
		_progreso_antes = progreso
	_detalle_cuadro.visible = detalle_visible()
	# Mientras alguien habla, el objetivo espera: una cosa a la vez.
	_cuadro.visible = not hablando() and not _panel.visible
	for k in _desafios.size():
		var d: Dictionary = datos.estrellas[k]
		var extra := ""
		if d.tipo == "turnos":
			extra = " (vas %d)" % turnos
		elif d.tipo == "derribar":
			extra = " (vas %d)" % rivales().filter(func(i) -> bool: return not i.vivo).size()
		var va_bien := cumple(d)
		_desafios[k].text = "%s %s%s" % ["★" if va_bien else "☆", texto_desafio(d), extra]
		_desafios[k].add_theme_color_override("font_color", Estilo.AMARILLO if va_bien else Estilo.GRIS)


func _crear_panel() -> void:
	var capa := CanvasLayer.new()
	capa.layer = 4
	add_child(capa)
	var centro := CenterContainer.new()
	centro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	centro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	capa.add_child(centro)
	_panel = centro
	var fondo := PanelContainer.new()
	fondo.add_theme_stylebox_override("panel", Estilo.panel(28))
	fondo.custom_minimum_size.x = 440
	centro.add_child(fondo)
	var columna := VBoxContainer.new()
	columna.add_theme_constant_override("separation", 12)
	fondo.add_child(columna)
	columna.add_child(Estilo.encabezado("Misión %s · %s" % [id, datos.titulo]))
	for t: Label in [_titulo_panel, _estrellas_panel]:
		t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		columna.add_child(t)
	_titulo_panel.add_theme_font_size_override("font_size", 40)
	_estrellas_panel.add_theme_font_size_override("font_size", 44)
	_estrellas_panel.add_theme_color_override("font_color", Estilo.AMARILLO)
	columna.add_child(_detalle)
	var opciones := [["siguiente_mision", "Siguiente misión", siguiente],
		["reintentar", "Reintentar", reintentar],
		["volver_historia", "Volver a la historia", func() -> void: volver.emit()]]
	for o: Array in opciones:
		var b := Button.new()
		b.text = o[1]
		b.add_theme_font_size_override("font_size", 24)
		b.pressed.connect(Sonidos.tocar.bind("clic"))
		b.pressed.connect(o[2])
		columna.add_child(b)
		botones[o[0]] = b
	centro.visible = false


func _mostrar_panel() -> void:
	_titulo_panel.text = "¡Misión cumplida!" if ganada else "Misión fallida"
	_titulo_panel.add_theme_color_override("font_color", Estilo.AMARILLO if ganada else Color(1.0, 0.45, 0.4))
	_estrellas_panel.text = " ".join(estrellas.map(func(e: bool) -> String: return "★" if e else "☆"))
	_estrellas_panel.visible = ganada
	for hijo in _detalle.get_children():
		hijo.queue_free()
	var lineas: Array[String] = []
	if ganada:
		lineas.append("✔  Misión ganada")
		for k in datos.estrellas.size():
			lineas.append(("✔  " if estrellas[k + 1] else "✖  ") + texto_desafio(datos.estrellas[k]))
		var progreso := Historia.cargar()
		var mejor := Historia.estrellas(progreso, id)
		if mejor > estrellas.count(true):
			lineas.append("Tu mejor resultado: %d estrellas" % mejor)
		if Historia.mudas_libres(progreso) > 0:
			lineas.append("Ganaste mudas: en Historia → Mudas le das +%d de vida a un insecto" % Historia.VIDA_POR_MUDA)
	else:
		lineas.append(motivo)
	for texto in lineas:
		var l := Label.new()
		l.text = texto
		l.add_theme_font_size_override("font_size", 18)
		_detalle.add_child(l)
	var hay_otra := ganada and Misiones.siguiente(id) != ""
	botones.siguiente_mision.visible = hay_otra
	Estilo.boton(botones.siguiente_mision, "siguiente")
	Estilo.boton(botones.reintentar, "reintentar" if hay_otra else "otra")
	Estilo.boton(botones.volver_historia, "volver_historia")
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_cuadro.visible = false
	# Con bandera, el panel va a la derecha para no taparla (como en una partida suelta).
	_panel.anchor_left = 0.5 if juego.conquista != null else 0.0
	_panel.visible = true
