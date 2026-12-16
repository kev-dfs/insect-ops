extends RefCounted
## El progreso del modo historia: qué misiones ganaste, con cuántas estrellas y las mudas.
## Se guarda en user://guardado/historia.json (la carpeta que Steam Cloud copiará).
## También arma las opciones de partida de una misión.

const Config = preload("res://scripts/config.gd")
const Misiones = preload("res://scripts/misiones.gd")
const Bitacora = preload("res://scripts/bitacora.gd")
const Trofeos = preload("res://scripts/trofeos.gd")

const COLOR_TUYO := 8       # Verde
const COLOR_COLONIA := 10   # Café
const NOMBRE_TUYO := "Isla"
const NOMBRE_COLONIA := "Colonia"   # corto: cabe en el marcador
const ESTRELLAS_POR_MUDA := 3
const MUDAS_POR_INSECTO := 3
const VIDA_POR_MUDA := 10

static var ruta := "user://guardado/historia.json"   # las pruebas usan otra


## { misiones: { id: { estrellas } }, mudas: { "tipo": cuantas } }. Si el archivo no está o viene roto, progreso vacío.
static func cargar() -> Dictionary:
	var vacio := {"misiones": {}, "mudas": {}}
	if not FileAccess.file_exists(ruta):
		return vacio
	var json := JSON.new()   # con un objeto JSON, un archivo roto no deja un ERROR en el registro
	var bien := json.parse(FileAccess.get_file_as_string(ruta)) == OK
	var datos = json.data
	if not bien or not datos is Dictionary or not datos.get("misiones") is Dictionary:
		Bitacora.anotar("AVISO el progreso de la historia venía roto; se parte de cero")
		return vacio
	if not datos.get("mudas") is Dictionary:
		datos["mudas"] = {}
	return datos


static func guardar(datos: Dictionary) -> void:
	DirAccess.make_dir_recursive_absolute(ruta.get_base_dir())
	var archivo := FileAccess.open(ruta, FileAccess.WRITE)
	if archivo == null:
		Bitacora.anotar("ERROR no se pudo guardar el progreso de la historia en %s" % ruta)
		return
	archivo.store_string(JSON.stringify(datos, "\t"))


static func estrellas(datos: Dictionary, id: String) -> int:
	return int(datos.misiones.get(id, {}).get("estrellas", 0))


static func ganada(datos: Dictionary, id: String) -> bool:
	return datos.misiones.has(id)


## La primera siempre está abierta; las demás, al ganar la anterior.
static func abierta(datos: Dictionary, id: String) -> bool:
	var lista := Misiones.orden()
	var k := lista.find(id)
	return k == 0 or (k > 0 and ganada(datos, lista[k - 1]))


## Anota una misión ganada; se queda con el mejor resultado. Devuelve el progreso nuevo.
static func registrar(id: String, cuantas: int) -> Dictionary:
	var datos := cargar()
	var antes := estrellas(datos, id)
	datos.misiones[id] = {"estrellas": maxi(antes, cuantas)}
	guardar(datos)
	Bitacora.anotar("Historia: misión %s ganada con %d estrellas (antes %d)" % [id, cuantas, antes])
	return datos


static func total_estrellas(datos: Dictionary) -> int:
	var total := 0
	for id in datos.misiones:
		total += estrellas(datos, id)
	return total


## Mudas: cada 3 estrellas se gana una para darle a un insecto (hasta 3 por insecto).
## Cada muda le da +10 de vida, solo en el modo historia.
static func mudas(datos: Dictionary, tipo: int) -> int:
	return int(datos.get("mudas", {}).get(str(tipo), 0))


static func mudas_ganadas(datos: Dictionary) -> int:
	return total_estrellas(datos) / ESTRELLAS_POR_MUDA


static func mudas_libres(datos: Dictionary) -> int:
	var dadas := 0
	for k in datos.get("mudas", {}):
		dadas += int(datos.mudas[k])
	return maxi(mudas_ganadas(datos) - dadas, 0)


static func vida_extra(datos: Dictionary, tipo: int) -> int:
	return mudas(datos, tipo) * VIDA_POR_MUDA


## Le da una muda a un insecto si hay libres y no tiene las 3. Devuelve si se pudo.
static func dar_muda(tipo: int) -> bool:
	var datos := cargar()
	if mudas_libres(datos) <= 0 or mudas(datos, tipo) >= MUDAS_POR_INSECTO:
		return false
	datos.mudas[str(tipo)] = mudas(datos, tipo) + 1
	guardar(datos)
	Bitacora.anotar("Historia: muda para %s (ahora %d)" % [Config.NOMBRES[tipo], mudas(datos, tipo)])
	if mudas(datos, tipo) >= MUDAS_POR_INSECTO:
		Trofeos.ganar("MUDA_COMPLETA")
	return true


## Los trofeos de la historia, con el progreso recién guardado. `sin_bajas`: la misión se ganó sin
## perder insectos.
static func dar_trofeos(datos: Dictionary, id: String, sin_bajas: bool) -> void:
	var lista := Misiones.orden()
	for par in [["1-3", "HORMIGUERO_EN_PIE"], ["3-3", "MEDIO_CAMINO"], ["5-3", "DESHIELO"], [lista.back(), "LA_ISLA_ES_NUESTRA"]]:
		if ganada(datos, par[0]):
			Trofeos.ganar(par[1])
	if estrellas(datos, id) >= 3:
		Trofeos.ganar("TRES_DE_TRES")
	if sin_bajas:
		Trofeos.ganar("NI_UN_RASGUNO")
	if lista.all(func(m: String) -> bool: return estrellas(datos, m) >= 3):
		Trofeos.ganar("COLECCIONISTA")


## Los insectos que ya se sumaron al equipo: los de las misiones que ganaste.
static func insectos_ganados(datos: Dictionary) -> Array:
	var lista := []
	for id in Misiones.orden():
		if ganada(datos, id):
			for t in Misiones.mision(id).tuyos:
				if not t in lista:
					lista.append(t)
	lista.sort()
	return lista


## Cuántas veces se puede usar cada arma en esa misión: los normales, salvo los que la misión cambia.
static func usos(id: String) -> Array:
	var lista: Array = Config.USOS_NORMALES.duplicate()
	var cambios: Dictionary = Misiones.mision(id).get("usos", {})
	for k: int in cambios:
		lista[k] = cambios[k]
	return lista


## Las opciones de partida de una misión (las lee principal.gd, como las del tutorial).
static func opciones(id: String) -> Dictionary:
	var m := Misiones.mision(id)
	var armas := []
	for k in Config.USOS_NORMALES.size():
		armas.append(k in m.armas)
	return {
		"usos": usos(id),
		"jugadores": [{"bot": false, "nivel": 1, "color": COLOR_TUYO},
			{"bot": true, "nivel": m.nivel, "color": COLOR_COLONIA}],
		"armas": armas, "insectos": m.tuyos.size(), "vida": m.vida, "segundos": m.segundos,
		"mapa": m.mapa, "tnt": false,
		"final": "agua" if m.get("agua", 0) > 0 else "nada", "agua": m.get("agua", 0), "cada": m.get("cada", 60),
		"semilla": m.semilla, "equipos": [m.tuyos.duplicate(), m.rivales.duplicate()],
		"historia": id,
	}


## Los nombres de los dos bandos en pantalla (después de Config.usar_colores).
static func nombrar_bandos() -> void:
	Config.NOMBRES_EQUIPO[0] = NOMBRE_TUYO
	Config.NOMBRES_EQUIPO[1] = NOMBRE_COLONIA
