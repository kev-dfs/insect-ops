extends RefCounted
## Los trofeos: la lista, cuáles ganaste y los contadores que se acumulan entre partidas.
##
## Son de un **perfil**. Hoy hay uno solo, el del PC ("pc"), y se guarda en
## user://guardado/perfiles/pc/trofeos.json (la carpeta que Steam Cloud copiará). Con Steam, el
## perfil será la cuenta de Steam (su id) y cada trofeo ganado se avisa también a Steam: para eso
## está `servicios`, una lista de funciones a las que se les pasa el id del trofeo al ganarlo. Los
## ids no cambian nunca entre versiones: son los mismos de los logros de Steam.
##
## Este archivo no mira la partida: lo hace trofeos_partida.gd, que llama a `ganar` y `sumar`.

const Bitacora = preload("res://scripts/bitacora.gd")

# [id, nombre, cómo se gana, ícono, oculto, meta]. `meta` > 0: se gana al juntar eso (acumulado).
const LISTA := [
	["PRIMERAS_PATITAS", "Primeras patitas", "Termina tu primera partida", "diana", false, 0],
	["BANDERA_EN_ALTO", "Bandera en alto", "Gana una partida y conquista la isla", "bandera", false, 0],
	["MORDIDA_DE_GRACIA", "Mordida de gracia", "Deja fuera a un rival con la mordida de la hormiga", "mordida", false, 0],
	["AL_AGUA_PATO", "Al agua, pato", "Bota a un rival al agua con la patada del saltamontes", "patada", false, 0],
	["FRANCOTIRADOR", "Francotirador de patio", "Deja fuera a un rival con la bazuca a 15 bloques o más", "bazuca", false, 0],
	["FUEGOS_ARTIFICIALES", "Fuegos artificiales", "Deja fuera a un rival haciendo estallar una TNT escondida", "tnt", false, 0],
	["ASADO_DE_DOMINGO", "Asado de domingo", "Deja fuera a un rival con el lanzallamas", "llamas", false, 0],
	["PICADURA_LENTA", "Picadura lenta", "Un rival queda fuera por el veneno del aguijón de la abeja", "aguijon", false, 0],
	["PEGADO_COMO_CHICLE", "Pegado como chicle", "Deja fuera a un rival que tu araña dejó pegado", "atrapar", false, 0],
	["APAGA_Y_VAMONOS", "Apaga y vámonos", "Encandila a 3 rivales con un solo destello de la luciérnaga", "destello", false, 0],
	["CAPARAZON_DE_ACERO", "Caparazón de acero", "Con el caparazón cerrado, aguanta un golpe de 40 o más (te quita la mitad) y sigue en pie", "cornada", false, 0],
	["DOS_PAJAROS", "Dos pájaros de un tiro", "Deja fuera a 2 rivales en un mismo turno", "explosion", false, 0],
	["LLUVIA_DE_FIERRO", "Lluvia de abejas", "Dale a 3 insectos rivales con un solo ataque aéreo del abejorro", "aereo", false, 0],
	["PISASTE_EL_PALITO", "Pisaste el palito", "Un rival pisa tu mina y queda fuera", "mina", false, 0],
	["TIRO_AL_PLATILLO", "Tiro al platillo", "Deja fuera a un rival mientras está en el aire", "caida", false, 0],
	["ULTIMO_EN_PIE", "Último en pie", "Gana con un solo insecto vivo y 10 de vida o menos", "habilidad", false, 0],
	["INTOCABLE", "Intocable", "Gana con 3 o más insectos por jugador sin perder ninguno", "bandera", false, 0],
	["CON_EL_AGUA_AL_CUELLO", "Con el agua al cuello", "Gana después de que el mar subió 5 veces", "ola", false, 0],
	["REY_DE_LA_ISLA", "Rey de la isla", "Gana una partida de 8 jugadores", "trofeo", false, 0],
	["DOMADOR_DE_BOTS", "Domador de bots", "Gana contra 3 o más bots en nivel Difícil", "diana", false, 0],
	["ZOOLOGICO_COMPLETO", "Zoológico completo", "Gana con cada uno de los 8 insectos en tu equipo (en total)", "habilidad", false, 8],
	["MOCHILERO", "Mochilero", "Juega una partida en cada uno de los 6 mapas (en total)", "bandera", false, 6],
	["AUTOGOL", "Autogol", "Quedas fuera con tu propio ataque", "fallo", true, 0],
	["HORMIGA_FORZUDA", "Hormiga forzuda", "Haz 300 de daño con la fuerza de hormiga (en total)", "mordida", true, 300],
	["HORMIGUERO_EN_PIE", "Hormiguero en pie", "Termina el capítulo 1 de la historia (Llanura)", "bandera", false, 0],
	["MEDIO_CAMINO", "Medio camino", "Termina el capítulo 3 de la historia (Valles)", "bandera", false, 0],
	["DESHIELO", "Deshielo", "Vence a la Langosta en el capítulo 5 (Nevado)", "ola", true, 0],
	["LA_ISLA_ES_NUESTRA", "La isla es nuestra", "Termina el modo historia", "trofeo", false, 0],
	["TRES_DE_TRES", "Tres de tres", "Saca las 3 estrellas en una misión", "trofeo", false, 0],
	["NI_UN_RASGUNO", "Ni un rasguño", "Gana una misión de la historia sin perder ningún insecto", "cornada", false, 0],
	["MUDA_COMPLETA", "Muda completa", "Dale las 3 mudas a un mismo insecto", "habilidad", false, 0],
	["COLECCIONISTA", "Coleccionista de estrellas", "Saca las 3 estrellas en todas las misiones", "trofeo", false, 0],
]

static var perfil := "pc"                       # con Steam: el id de la cuenta
static var carpeta := "user://guardado/perfiles"  # las pruebas usan otra
static var servicios: Array[Callable] = []      # se llaman con el id al ganar uno (aviso en pantalla, Steam…)


static func ruta() -> String:
	return "%s/%s/trofeos.json" % [carpeta, perfil]


## { ganados: { id: "2026-12-15" }, contadores: { id: número o lista } }.
static func cargar() -> Dictionary:
	var vacio := {"ganados": {}, "contadores": {}}
	if not FileAccess.file_exists(ruta()):
		return vacio
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(ruta())) != OK or not json.data is Dictionary:
		Bitacora.anotar("AVISO los trofeos venían rotos; se parte de cero")
		return vacio
	var datos: Dictionary = json.data
	for clave in ["ganados", "contadores"]:
		if not datos.get(clave) is Dictionary:
			datos[clave] = {}
	return datos


static func guardar(datos: Dictionary) -> void:
	DirAccess.make_dir_recursive_absolute(ruta().get_base_dir())
	var archivo := FileAccess.open(ruta(), FileAccess.WRITE)
	if archivo == null:
		Bitacora.anotar("ERROR no se pudieron guardar los trofeos en %s" % ruta())
		return
	archivo.store_string(JSON.stringify(datos, "\t"))


static func datos_de(id: String) -> Array:
	for t: Array in LISTA:
		if t[0] == id:
			return t
	return []


static func ganado(id: String, datos := {}) -> bool:
	return (datos if not datos.is_empty() else cargar()).ganados.has(id)


static func cuantos_ganados() -> int:
	return cargar().ganados.size()


## Gana un trofeo. Devuelve true si es nuevo (y entonces avisa a los servicios).
static func ganar(id: String) -> bool:
	if datos_de(id).is_empty():
		return false
	var datos := cargar()
	if datos.ganados.has(id):
		return false
	datos.ganados[id] = Time.get_date_string_from_system()
	guardar(datos)
	Bitacora.anotar("Trofeo ganado: %s" % id)
	for s in servicios:
		if s.is_valid():
			s.call(id)
	return true


## Suma a un contador ("HORMIGA_FORZUDA" += 40). Si llega a la meta, gana el trofeo. Devuelve el avance.
static func sumar(id: String, cuanto: int) -> int:
	var datos := cargar()
	datos.contadores[id] = int(datos.contadores.get(id, 0)) + cuanto
	return _al_dia(id, datos)


## Agrega algo a una colección sin repetir (los mapas jugados, los insectos con que ganaste).
## Si llega a la meta, gana el trofeo. Devuelve el avance.
static func juntar(id: String, que) -> int:
	var datos := cargar()
	var lista = datos.contadores.get(id, [])
	if not lista is Array:
		lista = []
	if not str(que) in lista:   # en texto: el JSON guarda los números como decimales
		lista.append(str(que))
	datos.contadores[id] = lista
	return _al_dia(id, datos)


static func _al_dia(id: String, datos: Dictionary) -> int:
	guardar(datos)
	var avance := avance_de(id, datos)
	if avance >= datos_de(id)[5]:
		ganar(id)
	return avance


static func avance_de(id: String, datos := {}) -> int:
	var valor = (datos if not datos.is_empty() else cargar()).contadores.get(id, 0)
	return valor.size() if valor is Array else int(valor)
