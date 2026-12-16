extends RefCounted
## La Sala en línea, sin dibujar nada: las reglas que pone el anfitrión, qué insectos eligió cada
## persona, quién está lista y el voto de mapa de cada uno (los bots también votan, al azar). Los
## invitados piden cambios (`aplicar`) y el anfitrión los valida y manda a todos la sala nueva (ver
## red.gd). Las personas van en el orden en que entraron (por id).

const Config = preload("res://scripts/config.gd")

const MAXIMO := 6        # jugadores en total en línea, personas y bots (con el anfitrión)
const BOTS_MAXIMO := 5


static func nueva(insectos := 3, mapa := 1) -> Dictionary:
	return {"insectos": insectos, "mapa": mapa, "bots": 1, "nivel": 1, "elecciones": {}, "listos": {},
		"votos": {}, "votos_bots": _votos_de_bots(BOTS_MAXIMO)}


# Cada bot posible ya trae su voto (al azar, sin "Al azar"). Juegan los primeros que caben.
static func _votos_de_bots(cuantos: int) -> Array:
	var azar := RandomNumberGenerator.new()
	azar.randomize()
	return range(cuantos).map(func(_k: int) -> int: return azar.randi_range(0, Config.NOMBRES_MAPA.size() - 2))


## Votos por mapa: personas y bots que juegan. Devuelve [mapa -> votos].
static func conteo(sala: Dictionary, nombres: Dictionary) -> Array:
	var votos: Array = []
	votos.resize(Config.NOMBRES_MAPA.size())
	votos.fill(0)
	for id in personas(nombres):
		if sala.get("votos", {}).has(id):
			votos[sala.votos[id]] += 1
	var de_bots: Array = sala.get("votos_bots", [])
	for n in mini(bots(sala, nombres), de_bots.size()):
		votos[de_bots[n]] += 1
	return votos


## El mapa que gana: el más votado; si empatan, uno de ellos según la semilla (igual en todos).
## Sin ningún voto, el que trae la sala.
static func ganador(sala: Dictionary, nombres: Dictionary, semilla: int) -> int:
	var votos := conteo(sala, nombres)
	var mas: int = votos.max()
	if mas == 0:
		return sala.mapa
	var empatados: Array = range(votos.size()).filter(func(k: int) -> bool: return votos[k] == mas)
	return empatados[posmod(semilla, empatados.size())]


## Las personas, en orden (el anfitrión primero): sus ids de red.
static func personas(nombres: Dictionary) -> Array:
	var ids: Array = nombres.keys()
	ids.sort()
	return ids


## Cuántos bots juegan de verdad: los pedidos, sin pasar de MAXIMO en total.
static func bots(sala: Dictionary, nombres: Dictionary) -> int:
	return clampi(sala.bots, 0, MAXIMO - nombres.size())


## Aplica lo que pide la persona `id` y devuelve la sala nueva (si no vale, la misma).
## Acciones: {"que": "agregar", "tipo"}, {"que": "quitar", "cual"}, {"que": "listo"},
## {"que": "votar", "mapa"} y {"que": "regla", "clave", "valor"} (solo el anfitrión, id 1).
static func aplicar(sala: Dictionary, nombres: Dictionary, id: int, accion: Dictionary) -> Dictionary:
	if not nombres.has(id):
		return sala
	var s := sala.duplicate(true)
	var mios: Array = s.elecciones.get(id, [])
	var listo: bool = s.listos.get(id, false)
	match accion.get("que", ""):
		"agregar":
			var tipo = accion.get("tipo")
			if tipo is int and tipo >= 0 and tipo < Config.NOMBRES.size() and not listo and mios.size() < s.insectos:
				mios.append(tipo)
		"quitar":
			var cual = accion.get("cual")
			if cual is int and cual >= 0 and cual < mios.size() and not listo:
				mios.remove_at(cual)
		"listo":
			if mios.size() == s.insectos:
				s.listos[id] = not listo
		"votar":
			var mapa = accion.get("mapa")
			if not mapa is int or mapa < 0 or mapa >= Config.NOMBRES_MAPA.size():
				return sala
			if not s.has("votos"):
				s.votos = {}
			s.votos[id] = mapa
		"regla":
			if id != 1:
				return sala
			var clave = accion.get("clave")
			var valor = accion.get("valor")
			var rango = {"insectos": Vector2i(1, 4), "mapa": Vector2i(0, Config.NOMBRES_MAPA.size() - 1),
				"bots": Vector2i(0, BOTS_MAXIMO), "nivel": Vector2i(0, Config.NIVELES.size() - 1)}.get(clave)
			if rango == null or not valor is int or valor < rango.x or valor > rango.y:
				return sala
			s[clave] = valor
			if clave == "insectos":
				# Con otro número de insectos, cada uno ajusta su equipo y vuelve a marcar Listo.
				for otro in s.elecciones:
					s.elecciones[otro] = s.elecciones[otro].slice(0, valor)
				s.listos = {}
		_:
			return sala
	s.elecciones[id] = mios
	return s


## Saca a quien se fue.
static func sacar(sala: Dictionary, id: int) -> Dictionary:
	var s := sala.duplicate(true)
	s.elecciones.erase(id)
	s.listos.erase(id)
	s.get("votos", {}).erase(id)
	return s


## Se puede empezar si hay al menos otra persona o un bot, y todas las personas están listas.
static func se_puede_empezar(sala: Dictionary, nombres: Dictionary) -> bool:
	return nombres.size() + bots(sala, nombres) >= 2 \
		and personas(nombres).all(func(id: int) -> bool: return sala.listos.get(id, false))


## Las opciones de la partida (las mismas que arma el menú): `base` trae armas, vida y tiempos.
static func opciones(sala: Dictionary, nombres: Dictionary, base: Dictionary, semilla: int) -> Dictionary:
	var o := base.duplicate(true)
	var azar := RandomNumberGenerator.new()
	azar.seed = semilla
	o.jugadores = []
	o.duenos = []
	o.equipos = []
	for id in personas(nombres):
		o.jugadores.append({"bot": false, "nivel": 1, "color": o.jugadores.size(), "nombre": nombres[id]})
		o.duenos.append(str(id))
		o.equipos.append(sala.elecciones.get(id, []).duplicate())
	for n in bots(sala, nombres):
		o.jugadores.append({"bot": true, "nivel": sala.nivel, "color": o.jugadores.size()})
		o.duenos.append("")
		o.equipos.append(range(sala.insectos).map(func(_k: int) -> int: return azar.randi_range(0, Config.NOMBRES.size() - 1)))
	o.insectos = sala.insectos
	o.mapa = ganador(sala, nombres, semilla)
	o.semilla = semilla
	return o
