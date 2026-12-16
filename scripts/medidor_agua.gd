extends PanelContainer
## Encima del mapa chico: en qué nivel va el mar, una barra que se llena hasta la próxima subida
## y cuánto falta. Cuando va a subir al terminar este turno, la barra se pone naranja y late.

const Estilo = preload("res://scripts/estilo.gd")

const CELESTE := Color(0.45, 0.82, 1.0)
const NARANJO := Color(1.0, 0.55, 0.2)

var titulo := Label.new()
var barra := ProgressBar.new()
var falta := Label.new()
var _relleno := StyleBoxFlat.new()
var _reloj := 0.0
var pronto := false


func _init() -> void:
	name = "MedidorAgua"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_theme_stylebox_override("panel", Estilo.tarjeta())
	var caja := VBoxContainer.new()
	caja.add_theme_constant_override("separation", 3)
	caja.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(caja)
	titulo.add_theme_font_size_override("font_size", 13)
	titulo.add_theme_color_override("font_color", CELESTE)
	caja.add_child(titulo)
	barra.show_percentage = false
	barra.max_value = 1.0
	barra.step = 0.0
	barra.custom_minimum_size = Vector2(0, 8)
	barra.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var fondo := StyleBoxFlat.new()
	fondo.bg_color = Color(0.05, 0.08, 0.12)
	fondo.set_corner_radius_all(3)
	_relleno.set_corner_radius_all(3)
	barra.add_theme_stylebox_override("background", fondo)
	barra.add_theme_stylebox_override("fill", _relleno)
	caja.add_child(barra)
	falta.add_theme_font_size_override("font_size", 12)
	falta.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	falta.custom_minimum_size = Vector2(120, 0)
	caja.add_child(falta)


## nivel: cuántos bloques subió; progreso: 0..1 hasta la próxima subida; texto: lo que falta;
## si_pronto: sube al terminar este turno; columnas: tierra que se va a inundar.
func mostrar(nivel: int, progreso: float, texto: String, si_pronto: bool, columnas: int) -> void:
	titulo.text = "AGUA · NIVEL %d" % nivel
	barra.value = clampf(progreso, 0.0, 1.0)
	pronto = si_pronto
	falta.text = texto if columnas == 0 or not si_pronto else "%s · se inunda lo celeste" % texto


func _process(delta: float) -> void:
	_reloj += delta
	var latido := 0.5 + 0.5 * sin(_reloj * 6.0)
	_relleno.bg_color = NARANJO.lerp(Color(1.0, 0.85, 0.4), latido) if pronto else CELESTE
	falta.add_theme_color_override("font_color", NARANJO.lerp(Color.WHITE, latido * 0.5) if pronto else Estilo.GRIS)
