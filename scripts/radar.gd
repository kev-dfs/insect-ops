extends Control
## Radar: el insecto activo al centro y "arriba" es hacia donde mira la cámara.

const Config = preload("res://scripts/config.gd")
const Mapa = preload("res://scripts/mapa.gd")
const Insecto = preload("res://scripts/insecto.gd")
const Ajustes = preload("res://scripts/ajustes.gd")

const LADO := 150.0   # chico, para tapar poco (al 75 % de opacidad salvo al apuntar: ver juego.gd)
const ESCALA := LADO / 46.0   # píxeles por bloque
const COLORES := [Color(0.42, 0.74, 0.3), Color(0.58, 0.42, 0.26), Color(0.62, 0.63, 0.66),
	Color(0.93, 0.83, 0.55), Color(0.85, 0.86, 0.85), Color(1.0, 0.15, 0.1), Color(0.62, 0.86, 1.0),
	Color(0.76, 0.52, 0.26), Color(0.55, 0.80, 0.15), Color(0.40, 0.47, 0.62)]

var mapa: Mapa
var insectos: Array = []
var meta := Vector3.INF   # en la historia: el poste celeste (si está lejos, una flecha en el borde)
var activo := 0
var giro := 0.0
var _imagen: ImageTexture
var _version := -1
var _generacion := -1
var _mapa_pintado: Image
var zona := PackedByteArray()   # lo que se inunda al subir el mar (lo pone juego.gd)
var version_zona := -1
var peligro := 0.0              # 0..1: qué tan pronto sube (la zona late más fuerte)
var _zona_imagen: ImageTexture
var _zona_pintada := -1
var _reloj := 0.0


func _init(m: Mapa) -> void:
	mapa = m
	custom_minimum_size = Vector2(LADO, LADO)
	size = custom_minimum_size
	clip_contents = true
	# En el jardín se ve suave, como el terreno; en el clásico, a cuadritos.
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR if Ajustes.jardin() else CanvasItem.TEXTURE_FILTER_NEAREST
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## Dónde cae en el radar algo que está a `delta` (x, z) del insecto activo.
static func punto(delta: Vector2, giro_camara: float) -> Vector2:
	return delta.rotated(giro_camara) * ESCALA


## 1: está más arriba (triángulo), -1: más abajo (triángulo al revés), 0: círculo.
static func altura_relativa(diferencia: float) -> int:
	if diferencia > 1.5:
		return 1
	return -1 if diferencia < -1.5 else 0


func _icono(p: Vector2, forma: int, radio: float, color: Color) -> void:
	if forma == 0:
		draw_circle(p, radio * 0.85, color)
		return
	# Triángulo con la punta hacia arriba (1) o hacia abajo (-1).
	var r := radio * 1.25
	draw_colored_polygon(PackedVector2Array([p + Vector2(0, -r * forma),
		p + Vector2(r * 0.95, r * 0.65 * forma), p + Vector2(-r * 0.95, r * 0.65 * forma)]), color)


func refrescar() -> void:
	if _version != mapa.version:
		_version = mapa.version
		if _generacion != mapa.generaciones or _mapa_pintado == null \
				or _mapa_pintado.get_width() != Config.ANCHO:
			_generacion = mapa.generaciones
			_mapa_pintado = Image.create(Config.ANCHO, Config.ANCHO, false, Image.FORMAT_RGBA8)
			for x in Config.ANCHO:
				for z in Config.ANCHO:
					_pintar(x, z)
			_imagen = ImageTexture.create_from_image(_mapa_pintado)
		elif not mapa.columnas_cambiadas.is_empty():
			# Solo lo que cambió: repintar el mapa entero daría tirones.
			for c: Vector2i in mapa.columnas_cambiadas:
				_pintar(c.x, c.y)
			_imagen.update(_mapa_pintado)
		mapa.columnas_cambiadas.clear()
	if _zona_pintada != version_zona:
		_zona_pintada = version_zona
		_pintar_zona()
	_reloj += get_process_delta_time()
	queue_redraw()


# La zona por inundar, a rayas celestes (se distinguen aunque no se vean bien los colores).
func _pintar_zona() -> void:
	if zona.size() != Config.ANCHO * Config.ANCHO or zona.count(1) == 0:
		_zona_imagen = null
		return
	var img := Image.create(Config.ANCHO, Config.ANCHO, false, Image.FORMAT_RGBA8)
	for x in Config.ANCHO:
		for z in Config.ANCHO:
			if zona[x + Config.ANCHO * z] == 1:
				img.set_pixel(x, z, Color(0.55, 0.9, 1.0) if (x + z) % 3 != 0 else Color(0.2, 0.5, 0.95))
	_zona_imagen = ImageTexture.create_from_image(img)


func _pintar(x: int, z: int) -> void:
	_mapa_pintado.set_pixel(x, z, color_columna(mapa, x, z))


## El color de una columna vista desde arriba: el bloque de encima, más claro si es más alto.
## Transparente si no hay tierra o está bajo el agua.
static func color_columna(m: Mapa, x: int, z: int) -> Color:
	var h := m.altura(x, z)
	if h <= 0 or m.inundada(x, z):
		return Color(0, 0, 0, 0)
	var t := m.tipo(Vector3i(x, h - 1, z))
	var base: Color = COLORES[t - 1]
	if t == Mapa.PASTO and m.estilo == Mapa.Estilo.NEVADO:
		base = Color(0.95, 0.97, 1.0)
	return base.darkened(0.35).lightened(minf(h, 9) * 0.05)


## El mapa entero visto desde arriba, sobre el color del mar (para la vista previa del menú).
static func imagen_de(m: Mapa) -> Image:
	var lado: int = m.alturas.size()
	lado = int(sqrt(lado))
	var img := Image.create(lado, lado, false, Image.FORMAT_RGBA8)
	var mar := Color(0.12, 0.38, 0.66)
	for x in lado:
		for z in lado:
			var c := color_columna(m, x, z)
			img.set_pixel(x, z, mar.blend(c))
	return img


const CELESTE := Color(0.45, 0.85, 1.0)


func _dibujar_meta(p: Vector2, centro: Vector2) -> void:
	var dentro := Rect2(Vector2.ONE * 10, size - Vector2.ONE * 20)
	if dentro.has_point(p):
		draw_circle(p, 7.0, Color.BLACK)
		draw_circle(p, 5.0, CELESTE)
		draw_arc(p, 10.0, 0, TAU, 20, CELESTE, 2.0)
		return
	# Lejos: una flecha celeste en el borde, apuntando hacia ella.
	var hacia := (p - centro).normalized()
	var escala := minf((size.x / 2.0 - 12.0) / maxf(absf(hacia.x), 0.001), (size.y / 2.0 - 12.0) / maxf(absf(hacia.y), 0.001))
	var punta := centro + hacia * escala
	var lado := Vector2(-hacia.y, hacia.x)
	var flecha := PackedVector2Array([punta + hacia * 6.0, punta - hacia * 6.0 + lado * 6.0, punta - hacia * 6.0 - lado * 6.0])
	draw_colored_polygon(flecha, CELESTE)
	draw_polyline(PackedVector2Array([flecha[0], flecha[1], flecha[2], flecha[0]]), Color.BLACK, 1.5)


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.08, 0.25, 0.45, 0.85))
	if insectos.is_empty() or _imagen == null:
		return
	var centro := size / 2.0
	var yo: Insecto = insectos[activo]
	var mio := Vector2(yo.pos.x, yo.pos.z)
	draw_set_transform(centro + punto(-mio, giro), giro, Vector2.ONE * ESCALA)
	draw_texture(_imagen, Vector2.ZERO)
	if _zona_imagen != null and peligro > 0.0:
		var alfa := lerpf(0.35, 0.55 + 0.4 * sin(_reloj * 6.0), clampf(peligro, 0.0, 1.0))
		draw_texture(_zona_imagen, Vector2.ZERO, Color(1, 1, 1, alfa))
	draw_set_transform(Vector2.ZERO)
	if meta != Vector3.INF:
		_dibujar_meta(centro + punto(Vector2(meta.x, meta.z) - mio, giro), centro)
	for i: Insecto in insectos:
		if not i.vivo:
			continue
		var p := centro + punto(Vector2(i.pos.x, i.pos.z) - mio, giro)
		# Solo los cercanos: lo que se ve aquí está más o menos a tiro.
		if not Rect2(Vector2.ONE * 6, size - Vector2.ONE * 12).has_point(p):
			continue
		# Un solo ícono por insecto: su forma dice si está más arriba o más abajo.
		var nivel_relativo := 0 if i == yo else altura_relativa(i.pos.y - yo.pos.y)
		_icono(p, nivel_relativo, 8.0, Color.BLACK)
		_icono(p, nivel_relativo, 6.0, Config.COLORES_EQUIPO[i.equipo])
		if i == yo:
			draw_arc(p, 10.0, 0, TAU, 20, Color.WHITE, 2.0)
	draw_rect(Rect2(Vector2.ZERO, size), Color.WHITE, false, 2.0)
