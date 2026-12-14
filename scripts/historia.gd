extends RefCounted
## El progreso del modo historia: qué misiones ganaste y con cuántas estrellas.
## Se guarda en user://guardado/historia.json (la carpeta que Steam Cloud copiará).
## También arma las opciones de partida de una misión.

const Config = preload("res://scripts/config.gd")
const Misiones = preload("res://scripts/misiones.gd")
const Bitacora = preload("res://scripts/bitacora.gd")

const COLOR_TUYO := 8       # Verde
const COLOR_COLONIA := 10   # Café
const NOMBRE_TUYO := "Isla"
const NOMBRE_COLONIA := "Colonia"   # corto: cabe en el marcador

static var ruta := "user://guardado/historia.json"   # las pruebas usan otra


## { misiones: { id: { estrellas } } }. Si el archivo no está o viene roto, progreso vacío.
static func cargar() -> Dictionary:
	var vacio := {"misiones": {}}
	if not FileAccess.file_exists(ruta):
		return vacio
	var json := JSON.new()   # con un objeto JSON, un archivo roto no deja un ERROR en el registro
	var bien := json.parse(FileAccess.get_file_as_string(ruta)) == OK
	var datos = json.data
	if not bien or not datos is Dictionary or not datos.get("misiones") is Dictionary:
		Bitacora.anotar("AVISO el progreso de la historia venía roto; se parte de cero")
		return vacio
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


## Las opciones de partida de una misión (las lee principal.gd, como las del tutorial).
static func opciones(id: String) -> Dictionary:
	var m := Misiones.mision(id)
	var armas := []
	for k in 8:
		armas.append(k in m.armas)
	return {
		"jugadores": [{"bot": false, "nivel": 1, "color": COLOR_TUYO},
			{"bot": true, "nivel": m.nivel, "color": COLOR_COLONIA}],
		"armas": armas, "insectos": m.tuyos.size(), "vida": m.vida, "segundos": m.segundos,
		"mapa": m.mapa, "tnt": false, "agua": m.get("agua", 0), "cada": m.get("cada", 60),
		"semilla": m.semilla, "equipos": [m.tuyos.duplicate(), m.rivales.duplicate()],
		"historia": id,
	}


## Los nombres de los dos bandos en pantalla (después de Config.usar_colores).
static func nombrar_bandos() -> void:
	Config.NOMBRES_EQUIPO[0] = NOMBRE_TUYO
	Config.NOMBRES_EQUIPO[1] = NOMBRE_COLONIA
