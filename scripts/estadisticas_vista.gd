extends VBoxContainer
## La pestaña "Estadísticas" del historial: una tabla por jugador y tres gráficos.
## - Daño a rivales por jugador: barras de mayor a menor, cada una con su nombre y número.
## - Daño por arma: barras de un solo color (ahí el color no distingue jugadores).
## - Vida de cada jugador turno a turno: una línea por jugador, con su nombre al final.
##   Al pasar el mouse, una línea guía muestra los valores de ese turno.
## El color de cada jugador nunca va solo: siempre lleva su nombre al lado.

const Registro = preload("res://scripts/registro.gd")
const Config = preload("res://scripts/config.gd")
const Estilo = preload("res://scripts/estilo.gd")
const Iconos = preload("res://scripts/iconos.gd")

const TEXTO := Color(0.88, 0.9, 0.94)
const TENUE := Color(0.6, 0.64, 0.7)
const GUIA := Color(0.24, 0.29, 0.37)
const ANCHO := 820

var _tabla := GridContainer.new()
var _por_jugador := Barras.new()
var _por_arma := Barras.new()
var _vida := Lineas.new()


func _init() -> void:
	add_theme_constant_override("separation", 14)
	custom_minimum_size.x = ANCHO
	_tabla.columns = 6
	_tabla.add_theme_constant_override("h_separation", 22)
	_tabla.add_theme_constant_override("v_separation", 4)
	_tabla.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	add_child(_tabla)
	var dos := HBoxContainer.new()
	dos.add_theme_constant_override("separation", 24)
	add_child(dos)
	dos.add_child(_bloque("Daño a rivales", _por_jugador))
	dos.add_child(_bloque("Daño por arma", _por_arma))
	add_child(_bloque("Vida de cada jugador, turno a turno", _vida))


## Vuelve a dibujar todo con lo que dice el registro.
func mostrar(registro: Registro, jugadores: int) -> void:
	var datos := registro.estadisticas(jugadores)
	_llenar_tabla(datos.jugadores, jugadores)
	var filas: Array = []
	for k in jugadores:
		filas.append({"nombre": Config.NOMBRES_EQUIPO[k], "valor": datos.jugadores[k].hecho,
			"color": Registro.color_de(k)})
	filas.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.valor > b.valor)
	_por_jugador.poner(filas, "Nadie le ha quitado vida a un rival todavía.")
	filas = []
	for a: Array in datos.armas:
		filas.append({"nombre": Registro.nombre_causa(a[0]), "valor": a[1], "color": Estilo.AMARILLO,
			"icono": Iconos.DE_CAUSA.get(a[0], "explosion")})
	_por_arma.poner(filas, "Ningún arma ha dañado a un rival todavía.")
	var series: Array = []
	for k in jugadores:
		series.append({"nombre": Config.NOMBRES_EQUIPO[k], "color": Registro.color_de(k),
			"valores": datos.vida.map(func(v: Array) -> int: return v[k])})
	_vida.poner(series)


func _llenar_tabla(datos: Array, jugadores: int) -> void:
	for n in _tabla.get_children():
		n.free()
	for t in ["Jugador", "Hizo", "Recibió", "Bajas", "Mejor golpe", "En pie"]:
		_tabla.add_child(_celda(t.to_upper(), 12, TENUE, t != "Jugador"))
	var orden := range(jugadores)
	orden.sort_custom(func(a: int, b: int) -> bool: return datos[a].hecho > datos[b].hecho)
	for k: int in orden:
		var nombre := HBoxContainer.new()
		nombre.add_theme_constant_override("separation", 8)
		var muestra := ColorRect.new()
		muestra.color = Registro.color_de(k)
		muestra.custom_minimum_size = Vector2(10, 10)
		muestra.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		nombre.add_child(muestra)
		nombre.add_child(_celda(Config.NOMBRES_EQUIPO[k], 16, TEXTO))
		_tabla.add_child(nombre)
		var d: Dictionary = datos[k]
		for v in [d.hecho, d.recibido, d.bajas, d.mejor, d.en_pie]:
			_tabla.add_child(_celda(str(v), 16, TEXTO, true))


func _celda(texto: String, tam: int, color: Color, derecha := false) -> Label:
	var l := Label.new()
	l.text = texto
	l.add_theme_font_size_override("font_size", tam)
	l.add_theme_color_override("font_color", color)
	if derecha:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	return l


func _bloque(titulo: String, grafico: Control) -> VBoxContainer:
	var caja := VBoxContainer.new()
	caja.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	caja.add_theme_constant_override("separation", 6)
	caja.add_child(Estilo.encabezado(titulo, 13, TENUE))
	caja.add_child(grafico)
	return caja


static func _fuente() -> Font:
	return ThemeDB.fallback_font


## Barras horizontales: nombre (o ícono y nombre) a la izquierda, barra y número.
class Barras extends Control:
	const FILA := 26.0
	const GRUESO := 14.0
	const NOMBRE := 150.0
	var filas: Array = []
	var vacio := ""

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func poner(f: Array, si_no_hay: String) -> void:
		filas = f
		vacio = si_no_hay
		custom_minimum_size.y = maxf(FILA * filas.size(), FILA) + 4
		queue_redraw()

	func _draw() -> void:
		var fuente := ThemeDB.fallback_font
		if filas.is_empty():
			draw_string(fuente, Vector2(0, 18), vacio, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, TENUE)
			return
		var maximo := 1
		for f in filas:
			maximo = maxi(maximo, f.valor)
		var largo := size.x - NOMBRE - 44
		for n in filas.size():
			var f: Dictionary = filas[n]
			var y := n * FILA
			var x := 0.0
			if f.has("icono"):
				draw_texture_rect(Iconos.textura(f.icono), Rect2(0, y + 4, 18, 18), false)
				x = 24
			draw_string(fuente, Vector2(x, y + 19), f.nombre, HORIZONTAL_ALIGNMENT_LEFT, NOMBRE - x - 6, 15, TEXTO)
			var ancho := maxf(largo * f.valor / maximo, 3.0)
			var barra := StyleBoxFlat.new()
			barra.bg_color = f.color
			barra.corner_radius_top_right = 4
			barra.corner_radius_bottom_right = 4
			draw_style_box(barra, Rect2(NOMBRE, y + (FILA - GRUESO) / 2 - 1, ancho, GRUESO))
			draw_string(fuente, Vector2(NOMBRE + ancho + 6, y + 19), str(f.valor), HORIZONTAL_ALIGNMENT_LEFT, -1,
				15, TEXTO)


## Una línea por jugador. Un solo eje: vida, de cero al máximo.
class Lineas extends Control:
	const IZQ := 40.0      # espacio para los números del eje
	const DER := 90.0      # espacio para el nombre al final de cada línea
	const ARR := 10.0
	const ABA := 22.0      # espacio para los turnos
	var series: Array = []
	var _guia := -1        # el punto bajo el mouse

	func _init() -> void:
		custom_minimum_size.y = 230
		mouse_exited.connect(func() -> void:
			_guia = -1
			queue_redraw())

	func poner(s: Array) -> void:
		series = s
		queue_redraw()

	func _puntos() -> int:
		return series[0].valores.size() if not series.is_empty() else 0

	func _maximo() -> int:
		var m := 1
		for s in series:
			for v in s.valores:
				m = maxi(m, v)
		return m

	func _x(n: int) -> float:
		var area := size.x - IZQ - DER
		return IZQ + (area * n / float(_puntos() - 1) if _puntos() > 1 else 0.0)

	func _y(v: float) -> float:
		return ARR + (size.y - ARR - ABA) * (1.0 - v / _maximo())

	func _gui_input(evento: InputEvent) -> void:
		if evento is InputEventMouseMotion and _puntos() > 1:
			var paso := (size.x - IZQ - DER) / float(_puntos() - 1)
			var n := clampi(roundi((evento.position.x - IZQ) / paso), 0, _puntos() - 1)
			if n != _guia:
				_guia = n
				queue_redraw()

	func _draw() -> void:
		var fuente := ThemeDB.fallback_font
		if _puntos() < 2:
			draw_string(fuente, Vector2(0, 24), "Juega más turnos para ver cómo va la pelea.",
				HORIZONTAL_ALIGNMENT_LEFT, -1, 15, TENUE)
			return
		# Guías del eje: 0, mitad y máximo, tenues.
		var maximo := _maximo()
		for v in [0, maximo / 2, maximo]:
			var y := _y(v)
			draw_line(Vector2(IZQ, y), Vector2(size.x - DER, y), GUIA, 1.0)
			draw_string(fuente, Vector2(0, y + 5), str(v), HORIZONTAL_ALIGNMENT_RIGHT, IZQ - 8, 12, TENUE)
		# Turnos abajo, sin amontonarse.
		var cada := maxi(1, ceili(_puntos() / 10.0))
		for n in range(0, _puntos(), cada):
			var texto := "Ahora" if n == _puntos() - 1 else "T%d" % (n + 1)
			draw_string(fuente, Vector2(_x(n) - 20, size.y - 4), texto, HORIZONTAL_ALIGNMENT_CENTER, 40, 12, TENUE)
		if (_puntos() - 1) % cada != 0:
			draw_string(fuente, Vector2(_x(_puntos() - 1) - 20, size.y - 4), "Ahora", HORIZONTAL_ALIGNMENT_CENTER,
				40, 12, TENUE)
		# Las líneas.
		for s in series:
			var puntos := PackedVector2Array()
			for n in _puntos():
				puntos.append(Vector2(_x(n), _y(s.valores[n])))
			draw_polyline(puntos, s.color, 2.0, true)
		# El nombre al final de cada línea, separados para que no se tapen.
		var finales: Array = []
		for s in series:
			finales.append([_y(s.valores[-1]), s])
		finales.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
		var minimo := -INF
		for f in finales:
			var y := maxf(f[0], minimo + 15.0)
			minimo = y
			var x := size.x - DER + 8
			draw_circle(Vector2(size.x - DER, f[0]), 3.0, f[1].color)
			draw_string(fuente, Vector2(x, y + 5), f[1].nombre, HORIZONTAL_ALIGNMENT_LEFT, DER - 8, 13, TEXTO)
		if _guia >= 0:
			_dibujar_guia(fuente)

	# Línea guía vertical y una caja con la vida de cada jugador en ese punto, de mayor a menor.
	func _dibujar_guia(fuente: Font) -> void:
		var x := _x(_guia)
		draw_line(Vector2(x, ARR), Vector2(x, size.y - ABA), TENUE, 1.0)
		var filas: Array = []
		for s in series:
			filas.append([s.valores[_guia], s])
			draw_circle(Vector2(x, _y(s.valores[_guia])), 4.5, Color(0.07, 0.09, 0.13))
			draw_circle(Vector2(x, _y(s.valores[_guia])), 3.0, s.color)
		filas.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0])
		var alto := 22.0 + 18.0 * filas.size()
		var caja := Rect2(x + 12, ARR, 150, alto)
		if caja.end.x > size.x:
			caja.position.x = x - 12 - caja.size.x
		var fondo := StyleBoxFlat.new()
		fondo.bg_color = Color(0.06, 0.08, 0.12, 0.96)
		fondo.border_color = GUIA
		fondo.set_border_width_all(1)
		fondo.set_corner_radius_all(4)
		draw_style_box(fondo, caja)
		var titulo := "Ahora" if _guia == _puntos() - 1 else "Turno %d" % (_guia + 1)
		draw_string(fuente, caja.position + Vector2(10, 17), titulo, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, TENUE)
		for n in filas.size():
			var y := caja.position.y + 36 + 18 * n
			draw_rect(Rect2(caja.position.x + 10, y - 9, 8, 8), filas[n][1].color)
			draw_string(fuente, Vector2(caja.position.x + 24, y), filas[n][1].nombre, HORIZONTAL_ALIGNMENT_LEFT, 80,
				13, TEXTO)
			draw_string(fuente, Vector2(caja.position.x + 24, y), str(filas[n][0]), HORIZONTAL_ALIGNMENT_RIGHT,
				116, 13, TEXTO)
