extends Node
## Efectos de sonido hechos por código y su volumen.
## Desde cualquier parte: Sonidos.tocar("explosion")

const Config = preload("res://scripts/config.gd")
const Bitacora = preload("res://scripts/bitacora.gd")

const FRECUENCIA := 22050
const AJUSTES := "user://ajustes.cfg"
const VOCES := 12

static var yo: Node
static var volumen := 80        # 0 a 100
static var pedidos := {}        # nombre -> veces (lo revisan las pruebas)

var _sonidos := {}
var _voces: Array[AudioStreamPlayer] = []
var _siguiente := 0
var _ultimo := {}               # nombre -> milisegundo en que sonó


func _ready() -> void:
	yo = self
	process_mode = Node.PROCESS_MODE_ALWAYS   # los clics de la pausa suenan
	_sonidos = crear_todos()
	for k in VOCES:
		var voz := AudioStreamPlayer.new()
		add_child(voz)
		_voces.append(voz)
	var ajustes := ConfigFile.new()
	if ajustes.load(AJUSTES) == OK:
		var guardado = ajustes.get_value("sonido", "volumen", volumen)
		if guardado is int or guardado is float:
			volumen = clampi(int(guardado), 0, 100)
		else:
			Bitacora.anotar("AVISO volumen guardado no válido (%s); se usa %d" % [guardado, volumen])
	_aplicar()


static func tocar(nombre: String) -> void:
	pedidos[nombre] = pedidos.get(nombre, 0) + 1
	if yo != null and is_instance_valid(yo) and volumen > 0:
		yo._tocar(nombre)


static func cambiar_volumen(nuevo: int, guardar := true) -> void:
	volumen = clampi(nuevo, 0, 100)
	_aplicar()
	if guardar:
		var ajustes := ConfigFile.new()
		ajustes.set_value("sonido", "volumen", volumen)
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
	voz.pitch_scale = randf_range(0.94, 1.06)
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
		"avion": _crear(azar, 3.60, 0.50, 95.0, 70.0, 0.35, 0.06, true),
		"silbido": _crear(azar, 1.40, 0.35, 1500.0, 420.0, 0.02, 0.5),
		"salto": _crear(azar, 0.16, 0.30, 260.0, 620.0, 0.0, 1.0),
		"agua": _crear(azar, 0.55, 0.55, 500.0, 160.0, 0.92, 0.35),
		"dano": _crear(azar, 0.20, 0.35, 340.0, 120.0, 0.15, 0.5, true),
		"habilidad": _crear(azar, 0.28, 0.35, 420.0, 1100.0, 0.05, 0.5),
		"turno": _notas([523.0, 784.0], 0.11, 0.30),
		"fin": _notas([523.0, 659.0, 784.0, 1047.0], 0.17, 0.35),
		"clic": _crear(azar, 0.05, 0.30, 880.0, 660.0, 0.0, 1.0),
	}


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
