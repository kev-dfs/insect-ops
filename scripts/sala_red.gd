extends RefCounted
## La Sala en línea, sin dibujar nada: las reglas que pone el anfitrión, qué insectos eligió cada
## persona, quién está lista y el voto de mapa de cada uno (los bots también votan, al azar). Los
## invitados piden cambios (`aplicar`) y el anfitrión los valida y manda a todos la sala nueva (ver
## red.gd). Las personas van en el orden en que entraron (por id).

const Config = preload("res://scripts/config.gd")
const Armas = preload("res://scripts/armas.gd")

const MAXIMO := 6        # jugadores en total en línea, personas y bots (con el anfitrión)
const BOTS_MAXIMO := 5
# Las reglas que elige el anfitrión (las mismas de "Nueva partida"): [mínimo, máximo, paso] o la lista
# de valores que se pueden elegir. Iguales a los de menu.gd (no se puede cargar: menu.gd carga red.gd).
const VIDA := [50, 200, 25]
const SEGUNDOS := [15, 60, 5]
const FINALES := ["agua", "subita", "nada"]
const AGUA := [30, 60, 90, 120, 180, 300, 600, 900]
const CADA := [10, 20, 30, 45, 60, 90]
const USOS := [1, 2, 3, 4, 5, 6, 8, 10, -1]


static func nueva(insectos := 3, mapa := 1, base := {}) -> Dictionary:
	var reglas := {"armas": Config.ARMAS_ACTIVAS.map(func(_a: bool) -> bool: return true),
		"usos": Config.USOS_NORMALES.duplicate(), "vida": 100, "segundos": 30, "final": "agua", "agua": 600,
		"cada": 60, "tnt": true}
	for clave in reglas:   # lo de la última partida del anfitrión, si sirve
		var propuesta := reglas.duplicate(true)
		if base.has(clave):
			propuesta[clave] = base[clave]
		if reglas_validas(propuesta):
			reglas = propuesta
	return {"insectos": insectos, "mapa": mapa, "bots": 1, "nivel": 1, "elecciones": {}, "listos": {},
		"votos": {}, "votos_bots": _votos_de_bots(BOTS_MAXIMO), "reglas": reglas}


## ¿Son unas reglas que se pueden jugar? (armas, munición, vida, segundos, cómo termina, agua y TNT)
static func reglas_validas(r) -> bool:
	if not r is Dictionary:
		return false
	var armas = r.get("armas")
	var usos = r.get("usos")
	if not (armas is Array and armas.size() == Config.USOS_NORMALES.size() and armas.all(func(a) -> bool: return a is bool)):
		return false
	# Al menos un arma que sirva sola (la TNT necesita otra que la haga explotar).
	if not range(armas.size()).any(func(k: int) -> bool: return armas[k] and k != Armas.Arma.TNT):
		return false
	if not (usos is Array and usos.size() == armas.size() and usos.all(func(u) -> bool: return u is int and u in USOS)):
		return false
	var vida = r.get("vida")
	var segundos = r.get("segundos")
	return vida is int and vida >= VIDA[0] and vida <= VIDA[1] and vida % VIDA[2] == 0 \
		and segundos is int and segundos >= SEGUNDOS[0] and segundos <= SEGUNDOS[1] and segundos % SEGUNDOS[2] == 0 \
		and r.get("final") in FINALES and r.get("agua") in AGUA and r.get("cada") in CADA and r.get("tnt") is bool


## En pocas palabras, para que todos sepan qué se va a jugar.
static func resumen_reglas(r: Dictionary) -> String:
	var activas: int = r.armas.filter(func(a: bool) -> bool: return a).size()
	var fin := "sin final"
	match r.final:
		"agua": fin = "el agua sube a los %d s" % r.agua
		"subita": fin = "muerte súbita a los %d s" % r.agua
	return "Vida %d · %d s por turno · %s · %d de %d armas%s" % [r.vida, r.segundos, fin, activas, r.armas.size(),
		" · TNT escondida" if r.tnt else ""]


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
		"reglas":
			if id != 1 or not reglas_validas(accion.get("reglas")):
				return sala
			s.reglas = accion.reglas.duplicate(true)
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
	if reglas_validas(sala.get("reglas")):
		o.merge(sala.reglas.duplicate(true), true)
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
