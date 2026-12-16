extends RefCounted
## Habilidades, ataques y efectos de los insectos nuevos: termita, abeja, araña y luciérnaga.
## No dibuja nada. Los insectos van sin tipo (`i`) para no cargar insecto.gd dos veces.
##
## Efectos que duran más de un turno (campos de Insecto):
## - veneno: turnos que quedan; pierde VENENO_DANO al empezar cada uno.
## - pegado: en su próximo turno no camina ni salta.
## - encandilado: su próximo turno dura DESTELLO_MENOS segundos menos.
## - mojado (la gota de rocío): en su próximo turno no tiene Q ni estamina.

const Config = preload("res://scripts/config.gd")
const Mapa = preload("res://scripts/mapa.gd")

const NUEVOS := [Config.Tipo.TERMITA, Config.Tipo.ABEJA, Config.Tipo.ARANA, Config.Tipo.LUCIERNAGA]
const BLANDOS := [Mapa.PASTO, Mapa.TIERRA, Mapa.ARENA, Mapa.MADERA]
const Insecto_RADIO := 0.3   # el mismo RADIO de insecto.gd


static func es_nuevo(tipo: int) -> bool:
	return tipo in NUEVOS


## La habilidad (Q) de un insecto nuevo. Devuelve false si no se pudo (y no se gasta).
## `insectos` hace falta para el destello. Deja en `i.resultado_habilidad` lo que pasó.
static func usar(i, mapa: Mapa, insectos: Array, frente: Vector2, inclinacion: float) -> bool:
	i.resultado_habilidad = {}
	match i.tipo:
		Config.Tipo.TERMITA:
			return roer(i, mapa, frente)
		Config.Tipo.ABEJA:
			return rasante(i, mapa, frente)
		Config.Tipo.ARANA:
			return tela(i, mapa, frente, inclinacion)
		Config.Tipo.LUCIERNAGA:
			return destello(i, mapa, insectos)
	return false


# --- Termita: Roer ---

## Las celdas al frente, a la altura de sus pies, por el eje que más mira.
static func celdas_al_frente(i, frente: Vector2, largo: int) -> Array[Vector3i]:
	var paso := Vector3i(int(signf(frente.x)), 0, 0) if absf(frente.x) > absf(frente.y) \
		else Vector3i(0, 0, int(signf(frente.y)))
	if paso == Vector3i.ZERO:
		paso = Vector3i(0, 0, -1)
	var celda := Vector3i(floori(i.pos.x), floori(i.pos.y + 0.1), floori(i.pos.z))
	var res: Array[Vector3i] = []
	for k in range(1, largo + 1):
		res.append(celda + paso * k)
	return res


## Lo que se comería: los bloques blandos al frente (a la altura de sus pies y el de
## encima, para abrir un paso), hasta el primero duro o hasta ROER_LARGO bloques.
static func que_roeria(i, mapa: Mapa, frente: Vector2) -> Array[Vector3i]:
	var res: Array[Vector3i] = []
	for c in celdas_al_frente(i, frente, Config.ROER_LARGO):
		if not mapa.tipo(c) in BLANDOS and mapa.tipo(c) != Mapa.AIRE:
			break
		for p in [c, c + Vector3i.UP]:
			if mapa.tipo(p) in BLANDOS and res.size() < Config.ROER_LARGO:
				res.append(p)
		if res.size() >= Config.ROER_LARGO:
			break
	return res


static func roer(i, mapa: Mapa, frente: Vector2) -> bool:
	if not i.en_suelo:
		return false
	var comidos := que_roeria(i, mapa, frente)
	if comidos.is_empty():
		return false
	var madera := 0
	for c in comidos:
		if mapa.tipo(c) == Mapa.MADERA:
			madera += 1
		mapa.fuego.erase(c)
		mapa.poner(c, Mapa.AIRE)
	var cura := mini(madera * Config.ROER_CURA, Config.ROER_CURA_TOPE)
	cura = mini(cura, Config.vida_de(i.tipo) - i.vida)
	cura = maxi(cura, 0)
	i.vida += cura
	i.resultado_habilidad = {"comidos": comidos.size(), "cura": cura}
	return true


# --- Abeja: Vuelo rasante ---

static func rasante(i, _mapa: Mapa, frente: Vector2) -> bool:
	var d := Vector3(frente.x, 0, frente.y)
	if d.length() < 0.01:
		return false
	i.rasante_dir = d.normalized()
	i.rasante = Config.RASANTE_LARGO
	i.en_suelo = false
	i.vel = Vector3.ZERO
	i.volando = 0.0
	return true


# --- Araña: Tela ---

## Hacia dónde mira en 3D, con `inclinacion` en radianes (+ arriba).
static func mirada(frente: Vector2, inclinacion: float) -> Vector3:
	var f := frente.normalized() if frente.length() > 0.01 else Vector2(0, -1)
	return Vector3(f.x * cos(inclinacion), sin(inclinacion), f.y * cos(inclinacion)).normalized()


## El camino de la tela: por el hilo hasta la pared, sube pegada a ella y queda arriba.
## Vacío si no hay dónde engancharse. El último punto es donde queda parada.
static func ruta_tela(i, mapa: Mapa, frente: Vector2, inclinacion: float) -> Array:
	var ojo: Vector3 = i.pos + Vector3.UP * 0.5
	var d := mirada(frente, inclinacion)
	var golpe := mapa.rayo(ojo, d, Config.TELA_LARGO)
	if golpe.is_empty():
		return []
	i.tela_ancla = golpe.punto   # donde quedó pegado el hilo (para dibujarlo)
	var destino: Variant = destino_tela(i, mapa, frente, inclinacion)
	if destino == null:
		return []
	# Junto a la pared, con los pies donde llegó el hilo (sin meterse en el bloque).
	var junto: Vector3 = golpe.punto - d * (Insecto_RADIO + 0.05) - Vector3.UP * 0.5
	junto.y = minf(junto.y, (destino as Vector3).y)
	return [junto, Vector3(junto.x, destino.y + 0.05, junto.z), destino]


## Dónde quedaría parada al tirar la tela, o null si no hay dónde engancharse.
static func destino_tela(i, mapa: Mapa, frente: Vector2, inclinacion: float) -> Variant:
	var ojo: Vector3 = i.pos + Vector3.UP * 0.5
	var golpe := mapa.rayo(ojo, mirada(frente, inclinacion), Config.TELA_LARGO)
	if golpe.is_empty():
		return null
	var bloque: Vector3i = golpe.bloque
	# Sube por la pared hasta 3 bloques para quedar arriba (así trepa muros).
	for alto in range(0, 4):
		var encima := bloque + Vector3i(0, alto + 1, 0)
		if not mapa.solido(encima):
			if not mapa.solido(encima + Vector3i.UP):
				return Vector3(encima.x + 0.5, encima.y + 0.001, encima.z + 0.5)
			break   # hay aire, pero no cabe parada
	# Si no hay arriba, al lado del bloque, por donde llegó el hilo.
	var lado: Vector3i = bloque + golpe.normal
	if golpe.normal != Vector3i.ZERO and not mapa.solido(lado) and not mapa.solido(lado + Vector3i.UP):
		return Vector3(lado.x + 0.5, lado.y + 0.001, lado.z + 0.5)
	return null


static func tela(i, mapa: Mapa, frente: Vector2, inclinacion: float) -> bool:
	var ruta := ruta_tela(i, mapa, frente, inclinacion)
	if ruta.is_empty():
		return false
	i.tela_ruta = ruta
	i.en_suelo = false
	i.vel = Vector3.ZERO
	i.volando = 0.0
	i.resultado_habilidad = {"destino": ruta[-1]}
	return true


# --- Luciérnaga: Destello ---

## ¿Se ven? Nada sólido entre los dos (a la altura de los ojos).
static func se_ven(mapa: Mapa, a: Vector3, b: Vector3) -> bool:
	var desde := a + Vector3.UP * 0.5
	var hasta := b + Vector3.UP * 0.5
	var golpe := mapa.rayo(desde, hasta - desde, desde.distance_to(hasta))
	return golpe.is_empty() or golpe.distancia >= desde.distance_to(hasta) - 0.05


## Los rivales que quedarían encandilados.
static func a_encandilar(i, mapa: Mapa, insectos: Array) -> Array:
	return insectos.filter(func(o) -> bool:
		return o.vivo and o.equipo != i.equipo and o.pos.distance_to(i.pos) <= Config.DESTELLO_ALCANCE \
			and se_ven(mapa, i.pos, o.pos))


static func destello(i, mapa: Mapa, insectos: Array) -> bool:
	var tocados := a_encandilar(i, mapa, insectos)
	for o in tocados:
		o.encandilado = true
	i.resultado_habilidad = {"encandilados": tocados}
	return true


# --- Movimiento (lo llama Insecto.avanzar) ---

## Mueve al insecto si va en vuelo rasante o tirado por la tela. true si se encargó.
static func mover(i, delta: float, mapa: Mapa) -> bool:
	if i.rasante > 0.0:
		var antes: Vector3 = i.pos
		var paso: Vector3 = i.rasante_dir * Config.RASANTE_VEL * delta
		i.vel = i.rasante_dir * Config.RASANTE_VEL
		for eje in [0, 2]:
			i._mover(mapa, eje, paso[eje])
		i.rasante -= Config.RASANTE_VEL * delta
		# Si chocó con algo, se detiene ahí.
		if i.pos.distance_to(antes) < paso.length() * 0.5 or i.rasante <= 0.0:
			terminar_movimiento(i)
		return true
	if not i.tela_ruta.is_empty():
		var destino: Vector3 = i.tela_ruta[0]
		var falta: Vector3 = destino - i.pos
		var paso := Config.TELA_VEL * delta
		if falta.length() <= paso:
			i.pos = destino
			i.tela_ruta.remove_at(0)
			if i.tela_ruta.is_empty():
				terminar_movimiento(i)
		else:
			i.pos += falta.normalized() * paso
			i.vel = falta.normalized() * Config.TELA_VEL
		return true
	return false


static func moviendose(i) -> bool:
	return i.rasante > 0.0 or not i.tela_ruta.is_empty()


static func terminar_movimiento(i) -> void:
	i.rasante = 0.0
	i.tela_ruta = []
	i.vel = Vector3.ZERO
	i.en_suelo = false
	i._altura_salida = i.pos.y   # la caída se cuenta desde aquí: llegar no duele


# --- Ataques sin arma ---

## Lo que hace el ataque sin arma de un insecto nuevo, además del daño.
static func efecto_ataque(yo, victima, mapa: Mapa) -> void:
	if mapa == null:
		return
	match yo.tipo:
		Config.Tipo.TERMITA:
			# Mordisco: triza los bloques alrededor del rival.
			var c := Vector3i(floori(victima.pos.x), floori(victima.pos.y + 0.1), floori(victima.pos.z))
			for dx in [-1, 0, 1]:
				for dz in [-1, 0, 1]:
					for dy in [0, 1]:
						var p: Vector3i = c + Vector3i(dx, dy, dz)
						if p == c or not mapa.solido(p) or mapa.tipo(p) == Mapa.TNT:
							continue
						for k in Config.MORDISCO_BALAS:
							if mapa.golpear(p):
								break
		Config.Tipo.ABEJA:
			if victima.vivo:
				victima.veneno = Config.VENENO_TURNOS   # se renueva, no se suma
		Config.Tipo.ARANA:
			if victima.vivo:
				victima.pegado = true
		Config.Tipo.LUCIERNAGA:
			var c := Vector3i(floori(victima.pos.x), floori(victima.pos.y + 0.1), floori(victima.pos.z))
			var r := Config.CHISPAZO_ALCANCE
			for dx in range(-r, r + 1):
				for dz in range(-r, r + 1):
					for dy in range(-1, 3):
						mapa.incendiar(c + Vector3i(dx, dy, dz))


# --- Al empezar un turno (lo llama Partida) ---

## Aplica el veneno y devuelve lo que pasó: { veneno: daño, encandilado: bool, pegado: bool }.
static func empezar_turno(i) -> Dictionary:
	var res := {"veneno": 0, "encandilado": i.encandilado, "pegado": i.pegado, "mojado": i.mojado}
	if i.veneno > 0 and i.vivo:
		res.veneno = i.herir(Config.VENENO_DANO)
		i.veneno -= 1
	return res


## Al terminar su turno se le pasan el pegado y el encandilado.
static func terminar_turno(i) -> void:
	i.pegado = false
	i.encandilado = false
	i.mojado = false


## Los efectos que tiene, en palabras cortas, para la tarjeta del turno.
static func efectos(i) -> Array[String]:
	var res: Array[String] = []
	if i.veneno > 0:
		res.append("Envenenado (%d)" % i.veneno)
	if i.pegado:
		res.append("Pegado")
	if i.encandilado:
		res.append("Encandilado")
	if i.mojado:
		res.append("Mojado")
	return res


# --- Luciérnaga: minas y TNT a la vista ---

## Las celdas con minas o TNT a menos de LUZ_ALCANCE de alguna luciérnaga en juego.
static func iluminadas(mapa: Mapa, insectos: Array) -> Array[Vector3i]:
	var luces := insectos.filter(func(o) -> bool: return o.vivo and o.tipo == Config.Tipo.LUCIERNAGA)
	var res: Array[Vector3i] = []
	if luces.is_empty():
		return res
	var celdas: Array = mapa.tnts.keys() + mapa.minas.keys()
	for c: Vector3i in celdas:
		var centro := Vector3(c) + Vector3.ONE * 0.5
		if luces.any(func(o) -> bool: return o.pos.distance_to(centro) <= Config.LUZ_ALCANCE):
			res.append(c)
	return res
