extends Node
## Efectos de sonido y música hechos por código, con su volumen.
## Desde cualquier parte: Sonidos.tocar("explosion") o Sonidos.musica("partida").
## La música, la fanfarria y las olas se arman en un hilo aparte al partir el juego.

const Config = preload("res://scripts/config.gd")
const Bitacora = preload("res://scripts/bitacora.gd")
const Musica = preload("res://scripts/musica.gd")

const FRECUENCIA := 22050
const AJUSTES := "user://ajustes.cfg"
const VOCES := 12

static var yo: Node
static var volumen := 80        # 0 a 100: todo el sonido
static var volumen_musica := 60 # 0 a 100: solo la música (dentro del volumen general)
static var tema := ""           # el tema que suena o debería sonar ("" = ninguno)
const SIN_VARIAR := ["victoria"]   # sonidos largos que no cambian de tono al azar
const MUSICA_DB := -9.0            # la música va más baja que los efectos
static var pedidos := {}        # nombre -> veces (lo revisan las pruebas)

var _sonidos := {}
var _voces: Array[AudioStreamPlayer] = []
var _siguiente := 0
var _ultimo := {}               # nombre -> milisegundo en que sonó
var _temas := {}                # nombre -> AudioStreamWAV, a medida que se arman
var _musica: Array[AudioStreamPlayer] = []   # dos, para pasar de un tema a otro suave
var _sonando := 0               # cuál de los dos lleva el tema actual
var _olas := AudioStreamPlayer.new()
var _tarea := -1                # el hilo que arma la música


func _ready() -> void:
	yo = self
	process_mode = Node.PROCESS_MODE_ALWAYS   # los clics de la pausa suenan
	_sonidos = crear_todos()
	for k in VOCES:
		var voz := AudioStreamPlayer.new()
		add_child(voz)
		_voces.append(voz)
	for k in 2:
		var p := AudioStreamPlayer.new()
		p.volume_db = -80.0
		add_child(p)
		_musica.append(p)
	_olas.volume_db = -80.0
	add_child(_olas)
	var ajustes := ConfigFile.new()
	if ajustes.load(AJUSTES) == OK:
		volumen = _leer(ajustes, "volumen", volumen)
		volumen_musica = _leer(ajustes, "musica", volumen_musica)
	_aplicar()
	_tarea = WorkerThreadPool.add_task(_armar_musica)


# Antes de irse, espera a que el otro hilo termine (si no, entregaría a un nodo que ya no existe).
func _exit_tree() -> void:
	if _tarea >= 0:
		WorkerThreadPool.wait_for_task_completion(_tarea)
		_tarea = -1


func _leer(ajustes: ConfigFile, clave: String, antes: int) -> int:
	var guardado = ajustes.get_value("sonido", clave, antes)
	if guardado is int or guardado is float:
		return clampi(int(guardado), 0, 100)
	Bitacora.anotar("AVISO %s guardado no válido (%s); se usa %d" % [clave, guardado, antes])
	return antes


# En otro hilo: arma cada tema y lo entrega al hilo principal apenas está. Primero el que suena
# al abrir el juego (el menú), así la música parte enseguida; la fanfarria recién se usa al ganar.
func _armar_musica() -> void:
	var orden: Array[String] = ["menu", "olas", "partida", "valles", "ruinas", "nevado", "tension", "victoria"]
	for nombre in orden:
		if is_queued_for_deletion():
			return
		var sonido: AudioStreamWAV
		match nombre:
			"olas": sonido = Musica.olas()
			"victoria": sonido = Musica.fanfarria()
			_: sonido = Musica.crear(nombre)
		_listo.call_deferred(nombre, sonido)


func _listo(nombre: String, sonido: AudioStreamWAV) -> void:
	if nombre == "victoria":
		_sonidos[nombre] = sonido
		return
	_temas[nombre] = sonido
	if nombre == "olas":
		_olas.stream = sonido
		_olas.play()
	elif nombre == tema:
		_cambiar_tema()


## Cambia la música: "menu", "partida", "tension" o "" para silencio. Pasa suave de uno a otro.
static func musica(nombre: String) -> void:
	if nombre == tema:
		return
	tema = nombre
	pedidos["musica " + nombre] = pedidos.get("musica " + nombre, 0) + 1
	if yo != null and is_instance_valid(yo):
		yo._cambiar_tema()


## Los últimos segundos del turno: la música sube un poco de tono y de ritmo.
static func apurar(si: bool) -> void:
	if yo == null or not is_instance_valid(yo):
		return
	for p: AudioStreamPlayer in yo._musica:
		p.pitch_scale = 1.12 if si else 1.0


func _cambiar_tema() -> void:
	if tema == "" or not _temas.has(tema):
		return   # se apaga solo en _process; si aún no está listo, sonará apenas se arme
	var actual := _musica[_sonando]
	if actual.stream == _temas[tema] and actual.playing:
		return
	_sonando = 1 - _sonando
	var nuevo := _musica[_sonando]
	nuevo.stream = _temas[tema]
	nuevo.volume_db = -40.0
	nuevo.play()


func _process(delta: float) -> void:
	# Sube el tema que corresponde y baja el otro, de a poco.
	var meta := MUSICA_DB + linear_to_db(maxf(volumen_musica / 100.0, 0.001))
	for k in 2:
		var p := _musica[k]
		var quiero := meta if k == _sonando and tema != "" and volumen_musica > 0 else -60.0
		p.volume_db = move_toward(p.volume_db, quiero, delta * 30.0)
		if p.playing and p.volume_db <= -59.0 and quiero <= -60.0:
			p.stop()
	_olas.volume_db = move_toward(_olas.volume_db, -16.0, delta * 20.0)


static func tocar(nombre: String) -> void:
	pedidos[nombre] = pedidos.get(nombre, 0) + 1
	if yo != null and is_instance_valid(yo) and volumen > 0:
		yo._tocar(nombre)


static func cambiar_volumen(nuevo: int, guardar := true) -> void:
	volumen = clampi(nuevo, 0, 100)
	_aplicar()
	if guardar:
		_guardar()


static func cambiar_musica(nuevo: int, guardar := true) -> void:
	volumen_musica = clampi(nuevo, 0, 100)
	if guardar:
		_guardar()


static func _guardar() -> void:
	var ajustes := ConfigFile.new()
	ajustes.load(AJUSTES)
	ajustes.set_value("sonido", "volumen", volumen)
	ajustes.set_value("sonido", "musica", volumen_musica)
	ajustes.save(AJUSTES)


static func _aplicar() -> void:
	AudioServer.set_bus_mute(0, volumen == 0)
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(volumen / 100.0, 0.001)))


func _tocar(nombre: String) -> void:
	# Varios golpes iguales en el mismo instante suenan como uno.
	var ahora := Time.get_ticks_msec()
	if not _sonidos.has(nombre) or ahora - _ultimo.get(nombre, -1000) < 40:
		return
	_ultimo[nombre] = ahora
	var voz := _voces[_siguiente]
	_siguiente = (_siguiente + 1) % VOCES
	voz.stream = _sonidos[nombre]
	voz.pitch_scale = 1.0 if nombre in SIN_VARIAR else randf_range(0.94, 1.06)
	voz.play()


static func crear_todos() -> Dictionary:
	var azar := RandomNumberGenerator.new()
	azar.seed = 4
	return {
		# nombre: [duración, fuerza, tono inicial, tono final, ruido (0 a 1), suavizado del ruido]
		"bazuca": _crear(azar, 0.45, 0.55, 190.0, 60.0, 0.75, 0.20),
		"bala": _crear(azar, 0.06, 0.40, 260.0, 90.0, 0.85, 0.55),
		"explosion": _crear(azar, 0.90, 0.95, 90.0, 28.0, 0.80, 0.07),
		"tnt": _crear(azar, 1.30, 1.0, 140.0, 22.0, 0.65, 0.12, true),
		"bloque": _crear(azar, 0.12, 0.45, 130.0, 70.0, 0.70, 0.25),
		"fuego": _crear(azar, 0.70, 0.45, 160.0, 90.0, 0.95, 0.60),
		"escopeta": _crear(azar, 0.28, 0.85, 200.0, 50.0, 0.85, 0.30),
		"llamas": _crear(azar, 1.10, 0.50, 110.0, 80.0, 0.97, 0.25),
		"golpe": _crear(azar, 0.22, 0.75, 180.0, 45.0, 0.35, 0.20),
		"mina": _notas([1320.0, 1320.0], 0.07, 0.30),
		"avion": _zumbido(azar, 3.6, 0.42, 128.0, 112.0, 0.4),   # el abejorro que pasa
		"silbido": _crear(azar, 1.40, 0.35, 1500.0, 420.0, 0.02, 0.5),
		"abejita": _zumbido(azar, 0.9, 0.22, 330.0, 250.0, 0.1),   # cada abeja kamikaze que baja
		"chapoteo": _crear(azar, 0.32, 0.16, 420.0, 150.0, 0.85, 0.3),   # un pez que salta en el mar
		"salto": _crear(azar, 0.16, 0.30, 260.0, 620.0, 0.0, 1.0),
		"agua": _crear(azar, 0.55, 0.55, 500.0, 160.0, 0.92, 0.35),
		"dano": _crear(azar, 0.20, 0.35, 340.0, 120.0, 0.15, 0.5, true),
		"habilidad": _crear(azar, 0.28, 0.35, 420.0, 1100.0, 0.05, 0.5),
		"turno": _notas([523.0, 784.0], 0.11, 0.30),
		"fin": _notas([523.0, 659.0, 784.0, 1047.0], 0.17, 0.35),
		"logro": _notas([784.0, 1175.0], 0.09, 0.32),   # una tarea cumplida (tutorial)
		"clic": _crear(azar, 0.05, 0.30, 880.0, 660.0, 0.0, 1.0),
		# Los últimos segundos del turno: un tic por segundo, y los 3 últimos más agudos.
		"tic": _notas([1250.0], 0.05, 0.28),
		"tac": _notas([1660.0], 0.06, 0.34),
		# Reacciones (reacciones.gd).
		"coro": _coro([440.0, 554.4, 659.3, 880.0], 1.5, 0.30),   # "¡Aleluya!" de la granada
		"sirena": _crear(azar, 1.20, 0.22, 600.0, 900.0, 0.0, 1.0, true),
		"enojo": _crear(azar, 0.22, 0.30, 150.0, 110.0, 0.10, 0.5, true),
		"risa": _notas([880.0, 740.0, 880.0, 740.0], 0.06, 0.22),
		# Alguien quedó fuera: un golpe grave y tres notas que caen.
		"fuera": _notas([392.0, 311.1, 196.0], 0.13, 0.34),
		"remate": _crear(azar, 0.45, 0.9, 120.0, 38.0, 0.55, 0.15),
		"mmm": _coro([196.0], 0.6, 0.20),
	}


## Un acorde sostenido con vibrato y algo de armónicos, que entra suave: suena a coro ("aaah").
static func _coro(tonos: Array, segundos: float, fuerza: float) -> AudioStreamWAV:
	var n := int(segundos * FRECUENCIA)
	var datos := PackedByteArray()
	datos.resize(n * 2)
	for k in n:
		var t := k / float(n)
		var s := k / float(FRECUENCIA)
		var v := 0.0
		for f: float in tonos:
			var vibrato := 1.0 + 0.012 * sin(TAU * 5.5 * s)
			var fase := TAU * f * vibrato * s
			v += sin(fase) + 0.45 * sin(2.0 * fase) + 0.2 * sin(3.0 * fase)
		v /= tonos.size() * 1.65
		var sobre := minf(1.0, t / 0.18) * minf(1.0, (1.0 - t) / 0.35)
		datos.encode_s16(k * 2, int(clampf(v * sobre * fuerza * 2.0, -1.0, 1.0) * 32000.0))
	return _wav(datos)


## Un zumbido de insecto: una onda "de sierra" suave (muchos armónicos, como alas que vibran), con
## un temblor del tono y un latido del volumen. Sube y baja de tono como si pasara cerca (`desde` a
## `hasta`); `entrada` es la parte del principio en que se va acercando (sube el volumen).
static func _zumbido(azar: RandomNumberGenerator, segundos: float, fuerza: float, desde: float,
		hasta: float, entrada: float) -> AudioStreamWAV:
	var n := int(segundos * FRECUENCIA)
	var datos := PackedByteArray()
	datos.resize(n * 2)
	var fase := 0.0
	var aire := 0.0
	for k in n:
		var t := k / float(n)
		var s := k / float(FRECUENCIA)
		var tono := lerpf(desde, hasta, smoothstep(0.3, 0.7, t)) * (1.0 + 0.025 * sin(TAU * 6.0 * s))
		fase += TAU * tono / FRECUENCIA
		var onda := 0.0
		for h in range(1, 7):   # sierra con 6 armónicos: áspera como un ala, sin pitar
			onda += sin(fase * h) / h * (0.85 if h % 2 == 0 else 1.0)
		onda *= 0.55
		aire += (azar.randf_range(-1.0, 1.0) - aire) * 0.2   # un poco de soplido
		var latido := 0.82 + 0.18 * sin(TAU * 23.0 * s)
		var sobre := minf(1.0, t / maxf(entrada, 0.01)) * minf(1.0, (1.0 - t) / 0.3)
		var v := (onda + aire * 0.25) * latido * sobre * fuerza
		datos.encode_s16(k * 2, int(clampf(v, -1.0, 1.0) * 32000.0))
	return _wav(datos)


static func _crear(azar: RandomNumberGenerator, segundos: float, fuerza: float, desde: float,
		hasta: float, ruido: float, suave: float, cuadrada := false) -> AudioStreamWAV:
	var n := int(segundos * FRECUENCIA)
	var datos := PackedByteArray()
	datos.resize(n * 2)
	var fase := 0.0
	var filtrado := 0.0
	for k in n:
		var t := k / float(n)
		fase += TAU * lerpf(desde, hasta, t) / FRECUENCIA
		var onda := sin(fase)
		if cuadrada:
			onda = signf(onda) * 0.6
		filtrado += (azar.randf_range(-1.0, 1.0) - filtrado) * suave
		var v := lerpf(onda, filtrado / sqrt(suave), ruido)
		# Sube en 5 milésimas y se apaga de a poco.
		var sobre := minf(1.0, k / (0.005 * FRECUENCIA)) * pow(1.0 - t, 2.0)
		datos.encode_s16(k * 2, int(clampf(v * sobre * fuerza, -1.0, 1.0) * 32000.0))
	return _wav(datos)


static func _notas(tonos: Array, cada: float, fuerza: float) -> AudioStreamWAV:
	var n := int(cada * FRECUENCIA)
	var datos := PackedByteArray()
	datos.resize(n * tonos.size() * 2)
	for nota in tonos.size():
		for k in n:
			var t := k / float(n)
			var sobre := minf(1.0, k / (0.005 * FRECUENCIA)) * (1.0 - t)
			var v: float = sin(TAU * tonos[nota] * k / FRECUENCIA) * sobre * fuerza
			datos.encode_s16((nota * n + k) * 2, int(v * 32000.0))
	return _wav(datos)


static func _wav(datos: PackedByteArray) -> AudioStreamWAV:
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = FRECUENCIA
	w.data = datos
	return w
