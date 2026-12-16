extends RefCounted
## El aspecto "panel táctico", igual en el menú, la pausa y las ventanas.
## - Panel: fondo oscuro, esquinas rectas y una franja amarilla arriba.
## - Botón principal: amarillo. Los demás: con borde, que se pone amarillo al pasar el mouse.
## - Flecha de selector: chica, sin fondo.
## - Pestañas, fichas que se encienden y barras por tramos.

const AMARILLO := Color(1.0, 0.8, 0.15)
const FONDO := Color(0.063, 0.09, 0.133, 0.94)      # #101722
const BORDE := Color(0.173, 0.227, 0.298)           # #2c3a4c
const GRIS := Color(0.604, 0.643, 0.722)            # #9aa4b8
const APAGADO := Color(0.49, 0.533, 0.6)
const ENCENDIDO := Color(0.165, 0.141, 0.063)       # fondo de lo activo, amarillo muy oscuro
const ESQUINA := 4
const GRIS_LEGIBLE := Color(0.68, 0.68, 0.74)       # reemplaza a los colores muy oscuros sobre el fondo


## El color de un jugador, legible sobre el fondo oscuro (el negro se cambia por gris).
static func legible(color: Color) -> Color:
	return color if color.get_luminance() > 0.25 else GRIS_LEGIBLE
const PRINCIPALES := ["rapida", "siguiente", "jugar", "seguir", "otra", "batalla"]


static func boton(b: Button, nombre: String) -> void:
	if nombre in PRINCIPALES:
		_pintar(b, AMARILLO, AMARILLO, Color(0.1, 0.08, 0.02), AMARILLO.lightened(0.2))
	else:
		_pintar(b, Color(0.1, 0.13, 0.18, 0.9), BORDE.lightened(0.15), Color.WHITE, AMARILLO)


## Pinta como botón principal (amarillo) uno que no está en PRINCIPALES: por ejemplo, "¡Listo!" cuando ya se puede.
static func principal(b: Button) -> void:
	_pintar(b, AMARILLO, AMARILLO, Color(0.1, 0.08, 0.02), AMARILLO.lightened(0.2))


## Una opción elegida en una lista (la misión que se va a jugar): borde amarillo grueso.
static func elegido(b: Button) -> void:
	_pintar(b, Color(0.16, 0.15, 0.08, 0.95), AMARILLO, Color.WHITE, AMARILLO, 3)


static func flecha(b: Button) -> void:
	_pintar(b, Color(0, 0, 0, 0), Color(0, 0, 0, 0), AMARILLO, AMARILLO)


## Panel principal: fondo oscuro con una franja de color arriba (amarilla por defecto).
static func panel(margen := 24, franja := AMARILLO) -> StyleBoxFlat:
	var caja := StyleBoxFlat.new()
	caja.bg_color = FONDO
	caja.border_color = franja
	caja.border_width_top = 4
	caja.set_corner_radius_all(ESQUINA)
	caja.set_content_margin_all(margen)
	return caja


## Caja más chica, para tarjetas dentro de un panel.
static func tarjeta(color_borde := BORDE, relleno := Color(0.09, 0.12, 0.17, 0.95)) -> StyleBoxFlat:
	var caja := StyleBoxFlat.new()
	caja.bg_color = relleno
	caja.border_color = color_borde
	caja.set_border_width_all(1)
	caja.set_corner_radius_all(ESQUINA)
	caja.set_content_margin_all(10)
	return caja


## "PASO 2 DE 3 · LA PARTIDA": texto chico amarillo con letras separadas.
static func encabezado(texto: String, tam := 15, color := AMARILLO) -> Label:
	var l := Label.new()
	l.text = texto.to_upper()
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", tam)
	l.add_theme_color_override("font_color", color)
	l.add_theme_constant_override("outline_size", 0)
	return l


## Pestaña: texto con una línea abajo cuando está abierta.
static func pestana(b: Button, abierta: bool) -> void:
	for estado in ["normal", "hover", "pressed", "disabled", "focus"]:
		var caja := StyleBoxFlat.new()
		caja.bg_color = Color(0, 0, 0, 0)
		caja.border_color = AMARILLO if abierta else (BORDE if estado != "hover" else GRIS)
		caja.border_width_bottom = 3 if abierta else 1
		caja.content_margin_left = 18
		caja.content_margin_right = 18
		caja.content_margin_top = 6
		caja.content_margin_bottom = 8
		if estado == "focus":
			caja.draw_center = false
		b.add_theme_stylebox_override(estado, caja)
	var letra := AMARILLO if abierta else GRIS
	for clave in ["font_color", "font_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(clave, letra)
	b.add_theme_color_override("font_hover_color", AMARILLO if abierta else Color.WHITE)


## Ficha que se enciende (amarilla) o se apaga (gris), como las armas.
static func ficha(b: Button, encendida: bool) -> void:
	var borde := AMARILLO if encendida else BORDE
	var fondo := ENCENDIDO if encendida else Color(0.07, 0.09, 0.13, 0.9)
	_pintar(b, fondo, borde, Color.WHITE if encendida else APAGADO, AMARILLO, 1)


## Un tramo de una barra: lleno (amarillo) o vacío.
static func tramo(b: Button, lleno: bool, color := AMARILLO) -> void:
	for estado in ["normal", "hover", "pressed", "disabled", "focus"]:
		var caja := StyleBoxFlat.new()
		caja.bg_color = color if lleno else Color(0.23, 0.27, 0.35)
		if estado == "hover":
			caja.bg_color = caja.bg_color.lightened(0.25)
		caja.set_corner_radius_all(2)
		if estado == "focus":
			caja.draw_center = false
		b.add_theme_stylebox_override(estado, caja)


static func _pintar(b: Button, fondo: Color, borde: Color, letra: Color, resalte: Color, grosor := 1) -> void:
	for estado in ["normal", "hover", "pressed", "disabled", "focus"]:
		var caja := StyleBoxFlat.new()
		caja.bg_color = fondo
		caja.border_color = borde
		caja.set_border_width_all(grosor)
		caja.set_corner_radius_all(ESQUINA)
		caja.content_margin_left = 14
		caja.content_margin_right = 14
		caja.content_margin_top = 6
		caja.content_margin_bottom = 6
		match estado:
			"hover":
				caja.border_color = resalte
				if fondo.a > 0.0:
					caja.bg_color = fondo.lightened(0.08)
			"pressed": caja.bg_color = fondo.darkened(0.2)
			"disabled":
				caja.bg_color = Color(fondo, fondo.a * 0.35)
				caja.border_color = Color(borde, borde.a * 0.35)
			"focus": caja.draw_center = false
		b.add_theme_stylebox_override(estado, caja)
	for clave in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(clave, letra)
	b.add_theme_color_override("font_disabled_color", Color(letra, 0.35))
