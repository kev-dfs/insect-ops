extends Control
## El arma elegida (abajo al centro) y la ventana para elegir otra (Tab).
## No sabe de reglas: el juego le dice qué hay con `mostrar` y escucha `elegida`.
## Tab mantenido: se elige la casilla bajo el mouse al soltar.
## Tab tocado: queda abierto hasta un clic, otra vez Tab o Esc.
## Las armas van en 5 columnas por tipo. La tecla 1 a 5 elige la columna; apretarla otra vez
## baja a la siguiente arma de esa columna (se salta las que no quedan).

signal elegida(arma: int)
signal cerrado

const Iconos = preload("res://scripts/iconos.gd")
const Estilo = preload("res://scripts/estilo.gd")
const Config = preload("res://scripts/config.gd")
const Sonidos = preload("res://scripts/sonidos.gd")

const CASILLAS := 14                   # 13 armas y el ataque sin arma (en el orden de Armas.Arma)
## Las columnas: [nombre, armas de arriba abajo] (números de Armas.Arma; 13 es el ataque sin arma).
const GRUPOS := [
	["Disparos", [0, 1]],               # bazuca, metralleta
	["Lanzables", [3, 10, 11]],         # granada, piña, gota de rocío
	["Trampas", [5, 12]],               # mina, hormiga kamikaze
	["De cerca", [13, 9, 6]],           # sin arma, ramazo, lanzallamas
	["Desde el aire", [7]],             # ataque aéreo
]
const NOMBRES := ["Bazuca", "Metralleta", "TNT", "Granada", "Escopeta", "Mina", "Lanzallamas", "Ataque aéreo",
	"Espina", "Ramazo", "Piña", "Gota de rocío", "Hormiga kamikaze"]
const DESCRIPCIONES := [
	"Hasta 50 de daño, menos mientras más lejos explote. Unos 20 bloques. Mantén el clic para cargar.",
	"24 balas de 2 de daño. Fuerte de cerca; de lejos se abre. Puedes corregir mientras dispara.",
	"Déjala a 4 bloques o menos. Estalla (hasta 55) cuando algo la alcanza.",
	"Rebota y explota a los 3 segundos. Hasta 45 de daño.",
	"Dos tiros por turno de 25 cada uno, hasta 8 bloques.",
	"Se arma al terminar tu turno y salta con quien pase cerca (tú también). Hasta 45.",
	"Chorro de fuego de 3 segundos hasta 5 bloques. Quema, empuja suave y prende la madera.",
	"Un abejorro pasa volando y lanza 5 abejas kamikaze en línea. Eliges el punto y desde dónde viene.",
	"Un tiro recto y certero de 35, hasta 40 bloques. No explota: hay que verlo.",
	"Un palo al que está pegado a ti: quita 15, pero lo lanza lejos (al agua).",
	"Se lanza como la granada. Estalla chico (20) y suelta 5 semillas que estallan solas (15 cada una).",
	"Vuela como el cohete. No quita vida: empuja fuerte a los que moja y apaga el fuego.",
	"Una hormiguita que camina derecho y explota (hasta 45) al chocar con alguien o con un muro.",
]
## Lo que hace el ataque sin arma de cada insecto (el daño sale de Config.ATAQUE_DANO).
const EFECTO_CUERPO := ["Alcanza hasta 4 bloques más abajo.", "Lo lanza lejos: sirve para botarlo al agua.",
	"El golpe que más quita.", "Lo levanta y lo tira hacia atrás.", "Triza los bloques que tiene alrededor.",
	"Lo envenena: pierde vida al empezar sus próximos 3 turnos.", "Lo deja pegado en su próximo turno.",
	"Prende la madera cerca del rival."]
const MANTENER := 0.25                 # segundos de Tab para que cuente como mantenido

var _ventana := CenterContainer.new()
var _casillas: Array[Button] = []
var _usos: Array[Label] = []
var _nombres: Array[Label] = []
var _descripcion := Label.new()
var _indicador := PanelContainer.new()
var _icono_actual := TextureRect.new()
var _nombre_actual := Label.new()
var _usos_actual := Label.new()
var _elegida := 0
var _bajo_mouse := -1
var _tipo := 0                         # insecto que juega (para el ataque sin arma)
var _disponibles: Array = []
var _desde := 0.0                      # cuándo se abrió
var _mouse_antes := Input.MOUSE_MODE_CAPTURED


var _mostrado: Array = []     # lo último que se mostró (para no rearmar igual)
var rearmados := 0            # cuántas veces se rearmó (para las pruebas)

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_armar_indicador()
	_armar_ventana()


func abierto() -> bool:
	return _ventana.visible


## Lo que hay ahora: arma elegida, insecto, y por casilla: usos (-1 sin límite) y si se puede elegir.
func mostrar(arma: int, tipo: int, usos: Array, disponibles: Array, activas: Array) -> void:
	# Se llama en cada cuadro: si nada cambió, no se rearma (crear cajas cada vez es caro).
	var ahora := [arma, tipo, usos, disponibles, activas, abierto(), _bajo_mouse]
	if ahora == _mostrado:
		return
	_mostrado = ahora
	rearmados += 1
	_elegida = arma
	_tipo = tipo
	_disponibles = disponibles
	for k in CASILLAS:
		var nombre: String = Config.NOMBRES_ATAQUE[tipo] if k == CASILLAS - 1 else NOMBRES[k]
		_nombres[k].text = nombre
		(_casillas[k].get_child(0).get_child(0) as TextureRect).texture = Iconos.textura(Iconos.de_arma(k, tipo))
		_usos[k].text = "no está" if not activas[k] else puntos(usos[k], Config.ARMAS_USOS[k] if k < CASILLAS - 1 else -1)
		_casillas[k].modulate.a = 1.0 if disponibles[k] or k == arma else 0.35
		_casillas[k].add_theme_stylebox_override("normal", _caja(k == arma, false))
		_casillas[k].add_theme_stylebox_override("hover", _caja(k == arma, disponibles[k]))
	Iconos.poner(_icono_actual, Iconos.de_arma(arma, tipo), 40)
	_nombre_actual.text = Config.NOMBRES_ATAQUE[tipo] if arma == CASILLAS - 1 else NOMBRES[arma]
	_usos_actual.text = _usos[arma].text
	if abierto():
		_describir(_bajo_mouse if _bajo_mouse >= 0 else arma)


## El arma que elige la tecla del grupo `g` (0 a 4): la siguiente de esa columna después de
## `actual` (o la primera, si `actual` es de otra), saltándose las que no se pueden. -1 si ninguna.
static func del_grupo(g: int, actual: int, disponibles: Array) -> int:
	var lista: Array = GRUPOS[g][1]
	var desde := lista.find(actual)
	for i in range(1, lista.size() + 1):
		var k: int = lista[(desde + i) % lista.size()]
		if k < disponibles.size() and disponibles[k]:
			return k
	return -1


## La tecla y la posición de un arma: "1", "1·2", ... (número de columna y, si no es la primera, cuántas veces).
static func tecla_de(k: int) -> String:
	for g in GRUPOS.size():
		var i: int = GRUPOS[g][1].find(k)
		if i == 0:
			return str(g + 1)
		if i > 0:
			return "%d ×%d" % [g + 1, i + 1]
	return ""


## Olvida lo mostrado: la próxima vez se rearma sí o sí.
func refrescar() -> void:
	_mostrado = []


func mostrar_indicador(ver: bool) -> void:
	_indicador.visible = ver and not abierto()


## "●●○○" para los usos que quedan de `maximo`; "∞" sin límite.
static func puntos(quedan: int, maximo: int) -> String:
	if quedan < 0:
		return "∞"
	if maximo > 5:   # muchos puntos no caben: en número
		return "%d de %d" % [quedan, maximo]
	return "●".repeat(quedan) + "○".repeat(maxi(maximo - quedan, 0))


func abrir() -> void:
	if abierto():
		return
	_desde = Time.get_ticks_msec() / 1000.0
	_bajo_mouse = -1
	_ventana.visible = true
	_indicador.visible = false
	_mouse_antes = Input.mouse_mode
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_describir(_elegida)
	Sonidos.tocar("clic")


func cerrar() -> void:
	if not abierto():
		return
	_ventana.visible = false
	Input.mouse_mode = _mouse_antes
	cerrado.emit()


## Al soltar Tab: si se mantuvo, elige lo que está bajo el mouse y cierra.
func soltar_tab() -> void:
	if not abierto() or Time.get_ticks_msec() / 1000.0 - _desde < MANTENER:
		return
	if _bajo_mouse >= 0:
		_elegir(_bajo_mouse)
	else:
		cerrar()


func _elegir(k: int) -> void:
	if k >= _disponibles.size() or not _disponibles[k]:
		Sonidos.tocar("clic")
		return
	elegida.emit(k)
	cerrar()


func _describir(k: int) -> void:
	var texto: String = DESCRIPCIONES[k] if k < CASILLAS - 1 \
		else "%d de daño. %s" % [Config.ATAQUE_DANO[_tipo], EFECTO_CUERPO[_tipo]]
	var nombre: String = Config.NOMBRES_ATAQUE[_tipo] if k == CASILLAS - 1 else NOMBRES[k]
	if k < _disponibles.size() and not _disponibles[k]:
		texto = "No te quedan usos, o no se eligió para esta partida."
	_descripcion.text = "%s: %s" % [nombre, texto]


func _armar_indicador() -> void:
	_indicador.add_theme_stylebox_override("panel", _caja(true, false))
	var fila := HBoxContainer.new()
	fila.add_theme_constant_override("separation", 12)
	_indicador.add_child(fila)
	fila.add_child(_icono_actual)
	_nombre_actual.add_theme_font_size_override("font_size", 22)
	_usos_actual.add_theme_font_size_override("font_size", 18)
	_usos_actual.add_theme_color_override("font_color", Estilo.AMARILLO)
	var ayuda := Label.new()
	ayuda.text = "Tab: armas"
	ayuda.add_theme_font_size_override("font_size", 14)
	ayuda.add_theme_color_override("font_color", Color(0.7, 0.74, 0.8))
	for l: Label in [_nombre_actual, _usos_actual, ayuda]:
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		fila.add_child(l)
	add_child(_indicador)
	_indicador.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM, Control.PRESET_MODE_MINSIZE, 14)
	_indicador.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_indicador.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_indicador.mouse_filter = Control.MOUSE_FILTER_IGNORE


func _armar_ventana() -> void:
	_ventana.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_ventana.mouse_filter = Control.MOUSE_FILTER_STOP   # un clic fuera de las casillas no dispara
	_ventana.gui_input.connect(func(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			cerrar())
	add_child(_ventana)
	var fondo := PanelContainer.new()
	var estilo := StyleBoxFlat.new()
	estilo.bg_color = Color(0.05, 0.07, 0.1, 0.92)
	estilo.set_corner_radius_all(14)
	estilo.set_content_margin_all(18)
	estilo.border_color = Color(0.3, 0.34, 0.42)
	estilo.set_border_width_all(2)
	fondo.add_theme_stylebox_override("panel", estilo)
	_ventana.add_child(fondo)
	var columna := VBoxContainer.new()
	columna.add_theme_constant_override("separation", 12)
	fondo.add_child(columna)
	var titulo := Label.new()
	titulo.text = "ARMAS"
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titulo.add_theme_font_size_override("font_size", 26)
	titulo.add_theme_color_override("font_color", Estilo.AMARILLO)
	columna.add_child(titulo)
	var grilla := HBoxContainer.new()
	grilla.add_theme_constant_override("separation", 8)
	columna.add_child(grilla)
	var por_arma := {}
	for g in GRUPOS.size():
		var col := VBoxContainer.new()
		col.add_theme_constant_override("separation", 8)
		grilla.add_child(col)
		var cabeza := Label.new()
		cabeza.text = "%d  %s" % [g + 1, GRUPOS[g][0]]
		cabeza.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cabeza.add_theme_font_size_override("font_size", 16)
		cabeza.add_theme_color_override("font_color", Estilo.AMARILLO)
		col.add_child(cabeza)
		for k: int in GRUPOS[g][1]:
			por_arma[k] = col
	for k in CASILLAS:
		var b := Button.new()
		b.custom_minimum_size = Vector2(150, 100)
		b.focus_mode = Control.FOCUS_NONE
		b.add_theme_stylebox_override("pressed", _caja(true, true))
		var dentro := VBoxContainer.new()
		dentro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		dentro.alignment = BoxContainer.ALIGNMENT_CENTER
		dentro.add_theme_constant_override("separation", 2)
		dentro.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var icono := Iconos.poner(TextureRect.new(), "fallo", 48)
		icono.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		dentro.add_child(icono)
		var nombre := Label.new()
		nombre.add_theme_font_size_override("font_size", 17)
		var usos := Label.new()
		usos.add_theme_font_size_override("font_size", 15)
		usos.add_theme_color_override("font_color", Estilo.AMARILLO)
		var tecla := Label.new()
		tecla.text = tecla_de(k)
		tecla.add_theme_font_size_override("font_size", 13)
		tecla.add_theme_color_override("font_color", Color(0.6, 0.64, 0.7))
		tecla.position = Vector2(8, 4)
		for l: Label in [nombre, usos]:
			l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			l.mouse_filter = Control.MOUSE_FILTER_IGNORE
			dentro.add_child(l)
		b.add_child(dentro)
		b.add_child(tecla)
		b.mouse_entered.connect(func() -> void:
			_bajo_mouse = k
			_describir(k))
		b.mouse_exited.connect(func() -> void:
			if _bajo_mouse == k:
				_bajo_mouse = -1)
		b.pressed.connect(_elegir.bind(k))
		if por_arma.has(k):
			(por_arma[k] as VBoxContainer).add_child(b)
		else:   # las retiradas (Config.RETIRADAS): existen para que los números calcen, pero no se ven
			b.visible = false
			grilla.add_child(b)
		_casillas.append(b)
		_nombres.append(nombre)
		_usos.append(usos)
	for g in GRUPOS.size():   # cada columna en su orden de arriba abajo
		for i in GRUPOS[g][1].size():
			var c := _casillas[GRUPOS[g][1][i]]
			c.get_parent().move_child(c, i + 1)
	_descripcion.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_descripcion.custom_minimum_size = Vector2(466, 48)
	_descripcion.add_theme_font_size_override("font_size", 15)
	_descripcion.add_theme_color_override("font_color", Color(0.82, 0.85, 0.9))
	columna.add_child(_descripcion)
	var pie := Label.new()
	pie.text = "1 a 5: columna (otra vez: la de abajo) · clic para elegir · Tab o Esc cierra · el turno sigue corriendo"
	pie.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pie.add_theme_font_size_override("font_size", 13)
	pie.add_theme_color_override("font_color", Color(0.55, 0.6, 0.66))
	columna.add_child(pie)
	_ventana.visible = false


static func _caja(elegida_: bool, resaltada: bool) -> StyleBoxFlat:
	var caja := StyleBoxFlat.new()
	caja.bg_color = Color(0.3, 0.24, 0.05, 0.92) if elegida_ else Color(0.1, 0.12, 0.17, 0.85)
	if resaltada:
		caja.bg_color = caja.bg_color.lightened(0.12)
	caja.border_color = Estilo.AMARILLO if elegida_ else (Color(0.55, 0.72, 1.0) if resaltada else Color(0.3, 0.34, 0.42))
	caja.set_border_width_all(2)
	caja.set_corner_radius_all(10)
	caja.set_content_margin_all(8)
	return caja
