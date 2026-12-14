extends Control
## Cómo va cada jugador: un tramo por insecto (lo lleno es su vida, la cruz es
## que quedó fuera) y la vida total. Arriba, en una línea, el tiempo de partida y el agua.

const Config = preload("res://scripts/config.gd")
const Insecto = preload("res://scripts/insecto.gd")

const ANCHO_PANEL := 290.0
const CABECERA := 26.0
const FILA := 22.0
const BARRA := 140.0

var insectos: Array = []
var activo := 0
var tiempo := ""     # "Partida 3:20"
var agua := ""       # "El agua sube en 1:05"
var _maximos: Array[int] = []


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## Al empezar la partida: la vida completa de cada insecto.
func preparar(lista: Array) -> void:
	insectos = lista
	_maximos.clear()
	var jugadores := 0
	for i: Insecto in lista:
		_maximos.append(i.vida)
		jugadores = maxi(jugadores, i.equipo + 1)
	size = Vector2(ANCHO_PANEL, CABECERA + jugadores * FILA + 6)
	custom_minimum_size = size
	position = Vector2(get_viewport_rect().size.x - size.x - 12, 12)


## Por jugador: { insectos: [[vida, máximo]], total, vivos }.
func resumen() -> Array:
	var filas: Array = []
	for k in insectos.size():
		var i: Insecto = insectos[k]
		while filas.size() <= i.equipo:
			filas.append({"insectos": [], "total": 0, "vivos": 0})
		filas[i.equipo].insectos.append([i.vida if i.vivo else 0, _maximos[k]])
		filas[i.equipo].total += i.vida if i.vivo else 0
		filas[i.equipo].vivos += 1 if i.vivo else 0
	return filas


func _draw() -> void:
	if insectos.is_empty():
		return
	var fondo := StyleBoxFlat.new()
	fondo.bg_color = Color(0.05, 0.07, 0.1, 0.72)
	fondo.set_corner_radius_all(8)
	draw_style_box(fondo, Rect2(Vector2.ZERO, size))
	var letra := ThemeDB.fallback_font
	# Tiempo y agua en una sola línea: "Partida 3:20  ·  El agua sube en 1:05".
	var x := 10.0
	for parte in [[tiempo, Color.WHITE], ["  ·  ", Color(1, 1, 1, 0.5)], [agua, Color(0.55, 0.85, 1.0)]]:
		draw_string(letra, Vector2(x, 19), parte[0], HORIZONTAL_ALIGNMENT_LEFT, maxf(size.x - x - 8.0, 1.0), 14, parte[1])
		x += letra.get_string_size(parte[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x
	var jugando: int = insectos[activo].equipo
	var filas := resumen()
	for equipo in filas.size():
		var f: Dictionary = filas[equipo]
		var y := CABECERA + equipo * FILA
		var color: Color = Config.COLORES_EQUIPO[equipo]
		var fuera: bool = f.vivos == 0
		if equipo == jugando:
			draw_rect(Rect2(3, y, size.x - 6, FILA), Color(1, 1, 1, 0.16))
		draw_circle(Vector2(14, y + FILA / 2), 6.0, color)
		draw_arc(Vector2(14, y + FILA / 2), 6.0, 0, TAU, 16, Color(1, 1, 1, 0.5), 1.0)
		# Con nombre ("Kevin (Rojo)") va solo el nombre: el punto ya dice el color.
		var quien: String = Config.NOMBRES_EQUIPO[equipo].get_slice(" (", 0).left(9)
		draw_string(letra, Vector2(26, y + 16), quien, HORIZONTAL_ALIGNMENT_LEFT, 66, 14,
			Color(1, 1, 1, 0.45 if fuera else 1.0))
		var ancho: float = BARRA / f.insectos.size()
		for n in f.insectos.size():
			var tramo := Rect2(96 + n * ancho, y + 6, ancho - 3, FILA - 11)
			draw_rect(tramo, Color(0.18, 0.2, 0.24))
			var vida: int = f.insectos[n][0]
			if vida > 0:
				draw_rect(Rect2(tramo.position, Vector2(tramo.size.x * vida / f.insectos[n][1], tramo.size.y)),
					color if color.get_luminance() > 0.25 else Color(0.6, 0.6, 0.66))
			else:
				var medio := tramo.get_center()
				for d in [Vector2(4, 4), Vector2(4, -4)]:
					draw_line(medio - d, medio + d, Color(0.85, 0.35, 0.35), 1.5)
		draw_string(letra, Vector2(242, y + 16), "fuera" if fuera else str(f.total),
			HORIZONTAL_ALIGNMENT_RIGHT, 40, 14, Color(1, 1, 1, 0.45 if fuera else 1.0))
