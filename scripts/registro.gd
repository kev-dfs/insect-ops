extends RefCounted
## Lo que pasó en la partida, en orden. No dibuja nada.
## Cada línea guarda la hora, un texto listo para leer (con los colores de cada
## jugador en BBCode), un tipo y los datos que la vista usa para dibujarla:
##     { segundos, texto, tipo, autor, victima, cuanto, causa, como, equipo }

const Config = preload("res://scripts/config.gd")
const Insecto = preload("res://scripts/insecto.gd")
const Bitacora = preload("res://scripts/bitacora.gd")
const Estilo = preload("res://scripts/estilo.gd")

const CON := {"bazuca": "la bazuca", "metralleta": "la metralleta", "tnt": "una TNT", "muerte": "su explosión",
	"granada": "una granada", "escopeta": "la escopeta", "llamas": "el lanzallamas", "aereo": "el ataque aéreo", "espina": "la espina", "ramazo": "un ramazo",
	"pina": "una piña", "gota": "una gota de rocío", "kamikaze": "una hormiga kamikaze",
	"mina": "una mina", "picada": "su picada", "patada": "su patada", "mordida": "su mordida",
	"cornada": "su cornada", "mordisco": "su mordisco", "aguijón": "su aguijón", "atrapar": "su tela",
	"chispazo": "su chispazo", "veneno": "el veneno"}
const GRIS := "#9aa4b8"

## Tipos de línea. Los avisos en pantalla muestran solo DANO, BAJA, EXPLOSION y AGUA.
const DANO := "dano"
const BAJA := "baja"
const EXPLOSION := "explosion"
const AGUA := "agua"
const TURNO := "turno"
const HABILIDAD := "habilidad"
const FALLO := "fallo"
const OTRO := "otro"
const IMPORTANTES := [DANO, BAJA, EXPLOSION, AGUA]

signal anotada(linea: Dictionary)   # cada línea nueva (la escuchan los trofeos)

var lineas: Array[Dictionary] = []
var _nombres := {}                   # insecto -> "Hormiga 2 (Rojo)"
var _cortos := {}                    # insecto -> "Hormiga 2"
var _ultimo_que_pego := {}           # insecto -> el último rival que le quitó vida
var _insectos: Array = []            # todos los de la partida, para sumar la vida de cada jugador


## Al empezar la partida. Si un jugador repite insecto, se numeran.
func preparar(insectos: Array) -> void:
	lineas.clear()
	_nombres.clear()
	_cortos.clear()
	_ultimo_que_pego.clear()
	_insectos = insectos
	var cuantos := {}
	for i: Insecto in insectos:
		var clave := [i.equipo, i.tipo]
		cuantos[clave] = cuantos.get(clave, 0) + 1
	var vistos := {}
	for i: Insecto in insectos:
		var clave := [i.equipo, i.tipo]
		vistos[clave] = vistos.get(clave, 0) + 1
		var numero := " %d" % vistos[clave] if cuantos[clave] > 1 else ""
		_cortos[i] = "%s%s" % [Config.NOMBRES[i.tipo], numero]
		_nombres[i] = _pintar(i.equipo, "%s (%s)" % [_cortos[i], Config.NOMBRES_EQUIPO[i.equipo]])


## "Hormiga 2 (Rojo)", con el color del jugador.
func nombre(i: Insecto) -> String:
	return _nombres.get(i, Config.NOMBRES[i.tipo])


## "Hormiga 2", sin color (la vista lo pinta).
func corto(i: Insecto) -> String:
	return _cortos.get(i, Config.NOMBRES[i.tipo])


func equipo(k: int) -> String:
	return _pintar(k, Config.NOMBRES_EQUIPO[k])


## `datos` puede traer autor, victima, cuanto, causa, como y equipo.
func anotar(segundos: float, texto: String, tipo := OTRO, datos := {}) -> void:
	var linea := {"segundos": int(segundos), "texto": texto, "tipo": tipo}
	linea.merge(datos)
	lineas.append(linea)
	anotada.emit(linea)
	Bitacora.anotar("%d:%02d %s" % [int(segundos) / 60, int(segundos) % 60, _sin_colores(texto)])


func turno(segundos: float, i: Insecto) -> void:
	anotar(segundos, "[color=%s]— Turno de %s —[/color]" % [GRIS, nombre(i)], TURNO,
		{"autor": i, "equipo": i.equipo, "vidas": vidas()})


## La vida que le queda a cada jugador: la suma de sus insectos en juego.
func vidas() -> Array[int]:
	var res: Array[int] = []
	for i: Insecto in _insectos:
		while res.size() <= i.equipo:
			res.append(0)
		if i.vivo and not i.por_explotar:
			res[i.equipo] += maxi(i.vida, 0)
	return res


## `autor` es quien disparó, picó la TNT o explotó al quedar fuera.
func dano(segundos: float, autor: Insecto, victima: Insecto, cuanto: int, causa: String) -> void:
	if autor != null and autor.equipo != victima.equipo:
		_ultimo_que_pego[victima] = autor
	var datos := {"autor": autor, "victima": victima, "cuanto": cuanto, "causa": causa, "en_aire": not victima.en_suelo,
		"distancia": autor.pos.distance_to(victima.pos) if autor != null else 0.0}
	if autor == victima:
		anotar(segundos, "%s se quitó %d de vida con %s" % [nombre(victima), cuanto, CON[causa]], DANO, datos)
	else:
		anotar(segundos, "%s le quitó %d de vida a %s con %s" % [nombre(autor), cuanto, nombre(victima), CON[causa]],
			DANO, datos)


## Daño sin un autor: el fuego o una caída.
func dano_solo(segundos: float, victima: Insecto, cuanto: int, causa: String, texto: String) -> void:
	anotar(segundos, texto, DANO, {"victima": victima, "cuanto": cuanto, "causa": causa})


## Un insecto quedó fuera. `como`: "agua" o "fuera".
func baja(segundos: float, victima: Insecto, como: String) -> void:
	var quien: Insecto = _ultimo_que_pego.get(victima)
	anotar(segundos, "%s %s" % [nombre(victima), "se ahogó" if como == "agua" else "quedó fuera"], BAJA,
		{"victima": victima, "como": como, "autor": quien})


## Por jugador: daño hecho a rivales, daño recibido y bajas causadas.
func resumen(jugadores: int) -> Array[Dictionary]:
	var res: Array[Dictionary] = []
	for k in jugadores:
		res.append({"hecho": 0, "recibido": 0, "bajas": 0})
	for l in lineas:
		var victima: Insecto = l.get("victima")
		var autor: Insecto = l.get("autor")
		if l.tipo == DANO and victima != null:
			res[victima.equipo].recibido += l.cuanto
			if autor != null and autor.equipo != victima.equipo:
				res[autor.equipo].hecho += l.cuanto
		elif l.tipo == BAJA and autor != null and victima != null and autor.equipo != victima.equipo:
			res[autor.equipo].bajas += 1
	return res


## Todo lo que muestran los gráficos de estadísticas:
## - jugadores: por jugador, { hecho, recibido, bajas, mejor, en_pie }
## - armas: [[causa, daño a rivales]], de mayor a menor
## - vida: [vidas al empezar cada turno..., vidas de ahora], cada una con un número por jugador
func estadisticas(jugadores: int) -> Dictionary:
	var por_jugador := resumen(jugadores)
	for k in jugadores:
		por_jugador[k].mejor = 0
		por_jugador[k].en_pie = 0
	for i: Insecto in _insectos:
		if i.equipo < jugadores and i.vivo and not i.por_explotar:
			por_jugador[i.equipo].en_pie += 1
	var por_arma := {}
	var vida: Array = []
	for l in lineas:
		if l.tipo == TURNO and l.has("vidas"):
			vida.append(_completar(l.vidas, jugadores))
			continue
		var victima: Insecto = l.get("victima")
		var autor: Insecto = l.get("autor")
		if l.tipo == DANO and victima != null and autor != null and autor.equipo != victima.equipo:
			por_jugador[autor.equipo].mejor = maxi(por_jugador[autor.equipo].mejor, l.cuanto)
			por_arma[l.causa] = por_arma.get(l.causa, 0) + l.cuanto
	vida.append(_completar(vidas(), jugadores))
	var armas: Array = []
	for causa in por_arma:
		armas.append([causa, por_arma[causa]])
	armas.sort_custom(func(a: Array, b: Array) -> bool: return a[1] > b[1])
	return {"jugadores": por_jugador, "armas": armas, "vida": vida}


## "la bazuca" -> "Bazuca", "su explosión" -> "Explosión".
static func nombre_causa(causa: String) -> String:
	var texto: String = CON.get(causa, causa)
	var partes := texto.split(" ", false, 1)
	texto = partes[1] if partes.size() > 1 else texto
	return texto.left(1).to_upper() + texto.substr(1)


static func _completar(valores: Array, jugadores: int) -> Array:
	var res := valores.duplicate()
	res.resize(jugadores)
	return res.map(func(v: Variant) -> int: return 0 if v == null else v)


## ¿La línea tiene que ver con el jugador `k`?
static func de_jugador(linea: Dictionary, k: int) -> bool:
	for clave in ["autor", "victima"]:
		var i: Insecto = linea.get(clave)
		if i != null and i.equipo == k:
			return true
	return linea.get("equipo", -1) == k


static func hora(segundos: int) -> String:
	return "%d:%02d" % [segundos / 60, segundos % 60]


static func _sin_colores(texto: String) -> String:
	var quitar := RegEx.create_from_string("\\[/?color[^\\]]*\\]")
	return quitar.sub(texto, "", true)


## El color de un jugador, legible sobre fondo oscuro.
static func color_de(k: int) -> Color:
	return Estilo.legible(Config.COLORES_EQUIPO[k])


static func _pintar(k: int, texto: String) -> String:
	return "[color=#%s]%s[/color]" % [color_de(k).to_html(false), texto]
