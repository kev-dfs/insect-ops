extends SceneTree
## Pruebas de la bitácora y de la revisión de opciones. Se corren con PROBAR.bat

const Bitacora = preload("res://scripts/bitacora.gd")
const Principal = preload("res://scripts/principal.gd")
const Menu = preload("res://scripts/menu.gd")
const Registro = preload("res://scripts/registro.gd")

const RUTA := "user://pruebas/bitacora.log"

var fallas := 0


func _init() -> void:
	_limpiar()
	_anota_y_errores()
	_rotacion()
	_opciones()
	_limpiar()
	print("RESULTADO: ", "TODO BIEN" if fallas == 0 else "%d FALLAS" % fallas)
	quit(1 if fallas > 0 else 0)


func _anota_y_errores() -> void:
	print("Bitácora")
	Bitacora.iniciar(RUTA)
	Bitacora.anotar("hola")
	Bitacora.contexto = "turno 7, Hormiga de Rojo, arma Bazuca"
	push_error("falla de prueba")
	for k in 50:   # el mismo error muchas veces seguidas
		push_warning("aviso repetido")
	var registro := Registro.new()
	registro.anotar(65.0, "[color=#ff0000]Hormiga (Rojo)[/color] hizo algo")
	var texto := FileAccess.get_file_as_string(RUTA)   # se lee sin cerrar: ya debe estar escrito
	_ok(texto.contains("=== Insect Ops"), "parte con la versión")
	_ok(texto.contains("video:"), "anota la tarjeta de video")
	_ok(texto.contains("INFO hola"), "anota lo pedido")
	_ok(texto.contains("ERROR falla de prueba") and texto.contains("turno 7, Hormiga de Rojo, arma Bazuca"),
		"un error queda con lo que estaba pasando")
	_ok(texto.contains("probar_bitacora.gd"), "y con el archivo donde ocurrió")
	# 50 seguidos: 1 línea (unas pocas más si el equipo anda lento y pasó más de un segundo).
	var veces := texto.count("aviso repetido")
	_ok(veces >= 1 and veces <= 5, "un error repetido se anota una vez por segundo (%d de 50)" % veces)
	_ok(texto.contains("1:05 Hormiga (Rojo) hizo algo"), "el historial llega sin colores")
	Bitacora.cerrar()


func _rotacion() -> void:
	print("Sesiones guardadas")
	# Un archivo suelto de una versión anterior se junta con el resto.
	var suelto := FileAccess.open(RUTA.get_base_dir() + "/bitacora-2026-01-01T00.00.00.log", FileAccess.WRITE)
	suelto.store_line("00:00:00 INFO === Insect Ops vieja ===")
	suelto.store_line("00:00:01 INFO lo de antes")
	suelto.close()
	for k in 13:
		Bitacora.iniciar(RUTA)
		Bitacora.anotar("sesión %d" % k)
		Bitacora.cerrar()
	var archivos := DirAccess.get_files_at(RUTA.get_base_dir())
	var texto := FileAccess.get_file_as_string(RUTA)
	_ok(archivos.size() == 1, "un solo archivo (%d)" % archivos.size())
	_ok(texto.count(Bitacora.ENCABEZADO) == Bitacora.SESIONES, "con las últimas %d sesiones (%d)" % [
		Bitacora.SESIONES, texto.count(Bitacora.ENCABEZADO)])
	_ok(texto.contains("sesión 12") and texto.contains("sesión 3") and not texto.contains("sesión 2\n")
		and not texto.contains("lo de antes"), "se borran las más viejas, en orden")
	_ok(texto.contains(Time.get_date_string_from_system()), "cada sesión dice su fecha")
	Bitacora.iniciar(RUTA)
	Bitacora.anotar("y otra")
	Bitacora.cerrar()
	_ok(FileAccess.get_file_as_string(RUTA).contains("sesión 12"), "abrir de nuevo no borra la sesión anterior")


func _opciones() -> void:
	print("Opciones de la partida")
	var bien := Menu.por_defecto()
	_ok(Principal.validar(bien) == bien, "las de por defecto no cambian")
	var malas := bien.duplicate(true)
	malas.insectos = 9
	malas.vida = "mucha"
	malas.armas = [false, false, false, false, false, false, false, false, false, false, false, false, false]
	malas.jugadores = [bien.jugadores[0]]
	var arregladas := Principal.validar(malas)
	_ok(arregladas.insectos == bien.insectos and arregladas.vida == bien.vida, "números fuera de rango vuelven al valor por defecto")
	_ok(arregladas.armas.has(true), "sin ninguna arma, vuelven las de por defecto")
	_ok(arregladas.jugadores.size() == 2, "con un solo jugador, vuelven los de por defecto")
	_ok(arregladas.segundos == bien.segundos, "lo que venía bien se mantiene")
	var solo_tnt := bien.duplicate(true)
	solo_tnt.armas = [false, false, true, false, false, false, false, false, false, false, false, false, false]
	_ok(Principal.validar(solo_tnt).armas == bien.armas, "solo «Dejar TNT» no basta: vuelven las de por defecto")
	var solo_metralleta := bien.duplicate(true)
	solo_metralleta.armas = [false, true, false, false, false, false, false, false, false, false, false, false, false]
	_ok(Principal.validar(solo_metralleta).armas == solo_metralleta.armas, "con una sola arma (metralleta) se puede jugar")


func _limpiar() -> void:
	var carpeta := RUTA.get_base_dir()
	for nombre in DirAccess.get_files_at(carpeta):
		DirAccess.remove_absolute(carpeta + "/" + nombre)


func _ok(condicion: bool, texto: String) -> void:
	print("  ", "ok   " if condicion else "FALLA", " ", texto)
	if not condicion:
		fallas += 1
