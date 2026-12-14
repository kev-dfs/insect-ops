extends Node3D
## Menú: inicio, jugadores, opciones de la partida y elección de insectos.

## opciones: { jugadores: [{bot, nivel, color}], armas: [bool], insectos, vida,
## segundos, equipos: [[tipo, ...], ...] }
signal comenzar(opciones: Dictionary)

const Config = preload("res://scripts/config.gd")
const Mapa = preload("res://scripts/mapa.gd")
const Armas = preload("res://scripts/armas.gd")
const MapaVista = preload("res://scripts/mapa_vista.gd")
const Escenario = preload("res://scripts/escenario.gd")
const Insecto = preload("res://scripts/insecto.gd")
const InsectoVista = preload("res://scripts/insecto_vista.gd")
const Sonidos = preload("res://scripts/sonidos.gd")
const AguaVista = preload("res://scripts/agua_vista.gd")
const Ajustes = preload("res://scripts/ajustes.gd")
const Estilo = preload("res://scripts/estilo.gd")

const DESCRIPCIONES := ["Vuela 3 segundos", "Salta alto y lejos", "Excava túneles", "Caparazón: mitad de daño"]
const MAXIMO_JUGADORES := 8
# clave: [texto, mínimo, máximo, paso]
const OPCIONES := {
	"insectos": ["Insectos por jugador", 1, 4, 1],
	"vida": ["Vida base", 50, 200, 25],
	"segundos": ["Segundos por turno", 15, 60, 5],
}
# Se recorren en orden; 0 es "Nunca".
const LISTAS := {
	"agua": ["El agua sube a los", [0, 30, 60, 90, 120, 180, 300, 600, 900]],
	"cada": ["Y vuelve a subir cada", [10, 20, 30, 45, 60, 90]],
}
const LADO_FONDO := 48
# En el orden de Config.NOMBRES_MAPA.
const DESCRIPCION_MAPA := ["Casi plano, poco refugio.", "Cerros suaves y rocas.",
	"Zonas bajas rodeadas de cerros.", "Plano, con búnkeres de concreto.", "Cerros con nieve y hielo resbaloso.",
	"Casas de madera, goma y metal.", "Uno de los seis, al azar."]
const CAMBIO_AL_AZAR := 2.5   # segundos entre un ejemplo y otro

static var ultima := {}   # lo elegido la vez anterior, mientras el juego siga abierto

var botones := {}   # nombre -> Button (también lo usa el recorrido automático)
var partida := {}
var _equipos: Array = []
var _personas: Array = []
var _eligiendo := 0       # cuál de las personas está eligiendo
var _capa := CanvasLayer.new()
var _pantalla: Control
var _camara := Camera3D.new()
var _giro := 0.6
var _retratos: Array[Node3D] = []
var _volver := Callable()  # adónde lleva Esc en esta pantalla
var _islas := {}             # tipo de mapa -> { nodo, mapa } ya armado
var _semilla := 0            # la misma para todos los tipos, para compararlos
var _estilo_visto := -1      # la que se está mostrando
var _reloj_azar := 0.0
var _rotulo_mapa: Label      # describe el mapa que se está mostrando
var _mapa_a_la_vista := false  # el panel va abajo y la isla arriba


static func por_defecto() -> Dictionary:
	return {
		"jugadores": [{"bot": false, "nivel": 1, "color": 0}, {"bot": true, "nivel": 1, "color": 1}],
		"armas": [true, true, true, true, true, true, true, true], "insectos": 3, "vida": 100, "segundos": 30,
		"mapa": 1, "tnt": true, "agua": 600, "cada": 60,
	}


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	partida = (ultima if not ultima.is_empty() else por_defecto()).duplicate(true)
	Config.usar_colores(_colores())
	Config.ANCHO = LADO_FONDO
	_semilla = randi()
	add_child(Escenario.new())
	_mostrar_mapa(partida.mapa if partida.mapa != Mapa.Estilo.AL_AZAR else Mapa.Estilo.COLINAS)
	add_child(_camara)
	_camara.fov = 55.0
	add_child(_capa)
	_inicio()


# Esc vuelve a la pantalla anterior.
func _unhandled_input(evento: InputEvent) -> void:
	if _volver.is_valid() and evento is InputEventKey and evento.pressed and not evento.echo \
			and evento.physical_keycode == KEY_ESCAPE:
		_volver.call()


func _process(delta: float) -> void:
	_giro += delta * 0.08
	var centro := Vector3(LADO_FONDO / 2.0, 2.0, LADO_FONDO / 2.0)
	_camara.position = centro + Vector3(sin(_giro) * 48.0, 34.0, cos(_giro) * 48.0)
	_camara.look_at(centro)
	_camara.v_offset = lerpf(_camara.v_offset, -15.0 if _mapa_a_la_vista else 0.0, 1.0 - exp(-8.0 * delta))
	_actualizar_fondo(delta)
	for r in _retratos:
		r.rotation.y += delta * 0.9


# --- La isla del fondo ---
# Cada isla se arma una sola vez y después solo se muestra u oculta,
# para que cambiar de tipo no dé tirones.

func _crear_isla(estilo: int, por_cuadro: int) -> void:
	Config.ANCHO = LADO_FONDO
	Config.ESTILO_MAPA = estilo
	Config.TNT_ENTERRADA = false
	var mapa := Mapa.new()
	mapa.generar(_semilla)
	var nodo := Node3D.new()
	var vista := MapaVista.new(mapa)
	vista.por_cuadro = por_cuadro
	nodo.add_child(vista)
	nodo.add_child(AguaVista.new(mapa))
	nodo.visible = false
	add_child(nodo)
	_islas[estilo] = {"nodo": nodo, "mapa": mapa}


func _mostrar_mapa(estilo: int) -> void:
	if not _islas.has(estilo):
		_crear_isla(estilo, 0 if _estilo_visto < 0 else 3)
	if _estilo_visto >= 0 and not _islas[estilo].mapa.trozos_sucios.is_empty():
		return   # todavía se está dibujando: se queda la anterior
	for k: int in _islas:
		_islas[k].nodo.visible = k == estilo
	_estilo_visto = estilo


# Prepara las que faltan, de a una y sin apuro.
func _preparar_islas() -> void:
	for isla: Dictionary in _islas.values():
		if not isla.mapa.trozos_sucios.is_empty():
			return
	for estilo in Mapa.Estilo.AL_AZAR:
		if not _islas.has(estilo):
			_crear_isla(estilo, 3)
			return


# El fondo muestra el tipo elegido; con "Al azar" va pasando por todos.
func _actualizar_fondo(delta: float) -> void:
	_preparar_islas()
	if partida.mapa == Mapa.Estilo.AL_AZAR:
		_reloj_azar += delta
		if _reloj_azar >= CAMBIO_AL_AZAR:
			_reloj_azar = 0.0
			_mostrar_mapa((_estilo_visto + 1) % Mapa.Estilo.AL_AZAR)
	else:
		_mostrar_mapa(partida.mapa)
	if _rotulo_mapa:
		_rotulo_mapa.text = DESCRIPCION_MAPA[partida.mapa]
		if partida.mapa == Mapa.Estilo.AL_AZAR:
			_rotulo_mapa.text += " Ahora: %s" % Config.NOMBRES_MAPA[_estilo_visto]


# --- Pantallas: inicio, jugadores, la partida ---

func _inicio() -> void:
	var columna := _nueva_pantalla("INSECT OPS", Color(1.0, 0.8, 0.15), 64)
	var opciones := VBoxContainer.new()
	opciones.add_theme_constant_override("separation", 14)
	opciones.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	opciones.custom_minimum_size.x = 360
	columna.add_child(opciones)
	opciones.add_child(_boton("rapida", "Partida rápida", _partida_rapida, 30))
	opciones.add_child(_texto(_resumen(), 15, Color(0.8, 0.83, 0.88)))
	opciones.add_child(_boton("nueva", "Nueva partida", _jugadores, 30))
	opciones.add_child(_boton("ajustes", "Ajustes", _ver_ajustes, 24))
	opciones.add_child(_boton("salir", "Salir", func() -> void: get_tree().quit(), 24))
	# La versión y la etapa se cambian en project.godot (ver CHANGELOG.md).
	opciones.add_child(_texto(version_visible(), 14, Color(0.6, 0.63, 0.68)))


## "v0.2.0 · beta": número y etapa de project.godot.
static func version_visible() -> String:
	var texto := "v" + str(ProjectSettings.get_setting("application/config/version", ""))
	var etapa := str(ProjectSettings.get_setting("application/config/etapa", ""))
	return texto + (" · " + etapa if etapa != "" else "")


# Con qué parte la partida rápida.
func _resumen() -> String:
	var bots: int = partida.jugadores.filter(func(j: Dictionary) -> bool: return j.bot).size()
	var personas: int = partida.jugadores.size() - bots
	var quienes: Array[String] = []
	if personas > 0:
		quienes.append("1 persona" if personas == 1 else "%d personas" % personas)
	if bots > 0:
		quienes.append("1 bot" if bots == 1 else "%d bots" % bots)
	return "%s · %d insectos c/u · %s" % [" y ".join(quienes), partida.insectos, Config.NOMBRES_MAPA[partida.mapa]]


func _ver_ajustes() -> void:
	_limpiar()
	var ajustes := Ajustes.new()
	_capa.add_child(ajustes)
	_pantalla = ajustes
	ajustes.cerrar.connect(_inicio)
	botones["volver_ajustes"] = ajustes.botones["volver_ajustes"]


func _jugadores() -> void:
	Config.usar_colores(_colores())
	var columna := _nueva_pantalla("1 · JUGADORES", Color(1.0, 0.8, 0.15))
	_volver = _inicio
	var fichas := GridContainer.new()
	fichas.columns = 4
	fichas.add_theme_constant_override("h_separation", 10)
	fichas.add_theme_constant_override("v_separation", 10)
	columna.add_child(fichas)
	for k in MAXIMO_JUGADORES:
		fichas.add_child(_ficha_jugador(k))

	var tabla := _tabla()
	tabla.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	columna.add_child(tabla)
	_fila_numero(tabla, "insectos")

	var cuantos: int = partida.jugadores.size() * partida.insectos
	var lado := Config.lado_para(cuantos)
	columna.add_child(_texto("%d insectos en un mapa de %d x %d" % [cuantos, lado, lado], 17,
		Color(0.8, 0.83, 0.88)))
	_pie(columna, _inicio, "siguiente", "Siguiente", _reglas)


func _reglas() -> void:
	var columna := _nueva_pantalla("2 · LA PARTIDA", Color(1.0, 0.8, 0.15), 30)
	_volver = _jugadores
	_mapa_a_la_vista = true
	_pantalla.anchor_top = 0.45   # abajo, para que se vea la isla
	var bloques := HBoxContainer.new()
	bloques.alignment = BoxContainer.ALIGNMENT_CENTER
	bloques.add_theme_constant_override("separation", 44)
	columna.add_child(bloques)

	var armas := _bloque(bloques, "ARMAS")
	var casillas := GridContainer.new()
	casillas.columns = 2
	armas.add_child(casillas)
	for k in Armas.NOMBRES.size():
		var casilla := _casilla(Armas.NOMBRES[k], partida.armas[k])
		casilla.add_theme_font_size_override("font_size", 18)
		casilla.toggled.connect(_marcar_arma.bind(k, casilla))
		botones["arma%d" % k] = casilla
		casillas.add_child(casilla)
	var tnt := _casilla("TNT escondida en el mapa", partida.tnt)
	tnt.toggled.connect(func(marcada: bool) -> void:
		partida.tnt = marcada
		Sonidos.tocar("clic"))
	botones["tnt"] = tnt
	armas.add_child(tnt)

	var reglas := _tabla()
	_bloque(bloques, "REGLAS").add_child(reglas)
	_fila_numero(reglas, "vida")
	_fila_numero(reglas, "segundos")

	var terreno := _tabla()
	var mapa_y_agua := _bloque(bloques, "MAPA Y AGUA")
	mapa_y_agua.add_child(terreno)
	_fila(terreno, "mapa", "Mapa", Config.NOMBRES_MAPA[partida.mapa], _cambiar_mapa)
	for clave: String in LISTAS:
		var valor: int = partida[clave]
		_fila(terreno, clave, LISTAS[clave][0], "Nunca" if valor == 0 else "%d s" % valor,
			_cambiar_lista.bind(clave))
	_rotulo_mapa = _texto(DESCRIPCION_MAPA[partida.mapa], 16, Color(0.8, 0.83, 0.88))
	mapa_y_agua.add_child(_rotulo_mapa)

	var hay_personas: bool = partida.jugadores.any(func(j: Dictionary) -> bool: return not j.bot)
	_pie(columna, _jugadores, "jugar", "Elegir insectos" if hay_personas else "¡Jugar!", _elegir_insectos)


func _ficha_jugador(k: int) -> PanelContainer:
	var existe: bool = k < partida.jugadores.size()
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(212, 170)
	var fondo := StyleBoxFlat.new()
	fondo.bg_color = Color(0.13, 0.16, 0.21, 0.95 if existe else 0.45)
	fondo.set_corner_radius_all(10)
	fondo.set_content_margin_all(8)
	fondo.border_width_top = 6
	fondo.border_color = Config.COLORES_EQUIPO[k] if existe else Color(0.3, 0.33, 0.4)
	panel.add_theme_stylebox_override("panel", fondo)
	var columna := VBoxContainer.new()
	columna.alignment = BoxContainer.ALIGNMENT_CENTER
	panel.add_child(columna)
	if not existe:
		if k == partida.jugadores.size():
			columna.add_child(_boton("agregar", "+ Agregar", _agregar_jugador, 20))
		return panel
	var jugador: Dictionary = partida.jugadores[k]
	var color: Color = Config.COLORES_EQUIPO[k]
	columna.add_theme_constant_override("separation", 5)
	columna.add_child(_texto("Jugador %d" % [k + 1], 16, Color(0.8, 0.83, 0.88)))
	columna.add_child(_selector("color%d" % k, Config.NOMBRES_EQUIPO[k], _cambiar_color.bind(k), color))
	columna.add_child(_selector("control%d" % k, "Bot" if jugador.bot else "Persona", _cambiar_control.bind(k)))
	if jugador.bot:
		columna.add_child(_selector("nivel%d" % k, Config.NIVELES[jugador.nivel], _cambiar_nivel.bind(k)))
	if partida.jugadores.size() > 2:
		var quitar := _boton("quitar_jugador%d" % k, "Quitar", _quitar_jugador.bind(k), 13)
		quitar.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		columna.add_child(quitar)
	return panel


# Un valor que se cambia con las flechas. `fondo` pinta la casilla del valor.
func _selector(nombre: String, valor: String, accion: Callable, fondo := Color(0, 0, 0, 0)) -> HBoxContainer:
	var fila := HBoxContainer.new()
	fila.alignment = BoxContainer.ALIGNMENT_CENTER
	fila.add_theme_constant_override("separation", 4)
	fila.add_child(_flecha(nombre + "_menos", "◀", accion.bind(-1)))
	var casilla := PanelContainer.new()
	casilla.custom_minimum_size = Vector2(114, 0)
	var caja := StyleBoxFlat.new()
	caja.bg_color = fondo if fondo.a > 0.0 else Color(0.05, 0.07, 0.1, 0.9)
	caja.set_corner_radius_all(6)
	casilla.add_theme_stylebox_override("panel", caja)
	var oscuro: bool = fondo.a > 0.0 and fondo.get_luminance() > 0.55
	casilla.add_child(_texto(valor, 17, Color(0.08, 0.08, 0.1) if oscuro else Color.WHITE))
	fila.add_child(casilla)
	fila.add_child(_flecha(nombre + "_mas", "▶", accion.bind(1)))
	return fila


func _flecha(nombre: String, signo: String, accion: Callable) -> Button:
	var b := _boton(nombre, signo, accion, 15)
	b.custom_minimum_size = Vector2(34, 28)
	Estilo.flecha(b)
	return b


func _colores() -> Array:
	return partida.jugadores.map(func(j: Dictionary) -> int: return j.color)


# Pasa por los colores que nadie tiene; si están todos tomados, se intercambian.
func _cambiar_color(sentido: int, k: int) -> void:
	var total := Config.PALETA_NOMBRES.size()
	var actual: int = partida.jugadores[k].color
	for paso in range(1, total):
		var n := posmod(actual + sentido * paso, total)
		if not n in _colores():
			_elegir_color(k, n)
			return
	_elegir_color(k, posmod(actual + sentido, total))


# Si otro ya lo tenía, se lo cambian.
func _elegir_color(k: int, color: int) -> void:
	for otro: Dictionary in partida.jugadores:
		if otro.color == color:
			otro.color = partida.jugadores[k].color
	partida.jugadores[k].color = color
	_jugadores()


func _fila(tabla: GridContainer, clave: String, nombre: String, valor: String, accion: Callable) -> void:
	var rotulo := _texto(nombre, 18)
	rotulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	tabla.add_child(rotulo)
	for parte in [["menos", "◀", -1], ["", valor, 0], ["mas", "▶", 1]]:
		if parte[2] == 0:
			var t := _texto(parte[1], 20)
			t.custom_minimum_size.x = 84
			tabla.add_child(t)
			continue
		tabla.add_child(_flecha("%s_%s" % [clave, parte[0]], parte[1], accion.bind(parte[2])))


func _agregar_jugador() -> void:
	if partida.jugadores.size() < MAXIMO_JUGADORES:
		var libre := range(Config.PALETA_NOMBRES.size()).filter(
			func(n: int) -> bool: return not n in _colores())
		partida.jugadores.append({"bot": true, "nivel": 1, "color": libre[0]})
		_jugadores()


func _quitar_jugador(k: int) -> void:
	if partida.jugadores.size() > 2:
		partida.jugadores.remove_at(k)
		_jugadores()


func _cambiar_control(_sentido: int, k: int) -> void:
	partida.jugadores[k].bot = not partida.jugadores[k].bot
	_jugadores()


func _cambiar_nivel(sentido: int, k: int) -> void:
	partida.jugadores[k].nivel = posmod(partida.jugadores[k].nivel + sentido, Config.NIVELES.size())
	_jugadores()


func _marcar_arma(marcada: bool, k: int, casilla: CheckBox) -> void:
	# Siempre tiene que quedar algo que dispare: la TNT sola no explota.
	var quedan: Array = partida.armas.duplicate()
	quedan[k] = marcada
	if not (quedan[0] or quedan[1]):
		casilla.set_pressed_no_signal(true)
		return
	partida.armas[k] = marcada
	Sonidos.tocar("clic")


func _cambiar(sentido: int, clave: String) -> void:
	var o: Array = OPCIONES[clave]
	partida[clave] = clampi(partida[clave] + sentido * o[3], o[1], o[2])
	if clave == "insectos":
		_jugadores()
	else:
		_reglas()


func _cambiar_mapa(sentido: int) -> void:
	partida.mapa = posmod(partida.mapa + sentido, Config.NOMBRES_MAPA.size())
	_reglas()


func _cambiar_lista(sentido: int, clave: String) -> void:
	var valores: Array = LISTAS[clave][1]
	partida[clave] = valores[clampi(valores.find(partida[clave]) + sentido, 0, valores.size() - 1)]
	_reglas()


# --- Elección de insectos ---

func _elegir_insectos() -> void:
	ultima = partida.duplicate(true)
	_equipos = []
	_personas = []
	for k in partida.jugadores.size():
		_equipos.append([])
		if not partida.jugadores[k].bot:
			_personas.append(k)
	_eligiendo = 0
	if _personas.is_empty():
		_empezar()
	else:
		_seleccion()


func _seleccion() -> void:
	var jugador: int = _personas[_eligiendo]
	var elegidos: Array = _equipos[jugador]
	var total: int = partida.insectos
	Config.VIDA_BASE = partida.vida
	var color: Color = Config.COLORES_EQUIPO[jugador]
	var columna := _nueva_pantalla("3 · %s: elige %d %s" % [Config.NOMBRES_EQUIPO[jugador], total,
		"insecto" if total == 1 else "insectos"], color if color.get_luminance() > 0.25 else Color.WHITE)
	_volver = _atras
	var fila := HBoxContainer.new()
	fila.add_theme_constant_override("separation", 12)
	columna.add_child(fila)
	for tipo in Config.NOMBRES.size():
		var carta := VBoxContainer.new()
		carta.custom_minimum_size.x = 230
		fila.add_child(carta)
		carta.add_child(_retrato(tipo, jugador))
		carta.add_child(_texto("Vida %d" % Config.vida_de(tipo), 18))
		carta.add_child(_texto(DESCRIPCIONES[tipo], 16, Color(0.8, 0.83, 0.88)))
		var boton := _boton("tipo%d" % tipo, "+ " + Config.NOMBRES[tipo], _agregar.bind(tipo), 22)
		boton.disabled = elegidos.size() >= total
		carta.add_child(boton)

	columna.add_child(_texto("Tu equipo (haz clic en uno para quitarlo):", 18))
	var equipo := HBoxContainer.new()
	equipo.alignment = BoxContainer.ALIGNMENT_CENTER
	equipo.add_theme_constant_override("separation", 12)
	columna.add_child(equipo)
	for k in total:
		var lleno := k < elegidos.size()
		var boton := _boton("quitar%d" % k, Config.NOMBRES[elegidos[k]] if lleno else "—", _quitar.bind(k), 22)
		boton.disabled = not lleno
		equipo.add_child(boton)

	var abajo := HBoxContainer.new()
	abajo.alignment = BoxContainer.ALIGNMENT_CENTER
	abajo.add_theme_constant_override("separation", 40)
	columna.add_child(abajo)
	abajo.add_child(_boton("atras", "Atrás", _atras, 24))
	var ultimo := _eligiendo == _personas.size() - 1
	var seguir := _boton("seguir", "¡Jugar!" if ultimo else "Siguiente jugador", _seguir, 24)
	seguir.disabled = elegidos.size() < total
	abajo.add_child(seguir)


func _agregar(tipo: int) -> void:
	var elegidos: Array = _equipos[_personas[_eligiendo]]
	if elegidos.size() < partida.insectos:
		elegidos.append(tipo)
		_seleccion()


func _quitar(cual: int) -> void:
	_equipos[_personas[_eligiendo]].remove_at(cual)
	_seleccion()


func _atras() -> void:
	if _eligiendo > 0:
		_eligiendo -= 1
		_seleccion()
	else:
		_reglas()


func _seguir() -> void:
	if _eligiendo < _personas.size() - 1:
		_eligiendo += 1
		_seleccion()
	else:
		_empezar()


func _empezar() -> void:
	# Los bots arman su equipo al azar.
	for k in partida.jugadores.size():
		if partida.jugadores[k].bot:
			_equipos[k] = _al_azar()
	_armar()


## Juega de una con lo último que se eligió; los insectos salen al azar.
func _partida_rapida() -> void:
	ultima = partida.duplicate(true)
	_equipos = range(partida.jugadores.size()).map(func(_k: int) -> Array: return _al_azar())
	_armar()


func _al_azar() -> Array:
	return range(partida.insectos).map(func(_n: int) -> int: return randi_range(0, Config.NOMBRES.size() - 1))


func _armar() -> void:
	_nueva_pantalla("Armando el mapa…")
	# Que el aviso alcance a verse antes de la espera.
	await get_tree().process_frame
	await get_tree().process_frame
	var opciones := partida.duplicate(true)
	opciones.equipos = _equipos.duplicate(true)
	comenzar.emit(opciones)


# --- Piezas ---

func _limpiar() -> void:
	if _pantalla:
		_pantalla.queue_free()
	botones.clear()
	_retratos.clear()
	_volver = Callable()
	_rotulo_mapa = null
	_mapa_a_la_vista = false


func _nueva_pantalla(titulo: String, color := Color.WHITE, tamano := 40) -> VBoxContainer:
	_limpiar()
	var centro := CenterContainer.new()
	_capa.add_child(centro)
	centro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_pantalla = centro
	var panel := PanelContainer.new()
	var fondo := StyleBoxFlat.new()
	fondo.bg_color = Color(0.05, 0.07, 0.1, 0.82)
	fondo.set_corner_radius_all(16)
	fondo.set_content_margin_all(20)
	panel.add_theme_stylebox_override("panel", fondo)
	centro.add_child(panel)
	var columna := VBoxContainer.new()
	columna.add_theme_constant_override("separation", 12)
	panel.add_child(columna)
	columna.add_child(_texto(titulo, tamano, color))
	return columna


# Atrás a la izquierda, seguir a la derecha.
func _pie(columna: VBoxContainer, atras: Callable, nombre: String, contenido: String, seguir: Callable) -> void:
	var fin := HBoxContainer.new()
	fin.alignment = BoxContainer.ALIGNMENT_CENTER
	fin.add_theme_constant_override("separation", 40)
	columna.add_child(fin)
	fin.add_child(_boton("atras", "Atrás", atras, 24))
	fin.add_child(_boton(nombre, contenido, seguir, 24))


# Una columna con su título.
func _bloque(donde: Control, titulo: String) -> VBoxContainer:
	var bloque := VBoxContainer.new()
	bloque.add_theme_constant_override("separation", 8)
	bloque.add_child(_texto(titulo, 20, Color(1.0, 0.8, 0.15)))
	donde.add_child(bloque)
	return bloque


func _tabla() -> GridContainer:
	var tabla := GridContainer.new()
	tabla.columns = 4
	tabla.add_theme_constant_override("h_separation", 10)
	tabla.add_theme_constant_override("v_separation", 4)
	return tabla


func _fila_numero(tabla: GridContainer, clave: String) -> void:
	_fila(tabla, clave, OPCIONES[clave][0], str(partida[clave]), _cambiar.bind(clave))


func _casilla(contenido: String, marcada: bool) -> CheckBox:
	var casilla := CheckBox.new()
	casilla.text = contenido
	casilla.add_theme_font_size_override("font_size", 20)
	casilla.button_pressed = marcada
	return casilla


func _texto(contenido: String, tamano: int, color := Color.WHITE) -> Label:
	var t := Label.new()
	t.text = contenido
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.add_theme_font_size_override("font_size", tamano)
	t.add_theme_color_override("font_color", color)
	return t


func _boton(nombre: String, contenido: String, accion: Callable, tamano := 30) -> Button:
	var b := Button.new()
	b.text = contenido
	b.custom_minimum_size = Vector2(150, 0)
	b.add_theme_font_size_override("font_size", tamano)
	b.pressed.connect(Sonidos.tocar.bind("clic"))
	b.pressed.connect(accion)
	Estilo.boton(b, nombre)
	botones[nombre] = b
	return b


# Un insecto girando, para saber cuál es cuál.
func _retrato(tipo: int, equipo: int) -> SubViewportContainer:
	var marco := SubViewportContainer.new()
	var vista := SubViewport.new()
	vista.size = Vector2i(230, 170)
	vista.own_world_3d = true
	vista.transparent_bg = true
	vista.msaa_3d = Viewport.MSAA_2X
	marco.add_child(vista)
	var ambiente := Environment.new()
	ambiente.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	ambiente.ambient_light_color = Color(0.7, 0.72, 0.8)
	var mundo := WorldEnvironment.new()
	mundo.environment = ambiente
	vista.add_child(mundo)
	var luz := DirectionalLight3D.new()
	luz.rotation_degrees = Vector3(-45, 35, 0)
	vista.add_child(luz)
	var camara := Camera3D.new()
	camara.fov = 36.0
	vista.add_child(camara)
	camara.look_at_from_position(Vector3(0, 1.5, -2.6), Vector3(0, 0.42, 0))
	var bicho := InsectoVista.new(Insecto.new(tipo, equipo, Vector3.ZERO))
	bicho.cuerpo.rotation.y = 0.7
	vista.add_child(bicho)
	_retratos.append(bicho.cuerpo)
	return marco
