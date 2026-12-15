extends Control
## Cómo va cada jugador: un tramo por insecto (lo lleno es su vida, la cruz es
## que quedó fuera) y la vida total. Arriba, en una línea, el tiempo de partida y el agua.
## Las filas van en el orden de los turnos (J1 es el que partió) y los bots dicen "bot".

const Config = preload("res://scripts/config.gd")
const Insecto = preload("res://scripts/insecto.gd")

const ANCHO_PANEL := 330.0
const CABECERA := 26.0
const FILA := 22.0
const BARRA := 128.0
const X_BARRA := 146.0

var insectos: Array = []
var activo := 0
var tiempo := ""     # "Partida 3:20"
var agua := ""       # "El agua sube en 1:05"
var _maximos: Array[int] = []
var _dibujado: Array = []     # lo último que se dibujó
var dibujos := 0              # cuántas veces pidió dibujarse (para las pruebas)
var bots: Array = []      # equipo -> es bot
var orden: Array = []     # equipos en el orden de los turnos


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## Al empezar la partida: la vida completa de cada insecto.
func preparar(lista: Array, los_bots: Array = [], primero := 0) -> void:
	insectos = lista
	bots = los_bots
	_maximos.clear()
	var jugadores := 0
	for i: Insecto in lista:
		_maximos.append(i.vida)
		jugadores = maxi(jugadores, i.equipo + 1)
	orden = Array(range(jugadores)).map(func(k: int) -> int: return (primero + k) % jugadores)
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


## Pide dibujarse de nuevo solo si cambió algo de lo que muestra (se llama en cada cuadro).
func refrescar() -> void:
	var ahora := [activo, tiempo, agua, insectos.map(func(i: Insecto) -> int: return i.vida if i.vivo else -1)]
	if ahora == _dibujado:
		return
	_dibujado = ahora
	dibujos += 1
	queue_redraw()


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
	for fila in orden.size():
		var equipo: int = orden[fila]
		var f: Dictionary = filas[equipo]
		var y := CABECERA + fila * FILA
		var color: Color = Config.COLORES_EQUIPO[equipo]
		var fuera: bool = f.vivos == 0
		if equipo == jugando:
			draw_rect(Rect2(3, y, size.x - 6, FILA), Color(1, 1, 1, 0.16))
		var tenue := 0.45 if fuera else 1.0
		draw_string(letra, Vector2(8, y + 16), "J%d" % (fila + 1), HORIZONTAL_ALIGNMENT_LEFT, 26, 12,
			Color(1, 1, 1, 0.55 * tenue))
		draw_circle(Vector2(38, y + FILA / 2), 6.0, color)
		draw_arc(Vector2(38, y + FILA / 2), 6.0, 0, TAU, 16, Color(1, 1, 1, 0.5), 1.0)
		# Con nombre ("Kevin (Rojo)") va solo el nombre: el punto ya dice el color.
		var quien: String = Config.NOMBRES_EQUIPO[equipo].get_slice(" (", 0)
		var es_bot: bool = equipo < bots.size() and bots[equipo]
		var espacio := X_BARRA - 54.0 - (28.0 if es_bot else 0.0)
		while quien.length() > 1 and letra.get_string_size(quien, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x > espacio:
			quien = quien.left(-1)
		draw_string(letra, Vector2(50, y + 16), quien, HORIZONTAL_ALIGNMENT_LEFT, espacio, 14, Color(1, 1, 1, tenue))
		if es_bot:
			var x_bot := 50.0 + letra.get_string_size(quien, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x + 5.0
			draw_string(letra, Vector2(x_bot, y + 15), "bot", HORIZONTAL_ALIGNMENT_LEFT, 28, 11,
				Color(0.7, 0.75, 0.85, 0.8 * tenue))
		var ancho: float = BARRA / f.insectos.size()
		for n in f.insectos.size():
			var tramo := Rect2(X_BARRA + n * ancho, y + 6, ancho - 3, FILA - 11)
			draw_rect(tramo, Color(0.18, 0.2, 0.24))
			var vida: int = f.insectos[n][0]
			if vida > 0:
				draw_rect(Rect2(tramo.position, Vector2(tramo.size.x * vida / f.insectos[n][1], tramo.size.y)),
					color if color.get_luminance() > 0.25 else Color(0.6, 0.6, 0.66))
			else:
				var medio := tramo.get_center()
				for d in [Vector2(4, 4), Vector2(4, -4)]:
					draw_line(medio - d, medio + d, Color(0.85, 0.35, 0.35), 1.5)
		draw_string(letra, Vector2(X_BARRA + BARRA + 4, y + 16), "fuera" if fuera else str(f.total),
			HORIZONTAL_ALIGNMENT_RIGHT, 40, 14, Color(1, 1, 1, 0.45 if fuera else 1.0))
