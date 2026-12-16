extends CanvasLayer
## El tutorial: una partida de práctica contra muñecos que no atacan, con una lista de cosas
## por probar a la izquierda. Cada tarea se marca cuando la haces, en el orden que sea (la
## flecha ▶ sugiere la siguiente). Tus 8 insectos son distintos: en cada turno te toca otro,
## y la ficha de abajo dice qué hace. Al completar todo, la partida queda en pausa.

const Config = preload("res://scripts/config.gd")
const Armas = preload("res://scripts/armas.gd")
const Sonidos = preload("res://scripts/sonidos.gd")
const Estilo = preload("res://scripts/estilo.gd")

## [texto, qué tiene que pasar]. Lo que pasa se mira en el juego o en los sonidos que pidió.
const PASOS := [
	["Camina con W A S D", "caminar"],
	["Gira la cámara con el mouse", "girar"],
	["Salta con Espacio", "salto"],
	["Usa la habilidad de tu insecto con Q", "habilidad"],
	["Bazuca: tecla 1, mantén el clic para cargar y suelta", "bazuca"],
	["Granada: tecla 2 y clic (rebota y explota a los 3 s)", "granada"],
	["Acércate a un muñeco y pégale sin arma: tecla 4 y clic", "golpe"],
	["Abre el selector de armas con Tab y elige otra", "selector"],
	["Mira el mapa entero con M (y vuelve con M)", "mapa"],
	["Termina tu turno con Enter: te toca otro insecto", "pasar"],
	["Prueba 4 insectos distintos (lee su ficha abajo)", "insectos"],
]

var juego: Node
var paso := 0                  # cuántas tareas van hechas
var hechos: Array[bool] = []   # una por tarea (en el orden de PASOS)
var _tipos := {}               # insectos que ya jugaste
var _lista := VBoxContainer.new()
var _filas: Array[Label] = []
var _pedidos_al_empezar := {}  # los sonidos pedidos antes del tutorial
var _activo := -1              # el insecto que se mide ahora (para caminar y girar)
var _pos := Vector3.ZERO
var _giro := 0.0
var _caminado := 0.0           # lo que caminó este insecto
var _girado := 0.0             # lo que giró la cámara en total
var _arma_al_abrir := -1       # el arma que había al abrir el selector (-1: está cerrado)
var _pasadas_al_empezar := 0
var final: PanelContainer      # "¡Terminaste el tutorial!", con Seguir practicando y Volver al menú
var botones := {}              # nombre -> Button (pruebas)


## Las opciones de una partida de práctica: tú con los 8 insectos contra 8 muñecos.
static func opciones() -> Dictionary:
	return {
		"jugadores": [{"bot": false, "nivel": 1, "color": 1}, {"bot": true, "nivel": 0, "color": 11}],
		"armas": Config.USOS_NORMALES.map(func(_u: int) -> bool: return true), "insectos": 8, "vida": 200, "segundos": 90,
		"mapa": 1, "tnt": false, "agua": 0, "cada": 60, "tutorial": true,
		"equipos": [[0, 1, 2, 3, 4, 5, 6, 7], [2, 2, 2, 2, 2, 2, 2, 2]],
	}


func _init(el_juego: Node) -> void:
	juego = el_juego
	name = "Tutorial"
	layer = 5


func _ready() -> void:
	var caja := PanelContainer.new()
	caja.add_theme_stylebox_override("panel", Estilo.panel(14))
	caja.position = Vector2(14, 178)   # debajo de la ayuda de teclas
	caja.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(caja)
	caja.add_child(_lista)
	_lista.add_child(Estilo.encabezado("TUTORIAL", 15))
	for p: Array in PASOS:
		var fila := Label.new()
		fila.text = "○  " + p[0]
		fila.add_theme_font_size_override("font_size", 15)
		fila.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_lista.add_child(fila)
		_filas.append(fila)
		hechos.append(false)
	var pie := Label.new()
	pie.text = "Esc: pausa y volver al menú"
	pie.add_theme_font_size_override("font_size", 12)
	pie.add_theme_color_override("font_color", Estilo.GRIS)
	_lista.add_child(pie)
	_pedidos_al_empezar = Sonidos.pedidos.duplicate()
	_pasadas_al_empezar = juego.pasadas
	_pintar()


func terminado() -> bool:
	return paso >= PASOS.size()


## La primera tarea que falta (-1 si están todas).
func siguiente() -> int:
	return hechos.find(false)


func _process(_delta: float) -> void:
	if juego.partida == null or juego.activo < 0:
		return
	var yo = juego.partida.actual()
	if terminado():
		return
	if not juego.es_turno_bot():   # en el turno de un muñeco solo se mira si pasaste con Enter
		_tipos[yo.tipo] = true
		_medir(yo)
	var nuevas := 0
	for k in PASOS.size():
		if not hechos[k] and _cumplido(PASOS[k][1]):
			hechos[k] = true
			nuevas += 1
	if nuevas > 0:
		paso = hechos.count(true)
		Sonidos.tocar("fin" if terminado() else "logro")
		_pintar()


# Lo que se va sumando cuadro a cuadro: lo caminado por el insecto de turno, lo girado y el selector.
func _medir(yo) -> void:
	if juego.activo != _activo:   # insecto nuevo: la cámara se acomoda sola, eso no cuenta como girar
		_activo = juego.activo
		_pos = yo.pos
		_caminado = 0.0
		_giro = juego.giro
	if yo.en_suelo:
		_caminado += Vector2(yo.pos.x - _pos.x, yo.pos.z - _pos.z).length()
	_pos = yo.pos
	_girado += absf(angle_difference(juego.giro, _giro))
	_giro = juego.giro
	if juego.selector.abierto():
		if _arma_al_abrir < 0:
			_arma_al_abrir = juego.arma
	elif _arma_al_abrir >= 0 and juego.arma == _arma_al_abrir:
		_arma_al_abrir = -1   # lo cerró sin cambiar


func _pintar() -> void:
	var sigue := siguiente()
	for k in _filas.size():
		_filas[k].text = ("✔  " if hechos[k] else ("▶  " if k == sigue else "○  ")) + PASOS[k][0]
		_filas[k].add_theme_color_override("font_color",
			Estilo.APAGADO if hechos[k] else (Estilo.AMARILLO if k == sigue else Color.WHITE))
	if terminado():
		_mostrar_final()


# El cierre: un panel al centro. Se puede seguir practicando (el panel se va) o volver al menú.
func _mostrar_final() -> void:
	(_lista.get_child(0) as Label).text = "TUTORIAL TERMINADO ✔"
	final = PanelContainer.new()
	final.add_theme_stylebox_override("panel", Estilo.panel(26))
	final.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	final.grow_horizontal = Control.GROW_DIRECTION_BOTH
	final.grow_vertical = Control.GROW_DIRECTION_BOTH
	add_child(final)
	var columna := VBoxContainer.new()
	columna.add_theme_constant_override("separation", 14)
	final.add_child(columna)
	for linea in [["¡Terminaste el tutorial!", 34, Estilo.AMARILLO],
			["Ya sabes moverte, apuntar, cambiar de arma y usar las habilidades.", 17, Color.WHITE],
			["Ahora prueba una partida contra bots, la Historia o juega en línea con amigos.", 15, Estilo.GRIS]]:
		var t := Label.new()
		t.text = linea[0]
		t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		t.add_theme_font_size_override("font_size", linea[1])
		t.add_theme_color_override("font_color", linea[2])
		columna.add_child(t)
	var fila := HBoxContainer.new()
	fila.alignment = BoxContainer.ALIGNMENT_CENTER
	fila.add_theme_constant_override("separation", 16)
	columna.add_child(fila)
	for b in [["seguir", "Seguir practicando", func() -> void:
				final.visible = false
				get_tree().paused = false],
			["menu", "Volver al menú", func() -> void: juego.salir_al_menu.emit()]]:
		var boton := Button.new()
		boton.text = b[1]
		boton.add_theme_font_size_override("font_size", 20)
		Estilo.boton(boton, "seguir" if b[0] == "seguir" else "volver_menu")   # Seguir, amarillo
		boton.pressed.connect(Sonidos.tocar.bind("clic"))
		boton.pressed.connect(b[2])
		fila.add_child(boton)
		botones[b[0]] = boton
	# La partida queda en pausa (el reloj no sigue) hasta que eliges; el panel funciona igual.
	final.process_mode = Node.PROCESS_MODE_ALWAYS
	if juego.get("_mouse_suelto") != null:
		juego._mouse_suelto.visible = false
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _nuevos(sonido: String) -> int:
	return Sonidos.pedidos.get(sonido, 0) - _pedidos_al_empezar.get(sonido, 0)


func _cumplido(que: String) -> bool:
	match que:
		"caminar":
			return _caminado > 2.0
		"girar":
			return _girado > 1.2
		"salto":
			return _nuevos("salto") > 0
		"habilidad":
			return _nuevos("habilidad") > 0
		"bazuca":
			return _nuevos("bazuca") > 0
		"granada":
			return juego.granada != null
		"golpe":
			return _nuevos("golpe") > 0
		"selector":
			return _arma_al_abrir >= 0 and juego.arma != _arma_al_abrir
		"mapa":
			return juego.viendo_mapa
		"pasar":
			return juego.pasadas > _pasadas_al_empezar   # con Enter: que el turno se acabe solo no cuenta
		"insectos":
			return _tipos.size() >= 4
	return false
