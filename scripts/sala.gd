extends RefCounted
## La Sala: quién juega, qué insectos eligió cada uno y si está listo. No dibuja nada.
## Cada acción dice quién la pide (`quien`), y la Sala revisa si puede:
## - cada columna la cambia solo su dueño (en local, el dueño de todas es "local");
## - las reglas las cambia solo el anfitrión;
## - el mapa se vota cuando hay más de un dueño (juego en línea).
## En línea, estas mismas acciones serán los mensajes que viajan por la red.

const Config = preload("res://scripts/config.gd")

const LOCAL := "local"

## Por jugador: { dueno, bot, nivel, equipo: Array[int], listo, voto (-1 = sin voto) }
var jugadores: Array[Dictionary] = []
var anfitrion := LOCAL
var insectos := 3                 # por jugador


## `lista`: los jugadores de la partida ({bot, nivel, ...}). Los bots salen sorteados y listos.
func _init(lista: Array, por_jugador: int, azar: RandomNumberGenerator = null) -> void:
	insectos = por_jugador
	if azar == null:
		azar = RandomNumberGenerator.new()
		azar.randomize()
	for j: Dictionary in lista:
		var nuevo := {"dueno": j.get("dueno", LOCAL), "bot": j.bot, "nivel": j.get("nivel", 1),
			"equipo": [], "listo": false, "voto": -1}
		if j.bot:
			for n in insectos:
				nuevo.equipo.append(azar.randi_range(0, Config.NOMBRES.size() - 1))
			nuevo.listo = true
		jugadores.append(nuevo)


## ¿`quien` puede cambiar la columna `k`? Los bots no se tocan.
func puede(quien: String, k: int) -> bool:
	return k >= 0 and k < jugadores.size() and jugadores[k].dueno == quien and not jugadores[k].bot


func elegir(quien: String, k: int, tipo: int) -> bool:
	if not puede(quien, k) or completo(k) or tipo < 0 or tipo >= Config.NOMBRES.size():
		return false
	jugadores[k].equipo.append(tipo)
	jugadores[k].listo = false
	return true


func quitar(quien: String, k: int, cual: int) -> bool:
	if not puede(quien, k) or cual < 0 or cual >= jugadores[k].equipo.size():
		return false
	jugadores[k].equipo.remove_at(cual)
	jugadores[k].listo = false
	return true


## Solo se puede estar listo con el equipo completo.
func marcar_listo(quien: String, k: int, si: bool) -> bool:
	if not puede(quien, k) or (si and not completo(k)):
		return false
	jugadores[k].listo = si
	return true


func completo(k: int) -> bool:
	return jugadores[k].equipo.size() >= insectos


func todos_listos() -> bool:
	return jugadores.all(func(j: Dictionary) -> bool: return j.listo)


## La primera columna de `quien` que todavía no está lista, o -1.
func siguiente_pendiente(quien: String, desde := 0) -> int:
	for n in jugadores.size():
		var k := (desde + n) % jugadores.size()
		if puede(quien, k) and not jugadores[k].listo:
			return k
	return -1


func equipos() -> Array:
	return jugadores.map(func(j: Dictionary) -> Array: return j.equipo.duplicate())


## Las reglas base solo las cambia el anfitrión.
func puede_cambiar_reglas(quien: String) -> bool:
	return quien == anfitrion


## La votación de mapa solo tiene sentido con más de un dueño.
func hay_votacion() -> bool:
	var duenos := {}
	for j in jugadores:
		if not j.bot:
			duenos[j.dueno] = true
	return duenos.size() > 1


func votar(quien: String, k: int, mapa: int) -> bool:
	if not puede(quien, k):
		return false
	jugadores[k].voto = mapa
	return true


## El mapa más votado. Un empate se sortea con `semilla`, así todos obtienen lo mismo.
## Si nadie votó, queda `si_nadie`.
func mapa_votado(semilla: int, si_nadie: int) -> int:
	var cuenta := {}
	for j in jugadores:
		if j.voto >= 0:
			cuenta[j.voto] = cuenta.get(j.voto, 0) + 1
	if cuenta.is_empty():
		return si_nadie
	var mas: int = cuenta.values().max()
	var empatados: Array = cuenta.keys().filter(func(m: int) -> bool: return cuenta[m] == mas)
	empatados.sort()
	var azar := RandomNumberGenerator.new()
	azar.seed = semilla
	return empatados[azar.randi_range(0, empatados.size() - 1)]
