extends Node3D
## PROTOTIPO, no va en el juego (prototipos/ no se exporta): cómo se vería una partida en
## "el patio visto por un insecto", al lado del estilo de siempre, sobre la misma isla.
## Tab: cambia de estilo · V: cerca o toda la isla · Flechas: girar · Rueda: acercar · Esc: salir.
## Lo que cambia en el jardín es solo lo que se ve: el terreno, el agua y las reglas son las mismas.

const Config = preload("res://scripts/config.gd")
const Mapa = preload("res://scripts/mapa.gd")
const MapaVista = preload("res://scripts/mapa_vista.gd")
const Texturas = preload("res://scripts/texturas.gd")
const Insecto = preload("res://scripts/insecto.gd")
const InsectoVista = preload("res://scripts/insecto_vista.gd")
const AguaVista = preload("res://scripts/agua_vista.gd")

const TESELA := 64       # píxeles por cara en las texturas del jardín (las de siempre: 16)
const FINO := 3          # puntos por bloque en el terreno suave

var mapa: Mapa
var en_jardin := true
var cerca := true
var giro := 2.3
var inclinacion := 0.32
var lejos := 1.0
var foco := Vector3.ZERO

var _clasico := Node3D.new()
var _jardin := Node3D.new()
var _camara := Camera3D.new()
var _mundo := WorldEnvironment.new()
var _ambiente_clasico := Environment.new()
var _ambiente_jardin := Environment.new()
var _sol_clasico := DirectionalLight3D.new()
var _sol_jardin := DirectionalLight3D.new()
var _foto := CameraAttributesPractical.new()
var _vistas: Array = []
var _lugares_insectos: Array[Vector3] = []
var _terreno_clasico: MapaVista
var _malla_suave: MeshInstance3D
var _pasto: MultiMeshInstance3D
var _bombazos := 0
var _formas: Node3D
var _cubos_redondos := {}
var _texto := Label.new()
var _azar := RandomNumberGenerator.new()
var _suave := PackedFloat32Array()   # altura del terreno suave en cada punto de la grilla fina
var _lado_fino := 0


func _ready() -> void:
	_azar.seed = 31
	Config.ANCHO = 48
	Config.ESTILO_MAPA = Mapa.Estilo.COLINAS
	Config.TNT_ENTERRADA = false
	mapa = Mapa.new()
	mapa.generar(11)
	add_child(_mundo)
	add_child(_camara)
	add_child(_clasico)
	add_child(_jardin)
	_lugares_insectos = Insecto.posiciones_iniciales(mapa, 6, _azar)
	_armar_clasico()
	_armar_jardin()
	add_child(AguaVista.new(mapa))
	_poner_insectos()
	_elegir_paseo()
	_crear_paseantes()
	var capa := CanvasLayer.new()
	add_child(capa)
	_texto.position = Vector2(16, 12)
	_texto.add_theme_font_size_override("font_size", 18)
	_texto.add_theme_color_override("font_outline_color", Color.BLACK)
	_texto.add_theme_constant_override("outline_size", 6)
	capa.add_child(_texto)
	_mostrar()


func _armar_clasico() -> void:
	# Lo mismo que escenario.gd y mapa_vista.gd: el estilo de siempre.
	var cielo := ProceduralSkyMaterial.new()
	cielo.sky_top_color = Color(0.25, 0.52, 0.90)
	cielo.sky_horizon_color = Color(0.72, 0.86, 0.97)
	cielo.ground_horizon_color = Color(0.72, 0.86, 0.97)
	cielo.ground_bottom_color = Color(0.20, 0.42, 0.65)
	_ambiente_clasico.background_mode = Environment.BG_SKY
	_ambiente_clasico.sky = Sky.new()
	_ambiente_clasico.sky.sky_material = cielo
	_ambiente_clasico.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	_ambiente_clasico.ambient_light_color = Color(0.75, 0.80, 0.90)
	_ambiente_clasico.ambient_light_energy = 0.65
	_sol_clasico.rotation_degrees = Vector3(-52, -35, 0)
	_sol_clasico.light_energy = 0.9
	_sol_clasico.shadow_enabled = true
	_sol_clasico.directional_shadow_max_distance = 90.0
	_clasico.add_child(_sol_clasico)
	var sucios := mapa.trozos_sucios.duplicate()
	var terreno := MapaVista.new(mapa)
	_terreno_clasico = terreno
	terreno.set_process(false)
	_clasico.add_child(terreno)
	terreno.actualizar()
	mapa.trozos_sucios = sucios   # para que el terreno del jardín también se arme


func _armar_jardin() -> void:
	# Atardecer tibio: cielo celeste que baja a durazno, sol bajo y dorado, sombras suaves,
	# rincones sombreados, un poco de bruma y desenfoque de maqueta (todo se ve chiquito).
	var cielo := ProceduralSkyMaterial.new()
	cielo.sky_top_color = Color(0.34, 0.50, 0.70)
	cielo.sky_energy_multiplier = 0.65
	cielo.sky_horizon_color = Color(0.78, 0.72, 0.64)
	cielo.ground_horizon_color = Color(0.72, 0.68, 0.60)
	cielo.ground_bottom_color = Color(0.36, 0.42, 0.30)
	cielo.sun_angle_max = 18.0
	_ambiente_jardin.background_mode = Environment.BG_SKY
	_ambiente_jardin.sky = Sky.new()
	_ambiente_jardin.sky.sky_material = cielo
	_ambiente_jardin.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	_ambiente_jardin.ambient_light_energy = 0.5
	_ambiente_jardin.tonemap_mode = Environment.TONE_MAPPER_ACES
	_ambiente_jardin.tonemap_exposure = 0.85
	_ambiente_jardin.ssao_enabled = true
	_ambiente_jardin.ssao_radius = 1.4
	_ambiente_jardin.ssao_intensity = 1.4
	_ambiente_jardin.glow_enabled = false
	_ambiente_jardin.glow_intensity = 0.25
	_ambiente_jardin.glow_bloom = 0.02
	_ambiente_jardin.fog_enabled = true
	_ambiente_jardin.fog_light_color = Color(0.98, 0.86, 0.72)
	_ambiente_jardin.fog_density = 0.0008
	_ambiente_jardin.fog_aerial_perspective = 0.2
	_ambiente_jardin.adjustment_enabled = true
	_ambiente_jardin.adjustment_saturation = 0.95
	_ambiente_jardin.adjustment_contrast = 1.0
	_sol_jardin.rotation_degrees = Vector3(-42, -140, 0)
	_sol_jardin.light_color = Color(1.0, 0.92, 0.80)
	_sol_jardin.light_energy = 1.1
	_sol_jardin.shadow_opacity = 0.75   # sombras que no tapan al insecto
	_sol_jardin.shadow_enabled = true
	_sol_jardin.shadow_blur = 2.0
	_sol_jardin.directional_shadow_max_distance = 90.0
	_jardin.add_child(_sol_jardin)
	_foto.dof_blur_far_enabled = true
	_foto.dof_blur_near_enabled = false
	_foto.dof_blur_amount = 0.03

	_alturas_suaves()
	_malla_suave = _terreno_suave()
	_jardin.add_child(_malla_suave)
	_poner_formas()
	_poner_pasto()
	_poner_cosas()


# --- Terreno suave: las mismas alturas de bloques, dibujadas como lomas ---

# Alturas en una grilla fina (FINO puntos por bloque): se parte de la altura de cada columna
# y se suaviza varias veces, así los escalones se vuelven lomas. Bajo el agua, el fondo.
const TIERRAS := [Mapa.PASTO, Mapa.TIERRA, Mapa.ARENA]


## Lo alto de la tierra (pasto, tierra o arena) en una columna: lo que se dibuja como loma.
## Lo que esté encima (rocas, tablas, metal, TNT…) se dibuja con su forma, aparte.
func tierra_alto(x: int, z: int) -> int:
	for y in range(mapa.altura(x, z) - 1, -1, -1):
		if mapa.tipo(Vector3i(x, y, z)) in TIERRAS:
			return y + 1
	return 0


## Dónde se apoya un insecto en el jardín: en la loma si pisa tierra; si está sobre una roca o
## una tabla, arriba de ella (ahí el dibujo y las reglas son lo mismo).
func suelo_visible(x: float, z: float) -> float:
	var bx := clampi(int(x), 0, Config.ANCHO - 1)
	var bz := clampi(int(z), 0, Config.ANCHO - 1)
	var h := mapa.altura(bx, bz)
	return float(h) if h > tierra_alto(bx, bz) else altura_suave(x, z)


func _alturas_suaves() -> void:
	_lado_fino = Config.ANCHO * FINO + 1
	_suave.resize(_lado_fino * _lado_fino)
	for gz in _lado_fino:
		for gx in _lado_fino:
			var x := clampi(int(gx / float(FINO)), 0, Config.ANCHO - 1)
			var z := clampi(int(gz / float(FINO)), 0, Config.ANCHO - 1)
			var h := tierra_alto(x, z)
			_suave[gx + gz * _lado_fino] = float(h) if h > 0 else -0.6
	for pasada in 3:
		var copia := _suave.duplicate()
		for gz in range(1, _lado_fino - 1):
			for gx in range(1, _lado_fino - 1):
				var s := 0.0
				for dz in [-1, 0, 1]:
					for dx in [-1, 0, 1]:
						s += copia[gx + dx + (gz + dz) * _lado_fino]
				_suave[gx + gz * _lado_fino] = s / 9.0


## Altura del terreno suave en un punto del mapa (en bloques).
func altura_suave(x: float, z: float) -> float:
	var fx := clampf(x * FINO, 0.0, _lado_fino - 1.001)
	var fz := clampf(z * FINO, 0.0, _lado_fino - 1.001)
	var ix := int(fx)
	var iz := int(fz)
	var tx := fx - ix
	var tz := fz - iz
	var a := lerpf(_suave[ix + iz * _lado_fino], _suave[ix + 1 + iz * _lado_fino], tx)
	var b := lerpf(_suave[ix + (iz + 1) * _lado_fino], _suave[ix + 1 + (iz + 1) * _lado_fino], tx)
	return lerpf(a, b, tz)


# Color del suelo según lo que hay arriba de esa columna y lo empinado.
func _color_suelo(x: float, z: float, normal: Vector3) -> Color:
	var bx := clampi(int(x), 0, Config.ANCHO - 1)
	var bz := clampi(int(z), 0, Config.ANCHO - 1)
	var h := tierra_alto(bx, bz)
	var arriba := mapa.tipo(Vector3i(bx, h - 1, bz)) if h > 0 else Mapa.ARENA
	var manchas := _manchas.get_noise_2d(x * 3.0, z * 3.0) * 0.5 + 0.5
	var c: Color
	match arriba:
		Mapa.PASTO: c = Color(0.21, 0.31, 0.12).lerp(Color(0.32, 0.41, 0.16), manchas)
		Mapa.ARENA: c = Color(0.60, 0.53, 0.39).lerp(Color(0.68, 0.61, 0.45), manchas)
		Mapa.PIEDRA, Mapa.CONCRETO, Mapa.METAL: c = Color(0.50, 0.49, 0.46).lerp(Color(0.64, 0.62, 0.58), manchas)
		Mapa.MADERA: c = Color(0.42, 0.29, 0.17)
		_: c = Color(0.32, 0.23, 0.15).lerp(Color(0.40, 0.29, 0.19), manchas)
	if h <= 0:
		c = Color(0.62, 0.56, 0.42)   # fondo bajo el agua
	# En lo empinado se ve la tierra.
	var empinado := clampf((1.0 - normal.y) * 2.2, 0.0, 1.0)
	return c.lerp(Color(0.30, 0.22, 0.14).lerp(Color(0.38, 0.28, 0.18), manchas), empinado)


var _manchas := FastNoiseLite.new()
var _detalle_textura: ImageTexture


func _terreno_suave() -> MeshInstance3D:
	if _detalle_textura == null:
		_detalle_textura = _detalle()
	_manchas.seed = 3
	_manchas.frequency = 0.05
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var paso := 1.0 / FINO
	var puntos := PackedVector3Array()
	puntos.resize(_lado_fino * _lado_fino)
	for gz in _lado_fino:
		for gx in _lado_fino:
			puntos[gx + gz * _lado_fino] = Vector3(gx * paso, _suave[gx + gz * _lado_fino], gz * paso)
	for gz in _lado_fino:
		for gx in _lado_fino:
			var p := puntos[gx + gz * _lado_fino]
			var izq := puntos[maxi(gx - 1, 0) + gz * _lado_fino]
			var der := puntos[mini(gx + 1, _lado_fino - 1) + gz * _lado_fino]
			var atras := puntos[gx + maxi(gz - 1, 0) * _lado_fino]
			var adelante := puntos[gx + mini(gz + 1, _lado_fino - 1) * _lado_fino]
			var normal := (adelante - atras).cross(der - izq).normalized()
			st.set_normal(normal)
			st.set_color(_color_suelo(p.x, p.z, normal))
			st.set_uv(Vector2(p.x, p.z) * 0.5)
			st.add_vertex(p)
	for gz in _lado_fino - 1:
		for gx in _lado_fino - 1:
			var a := gx + gz * _lado_fino
			var b := a + 1
			var c := a + _lado_fino
			var d := c + 1
			for k in [a, b, c, b, d, c]:
				st.add_index(k)
	var malla := MeshInstance3D.new()
	malla.mesh = st.commit()
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	m.albedo_texture = _detalle_textura
	m.roughness = 0.95
	malla.material_override = m
	return malla


# Textura gris de grano fino que da detalle sin píxeles (se multiplica por el color del suelo).
func _detalle() -> ImageTexture:
	var img := Image.create(256, 256, false, Image.FORMAT_RGBA8)
	var ruido := FastNoiseLite.new()
	ruido.seed = 12
	ruido.frequency = 0.08
	ruido.fractal_octaves = 4
	for y in 256:
		for x in 256:
			var v := 0.75 + 0.25 * (ruido.get_noise_2d(x, y) * 0.5 + 0.5)
			img.set_pixel(x, y, Color(v, v, v))
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)


# --- Rocas, tablas, metal, TNT: cada bloque con su forma, redondeado, como cosa de verdad ---

# Color, cuán redondo (1: esfera; 0.2: casi caja), brillo y cuánto varía cada uno.
const FORMAS := {
	Mapa.PIEDRA: [Color(0.46, 0.45, 0.42), 0.45, 0.85, 0.10],
	Mapa.CONCRETO: [Color(0.62, 0.61, 0.58), 0.18, 0.9, 0.04],
	Mapa.MADERA: [Color(0.45, 0.30, 0.17), 0.22, 0.8, 0.06],
	Mapa.METAL: [Color(0.52, 0.55, 0.58), 0.15, 0.35, 0.03],
	Mapa.GOMA: [Color(0.18, 0.40, 0.42), 0.5, 0.6, 0.03],
	Mapa.HIELO: [Color(0.72, 0.86, 0.95), 0.35, 0.1, 0.03],
	Mapa.TNT: [Color(0.72, 0.14, 0.10), 0.2, 0.7, 0.0],
}


func _poner_formas() -> void:
	_formas = Node3D.new()
	_jardin.add_child(_formas)
	var por_tipo := {}
	for x in Config.ANCHO:
		for z in Config.ANCHO:
			for y in mapa.altura(x, z):
				var p := Vector3i(x, y, z)
				var tipo := mapa.tipo(p)
				if not FORMAS.has(tipo) or not _se_ve(p):
					continue
				if not por_tipo.has(tipo):
					por_tipo[tipo] = []
				por_tipo[tipo].append(p)
	for tipo: int in por_tipo:
		var datos: Array = FORMAS[tipo]
		var lista: Array = por_tipo[tipo]
		var multi := MultiMesh.new()
		multi.transform_format = MultiMesh.TRANSFORM_3D
		multi.use_colors = true
		multi.mesh = _cubo_redondo(datos[1])
		multi.instance_count = lista.size()
		for k in lista.size():
			var p: Vector3i = lista[k]
			var giro_y := _azar.randf_range(-0.08, 0.08) if tipo == Mapa.PIEDRA else 0.0
			var tam := Vector3.ONE * 1.04 * _azar.randf_range(1.0 - datos[3] * 0.5, 1.0 + datos[3] * 0.3)
			multi.set_instance_transform(k, Transform3D(Basis(Vector3.UP, giro_y).scaled(tam), Vector3(p) + Vector3.ONE * 0.5))
			var c: Color = datos[0]
			multi.set_instance_color(k, c.lightened(_azar.randf_range(0.0, datos[3])) if _azar.randf() < 0.5 else c.darkened(_azar.randf_range(0.0, datos[3])))
		var nodo := MultiMeshInstance3D.new()
		nodo.multimesh = multi
		var m := StandardMaterial3D.new()
		m.vertex_color_use_as_albedo = true
		m.vertex_color_is_srgb = true
		m.albedo_texture = _detalle_textura
		m.uv1_triplanar = true
		m.uv1_scale = Vector3.ONE * 0.6
		m.roughness = datos[2]
		if tipo == Mapa.METAL:
			m.metallic = 0.6
		if tipo == Mapa.HIELO:
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			m.albedo_color = Color(1, 1, 1, 0.8)
		nodo.material_override = m
		_formas.add_child(nodo)


# Un bloque se dibuja si toca aire o si asoma sobre la loma.
func _se_ve(p: Vector3i) -> bool:
	for d in [Vector3i.UP, Vector3i.DOWN, Vector3i.LEFT, Vector3i.RIGHT, Vector3i.FORWARD, Vector3i.BACK]:
		if mapa.dentro(p + d) and mapa.tipo(p + d) == Mapa.AIRE:
			return true
	return p.y + 1.0 > altura_suave(p.x + 0.5, p.z + 0.5) + 0.2


# Un cubo de lado 1 con las esquinas redondeadas (`redondez` 1: esfera; cerca de 0: caja).
func _cubo_redondo(redondez: float) -> ArrayMesh:
	if _cubos_redondos.has(redondez):
		return _cubos_redondos[redondez]
	var esfera := SphereMesh.new()
	esfera.radius = 0.5
	esfera.height = 1.0
	esfera.radial_segments = 24
	esfera.rings = 12
	var datos := esfera.get_mesh_arrays()
	var puntos: PackedVector3Array = datos[Mesh.ARRAY_VERTEX]
	for k in puntos.size():
		var d := puntos[k] * 2.0
		puntos[k] = Vector3(signf(d.x) * pow(absf(d.x), redondez), signf(d.y) * pow(absf(d.y), redondez),
			signf(d.z) * pow(absf(d.z), redondez)) * 0.5
	datos[Mesh.ARRAY_VERTEX] = puntos
	datos[Mesh.ARRAY_NORMAL] = null
	datos[Mesh.ARRAY_TANGENT] = null
	var st := SurfaceTool.new()
	st.create_from_arrays(datos)
	st.generate_normals()
	var malla := st.commit()
	_cubos_redondos[redondez] = malla
	return malla


# --- Texturas del jardín: suaves, sin píxeles marcados, con la misma distribución del atlas ---

func _atlas_jardin() -> ImageTexture:
	var img := Image.create(TESELA * Texturas.COLUMNAS, TESELA * Texturas.FILAS, false, Image.FORMAT_RGBA8)
	var ruido := FastNoiseLite.new()
	ruido.seed = 5
	ruido.frequency = 0.09
	var grano := FastNoiseLite.new()
	grano.seed = 9
	grano.frequency = 0.45
	for columna in Texturas.COLUMNAS:
		for fila in Texturas.FILAS:
			for y in TESELA:
				for x in TESELA:
					var u := x + columna * 97.0
					var v := y + fila * 53.0
					var n := ruido.get_noise_2d(u, v) * 0.5 + 0.5
					var g := grano.get_noise_2d(u, v) * 0.5 + 0.5
					var c := _color_jardin(columna, x, y, n, g)
					# Trizado: vetas oscuras que crecen con la fila.
					if fila > 0:
						var veta := absf(ruido.get_noise_2d(u * 2.3 + 400.0, v * 2.3))
						if veta < 0.035 * fila:
							c = c.darkened(0.45)
					img.set_pixel(columna * TESELA + x, fila * TESELA + y, c)
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)


func _color_jardin(columna: int, x: int, y: int, n: float, g: float) -> Color:
	var tierra := Color(0.33, 0.22, 0.14).lerp(Color(0.45, 0.31, 0.19), n)
	if g > 0.78:
		tierra = tierra.lerp(Color(0.62, 0.56, 0.48), 0.6)   # piedrecitas en la tierra
	match columna:
		Texturas.PASTO_ARRIBA:
			var musgo := Color(0.25, 0.38, 0.13).lerp(Color(0.42, 0.55, 0.20), n)
			return musgo.lerp(Color(0.55, 0.62, 0.28), 0.35) if g > 0.72 else musgo
		Texturas.PASTO_LADO:
			# Sin la franja verde de siempre: tierra que se oscurece arriba, con raicitas.
			var arriba := clampf(1.0 - y / (TESELA * 0.35), 0.0, 1.0)
			var c := tierra.lerp(Color(0.26, 0.30, 0.13), arriba * 0.8)
			return c.darkened(0.25) if absf(sin(x * 0.7 + n * 8.0)) < 0.06 and y > TESELA * 0.2 else c
		Texturas.TIERRA:
			return tierra
		Texturas.PIEDRA:
			return Color(0.45, 0.44, 0.42).lerp(Color(0.66, 0.64, 0.60), n).lerp(Color(0.38, 0.37, 0.35), g * 0.3)
		Texturas.ARENA:
			return Color(0.76, 0.66, 0.47).lerp(Color(0.88, 0.80, 0.60), g)
		Texturas.CONCRETO:   # en el jardín: una baldosa de piedra
			var junta := x < 2 or y < 2
			return Color(0.50, 0.48, 0.45) if junta else Color(0.66, 0.64, 0.60).lerp(Color(0.72, 0.70, 0.66), n)
		Texturas.TNT:
			var franja := y > TESELA * 0.4 and y < TESELA * 0.6
			return Color(0.92, 0.88, 0.78) if franja else Color(0.70, 0.15, 0.10).lerp(Color(0.82, 0.22, 0.14), n)
		Texturas.HIELO:
			return Color(0.74, 0.88, 0.96).lerp(Color(0.92, 0.97, 1.0), n)
		Texturas.MADERA:   # corteza con vetas largas
			var veta := sin(x * 0.35 + n * 6.0) * 0.5 + 0.5
			return Color(0.36, 0.23, 0.13).lerp(Color(0.55, 0.38, 0.22), veta)
		Texturas.GOMA:
			return Color(0.20, 0.42, 0.45).lerp(Color(0.28, 0.52, 0.55), n)
		Texturas.METAL:
			return Color(0.50, 0.53, 0.57).lerp(Color(0.70, 0.73, 0.76), n * 0.6 + float(y) / TESELA * 0.4)
		Texturas.NIEVE:
			return Color(0.90, 0.93, 0.97).lerp(Color.WHITE, n)
		Texturas.NIEVE_LADO:
			return Color(0.92, 0.95, 0.98) if y < TESELA * 0.3 else tierra
	return tierra


# --- Pasto: briznas que se mecen con el viento, más altas que los insectos ---

func _poner_pasto() -> void:
	var briznas := MultiMesh.new()
	briznas.transform_format = MultiMesh.TRANSFORM_3D
	briznas.use_colors = true
	briznas.mesh = _brizna()
	var lugares: Array[Transform3D] = []
	var colores: Array[Color] = []
	for x in Config.ANCHO:
		for z in Config.ANCHO:
			var h := tierra_alto(x, z)
			if h <= 1 or mapa.altura(x, z) > h or mapa.tipo(Vector3i(x, h - 1, z)) != Mapa.PASTO:
				continue
			for k in 6:
				var donde := Vector3(x + _azar.randf(), 0.0, z + _azar.randf())
				donde.y = altura_suave(donde.x, donde.z) - 0.05
				var cerca_de_insecto := _lugares_insectos.any(func(p: Vector3) -> bool:
					return Vector2(p.x, p.z).distance_to(Vector2(donde.x, donde.z)) < 1.6)
				var alto := _azar.randf_range(0.2, 0.55) if cerca_de_insecto else _azar.randf_range(0.3, 0.95)
				if not cerca_de_insecto and _azar.randf() < 0.03:
					alto = _azar.randf_range(1.8, 2.8)   # algunas muy altas: árboles para un insecto
				var base := Basis(Vector3.UP, _azar.randf() * TAU).scaled(Vector3(_azar.randf_range(0.8, 1.6), alto, 1.0))
				lugares.append(Transform3D(base, donde))
				colores.append(Color(0.24, 0.36, 0.12).lerp(Color(0.42, 0.52, 0.19), _azar.randf()))
	briznas.instance_count = lugares.size()
	for k in lugares.size():
		briznas.set_instance_transform(k, lugares[k])
		briznas.set_instance_color(k, colores[k])
	var nodo := MultiMeshInstance3D.new()
	nodo.multimesh = briznas
	var pintura := ShaderMaterial.new()
	pintura.shader = Shader.new()
	pintura.shader.code = """
shader_type spatial;
render_mode cull_disabled;
varying float alto;
void vertex() {
	alto = VERTEX.y;
	vec3 raiz = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	float viento = sin(TIME * 1.7 + raiz.x * 0.6 + raiz.z * 0.45) * 0.5 + sin(TIME * 3.1 + raiz.x * 1.7) * 0.15;
	VERTEX.x += viento * 0.09 * alto * alto;
}
void fragment() {
	ALBEDO = COLOR.rgb * mix(0.5, 1.0, alto);
	ROUGHNESS = 0.75;
	BACKLIGHT = vec3(0.35, 0.45, 0.1);
}
"""
	nodo.material_override = pintura
	_pasto = nodo
	_jardin.add_child(nodo)


# Una brizna curva y angosta, de 1 de alto (la escala da su altura).
func _brizna() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var tramos := 4
	var puntos: Array[Vector3] = []
	for k in tramos + 1:
		var t := float(k) / tramos
		var ancho := 0.06 * (1.0 - t * 0.92)
		var curva := t * t * 0.28
		puntos.append(Vector3(-ancho, t, curva))
		puntos.append(Vector3(ancho, t, curva))
	for k in tramos:
		var a := puntos[k * 2]
		var b := puntos[k * 2 + 1]
		var c := puntos[k * 2 + 2]
		var d := puntos[k * 2 + 3]
		for p in [a, b, c, b, d, c]:
			st.set_normal(Vector3(0, 0.3, -1).normalized())
			st.add_vertex(p)
	return st.commit()


# --- Cosas del jardín, gigantes para un insecto ---

func _poner_cosas() -> void:
	var libres := _lugares_libres()
	var cuantas := {"hongo": 3, "diente_de_leon": 2, "trebol": 6, "piedrita": 10, "hoja": 4, "ramita": 2}
	for que: String in cuantas:
		for k in cuantas[que]:
			if libres.is_empty():
				return
			var donde: Vector3 = libres.pop_at(_azar.randi() % libres.size())
			var cosa := Node3D.new()
			cosa.position = donde
			cosa.rotation.y = _azar.randf() * TAU
			match que:
				"hongo": _hongo(cosa)
				"diente_de_leon": _diente_de_leon(cosa)
				"trebol": _trebol(cosa)
				"piedrita": _piedrita(cosa)
				"hoja": _hoja(cosa)
				"ramita": _ramita(cosa)
			_jardin.add_child(cosa)


# Puntos de tierra firme, lejos de la orilla, uno cada tanto.
func _lugares_libres() -> Array:
	var res := []
	for x in range(4, Config.ANCHO - 4, 3):
		for z in range(4, Config.ANCHO - 4, 3):
			var h := mapa.altura(x, z)
			if h >= 3 and h == tierra_alto(x, z):
				res.append(Vector3(x + 0.5, altura_suave(x + 0.5, z + 0.5) - 0.05, z + 0.5))
	return res


func _pieza(malla: Mesh, color: Color, donde: Vector3, escala := Vector3.ONE, rugosidad := 0.8) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.mesh = malla
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = rugosidad
	n.material_override = m
	n.position = donde
	n.scale = escala
	return n


func _esfera(radio: float, media := false) -> SphereMesh:
	var s := SphereMesh.new()
	s.radius = radio
	s.height = radio * (1.0 if media else 2.0)
	s.is_hemisphere = media
	return s


func _cilindro(arriba: float, abajo: float, alto: float) -> CylinderMesh:
	var c := CylinderMesh.new()
	c.top_radius = arriba
	c.bottom_radius = abajo
	c.height = alto
	return c


func _hongo(n: Node3D) -> void:
	var alto := _azar.randf_range(1.8, 3.0)
	n.add_child(_pieza(_cilindro(0.32, 0.45, alto), Color(0.93, 0.89, 0.80), Vector3(0, alto / 2.0, 0)))
	var radio := _azar.randf_range(1.2, 1.7)
	n.add_child(_pieza(_esfera(radio, true), Color(0.80, 0.16, 0.10), Vector3(0, alto - 0.1, 0), Vector3(1, 0.7, 1), 0.5))
	for k in 9:
		var a := _azar.randf() * TAU
		var r := _azar.randf_range(0.2, 0.85) * radio
		var y := sqrt(maxf(radio * radio - r * r, 0.0)) * 0.7
		var punto := _pieza(_esfera(0.16), Color(0.97, 0.95, 0.90), Vector3(cos(a) * r, alto - 0.1 + y, sin(a) * r), Vector3(1, 0.4, 1))
		n.add_child(punto)


func _diente_de_leon(n: Node3D) -> void:
	var alto := _azar.randf_range(4.5, 6.0)
	var tallo := _pieza(_cilindro(0.06, 0.09, alto), Color(0.38, 0.55, 0.20), Vector3(0, alto / 2.0, 0))
	tallo.rotation.z = 0.06
	n.add_child(tallo)
	var cabeza := Vector3(-alto * 0.06 * 0.5, alto, 0)
	n.add_child(_pieza(_esfera(0.35), Color(0.95, 0.70, 0.10), cabeza, Vector3(1, 0.6, 1)))
	for k in 22:
		var a := TAU * k / 22.0
		var petalo := _pieza(_esfera(0.18), Color(1.0, 0.84, 0.18), cabeza + Vector3(cos(a) * 0.5, 0.02, sin(a) * 0.5),
			Vector3(2.4, 0.3, 0.8), 0.6)
		petalo.rotation.y = -a
		n.add_child(petalo)
	for k in 3:   # hojas largas abajo
		var hoja := _pieza(_esfera(0.5), Color(0.30, 0.48, 0.16), Vector3(cos(k * 2.1) * 0.8, 0.1, sin(k * 2.1) * 0.8),
			Vector3(2.2, 0.08, 0.6))
		hoja.rotation.y = -k * 2.1
		n.add_child(hoja)


func _trebol(n: Node3D) -> void:
	var alto := _azar.randf_range(0.9, 1.5)
	n.add_child(_pieza(_cilindro(0.04, 0.05, alto), Color(0.34, 0.52, 0.18), Vector3(0, alto / 2.0, 0)))
	for k in 3:
		var a := TAU * k / 3.0
		var hoja := _pieza(_esfera(0.42), Color(0.30, 0.56, 0.20), Vector3(cos(a) * 0.38, alto, sin(a) * 0.38),
			Vector3(1.0, 0.08, 0.85), 0.55)
		hoja.rotation.y = -a
		n.add_child(hoja)
	if _azar.randf() < 0.6:   # una gota de rocío
		var gota := MeshInstance3D.new()
		gota.mesh = _esfera(0.16)
		var agua := StandardMaterial3D.new()
		agua.albedo_color = Color(0.80, 0.92, 1.0, 0.45)
		agua.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		agua.roughness = 0.02
		agua.metallic_specular = 1.0
		agua.rim_enabled = true
		agua.rim = 0.6
		gota.material_override = agua
		gota.position = Vector3(0.3, alto + 0.1, 0.05)
		n.add_child(gota)


func _piedrita(n: Node3D) -> void:
	var r := _azar.randf_range(0.35, 0.9)
	var gris := _azar.randf_range(0.45, 0.68)
	n.add_child(_pieza(_esfera(r), Color(gris, gris * 0.97, gris * 0.92), Vector3(0, r * 0.3, 0),
		Vector3(_azar.randf_range(1.0, 1.5), 0.6, 1.0), 0.55))


func _hoja(n: Node3D) -> void:
	var color: Color = [Color(0.78, 0.45, 0.14), Color(0.62, 0.30, 0.10), Color(0.55, 0.60, 0.18)][_azar.randi() % 3]
	var hoja := _pieza(_esfera(1.0), color, Vector3(0, 0.08, 0), Vector3(2.6, 0.05, 1.2), 0.7)
	hoja.rotation.z = _azar.randf_range(-0.08, 0.08)
	n.add_child(hoja)
	n.add_child(_pieza(BoxMesh.new(), color.darkened(0.35), Vector3(0, 0.12, 0), Vector3(5.0, 0.04, 0.06)))


func _ramita(n: Node3D) -> void:
	var largo := _azar.randf_range(5.0, 7.0)
	var rama := _pieza(_cilindro(0.13, 0.18, largo), Color(0.40, 0.27, 0.16), Vector3(0, 0.18, 0))
	rama.rotation.z = PI / 2.0
	n.add_child(rama)
	var gajo := _pieza(_cilindro(0.06, 0.1, 1.8), Color(0.40, 0.27, 0.16), Vector3(0.8, 0.5, 0.5))
	gajo.rotation = Vector3(0.9, 0, 0.6)
	n.add_child(gajo)


# --- Insectos (los mismos en los dos estilos) ---

func _poner_insectos() -> void:
	# Dos juegos de insectos: de cubos para el estilo de siempre y redondeados para el jardín.
	for jardin in [false, true]:
		InsectoVista.redondo = jardin
		for k in _lugares_insectos.size():
			var i := Insecto.new([2, 5, 0, 3, 6, 7][k], k % 3, _lugares_insectos[k])
			var v := InsectoVista.new(i)
			v.cuerpo.rotation.y = 0.9 + k * 1.3
			(_jardin if jardin else _clasico).add_child(v)
			_vistas.append(v)
	InsectoVista.redondo = false
	foco = _lugares_insectos[0]


# En el jardín los insectos se apoyan en la loma; en el de siempre, en lo alto de su columna.
func _apoyar_insectos() -> void:
	var n := _lugares_insectos.size()
	for k in _vistas.size():
		var p := _lugares_insectos[k % n]
		var y := suelo_visible(p.x, p.z) if k >= n else float(mapa.altura(int(p.x), int(p.z)))
		_vistas[k].insecto.pos = Vector3(p.x, y, p.z)
		if k >= n:
			_inclinar(_vistas[k], p.x, p.z)


# En el jardín el insecto se inclina con la loma (hasta 25°), así no queda con patas al aire.
func _inclinar(v: Node3D, x: float, z: float) -> void:
	var e := 0.3
	var normal := Vector3(suelo_visible(x - e, z) - suelo_visible(x + e, z), 2.0 * e,
		suelo_visible(x, z - e) - suelo_visible(x, z + e)).normalized()
	var angulo := minf(Vector3.UP.angle_to(normal), deg_to_rad(25.0))
	var eje := Vector3.UP.cross(normal)
	v.basis = Basis(eje.normalized(), angulo) if eje.length() > 0.001 else Basis.IDENTITY


# --- Un insecto que camina (de A a B y de vuelta), en los dos estilos ---

var paseo_a := Vector3.ZERO
var paseo_b := Vector3.ZERO
var _paseo_t := 0.0
var _paseantes: Array = []   # [el de siempre, el del jardín]
var seguir_paseo := false


func _elegir_paseo() -> void:
	paseo_a = _lugares_insectos[0] + Vector3(1.5, 0, 0.5)
	var mejor := -1.0
	for x in range(3, Config.ANCHO - 3):
		for z in range(3, Config.ANCHO - 3):
			var b := Vector3(x + 0.5, 0, z + 0.5)
			var largo := Vector2(b.x - paseo_a.x, b.z - paseo_a.z).length()
			if largo < 6.0 or largo > 10.0 or not _camino_libre(paseo_a, b):
				continue
			var subida := absf(tierra_alto(x, z) - tierra_alto(int(paseo_a.x), int(paseo_a.z)))
			if subida > mejor:
				mejor = subida
				paseo_b = b
	if mejor < 0.0:
		paseo_b = paseo_a + Vector3(4, 0, 0)


# Todo el camino sobre tierra (sin agua ni rocas encima).
func _camino_libre(a: Vector3, b: Vector3) -> bool:
	for k in 21:
		var p := a.lerp(b, k / 20.0)
		var x := int(p.x)
		var z := int(p.z)
		if tierra_alto(x, z) <= 0 or mapa.altura(x, z) != tierra_alto(x, z):
			return false
	return true


func _crear_paseantes() -> void:
	for jardin in [false, true]:
		InsectoVista.redondo = jardin
		var v := InsectoVista.new(Insecto.new(Config.Tipo.ESCARABAJO, 4, paseo_a))
		(_jardin if jardin else _clasico).add_child(v)
		_paseantes.append(v)
	InsectoVista.redondo = false


func _pasear(delta: float) -> void:
	var largo := Vector2(paseo_b.x - paseo_a.x, paseo_b.z - paseo_a.z).length()
	_paseo_t = fmod(_paseo_t + delta * 2.0 / largo, 2.0)   # 2 bloques por segundo, como en el juego
	var ida := _paseo_t < 1.0
	var t := _paseo_t if ida else 2.0 - _paseo_t
	var p := paseo_a.lerp(paseo_b, t)
	var hacia := (paseo_b - paseo_a) * (1.0 if ida else -1.0)
	for k in 2:
		var v = _paseantes[k]
		var y := suelo_visible(p.x, p.z) if k == 1 else float(mapa.altura(int(p.x), int(p.z)))
		v.insecto.pos = Vector3(p.x, y, p.z)
		v.cuerpo.rotation.y = atan2(-hacia.x, -hacia.z)
		if k == 1:
			_inclinar(v, p.x, p.z)
		v.actualizar(delta, true, false, false)
	if seguir_paseo:
		foco = _paseantes[1 if en_jardin else 0].insecto.pos


# X: un bazucazo cerca del insecto marcado, con las mismas reglas del juego. Los dos estilos
# rompen lo mismo; en el jardín el agujero se ve como un cráter redondo.
func bombazo() -> void:
	_bombazos += 1
	var a := 2.0 + _bombazos * 2.1
	var x := clampf(foco.x + cos(a) * 3.0, 2.0, Config.ANCHO - 3.0)
	var z := clampf(foco.z + sin(a) * 3.0, 2.0, Config.ANCHO - 3.0)
	var centro := Vector3(x, mapa.altura(int(x), int(z)), z)
	mapa.explotar(centro, 3.0)
	var sucios := mapa.trozos_sucios.duplicate()
	_terreno_clasico.actualizar()
	mapa.trozos_sucios = sucios
	_alturas_suaves()
	_malla_suave.queue_free()
	_malla_suave = _terreno_suave()
	_jardin.add_child(_malla_suave)
	_pasto.queue_free()
	_poner_pasto()
	_formas.queue_free()
	_poner_formas()
	_apoyar_insectos()


# --- Cámara y teclas ---

func _process(delta: float) -> void:
	giro += delta * (float(Input.is_physical_key_pressed(KEY_LEFT)) - float(Input.is_physical_key_pressed(KEY_RIGHT)))
	inclinacion = clampf(inclinacion + delta * (float(Input.is_physical_key_pressed(KEY_UP))
		- float(Input.is_physical_key_pressed(KEY_DOWN))), 0.08, 1.4)
	var centro := foco + Vector3.UP * 0.6 if cerca else Vector3(Config.ANCHO / 2.0, 2.0, Config.ANCHO / 2.0)
	var distancia := (7.5 if cerca else Config.ANCHO * 0.95) * lejos
	var hacia := Vector3(sin(giro) * cos(inclinacion), sin(inclinacion), cos(giro) * cos(inclinacion))
	_camara.position = centro + hacia * distancia
	_camara.look_at(centro)
	_foto.dof_blur_far_distance = distancia * 1.6 + 6.0
	_foto.dof_blur_far_transition = distancia * 2.0
	_foto.dof_blur_near_distance = distancia * 0.45
	_foto.dof_blur_near_transition = distancia * 0.3
	for v in _vistas:
		v.actualizar(delta, false, false, false)
	_pasear(delta)


func _unhandled_input(evento: InputEvent) -> void:
	if evento is InputEventKey and evento.pressed and not evento.echo:
		match evento.physical_keycode:
			KEY_TAB:
				en_jardin = not en_jardin
				_mostrar()
			KEY_X:
				bombazo()
			KEY_C:
				seguir_paseo = not seguir_paseo
				if not seguir_paseo:
					foco = _lugares_insectos[0]
			KEY_V:
				cerca = not cerca
				lejos = 1.0
			KEY_ESCAPE:
				get_tree().quit()
	elif evento is InputEventMouseButton and evento.pressed:
		if evento.button_index == MOUSE_BUTTON_WHEEL_UP:
			lejos = maxf(lejos * 0.9, 0.3)
		elif evento.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			lejos = minf(lejos * 1.1, 3.0)


func _mostrar() -> void:
	_apoyar_insectos()
	_clasico.visible = not en_jardin
	_jardin.visible = en_jardin
	_mundo.environment = _ambiente_jardin if en_jardin else _ambiente_clasico
	_camara.attributes = _foto if en_jardin else null
	_texto.text = "PROTOTIPO · %s\nTab: ver el %s   V: cerca o toda la isla   X: explosión   C: seguir al que camina   Flechas: girar   Rueda: acercar   Esc: salir" % [
		"El jardín" if en_jardin else "Estilo de siempre", "de siempre" if en_jardin else "jardín"]
