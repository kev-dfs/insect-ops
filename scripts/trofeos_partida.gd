extends Node
## Mira una partida y da los trofeos (ver trofeos.gd). Lee el historial de la partida (registro.gd)
## línea por línea y, al terminar, el resultado. No cambia nada del juego.
## Solo ganan las personas de este computador: no los bots, ni los equipos de otro computador en línea.

const Trofeos = preload("res://scripts/trofeos.gd")
const Registro = preload("res://scripts/registro.gd")
const Config = preload("res://scripts/config.gd")
const Insecto = preload("res://scripts/insecto.gd")
const Mapa = preload("res://scripts/mapa.gd")

const ULTIMO_EN_PIE_VIDA := 10
const AUTOGOL_SEGUNDOS := 3   # cuánto puede pasar entre tu golpe y quedar fuera
const FRANCOTIRADOR_DISTANCIA := 15.0
const CAPARAZON_GOLPE := 40

var juego: Node
var _ultimo_dano := {}    # víctima -> la última línea de daño que recibió
var _bajas_turno := {}    # equipo -> rivales que dejó fuera en este turno
var _aereo_turno := {}    # víctimas del ataque aéreo en este turno
var _cerrada := false


func _init(el_juego: Node) -> void:
	juego = el_juego
	name = "TrofeosPartida"


func _ready() -> void:
	juego.registro.anotada.connect(linea)


## ¿Ese equipo lo juega una persona de este computador?
func es_mio(equipo: int) -> bool:
	if equipo < 0 or equipo >= juego.equipos_bot.size() or juego.equipos_bot[equipo]:
		return false
	return juego.red == null or juego.red.duenos[equipo] == str(multiplayer.get_unique_id())


func _mio(i: Insecto) -> bool:
	return i != null and es_mio(i.equipo)


func linea(l: Dictionary) -> void:
	match l.tipo:
		Registro.TURNO:
			_bajas_turno.clear()
			_aereo_turno.clear()
		Registro.DANO:
			_dano(l)
		Registro.BAJA:
			_baja(l)
		Registro.EXPLOSION:
			if l.get("cuantas", 0) >= 3 and _mio(l.get("autor")):
				Trofeos.ganar("FUEGOS_ARTIFICIALES")
		Registro.HABILIDAD:
			_habilidad(l.get("autor"))


func _dano(l: Dictionary) -> void:
	var v: Insecto = l.victima
	_ultimo_dano[v] = l
	var autor: Insecto = l.get("autor")
	if l.causa == "aereo" and _mio(autor) and autor.equipo != v.equipo:
		_aereo_turno[v] = true
		if _aereo_turno.size() >= 3:
			Trofeos.ganar("LLUVIA_DE_FIERRO")
	if v.caparazon and l.cuanto >= CAPARAZON_GOLPE and v.vida > 0 and _mio(v):
		Trofeos.ganar("CAPARAZON_DE_ACERO")


func _baja(l: Dictionary) -> void:
	var v: Insecto = l.victima
	var d: Dictionary = _ultimo_dano.get(v, {})
	var autor: Insecto = d.get("autor", l.get("autor"))
	var causa: String = d.get("causa", "")
	# Autogol: tu propio golpe te deja fuera (o te lanza al agua) al tiro. Si te dañaste antes y
	# después te tiraste al agua por tu cuenta, no cuenta.
	var al_tiro: bool = l.segundos - d.get("segundos", -99) <= AUTOGOL_SEGUNDOS
	if autor == v and _mio(v) and causa != "veneno" and al_tiro:
		Trofeos.ganar("AUTOGOL")
	if not _mio(autor) or autor.equipo == v.equipo:
		return
	match causa:
		"mordida":
			Trofeos.ganar("MORDIDA_DE_GRACIA")
		"patada":
			if l.como == "agua":
				Trofeos.ganar("AL_AGUA_PATO")
		"bazuca":
			if d.get("distancia", 0.0) >= FRANCOTIRADOR_DISTANCIA:
				Trofeos.ganar("FRANCOTIRADOR")
		"llamas":
			Trofeos.ganar("ASADO_DE_DOMINGO")
		"veneno":
			Trofeos.ganar("PICADURA_LENTA")
		"mina":
			Trofeos.ganar("PISASTE_EL_PALITO")
	if v.pegado:
		Trofeos.ganar("PEGADO_COMO_CHICLE")
	if d.get("en_aire", false):
		Trofeos.ganar("TIRO_AL_PLATILLO")
	_bajas_turno[autor.equipo] = _bajas_turno.get(autor.equipo, 0) + 1
	if _bajas_turno[autor.equipo] >= 2:
		Trofeos.ganar("DOS_PAJAROS")


func _habilidad(yo: Insecto) -> void:
	if not _mio(yo):
		return
	if yo.tipo == Config.Tipo.LUCIERNAGA and yo.resultado_habilidad.get("encandilados", []).size() >= 3:
		Trofeos.ganar("APAGA_Y_VAMONOS")
	if yo.tipo == Config.Tipo.HORMIGA and not yo.tunel.is_empty():
		var bloques := 0
		for tramo: Dictionary in yo.tunel:
			for p: Vector3i in tramo.romper:
				if juego.mapa.solido(p):
					bloques += 1
		Trofeos.sumar("TOPO_CON_DIPLOMA", bloques)


func _process(_delta: float) -> void:
	if _cerrada or juego.partida == null or juego.partida.fase != juego.partida.Fase.FIN:
		return
	_cerrada = true
	terminar()


## La partida terminó: los trofeos de haber jugado y de ganar.
func terminar() -> void:
	var jugadores: int = juego.equipos_bot.size()
	if not range(jugadores).any(es_mio):
		return
	Trofeos.ganar("PRIMERAS_PATITAS")
	if juego.mapa.estilo < Mapa.Estilo.AL_AZAR:
		Trofeos.juntar("MOCHILERO", juego.mapa.estilo)
	var ganador: int = juego.partida.resultado
	if not es_mio(ganador):
		return
	Trofeos.ganar("BANDERA_EN_ALTO")
	var mios: Array = juego.insectos.filter(func(i: Insecto) -> bool: return i.equipo == ganador)
	var vivos: Array = mios.filter(func(i: Insecto) -> bool: return i.vivo)
	if vivos.size() == 1 and vivos[0].vida <= ULTIMO_EN_PIE_VIDA:
		Trofeos.ganar("ULTIMO_EN_PIE")
	if mios.size() >= 3 and vivos.size() == mios.size():
		Trofeos.ganar("INTOCABLE")
	if juego.mapa.nivel_agua >= 5:
		Trofeos.ganar("CON_EL_AGUA_AL_CUELLO")
	if jugadores >= 8:
		Trofeos.ganar("REY_DE_LA_ISLA")
	var dificiles := range(jugadores).filter(func(e: int) -> bool:
		return e != ganador and juego.equipos_bot[e] and juego._nivel_de(e) >= 2).size()
	if dificiles >= 3:
		Trofeos.ganar("DOMADOR_DE_BOTS")
	for i: Insecto in mios:
		Trofeos.juntar("ZOOLOGICO_COMPLETO", i.tipo)
