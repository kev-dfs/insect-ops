extends Node3D
## La celebración al ganar: junto al insecto que sobrevive sube un mástil, se iza la
## bandera del ganador (de cubos, con un insecto dibujado) que flamea, y caen papelitos.
## Se pone en el suelo con `position`; la bandera cuelga hacia +X.

const SUBE := 1.0          # segundos que tarda en crecer el mástil
const IZA := 1.4           # segundos que tarda la bandera en subir
const ALTO := 3.6          # alto del mástil, en bloques
const LADO := 0.22         # lado de cada cubo de la bandera
const COLUMNAS := 8
# El dibujo de la bandera: # = insecto, . = color del equipo.
const DIBUJO := [
	"..#..#..",
	"...##...",
	"..####..",
	".#.##.#.",
	"...##...",
]

var color: Color
var tiempo := 0.0
var _mastil := MeshInstance3D.new()
var _punta := MeshInstance3D.new()
var _bandera := Node3D.new()
var _cuadros: Array[MeshInstance3D] = []
var _papelitos := CPUParticles3D.new()
var _lluvia := false


func _init(c: Color) -> void:
	color = c


func _ready() -> void:
	var gris := _material(Color(0.85, 0.87, 0.9))
	var palo := BoxMesh.new()
	palo.size = Vector3(0.09, ALTO, 0.09)
	palo.material = gris
	_mastil.mesh = palo
	add_child(_mastil)
	var bola := BoxMesh.new()
	bola.size = Vector3(0.2, 0.2, 0.2)
	bola.material = _material(color)   # la punta, del color del ganador
	_punta.mesh = bola
	add_child(_punta)
	var base := MeshInstance3D.new()
	var caja := BoxMesh.new()
	caja.size = Vector3(0.4, 0.16, 0.4)
	caja.material = _material(Color(0.3, 0.32, 0.36))
	base.mesh = caja
	base.position.y = 0.08
	add_child(base)

	# La bandera: un cubo por casilla del dibujo.
	var fondo := _material(color)
	var marca := _material(Color.BLACK if color.get_luminance() > 0.6 else Color.WHITE)
	var cubo := BoxMesh.new()
	cubo.size = Vector3(LADO, LADO, LADO * 0.5)
	for fila in DIBUJO.size():
		for columna in COLUMNAS:
			var m := MeshInstance3D.new()
			m.mesh = cubo
			m.material_override = marca if DIBUJO[fila][columna] == "#" else fondo
			m.position = Vector3(0.06 + (columna + 0.5) * LADO, -(fila + 0.5) * LADO, 0)
			m.set_meta("columna", columna)
			_bandera.add_child(m)
			_cuadros.append(m)
	add_child(_bandera)

	_papelitos.emitting = false
	_papelitos.one_shot = true
	_papelitos.amount = 90
	_papelitos.lifetime = 3.0
	_papelitos.explosiveness = 0.9
	_papelitos.direction = Vector3.UP
	_papelitos.spread = 70.0
	_papelitos.initial_velocity_min = 3.0
	_papelitos.initial_velocity_max = 6.0
	_papelitos.gravity = Vector3(0, -4.0, 0)
	_papelitos.angular_velocity_min = -300.0
	_papelitos.angular_velocity_max = 300.0
	_papelitos.damping_min = 1.5
	_papelitos.damping_max = 2.5
	var papel := BoxMesh.new()
	papel.size = Vector3(0.09, 0.09, 0.02)
	var tinta := StandardMaterial3D.new()
	tinta.vertex_color_use_as_albedo = true
	papel.material = tinta
	_papelitos.mesh = papel
	var colores := Gradient.new()
	colores.offsets = PackedFloat32Array([0.0, 0.33, 0.66, 1.0])
	colores.colors = PackedColorArray([color, Color(1.0, 0.78, 0.1), Color.WHITE, color.lightened(0.3)])
	_papelitos.color_initial_ramp = colores
	_papelitos.position.y = ALTO
	add_child(_papelitos)
	_mover(0.0)


func _process(delta: float) -> void:
	_mover(delta)


## true cuando la bandera ya llegó arriba.
func izada() -> bool:
	return tiempo >= SUBE + IZA


func _mover(delta: float) -> void:
	tiempo += delta
	var crece := clampf(tiempo / SUBE, 0.0, 1.0)
	crece = 1.0 - pow(1.0 - crece, 3.0)   # parte rápido y frena al final
	var alto := maxf(ALTO * crece, 0.01)
	_mastil.scale.y = alto / ALTO
	_mastil.position.y = alto / 2.0
	_punta.position.y = alto + 0.08
	var sube := clampf((tiempo - SUBE) / IZA, 0.0, 1.0)
	sube = sube * sube * (3.0 - 2.0 * sube)
	var abajo := 0.5 + DIBUJO.size() * LADO
	_bandera.visible = tiempo > SUBE * 0.6
	_bandera.position.y = lerpf(abajo, ALTO - 0.05, sube)
	# Flamea: una onda que recorre la bandera y crece hacia la punta.
	for m in _cuadros:
		var c: int = m.get_meta("columna")
		var punta := (c + 1.0) / COLUMNAS
		var onda := sin(tiempo * 7.0 - c * 0.8)
		m.position.z = onda * 0.12 * punta
		m.rotation.y = cos(tiempo * 7.0 - c * 0.8) * 0.35 * punta
	if izada() and not _lluvia:
		_lluvia = true
		_papelitos.restart()
		_papelitos.emitting = true


func _material(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	return m
