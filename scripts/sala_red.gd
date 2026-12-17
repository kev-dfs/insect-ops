extends RefCounted
## La partida en línea mientras se arma, sin dibujar nada. Es lo mismo que arma "Nueva partida" en
## un solo computador (menu.gd la dibuja igual), pero repartido: el anfitrión la guarda, valida lo
## que piden los demás (`aplicar`) y manda a todos la sala nueva (ver red.gd).
##
## sala = { paso, partida: { jugadores, insectos, vida, segundos, armas, usos, final, agua, cada,
##          tnt, mapa } }
## Cada jugador: { bot, nivel, color, dueno (id de red; 0 = bot), nombre, equipo: [tipo], listo, voto }.
## Las personas entran solas al conectarse (`sincronizar`); los bots los agrega el anfitrión.

const Config = preload("res://scripts/config.gd")
const Armas = preload("res://scripts/armas.gd")

const MAXIMO := 6        # jugadores en total en línea, personas y bots (con el anfitrión)
# Los pasos, en orden: como en "Nueva partida", más la votación del mapa.
const PASOS := ["jugadores", "reglas", "mapa", "insectos", "batalla"]
# Las reglas que elige el anfitrión (las mismas de "Nueva partida"): [mínimo, máximo, paso] o la lista
# de valores que se pueden elegir. Iguales a los de menu.gd (no se puede cargar: menu.gd carga a esta).
const INSECTOS := [1, 4]
const VIDA := [50, 200, 25]
const SEGUNDOS := [15, 60, 5]
const FINALES := ["agua", "subita", "nada"]
const AGUA := [Config.AGUA_AUTO, 30, 60, 90, 120, 180, 300, 600, 900]
const CADA := [10, 20, 30, 45, 60, 90]
const USOS := [1, 2, 3, 4, 5, 6, 8, 10, -1]
const REGLAS := ["armas", "usos", "vida", "segundos", "final", "agua", "cada", "tnt", "insectos"]


## Una sala nueva con lo de `base` (la última partida del anfitrión) que sirva, el anfitrión y un bot.
static func nueva(base := {}, nombre := "Anfitrión", azar: RandomNumberGenerator = null) -> Dictionary:
	azar = _azar(azar)
	var partida := {"armas": Config.ARMAS_ACTIVAS.map(func(_a: bool) -> bool: return true),
		"usos": Config.USOS_NORMALES.duplicate(), "vida": 100, "segundos": 30, "final": "agua", "agua": Config.AGUA_AUTO,
		"cada": 60, "tnt": true, "insectos": 3, "mapa": 1}
	for clave in REGLAS:   # de a una: lo que no sirve queda como siempre
		var propuesta := partida.duplicate(true)
		if base.has(clave):
			propuesta[clave] = base[clave]
		if reglas_validas(propuesta):
			partida = propuesta
	partida.jugadores = [_persona(1, nombre, 0), _bot(1, 1, partida.insectos, azar)]
	return {"paso": "jugadores", "partida": partida}


static func _azar(azar: RandomNumberGenerator) -> RandomNumberGenerator:
	if azar == null:
		azar = RandomNumberGenerator.new()
		azar.randomize()
	return azar


static func _persona(id: int, nombre: String, color: int) -> Dictionary:
	return {"bot": false, "nivel": 1, "color": color, "dueno": id, "nombre": nombre, "equipo": [], "listo": false,
		"voto": -1}


# Un bot ya trae su equipo y su voto de mapa, al azar.
static func _bot(color: int, nivel: int, insectos: int, azar: RandomNumberGenerator) -> Dictionary:
	return {"bot": true, "nivel": nivel, "color": color, "dueno": 0, "nombre": "Bot", "listo": true,
		"equipo": range(insectos).map(func(_n: int) -> int: return azar.randi_range(0, Config.NOMBRES.size() - 1)),
		"voto": azar.randi_range(0, Config.NOMBRES_MAPA.size() - 2)}


## ¿Son unas reglas que se pueden jugar? (armas, munición, vida, segundos, cómo termina, agua, TNT e insectos)
static func reglas_validas(r) -> bool:
	if not r is Dictionary:
		return false
	var armas = r.get("armas")
	var usos = r.get("usos")
	if not (armas is Array and armas.size() == Config.USOS_NORMALES.size() and armas.all(func(a) -> bool: return a is bool)):
		return false
	# Al menos un arma que sirva sola (la TNT necesita otra que la haga explotar).
	if not range(armas.size()).any(func(k: int) -> bool: return armas[k] and not k in Config.RETIRADAS):
		return false
	if not (usos is Array and usos.size() == armas.size() and usos.all(func(u) -> bool: return u is int and u in USOS)):
		return false
	return _en(r.get("vida"), VIDA) and _en(r.get("segundos"), SEGUNDOS) and _en(r.get("insectos"), INSECTOS) \
		and r.get("final") in FINALES and r.get("agua") in AGUA and r.get("cada") in CADA and r.get("tnt") is bool


static func _en(v, tramo: Array) -> bool:
	return v is int and v >= tramo[0] and v <= tramo[1] and (tramo.size() < 3 or v % tramo[2] == 0)


## Pone a las personas conectadas (`nombres`: id -> nombre) como jugadores: las nuevas después de las otras
## personas (antes de los bots), con
## un color libre (si no cabe, sale el último bot); las que se fueron, fuera. Solo la usa el anfitrión.
static func sincronizar(sala: Dictionary, nombres: Dictionary, azar: RandomNumberGenerator = null) -> Dictionary:
	var s := sala.duplicate(true)
	var jugadores: Array = s.partida.jugadores.filter(func(j: Dictionary) -> bool: return j.bot or nombres.has(j.dueno))
	var ids: Array = nombres.keys()
	ids.sort()
	for id: int in ids:
		var esta := jugadores.filter(func(j: Dictionary) -> bool: return j.dueno == id)
		if not esta.is_empty():
			esta[0].nombre = nombres[id]
			continue
		if jugadores.size() >= MAXIMO:
			var ultimo_bot := -1
			for k in jugadores.size():
				if jugadores[k].bot:
					ultimo_bot = k
			if ultimo_bot < 0:
				continue
			jugadores.remove_at(ultimo_bot)
		var despues_de := 0   # el lugar después de la última persona
		for k in jugadores.size():
			if not jugadores[k].bot:
				despues_de = k + 1
		jugadores.insert(despues_de, _persona(id, nombres[id], _color_libre(jugadores)))
	# Siempre al menos dos: si quedó una sola persona, vuelve un bot.
	while jugadores.size() < 2:
		jugadores.append(_bot(_color_libre(jugadores), 1, s.partida.insectos, _azar(azar)))
	s.partida.jugadores = jugadores
	return s


static func _color_libre(jugadores: Array) -> int:
	for n in Config.PALETA_NOMBRES.size():
		if not jugadores.any(func(j: Dictionary) -> bool: return j.color == n):
			return n
	return 0


## El jugador de la persona `id` (su lugar en la lista) o -1.
static func lugar_de(sala: Dictionary, id: int) -> int:
	var jugadores: Array = sala.get("partida", {}).get("jugadores", [])
	for k in jugadores.size():
		if not jugadores[k].bot and jugadores[k].dueno == id:
			return k
	return -1


## Aplica lo que pide la persona `id` y devuelve la sala nueva (si no vale, la misma).
## Del anfitrión (id 1): {"que": "partida", "partida"} (reglas y bots, como quedaron en su menú)
## y {"que": "paso", "paso"}. De cualquiera: {"que": "color", "k", "color"} (el suyo; el anfitrión
## también los de los bots), {"que": "votar", "mapa"}, y en "insectos" {"que": "elegir", "tipo"},
## {"que": "quitar", "cual"} y {"que": "listo"} en su propia columna.
static func aplicar(sala: Dictionary, id: int, accion: Dictionary, azar: RandomNumberGenerator = null) -> Dictionary:
	var yo := lugar_de(sala, id)
	if yo < 0:
		return sala
	var s := sala.duplicate(true)
	var jugadores: Array = s.partida.jugadores
	match accion.get("que"):
		"partida":
			if id != 1 or not _partida_valida(s.partida, accion.get("partida")):
				return sala
			var nueva: Dictionary = accion.partida
			for clave in REGLAS:
				s.partida[clave] = nueva[clave].duplicate() if nueva[clave] is Array else nueva[clave]
			s.partida.jugadores = _jugadores_nuevos(jugadores, nueva.jugadores, s.partida.insectos, _azar(azar))
		"paso":
			var paso = accion.get("paso")
			if id != 1 or not paso in PASOS:
				return sala
			if paso == "batalla" and not todos_listos(s):
				return sala
			if s.paso == "mapa" and paso == "insectos":
				s.partida.mapa = ganador(s, _azar(azar).randi())
			s.paso = paso
		"color":
			var k = accion.get("k")
			var color = accion.get("color")
			if not (k is int and k >= 0 and k < jugadores.size() and color is int and color >= 0
					and color < Config.PALETA_NOMBRES.size()):
				return sala
			if k != yo and not (id == 1 and jugadores[k].bot):
				return sala
			for otro: Dictionary in jugadores:   # si otro ya lo tenía, se lo cambian
				if otro.color == color:
					otro.color = jugadores[k].color
			jugadores[k].color = color
		"votar":
			var mapa = accion.get("mapa")
			if s.paso != "mapa" or not mapa is int or mapa < 0 or mapa >= Config.NOMBRES_MAPA.size():
				return sala
			jugadores[yo].voto = mapa
		"elegir":
			var tipo = accion.get("tipo")
			if s.paso != "insectos" or not tipo is int or tipo < 0 or tipo >= Config.NOMBRES.size() \
					or jugadores[yo].equipo.size() >= s.partida.insectos:
				return sala
			jugadores[yo].equipo.append(tipo)
			jugadores[yo].listo = false
		"quitar":
			var cual = accion.get("cual")
			if s.paso != "insectos" or not cual is int or cual < 0 or cual >= jugadores[yo].equipo.size():
				return sala
			jugadores[yo].equipo.remove_at(cual)
			jugadores[yo].listo = false
		"listo":
			if s.paso != "insectos" or (not jugadores[yo].listo and jugadores[yo].equipo.size() < s.partida.insectos):
				return sala
			jugadores[yo].listo = not jugadores[yo].listo
		_:
			return sala
	return s


# Lo que manda el anfitrión: reglas que sirven y la misma gente, en el mismo orden, con bots válidos.
static func _partida_valida(antes: Dictionary, nueva) -> bool:
	if not reglas_validas(nueva):
		return false
	var lista = nueva.get("jugadores")
	if not (lista is Array and lista.size() >= 2 and lista.size() <= MAXIMO):
		return false
	var colores := {}
	for j in lista:
		if not (j is Dictionary and j.get("bot") is bool and j.get("color") is int and j.color >= 0
				and j.color < Config.PALETA_NOMBRES.size() and not colores.has(j.color)):
			return false
		colores[j.color] = true
		if j.bot and not (j.get("nivel") is int and j.nivel >= 0 and j.nivel < Config.NIVELES.size()):
			return false
	var personas_antes: Array = antes.jugadores.filter(func(j: Dictionary) -> bool: return not j.bot) \
		.map(func(j: Dictionary) -> int: return j.dueno)
	var personas_nuevas: Array = lista.filter(func(j: Dictionary) -> bool: return not j.bot) \
		.map(func(j: Dictionary) -> int: return int(j.get("dueno", -1)))
	return personas_antes == personas_nuevas


# Las personas siguen con su equipo (recortado si ahora son menos insectos); los bots nuevos o con
# otro número de insectos sortean el suyo.
static func _jugadores_nuevos(antes: Array, lista: Array, insectos: int, azar: RandomNumberGenerator) -> Array:
	var resultado: Array = []
	var bots_antes: Array = antes.filter(func(j: Dictionary) -> bool: return j.bot)
	var n_bot := 0
	for j: Dictionary in lista:
		if j.bot:
			var bot: Dictionary = bots_antes[n_bot].duplicate(true) if n_bot < bots_antes.size() \
				else _bot(j.color, j.nivel, insectos, azar)
			n_bot += 1
			bot.color = j.color
			bot.nivel = j.nivel
			if bot.equipo.size() != insectos:
				bot.equipo = _bot(j.color, j.nivel, insectos, azar).equipo
			resultado.append(bot)
		else:
			var persona: Dictionary = antes.filter(func(p: Dictionary) -> bool: return p.dueno == j.dueno)[0].duplicate(true)
			persona.color = j.color
			if persona.equipo.size() > insectos:
				persona.equipo = persona.equipo.slice(0, insectos)
			if persona.equipo.size() != insectos:
				persona.listo = false
			resultado.append(persona)
	return resultado


## ¿Todos tienen su equipo completo y marcaron Listo? (los bots siempre)
static func todos_listos(sala: Dictionary) -> bool:
	return sala.partida.jugadores.all(func(j: Dictionary) -> bool:
		return j.listo and j.equipo.size() == sala.partida.insectos)


## Votos por mapa de todos los jugadores (los bots también votan). Devuelve [mapa -> votos].
static func conteo(sala: Dictionary) -> Array:
	var votos: Array = []
	votos.resize(Config.NOMBRES_MAPA.size())
	votos.fill(0)
	for j: Dictionary in sala.partida.jugadores:
		if j.voto >= 0 and j.voto < votos.size():
			votos[j.voto] += 1
	return votos


## El mapa que gana: el más votado; si empatan, uno de ellos según `suerte`. Sin votos, el que traía.
static func ganador(sala: Dictionary, suerte: int) -> int:
	var votos := conteo(sala)
	var mas: int = votos.max()
	if mas == 0:
		return sala.partida.mapa
	var empatados: Array = range(votos.size()).filter(func(k: int) -> bool: return votos[k] == mas)
	return empatados[posmod(suerte, empatados.size())]


## Las opciones de la partida (las mismas que arma el menú), con el dueño de cada equipo y la semilla.
static func opciones(sala: Dictionary, semilla: int) -> Dictionary:
	var o: Dictionary = sala.partida.duplicate(true)
	o.jugadores = []
	o.duenos = []
	o.equipos = []
	for j: Dictionary in sala.partida.jugadores:
		var jugador := {"bot": j.bot, "nivel": j.nivel, "color": j.color}
		if not j.bot:
			jugador.nombre = j.nombre
		o.jugadores.append(jugador)
		o.duenos.append("" if j.bot else str(j.dueno))
		o.equipos.append(j.equipo.duplicate())
	o.semilla = semilla
	return o
