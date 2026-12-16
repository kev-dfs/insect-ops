extends RefCounted
## Datos del mapa de cubos (sin nada visual). El bloque (x, y, z) ocupa
## desde (x, y, z) hasta (x+1, y+1, z+1).

const Config = preload("res://scripts/config.gd")

enum { AIRE, PASTO, TIERRA, PIEDRA, ARENA, CONCRETO, TNT, HIELO, MADERA, GOMA, METAL }
enum Estilo { LLANURA, COLINAS, VALLES, RUINAS, NEVADO, PUEBLO, AL_AZAR }

const TROZO := 8  # lado (en x y z) de cada trozo que se dibuja por separado
const _VECINOS := [Vector3i(1, 0, 0), Vector3i(-1, 0, 0), Vector3i(0, 1, 0),
	Vector3i(0, -1, 0), Vector3i(0, 0, 1), Vector3i(0, 0, -1)]
const _LADOS := [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]

var bloques := PackedByteArray()
var golpes := PackedByteArray()   # balas recibidas por cada bloque
var alturas := PackedByteArray()  # altura de cada columna, siempre al día
var mojado := PackedByteArray()   # 1: hueco al que ya llegó el agua del mar
var nivel_agua := 0               # cuántas veces ha subido el agua
var estilo: int = Estilo.COLINAS
var trozos_sucios := {}           # Vector2i -> true: hay que redibujarlos
var version := 0                  # sube cada vez que el mapa cambia
var version_agua := 0             # sube cada vez que el agua cambia
var generaciones := 0             # sube con cada isla nueva
var columnas_cambiadas := {}      # Vector2i: lo que el radar tiene que repintar
var detonadas: Array[Vector3i] = []  # TNT encendida, en el orden en que va a explotar
var tnts := {}                       # Vector3i -> true: dónde hay TNT
var fuego := {}                      # Vector3i -> true: bloques de madera ardiendo
var minas := {}                      # celda -> { armada, dueno }: no son bloques
var tipos_borrados: Array[int] = []  # de la última explosión, en el mismo orden
var _generando := false


func _init() -> void:
	_dimensionar()


func _dimensionar() -> void:
	bloques.resize(Config.ANCHO * Config.ALTO * Config.ANCHO)
	golpes.resize(bloques.size())
	mojado.resize(bloques.size())
	alturas.resize(Config.ANCHO * Config.ANCHO)


func dentro(p: Vector3i) -> bool:
	return p.x >= 0 and p.x < Config.ANCHO and p.y >= 0 and p.y < Config.ALTO \
		and p.z >= 0 and p.z < Config.ANCHO


func _indice(p: Vector3i) -> int:
	return p.x + Config.ANCHO * (p.z + Config.ANCHO * p.y)


func tipo(p: Vector3i) -> int:
	return bloques[_indice(p)] if dentro(p) else AIRE


func solido(p: Vector3i) -> bool:
	return tipo(p) != AIRE


func poner(p: Vector3i, t: int) -> void:
	if not dentro(p):
		return
	var i := _indice(p)
	bloques[i] = t
	golpes[i] = 0
	if t == TNT:
		tnts[p] = true
	else:
		tnts.erase(p)
	fuego.erase(p)
	if t != AIRE:
		minas.erase(p)
	_anotar_altura(p, t)
	columnas_cambiadas[Vector2i(p.x, p.z)] = true
	_ensuciar(p)
	if _generando:
		return
	if t != AIRE:
		mojado[i] = 0
	elif p.y <= nivel_agua:
		# Se abrió un hueco bajo el nivel del mar: si toca agua, se llena.
		if _es_borde(p.x, p.z) or _VECINOS.any(func(d: Vector3i) -> bool: return _mojada(p + d)):
			var inicios: Array[Vector3i] = [p]
			_mojar(inicios)
		version_agua += 1


func golpes_de(p: Vector3i) -> int:
	return golpes[_indice(p)] if dentro(p) else 0


func aguante(t: int) -> int:
	match t:
		PIEDRA: return Config.BALAS_PIEDRA
		PASTO: return Config.BALAS_PASTO
		ARENA: return Config.BALAS_ARENA
		CONCRETO: return Config.BALAS_CONCRETO
		TNT: return 1
		HIELO: return Config.BALAS_HIELO
		MADERA: return Config.BALAS_MADERA
		GOMA: return Config.BALAS_GOMA
		METAL: return Config.BALAS_METAL
		_: return Config.BALAS_TIERRA


## La TNT alcanzada sigue en su sitio, encendida, hasta que le toca explotar.
func encender(p: Vector3i) -> void:
	if not p in detonadas:
		detonadas.append(p)


## Una bala en el bloque p. Devuelve true si el bloque se rompió.
func golpear(p: Vector3i) -> bool:
	if not solido(p):
		return false
	var i := _indice(p)
	golpes[i] += 1
	if golpes[i] >= aguante(bloques[i]):
		if bloques[i] == TNT:
			encender(p)
		else:
			poner(p, AIRE)
		return true
	_ensuciar(p)
	return false


## Prende un bloque de madera (si no está en el agua).
func incendiar(p: Vector3i) -> void:
	if tipo(p) != MADERA or fuego.has(p) or _VECINOS.any(func(d: Vector3i) -> bool: return _mojada(p + d)):
		return
	fuego[p] = true
	version += 1


## Un turno de fuego: pasa a la madera vecina, enciende la TNT que toca y
## consume lo que venía ardiendo. Devuelve los bloques consumidos.
func arder() -> Array[Vector3i]:
	var ardiendo: Array[Vector3i] = []
	ardiendo.assign(fuego.keys())
	var nuevos: Array[Vector3i] = []
	for p in ardiendo:
		for d: Vector3i in _VECINOS:
			var v := p + d
			if tipo(v) == MADERA and not fuego.has(v):
				nuevos.append(v)
			elif tipo(v) == TNT:
				encender(v)
	for p in ardiendo:
		poner(p, AIRE)
	for v in nuevos:
		incendiar(v)
	return ardiendo


## Daña lo que alcanza una explosión. `radio` es el hueco que hace en tierra y
## `potencia`, cuántas balas vale en el centro (si no se dice, las de la bazuca).
## El daño baja con la distancia; lo que no alcanza a romperse queda trizado.
## Devuelve las posiciones borradas.
func explotar(centro: Vector3, radio: float = Config.BAZUCA_CRATER, potencia := 0) -> Array[Vector3i]:
	var borrados: Array[Vector3i] = []
	tipos_borrados.clear()
	if potencia <= 0:
		potencia = Config.balas_de(Config.BAZUCA_DANO)
	var llega := _donde_no_dana(radio, potencia)
	# La madera se prende un poco más allá de donde llega el golpe.
	var calor := llega + 0.5
	var chamuscados: Array[Vector3i] = []
	var golpeado := Vector3i(centro.floor())
	var desde := Vector3i((centro - Vector3.ONE * calor).floor())
	var hasta := Vector3i((centro + Vector3.ONE * calor).floor())
	for y in range(desde.y, hasta.y + 1):
		for z in range(desde.z, hasta.z + 1):
			for x in range(desde.x, hasta.x + 1):
				var p := Vector3i(x, y, z)
				var t := tipo(p)
				if t == AIRE:
					continue
				var distancia := (Vector3(p) + Vector3.ONE * 0.5).distance_to(centro)
				if t == MADERA and distancia <= calor:
					chamuscados.append(p)
				# Al bloque en que pega le llega todo.
				if p == golpeado:
					distancia = 0.0
				var dano := floori(potencia * (1.0 - distancia / llega) + 0.001)
				if dano <= 0:
					continue
				if t == TNT:
					encender(p)
					continue
				var i := _indice(p)
				if golpes[i] + dano >= aguante(t):
					borrados.append(p)
					tipos_borrados.append(t)
				else:
					golpes[i] += dano
					_ensuciar(p)
	# Se rompen recién ahora, para que el orden no cambie nada.
	for k in borrados.size():
		poner(borrados[k], AIRE)
	for p in chamuscados:
		incendiar(p)   # las que se rompieron ya no están
	for p: Vector3i in minas:
		if (Vector3(p) + Vector3.ONE * 0.5).distance_to(centro) <= llega:
			encender(p)
	return borrados


## Hasta qué distancia una explosión rompe de una vez un bloque de tipo `t`.
func alcance_roto(t: int, radio: float, potencia: int) -> float:
	return _donde_no_dana(radio, potencia) * (1.0 - float(aguante(t)) / potencia)


# La distancia a la que el daño llega a cero, para que en tierra el hueco sea `radio`.
func _donde_no_dana(radio: float, potencia: int) -> float:
	return radio / (1.0 - float(Config.BALAS_TIERRA) / potencia)


## Parte del daño (0 a 1) que llega de `desde` a `hasta` según lo que hay en medio.
func deja_pasar(desde: Vector3, hasta: Vector3) -> float:
	var d := hasta - desde
	var pasos := maxi(1, ceili(d.length() / 0.1))
	var pasa := 1.0
	var anterior := Vector3i(-1, -1, -1)
	for k in pasos + 1:
		var c := Vector3i((desde + d * (k / float(pasos))).floor())
		if c != anterior:
			anterior = c
			if solido(c):
				pasa *= Config.DEJA_PASAR[tipo(c)]
	return pasa


## Primer bloque sólido que toca un rayo. Devuelve {} si no toca ninguno,
## o { bloque, punto, normal, distancia }.
func rayo(origen: Vector3, direccion: Vector3, largo: float = 200.0) -> Dictionary:
	var d := direccion.normalized()
	var p := Vector3i(origen.floor())
	var paso := Vector3i(signi(int(signf(d.x))), signi(int(signf(d.y))), signi(int(signf(d.z))))
	var t_max := Vector3(INF, INF, INF)
	var t_paso := Vector3(INF, INF, INF)
	for eje in 3:
		if paso[eje] != 0:
			var borde := float(p[eje] + (1 if paso[eje] > 0 else 0))
			t_max[eje] = (borde - origen[eje]) / d[eje]
			t_paso[eje] = absf(1.0 / d[eje])
	var t := 0.0
	var normal := Vector3i.ZERO
	while t <= largo:
		if solido(p):
			return {"bloque": p, "punto": origen + d * t, "normal": normal, "distancia": t}
		var eje := 0
		if t_max.y < t_max.x:
			eje = 1
		if t_max.z < t_max[eje]:
			eje = 2
		t = t_max[eje]
		t_max[eje] += t_paso[eje]
		p[eje] += paso[eje]
		normal = Vector3i.ZERO
		normal[eje] = -paso[eje]
	return {}


## Altura (cantidad de bloques) del bloque más alto en la columna (x, z).
func altura(x: int, z: int) -> int:
	if x < 0 or x >= Config.ANCHO or z < 0 or z >= Config.ANCHO:
		return 0
	return alturas[x + Config.ANCHO * z]


func _anotar_altura(p: Vector3i, t: int) -> void:
	var c := p.x + Config.ANCHO * p.z
	if t != AIRE:
		alturas[c] = maxi(alturas[c], p.y + 1)
	elif alturas[c] == p.y + 1:
		# Se rompió el de más arriba: busca el que queda debajo.
		var y := p.y - 1
		while y >= 0 and not solido(Vector3i(p.x, y, p.z)):
			y -= 1
		alturas[c] = y + 1


## La TNT no flota: baja un bloque la que no tenga apoyo. `sostiene` dice si en
## una celda hay alguien que la aguanta. Devuelve { movio, al_agua: [puntos] }.
func caer_tnt(sostiene: Callable) -> Dictionary:
	var res := {"movio": false, "al_agua": []}
	var lista := tnts.keys()
	lista.sort_custom(func(a: Vector3i, b: Vector3i) -> bool: return a.y < b.y)
	for p: Vector3i in lista:
		var abajo: Vector3i = p + Vector3i.DOWN
		if p in detonadas or solido(abajo) or sostiene.call(abajo):
			continue
		res.movio = true
		var centro := Vector3(abajo) + Vector3.ONE * 0.5
		poner(p, AIRE)
		if abajo.y < 0 or hay_agua(centro):
			res.al_agua.append(centro)
		else:
			poner(abajo, TNT)
	for p: Vector3i in minas.keys():
		var abajo: Vector3i = p + Vector3i.DOWN
		if p in detonadas or solido(abajo) or minas.has(abajo):
			continue
		res.movio = true
		var datos: Dictionary = minas[p]
		var centro := Vector3(abajo) + Vector3.ONE * 0.5
		minas.erase(p)
		if abajo.y < 0 or hay_agua(centro):
			res.al_agua.append(centro)
		else:
			minas[abajo] = datos
	return res


# --- Agua ---
# El mar entra desde el borde y solo avanza por huecos conectados: un valle
# rodeado de cerros se inunda recién cuando el agua pasa su borde más bajo.

## Altura de la superficie del mar.
func superficie() -> float:
	return nivel_agua + Config.NIVEL_AGUA


## ¿El agua cubre este punto?
func hay_agua(punto: Vector3) -> bool:
	if punto.y < Config.NIVEL_AGUA:
		return true
	if punto.y >= superficie():
		return false
	var c := Vector3i(punto.floor())
	if c.x < 0 or c.x >= Config.ANCHO or c.z < 0 or c.z >= Config.ANCHO:
		return true
	return _mojada(c)


## ¿Lo más alto de la columna quedó bajo el agua (o no hay tierra)?
func inundada(x: int, z: int) -> bool:
	return hay_agua(Vector3(x + 0.5, altura(x, z) + 0.001, z + 0.5))


## Las columnas de tierra que quedarían bajo el agua si el mar sube un bloque más (para avisar
## antes). No cambia nada: simula la subida aparte. Una por columna (x + ANCHO * z), 1: se inunda.
func por_inundar() -> PackedByteArray:
	# Lo mismo que hace _mojar, pero solo se anota y con índices (sin diccionarios): se llama
	# después de cada explosión y no debe dar tirones.
	var lado := Config.ANCHO
	var capa := lado * lado
	var res := PackedByteArray()
	res.resize(capa)
	if nivel_agua >= Config.ALTO - 3:
		return res
	var n := nivel_agua + 1
	var vista := PackedByteArray()   # celdas ya puestas en la cola (de y = 0 a n)
	vista.resize(capa * (n + 1))
	var cola := PackedInt32Array()
	for z in lado:
		for x in lado:
			var i := x + lado * z + capa * n
			if bloques[i] == AIRE and mojado[i] == 0 and (_es_borde(x, z) or mojado[i - capa] == 1):
				vista[i] = 1
				cola.append(i)
	var k := 0
	while k < cola.size():
		var i := cola[k]
		k += 1
		var x := i % lado
		var z := (i / lado) % lado
		var y := i / capa
		for v: int in [i - 1 if x > 0 else -1, i + 1 if x < lado - 1 else -1,
				i - lado if z > 0 else -1, i + lado if z < lado - 1 else -1,
				i - capa if y > 0 else -1, i + capa if y < n else -1]:
			if v >= 0 and vista[v] == 0 and mojado[v] == 0 and bloques[v] == AIRE:
				vista[v] = 1
				cola.append(v)
	for i in cola:
		var c := i % capa
		var h := altura(c % lado, c / lado)
		if h > 0 and i / capa == h:
			res[c] = 1
	return res


## Sube el mar un bloque. Devuelve false si ya no puede subir más.
func subir_agua() -> bool:
	if nivel_agua >= Config.ALTO - 3:
		return false
	nivel_agua += 1
	var inicios: Array[Vector3i] = []
	for x in Config.ANCHO:
		for z in Config.ANCHO:
			var p := Vector3i(x, nivel_agua, z)
			if not solido(p) and (_es_borde(x, z) or _mojada(p + Vector3i.DOWN)):
				inicios.append(p)
	_mojar(inicios)
	version += 1
	version_agua += 1
	return true


func _es_borde(x: int, z: int) -> bool:
	return x == 0 or z == 0 or x == Config.ANCHO - 1 or z == Config.ANCHO - 1


func _mojada(p: Vector3i) -> bool:
	return dentro(p) and mojado[_indice(p)] == 1


func _mojar(inicios: Array[Vector3i]) -> void:
	var cola: Array[Vector3i] = []
	for p in inicios:
		if mojado[_indice(p)] == 0:
			mojado[_indice(p)] = 1
			cola.append(p)
	var k := 0
	while k < cola.size():
		var c := cola[k]
		k += 1
		columnas_cambiadas[Vector2i(c.x, c.z)] = true
		for d: Vector3i in _VECINOS:
			var v := c + d
			if v.y <= nivel_agua and dentro(v) and mojado[_indice(v)] == 0 and bloques[_indice(v)] == AIRE:
				mojado[_indice(v)] = 1
				cola.append(v)


# --- Generación ---

## Genera una isla nueva. La misma semilla produce el mismo mapa.
func generar(semilla: int) -> void:
	_generando = true
	_dimensionar()
	bloques.fill(AIRE)
	golpes.fill(0)
	alturas.fill(0)
	mojado.fill(0)
	trozos_sucios.clear()
	detonadas.clear()
	tnts.clear()
	fuego.clear()
	minas.clear()
	nivel_agua = 0
	var azar := RandomNumberGenerator.new()
	azar.seed = semilla
	estilo = Config.ESTILO_MAPA
	if estilo == Estilo.AL_AZAR:
		estilo = absi(hash(semilla)) % Estilo.AL_AZAR

	var lado := Config.ANCHO
	var relieve := FastNoiseLite.new()
	relieve.seed = semilla
	relieve.frequency = 0.042
	relieve.fractal_octaves = 2
	var celdas := FastNoiseLite.new()   # para los valles cerrados
	celdas.seed = semilla
	celdas.noise_type = FastNoiseLite.TYPE_CELLULAR
	celdas.cellular_return_type = FastNoiseLite.RETURN_DISTANCE2_SUB
	celdas.fractal_type = FastNoiseLite.FRACTAL_NONE
	celdas.frequency = 0.065
	var medio := lado / 2.0
	var alto := PackedInt32Array()
	alto.resize(lado * lado)
	var orilla := PackedByteArray()
	orilla.resize(lado * lado)
	for x in lado:
		for z in lado:
			# 0 en el centro, 1 en el borde: la costa queda irregular.
			var lejos := Vector2(x + 0.5 - medio, z + 0.5 - medio).length() / medio
			lejos += relieve.get_noise_2d(x * 2.3 + 90.0, z * 2.3 + 40.0) * 0.25
			if lejos > 0.98 or _es_borde(x, z):
				continue
			var h := 0.0
			var n := relieve.get_noise_2d(x, z)
			match estilo:
				Estilo.LLANURA:
					h = clampf(4.6 + n * 2.5, 3.0, 6.0)
				Estilo.COLINAS, Estilo.NEVADO:
					h = clampf(3.5 + n * 6.0, 1.0, 8.0)
				Estilo.VALLES:
					var cresta := clampf(1.0 - (celdas.get_noise_2d(x, z) + 1.0) * 1.4, 0.0, 1.0)
					h = clampf(2.0 + n * 1.5 + cresta * 7.0, 1.0, 9.0)
				_:
					h = clampf(4.0 + n * 1.5, 3.0, 5.0)
			h *= clampf((1.05 - lejos) * 2.2, 0.0, 1.0)
			alto[x + z * lado] = maxi(roundi(h), 1)
			orilla[x + z * lado] = 1 if lejos > 0.72 else 0
	_suavizar(alto)

	for x in lado:
		for z in lado:
			var h := alto[x + z * lado]
			var playa := h <= 2 and orilla[x + z * lado] == 1
			for y in h:
				var t := TIERRA
				if y == 0 or (y < h - 3 and not playa):
					t = PIEDRA
				elif playa:
					t = ARENA
				elif y == h - 1:
					t = PASTO
				# Nevado: manchones de hielo sobre la nieve.
				if estilo == Estilo.NEVADO and y == h - 1 and relieve.get_noise_2d(x * 2.6 + 7.0, z * 2.6 + 31.0) > 0.12:
					t = HIELO
				poner(Vector3i(x, y, z), t)

	var por_superficie := lado * lado / 1024.0
	match estilo:
		# Sin rocas sueltas: en el jardín se veían como cubos y traían problemas (insectos encima, flotando).
		Estilo.RUINAS:
			_ruinas(azar, roundi(3.0 * por_superficie))
		Estilo.PUEBLO:
			_casas(azar, roundi(3.0 * por_superficie))
			_sueltos(azar, roundi(3.0 * por_superficie), GOMA)
			_sueltos(azar, roundi(3.0 * por_superficie), METAL)
	if Config.TNT_ENTERRADA:
		_enterrar_tnt(azar)

	_generando = false
	var mar: Array[Vector3i] = []
	for x in lado:
		for z in [0, lado - 1]:
			mar.append(Vector3i(x, 0, z))
			mar.append(Vector3i(z, 0, x))
	_mojar(mar)
	for cx in ceili(lado / float(TROZO)):
		for cz in ceili(lado / float(TROZO)):
			trozos_sucios[Vector2i(cx, cz)] = true
	columnas_cambiadas.clear()
	version_agua += 1
	generaciones += 1


# Ningún escalón de más de 1 bloque en el terreno: así se puede subir caminando.
func _suavizar(alto: PackedInt32Array) -> void:
	var lado := Config.ANCHO
	var cambio := true
	while cambio:
		cambio = false
		for x in range(1, lado - 1):
			for z in range(1, lado - 1):
				var c := x + z * lado
				if alto[c] == 0:
					continue
				for d: Vector2i in _LADOS:
					var v := alto[c + d.x + d.y * lado]
					if v > 0 and alto[c] > v + 1:
						alto[c] = v + 1
						cambio = true


# Rocas sueltas, para tener dónde cubrirse.
func _rocas(azar: RandomNumberGenerator, cuantas: int, alto_maximo: int) -> void:
	var puestas := 0
	for intento in cuantas * 30:
		if puestas >= cuantas:
			break
		var x := azar.randi_range(4, Config.ANCHO - 6)
		var z := azar.randi_range(4, Config.ANCHO - 6)
		var base := altura(x, z)
		if base < 2:
			continue
		var ancho := Vector2i(azar.randi_range(1, 2), azar.randi_range(1, 2))
		var alto_roca := azar.randi_range(1, alto_maximo)
		for dx in ancho.x:
			for dz in ancho.y:
				for y in range(altura(x + dx, z + dz), mini(base + alto_roca, Config.ALTO)):
					poner(Vector3i(x + dx, y, z + dz), PIEDRA)
		puestas += 1


# Búnkeres de concreto: un muro atrás, dos pilares adelante y techo.
func _ruinas(azar: RandomNumberGenerator, cuantas: int) -> void:
	var usados: Array[Rect2i] = []
	for intento in cuantas * 40:
		if usados.size() >= cuantas:
			break
		var girado := azar.randf() < 0.5
		var tam := Vector2i(4, 5) if girado else Vector2i(5, 4)
		var r := Rect2i(azar.randi_range(3, Config.ANCHO - 9), azar.randi_range(3, Config.ANCHO - 9), tam.x, tam.y)
		if usados.any(func(o: Rect2i) -> bool: return o.grow(2).intersects(r)):
			continue
		var base := 0
		var firme := true
		for x in range(r.position.x, r.end.x):
			for z in range(r.position.y, r.end.y):
				firme = firme and altura(x, z) > 0
				base = maxi(base, altura(x, z))
		if not firme:
			continue
		usados.append(r)
		var atras := azar.randi_range(0, 1)   # de qué lado queda el muro
		for x in range(r.position.x, r.end.x):
			for z in range(r.position.y, r.end.y):
				for y in range(altura(x, z), base):
					poner(Vector3i(x, y, z), TIERRA)
				var fondo := x - r.position.x if girado else z - r.position.y
				var ancho := z - r.position.y if girado else x - r.position.x
				var muro := fondo == atras * 3
				var pilar := fondo == (1 - atras) * 3 and (ancho == 0 or ancho == 4)
				if muro or pilar:
					for y in 2:
						poner(Vector3i(x, base + y, z), METAL if pilar else CONCRETO)
				poner(Vector3i(x, base + 2, z), CONCRETO)


# Un sitio libre y firme de ese tamaño, o un rectángulo vacío si no hubo suerte.
func _sitio(azar: RandomNumberGenerator, tam: Vector2i, usados: Array[Rect2i]) -> Rect2i:
	var r := Rect2i(azar.randi_range(3, Config.ANCHO - 9), azar.randi_range(3, Config.ANCHO - 9), tam.x, tam.y)
	if usados.any(func(o: Rect2i) -> bool: return o.grow(2).intersects(r)):
		return Rect2i()
	for x in range(r.position.x, r.end.x):
		for z in range(r.position.y, r.end.y):
			if altura(x, z) < 2:
				return Rect2i()
	usados.append(r)
	return r


# Casas de madera de 5 x 4: paredes de 2 de alto, una puerta y techo.
func _casas(azar: RandomNumberGenerator, cuantas: int) -> void:
	var usados: Array[Rect2i] = []
	for intento in cuantas * 40:
		if usados.size() >= cuantas:
			break
		var tam := Vector2i(4, 5) if azar.randf() < 0.5 else Vector2i(5, 4)
		var r := _sitio(azar, tam, usados)
		if not r.has_area():
			continue
		var base := 0
		for x in range(r.position.x, r.end.x):
			for z in range(r.position.y, r.end.y):
				base = maxi(base, altura(x, z))
		# La puerta, en una de las paredes largas, al medio.
		var frente := azar.randi_range(0, 1)
		var puerta := Vector2i(r.position.x + 2, r.position.y + frente * (tam.y - 1)) if tam.x == 5 \
			else Vector2i(r.position.x + frente * (tam.x - 1), r.position.y + 2)
		for x in range(r.position.x, r.end.x):
			for z in range(r.position.y, r.end.y):
				for y in range(altura(x, z), base):
					poner(Vector3i(x, y, z), TIERRA)
				var pared := x == r.position.x or x == r.end.x - 1 or z == r.position.y or z == r.end.y - 1
				if pared and Vector2i(x, z) != puerta:
					for y in 2:
						poner(Vector3i(x, base + y, z), MADERA)
				poner(Vector3i(x, base + 2, z), MADERA)


# Manchas sueltas: camas elásticas de goma a ras de suelo, o cajas de metal encima.
func _sueltos(azar: RandomNumberGenerator, cuantos: int, t: int) -> void:
	var puestos := 0
	for intento in cuantos * 40:
		if puestos >= cuantos:
			break
		var x := azar.randi_range(4, Config.ANCHO - 7)
		var z := azar.randi_range(4, Config.ANCHO - 7)
		var h := altura(x, z)
		var tam := Vector2i(2, 2) if t == GOMA else Vector2i(azar.randi_range(1, 2), 1)
		var parejo := h >= 2
		for dx in tam.x:
			for dz in tam.y:
				var suelo := tipo(Vector3i(x + dx, h - 1, z + dz))
				parejo = parejo and altura(x + dx, z + dz) == h and suelo in [PASTO, TIERRA, PIEDRA, ARENA]
		if not parejo:
			continue
		for dx in tam.x:
			for dz in tam.y:
				poner(Vector3i(x + dx, h - 1 if t == GOMA else h, z + dz), t)
		puestos += 1


# TNT repartida: una de cada tres asoma, el resto hay que descubrirla.
func _enterrar_tnt(azar: RandomNumberGenerator) -> void:
	var tierra := 0
	for h in alturas:
		if h > 0:
			tierra += 1
	var cuantas := tierra / 220
	var puestas := 0
	for intento in cuantas * 30:
		if puestas >= cuantas:
			break
		var x := azar.randi_range(3, Config.ANCHO - 4)
		var z := azar.randi_range(3, Config.ANCHO - 4)
		var h := altura(x, z)
		if h < 2 or tipo(Vector3i(x, h - 1, z)) in [CONCRETO, MADERA, GOMA, METAL]:
			continue
		var y := h - 1
		if azar.randf() > 0.33:
			y = maxi(h - 1 - azar.randi_range(1, 2), 1)
		poner(Vector3i(x, y, z), TNT)
		puestas += 1


## La tierra donde se puede caminar de un punto a otro subiendo de a 1 bloque:
## el trozo más grande. Devuelve Vector2i -> true.
func isla_principal() -> Dictionary:
	var caminables := {}
	for x in Config.ANCHO:
		for z in Config.ANCHO:
			if altura(x, z) > 0 and not inundada(x, z):
				caminables[Vector2i(x, z)] = altura(x, z)
	var vistas := {}
	var mayor := {}
	for inicio: Vector2i in caminables:
		if vistas.has(inicio):
			continue
		var trozo := {inicio: true}
		var cola: Array[Vector2i] = [inicio]
		vistas[inicio] = true
		var k := 0
		while k < cola.size():
			var c := cola[k]
			k += 1
			for d: Vector2i in _LADOS:
				var v: Vector2i = c + d
				if caminables.has(v) and not vistas.has(v) and absi(caminables[v] - caminables[c]) <= 1:
					vistas[v] = true
					trozo[v] = true
					cola.append(v)
		if trozo.size() > mayor.size():
			mayor = trozo
	return mayor


## Copia del mapa, para ensayar sin tocar el original.
func duplicar() -> RefCounted:
	var copia: RefCounted = get_script().new()
	copia.bloques = bloques.duplicate()
	copia.golpes = golpes.duplicate()
	copia.alturas = alturas.duplicate()
	copia.mojado = mojado.duplicate()
	copia.nivel_agua = nivel_agua
	copia.tnts = tnts.duplicate()
	copia.fuego = fuego.duplicate()
	copia.minas = minas.duplicate(true)
	copia.estilo = estilo
	return copia


func contar() -> int:
	return bloques.size() - bloques.count(AIRE)


# Un cambio en el borde de un trozo también afecta al vecino (caras y sombras).
func _ensuciar(p: Vector3i) -> void:
	version += 1
	for dx in [-1, 0, 1]:
		for dz in [-1, 0, 1]:
			var x: int = p.x + dx
			var z: int = p.z + dz
			if x >= 0 and x < Config.ANCHO and z >= 0 and z < Config.ANCHO:
				trozos_sucios[Vector2i(x / TROZO, z / TROZO)] = true
