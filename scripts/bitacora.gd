extends Logger
## Bitácora del juego: user://logs/insect-ops.log, con hora. Un solo archivo: cada vez que se abre el
## juego se agrega una sesión al final (con su fecha) y se borran las más viejas; quedan las últimas
## SESIONES. Así basta con mandar ese archivo para ver lo que pasó, aunque se haya abierto de nuevo.
## Anota la sesión, las partidas, lo que pasa en cada turno y todo error o
## advertencia de Godot junto con lo que estaba pasando en ese momento.
## Godot llama a este objeto desde cualquier hilo: todo pasa por un candado.
##
## Desde cualquier parte: Bitacora.anotar("texto") y Bitacora.contexto = "...".

const RUTA := "user://logs/insect-ops.log"
const SESIONES := 10                 # sesiones que quedan en el archivo, contando la actual
const TOPE := 2 * 1024 * 1024        # bytes por sesión
const ENCABEZADO := "=== Insect Ops"  # así empieza cada sesión
const REPETIDO_CADA := 1000          # ms: un error repetido se anota a lo más una vez por segundo

static var contexto := "menú"        # qué estaba pasando: lo actualiza el juego
static var _archivo: FileAccess
static var _candado := Mutex.new()
static var _escribiendo := false     # evita anotar los errores de la propia bitácora
static var _lleno := false
static var _inicio := 0              # dónde empezó la sesión actual en el archivo
static var _repetidos := {}          # clave -> { ms, veces }
static var _yo                       # el Logger registrado en Godot


## Deja en el archivo solo las últimas sesiones, abre una nueva al final y empieza a recibir los errores.
static func iniciar(ruta := RUTA) -> void:
	if _archivo != null:
		return
	var anterior := _recortar(ruta)
	_archivo = FileAccess.open(ruta, FileAccess.WRITE)
	if _archivo == null:
		return
	_archivo.store_string(anterior)
	_inicio = _archivo.get_position()
	_lleno = false
	_repetidos.clear()
	_yo = load("res://scripts/bitacora.gd").new()
	OS.add_logger(_yo)
	var pantalla := DisplayServer.screen_get_size() if DisplayServer.get_name() != "headless" else Vector2i.ZERO
	anotar("%s %s %s · %s ===" % [ENCABEZADO, ProjectSettings.get_setting("application/config/version", "?"),
		ProjectSettings.get_setting("application/config/etapa", ""), Time.get_datetime_string_from_system(false, true)])
	anotar("Equipo: %s %s · video: %s (%s) · pantalla %dx%d" % [OS.get_name(), OS.get_version(),
		RenderingServer.get_video_adapter_name(), RenderingServer.get_video_adapter_api_version(),
		pantalla.x, pantalla.y])


## Deja de anotar y cierra el archivo (lo usan las pruebas).
static func cerrar() -> void:
	_candado.lock()
	if _yo != null:
		OS.remove_logger(_yo)
		_yo = null
	if _archivo != null:
		_archivo.close()
		_archivo = null
	_candado.unlock()


static func anotar(texto: String) -> void:
	_escribir("INFO", texto)


# --- Lo que manda Godot ---

func _log_error(funcion: String, archivo: String, linea: int, codigo: String, razon: String,
		_avisar_editor: bool, tipo: int, pilas: Array[ScriptBacktrace]) -> void:
	var nivel := "AVISO" if tipo == ERROR_TYPE_WARNING else "ERROR"
	var que := razon if razon != "" else codigo
	var donde := "%s:%d (%s)" % [archivo, linea, funcion]
	# Si vino de un script, interesa la línea del script, no la de Godot por dentro.
	for pila in pilas:
		if pila != null and pila.get_frame_count() > 0:
			donde = "%s:%d (%s)" % [pila.get_frame_file(0), pila.get_frame_line(0), pila.get_frame_function(0)]
			break
	var clave := donde + que
	var ahora := Time.get_ticks_msec()
	_candado.lock()
	var visto: Dictionary = _repetidos.get(clave, {})
	if not visto.is_empty() and ahora - visto.ms < REPETIDO_CADA:
		visto.veces += 1
		_candado.unlock()
		return
	var antes: int = visto.get("veces", 0)
	_repetidos[clave] = {"ms": ahora, "veces": 0}
	_candado.unlock()
	var extra := " (se repitió %d veces más)" % antes if antes > 0 else ""
	_escribir(nivel, "%s · en %s%s · estaba: %s" % [que, donde, extra, contexto])


func _log_message(mensaje: String, es_error: bool) -> void:
	if es_error:   # print() normal no se anota: las pruebas imprimen mucho
		_escribir("ERROR", mensaje.strip_edges() + " · estaba: " + contexto)


# --- Archivo ---

static func _escribir(nivel: String, texto: String) -> void:
	_candado.lock()
	if _archivo == null or _escribiendo or _lleno:
		_candado.unlock()
		return
	_escribiendo = true
	var hora := Time.get_datetime_string_from_system(false, true).substr(11)
	if _archivo.get_length() - _inicio > TOPE:
		_archivo.store_line("%s AVISO Se llegó al tope de %d MB; no se anota más en esta sesión" % [hora, TOPE / 1048576])
		_lleno = true
	else:
		_archivo.store_line("%s %s %s" % [hora, nivel, texto])
	_archivo.flush()   # si el juego se cae, la última línea ya quedó guardada
	_escribiendo = false
	_candado.unlock()


# Lo que ya había, con solo las últimas SESIONES - 1 sesiones (más la que empieza, quedan SESIONES).
# Los archivos sueltos con fecha de versiones anteriores (insect-ops-FECHA.log) se juntan aquí y se borran.
static func _recortar(ruta: String) -> String:
	var carpeta := ruta.get_base_dir()
	DirAccess.make_dir_recursive_absolute(carpeta)
	var base := ruta.get_file().get_basename()
	var texto := ""
	var viejos: Array[String] = []
	for nombre in DirAccess.get_files_at(carpeta):
		if nombre.begins_with(base + "-") and nombre.ends_with(".log"):
			viejos.append(nombre)
	viejos.sort()   # la fecha en el nombre los deja en orden
	for nombre in viejos:
		texto += FileAccess.get_file_as_string("%s/%s" % [carpeta, nombre])
		DirAccess.remove_absolute("%s/%s" % [carpeta, nombre])
	if FileAccess.file_exists(ruta):
		texto += FileAccess.get_file_as_string(ruta)
	var partes := texto.split("\n")
	var comienzos: Array[int] = []
	for k in partes.size():
		if partes[k].contains(ENCABEZADO):
			comienzos.append(k)
	if comienzos.size() <= SESIONES - 1:
		return texto
	var desde: int = comienzos[comienzos.size() - (SESIONES - 1)]
	return "\n".join(partes.slice(desde))
