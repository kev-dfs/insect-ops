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
	vista.own_world_3d = true
	vista.transparent_bg = false
	vista.msaa_3d = Viewport.MSAA_2X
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
	var bicho := InsectoVista.new(Insecto.new(tipo, equipo, Vector3.ZERO))
	bicho.cuerpo.rotation.y = 0.7
	vista.add_child(bicho)
	return bicho
