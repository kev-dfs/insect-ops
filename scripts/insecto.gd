extends RefCounted
## Reglas de un insecto: vida, movimiento, choques con los bloques y caídas.
## No dibuja nada. `pos` es el punto entre sus patas.

const Config = preload("res://scripts/config.gd")
const Mapa = preload("res://scripts/mapa.gd")
const Nuevas = preload("res://scripts/habilidades_nuevas.gd")

const RADIO := 0.3     # medio ancho
const ALTURA := 0.8
const PAREJA_CERCA := Vector2(2.5, 4.5)   # a qué distancia parte la pareja de otro insecto
const _HOLGURA := 0.001
const _PASO_MAX := 0.2  # para no atravesar bloques cuando va rápido

var tipo: int
var equipo: int
var vida: int
var pos: Vector3
var vel := Vector3.ZERO
var en_suelo := false
var vivo := true
var al_agua := false
var por_explotar := false     # ya quedó fuera, pero su cuerpo sigue hasta explotar
var empujado := false        # va volando por una explosión y no se controla
var volando := 0.0           # segundos de vuelo que quedan (libélula)
var gran_salto := false      # en medio del gran salto (saltamontes)
var tunel: Array = []        # tramos que le faltan por excavar (hormiga)
var caparazon := false       # recibe la mitad del daño (escarabajo)
var rotos: Array = []        # bloques recién excavados, para mostrarlos: [posición, tipo]
# Insectos nuevos (ver habilidades_nuevas.gd)
var rasante := 0.0           # bloques que le quedan de vuelo rasante (abeja)
var rasante_dir := Vector3.ZERO
var tela_ruta: Array = []    # puntos por donde lo lleva la tela (araña)
var tela_ancla := Vector3.ZERO  # donde quedó pegado el hilo
var veneno := 0              # turnos de veneno que le quedan
var pegado := false          # en su próximo turno no camina ni salta
var encandilado := false     # su próximo turno es más corto
## La hormiga usó su fuerza (Q): todo el daño de este turno pega el doble. Lo apaga Partida al
## cambiar de turno. Es de todos, como el turno: así vale igual en cada PC de una partida en red.
static var golpe_fuerte := false
var mojado := false          # lo mojó la gota: en su próximo turno no tiene Q ni estamina
var resultado_habilidad := {}  # lo que hizo su última habilidad, para avisarlo
var aliento := Config.ALIENTO  # segundos que puede correr en este turno (Shift)
var corriendo := false       # corre ahora (o saltó corriendo: el salto va más largo)
var mirada := 0.0             # hacia dónde mira (ángulo); la simulación lo lleva, la vista lo sigue
var _altura_salida := 0.0  # desde dónde empezó a caer


func _init(t: int, e: int, p: Vector3) -> void:
	tipo = t
	equipo = e
	vida = Config.vida_de(t)
	pos = p
	_altura_salida = p.y


## Avanza el tiempo. `direccion` es hacia dónde quiere moverse (en el suelo) y
## `subir` solo sirve mientras vuela. Devuelve el daño por caída recibido.
func avanzar(delta: float, mapa: Mapa, direccion := Vector2.ZERO, saltar := false, subir := 0.0, correr := false) -> int:
	if not vivo and not por_explotar:
		return 0
	if not tunel.is_empty():
		_excavar(delta, mapa)
		return 0
	if Nuevas.mover(self, delta, mapa):   # vuelo rasante o tela
		return 0
	if pegado:
		direccion = Vector2.ZERO
		saltar = false
	if volando > 0.0:
		# Al partir se eleva un poco sola.
		if volando > Config.VUELO_SEGUNDOS - 0.3:
			subir = maxf(subir, 1.0)
		volando = maxf(volando - delta, 0.0)
		vel = Vector3(direccion.x, clampf(subir, -1.0, 1.0), direccion.y).limit_length(1.0) * Config.VUELO_VEL
	else:
		if not empujado:
			_correr(delta, direccion, correr)
			var d := direccion.limit_length(1.0) * (Config.GRAN_SALTO_AVANCE if gran_salto else Config.VEL_CAMINAR) \
				* (Config.CORRER if corriendo else 1.0)
			if en_suelo and pisa(mapa, Mapa.HIELO):
				# En el hielo cuesta partir y cuesta frenar.
				vel.x = move_toward(vel.x, d.x, Config.HIELO_FRENO * delta)
				vel.z = move_toward(vel.z, d.y, Config.HIELO_FRENO * delta)
			else:
				vel.x = d.x
				vel.z = d.y
		if saltar and en_suelo and not empujado:
			vel.y = Config.VEL_SALTO
			en_suelo = false
			_altura_salida = pos.y
		vel.y = maxf(vel.y - Config.GRAVEDAD * delta, -25.0)

	var estaba_en_suelo := en_suelo
	var movimiento := vel * delta
	var pasos := maxi(1, ceili(movimiento.length() / _PASO_MAX))
	for i in pasos:
		_mover(mapa, 0, movimiento.x / pasos)
		_mover(mapa, 2, movimiento.z / pasos)
		_mover(mapa, 1, movimiento.y / pasos)
	en_suelo = volando <= 0.0 and vel.y <= 0.0 and _choca(mapa, pos + Vector3.DOWN * 0.03)

	var dano := 0
	if en_suelo:
		if not estaba_en_suelo:
			corriendo = correr and aliento > 0.0
			empujado = false
			if gran_salto:
				gran_salto = false
			elif not pisa(mapa, Mapa.GOMA):
				dano = _dano_caida(_altura_salida - pos.y)
				if dano > 0:
					dano = herir(dano)
		_altura_salida = pos.y
	elif estaba_en_suelo and vel.y <= 0.0:
		_altura_salida = pos.y

	if mapa.hay_agua(pos):
		al_agua = true
		vida = 0
		vivo = false
		por_explotar = false
	return dano


## ¿Alguno de los bloques bajo sus patas es de ese material?

# Shift: en el suelo, corre mientras le quede aliento. En el aire sigue como saltó: si saltó
# corriendo, el salto va más largo (sin gastar aliento).
func _correr(delta: float, direccion: Vector2, correr: bool) -> void:
	if not en_suelo:
		return
	corriendo = correr and aliento > 0.0 and direccion.length() > 0.1 and not gran_salto and not pegado
	if corriendo:
		aliento = maxf(aliento - delta, 0.0)

func pisa(mapa: Mapa, material: int) -> bool:
	return _toca(mapa, pos + Vector3.DOWN * 0.03, material)


## Usa la habilidad de su tipo. `frente` es hacia dónde mira y `inclinacion`
## cuánto mira hacia arriba (+) o abajo (-). Devuelve false si no se pudo.
func usar_habilidad(mapa: Mapa, frente: Vector2, inclinacion: float) -> bool:
	if not vivo or empujado:
		return false
	match tipo:
		Config.Tipo.LIBELULA:
			volando = Config.VUELO_SEGUNDOS
			en_suelo = false
			vel = Vector3.ZERO
		Config.Tipo.SALTAMONTES:
			if not en_suelo:
				return false
			gran_salto = true
			en_suelo = false
			vel.y = Config.GRAN_SALTO_VEL
		Config.Tipo.HORMIGA:
			golpe_fuerte = true   # fuerza de hormiga: su ataque de este turno pega el doble
		Config.Tipo.ESCARABAJO:
			caparazon = true
		_:
			# Los nuevos (el destello necesita a los demás: Partida se los pasa).
			return Nuevas.usar(self, mapa, [], frente, inclinacion)
	return true


## El espacio que ocupa el cuerpo.
func caja() -> AABB:
	return AABB(pos + Vector3(-RADIO, 0.0, -RADIO), Vector3(RADIO * 2.0, ALTURA, RADIO * 2.0))


## Con `tope`, se suma a lo que ya traía volando, sin pasar de esa velocidad.
func empujar(velocidad: Vector3, tope := 0.0) -> void:
	if en_suelo:
		_altura_salida = pos.y
	if tope > 0.0:
		velocidad = ((vel if empujado and not en_suelo else Vector3.ZERO) + velocidad).limit_length(tope)
	vel = velocidad
	en_suelo = false
	empujado = true
	volando = 0.0
	gran_salto = false
	tunel.clear()


## Quita vida y devuelve cuánta quitó de verdad.
## Devuelve el daño del golpe completo (lo que se muestra), aunque la vida no baje de 0.
## A un insecto que ya quedó fuera no se le hace más daño.
func herir(cuanto: int) -> int:
	if not vivo:
		return 0
	if golpe_fuerte:
		cuanto *= 2
	if caparazon:
		cuanto = roundi(cuanto / 2.0)
	vida = maxi(vida - cuanto, 0)
	if vida == 0 and vivo:
		vivo = false
		por_explotar = true
		volando = 0.0
		tunel.clear()
	return cuanto


func _planear_tunel(mapa: Mapa, frente: Vector2, baja: bool) -> Array:
	var celda := Vector3i(floori(pos.x), floori(pos.y + 0.1), floori(pos.z))
	# El túnel va derecho por la cuadrícula, hacia el lado que más mira.
	var paso := Vector3i(int(signf(frente.x)), 0, 0) if absf(frente.x) > absf(frente.y) \
		else Vector3i(0, 0, int(signf(frente.y)))
	var tramos: Array = []
	var ultimo := 0  # último tramo que tiene algo que romper
	for k in range(1, Config.TUNEL_TOPE + 1):
		var destino := celda + paso * k
		# Dos bloques de alto: la hormiga cabe con holgura y la cámara entra detrás de ella.
		var romper: Array[Vector3i] = [destino, destino + Vector3i.UP]
		if baja:
			destino.y -= k
			if destino.y < 1:
				break  # más abajo está el agua
			romper = [destino + Vector3i.UP * 2, destino + Vector3i.UP, destino]
		tramos.append({"destino": Vector3(destino) + Vector3(0.5, _HOLGURA, 0.5), "romper": romper})
		if romper.any(func(p: Vector3i) -> bool: return mapa.tipo(p) == Mapa.TNT):
			ultimo = k
			break  # al picar la TNT estalla: el túnel llega hasta ahí
		if romper.any(func(p: Vector3i) -> bool: return mapa.solido(p)):
			ultimo = k
		elif k > Config.TUNEL_LARGO or baja:
			break   # pasado el largo normal, solo sigue mientras haya cerro por delante
	if ultimo == 0:
		return []
	# Más largo que lo normal solo si así sale por el otro lado; si no, se queda en el largo de siempre
	# (enterrarse más hondo deja a la hormiga donde nadie la alcanza y ella no alcanza a nadie).
	if ultimo > Config.TUNEL_LARGO and (tramos.size() <= ultimo
			or mapa.altura(floori(tramos[ultimo].destino.x), floori(tramos[ultimo].destino.z)) <= 0):
		ultimo = Config.TUNEL_LARGO
		tramos = tramos.slice(0, ultimo + 1)
	var largo := ultimo
	if not baja and tramos.size() > ultimo:
		# Sale por el otro lado del muro, salvo que ahí solo haya agua.
		var salida: Vector3 = tramos[ultimo].destino
		if mapa.altura(floori(salida.x), floori(salida.z)) > 0:
			largo += 1
	return tramos.slice(0, largo)


func _excavar(delta: float, mapa: Mapa) -> void:
	var tramo: Dictionary = tunel[0]
	for p: Vector3i in tramo.romper:
		if mapa.tipo(p) == Mapa.TNT:
			# Queda en mapa.detonadas; quien lleva la partida reparte el daño.
			mapa.golpear(p)
			tunel.clear()
			en_suelo = false
			_altura_salida = pos.y
			return
		if mapa.solido(p):
			rotos.append([p, mapa.tipo(p)])
			mapa.poner(p, Mapa.AIRE)
	pos = pos.move_toward(tramo.destino, Config.TUNEL_VEL * delta)
	vel = Vector3.ZERO
	if pos.is_equal_approx(tramo.destino):
		tunel.remove_at(0)
		if tunel.is_empty():
			en_suelo = false
			_altura_salida = pos.y


func _dano_caida(caida: float) -> int:
	if tipo == Config.Tipo.LIBELULA:
		return 0
	return maxi(roundi(caida) - Config.CAIDA_SIN_DANO, 0) * Config.DANO_POR_BLOQUE


func _mover(mapa: Mapa, eje: int, cuanto: float) -> void:
	if cuanto == 0.0:
		return
	var nueva := pos
	nueva[eje] += cuanto
	if not _choca(mapa, nueva):
		pos = nueva
		return
	# Caminando, un escalón de un bloque se sube solo (sin saltar), si arriba hay espacio.
	if eje != 1 and en_suelo and not empujado and volando <= 0.0 and tunel.is_empty() \
			and not _choca(mapa, nueva + Vector3.UP) and not _choca(mapa, pos + Vector3.UP):
		pos = nueva + Vector3.UP
		return
	# La goma devuelve: al caer encima y, si va volando, también de lado.
	var rebota := (cuanto < 0.0 if eje == 1 else empujado) and vel[eje] * cuanto > 0.0 \
		and absf(vel[eje]) > Config.GOMA_VEL_MIN and _toca(mapa, nueva, Mapa.GOMA)
	# Chocó: queda pegado al borde del bloque.
	var atras := 0.0 if eje == 1 else RADIO
	var adelante := ALTURA if eje == 1 else RADIO
	var pegado: float
	if cuanto > 0.0:
		pegado = floorf(nueva[eje] + adelante) - adelante - _HOLGURA
		pos[eje] = maxf(pos[eje], pegado)
	else:
		pegado = floorf(nueva[eje] - atras) + 1.0 + atras + _HOLGURA
		pos[eje] = minf(pos[eje], pegado)
	if rebota:
		vel[eje] *= -Config.GOMA_REBOTE
		if eje == 1:
			_altura_salida = pos.y   # el golpe no quita vida
	elif vel[eje] * cuanto > 0.0:
		vel[eje] = 0.0   # si ya rebotó en este mismo instante, sigue de vuelta


# ¿El cuerpo puesto en `p` tocaría un bloque de ese material?
func _toca(mapa: Mapa, p: Vector3, material: int) -> bool:
	for x in range(floori(p.x - RADIO), floori(p.x + RADIO) + 1):
		for y in range(floori(p.y), floori(p.y + ALTURA) + 1):
			for z in range(floori(p.z - RADIO), floori(p.z + RADIO) + 1):
				if mapa.tipo(Vector3i(x, y, z)) == material:
					return true
	return false


func _choca(mapa: Mapa, p: Vector3) -> bool:
	for x in range(floori(p.x - RADIO), floori(p.x + RADIO) + 1):
		for y in range(floori(p.y), floori(p.y + ALTURA) + 1):
			for z in range(floori(p.z - RADIO), floori(p.z + RADIO) + 1):
				if mapa.solido(Vector3i(x, y, z)):
					return true
	return false


## Reparte a los insectos por la isla principal, lejos del agua y lo más
## separados que se pueda. Si no caben así, se van acercando a la orilla.
static func posiciones_iniciales(mapa: Mapa, cuantos: int, azar: RandomNumberGenerator) -> Array[Vector3]:
	var isla := mapa.isla_principal()
	var candidatos: Array[Vector3] = []
	for c: Vector2i in isla:
		if c.x < 2 or c.y < 2 or c.x >= Config.ANCHO - 2 or c.y >= Config.ANCHO - 2:
			continue
		var h := mapa.altura(c.x, c.y)
		var parejos := 0
		for v in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			if absi(mapa.altura(c.x + v.x, c.y + v.y) - h) <= 1:
				parejos += 1
		if parejos >= 3:
			candidatos.append(Vector3(c.x + 0.5, h + _HOLGURA, c.y + 0.5))
	for i in range(candidatos.size() - 1, 0, -1):
		var j := azar.randi_range(0, i)
		var aux := candidatos[i]
		candidatos[i] = candidatos[j]
		candidatos[j] = aux
	var orilla := distancia_al_agua(mapa)
	# No todos tan parejos: uno de cada 4 parte cerca de otro (una "pareja"), así a veces un ataque
	# aéreo o una granada alcanza a dos desde el primer turno. El resto, lo más repartidos posible.
	var juntos := parejas(cuantos)
	var elegidos := _repartir(candidatos, orilla, isla.size(), cuantos - juntos)
	if elegidos.size() < cuantos - juntos:
		return _repartir(candidatos, orilla, isla.size(), cuantos)
	for n in juntos:
		var pareja := _pareja(elegidos, candidatos, orilla, azar)
		if pareja == Vector3.INF:   # no cupo cerca de nadie: se reparte como todos
			return _repartir(candidatos, orilla, isla.size(), cuantos)
		elegidos.append(pareja)
	return elegidos


# Un lugar cerca de uno de los elegidos que todavía está solo (a 2,5–4,5 bloques de él y lejos de los
# demás). Primero tan lejos de la orilla como se pueda; si no cabe, más cerca. Vector3.INF: no cupo.
static func _pareja(elegidos: Array[Vector3], candidatos: Array[Vector3], orilla: PackedInt32Array,
		azar: RandomNumberGenerator) -> Vector3:
	var solos: Array[Vector3] = elegidos.filter(func(e: Vector3) -> bool:
		return elegidos.all(func(o: Vector3) -> bool: return o == e or _plano(o, e) > PAREJA_CERCA.y + 0.01))
	if solos.is_empty():
		return Vector3.INF
	var primero := azar.randi_range(0, solos.size() - 1)
	for margen in range(Config.ORILLA_MARGEN, 0, -1):
		for k in solos.size():
			var ancla: Vector3 = solos[(primero + k) % solos.size()]
			for c: Vector3 in candidatos:
				if orilla[floori(c.x) + floori(c.z) * Config.ANCHO] < margen:
					continue
				var al_ancla := _plano(c, ancla)
				if al_ancla < PAREJA_CERCA.x or al_ancla > PAREJA_CERCA.y:
					continue
				if elegidos.all(func(e: Vector3) -> bool: return e == ancla or _plano(e, c) >= PAREJA_CERCA.y + 1.0):
					return c
	return Vector3.INF


static func _plano(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


## Cuántos parten cerca de otro: uno de cada 4 (con menos de 4, ninguno).
static func parejas(cuantos: int) -> int:
	return cuantos / 4


# Los `cuantos` más separados posible, lejos de la orilla si se puede.
static func _repartir(candidatos: Array[Vector3], orilla: PackedInt32Array, isla: int, cuantos: int) -> Array[Vector3]:
	var elegidos: Array[Vector3] = []
	for margen in range(Config.ORILLA_MARGEN, -1, -1):
		var lejanos := candidatos.filter(func(c: Vector3) -> bool:
			return orilla[floori(c.x) + floori(c.z) * Config.ANCHO] >= margen)
		var separacion := sqrt(isla / float(cuantos))
		var minima := Config.SEPARACION_MINIMA if margen > 0 else 1.0
		while separacion > minima:
			elegidos.clear()
			for c: Vector3 in lejanos:
				if elegidos.all(func(e: Vector3) -> bool: return Vector2(e.x - c.x, e.z - c.z).length() >= separacion):
					elegidos.append(c)
					if elegidos.size() == cuantos:
						return elegidos
			separacion -= 1.0
	return elegidos


## A cuántos bloques (contando las diagonales) está el agua de cada columna.
static func distancia_al_agua(mapa: Mapa) -> PackedInt32Array:
	var lado := Config.ANCHO
	var lejos := PackedInt32Array()
	lejos.resize(lado * lado)
	lejos.fill(-1)
	var cola: Array[int] = []
	for x in lado:
		for z in lado:
			if mapa.altura(x, z) == 0 or mapa.inundada(x, z):
				lejos[x + z * lado] = 0
				cola.append(x + z * lado)
	var k := 0
	while k < cola.size():
		var c := cola[k]
		k += 1
		for dx in [-1, 0, 1]:
			for dz in [-1, 0, 1]:
				var x: int = c % lado + dx
				var z: int = c / lado + dz
				if x >= 0 and x < lado and z >= 0 and z < lado and lejos[x + z * lado] < 0:
					lejos[x + z * lado] = lejos[c] + 1
					cola.append(x + z * lado)
	return lejos
