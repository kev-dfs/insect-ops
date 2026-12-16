extends RefCounted
## Reglas de las armas y las explosiones. No dibuja nada.

const Config = preload("res://scripts/config.gd")
const Mapa = preload("res://scripts/mapa.gd")
const Insecto = preload("res://scripts/insecto.gd")
const Nuevas = preload("res://scripts/habilidades_nuevas.gd")

## CUERPO es el ataque sin arma, distinto para cada insecto.
enum Arma { BAZUCA, METRALLETA, TNT, GRANADA, ESCOPETA, MINA, LANZALLAMAS, AEREO, ESPINA, RAMAZO,
	PINA, GOTA, KAMIKAZE, CUERPO }
const NOMBRES := ["Bazuca", "Metralleta", "Dejar TNT", "Granada", "Escopeta", "Mina", "Lanzallamas",
	"Ataque aéreo", "Espina", "Ramazo", "Piña", "Gota de rocío", "Hormiga kamikaze"]

const BOCA := 0.6  # altura desde la que salen los disparos, sobre las patas


## Desde dónde dispara un insecto.
static func boca(i: Insecto) -> Vector3:
	return i.pos + Vector3.UP * BOCA


class Proyectil:
	var pos: Vector3
	var vel: Vector3
	var tirador: Insecto
	var tiempo := 0.0
	var terminado := false
	var al_agua := false
	var previo: Vector3   # último punto en el aire antes de chocar
	var gota := false     # la gota de rocío vuela igual que el cohete, pero salpica en vez de explotar

	func _init(origen: Vector3, velocidad: Vector3, quien: Insecto = null) -> void:
		pos = origen
		previo = origen
		vel = velocidad
		tirador = quien

	## Avanza. Devuelve el punto de impacto, o null si sigue volando o se perdió.
	func avanzar(delta: float, mapa: Mapa, insectos: Array) -> Variant:
		if terminado:
			return null
		var pasos := maxi(1, ceili(vel.length() * delta / 0.15))
		var dt := delta / pasos
		for n in pasos:
			tiempo += dt
			vel.y -= Config.GRAVEDAD * dt
			previo = pos
			pos += vel * dt
			var impacto := mapa.solido(Vector3i(pos.floor()))
			for i: Insecto in insectos:
				# Al salir no choca con quien disparó.
				# Primero el descarte barato: con 32 insectos se nota.
				if absf(i.pos.x - pos.x) < 1.0 and absf(i.pos.z - pos.z) < 1.0 and i.vivo \
						and (i != tirador or tiempo > 0.3) and i.caja().grow(0.08).has_point(pos):
					impacto = true
			if impacto:
				terminado = true
				return pos
			if mapa.hay_agua(pos) or tiempo > 12.0:
				terminado = true
				al_agua = mapa.hay_agua(pos)
				return null
		return null


## Rebota en lo que toca y explota al cumplirse la mecha.
class Granada:
	var pos: Vector3
	var vel: Vector3
	var tirador: Insecto
	var tiempo := 0.0
	var terminado := false
	var al_agua := false
	var mecha := Config.GRANADA_MECHA
	var pina := false     # la piña: al estallar suelta semillas
	var semilla := false  # una semilla de la piña: mecha corta y estallido chico

	func _init(origen: Vector3, velocidad: Vector3, quien: Insecto = null) -> void:
		pos = origen
		vel = velocidad
		tirador = quien

	## Avanza. Devuelve dónde explota, o null si todavía no.
	func avanzar(delta: float, mapa: Mapa) -> Variant:
		if terminado:
			return null
		var pasos := maxi(1, ceili(vel.length() * delta / 0.12))
		var dt := delta / pasos
		for n in pasos:
			tiempo += dt
			vel.y -= Config.GRAVEDAD * dt
			var apoyada := false
			for eje in 3:
				var nueva := pos
				nueva[eje] += vel[eje] * dt
				var celda := Vector3i(nueva.floor())
				if not mapa.solido(celda):
					pos = nueva
					continue
				apoyada = apoyada or eje == 1
				var rebote := 0.85 if mapa.tipo(celda) == Mapa.GOMA else Config.GRANADA_REBOTE
				if eje == 1 and absf(vel.y) > 2.0:
					vel.x *= 0.75   # cada bote la frena
					vel.z *= 0.75
				vel[eje] *= -rebote
			if apoyada:
				var roce := pow(0.15, dt)   # y en el suelo rueda cada vez menos
				vel.x *= roce
				vel.z *= roce
			if mapa.hay_agua(pos):
				terminado = true
				al_agua = true
				return null
			if tiempo >= mecha:
				terminado = true
				return pos
		return null


## Cuenta las balas de una ráfaga en el tiempo.
class Rafaga:
	var restantes: int = Config.METRALLETA_BALAS
	var _reloj := 0.0

	## Cuántas balas salen en este instante.
	func avanzar(delta: float) -> int:
		var salen := 0
		_reloj -= delta
		while _reloj <= 0.00001 and restantes > 0:
			_reloj += Config.METRALLETA_DURACION / Config.METRALLETA_BALAS
			restantes -= 1
			salen += 1
		return salen


static func velocidad_bazuca(carga: float) -> float:
	return lerpf(Config.BAZUCA_VEL_MIN, Config.BAZUCA_VEL_MAX, clampf(carga, 0.0, 1.0))


## Explosión de la bazuca. `origen` es desde dónde se mide lo que protege (el
## último punto en el aire del cohete). La TNT que alcanza queda encendida en
## mapa.detonadas. Devuelve { borrados, escombros: [[posición, tipo]],
## heridos: [{insecto, dano, causa}], tnt: [dónde estalló TNT] }.
static func explotar(mapa: Mapa, insectos: Array, centro: Vector3, rumbo := Vector3.ZERO,
		origen: Variant = null) -> Dictionary:
	var res := _nada()
	_estallar(mapa, insectos, res, centro, centro if origen == null else origen, rumbo,
		Config.BAZUCA_DANO, Config.BAZUCA_ALCANCE_DANO, Config.BAZUCA_CRATER, "bazuca")
	return res


static func velocidad_granada(carga: float) -> float:
	return lerpf(Config.GRANADA_VEL_MIN, Config.GRANADA_VEL_MAX, clampf(carga, 0.0, 1.0))


static func explotar_granada(mapa: Mapa, insectos: Array, centro: Vector3) -> Dictionary:
	var res := _nada()
	_estallar(mapa, insectos, res, centro, centro, Vector3.ZERO,
		Config.GRANADA_DANO, Config.GRANADA_ALCANCE_DANO, Config.GRANADA_CRATER, "granada")
	return res


## Un tiro de escopeta: fuerte y de cerca. En un bloque hace un hoyo chico.
static func escopetazo(mapa: Mapa, insectos: Array, tirador: Insecto, origen: Vector3,
		direccion: Vector3) -> Dictionary:
	var d := direccion.normalized()
	var golpe := trazar(mapa, insectos, tirador, origen, d, Config.ESCOPETA_ALCANCE)
	var res := _nada()
	res.punto = golpe.punto
	if golpe.insecto != null:
		var victima: Insecto = golpe.insecto
		res.heridos.append({"insecto": victima, "dano": victima.herir(Config.ESCOPETA_DANO), "causa": "escopeta"})
		var hacia := (Vector3(d.x, 0, d.z).normalized() + Vector3.UP * 0.5).normalized()
		victima.empujar(hacia * Config.ESCOPETA_EMPUJE)
	elif golpe.bloque != null:
		for k: Vector3i in mapa.explotar(golpe.punto + d * 0.05, 1.0, 8):
			res.borrados.append(k)
		for k in res.borrados.size():
			res.escombros.append([res.borrados[k], mapa.tipos_borrados[k]])
	return res


## Un tramo del chorro de fuego: quema a los que tiene al frente, los empuja
## suave, prende la madera y enciende la TNT y las minas que ve.
## `parte` es qué fracción del daño total toca en este tramo (1.0: todo de una vez).
## `quemado` guarda, por insecto, el daño pendiente en decimales entre tramos.
static func lanzallamas(mapa: Mapa, insectos: Array, tirador: Insecto, origen: Vector3,
		direccion: Vector3, parte := 1.0, quemado := {}) -> Dictionary:
	var d := direccion.normalized()
	var res := _nada()
	var plano := Vector3(d.x, 0, d.z).normalized()
	for i: Insecto in insectos:
		if not i.vivo or i == tirador or not _quema(mapa, origen, d, i):
			continue
		var debe: float = quemado.get(i, 0.0) + Config.LLAMA_DANO * parte
		var ahora := floori(debe + 0.0001)
		quemado[i] = debe - ahora
		if ahora > 0:
			res.heridos.append({"insecto": i, "dano": i.herir(ahora), "causa": "llamas"})
		# Empujón suave: lo corre sin lanzarlo.
		var hacia_afuera := (i.pos - origen) * Vector3(1, 0, 1)
		var empuje := (plano + hacia_afuera.normalized() * 0.5).normalized()
		i.empujar(empuje * Config.LLAMA_EMPUJE + Vector3.UP * 0.8, Config.LLAMA_EMPUJE * 1.4)
	var largo := Vector3.ONE * Config.LLAMA_ALCANCE
	var desde := Vector3i((origen - largo).floor())
	var hasta := Vector3i((origen + largo).floor())
	for x in range(desde.x, hasta.x + 1):
		for y in range(desde.y, hasta.y + 1):
			for z in range(desde.z, hasta.z + 1):
				var p := Vector3i(x, y, z)
				var t := mapa.tipo(p)
				if (t == Mapa.MADERA or t == Mapa.TNT or mapa.minas.has(p)) \
						and _en_la_llama(mapa, origen, d, Vector3(p) + Vector3.ONE * 0.5, 0.0, p):
					if t == Mapa.MADERA:
						mapa.incendiar(p)
					else:
						mapa.encender(p)
	return res


# ¿La llama le llega a algo del cuerpo (pies, centro o cabeza)? Así no se escapa por poco.
static func _quema(mapa: Mapa, origen: Vector3, d: Vector3, i: Insecto) -> bool:
	var centro := i.caja().get_center()
	for alto in [0.0, 0.3, -0.25]:
		if _en_la_llama(mapa, origen, d, centro + Vector3.UP * alto, 0.3):
			return true
	return false


# ¿El fuego alcanza `punto`? Tiene que estar cerca, al frente y sin nada antes
# (salvo el propio bloque `propio`).
static func _en_la_llama(mapa: Mapa, origen: Vector3, d: Vector3, punto: Vector3, holgura: float,
		propio: Variant = null) -> bool:
	var hacia := punto - origen
	var largo := hacia.length()
	if largo > Config.LLAMA_ALCANCE + holgura or (largo > 1.3 and d.angle_to(hacia) > Config.LLAMA_APERTURA) \
			or (largo > 0.1 and d.angle_to(hacia) > 1.4):
		return false
	var golpe := mapa.rayo(origen, hacia, maxf(largo - holgura, 0.0))
	return golpe.is_empty() or (propio != null and golpe.bloque == propio)


## Hasta dónde llega la llama antes de chocar con un bloque.
static func largo_llama(mapa: Mapa, origen: Vector3, direccion: Vector3) -> float:
	var golpe := mapa.rayo(origen, direccion, Config.LLAMA_ALCANCE)
	return Config.LLAMA_ALCANCE if golpe.is_empty() else origen.distance_to(golpe.punto)


## Deja una mina; se arma cuando termina el turno.
static func poner_mina(mapa: Mapa, celda: Vector3i, dueno: Insecto) -> void:
	mapa.minas[celda] = {"armada": false, "dueno": dueno}


static func armar_minas(mapa: Mapa) -> void:
	for p: Vector3i in mapa.minas:
		mapa.minas[p].armada = true


## Arma una mina recién dejada. El insecto que la dejó (`quien`) no la hace saltar hasta que se aleja.
static func armar_mina(mapa: Mapa, celda: Vector3i, quien: Insecto) -> void:
	if mapa.minas.has(celda):
		mapa.minas[celda].armada = true
		mapa.minas[celda].ignora = quien


## Las minas armadas con alguien encima quedan en mapa.detonadas.
static func revisar_minas(mapa: Mapa, insectos: Array) -> void:
	for p: Vector3i in mapa.minas:
		if not mapa.minas[p].armada or p in mapa.detonadas:
			continue
		var mina: Dictionary = mapa.minas[p]
		var encima := func(i: Insecto) -> bool:
			return i.vivo and Vector2(i.pos.x - p.x - 0.5, i.pos.z - p.z - 0.5).length() <= Config.MINA_SENSOR \
				and absf(i.pos.y - p.y) <= 1.5
		var ignorado = mina.get("ignora")
		if ignorado != null and not encima.call(ignorado):
			mina.erase("ignora")   # ya se alejó quien la dejó: desde ahora también lo alcanza
			ignorado = null
		if insectos.any(func(i: Insecto) -> bool: return i != ignorado and encima.call(i)):
			mapa.encender(p)


## Las bombas de un ataque aéreo sobre `centro`, en línea hacia `rumbo`:
## [{ espera, pos, vel }], en orden de salida.
static func bombas_aereas(mapa: Mapa, centro: Vector3, rumbo: Vector2) -> Array:
	var d := Vector3(rumbo.x, 0.0, rumbo.y).normalized()
	var inicio := centro - d * Config.AEREO_ENTRADA
	var bombas := []
	for k in Config.AEREO_BOMBAS:
		var blanco := blanco_aereo(mapa, centro, d, k)
		var caida := sqrt(2.0 * maxf(Config.AEREO_ALTURA - blanco.y, 1.0) / Config.GRAVEDAD)
		var sale := blanco - d * Config.AEREO_VELOCIDAD * caida
		sale.y = Config.AEREO_ALTURA
		var espera := maxf(Vector3(sale.x - inicio.x, 0, sale.z - inicio.z).dot(d) / Config.AEREO_VELOCIDAD, 0.0)
		bombas.append({"espera": espera, "pos": sale, "vel": d * Config.AEREO_VELOCIDAD})
	bombas.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.espera < b.espera)
	return bombas


## Dónde apunta la bomba número `k`: sobre el terreno (o el agua).
static func blanco_aereo(mapa: Mapa, centro: Vector3, d: Vector3, k: int) -> Vector3:
	var p := centro + d * (k - (Config.AEREO_BOMBAS - 1) / 2.0) * Config.AEREO_SEPARACION
	p.y = maxf(mapa.altura(floori(p.x), floori(p.z)), Config.NIVEL_AGUA)
	return p


## `origen` es el último punto en el aire de la bomba: desde ahí se mide lo que protege.
## `recibido` junta lo que ya le quitó este ataque a cada insecto, para respetar el tope.
static func explotar_bomba(mapa: Mapa, insectos: Array, centro: Vector3, origen: Variant = null,
		recibido: Variant = null) -> Dictionary:
	var res := _nada()
	_estallar(mapa, insectos, res, centro, centro if origen == null else origen, Vector3.ZERO,
		Config.AEREO_DANO, Config.AEREO_ALCANCE_DANO, Config.AEREO_CRATER, "aereo", Config.BAZUCA_EMPUJE,
		recibido)
	return res


## ¿El ataque sin arma de `yo` llega a `otro`?
static func alcanza(yo: Insecto, otro: Insecto) -> bool:
	var baja: float = Config.PICADA_BAJA if yo.tipo == Config.Tipo.LIBELULA else 1.2
	var dy := otro.pos.y - yo.pos.y
	return Vector2(otro.pos.x - yo.pos.x, otro.pos.z - yo.pos.z).length() <= Config.ATAQUE_ALCANCE \
		and dy >= -baja and dy <= 1.2


## A quién le pegaría `yo` mirando hacia `frente`: el rival a mano que más tiene
## al frente, o null.
static func objetivo_cuerpo(insectos: Array, yo: Insecto, frente: Vector2) -> Insecto:
	var mejor: Insecto = null
	var puntaje := INF
	for i: Insecto in insectos:
		if not i.vivo or i.equipo == yo.equipo or not alcanza(yo, i):
			continue
		var hacia := Vector2(i.pos.x - yo.pos.x, i.pos.z - yo.pos.z)
		var angulo := 0.0 if hacia.length() < 0.7 else absf(frente.angle_to(hacia))
		if angulo <= 1.4 and hacia.length() + angulo < puntaje:
			puntaje = hacia.length() + angulo
			mejor = i
	return mejor


## Con `mapa`, los insectos nuevos hacen además lo suyo (trizar, envenenar, pegar o prender).
static func atacar_cuerpo(yo: Insecto, victima: Insecto, mapa: Mapa = null) -> Dictionary:
	var res := _nada()
	res.heridos.append({"insecto": victima, "dano": victima.herir(Config.ATAQUE_DANO[yo.tipo]),
		"causa": Config.NOMBRES_ATAQUE[yo.tipo].to_lower()})
	Nuevas.efecto_ataque(yo, victima, mapa)
	var lejos := Vector3(victima.pos.x - yo.pos.x, 0.0, victima.pos.z - yo.pos.z)
	if lejos.length() < 0.1:
		lejos = Vector3.RIGHT
	var direccion: Vector3 = (lejos.normalized() + Vector3.UP * Config.ATAQUE_ELEVACION[yo.tipo]).normalized()
	if Config.ATAQUE_EMPUJE[yo.tipo] > 0.0:   # la tela de la araña no lo mueve
		victima.empujar(direccion * Config.ATAQUE_EMPUJE[yo.tipo])
	if yo.tipo == Config.Tipo.LIBELULA:
		yo.volando = 0.0   # se deja caer
	return res


## Espina: un tiro recto y certero, lejos. Le pega al primer insecto en la línea; contra un bloque
## solo lo triza. Devuelve lo mismo que una explosión, más `punto` (dónde pegó).
static func espinazo(mapa: Mapa, insectos: Array, tirador: Insecto, origen: Vector3, direccion: Vector3) -> Dictionary:
	var d := direccion.normalized()
	var golpe := trazar(mapa, insectos, tirador, origen, d, Config.ESPINA_ALCANCE)
	var res := _nada()
	res.punto = golpe.punto
	if golpe.insecto != null:
		var victima: Insecto = golpe.insecto
		res.heridos.append({"insecto": victima, "dano": victima.herir(Config.ESPINA_DANO), "causa": "espina"})
		victima.empujar((Vector3(d.x, 0, d.z).normalized() + Vector3.UP * 0.3).normalized() * Config.ESPINA_EMPUJE)
	elif golpe.bloque != null:
		for k: Vector3i in mapa.explotar(golpe.punto + d * 0.05, 0.6, 4):
			res.borrados.append(k)
		for k in res.borrados.size():
			res.escombros.append([res.borrados[k], mapa.tipos_borrados[k]])
	return res


## Ramazo: un palo al insecto pegado a ti. Quita poco pero lo lanza lejos y alto.
static func ramazo(yo: Insecto, victima: Insecto) -> Dictionary:
	var res := _nada()
	res.heridos.append({"insecto": victima, "dano": victima.herir(Config.RAMAZO_DANO), "causa": "ramazo"})
	var lejos := Vector3(victima.pos.x - yo.pos.x, 0.0, victima.pos.z - yo.pos.z)
	if lejos.length() < 0.1:
		lejos = Vector3.RIGHT
	victima.empujar((lejos.normalized() + Vector3.UP * Config.RAMAZO_ELEVACION).normalized() * Config.RAMAZO_EMPUJE)
	return res


## El que queda fuera en tierra explota.
static func explosion_muerte(mapa: Mapa, insectos: Array, centro: Vector3) -> Dictionary:
	var res := _nada()
	_estallar(mapa, insectos, res, centro, centro, Vector3.ZERO,
		Config.MUERTE_DANO, Config.MUERTE_ALCANCE, Config.MUERTE_CRATER, "muerte")
	return res


## Estalla la siguiente TNT encendida. `eslabon` es cuántas van antes en la
## cadena: mientras más, más fuerte.
static func estallar_tnt(mapa: Mapa, insectos: Array, eslabon := 0) -> Dictionary:
	var res := _nada()
	if mapa.detonadas.is_empty():
		return res
	var p: Vector3i = mapa.detonadas.pop_front()
	var centro := Vector3(p) + Vector3.ONE * 0.5
	if mapa.minas.has(p):
		mapa.minas.erase(p)
		_estallar(mapa, insectos, res, centro, centro, Vector3.ZERO,
			Config.MINA_DANO, Config.MINA_ALCANCE, Config.BAZUCA_CRATER, "mina")
		return res
	mapa.poner(p, Mapa.AIRE)
	var extra := extra_de_cadena(eslabon)
	res.tnt.append(centro)
	_estallar(mapa, insectos, res, centro, centro, Vector3.ZERO, roundi(Config.TNT_DANO * (1.0 + extra)),
		Config.TNT_ALCANCE + extra, Config.BAZUCA_CRATER + extra * 0.6, "tnt",
		Config.TNT_EMPUJE * (1.0 + extra * 0.25))
	return res


static func extra_de_cadena(eslabon: int) -> float:
	return minf(eslabon * Config.TNT_CADENA_EXTRA, Config.TNT_CADENA_TOPE)


## El turno del fuego: quema al que lo está tocando y después avanza. La TNT que
## alcanza queda en mapa.detonadas.
static func avanzar_fuego(mapa: Mapa, insectos: Array) -> Dictionary:
	var res := _nada()
	if mapa.fuego.is_empty():
		return res
	for i: Insecto in insectos:
		if not i.vivo:
			continue
		var caja := i.caja().grow(0.15)
		if mapa.fuego.keys().any(func(p: Vector3i) -> bool: return caja.intersects(AABB(Vector3(p), Vector3.ONE))):
			res.heridos.append({"insecto": i, "dano": i.herir(Config.FUEGO_DANO), "causa": "fuego"})
	for p: Vector3i in mapa.arder():
		res.borrados.append(p)
		res.escombros.append([p, Mapa.MADERA])
	return res


## Toda la cadena de una vez, sin la pausa entre una y otra.
static func encadenar(mapa: Mapa, insectos: Array) -> Dictionary:
	var res := _nada()
	var eslabon := 0
	while not mapa.detonadas.is_empty():
		var parte := estallar_tnt(mapa, insectos, eslabon)
		for clave: String in res:
			res[clave].append_array(parte[clave])
		eslabon += 1
	return res


## En qué celda quedaría la TNT al dejarla mirando hacia `direccion`: pegada al
## bloque que se apunta, o en el aire (y cae). null si ahí no se puede.
static func lugar_tnt(mapa: Mapa, insectos: Array, origen: Vector3, direccion: Vector3) -> Variant:
	var d := direccion.normalized()
	var golpe := mapa.rayo(origen, d, Config.TNT_PONER_ALCANCE)
	var celda := Vector3i((origen + d * Config.TNT_PONER_ALCANCE).floor()) if golpe.is_empty() \
		else (golpe.bloque + golpe.normal) as Vector3i
	if not mapa.dentro(celda) or mapa.solido(celda) or hay_insecto(insectos, celda) \
			or mapa.hay_agua(Vector3(celda) + Vector3.ONE * 0.5):
		return null
	return celda


## ¿Algún insecto vivo ocupa parte de esa celda?
static func hay_insecto(insectos: Array, celda: Vector3i) -> bool:
	var caja := AABB(Vector3(celda), Vector3.ONE)
	return insectos.any(func(i: Insecto) -> bool: return (i.vivo or i.por_explotar) and i.caja().intersects(caja))


## La piña: un estallido chico y PINA_SEMILLAS semillas que salen en estrella (siempre igual, para
## que en red todos calculen lo mismo). Devuelve el resultado con `semillas`: granadas listas para volar.
static func explotar_pina(mapa: Mapa, insectos: Array, centro: Vector3, tirador: Insecto) -> Dictionary:
	var res := _nada()
	_estallar(mapa, insectos, res, centro, centro, Vector3.ZERO,
		Config.PINA_DANO, Config.PINA_ALCANCE_DANO, Config.PINA_CRATER, "pina")
	res.semillas = []
	for k in Config.PINA_SEMILLAS:
		var a := TAU * k / Config.PINA_SEMILLAS + 0.4
		var v := Vector3(cos(a), 0.0, sin(a)) * Config.SEMILLA_VEL + Vector3.UP * Config.SEMILLA_VEL
		var s := Granada.new(centro + Vector3.UP * 0.4, v, tirador)
		s.semilla = true
		s.mecha = Config.SEMILLA_MECHA + k * 0.12   # una tras otra: se oye el rosario
		res.semillas.append(s)
	return res


static func explotar_semilla(mapa: Mapa, insectos: Array, centro: Vector3) -> Dictionary:
	var res := _nada()
	_estallar(mapa, insectos, res, centro, centro, Vector3.ZERO,
		Config.SEMILLA_DANO, Config.SEMILLA_ALCANCE_DANO, Config.SEMILLA_CRATER, "pina")
	return res


## La gota de rocío: no daña ni rompe; empuja fuerte a los que alcanza (más mientras más cerca)
## y apaga el fuego. Devuelve el resultado con `empujados` y `apagados`.
static func salpicar(mapa: Mapa, insectos: Array, centro: Vector3) -> Dictionary:
	var res := _nada()
	res.empujados = []
	res.apagados = 0
	for i: Insecto in insectos:
		if not i.vivo:
			continue
		var caja := i.caja()
		var fuerza := 1.0 - centro.distance_to(centro.clamp(caja.position, caja.end)) / Config.GOTA_ALCANCE
		if fuerza <= 0.0 or mapa.deja_pasar(centro, caja.get_center()) <= 0.0:
			continue
		var lejos := caja.get_center() - centro
		lejos.y = 0.0
		if lejos.length() < 0.1:
			lejos = Vector3.RIGHT.rotated(Vector3.UP, fmod(i.pos.x * 7.3 + i.pos.z * 3.1, TAU))
		i.empujar((lejos.normalized() + Vector3.UP * 0.6).normalized() * Config.GOTA_EMPUJE * lerpf(0.4, 1.0, fuerza))
		i.mojado = true   # su próximo turno: sin Q ni estamina
		res.empujados.append(i)
	for p: Vector3i in mapa.fuego.keys():
		if (Vector3(p) + Vector3.ONE * 0.5).distance_to(centro) <= Config.GOTA_APAGA:
			mapa.fuego.erase(p)
			res.apagados += 1
	return res


static func explotar_kamikaze(mapa: Mapa, insectos: Array, centro: Vector3) -> Dictionary:
	var res := _nada()
	_estallar(mapa, insectos, res, centro, centro, Vector3.ZERO,
		Config.KAMIKAZE_DANO, Config.KAMIKAZE_ALCANCE_DANO, Config.KAMIKAZE_CRATER, "kamikaze")
	return res


## La hormiga kamikaze: camina sola en línea recta, sube escalones de un bloque y cae por las
## orillas. Explota al tocar un insecto, al toparse con un muro de dos bloques o al acabarse su tiempo.
class Kamikaze:
	var pos: Vector3
	var rumbo: Vector3     # en el plano, largo 1
	var vel_y := 0.0
	var tirador: Insecto
	var tiempo := 0.0
	var terminado := false
	var al_agua := false

	func _init(origen: Vector3, hacia: Vector3, quien: Insecto = null) -> void:
		pos = origen
		rumbo = Vector3(hacia.x, 0.0, hacia.z).normalized()
		if rumbo.length() < 0.5:
			rumbo = Vector3.FORWARD
		tirador = quien

	## Avanza. Devuelve dónde explota, o null si sigue caminando (o se ahogó).
	func avanzar(delta: float, mapa: Mapa, insectos: Array) -> Variant:
		if terminado:
			return null
		var pasos := maxi(1, ceili(delta / 0.02))
		var dt := delta / pasos
		for n in pasos:
			tiempo += dt
			# Cae si no hay suelo bajo las patas.
			var bajo := Vector3i(floori(pos.x), floori(pos.y - 0.05), floori(pos.z))
			if mapa.solido(bajo) and vel_y <= 0.0:
				vel_y = 0.0
				pos.y = floorf(pos.y - 0.05) + 1.001
			else:
				vel_y -= Config.GRAVEDAD * dt
				pos.y += vel_y * dt
			# Camina: un escalón lo sube; dos lo frenan y explota ahí.
			var frente := pos + rumbo * (Config.KAMIKAZE_VEL * dt + 0.2)
			var pie := Vector3i(floori(frente.x), floori(pos.y + 0.05), floori(frente.z))
			if mapa.solido(pie):
				if mapa.solido(pie + Vector3i.UP) or vel_y < -3.0:
					terminado = true
					return pos + Vector3.UP * 0.3
				pos.y = pie.y + 1.001   # sube el escalón y queda encima, no al borde
				pos += rumbo * 0.3
				vel_y = 0.0
			pos += rumbo * Config.KAMIKAZE_VEL * dt
			if mapa.hay_agua(pos) or pos.y < -2.0:
				terminado = true
				al_agua = true
				return null
			for i: Insecto in insectos:
				if i.vivo and (i != tirador or tiempo > 0.8) and i.caja().grow(0.15).has_point(pos + Vector3.UP * 0.2):
					terminado = true
					return pos + Vector3.UP * 0.3
			if tiempo >= Config.KAMIKAZE_TIEMPO:
				terminado = true
				return pos + Vector3.UP * 0.3
		return null


static func _nada() -> Dictionary:
	return {"borrados": [], "escombros": [], "heridos": [], "tnt": []}


static func _estallar(mapa: Mapa, insectos: Array, res: Dictionary, centro: Vector3, origen: Vector3,
		rumbo: Vector3, dano_maximo: int, alcance: float, crater: float, causa: String,
		empuje: float = Config.BAZUCA_EMPUJE, recibido: Variant = null) -> void:
	# Primero el daño: los bloques que se van a romper todavía protegen.
	for i: Insecto in insectos:
		if not i.vivo and not i.por_explotar:
			continue
		var caja := i.caja()
		var cerca := centro.clamp(caja.position, caja.end)
		var fuerza := 1.0 - centro.distance_to(cerca) / alcance
		if fuerza <= 0.0:
			continue
		fuerza *= mapa.deja_pasar(origen, caja.get_center())
		var dano := roundi(dano_maximo * fuerza)
		if recibido != null:
			dano = mini(dano, Config.AEREO_TOPE - recibido.get(i, 0))
			recibido[i] = recibido.get(i, 0) + dano
		if dano > 0 and i.vivo:
			dano = i.herir(dano)
			res.heridos.append({"insecto": i, "dano": dano, "causa": causa})
		if fuerza <= 0.0:
			continue
		# Lo lanza alejándolo de la explosión, siempre un poco hacia arriba.
		var lejos := caja.get_center() - centro
		lejos.y = 0.0
		if lejos.length() < 0.1:
			lejos = Vector3(rumbo.x, 0.0, rumbo.z)
		if lejos.length() < 0.1:
			# Justo encima: sale para algún lado, no solo hacia arriba.
			lejos = Vector3.RIGHT.rotated(Vector3.UP, fmod(i.pos.x * 7.3 + i.pos.z * 3.1 + i.equipo, TAU))
		if causa == "tnt":
			# Hasta el que está al borde del estallido pega un buen salto.
			var direccion := (lejos.normalized() + Vector3.UP * Config.TNT_ELEVACION).normalized()
			i.empujar(direccion * empuje * lerpf(0.5, 1.0, fuerza), Config.TNT_VEL_TOPE)
		else:
			var direccion := (lejos.normalized() + Vector3.UP * 0.9).normalized()
			i.empujar(direccion * empuje * fuerza)
	var borrados := mapa.explotar(centro, crater, Config.balas_de(dano_maximo))
	for k in borrados.size():
		res.borrados.append(borrados[k])
		res.escombros.append([borrados[k], mapa.tipos_borrados[k]])


## Desvía un poco una dirección.
static func dispersar(direccion: Vector3, azar: RandomNumberGenerator) -> Vector3:
	var d := direccion.normalized()
	var lado := d.cross(Vector3.UP if absf(d.y) < 0.9 else Vector3.RIGHT).normalized()
	var angulo := azar.randf() * TAU
	var cuanto := sqrt(azar.randf()) * Config.METRALLETA_DISPERSION
	return d.rotated(lado.rotated(d, angulo).normalized(), cuanto)   # el eje tiene que medir 1 exacto


## Lo primero que encuentra una línea de tiro: bloque o insecto. Devuelve
## { punto, insecto (o null), bloque (o null) }.
static func trazar(mapa: Mapa, insectos: Array, tirador: Insecto, origen: Vector3,
		direccion: Vector3, largo := 80.0) -> Dictionary:
	var d := direccion.normalized()
	var res := {"punto": origen + d * largo, "insecto": null, "bloque": null}
	var mejor := largo
	var golpe := mapa.rayo(origen, d, largo)
	if not golpe.is_empty():
		mejor = golpe.distancia
		res.punto = golpe.punto
		res.bloque = golpe.bloque
	for i: Insecto in insectos:
		if not i.vivo or i == tirador:
			continue
		var toque: Variant = i.caja().intersects_segment(origen, origen + d * mejor)
		if toque != null:
			mejor = origen.distance_to(toque)
			res.punto = toque
			res.insecto = i
			res.bloque = null
	return res


## Una bala. Aplica el daño y devuelve lo que tocó, con `roto` si rompió un bloque.
static func bala(mapa: Mapa, insectos: Array, tirador: Insecto, origen: Vector3, direccion: Vector3) -> Dictionary:
	var res := trazar(mapa, insectos, tirador, origen, direccion, Config.METRALLETA_ALCANCE)
	res.roto = false
	res.dano = 0
	if res.insecto != null:
		res.dano = res.insecto.herir(Config.METRALLETA_DANO)
	elif res.bloque != null:
		res.tipo = mapa.tipo(res.bloque)
		var encendidas := mapa.detonadas.size()
		res.roto = mapa.golpear(res.bloque)
		res.encendio = mapa.detonadas.size() > encendidas
	return res
