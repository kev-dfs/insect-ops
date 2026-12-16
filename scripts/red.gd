extends Node
## La conexión del juego en red. Crea una partida (anfitrión) o se une a una (invitado) y avisa
## quién entra y sale. Lo demás (la Sala y la partida) usa la red de alto nivel de Godot (RPC) sobre
## la "tubería" que se elija: hoy ENet, gratis y sin servidor; en Steam, la de GodotSteam
## (ver `usar_tuberia`). El juego no sabe cuál tubería se está usando.

signal entro(id: int, nombre: String)
signal salio(id: int)
signal conectado             # el invitado ya está adentro
signal fallo(texto: String)
signal comenzar(opciones: Dictionary)   # el anfitrión empezó la partida (llega a todos)
signal sala_cambio(sala: Dictionary)    # la partida en línea que se arma cambió (llega a todos)
signal mensaje(id: int, texto: String)  # alguien escribió en el chat (llega a todos)

const SalaRed = preload("res://scripts/sala_red.gd")

const PUERTO := 24680
const MAXIMO := SalaRed.MAXIMO - 1   # invitados: 6 en total con el anfitrión
const LARGO_MENSAJE := 80

var nombres := {}            # id de red -> nombre que eligió cada uno
var _mi_nombre := ""
var sala := {}               # la partida que se arma (sala_red.gd); el anfitrión la valida y la reparte


## Crea la partida en este computador, que pasa a ser el anfitrión. Devuelve OK o el error.
func crear(nombre: String, puerto := PUERTO) -> Error:
	var tuberia := ENetMultiplayerPeer.new()
	var error := tuberia.create_server(puerto, MAXIMO)
	if error != OK:
		return error
	usar_tuberia(tuberia)
	nombres = {1: nombre}
	if sala.is_empty():
		sala = SalaRed.nueva({}, nombre)
	sala = SalaRed.sincronizar(sala, nombres)
	return OK


## Se une a la partida de `direccion` (por ejemplo "127.0.0.1" o la de Tailscale).
func unirse(nombre: String, direccion: String, puerto := PUERTO) -> Error:
	var tuberia := ENetMultiplayerPeer.new()
	var error := tuberia.create_client(direccion, puerto)
	if error != OK:
		return error
	_mi_nombre = nombre
	usar_tuberia(tuberia)
	return OK


## Lo que escribe quien se une: "100.64.1.2", "algo.playit.gg:12345" o hasta "https://algo.gg:80/".
## Devuelve [nombre o IP, puerto]; sin puerto escrito, PUERTO.
static func separar(direccion: String) -> Array:
	var texto := direccion.strip_edges().trim_prefix("http://").trim_prefix("https://").trim_suffix("/")
	var partes := texto.rsplit(":", true, 1)
	if partes.size() == 2 and partes[1].is_valid_int():
		return [partes[0], int(partes[1])]
	return [texto, PUERTO]


## Usa cualquier tubería de Godot (ENet, WebSocket o la de Steam).
func usar_tuberia(tuberia: MultiplayerPeer) -> void:
	_conectar_senales()
	multiplayer.multiplayer_peer = tuberia


func cerrar() -> void:
	if multiplayer.multiplayer_peer != null:
		multiplayer.multiplayer_peer.close()
	multiplayer.multiplayer_peer = null
	nombres.clear()


func es_anfitrion() -> bool:
	return multiplayer.is_server()


func mi_id() -> int:
	return multiplayer.get_unique_id()


func _conectar_senales() -> void:
	if multiplayer.peer_disconnected.is_connected(_se_fue):
		return
	multiplayer.peer_disconnected.connect(_se_fue)
	multiplayer.connected_to_server.connect(_ya_conectado)
	multiplayer.connection_failed.connect(func() -> void: fallo.emit("No se pudo conectar con el anfitrión (o la partida ya está llena: %d jugadores como máximo)" % SalaRed.MAXIMO))
	multiplayer.server_disconnected.connect(func() -> void: fallo.emit("El anfitrión cerró la partida"))


func _ya_conectado() -> void:
	_presentarse.rpc_id(1, _mi_nombre)
	conectado.emit()


func _se_fue(id: int) -> void:
	if nombres.erase(id) and es_anfitrion():
		_lista.rpc(nombres)
		_repartir(SalaRed.sincronizar(sala, nombres))
	salio.emit(id)


@rpc("any_peer", "reliable")
func _presentarse(nombre: String) -> void:
	if not es_anfitrion():
		return
	var id := multiplayer.get_remote_sender_id()
	nombres[id] = nombre.strip_edges().left(12) if nombre.strip_edges() != "" else "Jugador %d" % nombres.size()
	_lista.rpc(nombres)
	_repartir(SalaRed.sincronizar(sala, nombres))   # aparece como un jugador más
	entro.emit(id, nombres[id])


@rpc("authority", "reliable")
func _lista(todos: Dictionary) -> void:
	nombres = todos


## Pide un cambio en la Sala ({"que": "elegir", "tipo": 2}, etc.; ver sala_red.gd). El anfitrión lo
## valida y reparte.
func pedir_sala(accion: Dictionary) -> void:
	if es_anfitrion():
		_repartir(SalaRed.aplicar(sala, 1, accion))
	else:
		_pedido_sala.rpc_id(1, accion)


@rpc("any_peer", "reliable")
func _pedido_sala(accion: Dictionary) -> void:
	if es_anfitrion():
		_repartir(SalaRed.aplicar(sala, multiplayer.get_remote_sender_id(), accion))


func _repartir(nueva: Dictionary) -> void:
	_sala.rpc(nueva)


@rpc("authority", "reliable", "call_local")
func _sala(nueva: Dictionary) -> void:
	sala = nueva
	sala_cambio.emit(sala)


## Manda un mensaje al chat. Pasa por el anfitrión, que lo reparte con el id de quien lo escribió.
func decir(texto: String) -> void:
	texto = texto.strip_edges().left(LARGO_MENSAJE)
	if texto == "" or multiplayer.multiplayer_peer == null \
			or multiplayer.multiplayer_peer.get_connection_status() != MultiplayerPeer.CONNECTION_CONNECTED:
		return
	if es_anfitrion():
		_dicho.rpc(1, texto)
	else:
		_a_decir.rpc_id(1, texto)


@rpc("any_peer", "reliable")
func _a_decir(texto: String) -> void:
	texto = texto.strip_edges().left(LARGO_MENSAJE)
	if es_anfitrion() and texto != "":
		_dicho.rpc(multiplayer.get_remote_sender_id(), texto)


@rpc("authority", "reliable", "call_local")
func _dicho(id: int, texto: String) -> void:
	mensaje.emit(id, texto)


## El anfitrión empieza la partida en todos los computadores a la vez, con las mismas opciones
## (incluida la semilla del mapa y el dueño de cada equipo).
func empezar_partida(opciones: Dictionary) -> void:
	if es_anfitrion():
		_comenzar.rpc(opciones)


@rpc("authority", "reliable", "call_local")
func _comenzar(opciones: Dictionary) -> void:
	comenzar.emit(opciones)


## Las direcciones de este computador en la red local (para dictárselas a un amigo).
static func direcciones() -> Array:
	return Array(IP.get_local_addresses()).filter(func(d: String) -> bool:
		return d.count(".") == 3 and not d.begins_with("127.") and not d.begins_with("169.254."))
