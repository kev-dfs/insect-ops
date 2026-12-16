extends Node3D
## Estilo "jardín": dibuja el mismo mapa de bloques como un patio visto por un insecto.
## - La tierra, el pasto y la arena se ven como lomas suaves (solo el dibujo: las reglas siguen
##   siendo de bloques).
## - Lo que está sobre la tierra (rocas, tablas, metal, TNT, hielo, goma, y la tierra que quedó
##   colgando sobre un túnel) se dibuja bloque a bloque, redondeado: lo que se ve es lo que tapa.
## - Pasto que se mece y se agacha donde hay un insecto, y cosas del jardín (tréboles, piedritas,
##   hojas, hongos, dientes de león) que no estorban.
## Se arma por trozos, como mapa_vista.gd, y solo rehace los que cambiaron.

const Config = preload("res://scripts/config.gd")
const Mapa = preload("res://scripts/mapa.gd")

const FINO := 2                  # puntos por bloque en la loma
const PASADAS := 2               # cuánto se suaviza (cada pasada redondea medio bloque más)
const FONDO := -0.6              # el fondo bajo el agua
const TIERRAS := [Mapa.PASTO, Mapa.TIERRA, Mapa.ARENA, Mapa.HIELO]   # el hielo del Nevado es loma, no cubos
const MAX_BICHOS := 32           # insectos que agachan el pasto
const MAX_TAPADOS := 8

const SHADER_SUELO := """
shader_type spatial;
uniform sampler2D detalle : source_color, filter_linear_mipmap, repeat_enable;
uniform vec3 tapados[8];
varying vec3 mundo;

vec3 a_lineal(vec3 c) {
	return mix(c / 12.92, pow((c + 0.055) / 1.055, vec3(2.4)), step(vec3(0.04045), c));
}

void vertex() {
	mundo = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float borde = 1.0;
	// Una ventana entre la cámara y cada insecto tapado: se corta la loma a lo largo de esa línea.
	for (int k = 0; k < 8; k++) {
		if (tapados[k].y < -100.0) {
			continue;   // sin usar
		}
		vec3 a = tapados[k] + vec3(0.0, 0.5, 0.0);
		vec3 ab = CAMERA_POSITION_WORLD - a;
		float h = clamp(dot(mundo - a, ab) / max(dot(ab, ab), 0.001), 0.0, 1.0);
		// Un cono, no un tubo: más cerca de la cámara, más angosto. Así calza con la cueva del fondo
		// (que se ve más chica por estar lejos) y no queda un anillo de cielo alrededor.
		float d = length(mundo - a - ab * h) / max(1.0 - h, 0.05);
		if (d < 1.0 && h > 0.0) {
			discard;
		}
		borde = min(borde, smoothstep(1.0, 1.5, d));
	}
	ALBEDO = a_lineal(COLOR.rgb) * texture(detalle, UV).rgb * mix(0.45, 1.0, borde);
	ROUGHNESS = 0.95;
}
"""

# Por tipo de bloque: color, cuán redondo (1: esfera; cerca de 0: caja), aspereza y variación.
const FORMAS := {
	Mapa.PIEDRA: [Color(0.46, 0.45, 0.42), 0.45, 0.85, 0.10],
	Mapa.CONCRETO: [Color(0.62, 0.61, 0.58), 0.18, 0.9, 0.04],
	Mapa.MADERA: [Color(0.45, 0.30, 0.17), 0.22, 0.8, 0.06],
	Mapa.METAL: [Color(0.52, 0.55, 0.58), 0.15, 0.35, 0.03],
	Mapa.GOMA: [Color(0.18, 0.40, 0.42), 0.5, 0.6, 0.03],
	Mapa.HIELO: [Color(0.72, 0.86, 0.95), 0.35, 0.1, 0.03],
	Mapa.TNT: [Color(1.0, 1.0, 1.0), 0.2, 0.35, 0.06],   # el color va en el racimo (ver _racimo)
	Mapa.PASTO: [Color(0.25, 0.36, 0.14), 0.35, 0.95, 0.06],
	Mapa.TIERRA: [Color(0.36, 0.26, 0.17), 0.35, 0.95, 0.06],
	Mapa.ARENA: [Color(0.64, 0.57, 0.42), 0.35, 0.95, 0.05],
}

var mapa: Mapa
var por_cuadro := 0              # cuántos trozos rehace cada vez; 0: todos los pendientes
var trozos := {}                 # Vector2i -> Node3D

var _lado := 0                   # puntos por lado de la grilla fina
var _suave := PackedFloat32Array()
var _alto := PackedInt32Array()  # tierra_alto de cada columna
var _manchas := FastNoiseLite.new()
var _detalle: ImageTexture
var _material_suelo := ShaderMaterial.new()
var _tapados := PackedVector3Array()   # insectos metidos en una cueva o túnel: la loma se abre ahí
var _cuevas: Array[MeshInstance3D] = []  # detrás de cada abertura, el interior de tierra (si no, se ve el cielo)
var _materiales_forma := {}
var _cubos := {}
var _pasto := ShaderMaterial.new()
var _brizna: ArrayMesh
var _cosas := {}                 # mallas y materiales de las cosas del jardín
var _bichos := PackedVector3Array()
var _medidos := {}               # trozos con la loma ya calculada, esperando su dibujo


func _init(m: Mapa) -> void:
	mapa = m
	_lado = Config.ANCHO * FINO + 1
	_suave.resize(_lado * _lado)
	_alto.resize(Config.ANCHO * Config.ANCHO)
	_manchas.seed = 3
	_manchas.frequency = 0.05
	_detalle = _textura_detalle()
	_material_suelo.shader = Shader.new()
	_material_suelo.shader.code = SHADER_SUELO
	_material_suelo.set_shader_parameter("detalle", _detalle)
	_tapados.resize(MAX_TAPADOS)
	_pasto.shader = Shader.new()
	_pasto.shader.code = SHADER_PASTO
	_brizna = _malla_brizna()
	_bichos.resize(MAX_BICHOS)
	marcar_insectos([])


func _ready() -> void:
	_armar_cuevas()


func _process(_delta: float) -> void:
	actualizar()


func actualizar() -> void:
	if mapa.trozos_sucios.is_empty():
		return
	# Primero las alturas y la loma de todos los trozos nuevos (es rápido, y así los bordes
	# calzan), después los dibujos, de a `por_cuadro`.
	var nuevos: Array = mapa.trozos_sucios.keys().filter(func(c: Vector2i) -> bool: return not _medidos.has(c))
	for clave: Vector2i in nuevos:
		_medir_columnas(clave)
	for clave: Vector2i in nuevos:
		_suavizar(clave)
		_medidos[clave] = true
	var hechos := 0
	for clave: Vector2i in mapa.trozos_sucios.keys():
		_rehacer(clave)
		mapa.trozos_sucios.erase(clave)
		_medidos.erase(clave)
		hechos += 1
		if hechos == por_cuadro:
			return


# --- Alturas ---

## Hasta dónde llega la tierra de una columna (lo que se dibuja como loma). Se sube desde abajo
## hasta el primer hueco y se baja por lo que no es tierra (una roca encima no es loma). La piedra
## del fondo (sin tierra debajo) también es suelo: la orilla baja y lo que deja a la vista un cráter.
func tierra_alto(x: int, z: int) -> int:
	if x < 0 or z < 0 or x >= Config.ANCHO or z >= Config.ANCHO:
		return 0
	return _alto[x + z * Config.ANCHO]


func _calcular_alto(x: int, z: int) -> int:
	var y := 0
	while y < Config.ALTO:
		if mapa.solido(Vector3i(x, y, z)):
			y += 1
		elif _techo_de_tierra(x, y, z):
			y += 1   # un túnel o una cueva chica bajo tierra no corta la loma: sigue tapado
		else:
			break
	while y > 0:
		var t := mapa.tipo(Vector3i(x, y - 1, z))
		if t in TIERRAS or (t == Mapa.PIEDRA and not _tierra_debajo(x, y - 1, z)):
			break
		y -= 1
	return y


# ¿Este hueco tiene tierra encima, a uno o dos bloques? (lo que deja el túnel de la hormiga)
func _techo_de_tierra(x: int, y: int, z: int) -> bool:
	for arriba in [1, 2]:
		if y + arriba < Config.ALTO and mapa.tipo(Vector3i(x, y + arriba, z)) in TIERRAS:
			return true
	return false


func _tierra_debajo(x: int, arriba: int, z: int) -> bool:
	for y in arriba:
		if mapa.tipo(Vector3i(x, y, z)) in TIERRAS:
			return true
	return false


func _medir_columnas(clave: Vector2i) -> void:
	for x in range(clave.x * Mapa.TROZO, mini((clave.x + 1) * Mapa.TROZO, Config.ANCHO)):
		for z in range(clave.y * Mapa.TROZO, mini((clave.y + 1) * Mapa.TROZO, Config.ANCHO)):
			_alto[x + z * Config.ANCHO] = _calcular_alto(x, z)


func _cruda(gx: int, gz: int) -> float:
	var x := clampi(gx / FINO, 0, Config.ANCHO - 1)
	var z := clampi(gz / FINO, 0, Config.ANCHO - 1)
	var h := _alto[x + z * Config.ANCHO]
	return float(h) if h > 0 else FONDO


# Suaviza la loma de un trozo: parte de la altura de cada columna y le pasa un promedio de 3 × 3
# PASADAS veces. Lee un poco más allá del trozo, así los bordes calzan con los vecinos.
func _suavizar(clave: Vector2i) -> void:
	var desde := Vector2i(clave.x * Mapa.TROZO * FINO - PASADAS, clave.y * Mapa.TROZO * FINO - PASADAS)
	var lado := Mapa.TROZO * FINO + 1 + PASADAS * 2
	var v := PackedFloat32Array()
	v.resize(lado * lado)
	for j in lado:
		for i in lado:
			v[i + j * lado] = _cruda(desde.x + i, desde.y + j)
	for pasada in PASADAS:
		var copia := v.duplicate()
		for j in range(1, lado - 1):
			for i in range(1, lado - 1):
				var s := 0.0
				for dj in 3:
					var fila := (j + dj - 1) * lado
					s += copia[fila + i - 1] + copia[fila + i] + copia[fila + i + 1]
				v[i + j * lado] = s / 9.0
	for j in range(PASADAS, lado - PASADAS):
		for i in range(PASADAS, lado - PASADAS):
			var gx := desde.x + i
			var gz := desde.y + j
			if gx < _lado and gz < _lado:
				_suave[gx + gz * _lado] = v[i + j * lado]


## Altura de la loma en un punto del mapa (en bloques).
func altura_suave(x: float, z: float) -> float:
	var fx := clampf(x * FINO, 0.0, _lado - 1.001)
	var fz := clampf(z * FINO, 0.0, _lado - 1.001)
	var ix := int(fx)
	var iz := int(fz)
	var tx := fx - ix
	var tz := fz - iz
	var a := lerpf(_suave[ix + iz * _lado], _suave[ix + 1 + iz * _lado], tx)
	var b := lerpf(_suave[ix + (iz + 1) * _lado], _suave[ix + 1 + (iz + 1) * _lado], tx)
	return lerpf(a, b, tz)


## Cuánto hay que subir o bajar el dibujo de algo que está en `pos` para que se apoye en la loma.
## Solo si lo que pisa es la tierra de la loma; sobre una roca, una tabla o dentro de un túnel, 0.
func desnivel(pos: Vector3) -> float:
	var x := int(pos.x)
	var z := int(pos.z)
	if x < 0 or z < 0 or x >= Config.ANCHO or z >= Config.ANCHO:
		return 0.0
	var y := mini(floori(pos.y + 0.01) - 1, Config.ALTO - 1)
	while y >= 0 and not mapa.solido(Vector3i(x, y, z)):
		y -= 1
	if y < 0 or y + 1 != tierra_alto(x, z):
		return 0.0
	var suave := altura_suave(pos.x, pos.z)
	# Más arriba que el suelo de su columna (va por el aire, o se apoya en el borde de la de al lado):
	# solo se sube si la loma le queda por encima; nunca se le suma el desnivel de la columna de abajo.
	if pos.y - (y + 1) > 0.05:
		return clampf(suave - pos.y, 0.0, 1.0)
	return suave - (y + 1)


## Hacia dónde mira la loma en ese punto (para inclinar al insecto).
func normal(pos: Vector3) -> Vector3:
	var e := 0.3
	return Vector3(altura_suave(pos.x - e, pos.z) - altura_suave(pos.x + e, pos.z), 2.0 * e,
		altura_suave(pos.x, pos.z - e) - altura_suave(pos.x, pos.z + e)).normalized()


## Dónde están los insectos, para que el pasto se agache ahí.
# ¿Tiene tierra encima, a uno a tres bloques de su cabeza? (está en un túnel o una cueva)
func _bajo_techo(p: Vector3) -> bool:
	var celda := Vector3i(floori(p.x), floori(p.y + 0.01), floori(p.z))
	for arriba in range(1, 4):
		if mapa.solido(celda + Vector3i(0, arriba, 0)):
			return true
	return false


func marcar_insectos(posiciones: Array) -> void:
	for k in MAX_BICHOS:
		_bichos[k] = posiciones[k] if k < posiciones.size() else Vector3(-999, -999, -999)
	_pasto.set_shader_parameter("bichos", _bichos)
	# Uno que quedó bajo la loma (en un túnel o una cueva que dejaron las explosiones) no se vería:
	# la loma se abre alrededor de él.
	var n := 0
	for p: Vector3 in posiciones:
		if n < MAX_TAPADOS and _bajo_techo(p) and p.y + 0.6 < altura_suave(p.x, p.z):
			_tapados[n] = p
			n += 1
	for k in range(n, MAX_TAPADOS):
		_tapados[k] = Vector3(-999, -999, -999)
	_material_suelo.set_shader_parameter("tapados", _tapados)
	for k in _cuevas.size():
		_cuevas[k].visible = k < n
		if k < n:
			_cuevas[k].position = _tapados[k] + Vector3(0.0, 0.5, 0.0)


# Esferas de tierra vistas por dentro: el hueco donde está el insecto tapado.
func _armar_cuevas() -> void:
	var esfera := SphereMesh.new()
	esfera.radius = 1.12
	esfera.height = 2.24
	esfera.radial_segments = 20
	esfera.rings = 10
	var material := StandardMaterial3D.new()
	material.cull_mode = BaseMaterial3D.CULL_FRONT   # se ve el interior
	material.albedo_color = Color(0.36, 0.26, 0.17)
	material.albedo_texture = _detalle
	material.uv1_triplanar = true
	material.uv1_scale = Vector3.ONE * 0.6
	material.roughness = 1.0
	for k in MAX_TAPADOS:
		var n := MeshInstance3D.new()
		n.mesh = esfera
		n.material_override = material
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.visible = false
		add_child(n)
		_cuevas.append(n)


# --- Cada trozo ---

func _rehacer(clave: Vector2i) -> void:
	if trozos.has(clave):
		trozos[clave].queue_free()
	var nodo := Node3D.new()
	var azar := RandomNumberGenerator.new()
	azar.seed = hash(clave) + 17 * Config.ANCHO   # el mismo pasto y las mismas cosas al rehacerlo
	nodo.add_child(_loma(clave))
	_poner_formas(clave, nodo, azar)
	_poner_pasto(clave, nodo, azar)
	_poner_cosas(clave, nodo, azar)
	add_child(nodo)
	trozos[clave] = nodo


func _loma(clave: Vector2i) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var g0 := Vector2i(clave.x * Mapa.TROZO * FINO, clave.y * Mapa.TROZO * FINO)
	var n := mini(Mapa.TROZO * FINO, _lado - 1 - g0.x) + 1
	var m := mini(Mapa.TROZO * FINO, _lado - 1 - g0.y) + 1
	for j in m:
		for i in n:
			var x := float(g0.x + i) / FINO
			var z := float(g0.y + j) / FINO
			var p := Vector3(x, _suave[g0.x + i + (g0.y + j) * _lado], z)
			var normal_aqui := normal(p)
			st.set_normal(normal_aqui)
			st.set_color(_color_suelo(x, z, normal_aqui))
			st.set_uv(Vector2(x, z) * 0.5)
			st.add_vertex(p)
	var hondo := FONDO + 0.05
	var triangulos := 0
	for j in m - 1:
		for i in n - 1:
			# Mar adentro no se dibuja el fondo: bajo el agua se notaba el borde del mapa.
			var g := g0.x + i + (g0.y + j) * _lado
			if _suave[g] < hondo and _suave[g + 1] < hondo and _suave[g + _lado] < hondo and _suave[g + _lado + 1] < hondo:
				continue
			var a := i + j * n
			for k in [a, a + 1, a + n, a + 1, a + n + 1, a + n]:
				st.add_index(k)
			triangulos += 2
	var malla := MeshInstance3D.new()
	if triangulos > 0:   # un trozo todo mar adentro queda vacío
		malla.mesh = st.commit()
	malla.material_override = _material_suelo
	return malla


func _color_suelo(x: float, z: float, normal_aqui: Vector3) -> Color:
	var bx := clampi(int(x), 0, Config.ANCHO - 1)
	var bz := clampi(int(z), 0, Config.ANCHO - 1)
	var h := tierra_alto(bx, bz)
	var arriba := mapa.tipo(Vector3i(bx, h - 1, bz)) if h > 0 else Mapa.ARENA
	var manchas := _manchas.get_noise_2d(x * 3.0, z * 3.0) * 0.5 + 0.5
	var tierra := Color(0.30, 0.22, 0.14).lerp(Color(0.38, 0.28, 0.18), manchas)
	var c := tierra
	match arriba:
		Mapa.PASTO:
			c = Color(0.21, 0.31, 0.12).lerp(Color(0.32, 0.41, 0.16), manchas)
			if mapa.estilo == Mapa.Estilo.NEVADO:
				c = Color(0.82, 0.85, 0.90).lerp(Color(0.92, 0.94, 0.97), manchas)
		Mapa.ARENA:
			c = Color(0.60, 0.53, 0.39).lerp(Color(0.68, 0.61, 0.45), manchas)
		Mapa.HIELO:   # manchón de hielo sobre la nieve: celeste
			c = Color(0.62, 0.78, 0.90).lerp(Color(0.72, 0.86, 0.95), manchas)
			return c
		Mapa.PIEDRA:
			c = Color(0.42, 0.41, 0.38).lerp(Color(0.52, 0.50, 0.46), manchas)
			return c   # la roca no se cubre de tierra en lo empinado
	if h <= 0:
		c = Color(0.55, 0.50, 0.38)
	return c.lerp(tierra, clampf((1.0 - normal_aqui.y) * 2.2, 0.0, 1.0))   # en lo empinado, tierra


# --- Lo que está sobre la loma: bloque a bloque, redondeado ---

func _poner_formas(clave: Vector2i, nodo: Node3D, azar: RandomNumberGenerator) -> void:
	var por_tipo := {}
	for x in range(clave.x * Mapa.TROZO, mini((clave.x + 1) * Mapa.TROZO, Config.ANCHO)):
		for z in range(clave.y * Mapa.TROZO, mini((clave.y + 1) * Mapa.TROZO, Config.ANCHO)):
			for y in range(tierra_alto(x, z), mapa.altura(x, z)):
				var p := Vector3i(x, y, z)
				var t := mapa.tipo(p)
				if not FORMAS.has(t) or not _se_ve(p):
					continue
				if not por_tipo.has(t):
					por_tipo[t] = []
				por_tipo[t].append(p)
	for t: int in por_tipo:
		var datos: Array = FORMAS[t]
		var lista: Array = por_tipo[t]
		var multi := MultiMesh.new()
		multi.transform_format = MultiMesh.TRANSFORM_3D
		multi.use_colors = true
		multi.mesh = _racimo() if t == Mapa.TNT else _cubo_redondo(datos[1])
		multi.instance_count = lista.size()
		for k in lista.size():
			var p: Vector3i = lista[k]
			var giro := azar.randf_range(-0.08, 0.08) if t == Mapa.PIEDRA else 0.0
			var tam := Vector3.ONE * 1.04 * azar.randf_range(1.0 - datos[3] * 0.5, 1.0 + datos[3] * 0.3)
			var centro := Vector3(p) + Vector3.ONE * 0.5
			# El de abajo de cada pila llega hasta la loma: en una ladera, la loma suavizada queda
			# más baja que el bloque y la piedra se veía flotando.
			var hueco := _hueco_bajo(p)
			if hueco > 0.0:
				tam.y += hueco
				centro.y -= hueco / 2.0
			multi.set_instance_transform(k, Transform3D(Basis(Vector3.UP, giro).scaled(tam), centro))
			var c: Color = datos[0]
			if t == Mapa.PASTO and mapa.estilo == Mapa.Estilo.NEVADO:
				c = Color(0.86, 0.89, 0.93)
			var cambio := azar.randf_range(0.0, datos[3])
			multi.set_instance_color(k, c.lightened(cambio) if azar.randf() < 0.5 else c.darkened(cambio))
		var dibujo := MultiMeshInstance3D.new()
		dibujo.multimesh = multi
		dibujo.material_override = _material_forma(t)
		nodo.add_child(dibujo)


# Cuánto queda entre la base del bloque y la loma, si apoya en el suelo (0 si no hay hueco).
func _hueco_bajo(p: Vector3i) -> float:
	if p.y != tierra_alto(p.x, p.z):
		return 0.0
	var mas_baja := INF
	for e: Vector2 in [Vector2(0.1, 0.1), Vector2(0.9, 0.1), Vector2(0.1, 0.9), Vector2(0.9, 0.9), Vector2(0.5, 0.5)]:
		mas_baja = minf(mas_baja, altura_suave(p.x + e.x, p.z + e.y))
	return clampf(p.y - mas_baja + 0.1, 0.0, 1.5)


# Se dibuja si toca aire o asoma sobre la loma.
func _se_ve(p: Vector3i) -> bool:
	for d in [Vector3i.UP, Vector3i.DOWN, Vector3i.LEFT, Vector3i.RIGHT, Vector3i.FORWARD, Vector3i.BACK]:
		if mapa.dentro(p + d) and mapa.tipo(p + d) == Mapa.AIRE:
			return true
	return p.y + 1.0 > altura_suave(p.x + 0.5, p.z + 0.5) + 0.2


func _material_forma(t: int) -> StandardMaterial3D:
	if not _materiales_forma.has(t):
		var m := StandardMaterial3D.new()
		m.vertex_color_use_as_albedo = true
		m.vertex_color_is_srgb = true
		m.albedo_texture = _detalle
		m.uv1_triplanar = true
		m.uv1_scale = Vector3.ONE * 0.6
		m.roughness = FORMAS[t][2]
		if t == Mapa.METAL:
			m.metallic = 0.6
		if t == Mapa.HIELO:
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			m.albedo_color = Color(1, 1, 1, 0.8)
		_materiales_forma[t] = m
	return _materiales_forma[t]


# La TNT en el jardín: un racimo de bayas rojas brillantes con su tallito (cabe en un bloque).
func _racimo() -> ArrayMesh:
	if _cubos.has("racimo"):
		return _cubos["racimo"]
	var rojo := Color(0.78, 0.12, 0.09)
	var piezas := [
		[Vector3(-0.2, -0.2, -0.14), 0.3, rojo], [Vector3(0.21, -0.21, -0.1), 0.29, rojo.darkened(0.08)],
		[Vector3(0.0, -0.19, 0.23), 0.29, rojo.lightened(0.06)], [Vector3(0.02, 0.13, 0.0), 0.28, rojo],
		[Vector3(0.05, 0.42, 0.0), Vector3(0.05, 0.16, 0.05), Color(0.32, 0.46, 0.16)],
		[Vector3(0.14, 0.48, 0.0), Vector3(0.16, 0.04, 0.09), Color(0.36, 0.55, 0.18)],
	]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for pieza: Array in piezas:
		var esfera := SphereMesh.new()
		esfera.radial_segments = 14
		esfera.rings = 7
		var escala: Vector3 = pieza[1] if pieza[1] is Vector3 else Vector3.ONE * float(pieza[1])
		var datos := esfera.get_mesh_arrays()
		var puntos: PackedVector3Array = datos[Mesh.ARRAY_VERTEX]
		var normales: PackedVector3Array = datos[Mesh.ARRAY_NORMAL]
		var indices: PackedInt32Array = datos[Mesh.ARRAY_INDEX]
		for k in indices:
			st.set_color(pieza[2])
			st.set_normal((normales[k] / escala).normalized())
			st.add_vertex(puntos[k] * escala + (pieza[0] as Vector3))
	_cubos["racimo"] = st.commit()
	return _cubos["racimo"]


# Un cubo de lado 1 con las esquinas redondeadas.
func _cubo_redondo(redondez: float) -> ArrayMesh:
	if _cubos.has(redondez):
		return _cubos[redondez]
	var esfera := SphereMesh.new()
	esfera.radius = 0.5
	esfera.height = 1.0
	esfera.radial_segments = 20
	esfera.rings = 10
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
	_cubos[redondez] = st.commit()
	return _cubos[redondez]


# --- Pasto ---

const SHADER_PASTO := """
shader_type spatial;
render_mode cull_disabled;
uniform vec3 bichos[32];
varying float alto;
void vertex() {
	alto = VERTEX.y;
	vec3 raiz = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	float agacha = 1.0;
	for (int k = 0; k < 32; k++) {
		vec3 d = bichos[k] - raiz;
		float lejos = length(d.xz);
		if (abs(d.y) < 2.5) agacha = min(agacha, mix(0.15, 1.0, smoothstep(0.5, 1.4, lejos)));
	}
	// Cerca de la cámara se achica: no tapa la vista.
	agacha = min(agacha, smoothstep(1.0, 3.5, distance(CAMERA_POSITION_WORLD, raiz)));
	VERTEX.y *= agacha;
	float viento = sin(TIME * 1.7 + raiz.x * 0.6 + raiz.z * 0.45) * 0.5 + sin(TIME * 3.1 + raiz.x * 1.7) * 0.15;
	VERTEX.x += viento * 0.09 * alto * alto;
}
void fragment() {
	ALBEDO = COLOR.rgb * mix(0.5, 1.0, alto);
	ROUGHNESS = 0.75;
	BACKLIGHT = vec3(0.3, 0.38, 0.1);
}
"""


func _poner_pasto(clave: Vector2i, nodo: Node3D, azar: RandomNumberGenerator) -> void:
	if mapa.estilo == Mapa.Estilo.NEVADO:
		return
	var lugares: Array[Transform3D] = []
	var colores: Array[Color] = []
	for x in range(clave.x * Mapa.TROZO, mini((clave.x + 1) * Mapa.TROZO, Config.ANCHO)):
		for z in range(clave.y * Mapa.TROZO, mini((clave.y + 1) * Mapa.TROZO, Config.ANCHO)):
			var h := tierra_alto(x, z)
			if h <= 1 or mapa.altura(x, z) > h or mapa.tipo(Vector3i(x, h - 1, z)) != Mapa.PASTO:
				continue
			for k in 5:
				var donde := Vector3(x + azar.randf(), 0.0, z + azar.randf())
				donde.y = altura_suave(donde.x, donde.z) - 0.05
				var alto := azar.randf_range(0.25, 0.75)
				if azar.randf() < 0.02:
					alto = azar.randf_range(1.4, 2.2)
				var base := Basis(Vector3.UP, azar.randf() * TAU).scaled(Vector3(azar.randf_range(0.8, 1.6), alto, 1.0))
				lugares.append(Transform3D(base, donde))
				colores.append(Color(0.24, 0.36, 0.12).lerp(Color(0.42, 0.52, 0.19), azar.randf()))
	if lugares.is_empty():
		return
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.use_colors = true
	multi.mesh = _brizna
	multi.instance_count = lugares.size()
	for k in lugares.size():
		multi.set_instance_transform(k, lugares[k])
		multi.set_instance_color(k, colores[k])
	var dibujo := MultiMeshInstance3D.new()
	dibujo.multimesh = multi
	dibujo.material_override = _pasto
	dibujo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	nodo.add_child(dibujo)


func _malla_brizna() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var tramos := 3
	var puntos: Array[Vector3] = []
	for k in tramos + 1:
		var t := float(k) / tramos
		var ancho := 0.06 * (1.0 - t * 0.92)
		var curva := t * t * 0.28
		puntos.append(Vector3(-ancho, t, curva))
		puntos.append(Vector3(ancho, t, curva))
	for k in tramos:
		for p in [puntos[k * 2], puntos[k * 2 + 1], puntos[k * 2 + 2], puntos[k * 2 + 1], puntos[k * 2 + 3], puntos[k * 2 + 2]]:
			st.set_normal(Vector3(0, 0.3, -1).normalized())
			st.add_vertex(p)
	return st.commit()


# --- Cosas del jardín (solo adorno: no tapan tiros ni insectos) ---

func _poner_cosas(clave: Vector2i, nodo: Node3D, azar: RandomNumberGenerator) -> void:
	for intento in 3:
		var x := clave.x * Mapa.TROZO + azar.randi_range(0, Mapa.TROZO - 1)
		var z := clave.y * Mapa.TROZO + azar.randi_range(0, Mapa.TROZO - 1)
		var que := azar.randf()
		var giro := azar.randf() * TAU
		if x >= Config.ANCHO or z >= Config.ANCHO:
			continue
		var h := tierra_alto(x, z)
		if h < 2 or mapa.altura(x, z) > h or mapa.tipo(Vector3i(x, h - 1, z)) != Mapa.PASTO:
			continue
		var donde := Vector3(x + 0.5, altura_suave(x + 0.5, z + 0.5) - 0.05, z + 0.5)
		var cosa := Node3D.new()
		cosa.position = donde
		cosa.rotation.y = giro
		if que < 0.35:
			_trebol(cosa, azar)
		elif que < 0.6:
			_piedrita(cosa, azar)
		elif que < 0.8:
			_hoja(cosa, azar)
		elif que < 0.92:
			_hongo(cosa, azar)
		else:
			_diente_de_leon(cosa, azar)
		nodo.add_child(cosa)


func _pieza(cosa: Node3D, malla: Mesh, color: Color, donde: Vector3, escala := Vector3.ONE, aspereza := 0.8) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.mesh = malla
	var clave := "%s/%.2f" % [color.to_html(), aspereza]
	if not _cosas.has(clave):
		var m := StandardMaterial3D.new()
		m.albedo_color = color
		m.roughness = aspereza
		# Muy cerca de la cámara se transparenta (un hongo no tapa la vista).
		m.distance_fade_mode = BaseMaterial3D.DISTANCE_FADE_PIXEL_DITHER
		m.distance_fade_min_distance = 1.5
		m.distance_fade_max_distance = 4.0
		_cosas[clave] = m
	n.material_override = _cosas[clave]
	n.position = donde
	n.scale = escala
	cosa.add_child(n)
	return n


func _esfera(media := false) -> SphereMesh:
	var clave := "esfera_media" if media else "esfera"
	if not _cosas.has(clave):
		var s := SphereMesh.new()
		s.radius = 1.0
		s.height = 1.0 if media else 2.0
		s.is_hemisphere = media
		s.radial_segments = 16
		s.rings = 8
		_cosas[clave] = s
	return _cosas[clave]


func _cilindro() -> CylinderMesh:
	if not _cosas.has("cilindro"):
		var c := CylinderMesh.new()
		c.top_radius = 0.7
		c.bottom_radius = 1.0
		c.height = 1.0
		c.radial_segments = 10
		_cosas["cilindro"] = c
	return _cosas["cilindro"]


func _trebol(cosa: Node3D, azar: RandomNumberGenerator) -> void:
	var alto := azar.randf_range(0.6, 1.0)
	_pieza(cosa, _cilindro(), Color(0.30, 0.46, 0.16), Vector3(0, alto / 2.0, 0), Vector3(0.04, alto, 0.04))
	for k in 3:
		var a := TAU * k / 3.0
		var hoja := _pieza(cosa, _esfera(), Color(0.24, 0.44, 0.16), Vector3(cos(a) * 0.3, alto, sin(a) * 0.3),
			Vector3(0.34, 0.03, 0.28), 0.55)
		hoja.rotation.y = -a


func _piedrita(cosa: Node3D, azar: RandomNumberGenerator) -> void:
	var r := azar.randf_range(0.2, 0.45)
	var gris := azar.randf_range(0.42, 0.58)
	_pieza(cosa, _esfera(), Color(gris, gris * 0.97, gris * 0.92), Vector3(0, r * 0.25, 0),
		Vector3(r * azar.randf_range(1.0, 1.5), r * 0.55, r), 0.55)


func _hoja(cosa: Node3D, azar: RandomNumberGenerator) -> void:
	var colores := [Color(0.66, 0.38, 0.13), Color(0.52, 0.27, 0.10), Color(0.46, 0.50, 0.16)]
	var color: Color = colores[azar.randi() % colores.size()]
	_pieza(cosa, _esfera(), color, Vector3(0, 0.05, 0), Vector3(1.3, 0.03, 0.6), 0.7)


func _hongo(cosa: Node3D, azar: RandomNumberGenerator) -> void:
	var alto := azar.randf_range(0.9, 1.4)
	_pieza(cosa, _cilindro(), Color(0.86, 0.82, 0.74), Vector3(0, alto / 2.0, 0), Vector3(0.18, alto, 0.18))
	var radio := azar.randf_range(0.55, 0.8)
	_pieza(cosa, _esfera(true), Color(0.70, 0.15, 0.10), Vector3(0, alto - 0.05, 0), Vector3(radio, radio * 0.7, radio), 0.5)
	for k in 6:
		var a := azar.randf() * TAU
		var r := azar.randf_range(0.2, 0.8) * radio
		var y := sqrt(maxf(radio * radio - r * r, 0.0)) * 0.7
		_pieza(cosa, _esfera(), Color(0.92, 0.90, 0.85), Vector3(cos(a) * r, alto - 0.05 + y, sin(a) * r), Vector3(0.08, 0.03, 0.08))


func _diente_de_leon(cosa: Node3D, azar: RandomNumberGenerator) -> void:
	var alto := azar.randf_range(2.2, 3.0)
	_pieza(cosa, _cilindro(), Color(0.32, 0.48, 0.18), Vector3(0, alto / 2.0, 0), Vector3(0.04, alto, 0.04))
	var cabeza := Vector3(0, alto, 0)
	_pieza(cosa, _esfera(), Color(0.85, 0.62, 0.10), cabeza, Vector3(0.2, 0.12, 0.2))
	for k in 16:
		var a := TAU * k / 16.0
		var petalo := _pieza(cosa, _esfera(), Color(0.92, 0.76, 0.18), cabeza + Vector3(cos(a) * 0.28, 0.01, sin(a) * 0.28),
			Vector3(0.22, 0.03, 0.07), 0.6)
		petalo.rotation.y = -a


# Gris de grano fino que da detalle sin píxeles (se multiplica por el color).
func _textura_detalle() -> ImageTexture:
	var img := Image.create(128, 128, false, Image.FORMAT_RGBA8)
	var ruido := FastNoiseLite.new()
	ruido.seed = 12
	ruido.frequency = 0.1
	ruido.fractal_octaves = 3
	for y in 128:
		for x in 128:
			var v := 0.75 + 0.25 * (ruido.get_noise_2d(x, y) * 0.5 + 0.5)
			img.set_pixel(x, y, Color(v, v, v))
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)
