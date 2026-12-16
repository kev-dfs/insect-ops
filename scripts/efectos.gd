extends Node3D
## Pedacitos que saltan y destello de explosión (solo decoración). En el jardín son bolitas
## (tierra, polvo, humo y llama), no cubos: el mismo estilo suave que el terreno.

const Ajustes = preload("res://scripts/ajustes.gd")

## Cada destello avisa dónde y de qué tamaño, para que la cámara tiemble (juego.gd).
signal estallo(donde: Vector3, radio: float)

var _piezas := []  # [nodo, velocidad, vida, peso] y, si es llama, [..., vida inicial]
var _llamas_vivas := 0
const COLORES_LLAMA := [Color(1.0, 0.92, 0.35), Color(1.0, 0.6, 0.12), Color(0.92, 0.25, 0.06), Color(0.35, 0.3, 0.3)]
var _cubo: Mesh = BoxMesh.new()   # la forma de cada pedacito (una bolita en el jardín)
var _materiales := {}
const NUMERO_LETRA := 80
var _bola_destello := SphereMesh.new()   # una sola para todos los destellos (radio 1, se escala)


func _init() -> void:
	if Ajustes.jardin():
		var bolita := SphereMesh.new()
		bolita.radius = 0.12
		bolita.height = 0.24
		bolita.radial_segments = 8
		bolita.rings = 4
		_cubo = bolita
	else:
		(_cubo as BoxMesh).size = Vector3.ONE * 0.22


func escombros(donde: Vector3, color: Color, cuantos: int = 1) -> void:
	for i in cuantos:
		var n := MeshInstance3D.new()
		n.mesh = _cubo
		n.material_override = _material(color)
		n.position = donde + Vector3(randf() - 0.5, randf() - 0.5, randf() - 0.5) * 0.7
		add_child(n)
		var v := Vector3(randf_range(-4, 4), randf_range(3, 9), randf_range(-4, 4))
		_piezas.append([n, v, randf_range(0.6, 1.3), 20.0])


func destello(donde: Vector3, radio: float) -> void:
	estallo.emit(donde, radio)
	var bola := MeshInstance3D.new()
	# Antes cada destello armaba su esfera (64 × 32 caras): con las 5 bombas del ataque aéreo se notaba.
	if _bola_destello.radial_segments != 20:
		_bola_destello.radius = 1.0
		_bola_destello.height = 2.0
		_bola_destello.radial_segments = 20
		_bola_destello.rings = 10
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = Color(1.0, 0.72, 0.2, 0.85)
	bola.mesh = _bola_destello
	bola.material_override = m
	bola.position = donde
	bola.scale = Vector3.ONE * radio * 0.2
	add_child(bola)
	var t := bola.create_tween().set_parallel()
	t.tween_property(bola, "scale", Vector3.ONE * radio, 0.18)
	t.tween_property(m, "albedo_color:a", 0.0, 0.35)
	t.chain().tween_callback(bola.queue_free)


## Una bocanada gris que queda atrás (la estela de una bomba).
## Polvito que levantan las patas al correr: sale bajo, flota y se apaga rápido.
func polvo(donde: Vector3) -> void:
	var v := Vector3(randf_range(-0.6, 0.6), randf_range(0.4, 1.0), randf_range(-0.6, 0.6))
	_pieza(donde + Vector3(randf() - 0.5, 0.0, randf() - 0.5) * 0.4, Color(0.78, 0.7, 0.56), v, 0.35, 0.0, 0.4)


func humo(donde: Vector3) -> void:
	_pieza(donde, Color(0.75, 0.76, 0.8), Vector3(randf() - 0.5, randf(), randf() - 0.5), 0.45, 0.0)


## Un poco de llama continua: cubos que salen de la boca, crecen, pasan de
## amarillo a rojo y se apagan antes de `largo` (donde la llama choca).
func llama(desde: Vector3, direccion: Vector3, largo: float) -> void:
	if _llamas_vivas >= 160:
		return
	var d := direccion.normalized()
	for k in 6:
		var desvio := Vector3(randf() - 0.5, randf() - 0.5, randf() - 0.5) * 0.28
		var rapidez := randf_range(9.0, 12.0)
		var vida := maxf(largo, 0.4) / rapidez * randf_range(0.75, 1.0)
		var n := MeshInstance3D.new()
		n.mesh = _cubo
		n.material_override = _material_llama()
		n.position = desde + d * randf_range(0.05, 0.3)
		n.scale = Vector3.ONE * 0.6
		add_child(n)
		_piezas.append([n, (d + desvio).normalized() * rapidez, vida, -1.5, vida])
		_llamas_vivas += 1


## Humo gris que sube cuando termina el chorro.
func humo_llama(donde: Vector3) -> void:
	for k in 8:
		_pieza(donde + Vector3(randf() - 0.5, randf() * 0.5, randf() - 0.5), Color(0.45, 0.45, 0.48),
			Vector3(randf() - 0.5, randf_range(1.0, 2.0), randf() - 0.5), randf_range(0.6, 1.0), -0.5)


func _material_llama() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = Color(1.0, 0.9, 0.3)
	return m


func _pieza(donde: Vector3, color: Color, velocidad: Vector3, vida: float, peso: float, tam := 1.0) -> void:
	var n := MeshInstance3D.new()
	n.scale = Vector3.ONE * tam
	n.mesh = _cubo
	n.material_override = _material(color)
	n.position = donde
	add_child(n)
	_piezas.append([n, velocidad, vida, peso])


## Número que sube y se desvanece, por ejemplo "-25".
## `escala`: más grande para los golpes fuertes.
func numero(donde: Vector3, texto: String, color: Color, escala := 1.0) -> void:
	var n := Label3D.new()
	n.text = texto
	n.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	n.fixed_size = true
	n.no_depth_test = true
	# Siempre el mismo tamaño de letra; lo grande o chico va en pixel_size. Con un tamaño por golpe,
	# cada número nuevo obligaba a dibujar las letras de nuevo y daba un tirón.
	n.font_size = NUMERO_LETRA
	n.pixel_size = 0.0011 * 56.0 / NUMERO_LETRA * escala
	n.outline_size = roundi(16 * NUMERO_LETRA / 56.0)
	n.modulate = color
	n.position = donde
	add_child(n)
	var t := n.create_tween()
	t.tween_property(n, "position", donde + Vector3.UP * 1.2, 1.2)
	t.parallel().tween_property(n, "modulate:a", 0.0, 0.5).set_delay(0.7)
	t.tween_callback(n.queue_free)


## Línea que deja una bala.
func estela(desde: Vector3, hasta: Vector3) -> void:
	if desde.distance_to(hasta) < 0.2:
		return
	var n := MeshInstance3D.new()
	var malla := BoxMesh.new()
	malla.size = Vector3(0.04, 0.04, desde.distance_to(hasta))
	n.mesh = malla
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = Color(1.0, 0.92, 0.45)
	n.material_override = m
	add_child(n)
	n.look_at_from_position((desde + hasta) / 2.0, hasta,
		Vector3.UP if absf((hasta - desde).normalized().y) < 0.99 else Vector3.RIGHT)
	get_tree().create_timer(0.05).timeout.connect(n.queue_free)


func _process(delta: float) -> void:
	for i in range(_piezas.size() - 1, -1, -1):
		var pieza: Array = _piezas[i]
		var n: MeshInstance3D = pieza[0]
		pieza[1].y -= pieza[3] * delta
		pieza[2] -= delta
		n.position += pieza[1] * delta
		n.rotate_x(delta * 7.0)
		n.rotate_y(delta * 5.0)
		if pieza.size() > 4:   # llama: crece y cambia de color mientras se apaga
			var t := 1.0 - clampf(pieza[2] / pieza[4], 0.0, 1.0)
			n.scale = Vector3.ONE * lerpf(0.6, 2.2, t)
			var tramo := t * (COLORES_LLAMA.size() - 1)
			var k := mini(int(tramo), COLORES_LLAMA.size() - 2)
			var color: Color = COLORES_LLAMA[k].lerp(COLORES_LLAMA[k + 1], tramo - k)
			color.a = 1.0 - t * t
			(n.material_override as StandardMaterial3D).albedo_color = color
		if pieza[2] <= 0.0:
			if pieza.size() > 4:
				_llamas_vivas -= 1
			n.queue_free()
			_piezas.remove_at(i)


func _material(color: Color) -> StandardMaterial3D:
	if not _materiales.has(color):
		var m := StandardMaterial3D.new()
		m.albedo_color = color
		_materiales[color] = m
	return _materiales[color]
