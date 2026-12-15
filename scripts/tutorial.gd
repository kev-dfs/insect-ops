extends CanvasLayer
## El tutorial: una partida de práctica contra muñecos que no atacan, con una lista de cosas
## por probar a la izquierda. Cada paso se marca solo cuando lo haces. Tus 8 insectos son
## distintos: en cada turno te toca otro, y la ficha de abajo dice qué hace.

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
var paso := 0                  # el paso que toca
var _inicio := {}              # cómo estaba todo al empezar el paso
var _tipos := {}               # insectos que ya jugaste
var _lista := VBoxContainer.new()
var _filas: Array[Label] = []
var _selector_visto := false   # abrió la ventana de armas en este paso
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
	var pie := Label.new()
	pie.text = "Esc: pausa y volver al menú"
	pie.add_theme_font_size_override("font_size", 12)
	pie.add_theme_color_override("font_color", Estilo.GRIS)
	_lista.add_child(pie)
	_empezar_paso()


func terminado() -> bool:
	return paso >= PASOS.size()


func _process(_delta: float) -> void:
	if juego.partida == null or juego.activo < 0:
		return
	var yo = juego.partida.actual()
	if not juego.es_turno_bot():
		_tipos[yo.tipo] = true
	if terminado():
		return
	if juego.selector.abierto():
		_selector_visto = true
	# Si cambió el turno a medio paso, se mide desde el insecto nuevo (salvo el paso de pasar el turno).
	if juego.activo != _inicio.activo and PASOS[paso][1] != "pasar":
		_inicio.activo = juego.activo
		_inicio.pos = yo.pos
		_inicio.giro = juego.giro
	if _cumplido(PASOS[paso][1]):
		paso += 1
		Sonidos.tocar("fin" if terminado() else "logro")
		_empezar_paso()


func _empezar_paso() -> void:
	var yo = juego.partida.actual() if juego.partida != null and juego.activo >= 0 else null
	_inicio = {"pos": yo.pos if yo != null else Vector3.ZERO, "giro": juego.giro, "activo": juego.activo,
		"pedidos": Sonidos.pedidos.duplicate(), "arma": juego.arma}
	_selector_visto = false
	for k in _filas.size():
		var hecho := k < paso
		_filas[k].text = ("✔  " if hecho else ("▶  " if k == paso else "○  ")) + PASOS[k][0]
		_filas[k].add_theme_color_override("font_color",
			Estilo.APAGADO if hecho else (Estilo.AMARILLO if k == paso else Color.WHITE))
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
				final.visible = false],
			["menu", "Volver al menú", func() -> void: juego.salir_al_menu.emit()]]:
		var boton := Button.new()
		boton.text = b[1]
		boton.add_theme_font_size_override("font_size", 20)
		Estilo.boton(boton, "seguir" if b[0] == "seguir" else "volver_menu")   # Seguir, amarillo
		boton.pressed.connect(Sonidos.tocar.bind("clic"))
		boton.pressed.connect(b[2])
		fila.add_child(boton)
		botones[b[0]] = boton
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _nuevos(sonido: String) -> int:
	return Sonidos.pedidos.get(sonido, 0) - _inicio.pedidos.get(sonido, 0)


func _cumplido(que: String) -> bool:
	var yo = juego.partida.actual()
	match que:
		"caminar":
			return juego.activo == _inicio.activo and Vector2(yo.pos.x - _inicio.pos.x, yo.pos.z - _inicio.pos.z).length() > 2.0
		"girar":
			return absf(angle_difference(juego.giro, _inicio.giro)) > 1.2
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
			return _selector_visto and juego.arma != _inicio.arma
		"mapa":
			return juego.viendo_mapa
		"pasar":
			return juego.activo != _inicio.activo
		"insectos":
			return _tipos.size() >= 4
	return false
