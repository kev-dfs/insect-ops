extends Node3D
## Dibuja el mar y el agua que entra en la isla, con olas y espuma en la orilla.

const Config = preload("res://scripts/config.gd")
const Mapa = preload("res://scripts/mapa.gd")
const Ajustes = preload("res://scripts/ajustes.gd")

const _LEJOS := 600.0

const SOMBREADO := """
shader_type spatial;
render_mode blend_mix, cull_disabled, depth_draw_opaque;
uniform vec3 hondo : source_color = vec3(0.05, 0.30, 0.62);
uniform vec3 claro : source_color = vec3(0.16, 0.55, 0.84);
uniform vec3 bajo : source_color = vec3(0.28, 0.82, 0.80);
uniform vec3 espuma : source_color = vec3(0.95, 0.99, 1.0);
uniform float calma = 0.0;   // jardín: lejos el agua se aquieta (sin dibujo que parezca pixelado)
varying vec3 mundo;

void vertex() {
	mundo = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	VERTEX.y += sin(mundo.x * 0.9 + TIME * 1.6) * 0.05 + sin(mundo.z * 1.3 + TIME * 1.1) * 0.035;
}

void fragment() {
	float ola = sin(mundo.x * 0.55 + sin(mundo.z * 0.35) * 2.0 + TIME * 0.9) * sin(mundo.z * 0.6 - TIME * 0.7);
	float cresta = smoothstep(0.80, 0.98, sin(mundo.x * 0.23 + mundo.z * 0.31 + sin(mundo.x * 0.11) * 3.0 + TIME * 1.2));
	vec3 color = mix(hondo, claro, smoothstep(-0.5, 0.9, ola));
	float orilla = COLOR.r;   // 1 junto a la tierra, 0 mar adentro
	color = mix(color, bajo, orilla);
	float borde = smoothstep(0.45, 0.85, orilla + sin(TIME * 2.2 + (mundo.x + mundo.z) * 1.9) * 0.18);
	// Las crestas van cortadas a ratos, para que no parezcan franjas.
	cresta *= smoothstep(0.2, 0.9, sin(mundo.x * 0.47 - mundo.z * 0.21 + TIME * 0.4) * sin(mundo.z * 0.19 + 1.7));
	float lejos = smoothstep(15.0, 70.0, length(VERTEX)) * calma;
	color = mix(color, mix(hondo, claro, 0.45), lejos);
	cresta *= 1.0 - lejos;
	ALBEDO = mix(color, espuma, max(borde * 0.85, cresta * 0.22));
	ALPHA = mix(0.82, 0.95, borde);
	ROUGHNESS = 0.25;
}
"""

var mapa: Mapa
var _malla := MeshInstance3D.new()
var _material := ShaderMaterial.new()
var _version := -1
var _generacion := -1
var _nivel := 0


func _init(m: Mapa) -> void:
	mapa = m
	var sombreado := Shader.new()
	sombreado.code = SOMBREADO
	_material.shader = sombreado
	if Ajustes.jardin():
		# Colores más apagados, como el resto del jardín, y agua quieta a lo lejos.
		_material.set_shader_parameter("hondo", Color(0.13, 0.31, 0.46))
		_material.set_shader_parameter("claro", Color(0.22, 0.44, 0.58))
		_material.set_shader_parameter("bajo", Color(0.34, 0.56, 0.55))
		_material.set_shader_parameter("espuma", Color(0.88, 0.90, 0.88))
		_material.set_shader_parameter("calma", 1.0)
	add_child(_malla)


func _process(delta: float) -> void:
	if _version != mapa.version_agua:
		# Al subir, la superficie se levanta de a poco.
		if _generacion == mapa.generaciones and mapa.nivel_agua > _nivel:
			position.y -= mapa.nivel_agua - _nivel
		elif _generacion != mapa.generaciones:
			position.y = 0.0
		_nivel = mapa.nivel_agua
		_generacion = mapa.generaciones
		_version = mapa.version_agua
		rehacer()
	position.y = move_toward(position.y, 0.0, delta * 0.7)


# Se rehace entera cada vez que se abre un hueco al nivel del mar, así que tiene
# que ser rápida: lee los bloques directo, sin preguntar celda por celda.
func rehacer() -> void:
	var v := PackedVector3Array()
	var c := PackedColorArray()
	var lado := Config.ANCHO
	var nivel := mapa.nivel_agua
	var alto := mapa.superficie()
	# Cuánta tierra toca cada esquina, a la altura del mar y, si subió, al fondo.
	var orilla_mar := _orillas(nivel)
	var orilla_fondo := _orillas(0) if nivel > 0 else orilla_mar
	for x in lado:
		for z in lado:
			var y := alto
			var orillas := orilla_mar
			# Seco al nivel del mar; puede quedar un charco al fondo.
			if nivel > 0 and mapa.mojado[x + lado * (z + lado * nivel)] == 0:
				if mapa.bloques[x + lado * z] != Mapa.AIRE:
					continue
				y = Config.NIVEL_AGUA
				orillas = orilla_fondo
			var e := x + (lado + 1) * z
			_cuadro(v, c, Vector3(x, y, z), 1.0, 1.0,
				orillas[e], orillas[e + 1], orillas[e + lado + 2], orillas[e + lado + 1])
	# El mar abierto, alrededor del mapa.
	_cuadro(v, c, Vector3(-_LEJOS, alto, -_LEJOS), _LEJOS * 2 + lado, _LEJOS, 0.0, 0.0, 0.0, 0.0)
	_cuadro(v, c, Vector3(-_LEJOS, alto, lado), _LEJOS * 2 + lado, _LEJOS, 0.0, 0.0, 0.0, 0.0)
	_cuadro(v, c, Vector3(-_LEJOS, alto, 0), _LEJOS, lado, 0.0, 0.0, 0.0, 0.0)
	_cuadro(v, c, Vector3(lado, alto, 0), _LEJOS, lado, 0.0, 0.0, 0.0, 0.0)

	var normales := PackedVector3Array()
	normales.resize(v.size())
	normales.fill(Vector3.UP)
	var datos := []
	datos.resize(Mesh.ARRAY_MAX)
	datos[Mesh.ARRAY_VERTEX] = v
	datos[Mesh.ARRAY_NORMAL] = normales
	datos[Mesh.ARRAY_COLOR] = c
	var malla := ArrayMesh.new()
	malla.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, datos)
	malla.surface_set_material(0, _material)
	_malla.mesh = malla


# Para cada esquina (x, z) de esa capa: 0 sin tierra al lado, 1 con dos o más.
func _orillas(capa: int) -> PackedFloat32Array:
	var lado := Config.ANCHO
	var n := PackedFloat32Array()
	n.resize((lado + 1) * (lado + 1))
	var base := lado * lado * capa
	for z in lado:
		for x in lado:
			if mapa.bloques[base + x + lado * z] == Mapa.AIRE:
				continue
			var e := x + (lado + 1) * z
			for k: int in [e, e + 1, e + lado + 1, e + lado + 2]:
				n[k] = minf(n[k] + 0.5, 1.0)
	return n


# Las orillas van de la esquina (x, z) en el sentido del reloj.
func _cuadro(v: PackedVector3Array, c: PackedColorArray, p: Vector3, ancho: float, largo: float,
		a: float, b: float, d: float, e: float) -> void:
	var p1 := p + Vector3(ancho, 0, 0)
	var p2 := p + Vector3(ancho, 0, largo)
	var p3 := p + Vector3(0, 0, largo)
	v.append(p)
	v.append(p1)
	v.append(p2)
	v.append(p)
	v.append(p2)
	v.append(p3)
	c.append(Color(a, 0, 0))
	c.append(Color(b, 0, 0))
	c.append(Color(d, 0, 0))
	c.append(Color(a, 0, 0))
	c.append(Color(d, 0, 0))
	c.append(Color(e, 0, 0))
