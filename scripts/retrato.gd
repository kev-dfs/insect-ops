extends RefCounted
## Escena chica para mostrar un insecto girando (menú y tarjeta del turno).
## Para que también se vean los insectos oscuros (equipo Negro):
## - fondo gris azulado, más claro que los paneles;
## - una luz de contorno desde atrás que marca la silueta;
## - un pedestal claro bajo las patas.

const Config = preload("res://scripts/config.gd")
const Insecto = preload("res://scripts/insecto.gd")
const InsectoVista = preload("res://scripts/insecto_vista.gd")

const FONDO := Color(0.17, 0.21, 0.28)


## Arma la escena dentro de `vista` y devuelve el nodo que hay que girar.
static func armar(vista: SubViewport, tipo: int, equipo: int, desde: Vector3, mirar: Vector3, fov: float) -> InsectoVista:
	_escena(vista, desde, mirar, fov)
	var bicho := InsectoVista.new(Insecto.new(tipo, equipo, Vector3.ZERO))
	bicho.cuerpo.rotation.y = 0.7
	vista.add_child(bicho)
	return bicho


## La Cigarra, que narra la historia: no juega, así que se arma aquí con piezas simples.
## Colores neutros (café grisáceo, alas transparentes): no es de ningún equipo.
static func cigarra(vista: SubViewport, desde: Vector3, mirar: Vector3, fov: float) -> Node3D:
	_escena(vista, desde, mirar, fov)
	var bicho := Node3D.new()
	bicho.rotation.y = PI - 0.8   # de tres cuartos, con la cabeza hacia la cámara
	bicho.scale = Vector3.ONE * 0.7
	vista.add_child(bicho)
	var cafe := Color(0.42, 0.38, 0.30)
	_pieza(bicho, Vector3(0.42, 0.34, 0.78), Vector3(0, 0.32, -0.12), cafe)            # abdomen
	_pieza(bicho, Vector3(0.48, 0.36, 0.36), Vector3(0, 0.36, 0.28), cafe.lightened(0.12))  # tórax
	_pieza(bicho, Vector3(0.52, 0.26, 0.22), Vector3(0, 0.38, 0.5), cafe.darkened(0.1))     # cabeza ancha
	for lado in [-1.0, 1.0]:
		_pieza(bicho, Vector3.ONE * 0.16, Vector3(0.27 * lado, 0.42, 0.52), Color(0.16, 0.13, 0.12))   # ojos saltones
		# Alas grandes, en tejado sobre el cuerpo y más largas que él.
		var ala := _pieza(bicho, Vector3(0.3, 0.02, 0.9), Vector3(0.2 * lado, 0.5, -0.22), Color(0.62, 0.68, 0.6, 0.3))
		ala.rotation = Vector3(0.06, 0.1 * lado, -0.5 * lado)
		for k in 3:   # patas cortas
			var pata := _pieza(bicho, Vector3(0.06, 0.36, 0.06), Vector3(0.26 * lado, 0.16, 0.36 - k * 0.2), Color(0.22, 0.19, 0.15))
			pata.rotation = Vector3(0.0, 0.0, 0.7 * lado)   # del costado del cuerpo hacia el suelo
	return bicho


static func _pieza(padre: Node3D, tam: Vector3, donde: Vector3, color: Color) -> MeshInstance3D:
	var esfera := SphereMesh.new()
	esfera.radius = 0.5
	esfera.height = 1.0
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.5
	if color.a < 1.0:
		material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		material.cull_mode = BaseMaterial3D.CULL_DISABLED
	esfera.material = material
	var n := MeshInstance3D.new()
	n.mesh = esfera
	n.scale = tam
	n.position = donde
	padre.add_child(n)
	return n


static func _escena(vista: SubViewport, desde: Vector3, mirar: Vector3, fov: float) -> void:
	vista.own_world_3d = true
	vista.transparent_bg = false
	vista.msaa_3d = Viewport.MSAA_4X   # bordes suaves: con 2X las patas se veían en escalera
	var ambiente := Environment.new()
	ambiente.background_mode = Environment.BG_COLOR
	ambiente.background_color = FONDO
	ambiente.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	ambiente.ambient_light_color = Color(0.75, 0.77, 0.85)
	ambiente.ambient_light_energy = 1.1
	var mundo := WorldEnvironment.new()
	mundo.environment = ambiente
	vista.add_child(mundo)
	var luz := DirectionalLight3D.new()
	luz.rotation_degrees = Vector3(-45, 35, 0)
	vista.add_child(luz)
	var contorno := DirectionalLight3D.new()   # desde atrás y arriba: ilumina los bordes
	contorno.light_color = Color(0.75, 0.85, 1.0)
	contorno.light_energy = 1.6
	contorno.look_at_from_position(desde * Vector3(-1, 1, -1) + Vector3.UP * 2.0, mirar)
	vista.add_child(contorno)
	var pedestal := MeshInstance3D.new()
	var disco := CylinderMesh.new()
	disco.top_radius = 0.75
	disco.bottom_radius = 0.75
	disco.height = 0.04
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.34, 0.39, 0.48)
	disco.material = material
	pedestal.mesh = disco
	pedestal.position = Vector3(0, -0.02, 0)
	vista.add_child(pedestal)
	var camara := Camera3D.new()
	camara.fov = fov
	vista.add_child(camara)
	camara.look_at_from_position(desde, mirar)
