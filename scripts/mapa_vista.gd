extends Node3D
## Dibuja el mapa por trozos y solo rehace los que cambiaron.

const Config = preload("res://scripts/config.gd")
const Mapa = preload("res://scripts/mapa.gd")
const Texturas = preload("res://scripts/texturas.gd")

# Por cada cara: hacia dónde mira, "arriba" y "derecha" vistas desde fuera.
const CARAS := [
	[Vector3i(0, 1, 0), Vector3i(0, 0, -1), Vector3i(1, 0, 0)],
	[Vector3i(0, -1, 0), Vector3i(0, 0, 1), Vector3i(1, 0, 0)],
	[Vector3i(0, 0, 1), Vector3i(0, 1, 0), Vector3i(1, 0, 0)],
	[Vector3i(0, 0, -1), Vector3i(0, 1, 0), Vector3i(-1, 0, 0)],
	[Vector3i(1, 0, 0), Vector3i(0, 1, 0), Vector3i(0, 0, -1)],
	[Vector3i(-1, 0, 0), Vector3i(0, 1, 0), Vector3i(0, 0, 1)],
]
const SOMBRA := [0.55, 0.70, 0.85, 1.0]  # oscurecimiento en los rincones

var mapa: Mapa
var material := StandardMaterial3D.new()
var trozos := {}  # Vector2i -> MeshInstance3D
var por_cuadro := 0  # cuántos trozos rehace cada vez; 0: todos los pendientes


func _init(m: Mapa) -> void:
	mapa = m
	material.albedo_texture = Texturas.crear_atlas()
	material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	material.vertex_color_use_as_albedo = true
	material.vertex_color_is_srgb = true
	material.roughness = 1.0


func _process(_delta: float) -> void:
	actualizar()


func actualizar() -> void:
	var hechos := 0
	for clave: Vector2i in mapa.trozos_sucios.keys():
		_rehacer(clave)
		mapa.trozos_sucios.erase(clave)
		hechos += 1
		if hechos == por_cuadro:
			return


func _rehacer(clave: Vector2i) -> void:
	var vertices := PackedVector3Array()
	var normales := PackedVector3Array()
	var uvs := PackedVector2Array()
	var colores := PackedColorArray()
	var indices := PackedInt32Array()
	for x in range(clave.x * Mapa.TROZO, mini((clave.x + 1) * Mapa.TROZO, Config.ANCHO)):
		for z in range(clave.y * Mapa.TROZO, mini((clave.y + 1) * Mapa.TROZO, Config.ANCHO)):
			for y in Config.ALTO:
				var p := Vector3i(x, y, z)
				var t := mapa.tipo(p)
				if t == Mapa.AIRE:
					continue
				var fila := 0
				if mapa.golpes_de(p) > 0:
					fila = 1 if mapa.golpes_de(p) * 2 < mapa.aguante(t) else 2
				for cara in CARAS:
					var n: Vector3i = cara[0]
					if mapa.solido(p + n):
						continue
					var u: Vector3i = cara[1]
					var r: Vector3i = cara[2]
					var centro := Vector3(p) + Vector3.ONE * 0.5 + Vector3(n) * 0.5
					var inicio := vertices.size()
					var luces: Array[int] = []
					# Esquinas: arriba-izq, arriba-der, abajo-der, abajo-izq.
					for esquina in [Vector2i(-1, 1), Vector2i(1, 1), Vector2i(1, -1), Vector2i(-1, -1)]:
						var lado_r: Vector3i = r * esquina.x
						var lado_u: Vector3i = u * esquina.y
						var a := int(mapa.solido(p + n + lado_r))
						var b := int(mapa.solido(p + n + lado_u))
						var c := int(mapa.solido(p + n + lado_r + lado_u))
						var luz := 0 if a + b == 2 else 3 - a - b - c
						luces.append(luz)
						vertices.append(centro + (Vector3(lado_r) + Vector3(lado_u)) * 0.5)
						normales.append(Vector3(n))
						var uv := Vector2(0.01 if esquina.x < 0 else 0.99, 0.01 if esquina.y > 0 else 0.99)
						uvs.append((uv + Vector2(_columna(t, n), fila)) / Vector2(Texturas.COLUMNAS, Texturas.FILAS))
						var v: float = SOMBRA[luz]
						colores.append(Color(v, v, v))
					var orden := [0, 1, 2, 0, 2, 3]
					if luces[0] + luces[2] < luces[1] + luces[3]:
						orden = [1, 2, 3, 1, 3, 0]
					for i in orden:
						indices.append(inicio + i)
	var nodo: MeshInstance3D = trozos.get(clave)
	if nodo == null:
		nodo = MeshInstance3D.new()
		add_child(nodo)
		trozos[clave] = nodo
	if vertices.is_empty():
		nodo.mesh = null
		return
	var datos := []
	datos.resize(Mesh.ARRAY_MAX)
	datos[Mesh.ARRAY_VERTEX] = vertices
	datos[Mesh.ARRAY_NORMAL] = normales
	datos[Mesh.ARRAY_TEX_UV] = uvs
	datos[Mesh.ARRAY_COLOR] = colores
	datos[Mesh.ARRAY_INDEX] = indices
	var malla := ArrayMesh.new()
	malla.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, datos)
	malla.surface_set_material(0, material)
	nodo.mesh = malla


func _columna(t: int, n: Vector3i) -> int:
	match t:
		Mapa.PIEDRA: return Texturas.PIEDRA
		Mapa.ARENA: return Texturas.ARENA
		Mapa.CONCRETO: return Texturas.CONCRETO
		Mapa.TNT: return Texturas.TNT
		Mapa.HIELO: return Texturas.HIELO
		Mapa.MADERA: return Texturas.MADERA
		Mapa.GOMA: return Texturas.GOMA
		Mapa.METAL: return Texturas.METAL
	if t == Mapa.TIERRA or n.y < 0:
		return Texturas.TIERRA
	if mapa.estilo == Mapa.Estilo.NEVADO:   # el pasto se ve nevado
		return Texturas.NIEVE if n.y > 0 else Texturas.NIEVE_LADO
	return Texturas.PASTO_ARRIBA if n.y > 0 else Texturas.PASTO_LADO
