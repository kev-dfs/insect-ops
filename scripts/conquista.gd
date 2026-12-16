extends Node3D
## La celebración al ganar: junto al insecto que sobrevive sube un mástil, se iza la
## bandera del ganador (con un insecto dibujado) que flamea, y caen papelitos.
## En el estilo clásico es de cubos; en el jardín, el mástil es un tallo, la bandera es de tela
## y caen pétalos.
## Se pone en el suelo con `position`; la bandera cuelga hacia +X.

const SUBE := 1.0          # segundos que tarda en crecer el mástil
const IZA := 1.4           # segundos que tarda la bandera en subir
const ALTO := 3.6          # alto del mástil, en bloques
const LADO := 0.22         # lado de cada cubo de la bandera
const Ajustes = preload("res://scripts/ajustes.gd")
const Iconos = preload("res://scripts/iconos.gd")
const TELA := """
shader_type spatial;
render_mode cull_disabled;
uniform sampler2D dibujo : source_color, filter_linear_mipmap;
void vertex() {
	float x = UV.x;
	VERTEX.z += sin(TIME * 6.0 - x * 7.0) * 0.13 * x;
	VERTEX.y += sin(TIME * 4.0 - x * 5.0) * 0.03 * x;
}
void fragment() {
	ALBEDO = texture(dibujo, UV).rgb;
	ROUGHNESS = 0.85;
	BACKLIGHT = ALBEDO * 0.35;
}
"""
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
	if Ajustes.jardin():
		_jardin()
		return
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


# Jardín: mástil de tallo, bandera de tela con el insecto del equipo y lluvia de pétalos.
func _jardin() -> void:
	var tallo := CylinderMesh.new()
	tallo.top_radius = 0.035
	tallo.bottom_radius = 0.055
	tallo.height = ALTO
	tallo.material = _material(Color(0.46, 0.58, 0.26))
	_mastil.mesh = tallo
	add_child(_mastil)
	var baya := SphereMesh.new()
	baya.radius = 0.11
	baya.height = 0.22
	var brillante := _material(color)   # la punta, del color del ganador
	brillante.roughness = 0.3
	baya.material = brillante
	_punta.mesh = baya
	add_child(_punta)
	var piedra := MeshInstance3D.new()
	var redonda := SphereMesh.new()
	redonda.radius = 0.3
	redonda.height = 0.3
	redonda.material = _material(Color(0.55, 0.53, 0.49))
	piedra.mesh = redonda
	piedra.position.y = 0.05
	add_child(piedra)

	var tela := MeshInstance3D.new()
	var plano := PlaneMesh.new()
	plano.orientation = PlaneMesh.FACE_Z
	plano.size = Vector2(1.76, 1.1)
	plano.subdivide_width = 14
	plano.subdivide_depth = 6
	tela.mesh = plano
	var sombreado := Shader.new()
	sombreado.code = TELA
	var m := ShaderMaterial.new()
	m.shader = sombreado
	m.set_shader_parameter("dibujo", ImageTexture.create_from_image(Iconos.bandera(color)))
	tela.material_override = m
	tela.position = Vector3(0.06 + 0.88, -0.55, 0)
	_bandera.add_child(tela)
	add_child(_bandera)

	_papelitos.emitting = false
	_papelitos.one_shot = true
	_papelitos.amount = 70
	_papelitos.lifetime = 4.5
	_papelitos.explosiveness = 0.85
	_papelitos.direction = Vector3.UP
	_papelitos.spread = 60.0
	_papelitos.initial_velocity_min = 1.2   # no muy alto: que caigan cerca de la bandera, no por todo el cielo
	_papelitos.initial_velocity_max = 2.6
	_papelitos.gravity = Vector3(0, -1.6, 0)   # los pétalos caen despacio, planeando
	_papelitos.angular_velocity_min = -180.0
	_papelitos.angular_velocity_max = 180.0
	_papelitos.damping_min = 1.8
	_papelitos.damping_max = 2.8
	_papelitos.particle_flag_rotate_y = true
	var petalo := SphereMesh.new()
	petalo.radius = 0.06
	petalo.height = 0.016
	petalo.radial_segments = 8
	petalo.rings = 4
	var tinta := StandardMaterial3D.new()
	tinta.vertex_color_use_as_albedo = true
	tinta.cull_mode = BaseMaterial3D.CULL_DISABLED
	petalo.material = tinta
	_papelitos.mesh = petalo
	var colores := Gradient.new()
	colores.offsets = PackedFloat32Array([0.0, 0.3, 0.6, 1.0])
	colores.colors = PackedColorArray([color.lightened(0.2), Color(1.0, 0.82, 0.88), Color(1.0, 0.97, 0.9),
		Color(1.0, 0.86, 0.35)])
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
