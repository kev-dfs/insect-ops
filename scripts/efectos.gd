extends Node3D
## Pedacitos que saltan y destello de explosión (solo decoración).

var _piezas := []  # [nodo, velocidad, vida, peso]
var _cubo := BoxMesh.new()
var _materiales := {}


func _init() -> void:
	_cubo.size = Vector3.ONE * 0.22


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
	var bola := MeshInstance3D.new()
	var esfera := SphereMesh.new()
	esfera.radius = radio
	esfera.height = radio * 2.0
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = Color(1.0, 0.72, 0.2, 0.85)
	esfera.material = m
	bola.mesh = esfera
	bola.position = donde
	bola.scale = Vector3.ONE * 0.2
	add_child(bola)
	var t := bola.create_tween().set_parallel()
	t.tween_property(bola, "scale", Vector3.ONE, 0.18)
	t.tween_property(m, "albedo_color:a", 0.0, 0.35)
	t.chain().tween_callback(bola.queue_free)


## Lengua de fuego hacia `direccion`: pedazos que avanzan y se apagan.
func llamarada(desde: Vector3, direccion: Vector3, largo: float) -> void:
	for k in 90:
		var d := direccion.normalized() + Vector3(randf() - 0.5, randf() - 0.5, randf() - 0.5) * 0.55
		var color: Color = [Color(1.0, 0.86, 0.2), Color(1.0, 0.52, 0.08), Color(0.9, 0.2, 0.05)][randi() % 3]
		var vida := randf_range(0.3, 0.6)
		_pieza(desde + d * randf_range(0.2, 1.0), color, d * (largo / 0.55) * randf_range(0.5, 1.0), vida, 0.0)


## Una bocanada gris que queda atrás (la estela de una bomba).
func humo(donde: Vector3) -> void:
	_pieza(donde, Color(0.75, 0.76, 0.8), Vector3(randf() - 0.5, randf(), randf() - 0.5), 0.45, 0.0)


func _pieza(donde: Vector3, color: Color, velocidad: Vector3, vida: float, peso: float) -> void:
	var n := MeshInstance3D.new()
	n.mesh = _cubo
	n.material_override = _material(color)
	n.position = donde
	add_child(n)
	_piezas.append([n, velocidad, vida, peso])


## Número que sube y se desvanece, por ejemplo "-25".
func numero(donde: Vector3, texto: String, color: Color) -> void:
	var n := Label3D.new()
	n.text = texto
	n.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	n.fixed_size = true
	n.no_depth_test = true
	n.font_size = 56
	n.pixel_size = 0.0011
	n.outline_size = 16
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
		if pieza[2] <= 0.0:
			n.queue_free()
			_piezas.remove_at(i)


func _material(color: Color) -> StandardMaterial3D:
	if not _materiales.has(color):
		var m := StandardMaterial3D.new()
		m.albedo_color = color
		_materiales[color] = m
	return _materiales[color]
