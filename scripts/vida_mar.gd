extends Node3D
## Vida en el agua del jardín: de vez en cuando, alrededor de la isla, salta un pez, pasa flotando una
## hoja, patina un zapatero de agua, caen unas gotas o se ve un pato a lo lejos. Solo es dibujo: no
## toca las reglas ni usa el azar de la partida (en línea todos siguen iguales).
## Va dentro de agua_vista.gd, así que sube con el agua.

const Config = preload("res://scripts/config.gd")
const Mapa = preload("res://scripts/mapa.gd")
const Sonidos = preload("res://scripts/sonidos.gd")

const ESPERA_MIN := 4.0
const ESPERA_MAX := 10.0

var mapa: Mapa
var _azar := RandomNumberGenerator.new()
var _espera := 2.5
var _vivos: Array[Dictionary] = []   # { nodo, tiempo, dura, mover: Callable }
var _luego: Array = []               # [segundos que faltan, Callable]: lo que pasa un poco después


func _init(m: Mapa) -> void:
	mapa = m
	_azar.randomize()


func _process(delta: float) -> void:
	_espera -= delta
	if _espera <= 0.0:
		_espera = _azar.randf_range(ESPERA_MIN, ESPERA_MAX)
		_algo()
	for k in range(_luego.size() - 1, -1, -1):
		_luego[k][0] -= delta
		if _luego[k][0] <= 0.0:
			var hacer: Callable = _luego[k][1]
			_luego.remove_at(k)
			hacer.call()
	for k in range(_vivos.size() - 1, -1, -1):
		var v: Dictionary = _vivos[k]
		v.tiempo += delta
		var t: float = v.tiempo / v.dura
		if t >= 1.0:
			(v.nodo as Node3D).queue_free()
			_vivos.remove_at(k)
		else:
			(v.mover as Callable).call(v.nodo, t, v.tiempo)


## Cuántas cosas hay ahora en el agua (para las pruebas).
func cuantos() -> int:
	return _vivos.size()


## Hace aparecer una cosa al azar (también lo usan las pruebas y las fotos).
func _algo(cual := "") -> void:
	if cual == "":
		var r := _azar.randf()
		cual = "pez" if r < 0.32 else "hoja" if r < 0.56 else "zapatero" if r < 0.8 else "gotas" if r < 0.92 else "pato"
	match cual:
		"pez":
			_pez(_lugar(4.0, 14.0))
		"hoja":
			_hoja()
		"zapatero":
			_zapatero(_lugar(2.0, 10.0))
		"gotas":
			for k in _azar.randi_range(3, 6):
				var p := _lugar(1.0, 12.0)
				_luego.append([k * _azar.randf_range(0.15, 0.4), func() -> void: _onda(p, 0.9, 1.3)])
		"pato":
			_pato()


# Un punto en el agua de afuera, a `cerca`..`lejos` bloques del borde del mapa, a la altura del mar.
func _lugar(cerca: float, lejos: float) -> Vector3:
	var centro := Vector3(Config.ANCHO / 2.0, 0.0, Config.ANCHO / 2.0)
	var angulo := _azar.randf() * TAU
	var r := Config.ANCHO * 0.72 + _azar.randf_range(cerca, lejos)
	var p := centro + Vector3(cos(angulo), 0.0, sin(angulo)) * r
	p.y = mapa.superficie() + 0.02
	return p


func _sumar(nodo: Node3D, dura: float, mover: Callable) -> void:
	add_child(nodo)
	_vivos.append({"nodo": nodo, "tiempo": 0.0, "dura": dura, "mover": mover})
	mover.call(nodo, 0.0, 0.0)


func _material(color: Color, mate := 0.6) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = mate
	return m


func _elipse(padre: Node3D, tam: Vector3, color: Color, donde := Vector3.ZERO, mate := 0.6) -> MeshInstance3D:
	var forma := SphereMesh.new()
	forma.radius = 0.5
	forma.height = 1.0
	forma.radial_segments = 16
	forma.rings = 8
	var m := MeshInstance3D.new()
	m.mesh = forma
	m.material_override = _material(color, mate)
	m.scale = tam
	m.position = donde
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	padre.add_child(m)
	return m


## Un anillo que se abre en el agua y se borra.
func _onda(p: Vector3, tam := 1.6, dura := 1.6) -> void:
	var anillo := MeshInstance3D.new()
	var forma := TorusMesh.new()
	forma.inner_radius = 0.86
	forma.outer_radius = 1.0
	forma.rings = 24
	forma.ring_segments = 4
	anillo.mesh = forma
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = Color(0.92, 0.96, 1.0, 0.7)
	anillo.material_override = m
	anillo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	anillo.position = p
	_sumar(anillo, dura, func(n: Node3D, t: float, _s: float) -> void:
		var r := lerpf(0.15, tam, 1.0 - pow(1.0 - t, 2.0))
		n.scale = Vector3(r, 0.08, r)
		((n as MeshInstance3D).material_override as StandardMaterial3D).albedo_color.a = 0.7 * (1.0 - t))


# Un pez (como los de un estanque) salta del agua y vuelve a entrar un poco más allá.
func _pez(p: Vector3) -> void:
	var pez := Node3D.new()
	var naranjo := Color(0.95, 0.48, 0.16) if _azar.randf() < 0.7 else Color(0.92, 0.9, 0.84)
	_elipse(pez, Vector3(0.42, 0.5, 1.25), naranjo, Vector3.ZERO, 0.35)
	_elipse(pez, Vector3(0.3, 0.3, 0.45), naranjo.lerp(Color.WHITE, 0.45), Vector3(0, 0.1, 0.25), 0.35)
	var cola := _elipse(pez, Vector3(0.08, 0.55, 0.45), naranjo.darkened(0.15), Vector3(0, 0.05, -0.72), 0.4)
	cola.rotation.x = 0.3
	_elipse(pez, Vector3(0.06, 0.3, 0.5), naranjo.darkened(0.1), Vector3(0, 0.3, 0.05), 0.4)   # aleta de arriba
	for lado in [-1.0, 1.0]:
		_elipse(pez, Vector3(0.08, 0.08, 0.08), Color(0.05, 0.05, 0.06), Vector3(0.17 * lado, 0.08, 0.45), 0.2)
	var hacia := Vector3(_azar.randf_range(-1.0, 1.0), 0.0, _azar.randf_range(-1.0, 1.0)).normalized()
	pez.scale = Vector3.ONE * 2.0   # para un insecto, un pez es enorme
	var largo := _azar.randf_range(4.5, 6.5)
	var alto := _azar.randf_range(2.6, 3.6)
	var desde := p - hacia * largo / 2.0
	var hasta := p + hacia * largo / 2.0
	_onda(desde, 2.2)
	_luego.append([1.25, func() -> void:
		_onda(hasta, 3.0)
		_onda(hasta, 1.6, 1.1)])
	Sonidos.tocar("chapoteo")
	_sumar(pez, 1.3, func(n: Node3D, t: float, _s: float) -> void:
		var donde := desde.lerp(hasta, t)
		donde.y += sin(t * PI) * alto - 0.1
		n.position = donde
		# Mira hacia donde va: sube con la nariz arriba y baja con la nariz abajo.
		var subida := cos(t * PI) * alto * PI / largo
		n.look_at(donde + hacia + Vector3.UP * subida, Vector3.UP, true)
		n.get_child(2).rotation.y = sin(t * 30.0) * 0.4)   # la cola se mueve


# Una hoja seca pasa flotando, girando despacio y meciéndose con las olas.
func _hoja() -> void:
	var hoja := Node3D.new()
	var color: Color = [Color(0.78, 0.45, 0.16), Color(0.62, 0.7, 0.25), Color(0.85, 0.66, 0.24)][_azar.randi() % 3]
	_elipse(hoja, Vector3(0.9, 0.06, 1.7), color, Vector3.ZERO, 0.8)
	_elipse(hoja, Vector3(0.06, 0.08, 1.6), color.darkened(0.25), Vector3(0, 0.02, 0), 0.8)   # la vena del medio
	_elipse(hoja, Vector3(0.05, 0.05, 0.5), Color(0.42, 0.28, 0.14), Vector3(0, 0.02, -1.0), 0.8)   # el tallito
	var inicio := _lugar(2.0, 9.0)
	var paso := Vector3(-(inicio.z - Config.ANCHO / 2.0), 0.0, inicio.x - Config.ANCHO / 2.0).normalized()
	if _azar.randf() < 0.5:
		paso = -paso
	var giro := _azar.randf_range(-0.4, 0.4)
	_sumar(hoja, 26.0, func(n: Node3D, t: float, s: float) -> void:
		n.position = inicio + paso * s * 0.7 + Vector3.UP * sin(s * 1.6) * 0.04
		n.rotation = Vector3(sin(s * 1.3) * 0.06, s * giro, sin(s * 1.1) * 0.06)
		n.scale = Vector3.ONE * 2.2 * minf(1.0, minf(t * 8.0, (1.0 - t) * 8.0)))


# Un zapatero de agua: patina a tirones sobre el agua, dejando anillos donde apoya.
func _zapatero(p: Vector3) -> void:
	var bicho := Node3D.new()
	var oscuro := Color(0.2, 0.17, 0.14)
	_elipse(bicho, Vector3(0.18, 0.14, 0.7), oscuro, Vector3(0, 0.18, 0))
	for k in 3:
		for lado in [-1.0, 1.0]:
			var pata := _elipse(bicho, Vector3(0.04, 0.04, 0.9), oscuro, Vector3(0.45 * lado, 0.1, (k - 1) * 0.3))
			pata.rotation.y = lado * (0.9 + (k - 1) * 0.5)
	bicho.scale = Vector3.ONE * 1.5
	var hacia := Vector3(_azar.randf_range(-1.0, 1.0), 0.0, _azar.randf_range(-1.0, 1.0)).normalized()
	var donde := p
	var saltos: Array[Vector3] = [p]
	for k in 6:
		hacia = hacia.rotated(Vector3.UP, _azar.randf_range(-0.8, 0.8))
		donde += hacia * _azar.randf_range(0.8, 1.6)
		saltos.append(donde)
	_sumar(bicho, 6.0, func(n: Node3D, t: float, _s: float) -> void:
		var tramo := t * (saltos.size() - 1)
		var k := mini(int(tramo), saltos.size() - 2)
		var f: float = smoothstep(0.0, 0.35, tramo - k)   # un tirón rápido y queda quieto
		var antes: Vector3 = saltos[k]
		var despues: Vector3 = saltos[k + 1]
		n.position = antes.lerp(despues, f)
		if antes.distance_to(despues) > 0.01:
			n.look_at(n.position + (despues - antes), Vector3.UP, true)
		if f > 0.99 and not n.has_meta("onda%d" % k):
			n.set_meta("onda%d" % k, true)
			_onda(despues, 0.7, 0.9))


# Un pato enorme (para un insecto) cruza a lo lejos.
func _pato() -> void:
	var pato := Node3D.new()
	var cafe := Color(0.55, 0.42, 0.3)
	_elipse(pato, Vector3(2.4, 1.5, 3.6), cafe, Vector3(0, 0.3, 0))
	_elipse(pato, Vector3(1.3, 1.3, 1.3), Color(0.12, 0.38, 0.22), Vector3(0, 1.9, 1.5))   # cabeza verde
	_elipse(pato, Vector3(0.9, 0.9, 0.9), cafe, Vector3(0, 1.2, 1.4))   # cuello
	_elipse(pato, Vector3(0.6, 0.25, 0.8), Color(0.95, 0.72, 0.2), Vector3(0, 1.8, 2.3))   # pico
	_elipse(pato, Vector3(1.8, 1.0, 2.2), cafe.darkened(0.2), Vector3(0, 0.75, -0.2))   # alas plegadas
	_elipse(pato, Vector3(1.0, 0.7, 0.9), cafe.darkened(0.3), Vector3(0, 0.9, -1.8))   # cola
	var centro := Vector3(Config.ANCHO / 2.0, 0.0, Config.ANCHO / 2.0)
	var angulo := _azar.randf() * TAU
	var lejos := Config.ANCHO * 1.4 + 20.0
	var desde := centro + Vector3(cos(angulo), 0.0, sin(angulo)) * lejos
	var paso := Vector3(-sin(angulo), 0.0, cos(angulo))
	desde -= paso * 40.0
	desde.y = mapa.superficie()
	pato.scale = Vector3.ONE * 3.0
	_sumar(pato, 40.0, func(n: Node3D, _t: float, s: float) -> void:
		n.position = desde + paso * s * 2.0 + Vector3.UP * sin(s * 1.2) * 0.12
		n.look_at(n.position + paso, Vector3.UP, true)
		n.rotation.z = sin(s * 1.2) * 0.04)
