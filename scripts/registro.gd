extends RefCounted
## Lo que pasó en la partida, en orden. No dibuja nada; los textos traen los
## colores de cada jugador en formato BBCode.

const Config = preload("res://scripts/config.gd")
const Insecto = preload("res://scripts/insecto.gd")

const CON := {"bazuca": "la bazuca", "metralleta": "la metralleta", "tnt": "una TNT", "muerte": "su explosión",
	"granada": "una granada", "escopeta": "la escopeta", "llamas": "el lanzallamas", "aereo": "el ataque aéreo",
	"mina": "una mina", "picada": "su picada", "patada": "su patada", "mordida": "su mordida",
	"cornada": "su cornada"}
const GRIS := "#9aa4b8"

var lineas: Array[Dictionary] = []   # { segundos, texto }
var _nombres := {}                   # insecto -> "Hormiga 2 (Rojo)"


## Al empezar la partida. Si un jugador repite insecto, se numeran.
func preparar(insectos: Array) -> void:
	lineas.clear()
	_nombres.clear()
	var cuantos := {}
	for i: Insecto in insectos:
		var clave := [i.equipo, i.tipo]
		cuantos[clave] = cuantos.get(clave, 0) + 1
	var vistos := {}
	for i: Insecto in insectos:
		var clave := [i.equipo, i.tipo]
		vistos[clave] = vistos.get(clave, 0) + 1
		var numero := " %d" % vistos[clave] if cuantos[clave] > 1 else ""
		_nombres[i] = _pintar(i.equipo, "%s%s (%s)" % [Config.NOMBRES[i.tipo], numero,
			Config.NOMBRES_EQUIPO[i.equipo]])


func nombre(i: Insecto) -> String:
	return _nombres.get(i, Config.NOMBRES[i.tipo])


func equipo(k: int) -> String:
	return _pintar(k, Config.NOMBRES_EQUIPO[k])


func anotar(segundos: float, texto: String) -> void:
	lineas.append({"segundos": int(segundos), "texto": texto})


func turno(segundos: float, i: Insecto) -> void:
	anotar(segundos, "[color=%s]— Turno de %s —[/color]" % [GRIS, nombre(i)])


## `autor` es quien disparó, picó la TNT o explotó al quedar fuera.
func dano(segundos: float, autor: Insecto, victima: Insecto, cuanto: int, causa: String) -> void:
	if autor == victima:
		anotar(segundos, "%s se quitó %d de vida con %s" % [nombre(victima), cuanto, CON[causa]])
	else:
		anotar(segundos, "%s le quitó %d de vida a %s con %s" % [nombre(autor), cuanto, nombre(victima), CON[causa]])


## Una línea lista para mostrar, con la hora de la partida.
static func con_hora(linea: Dictionary) -> String:
	return "[color=%s]%d:%02d[/color]  %s" % [GRIS, linea.segundos / 60, linea.segundos % 60, linea.texto]


static func _pintar(k: int, texto: String) -> String:
	var color: Color = Config.COLORES_EQUIPO[k]
	if color.get_luminance() <= 0.25:
		color = Color(0.68, 0.68, 0.74)   # el negro no se lee sobre fondo oscuro
	return "[color=#%s]%s[/color]" % [color.to_html(false), texto]
