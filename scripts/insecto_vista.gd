extends Node3D
## Dibuja un insecto armado con cubos. Mira hacia -Z.

const Config = preload("res://scripts/config.gd")
const Insecto = preload("res://scripts/insecto.gd")

const OSCURO := Color(0.13, 0.11, 0.12)
const BLANCO := Color(0.97, 0.97, 0.97)

var insecto: Insecto
var cuerpo := Node3D.new()
var etiqueta := Label3D.new()
var armas := Node3D.new()   # el arma que lleva en la mano (solo el activo)
var _tubos: Array[Node3D] = []
var _caparazon: MeshInstance3D
var _patas: Array[Node3D] = []
var _alas: Array[Node3D] = []
var _materiales := {}
var _tiempo := 0.0
var _embestida := Vector3.ZERO   # hacia dónde se lanza al atacar sin arma
var _impulso := 0.0              # lo que queda de esa embestida


func _init(i: Insecto) -> void:
	insecto = i
	add_child(cuerpo)
	var color: Color = Config.COLORES_EQUIPO[i.equipo]
	match i.tipo:
		Config.Tipo.LIBELULA: _libelula(color)
		Config.Tipo.SALTAMONTES: _saltamontes(color)
		Config.Tipo.HORMIGA: _hormiga(color)
		_: _escarabajo(color)
	_crear_armas()
	_caparazon = _caja(Vector3(0, 0.48, 0.05), Vector3(0.86, 0.72, 0.96), Color(0.8, 0.95, 1.0, 0.3))
	_caparazon.visible = false
	etiqueta.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	etiqueta.font_size = 56
	etiqueta.fixed_size = true    # el número se lee igual de cerca que de lejos
	etiqueta.pixel_size = 0.00075
	etiqueta.outline_size = 16
	etiqueta.modulate = color
	etiqueta.position = Vector3(0, 1.15, 0)
	add_child(etiqueta)
	position = i.pos


func actualizar(delta: float, camina: bool, en_mapa := false, es_activo := false) -> void:
	visible = insecto.vivo or insecto.por_explotar
	_impulso = maxf(_impulso - delta * 3.0, 0.0)
	position = insecto.pos + _embestida * sin(_impulso * PI)
	# En el mapa completo se ven todos, aunque haya cerros delante.
	etiqueta.no_depth_test = en_mapa
	etiqueta.text = ("▼ %d" if en_mapa and es_activo else "%d") % insecto.vida
	if insecto.caparazon:
		etiqueta.text += " ◆"
	_caparazon.visible = insecto.caparazon
	_tiempo += delta
	for k in _patas.size():
		var vaiven := sin(_tiempo * 16.0 + k * PI) * 0.45 if camina else 0.0
		_patas[k].rotation.x = vaiven
	for k in _alas.size():
		var lado := -1.0 if _alas[k].position.x < 0 else 1.0
		var aleteo := 0.35 if not insecto.en_suelo else 0.08
		_alas[k].rotation.z = lado * (0.18 + sin(_tiempo * (40.0 if not insecto.en_suelo else 9.0)) * aleteo)


func mostrar_arma(cual: int, inclinacion: float) -> void:
	armas.visible = cual >= 0
	armas.rotation.x = inclinacion
	for k in _tubos.size():
		_tubos[k].visible = k == cual


func _crear_armas() -> void:
	armas.position = Vector3(0.36, 0.62, 0.0)
	cuerpo.add_child(armas)
	var verde := Color(0.25, 0.34, 0.2)
	var bazuca := Node3D.new()
	_caja(Vector3(0, 0, -0.05), Vector3(0.18, 0.18, 0.72), verde, bazuca)
	_caja(Vector3(0, 0, -0.44), Vector3(0.24, 0.24, 0.1), OSCURO, bazuca)
	_caja(Vector3(0, 0, 0.33), Vector3(0.22, 0.22, 0.07), OSCURO, bazuca)
	var metralleta := Node3D.new()
	_caja(Vector3(0, 0, 0.02), Vector3(0.14, 0.18, 0.34), Color(0.3, 0.31, 0.34), metralleta)
	_caja(Vector3(0, 0.03, -0.3), Vector3(0.06, 0.06, 0.34), OSCURO, metralleta)
	_caja(Vector3(0, -0.15, 0.04), Vector3(0.07, 0.16, 0.09), OSCURO, metralleta)
	var tnt := Node3D.new()
	_caja(Vector3(0, -0.02, -0.12), Vector3(0.28, 0.28, 0.28), Color(0.86, 0.16, 0.10), tnt)
	_caja(Vector3(0, -0.02, -0.12), Vector3(0.29, 0.09, 0.29), BLANCO, tnt)
	var granada := Node3D.new()
	_caja(Vector3(0, 0, -0.1), Vector3(0.2, 0.22, 0.2), Color(0.18, 0.42, 0.16), granada)
	_caja(Vector3(0, 0.14, -0.1), Vector3(0.07, 0.07, 0.07), Color(0.75, 0.76, 0.8), granada)
	var escopeta := Node3D.new()
	for lado in [-0.04, 0.04]:
		_caja(Vector3(lado, 0.02, -0.28), Vector3(0.07, 0.07, 0.5), OSCURO, escopeta)
	_caja(Vector3(0, -0.05, 0.1), Vector3(0.12, 0.14, 0.3), Color(0.55, 0.34, 0.16), escopeta)
	var mina := Node3D.new()
	_caja(Vector3(0, -0.02, -0.12), Vector3(0.34, 0.09, 0.34), Color(0.22, 0.24, 0.27), mina)
	_caja(Vector3(0, 0.05, -0.12), Vector3(0.1, 0.05, 0.1), Color(1.0, 0.15, 0.1), mina)
	var llamas := Node3D.new()
	_caja(Vector3(0, -0.02, 0.1), Vector3(0.22, 0.22, 0.34), Color(0.85, 0.3, 0.08), llamas)
	_caja(Vector3(0, 0, -0.3), Vector3(0.09, 0.09, 0.48), OSCURO, llamas)
	_caja(Vector3(0, 0, -0.57), Vector3(0.13, 0.13, 0.07), Color(1.0, 0.75, 0.15), llamas)
	var radio := Node3D.new()   # con la radio pide el ataque aéreo
	_caja(Vector3(0, 0, -0.08), Vector3(0.14, 0.26, 0.1), Color(0.25, 0.34, 0.2), radio)
	_caja(Vector3(0.04, 0.24, -0.08), Vector3(0.025, 0.24, 0.025), OSCURO, radio)
	for n in [bazuca, metralleta, tnt, granada, escopeta, mina, llamas, radio]:
		armas.add_child(n)
		_tubos.append(n)
	armas.visible = false


## Se lanza hacia `donde` y vuelve (solo se ve; no lo mueve de verdad).
func embestir(donde: Vector3) -> void:
	_embestida = (donde - insecto.pos) * 0.8
	_impulso = 1.0


func _caja(donde: Vector3, tam: Vector3, color: Color, padre: Node3D = cuerpo) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	var malla := BoxMesh.new()
	malla.size = tam
	n.mesh = malla
	if not _materiales.has(color):
		var m := StandardMaterial3D.new()
		m.albedo_color = color
		m.roughness = 0.8
		if color.a < 1.0:
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			m.cull_mode = BaseMaterial3D.CULL_DISABLED
		_materiales[color] = m
	n.material_override = _materiales[color]
	n.position = donde
	padre.add_child(n)
	return n


func _nodo(donde: Vector3, lista: Array[Node3D]) -> Node3D:
	var n := Node3D.new()
	n.position = donde
	cuerpo.add_child(n)
	lista.append(n)
	return n


func _ojos(y: float, z: float, separacion: float, tam: float) -> void:
	for lado in [-1.0, 1.0]:
		_caja(Vector3(lado * separacion, y, z), Vector3.ONE * tam, BLANCO)
		_caja(Vector3(lado * separacion, y, z - tam * 0.5), Vector3(tam * 0.5, tam * 0.55, 0.03), OSCURO)


func _seis_patas(ancho: float, alto: float, zs: Array) -> void:
	var k := 0
	for z in zs:
		for lado in [-1.0, 1.0]:
			var pata := _nodo(Vector3(lado * ancho, alto, z), _patas)
			_caja(Vector3(lado * 0.07, -0.02, 0), Vector3(0.16, 0.06, 0.06), OSCURO, pata)
			_caja(Vector3(lado * 0.15, -alto * 0.5, 0), Vector3(0.06, alto, 0.06), OSCURO, pata)
			k += 1


func _libelula(color: Color) -> void:
	_caja(Vector3(0, 0.45, -0.08), Vector3(0.28, 0.26, 0.34), color)
	_caja(Vector3(0, 0.52, -0.34), Vector3(0.3, 0.24, 0.22), color.darkened(0.2))
	_ojos(0.58, -0.43, 0.12, 0.17)
	for k in 4:
		_caja(Vector3(0, 0.45, 0.18 + k * 0.17), Vector3(0.14, 0.14, 0.15), color if k % 2 == 0 else OSCURO)
	for z in [-0.14, 0.06]:
		for lado in [-1.0, 1.0]:
			var ala := _nodo(Vector3(lado * 0.12, 0.6, z), _alas)
			_caja(Vector3(lado * 0.36, 0, 0), Vector3(0.68, 0.02, 0.15), Color(0.75, 0.93, 1.0, 0.6), ala)
	_seis_patas(0.12, 0.34, [-0.18, -0.04, 0.1])


func _saltamontes(color: Color) -> void:
	_caja(Vector3(0, 0.34, 0.08), Vector3(0.28, 0.24, 0.6), color)
	_caja(Vector3(0, 0.48, 0.14), Vector3(0.22, 0.05, 0.52), color.darkened(0.3))
	_caja(Vector3(0, 0.5, -0.3), Vector3(0.3, 0.34, 0.24), color.lightened(0.15))
	_ojos(0.6, -0.42, 0.09, 0.12)
	for lado in [-1.0, 1.0]:
		var antena := _caja(Vector3(lado * 0.09, 0.82, -0.36), Vector3(0.03, 0.36, 0.03), OSCURO)
		antena.rotation = Vector3(-0.5, 0, -lado * 0.3)
		# Patas traseras grandes y dobladas hacia arriba.
		var muslo := _caja(Vector3(lado * 0.22, 0.46, 0.22), Vector3(0.11, 0.13, 0.48), color.darkened(0.15))
		muslo.rotation.x = -0.75
		_caja(Vector3(lado * 0.25, 0.32, 0.45), Vector3(0.06, 0.64, 0.06), OSCURO)
	_seis_patas(0.13, 0.24, [-0.24, -0.04])


func _hormiga(color: Color) -> void:
	_caja(Vector3(0, 0.46, -0.3), Vector3(0.4, 0.34, 0.32), color)
	_caja(Vector3(0, 0.36, -0.02), Vector3(0.2, 0.2, 0.24), color.darkened(0.25))
	_caja(Vector3(0, 0.36, 0.14), Vector3(0.08, 0.08, 0.1), OSCURO)
	_caja(Vector3(0, 0.42, 0.34), Vector3(0.38, 0.34, 0.34), color)
	_ojos(0.52, -0.46, 0.11, 0.12)
	for lado in [-1.0, 1.0]:
		_caja(Vector3(lado * 0.11, 0.33, -0.5), Vector3(0.07, 0.07, 0.16), OSCURO)
		_caja(Vector3(lado * 0.13, 0.72, -0.34), Vector3(0.03, 0.22, 0.03), OSCURO)
		_caja(Vector3(lado * 0.13, 0.82, -0.44), Vector3(0.03, 0.03, 0.2), OSCURO)
	_seis_patas(0.11, 0.3, [-0.14, 0.0, 0.12])


func _escarabajo(color: Color) -> void:
	_caja(Vector3(0, 0.38, 0.08), Vector3(0.62, 0.3, 0.6), color)
	_caja(Vector3(0, 0.58, 0.1), Vector3(0.48, 0.12, 0.46), color)
	_caja(Vector3(0, 0.66, 0.1), Vector3(0.28, 0.06, 0.3), color.lightened(0.2))
	_caja(Vector3(0, 0.66, 0.11), Vector3(0.04, 0.09, 0.5), OSCURO)  # separación del caparazón
	_caja(Vector3(0, 0.36, -0.32), Vector3(0.34, 0.26, 0.22), OSCURO)
	_ojos(0.44, -0.43, 0.1, 0.11)
	var cuerno := _caja(Vector3(0, 0.62, -0.46), Vector3(0.09, 0.34, 0.09), OSCURO)
	cuerno.rotation.x = -0.6
	_caja(Vector3(0, 0.78, -0.57), Vector3(0.2, 0.08, 0.08), OSCURO)
	_seis_patas(0.27, 0.26, [-0.14, 0.08, 0.28])
