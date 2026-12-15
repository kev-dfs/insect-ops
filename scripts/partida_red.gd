extends Node
## La partida en red, "paso a paso a la par" (lockstep): todos los computadores corren la misma
## simulación (`juego.paso`) con los mismos mandos, en el mismo orden. Por la red solo viaja el
## mando de quien juega (hacia dónde se mueve, hacia dónde apunta, qué apretó).
## - El anfitrión manda: da cada paso y se lo envía a todos, con el mando que corresponde.
## - El invitado al que le toca envía su mando al anfitrión, y da los pasos que le llegan.
## - Cada segundo el anfitrión manda una "huella" de la partida; si un invitado calcula otra cosa,
##   se avisa (desincronizado).
## - Si un invitado se va, un bot toma su equipo: el anfitrión elige el paso y todos lo cambian
##   justo antes de ese paso, así siguen calculando lo mismo. (Volver a mitad de partida no se puede:
##   habría que rehacer toda la partida en su computador.)

signal desincronizado(paso: int)

const PASOS_POR_CUADRO := 8     # cuántos pasos atrasados alcanza a ponerse al día en un cuadro
const SIN_NOTICIAS := 0.3       # segundos sin mando del invitado: su insecto se queda quieto
const CADA_HUELLA := 60

var juego: Node
var duenos: Array = []          # por equipo: id de red del dueño ("1" el anfitrión), o "" si es bot
var pasos := 0                  # pasos dados
var _pendientes: Array = []     # [paso, delta, mando] que llegaron del anfitrión (invitado)
var _huellas := {}              # paso -> huella del anfitrión, para comparar (invitado)
var _remoto := {}               # último mando del invitado al que le toca (anfitrión)
var _acciones_remotas: Array = []
var _hace := 0.0                # segundos desde el último mando del invitado
var desfases := 0               # veces que la huella no coincidió
var _activo := -1
var _cambios: Array = []        # [paso, equipo]: antes de ese paso, el equipo pasa a ser bot


func _init(el_juego: Node, duenos_por_equipo: Array) -> void:
	juego = el_juego
	duenos = duenos_por_equipo
	name = "PartidaRed"


func _ready() -> void:
	multiplayer.peer_disconnected.connect(_se_fue)


## Un invitado se desconectó: sus equipos los juega un bot desde el próximo paso.
func _se_fue(id: int) -> void:
	if not es_anfitrion() or juego.partida == null:
		return
	for equipo in duenos.size():
		if duenos[equipo] == str(id):
			_a_bot.rpc(pasos + 1, equipo)


@rpc("authority", "reliable", "call_local")
func _a_bot(numero: int, equipo: int) -> void:
	_cambios.append([numero, equipo])


func _aplicar_cambios(numero: int) -> void:
	for c: Array in _cambios.duplicate():
		if c[0] <= numero:
			_cambios.erase(c)
			duenos[c[1]] = ""
			juego.pasar_a_bot(c[1])


func es_anfitrion() -> bool:
	return multiplayer.is_server()


## ¿Le toca jugar a alguien de este computador?
func me_toca() -> bool:
	if not _conectado():
		return false
	var equipo: int = juego.partida.actual().equipo
	return duenos[equipo] == str(multiplayer.get_unique_id())


func _conectado() -> bool:
	var tuberia := multiplayer.multiplayer_peer
	return tuberia != null and tuberia.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED


func paso_de_red(delta: float) -> void:
	if not _conectado():
		return   # se cortó (por ejemplo, el anfitrión cerró): la partida queda quieta y principal avisa
	if es_anfitrion():
		_paso_anfitrion(delta)
	else:
		_paso_invitado(delta)


func _paso_anfitrion(delta: float) -> void:
	if juego.activo != _activo:
		# Cambió el turno: el mando del que jugaba antes ya no sirve.
		_activo = juego.activo
		_remoto = {}
		_acciones_remotas = []
	var mando := {}
	if not juego.es_turno_bot():
		if me_toca():
			mando = juego.mando_local(delta)
		elif not _remoto.is_empty():
			_hace += delta
			mando = _remoto.duplicate()
			if _hace > SIN_NOTICIAS:
				mando.direccion = Vector2.ZERO
				mando.subir = 0.0
				mando.correr = false
			mando.acciones = _acciones_remotas
			_acciones_remotas = []
	_aplicar_cambios(pasos + 1)
	if juego.es_turno_bot():
		mando = {}
	juego.paso(delta, mando)
	pasos += 1
	_paso_del_anfitrion.rpc(pasos, delta, mando)
	if pasos % CADA_HUELLA == 0:
		_huella_del_anfitrion.rpc(pasos, juego.huella())


func _paso_invitado(delta: float) -> void:
	if me_toca():
		var mando: Dictionary = juego.mando_local(delta)
		var acciones: Array = mando.acciones
		mando.acciones = []
		_mando_del_invitado.rpc_id(1, mando)
		if not acciones.is_empty():
			_acciones_del_invitado.rpc_id(1, acciones)
	var dados := 0
	while not _pendientes.is_empty() and dados < PASOS_POR_CUADRO:
		var p: Array = _pendientes.pop_front()
		_aplicar_cambios(p[0])
		_dar_paso(p[1], p[2])
		pasos = p[0]
		dados += 1
		if _huellas.has(pasos):
			if _huellas[pasos] != juego.huella():
				desfases += 1
				desincronizado.emit(pasos)
			_huellas.erase(pasos)


## El invitado que juega mantiene su propia mira mientras llegan sus pasos confirmados: la simulación
## usa lo confirmado (igual que todos), pero la cámara no salta hacia atrás.
func _dar_paso(delta: float, mando: Dictionary) -> void:
	var mio := me_toca()
	var antes := [juego.activo, juego.giro, juego.inclinacion, juego._marca, juego._rumbo_aereo]
	juego.paso(delta, mando)
	if mio and juego.activo == antes[0] and me_toca():
		juego.giro = antes[1]
		juego.inclinacion = antes[2]
		juego._marca = antes[3]
		juego._rumbo_aereo = antes[4]


@rpc("authority", "reliable")
func _paso_del_anfitrion(numero: int, delta: float, mando: Dictionary) -> void:
	_pendientes.append([numero, delta, mando])


@rpc("authority", "reliable")
func _huella_del_anfitrion(numero: int, huella: int) -> void:
	_huellas[numero] = huella


# Solo cuenta el mando de quien es dueño del equipo que juega.
func _del_que_juega() -> bool:
	var equipo: int = juego.partida.actual().equipo
	return duenos[equipo] == str(multiplayer.get_remote_sender_id())


@rpc("any_peer", "unreliable_ordered")
func _mando_del_invitado(mando: Dictionary) -> void:
	if es_anfitrion() and _del_que_juega():
		_remoto = mando
		_hace = 0.0


@rpc("any_peer", "reliable")
func _acciones_del_invitado(acciones: Array) -> void:
	if es_anfitrion() and _del_que_juega():
		_acciones_remotas.append_array(acciones)
