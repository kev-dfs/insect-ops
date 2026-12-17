extends Node3D
## Menú: inicio, jugadores, opciones de la partida y elección de insectos.

## opciones: { jugadores: [{bot, nivel, color}], armas: [bool], insectos, vida,
## segundos, equipos: [[tipo, ...], ...] }
signal comenzar(opciones: Dictionary)
signal en_linea(direccion: String, nombre: String)   # "Jugar en línea": dirección vacía = crear partida; si no, unirse
signal salir_red      # en línea: se va de la partida (o la cierra, si es el anfitrión)
signal jugar_en_red   # en línea: el anfitrión apretó ¡Jugar! con todos listos

const Config = preload("res://scripts/config.gd")
const Mapa = preload("res://scripts/mapa.gd")
const Armas = preload("res://scripts/armas.gd")
const MapaVista = preload("res://scripts/mapa_vista.gd")
const JardinVista = preload("res://scripts/jardin_vista.gd")
const Escenario = preload("res://scripts/escenario.gd")
const Insecto = preload("res://scripts/insecto.gd")
const InsectoVista = preload("res://scripts/insecto_vista.gd")
const Sonidos = preload("res://scripts/sonidos.gd")
const AguaVista = preload("res://scripts/agua_vista.gd")
const Ajustes = preload("res://scripts/ajustes.gd")
const Estilo = preload("res://scripts/estilo.gd")
const Iconos = preload("res://scripts/iconos.gd")
const Retrato = preload("res://scripts/retrato.gd")
const Tutorial = preload("res://scripts/tutorial.gd")
const Radar = preload("res://scripts/radar.gd")
const Sala = preload("res://scripts/sala.gd")
const Historia = preload("res://scripts/historia.gd")
const HistoriaVista = preload("res://scripts/historia_vista.gd")
const Red = preload("res://scripts/red.gd")
const SalaRed = preload("res://scripts/sala_red.gd")
const Trofeos = preload("res://scripts/trofeos.gd")
const TrofeosVista = preload("res://scripts/trofeos_vista.gd")

const DESCRIPCIONES := ["Vuela 3 segundos", "Salta alto y lejos", "Su ataque pega el doble", "Caparazón: mitad de daño",
	"Roe madera y se cura", "Vuela recto y envenena", "Trepa con su tela", "Encandila y ve minas"]
const MAXIMO_JUGADORES := 8
# clave: [texto, mínimo, máximo, paso]
const OPCIONES := {
	"insectos": ["Insectos por jugador", 1, 4, 1],
	"vida": ["Vida base", 50, 200, 25],
	"segundos": ["Segundos por turno", 15, 60, 5],
}
# Se recorren en orden.
const LISTAS := {
	"agua": ["El agua sube a los", [Config.AGUA_AUTO, 30, 60, 90, 120, 180, 300, 600, 900]],
	"cada": ["Y vuelve a subir cada", [10, 20, 30, 45, 60, 90]],
}
const FINALES := ["agua", "subita", "nada"]   # como en principal.gd
const NOMBRES_FINAL := ["Sube el agua", "Muerte súbita", "Nada"]
const AYUDA_FINAL := ["El mar sube un bloque cada tanto: hay que buscar altura.",
	"A esa hora todos quedan con 1 de vida: cualquier golpe bota.",
	"Se juega hasta que quede un solo equipo."]
const LADO_FONDO := 48
# En el orden de Config.NOMBRES_MAPA.
const DESCRIPCION_MAPA := ["Casi plano, poco refugio.", "Cerros suaves y rocas.",
	"Zonas bajas rodeadas de cerros.", "Plano, con búnkeres de concreto.", "Cerros con nieve y hielo resbaloso.",
	"Casas de madera, goma y metal.", "Uno de los seis, al azar."]
const CAMBIO_AL_AZAR := 2.5   # segundos entre un ejemplo y otro
# Los tres pasos de "Nueva partida" usan el mismo panel: mismo tamaño, mismo lugar y mismos títulos.
const PANEL_PASO := Vector2(1010, 572)
const ARRIBA_PASO := 0.17       # el panel va abajo, para que se vea la isla
const TITULO_PASO := 30

static var ultima := {}   # lo elegido la vez anterior, mientras el juego siga abierto
const USOS_ELEGIBLES := [1, 2, 3, 4, 5, 6, 8, 10, -1]
var _rotulo_final: Label

var _ventana_usos: Control
static var pestana := "armas"   # la pestaña abierta en "La partida"
static var ultima_direccion := ""   # la última dirección escrita en "Unirse", mientras el juego siga abierto
const GRIS := Estilo.GRIS

var botones := {}   # nombre -> Button (también lo usa el recorrido automático)
var campo_direccion: LineEdit   # "Jugar en línea": la dirección del amigo
var campo_nombre: LineEdit      # "Jugar en línea": cómo te ven los demás
var partida := {}
var _equipos: Array = []
var _sala: Sala           # la elección de equipos en curso
var _foco := -1           # la columna de la Sala a la que se agregan los insectos
var _pista: Label
var _fotos := {}          # "tipo_color" -> textura de la foto del insecto (se dibuja una vez)
var _estudio := Node.new()   # donde viven los SubViewport de esas fotos
var _capa := CanvasLayer.new()
var _pantalla: Control
var _camara := Camera3D.new()
var _giro := 0.6
var _volver := Callable()  # adónde lleva Esc en esta pantalla
var _aviso_armas := ""            # explica por qué no se puede quitar la última arma
var _paginas := {}                # pestaña -> su contenido
var _islas := {}             # tipo de mapa -> { nodo, mapa } ya armado
var _semilla := 0            # la misma para todos los tipos, para compararlos
var _estilo_visto := -1      # la que se está mostrando
var _escenario: Node3D       # cielo y sol (cambian con el estilo de dibujo)
var _reloj_azar := 0.0
var _reposo := 0.0          # segundos desde que se abrió el menú
const ESPERA_ISLAS := 4.0   # las otras islas de ejemplo se arman después: al abrir, nada de tirones
var _rotulo_mapa: Label      # describe el mapa que se está mostrando
var _previa_mapa: TextureRect
var _mapa_a_la_vista := false  # el panel va abajo y la isla arriba
var _lejania := 0.0            # 0: cámara cerca, entre el pasto (fondo del menú); 1: la isla entera
# En línea (abrir_en_red): las mismas pantallas, con lo que diga la sala de la red.
var red: Node = null
var _anfitrion_red := false
var _direcciones_red := ""     # lo que el anfitrión le dicta a sus amigos para conectarse
var _problema_red := false     # algo falló: se muestra eso y ya no se dibuja la sala


static func por_defecto() -> Dictionary:
	return {
		"jugadores": [{"bot": false, "nivel": 1, "color": 0}, {"bot": true, "nivel": 1, "color": 1}],
		"armas": Config.ARMAS_ACTIVAS.map(func(_a: bool) -> bool: return true), "insectos": 3, "vida": 100, "segundos": 30,
		"usos": Config.USOS_NORMALES.duplicate(),
		"mapa": 1, "tnt": true, "final": "agua", "agua": Config.AGUA_AUTO, "cada": 60,
	}


func _ready() -> void:
	add_child(_estudio)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	Sonidos.musica("menu")
	partida = (ultima if not ultima.is_empty() else por_defecto()).duplicate(true)
	Config.usar_colores(_colores())
	Config.ANCHO = LADO_FONDO
	_semilla = randi()
	InsectoVista.redondo = Ajustes.jardin()
	_escenario = Escenario.new()
	add_child(_escenario)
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
	# De fondo, la cámara va cerca y baja, así el paisaje llena la pantalla alrededor del panel.
	# Al elegir el mapa se aleja para mostrar la isla entera.
	_lejania = lerpf(_lejania, 1.0 if _mapa_a_la_vista else 0.0, 1.0 - exp(-4.0 * delta))
	var radio := lerpf(23.0, 48.0, _lejania)
	_camara.position = centro + Vector3(sin(_giro) * radio, lerpf(11.0, 34.0, _lejania), cos(_giro) * radio)
	_camara.look_at(centro + Vector3.UP * lerpf(1.5, 0.0, _lejania))
	_camara.v_offset = lerpf(_camara.v_offset, -15.0 if _mapa_a_la_vista else 0.0, 1.0 - exp(-8.0 * delta))
	_actualizar_fondo(delta)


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
	if Ajustes.jardin():
		var jardin := JardinVista.new(mapa)
		jardin.por_cuadro = por_cuadro
		nodo.add_child(jardin)
	else:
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


# Se cambió el estilo de dibujo en Ajustes: la isla del fondo, el cielo y los insectos se rehacen.
func _cambiar_estilo_dibujo() -> void:
	InsectoVista.redondo = Ajustes.jardin()
	_escenario.queue_free()
	_escenario = Escenario.new()
	add_child(_escenario)
	for isla: Dictionary in _islas.values():
		isla.nodo.queue_free()
	_islas.clear()
	var estilo := _estilo_visto
	_estilo_visto = -1
	_mostrar_mapa(maxi(estilo, 0))


# Prepara las que faltan, de a una y sin apuro.
func _preparar_islas() -> void:
	for isla: Dictionary in _islas.values():
		if not isla.mapa.trozos_sucios.is_empty():
			return
	for estilo in Mapa.Estilo.AL_AZAR:
		if not _islas.has(estilo):
			_crear_isla(estilo, 1)   # un trozo por cuadro: tarda un poco más pero no se nota
			return


# El fondo muestra el tipo elegido; con "Al azar" va pasando por todos.
func _actualizar_fondo(delta: float) -> void:
	_reposo += delta
	if _reposo >= ESPERA_ISLAS or _mapa_a_la_vista:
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

## La pantalla de inicio: el nombre y la frase, el botón grande, las tres formas de jugar en fila
## y abajo la versión con Ajustes y Salir como íconos.
func _inicio() -> void:
	var columna := _nueva_pantalla("INSECT OPS", Estilo.AMARILLO, 64)
	# El logo: la cara del insecto (la de la bandera) junto al nombre.
	var nombre: Control = columna.get_child(0)
	columna.remove_child(nombre)
	var logo := HBoxContainer.new()
	logo.alignment = BoxContainer.ALIGNMENT_CENTER
	logo.add_theme_constant_override("separation", 14)
	logo.add_child(Iconos.poner(TextureRect.new(), "antena", 76))
	logo.add_child(nombre)
	columna.add_child(logo)
	columna.move_child(logo, 0)
	var frase := Estilo.encabezado("Insectos en guerra por la isla", 15, Estilo.GRIS)
	frase.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	columna.add_child(frase)
	var aire := Control.new()   # separa el título de los botones
	aire.custom_minimum_size.y = 16
	columna.add_child(aire)
	var opciones := VBoxContainer.new()
	opciones.add_theme_constant_override("separation", 10)
	opciones.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	opciones.custom_minimum_size.x = 600
	columna.add_child(opciones)
	opciones.add_child(_boton("rapida", "Partida rápida", _partida_rapida, 28))
	opciones.add_child(_texto(_resumen(), 15, GRIS))
	var aire_modos := Control.new()
	aire_modos.custom_minimum_size.y = 4
	opciones.add_child(aire_modos)
	var modos := HBoxContainer.new()
	modos.add_theme_constant_override("separation", 10)
	opciones.add_child(modos)
	modos.add_child(_baldosa("historia", "Historia", "bandera", abrir_historia))
	modos.add_child(_baldosa("nueva", "Nueva partida", "bazuca", _jugadores))
	modos.add_child(_baldosa("en_linea", "En línea", "antena", _en_linea))
	modos.add_child(_baldosa("tutorial", "Tutorial", "diana", func() -> void: comenzar.emit(Tutorial.opciones())))
	opciones.add_child(_separador())
	var pie := HBoxContainer.new()
	pie.add_theme_constant_override("separation", 8)
	opciones.add_child(pie)
	# La versión y la etapa se cambian en project.godot (ver CHANGELOG.md).
	var version := _texto(version_visible(), 14, Color(0.45, 0.49, 0.56))
	version.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	version.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pie.add_child(version)
	var trofeos := _boton("trofeos", "Trofeos %d/%d" % [Trofeos.cuantos_ganados(), Trofeos.LISTA.size()], abrir_trofeos, 16)
	trofeos.icon = Iconos.grande("trofeo", 24)
	trofeos.custom_minimum_size.y = 44
	pie.add_child(trofeos)
	pie.add_child(_boton_icono("ajustes", "engranaje", "Ajustes", _ver_ajustes))
	pie.add_child(_boton_icono("salir", "apagar", "Salir del juego", func() -> void: get_tree().quit()))


# Una forma de jugar: ícono arriba y nombre abajo; todas van del mismo ancho.
func _baldosa(nombre: String, texto: String, icono: String, accion: Callable) -> Button:
	var b := _boton(nombre, texto, accion, 19)
	b.icon = Iconos.grande(icono, 96)   # al doble y se achica: borde limpio
	b.add_theme_constant_override("icon_max_width", 48)
	b.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
	b.add_theme_constant_override("h_separation", 6)
	b.custom_minimum_size = Vector2(0, 112)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return b


# Botón cuadrado solo con ícono; el nombre sale al pasar el mouse.
func _boton_icono(nombre: String, icono: String, ayuda: String, accion: Callable) -> Button:
	var b := _boton(nombre, "", accion, 16)
	b.icon = Iconos.grande(icono, 24)
	b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.custom_minimum_size = Vector2(44, 44)
	b.tooltip_text = ayuda
	return b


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


## El modo historia: capítulos y misiones (ver historia_vista.gd).
func abrir_historia() -> void:
	_limpiar()
	var vista := HistoriaVista.new()
	_capa.add_child(vista)
	_pantalla = vista
	_volver = _inicio
	vista.cerrar.connect(_inicio)
	vista.jugar.connect(func(id: String) -> void: comenzar.emit(Historia.opciones(id)))
	botones.merge(vista.botones)


func abrir_trofeos() -> void:
	_limpiar()
	var vista := TrofeosVista.new()
	_capa.add_child(vista)
	_pantalla = vista
	_volver = _inicio
	vista.cerrar.connect(_inicio)
	botones.merge(vista.botones)


## Deja solo la isla de fondo, sin botones.
func solo_fondo() -> void:
	_limpiar()
	_volver = Callable()


## "Jugar en línea": crear una partida (este computador espera) o unirse a la de un amigo.
## Por ahora con dirección; entre casas distintas, el anfitrión usa un túnel (playit.gg) y pasa esa dirección.
func _en_linea() -> void:
	var columna := _nueva_pantalla("Jugar en línea")
	_volver = _inicio
	columna.custom_minimum_size.x = 600
	var fila_nombre := HBoxContainer.new()
	fila_nombre.add_theme_constant_override("separation", 10)
	columna.add_child(fila_nombre)
	fila_nombre.add_child(_texto("Tu nombre", 18, GRIS))
	campo_nombre = _campo("Para que tus amigos sepan quién eres", mi_nombre())
	campo_nombre.max_length = 12
	fila_nombre.add_child(campo_nombre)
	columna.add_child(_separador())
	columna.add_child(Estilo.encabezado("Crear partida", 15, Estilo.AMARILLO))
	var ayuda := _texto("Tu amigo se conecta a ti. Si están en casas distintas, abre playit.gg con un túnel UDP " \
		+ "al puerto %d y pásale la dirección que te dé." % Red.PUERTO, 15, GRIS)
	ayuda.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	columna.add_child(ayuda)
	var crear := _boton("crear", "Crear partida", func() -> void: en_linea.emit("", _nombre_escrito()), 22)
	Estilo.principal(crear)
	columna.add_child(crear)
	columna.add_child(_separador())
	columna.add_child(Estilo.encabezado("Unirse a un amigo", 15, Estilo.AMARILLO))
	var fila := HBoxContainer.new()
	fila.add_theme_constant_override("separation", 8)
	columna.add_child(fila)
	campo_direccion = _campo("Su dirección, por ejemplo algo.playit.gg:12345", ultima_direccion)
	fila.add_child(campo_direccion)
	var unirse := func() -> void:
		var direccion := campo_direccion.text.strip_edges()
		if direccion != "":
			ultima_direccion = direccion
			en_linea.emit(direccion, _nombre_escrito())
	campo_direccion.text_submitted.connect(func(_t: String) -> void: unirse.call())
	fila.add_child(_boton("unirse", "Unirse", unirse, 22))
	columna.add_child(_separador())
	var atras := HBoxContainer.new()
	atras.alignment = BoxContainer.ALIGNMENT_CENTER
	columna.add_child(atras)
	atras.add_child(_boton("atras", "Atrás", _inicio, 20))


func _campo(ayuda: String, texto: String) -> LineEdit:
	var campo := LineEdit.new()
	campo.placeholder_text = ayuda
	campo.text = texto
	campo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	campo.add_theme_font_size_override("font_size", 18)
	campo.add_theme_stylebox_override("normal", Estilo.panel(8, Estilo.BORDE))
	campo.add_theme_stylebox_override("focus", Estilo.panel(8))
	return campo


# El nombre escrito (se guarda para la próxima vez); vacío, "Jugador".
func _nombre_escrito() -> String:
	var nombre := campo_nombre.text.strip_edges()
	if nombre != mi_nombre():
		var ajustes := ConfigFile.new()
		ajustes.load(Sonidos.AJUSTES)
		ajustes.set_value("en_linea", "nombre", nombre)
		ajustes.save(Sonidos.AJUSTES)
	return nombre if nombre != "" else "Jugador"


## El nombre para jugar en línea que quedó guardado ("" si nunca se escribió).
static func mi_nombre() -> String:
	var ajustes := ConfigFile.new()
	if ajustes.load(Sonidos.AJUSTES) != OK:
		return ""
	return str(ajustes.get_value("en_linea", "nombre", ""))


func _ver_ajustes() -> void:
	_limpiar()
	var ajustes := Ajustes.new()
	_capa.add_child(ajustes)
	_pantalla = ajustes
	var jardin_antes := Ajustes.jardin()
	ajustes.cerrar.connect(func() -> void:
		if Ajustes.jardin() != jardin_antes:
			_cambiar_estilo_dibujo()
		_inicio())
	botones["volver_ajustes"] = ajustes.botones["volver_ajustes"]


func _jugadores() -> void:
	if _empujar_red():
		return
	Config.usar_colores(_colores())
	var columna := _paso(1, "¿Quiénes juegan?")
	_volver = _inicio
	if red != null:
		var ayuda := _texto(_direcciones_red if _anfitrion_red else "El anfitrión arma la partida: tú eliges tu color.",
			13, GRIS)
		ayuda.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ayuda.custom_minimum_size.x = 900
		columna.add_child(ayuda)
	var fichas := GridContainer.new()
	fichas.columns = 4
	fichas.add_theme_constant_override("h_separation", 10)
	fichas.add_theme_constant_override("v_separation", 10)
	columna.add_child(fichas)
	for k in _maximo_jugadores():
		fichas.add_child(_ficha_jugador(k))

	_pie(columna, _inicio, "siguiente", "Siguiente", _reglas)


func _reglas() -> void:
	if _empujar_red():
		return
	var columna := _paso(2, "Reglas de la partida")
	_volver = _jugadores
	_paginas.clear()

	var activas := range(partida.armas.size()).filter(func(k: int) -> bool: return partida.armas[k] and not k in Config.RETIRADAS).size()
	if not partida.get("usos") is Array or partida.usos.size() > Config.USOS_NORMALES.size():
		partida.usos = Config.USOS_NORMALES.duplicate()   # lo guardado que no sirve
	while partida.usos.size() < Config.USOS_NORMALES.size():
		partida.usos.append(Config.USOS_NORMALES[partida.usos.size()])   # armas nuevas: como siempre
	while partida.armas.size() < Config.USOS_NORMALES.size():
		partida.armas.append(true)                       # armas nuevas: encendidas
	if not partida.get("final") in FINALES:              # antes: agua 0 era "nunca"
		partida.final = "nada" if partida.get("agua", 600) == 0 else "agua"
	if not partida.agua in LISTAS.agua[1]:
		partida.agua = Config.AGUA_AUTO
	partida.erase("subita")
	var pestanas := HBoxContainer.new()
	pestanas.alignment = BoxContainer.ALIGNMENT_CENTER
	pestanas.add_theme_constant_override("separation", 0)
	columna.add_child(pestanas)
	for p in [["armas", "Armas · %d de %d" % [activas, partida.armas.size() - Config.RETIRADAS.size()]],
			["reglas", "Reglas · %d insectos, vida %d" % [partida.insectos, partida.vida]],
			["mapa", "Mapa y agua · %s" % Config.NOMBRES_MAPA[partida.mapa] if red == null else "Agua y final"]]:
		var b := Button.new()
		b.text = p[1]
		b.focus_mode = Control.FOCUS_NONE
		b.add_theme_font_size_override("font_size", 17)
		Estilo.pestana(b, p[0] == pestana)
		b.pressed.connect(Sonidos.tocar.bind("clic"))
		b.pressed.connect(_abrir_pestana.bind(p[0]))
		botones["pestana_" + p[0]] = b
		pestanas.add_child(b)

	var cuerpo := MarginContainer.new()
	cuerpo.custom_minimum_size = Vector2(720, 170)
	cuerpo.add_theme_constant_override("margin_top", 6)
	columna.add_child(cuerpo)

	# Armas: fichas que se encienden.
	var armas := VBoxContainer.new()
	armas.add_theme_constant_override("separation", 8)
	var fichas := GridContainer.new()
	fichas.columns = 5   # 10 armas en 2 filas
	fichas.add_theme_constant_override("h_separation", 8)
	fichas.add_theme_constant_override("v_separation", 8)
	fichas.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	armas.add_child(fichas)
	for k in Armas.NOMBRES.size():
		if not k in Config.RETIRADAS:
			fichas.add_child(_ficha_arma(k))
	var pie_armas := HBoxContainer.new()
	pie_armas.alignment = BoxContainer.ALIGNMENT_CENTER
	pie_armas.add_theme_constant_override("separation", 14)
	armas.add_child(pie_armas)
	pie_armas.add_child(_texto(_aviso_armas if _aviso_armas != "" else "Toca un arma para encenderla o apagarla.",
		15, Color(1.0, 0.55, 0.45) if _aviso_armas != "" else GRIS))
	var cantidades := _boton("usos", "Munición…", abrir_usos, 15)
	cantidades.custom_minimum_size = Vector2(0, 32)
	pie_armas.add_child(cantidades)
	_aviso_armas = ""
	_pagina(cuerpo, "armas", armas)

	# Reglas: barras por tramos.
	var reglas := VBoxContainer.new()
	reglas.add_theme_constant_override("separation", 10)
	var tabla := _tabla()
	tabla.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	reglas.add_child(tabla)
	_fila_numero(tabla, "insectos")
	_fila_numero(tabla, "vida")
	_fila_numero(tabla, "segundos")
	var cuantos: int = partida.jugadores.size() * partida.insectos
	var lado := Config.lado_para(cuantos)
	reglas.add_child(_texto("%d insectos en un mapa de %d × %d bloques" % [cuantos, lado, lado], 15, GRIS))
	_pagina(cuerpo, "reglas", reglas)

	# Mapa y agua: a la izquierda la isla vista desde arriba (el fondo queda tapado por el panel).
	var pagina_mapa := HBoxContainer.new()
	pagina_mapa.add_theme_constant_override("separation", 24)
	pagina_mapa.alignment = BoxContainer.ALIGNMENT_CENTER
	if red == null:   # en línea, el mapa se vota en el paso siguiente
		var previa := VBoxContainer.new()
		previa.add_theme_constant_override("separation", 4)
		pagina_mapa.add_child(previa)
		_previa_mapa = TextureRect.new()
		_previa_mapa.custom_minimum_size = Vector2(210, 210)
		_previa_mapa.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_previa_mapa.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		_previa_mapa.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		previa.add_child(_previa_mapa)
		previa.add_child(_texto("Así se ve desde arriba", 13, GRIS))
		_pintar_previa()
	# Tamaño fijo, pensado para el caso con más filas (el agua): al cambiar "Cómo termina" solo
	# cambian las filas de abajo y nada se mueve ni se agranda.
	var mapa_y_agua := VBoxContainer.new()
	mapa_y_agua.add_theme_constant_override("separation", 10)
	mapa_y_agua.alignment = BoxContainer.ALIGNMENT_BEGIN
	mapa_y_agua.custom_minimum_size = Vector2(620, 300)
	pagina_mapa.add_child(mapa_y_agua)
	var terreno := _tabla()
	terreno.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	mapa_y_agua.add_child(terreno)
	if red == null:
		_fila(terreno, "mapa", "Mapa", Config.NOMBRES_MAPA[partida.mapa], _cambiar_mapa)
	_fila(terreno, "final", "Cómo termina", NOMBRES_FINAL[FINALES.find(partida.final)], _cambiar_final)
	# "A los X segundos" para el agua o la muerte súbita; "cada" solo para el agua.
	if partida.final != "nada":
		_fila_lista(terreno, "agua", "Muerte súbita a los" if partida.final == "subita" else "")
	if partida.final == "agua":
		_fila_lista(terreno, "cada")
	terreno.custom_minimum_size.y = 4 * 34 + 3 * 10   # siempre el alto de 4 filas
	for k in range(0, terreno.get_child_count(), terreno.columns):
		terreno.get_child(k).custom_minimum_size.x = 210   # los rótulos, siempre del mismo ancho
	_rotulo_final = _texto(AYUDA_FINAL[FINALES.find(partida.final)], 14, GRIS)
	mapa_y_agua.add_child(_rotulo_final)
	if red == null:
		_rotulo_mapa = _texto(DESCRIPCION_MAPA[partida.mapa], 15, GRIS)
		mapa_y_agua.add_child(_rotulo_mapa)
	var tnt := Button.new()
	tnt.text = "TNT escondida en el mapa: %s" % ("sí" if partida.tnt else "no")
	tnt.add_theme_font_size_override("font_size", 16)
	tnt.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	Estilo.ficha(tnt, partida.tnt)
	tnt.pressed.connect(func() -> void:
		partida.tnt = not partida.tnt
		Sonidos.tocar("clic")
		_reglas())
	botones["tnt"] = tnt
	mapa_y_agua.add_child(tnt)
	_pagina(cuerpo, "mapa", pagina_mapa)

	var hay_personas: bool = partida.jugadores.any(func(j: Dictionary) -> bool: return not j.bot)
	_pie(columna, _jugadores, "jugar", "Elegir insectos" if hay_personas else "Ver equipos", _elegir_insectos)


# La isla de ejemplo del tipo elegido, vista desde arriba.
func _pintar_previa() -> void:
	if _previa_mapa == null or not is_instance_valid(_previa_mapa):
		return
	if not _islas.has(partida.mapa):
		_crear_isla(partida.mapa, 3)
	_previa_mapa.texture = ImageTexture.create_from_image(Radar.imagen_de(_islas[partida.mapa].mapa))


func _pagina(cuerpo: Control, nombre: String, contenido: Control) -> void:
	contenido.visible = nombre == pestana
	cuerpo.add_child(contenido)
	_paginas[nombre] = contenido


func _abrir_pestana(nombre: String) -> void:
	pestana = nombre
	for k: String in _paginas:
		_paginas[k].visible = k == nombre
		Estilo.pestana(botones["pestana_" + k], k == nombre)


# Ficha de un arma: ícono, nombre y si está encendida.
func _ficha_arma(k: int) -> Button:
	var b := Button.new()
	var activa: bool = partida.armas[k]
	b.text = "%s\n%s" % [Armas.NOMBRES[k], ("activa · %s" % texto_usos(partida.usos[k])) if activa else "apagada"]
	b.icon = Iconos.grande(Iconos.DE_ARMA[k], 56)
	b.expand_icon = true
	b.add_theme_constant_override("icon_max_width", 28)
	b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
	b.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	b.custom_minimum_size = Vector2(160, 70)
	b.add_theme_font_size_override("font_size", 15)
	b.focus_mode = Control.FOCUS_NONE
	b.modulate = Color.WHITE if activa else Color(1, 1, 1, 0.75)
	Estilo.ficha(b, activa)
	b.pressed.connect(_marcar_arma.bind(k))
	botones["arma%d" % k] = b
	return b


func _ficha_jugador(k: int) -> PanelContainer:
	var existe: bool = k < partida.jugadores.size()
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(228, 150)
	var fondo := Estilo.tarjeta(Estilo.BORDE, Color(0.09, 0.12, 0.17, 0.95) if existe else Color(0.07, 0.09, 0.13, 0.5))
	fondo.border_width_top = 4
	if existe:
		fondo.border_color = Config.COLORES_EQUIPO[k]
		fondo.border_width_left = 0
		fondo.border_width_right = 0
		fondo.border_width_bottom = 0
	panel.add_theme_stylebox_override("panel", fondo)
	var columna := VBoxContainer.new()
	# Todo parte arriba, así los nombres y selectores quedan a la misma altura en todas las tarjetas.
	# Solo el botón "Agregar" va al centro de su tarjeta vacía.
	columna.alignment = BoxContainer.ALIGNMENT_BEGIN if existe else BoxContainer.ALIGNMENT_CENTER
	panel.add_child(columna)
	if not existe:
		if k == partida.jugadores.size():
			var agregar := _boton("agregar", "+ Agregar jugador", _agregar_jugador, 17)
			agregar.custom_minimum_size = Vector2(170, 0)
			columna.add_child(agregar)
		return panel
	var jugador: Dictionary = partida.jugadores[k]
	var color: Color = Config.COLORES_EQUIPO[k]
	columna.add_theme_constant_override("separation", 5)
	# Arriba: "JUGADOR 1" y, si se puede quitar, una × chica a la derecha.
	var arriba := HBoxContainer.new()
	columna.add_child(arriba)
	var rotulo := Estilo.encabezado("Jugador %d" % [k + 1] if red == null else _nombre_en_red(k), 13, GRIS)
	rotulo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	arriba.add_child(rotulo)
	if partida.jugadores.size() > 2 and (red == null or jugador.bot):   # en línea, solo los bots se quitan
		var quitar := _boton("quitar_jugador%d" % k, "×", _quitar_jugador.bind(k), 16)
		quitar.custom_minimum_size = Vector2(26, 22)
		quitar.tooltip_text = "Quitar jugador"
		Estilo.flecha(quitar)
		quitar.add_theme_color_override("font_color", GRIS)
		arriba.add_child(quitar)
	columna.add_child(_selector("color%d" % k, Config.NOMBRES_EQUIPO[k], _cambiar_color.bind(k), color))
	if red == null:
		columna.add_child(_selector("control%d" % k, "Bot" if jugador.bot else "Persona", _cambiar_control.bind(k)))
	else:   # en línea, cada persona es alguien conectado: no se vuelve bot
		columna.add_child(_texto("Bot" if jugador.bot else "Persona en línea", 17, Color.WHITE if jugador.bot else GRIS))
	if jugador.bot:
		columna.add_child(_selector("nivel%d" % k, Config.NIVELES[jugador.nivel], _cambiar_nivel.bind(k)))
	return panel


# Un valor que se cambia con las flechas. `fondo` pinta la casilla del valor.
func _selector(nombre: String, valor: String, accion: Callable, fondo := Color(0, 0, 0, 0)) -> HBoxContainer:
	var fila := HBoxContainer.new()
	fila.alignment = BoxContainer.ALIGNMENT_CENTER
	fila.add_theme_constant_override("separation", 4)
	fila.add_child(_flecha(nombre + "_menos", "◀", accion.bind(-1)))
	var casilla := PanelContainer.new()
	casilla.custom_minimum_size = Vector2(114, 0)
	var caja := Estilo.tarjeta(fondo if fondo.a > 0.0 else Estilo.BORDE,
		fondo if fondo.a > 0.0 else Color(0.05, 0.07, 0.1, 0.9))
	caja.set_content_margin_all(3)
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
	if red != null:
		red.pedir_sala({"que": "color", "k": k, "color": color})
		return
	for otro: Dictionary in partida.jugadores:
		if otro.color == color:
			otro.color = partida.jugadores[k].color
	partida.jugadores[k].color = color
	_jugadores()


# Con `tramos`, una barra donde cada tramo vale lo mismo y se cuenta desde cero. Los tramos bajo
# `minimo` se ven fijos (más apagados) y no se pueden tocar.
func _fila(tabla: GridContainer, clave: String, nombre: String, valor: String, accion: Callable,
		tramos := [], actual := -1, minimo := 0) -> void:
	var rotulo := _texto(nombre, 17, GRIS)
	rotulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	tabla.add_child(rotulo)
	tabla.add_child(_flecha(clave + "_menos", "◀", accion.bind(-1)))
	var medio := HBoxContainer.new()
	medio.add_theme_constant_override("separation", 4)
	medio.alignment = BoxContainer.ALIGNMENT_CENTER
	medio.custom_minimum_size.x = 300
	if tramos.is_empty():
		var t := _texto(valor, 19)
		t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		medio.add_child(t)
	else:
		var ancho := clampi(240 / tramos.size() - 4, 14, 40)
		for n in tramos.size():
			var b := Button.new()
			b.custom_minimum_size = Vector2(ancho, 12)
			b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			b.focus_mode = Control.FOCUS_NONE
			b.tooltip_text = str(tramos[n])
			if tramos[n] <= minimo:   # hasta el mínimo, incluido, no se puede tocar
				Estilo.tramo(b, true, Estilo.AMARILLO.darkened(0.55))
				b.mouse_filter = Control.MOUSE_FILTER_IGNORE
				b.tooltip_text = "No baja de %d" % minimo
			else:
				Estilo.tramo(b, n <= actual)
				b.pressed.connect(Sonidos.tocar.bind("clic"))
				b.pressed.connect(accion.bind(n - actual))
			botones["%s_tramo%d" % [clave, n]] = b
			medio.add_child(b)
	tabla.add_child(medio)
	tabla.add_child(_flecha(clave + "_mas", "▶", accion.bind(1)))
	if not tramos.is_empty():
		var t := _texto(valor, 19)
		t.custom_minimum_size.x = 70
		tabla.add_child(t)
	else:
		tabla.add_child(Control.new())


func _agregar_jugador() -> void:
	if partida.jugadores.size() < _maximo_jugadores():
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


static func texto_usos(usos: int) -> String:
	return "∞" if usos < 0 else str(usos)


## La ventana "Munición": cuántas veces puede usar cada jugador cada arma en la
## partida (∞: sin límite). Con "Todo ∞" y una sola arma encendida, sale una partida de puro eso.
func abrir_usos() -> void:
	var fondo := ColorRect.new()
	fondo.color = Color(0, 0, 0, 0.55)
	fondo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fondo.mouse_filter = Control.MOUSE_FILTER_STOP
	_capa.add_child(fondo)
	_ventana_usos = fondo
	var centro := CenterContainer.new()
	centro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fondo.add_child(centro)
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", Estilo.panel(20))
	centro.add_child(panel)
	var columna := VBoxContainer.new()
	columna.add_theme_constant_override("separation", 8)
	panel.add_child(columna)
	columna.add_child(_texto("Munición", 26))
	columna.add_child(_texto("Cuántas veces puede usar cada arma cada jugador en la partida", 14, GRIS))
	var grilla := GridContainer.new()
	grilla.columns = 2
	grilla.add_theme_constant_override("h_separation", 24)
	grilla.add_theme_constant_override("v_separation", 6)
	columna.add_child(grilla)
	for k in Armas.NOMBRES.size():
		if not k in Config.RETIRADAS:
			grilla.add_child(_fila_usos(k))
	var fila := HBoxContainer.new()
	fila.alignment = BoxContainer.ALIGNMENT_CENTER
	fila.add_theme_constant_override("separation", 10)
	columna.add_child(fila)
	for b in [["usos_normal", "Como siempre", func() -> void: partida.usos = Config.USOS_NORMALES.duplicate()],
			["usos_infinito", "Todo ∞", func() -> void: partida.usos = Config.USOS_NORMALES.map(func(_u: int) -> int: return -1)],
			["usos_listo", "Listo", Callable()]]:
		var boton := _boton(b[0], b[1], _cerrar_usos.bind(b[2], b[0] != "usos_listo"), 17)
		fila.add_child(boton)


func _fila_usos(k: int) -> HBoxContainer:
	var fila := HBoxContainer.new()
	fila.add_theme_constant_override("separation", 6)
	var icono := TextureRect.new()
	icono.texture = Iconos.grande(Iconos.DE_ARMA[k], 52)
	icono.custom_minimum_size = Vector2(26, 26)
	icono.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icono.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	fila.add_child(icono)
	var nombre := _texto(Armas.NOMBRES[k], 16, Color.WHITE if partida.armas[k] else GRIS)
	nombre.custom_minimum_size.x = 170   # el nombre más largo cabe: los − y + quedan en columna
	nombre.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	fila.add_child(nombre)
	var valor := _texto(texto_usos(partida.usos[k]), 18, Estilo.AMARILLO)
	valor.custom_minimum_size.x = 34
	for s in [[-1, "−"], [1, "+"]]:
		var b := _boton("usos%d_%s" % [k, "menos" if s[0] < 0 else "mas"], s[1], _cambiar_usos.bind(k, s[0], valor), 18)
		b.custom_minimum_size = Vector2(34, 30)
		fila.add_child(b)
		if s[0] < 0:
			fila.add_child(valor)
	return fila


## − y + recorren 1, 2, 3, 4, 5, 6, 8, 10 y ∞ (desde ∞, + vuelve a 1).
func _cambiar_usos(k: int, sentido: int, valor: Label) -> void:
	var i := USOS_ELEGIBLES.find(partida.usos[k])
	if i < 0:
		i = USOS_ELEGIBLES.size() - 1
	partida.usos[k] = USOS_ELEGIBLES[posmod(i + sentido, USOS_ELEGIBLES.size())]
	valor.text = texto_usos(partida.usos[k])


func _cerrar_usos(antes: Callable, reabrir := false) -> void:
	if antes.is_valid():
		antes.call()
	_reglas()   # limpia la pantalla y con ella esta ventana
	if reabrir:
		abrir_usos()


func _marcar_arma(k: int) -> void:
	# Siempre tiene que quedar al menos un arma (dejar TNT sola no basta: no la hace explotar).
	var quedan: Array = partida.armas.duplicate()
	quedan[k] = not quedan[k]
	Sonidos.tocar("clic")
	if hay_arma(quedan):
		partida.armas[k] = quedan[k]
	else:
		_aviso_armas = "Deja al menos un arma"
	_reglas()


## ¿Queda al menos un arma encendida? Las retiradas (Config.RETIRADAS) no cuentan.
static func hay_arma(armas: Array) -> bool:
	for k in armas.size():
		if armas[k] and not k in Config.RETIRADAS:
			return true
	return false


func _cambiar(sentido: int, clave: String) -> void:
	var o: Array = OPCIONES[clave]
	partida[clave] = clampi(partida[clave] + sentido * o[3], o[1], o[2])
	_reglas()


func _cambiar_mapa(sentido: int) -> void:
	partida.mapa = posmod(partida.mapa + sentido, Config.NOMBRES_MAPA.size())
	_reglas()


func _cambiar_final(sentido: int) -> void:
	partida.final = FINALES[posmod(FINALES.find(partida.final) + sentido, FINALES.size())]
	_reglas()


func _cambiar_lista(sentido: int, clave: String) -> void:
	var valores: Array = LISTAS[clave][1]
	partida[clave] = valores[clampi(valores.find(partida[clave]) + sentido, 0, valores.size() - 1)]
	_reglas()


# --- Elección de insectos ---

func _elegir_insectos() -> void:
	ultima = partida.duplicate(true)
	Config.VIDA_BASE = partida.vida
	_sala = Sala.new(partida.jugadores, partida.insectos)
	_foco = _sala.siguiente_pendiente(Sala.LOCAL)
	if _foco < 0:
		_batalla()   # solo bots: directo a ver los equipos
	else:
		_vista_sala()


## La Sala: una columna por jugador, todas a la vista. Se toca una columna y después los
## insectos que quiere; cada persona marca "¡Listo!" cuando completa su equipo.
func _vista_sala() -> void:
	var columna := _paso(3 if red == null else 4, "Elijan sus insectos")
	_volver = _reglas
	columna.add_theme_constant_override("separation", 8)
	var pista := "Elige para %s: toca un insecto para agregarlo" % Config.NOMBRES_EQUIPO[_foco] if _foco >= 0 \
		else "Todos listos: ¡a la batalla!"
	if red != null:
		pista = "Elige tus insectos: toca uno para agregarlo; después, ¡Listo!"
	_pista = _texto(pista, 14, GRIS)
	columna.add_child(_pista)

	# Los insectos para elegir, en una fila.
	var catalogo := HBoxContainer.new()
	catalogo.alignment = BoxContainer.ALIGNMENT_CENTER
	catalogo.add_theme_constant_override("separation", 6)
	columna.add_child(catalogo)
	var se_puede := _foco >= 0 and not _sala.completo(_foco)
	var apretado := _sala.jugadores.size() > 4   # dos filas de equipos: todo más bajo para que quepa
	for tipo in Config.NOMBRES.size():
		var b := _boton("tipo%d" % tipo, "", _agregar.bind(tipo), 14)
		b.custom_minimum_size = Vector2(112, 112 if apretado else 136)
		b.disabled = not se_puede
		b.tooltip_text = "%s · Vida %d\n%s" % [Config.NOMBRES[tipo], Config.vida_de(tipo), DESCRIPCIONES[tipo]]
		var adentro := VBoxContainer.new()
		adentro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		adentro.add_theme_constant_override("separation", 0)
		adentro.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(adentro)
		adentro.add_child(_foto_insecto(tipo, maxi(_foco, 0), Vector2(104, 42 if apretado else 66)))
		var nombre := _texto(Config.NOMBRES[tipo], 14)
		nombre.mouse_filter = Control.MOUSE_FILTER_IGNORE
		adentro.add_child(nombre)
		adentro.add_child(_vida_en_ficha(tipo))
		var habilidad := _texto(Config.NOMBRES_HABILIDAD[tipo], 12, Estilo.AMARILLO)   # su habilidad (tecla Q)
		habilidad.mouse_filter = Control.MOUSE_FILTER_IGNORE
		habilidad.clip_text = true
		adentro.add_child(habilidad)
		b.mouse_entered.connect(func() -> void:
			_pista.text = "%s · Vida %d · %s" % [Config.NOMBRES[tipo], Config.vida_de(tipo), DESCRIPCIONES[tipo]])
		b.mouse_exited.connect(func() -> void: _pista.text = pista)
		catalogo.add_child(b)

	# Una columna por jugador.
	var tabla := GridContainer.new()
	tabla.columns = mini(_sala.jugadores.size(), 4)
	tabla.add_theme_constant_override("h_separation", 8)
	tabla.add_theme_constant_override("v_separation", 8)
	tabla.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	columna.add_child(tabla)
	for k in _sala.jugadores.size():
		tabla.add_child(_columna_jugador(k))

	_pie(columna, _reglas, "batalla", "¡A la batalla!", _batalla)
	if botones.has("batalla"):   # en línea, solo lo tiene el anfitrión
		botones["batalla"].disabled = not _sala.todos_listos()


func _columna_jugador(k: int) -> Control:
	var j: Dictionary = _sala.jugadores[k]
	var color := Estilo.legible(Config.COLORES_EQUIPO[k])
	var enfocada := k == _foco
	var panel := PanelContainer.new()
	var caja := Estilo.tarjeta(color if enfocada else Estilo.BORDE,
		Color(0.13, 0.16, 0.22, 0.98) if enfocada else Color(0.09, 0.12, 0.17, 0.95))
	caja.border_width_top = 4
	caja.border_color = color if enfocada else Color(color, 0.55)
	caja.set_content_margin_all(8)
	panel.add_theme_stylebox_override("panel", caja)
	panel.custom_minimum_size = Vector2(228, 0)
	var dentro := VBoxContainer.new()
	dentro.add_theme_constant_override("separation", 6)
	panel.add_child(dentro)

	# Arriba: el nombre (tocarlo elige esta columna) y si es persona o bot.
	var titulo := _boton("columna%d" % k, "%s · %s" % [Config.NOMBRES_EQUIPO[k],
		"Bot " + Config.NIVELES[j.nivel].to_lower() if j.bot else ("Persona" if red == null else _nombre_en_red(k))],
		_enfocar.bind(k), 15)
	titulo.custom_minimum_size = Vector2(0, 26)
	Estilo.flecha(titulo)
	titulo.add_theme_color_override("font_color", color)
	titulo.add_theme_color_override("font_hover_color", color.lightened(0.3))
	titulo.disabled = j.bot
	titulo.add_theme_color_override("font_disabled_color", color)
	dentro.add_child(titulo)

	# Los elegidos, como tarjetas con su foto y número; lo que falta, punteado.
	var fila := HBoxContainer.new()
	fila.alignment = BoxContainer.ALIGNMENT_CENTER
	fila.add_theme_constant_override("separation", 4)
	dentro.add_child(fila)
	var lado := 44 if _sala.insectos >= 4 or _sala.jugadores.size() > 4 else 64
	for n in _sala.insectos:
		if n < j.equipo.size():
			var b := Button.new()
			b.custom_minimum_size = Vector2(lado, lado)
			b.focus_mode = Control.FOCUS_NONE
			b.tooltip_text = Config.NOMBRES[j.equipo[n]] + ("" if j.bot else "\nToca para quitarlo")
			b.disabled = j.bot
			var tarjeta := Estilo.tarjeta(Color(color, 0.8), Color(0.05, 0.07, 0.1))
			tarjeta.set_content_margin_all(2)
			for estado in ["normal", "hover", "pressed", "disabled", "focus"]:
				b.add_theme_stylebox_override(estado, tarjeta)
			var foto := _foto_insecto(j.equipo[n], k, Vector2(lado - 4, lado - 4))
			foto.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			foto.offset_left = 2
			foto.offset_top = 2
			foto.offset_right = -2
			foto.offset_bottom = -2
			b.add_child(foto)
			var numero := _texto(str(n + 1), 12, Color.WHITE)
			numero.add_theme_constant_override("outline_size", 4)
			numero.add_theme_color_override("font_outline_color", Color.BLACK)
			numero.position = Vector2(4, 0)
			numero.mouse_filter = Control.MOUSE_FILTER_IGNORE
			b.add_child(numero)
			b.pressed.connect(Sonidos.tocar.bind("clic"))
			b.pressed.connect(_quitar.bind(k, n))
			botones["quitar%d_%d" % [k, n]] = b
			fila.add_child(b)
		else:
			var vacio := PanelContainer.new()
			vacio.custom_minimum_size = Vector2(lado, lado)
			var punteado := Estilo.tarjeta(Color(color, 0.35), Color(0, 0, 0, 0.15))
			vacio.add_theme_stylebox_override("panel", punteado)
			var mas := _texto("+", 20, Color(color, 0.5))
			mas.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			vacio.add_child(mas)
			fila.add_child(vacio)

	# Abajo: ¡Listo! (las personas) o que el bot ya está listo.
	if j.bot:
		dentro.add_child(_texto("Listo (equipo al azar)", 13, GRIS))
	else:
		# Tres caras: falta elegir (gris, dice cuántos), se puede (amarillo, como los botones principales)
		# y ya listo (ficha encendida). Así se nota que hay que apretarlo para seguir.
		var faltan: int = _sala.insectos - _sala.jugadores[k].equipo.size()
		var texto := "✓ ¡Listo!" if j.listo else ("¡Listo!" if faltan <= 0 else "Elige %d más" % faltan)
		var listo := _boton("listo%d" % k, texto, _marcar_listo.bind(k), 17)
		listo.custom_minimum_size = Vector2(0, 30 if _sala.jugadores.size() > 4 else 36)
		if j.listo:
			Estilo.ficha(listo, true)
		elif faltan <= 0:
			Estilo.principal(listo)
		else:
			Estilo.ficha(listo, false)
		listo.disabled = not _sala.completo(k)
		dentro.add_child(listo)
	return panel


func _enfocar(k: int) -> void:
	if red != null:
		return   # en línea, cada uno solo su columna
	_foco = k
	_vista_sala()


func _agregar(tipo: int) -> void:
	if red != null:
		red.pedir_sala({"que": "elegir", "tipo": tipo})
		return
	if _sala.elegir(Sala.LOCAL, _foco, tipo):
		_vista_sala()


func _quitar(k: int, cual: int) -> void:
	if red != null:
		red.pedir_sala({"que": "quitar", "cual": cual})
		return
	if _sala.quitar(Sala.LOCAL, k, cual):
		_foco = k
		_vista_sala()


func _marcar_listo(k: int) -> void:
	if red != null:
		red.pedir_sala({"que": "listo"})
		return
	_sala.marcar_listo(Sala.LOCAL, k, not _sala.jugadores[k].listo)
	if _sala.jugadores[k].listo:
		_foco = _sala.siguiente_pendiente(Sala.LOCAL, k)   # pasa a la siguiente persona que falte
		Sonidos.tocar("turno")
	else:
		_foco = k
	_vista_sala()


## ¡A la batalla!: todos los equipos frente a frente, antes de jugar.
func _batalla() -> void:
	var columna := _nueva_pantalla("¡A la batalla!", Estilo.AMARILLO, 34, "Todo listo · Así quedan los equipos")
	_mapa_a_la_vista = true
	_pantalla.anchor_top = ARRIBA_PASO
	(columna.get_parent() as Control).custom_minimum_size = PANEL_PASO
	var hay_personas := _sala.jugadores.any(func(j: Dictionary) -> bool: return not j.bot)
	_volver = _vista_sala if hay_personas else _reglas
	var cuantos := _sala.jugadores.size()
	var tabla := GridContainer.new()
	tabla.columns = mini(cuantos, 4)
	tabla.add_theme_constant_override("h_separation", 10)
	tabla.add_theme_constant_override("v_separation", 10)
	tabla.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	columna.add_child(tabla)
	var tam := Vector2(92, 64) if cuantos <= 4 else Vector2(50, 40)
	for k in cuantos:
		var j: Dictionary = _sala.jugadores[k]
		var color := Estilo.legible(Config.COLORES_EQUIPO[k])
		var panel := PanelContainer.new()
		var caja := Estilo.tarjeta(Color(color, 0.5), Color(0.09, 0.12, 0.17, 0.95))
		caja.border_width_top = 5
		caja.border_color = color
		caja.set_content_margin_all(8)
		panel.add_theme_stylebox_override("panel", caja)
		panel.custom_minimum_size = Vector2(226, 0)
		var dentro := VBoxContainer.new()
		dentro.add_theme_constant_override("separation", 4)
		panel.add_child(dentro)
		dentro.add_child(_texto(Config.NOMBRES_EQUIPO[k], 22, color))
		dentro.add_child(_texto(("Bot " + Config.NIVELES[j.nivel].to_lower()) if j.bot
			else ("Persona" if red == null else _nombre_en_red(k)), 13, GRIS))
		var fotos := GridContainer.new()
		fotos.columns = 2 if cuantos <= 4 else 4   # con muchos jugadores, en una sola fila
		fotos.add_theme_constant_override("h_separation", 4)
		fotos.add_theme_constant_override("v_separation", 4)
		fotos.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		dentro.add_child(fotos)
		for tipo: int in j.equipo:
			var una := VBoxContainer.new()
			una.add_theme_constant_override("separation", 0)
			una.add_child(_foto_insecto(tipo, k, tam))
			if cuantos <= 4:
				una.add_child(_texto(Config.NOMBRES[tipo], 12, Color(0.85, 0.87, 0.9)))
			else:
				una.tooltip_text = Config.NOMBRES[tipo]
			fotos.add_child(una)
		tabla.add_child(panel)
		# Entran de a una.
		panel.modulate.a = 0.0
		var entrada := create_tween()
		entrada.tween_interval(0.08 * k)
		entrada.tween_property(panel, "modulate:a", 1.0, 0.25)
		entrada.tween_callback(Sonidos.tocar.bind("golpe"))
	_pie(columna, _volver, "jugar", "¡Jugar!", _empezar)


func _empezar() -> void:
	_equipos = _sala.equipos()
	_armar()


## Una foto fija de un insecto con el color del jugador `k`. Cada foto se dibuja una sola vez
## y se reutiliza (en la Sala puede haber 40 a la vez).
func _foto_insecto(tipo: int, k: int, tam: Vector2) -> TextureRect:
	var clave := "%d_%s" % [tipo, Config.COLORES_EQUIPO[k].to_html()]
	if not _fotos.has(clave):
		var vista := SubViewport.new()
		vista.size = Vector2i(208, 144)
		vista.render_target_update_mode = SubViewport.UPDATE_ONCE
		_estudio.add_child(vista)
		Retrato.armar(vista, tipo, k, Vector3(0, 1.3, -2.4), Vector3(0, 0.38, 0), 36.0)
		_fotos[clave] = vista.get_texture()
	var foto := TextureRect.new()
	foto.texture = _fotos[clave]
	foto.custom_minimum_size = tam
	foto.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	foto.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	foto.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR   # se achica suave (sin, se veía pixelada)
	foto.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return foto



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


# --- En línea: los mismos pasos, armados entre todos ---
# La sala (sala_red.gd) la guarda el anfitrión. Cada vez que cambia, todos dibujan el paso en que va
# con las mismas funciones de "Nueva partida". El anfitrión cambia reglas y bots como en su menú y
# manda la partida (_empujar_red); cada uno elige su color, vota y arma su propia columna.

## Abre las pantallas de "Nueva partida" en línea. `direcciones`: lo que el anfitrión dicta a sus amigos.
func abrir_en_red(la_red: Node, anfitrion: bool, direcciones := "") -> void:
	red = la_red
	_anfitrion_red = anfitrion
	_direcciones_red = direcciones
	red.sala_cambio.connect(func(_s: Dictionary) -> void: _sala_en_red())
	_sala_en_red()


## Algo falló (no se pudo conectar, el anfitrión cerró): se dice, con un botón para volver.
func problema_en_red(texto: String) -> void:
	_problema_red = true
	var columna := _nueva_pantalla("Jugar en línea")
	columna.custom_minimum_size.x = 600
	var aviso := _texto(texto, 20, Color(1.0, 0.55, 0.45))
	aviso.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	columna.add_child(aviso)
	var volver := _boton("volver_red", "Volver al menú", func() -> void: salir_red.emit(), 20)
	volver.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	columna.add_child(volver)
	_volver = func() -> void: salir_red.emit()


# Dibuja el paso en que va la sala, con la partida que trae.
func _sala_en_red() -> void:
	if red == null or _problema_red:
		return
	var s: Dictionary = red.sala
	if s.is_empty() or red.multiplayer.multiplayer_peer == null or SalaRed.lugar_de(s, red.mi_id()) < 0:
		var columna := _nueva_pantalla("Jugar en línea")
		columna.add_child(_texto("Conectando…", 20, GRIS))
		var volver := _boton("volver_red", "Volver al menú", func() -> void: salir_red.emit(), 20)
		volver.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		columna.add_child(volver)
		_volver = func() -> void: salir_red.emit()
		return
	# Si el anfitrión tiene abierta "Munición", no pierde lo que lleva: se vuelve a abrir igual.
	var usos_abiertos: Variant = partida.usos.duplicate() if _anfitrion_red and is_instance_valid(_ventana_usos) else null
	partida = s.partida.duplicate(true)
	Config.usar_colores(_colores())
	match s.paso:
		"jugadores":
			_jugadores()
		"reglas":
			_reglas()
		"mapa":
			_votar_mapa()
		"insectos", "batalla":
			_sala_desde_red()
			if s.paso == "insectos":
				_vista_sala()
			else:
				_batalla()
	_volver = func() -> void: salir_red.emit()
	_bloquear_ajeno()
	if usos_abiertos != null and s.paso == "reglas":
		partida.usos = usos_abiertos
		abrir_usos()


# El anfitrión, al cambiar algo en su menú, lo manda a todos; la sala nueva vuelve y se dibuja.
# Devuelve si mandó (y entonces no hay que dibujar ahora).
func _empujar_red() -> bool:
	if red == null or not _anfitrion_red or _problema_red or red.sala.is_empty() or partida == red.sala.partida:
		return false
	red.pedir_sala({"que": "partida", "partida": partida.duplicate(true)})
	return true


func _maximo_jugadores() -> int:
	return MAXIMO_JUGADORES if red == null else SalaRed.MAXIMO


# Cómo se ve cada uno en línea: su nombre (y "tú" el propio).
func _nombre_en_red(k: int) -> String:
	var j: Dictionary = partida.jugadores[k]
	if j.bot:
		return "Bot"
	return j.nombre + (" (tú)" if j.dueno == red.mi_id() else "")


# La elección de insectos con lo que trae la sala: cada columna es de su dueño.
func _sala_desde_red() -> void:
	_sala = Sala.new([], partida.insectos)
	for j: Dictionary in partida.jugadores:
		_sala.jugadores.append({"dueno": str(j.dueno), "bot": j.bot, "nivel": j.nivel, "equipo": j.equipo.duplicate(),
			"listo": j.listo, "voto": -1})
	_foco = SalaRed.lugar_de(red.sala, red.mi_id())


## Solo en línea: todos votan el mapa (los bots ya votaron). Al seguir, gana el más votado; si empatan,
## sale uno de ellos.
func _votar_mapa() -> void:
	var columna := _paso(3, "Voten el mapa")
	var yo := SalaRed.lugar_de(red.sala, red.mi_id())
	var mi_voto: int = partida.jugadores[yo].voto
	if mi_voto >= 0:
		partida.mapa = mi_voto   # de fondo, la isla que votaste
	var ayuda := _texto("Toca el mapa que quieres. Gana el que tenga más votos; si empatan, sale uno de ellos.", 14, GRIS)
	columna.add_child(ayuda)
	var votos := SalaRed.conteo(red.sala)
	var grilla := GridContainer.new()
	grilla.columns = 4
	grilla.add_theme_constant_override("h_separation", 10)
	grilla.add_theme_constant_override("v_separation", 10)
	grilla.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	columna.add_child(grilla)
	for m in Config.NOMBRES_MAPA.size():
		var b := _boton("voto%d" % m, "%s\n%s" % [Config.NOMBRES_MAPA[m],
			"sin votos" if votos[m] == 0 else ("1 voto" if votos[m] == 1 else "%d votos" % votos[m])],
			func() -> void: red.pedir_sala({"que": "votar", "mapa": m}), 17)
		b.custom_minimum_size = Vector2(210, 78)
		b.tooltip_text = DESCRIPCION_MAPA[m]
		Estilo.ficha(b, m == mi_voto)
		# Abajo, un punto del color de cada uno que lo votó.
		var puntos := HBoxContainer.new()
		puntos.alignment = BoxContainer.ALIGNMENT_CENTER
		puntos.add_theme_constant_override("separation", 4)
		puntos.mouse_filter = Control.MOUSE_FILTER_IGNORE
		puntos.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
		puntos.offset_top = -14
		puntos.offset_bottom = -5
		b.add_child(puntos)
		for k in partida.jugadores.size():
			if partida.jugadores[k].voto == m:
				var punto := ColorRect.new()
				punto.color = Config.COLORES_EQUIPO[k]
				punto.custom_minimum_size = Vector2(9, 9)
				punto.mouse_filter = Control.MOUSE_FILTER_IGNORE
				puntos.add_child(punto)
		grilla.add_child(b)
	_rotulo_mapa = _texto(DESCRIPCION_MAPA[partida.mapa], 15, GRIS)
	columna.add_child(_rotulo_mapa)
	_pie(columna, Callable(), "", "", Callable())


# Abajo, en línea: el anfitrión lleva los pasos (Atrás y Siguiente); los demás esperan o se van.
func _pie_red(columna: VBoxContainer) -> void:
	var fin := HBoxContainer.new()
	fin.alignment = BoxContainer.ALIGNMENT_CENTER
	fin.add_theme_constant_override("separation", 16)
	_relleno(columna)
	columna.add_child(_separador())
	columna.add_child(fin)
	var paso: String = red.sala.paso
	var i := SalaRed.PASOS.find(paso)
	if not _anfitrion_red:
		fin.add_child(_boton("salir_red", "Salir", func() -> void: salir_red.emit(), 20))
		fin.add_child(_texto("El anfitrión pasa al siguiente paso", 17, GRIS))
		return
	if i == 0:
		fin.add_child(_boton("salir_red", "Cerrar partida", func() -> void: salir_red.emit(), 20))
	else:
		fin.add_child(_boton("atras", "Atrás", func() -> void: red.pedir_sala({"que": "paso", "paso": SalaRed.PASOS[i - 1]}), 20))
	var textos := {"jugadores": ["siguiente", "Siguiente"], "reglas": ["siguiente", "Votar el mapa"],
		"mapa": ["siguiente", "Elegir insectos"], "insectos": ["batalla", "¡A la batalla!"], "batalla": ["jugar", "¡Jugar!"]}
	var seguir := func() -> void:
		if paso == "batalla":
			_guardar_ultima()
			jugar_en_red.emit()
		else:
			red.pedir_sala({"que": "paso", "paso": SalaRed.PASOS[i + 1]})
	var b := _boton(textos[paso][0], textos[paso][1], seguir, 22)
	if paso in ["insectos", "batalla"]:
		b.disabled = not SalaRed.todos_listos(red.sala)
		b.tooltip_text = "Se puede cuando todos marcaron ¡Listo!"
	fin.add_child(b)


# Las reglas del anfitrión quedan para la próxima partida (en línea o no).
func _guardar_ultima() -> void:
	var guardar := (ultima if not ultima.is_empty() else por_defecto()).duplicate(true)
	for clave in SalaRed.REGLAS:
		guardar[clave] = partida[clave]
	ultima = guardar


# En línea, lo que no es tuyo queda a la vista pero no se toca: los invitados solo eligen su color,
# votan y arman su columna; el anfitrión además maneja reglas, pasos y bots.
func _bloquear_ajeno() -> void:
	if red == null:
		return
	var yo := SalaRed.lugar_de(red.sala, red.mi_id())
	var de_alguien := RegEx.create_from_string("^(quitar_jugador|color|nivel|listo|columna|quitar)(\\d+)")
	for nombre: String in botones:
		var b: Button = botones[nombre]
		var hallado := de_alguien.search(nombre)
		var se_puede: bool
		if hallado != null:
			var que := hallado.get_string(1)
			var k := int(hallado.get_string(2))
			var de_bot: bool = k < partida.jugadores.size() and partida.jugadores[k].bot
			se_puede = k == yo and que in ["color", "listo", "columna", "quitar"]
			if _anfitrion_red and que in ["quitar_jugador", "color", "nivel"]:
				se_puede = k == yo or de_bot
		else:
			se_puede = _anfitrion_red or nombre.begins_with("pestana_") or nombre.begins_with("voto") \
				or nombre.begins_with("tipo") or nombre in ["salir_red", "volver_red"]
		if not se_puede:
			b.disabled = true


# --- Piezas ---

func _limpiar() -> void:
	if _pantalla:
		_pantalla.queue_free()
	if is_instance_valid(_ventana_usos):
		_ventana_usos.queue_free()
	_ventana_usos = null
	botones.clear()
	_volver = Callable()
	_rotulo_mapa = null
	_mapa_a_la_vista = false


func _nueva_pantalla(titulo: String, color := Color.WHITE, tamano := 40, paso := "") -> VBoxContainer:
	_limpiar()
	var centro := CenterContainer.new()
	_capa.add_child(centro)
	centro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_pantalla = centro
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", Estilo.panel(22))
	centro.add_child(panel)
	var columna := VBoxContainer.new()
	columna.add_theme_constant_override("separation", 12)
	panel.add_child(columna)
	if paso != "":
		columna.add_child(Estilo.encabezado(paso))
	columna.add_child(_texto(titulo, tamano, color))
	return columna


## Uno de los tres pasos de "Nueva partida": panel de tamaño fijo, en el mismo lugar, con la isla arriba.
func _paso(numero: int, titulo: String, color := Color.WHITE) -> VBoxContainer:
	var columna := _nueva_pantalla(titulo, color, TITULO_PASO, "Paso %d de %d" % [numero, 3 if red == null else 4])
	_mapa_a_la_vista = true
	_pantalla.anchor_top = ARRIBA_PASO
	(columna.get_parent() as Control).custom_minimum_size = PANEL_PASO
	_encajar_paso.call_deferred(_pantalla.get_instance_id())
	return columna


# Si lo de adentro no cabe bajo la isla, el panel sube lo justo (hasta arriba si hace falta),
# para que los botones de abajo siempre se vean.
func _encajar_paso(cual: int) -> void:   # el id: la pantalla puede estar ya borrada
	if not is_instance_valid(_pantalla) or _pantalla.get_instance_id() != cual or _pantalla.get_child_count() == 0:
		return
	var pantalla: Control = _pantalla
	var alto := (pantalla.get_child(0) as Control).get_combined_minimum_size().y
	var vista := pantalla.get_parent_area_size().y
	if vista <= 0.0:
		return
	pantalla.anchor_top = clampf(1.0 - (alto + 12.0) / vista, 0.0, ARRIBA_PASO)


# Empuja lo que venga después (el pie con los botones) al fondo del panel.
func _relleno(columna: VBoxContainer) -> void:
	var relleno := Control.new()
	relleno.size_flags_vertical = Control.SIZE_EXPAND_FILL
	columna.add_child(relleno)


func _separador() -> HSeparator:
	var linea := HSeparator.new()
	var caja := StyleBoxLine.new()
	caja.color = Estilo.BORDE
	caja.thickness = 1
	linea.add_theme_stylebox_override("separator", caja)
	return linea


# Atrás a la izquierda, seguir a la derecha.
func _pie(columna: VBoxContainer, atras: Callable, nombre: String, contenido: String, seguir: Callable) -> void:
	if red != null:
		_pie_red(columna)
		return
	var fin := HBoxContainer.new()
	fin.alignment = BoxContainer.ALIGNMENT_CENTER
	fin.add_theme_constant_override("separation", 16)
	_relleno(columna)
	columna.add_child(_separador())
	columna.add_child(fin)
	fin.add_child(_boton("atras", "Atrás", atras, 20))
	fin.add_child(_boton(nombre, contenido, seguir, 22))


func _tabla() -> GridContainer:
	var tabla := GridContainer.new()
	tabla.columns = 5
	tabla.add_theme_constant_override("h_separation", 8)
	tabla.add_theme_constant_override("v_separation", 10)
	return tabla


func _fila_numero(tabla: GridContainer, clave: String) -> void:
	var o: Array = OPCIONES[clave]
	var valores := range(o[3], o[2] + 1, o[3])   # de a un paso desde cero: todos los tramos valen lo mismo
	_fila(tabla, clave, o[0], str(partida[clave]), _cambiar.bind(clave), valores, valores.find(partida[clave]), o[1])


func _fila_lista(tabla: GridContainer, clave: String, rotulo := "") -> void:
	var valor: int = partida[clave]
	# Estos valores no avanzan parejo (30 s, 60 s… 900 s): una barra confundiría, así que van solo con flechas.
	var texto := "%d s" % valor
	if clave == "agua" and valor == Config.AGUA_AUTO:   # se ve en qué queda con estos jugadores
		var cuando := Config.agua_auto(partida.jugadores.size(), partida.insectos, partida.vida, partida.final == "subita")
		texto = "Automático (%d:%02d)" % [cuando / 60, cuando % 60]
	_fila(tabla, clave, rotulo if rotulo != "" else LISTAS[clave][0], texto, _cambiar_lista.bind(clave))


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


# La vida del insecto en su ficha del catálogo: el número y una barrita, para comparar de un vistazo
# (la barra llena es el que más vida tiene).
func _vida_en_ficha(tipo: int) -> Control:
	var fila := HBoxContainer.new()
	fila.alignment = BoxContainer.ALIGNMENT_CENTER
	fila.add_theme_constant_override("separation", 6)
	fila.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var numero := _texto("Vida %d" % Config.vida_de(tipo), 12, GRIS)
	numero.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fila.add_child(numero)
	var maxima := 0
	for k in Config.NOMBRES.size():
		maxima = maxi(maxima, Config.vida_de(k))
	var fondo := ColorRect.new()
	fondo.color = Estilo.BORDE
	fondo.custom_minimum_size = Vector2(36, 5)
	fondo.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	fondo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var lleno := ColorRect.new()
	lleno.color = Color(0.35, 0.8, 0.4)
	lleno.size = Vector2(36.0 * Config.vida_de(tipo) / maxima, 5)
	lleno.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fondo.add_child(lleno)
	fila.add_child(fondo)
	return fila
