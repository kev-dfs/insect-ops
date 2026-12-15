extends RefCounted
## Música hecha por código, estilo consola antigua: bajo, acordes suaves, melodía y batería.
## Cada tema es un ciclo de 8 compases que se repite sin cortes.
## Se arma en un hilo aparte (tarda un par de segundos) para no trabar el juego.

const FRECUENCIA := 22050

## Temas: tempo, acordes (uno por compás, notas MIDI) y melodía (8 corcheas por compás, 0 = silencio).
const TEMAS := {
	# Menú: aventura, La menor.
	"menu": {
		"tempo": 112.0, "bateria": 1, "fuerza": 0.9,
		"acordes": [[57, 60, 64], [53, 57, 60], [48, 52, 55], [55, 59, 62],
			[57, 60, 64], [53, 57, 60], [55, 59, 62], [52, 56, 59]],
		"melodia": [
			69, 0, 72, 0, 76, 74, 72, 69,
			65, 0, 69, 0, 72, 0, 69, 72,
			67, 0, 72, 0, 76, 77, 76, 72,
			74, 0, 71, 0, 67, 0, 71, 74,
			76, 0, 77, 76, 74, 72, 74, 76,
			77, 0, 76, 74, 72, 0, 69, 72,
			74, 0, 71, 72, 74, 0, 76, 0,
			71, 0, 68, 0, 64, 0, 0, 0],
	},
	# En la partida: más tranquila, para no cansar; Re menor.
	"partida": {
		"tempo": 96.0, "bateria": 1, "fuerza": 0.6,
		"acordes": [[50, 53, 57], [46, 50, 53], [53, 57, 60], [48, 52, 55],
			[50, 53, 57], [46, 50, 53], [43, 46, 50], [45, 49, 52]],
		"melodia": [
			62, 0, 0, 65, 0, 0, 69, 0,
			70, 0, 0, 69, 0, 0, 65, 0,
			65, 0, 0, 69, 0, 72, 0, 0,
			72, 0, 0, 70, 0, 69, 67, 0,
			74, 0, 0, 72, 0, 0, 69, 0,
			70, 0, 69, 0, 67, 0, 65, 0,
			67, 0, 0, 70, 0, 74, 0, 0,
			73, 0, 0, 0, 69, 0, 0, 0],
	},
	# Valles: alegre, Sol mayor, para caminar entre cerros.
	"valles": {
		"tempo": 108.0, "bateria": 1, "fuerza": 0.6,
		"acordes": [[55, 59, 62], [52, 55, 59], [48, 52, 55], [50, 54, 57],
			[55, 59, 62], [52, 55, 59], [45, 48, 52], [50, 54, 57]],
		"melodia": [
			67, 0, 71, 0, 74, 0, 71, 0,
			76, 0, 74, 0, 71, 0, 67, 0,
			72, 0, 76, 0, 79, 0, 76, 72,
			74, 0, 78, 0, 74, 0, 69, 0,
			79, 0, 78, 0, 76, 0, 74, 0,
			71, 0, 74, 0, 76, 0, 0, 0,
			72, 0, 71, 0, 69, 0, 72, 0,
			74, 0, 0, 0, 66, 0, 0, 0],
	},
	# Ruinas y pueblo: misterio, Mi menor, lenta y con la melodía suave.
	"ruinas": {
		"tempo": 88.0, "bateria": 1, "fuerza": 0.6, "melodia_con": "triangulo",
		"acordes": [[52, 55, 59], [48, 52, 55], [45, 48, 52], [47, 51, 54],
			[52, 55, 59], [48, 52, 55], [50, 54, 57], [47, 51, 54]],
		"melodia": [
			64, 0, 0, 67, 0, 0, 71, 0,
			72, 0, 0, 71, 0, 0, 67, 0,
			69, 0, 72, 0, 76, 0, 0, 0,
			75, 0, 0, 0, 71, 0, 0, 0,
			76, 0, 0, 74, 0, 0, 71, 0,
			72, 0, 71, 0, 67, 0, 64, 0,
			66, 0, 0, 69, 0, 0, 74, 0,
			71, 0, 0, 0, 63, 0, 0, 0],
	},
	# Nevado: claro, Re mayor, con la melodía como campanitas.
	"nevado": {
		"tempo": 100.0, "bateria": 1, "fuerza": 0.55, "melodia_con": "triangulo",
		"acordes": [[50, 54, 57], [45, 49, 52], [47, 50, 54], [43, 47, 50],
			[50, 54, 57], [45, 49, 52], [43, 47, 50], [45, 49, 52]],
		"melodia": [
			74, 0, 78, 0, 81, 0, 78, 0,
			76, 0, 73, 0, 69, 0, 73, 0,
			74, 0, 78, 0, 83, 0, 81, 78,
			79, 0, 0, 0, 74, 0, 0, 0,
			81, 0, 78, 0, 74, 0, 78, 0,
			76, 0, 0, 73, 0, 0, 69, 0,
			71, 0, 74, 0, 79, 0, 78, 76,
			76, 0, 0, 0, 73, 0, 0, 0],
	},
	# Cuando el agua ya sube: lo mismo, más rápido y con batería más pesada.
	"tension": {
		"tempo": 128.0, "bateria": 2, "fuerza": 0.75,
		"acordes": [[50, 53, 57], [46, 50, 53], [50, 53, 57], [45, 49, 52],
			[50, 53, 57], [46, 50, 53], [43, 46, 50], [45, 49, 52]],
		"melodia": [
			74, 0, 74, 72, 74, 0, 77, 0,
			74, 0, 70, 0, 69, 0, 65, 0,
			74, 0, 74, 72, 74, 0, 81, 0,
			79, 0, 77, 0, 76, 0, 73, 0,
			74, 0, 74, 72, 74, 0, 77, 0,
			78, 0, 77, 0, 74, 0, 70, 0,
			70, 0, 69, 0, 67, 0, 65, 0,
			64, 0, 0, 0, 61, 0, 0, 0],
	},
}


## El tema de la partida según el estilo de la isla (los números de Mapa.Estilo).
static func tema_de(estilo: int) -> String:
	match estilo:
		2: return "valles"
		3, 5: return "ruinas"
		4: return "nevado"
	return "partida"   # llanura y colinas


static func frecuencia(midi: float) -> float:
	return 440.0 * pow(2.0, (midi - 69.0) / 12.0)


## Arma un tema completo, listo para repetirse.
static func crear(nombre: String) -> AudioStreamWAV:
	var tema: Dictionary = TEMAS[nombre]
	var corchea: float = 30.0 / float(tema.tempo)
	var compas := corchea * 8.0
	var compases: int = tema.acordes.size()
	var largo := int(compas * compases * FRECUENCIA)
	var buffer := PackedFloat32Array()
	buffer.resize(largo)
	var azar := RandomNumberGenerator.new()
	azar.seed = 7
	for c in compases:
		var inicio := c * compas
		var acorde: Array = tema.acordes[c]
		# Acordes suaves todo el compás.
		for nota in acorde:
			_nota(buffer, inicio, compas, frecuencia(nota), 0.045, "suave")
		# Bajo: la nota del acorde, una octava abajo, en negras.
		for negra in 4:
			var tono: float = acorde[0] - 12 + (12 if negra % 2 == 1 and tema.bateria == 2 else 0)
			_nota(buffer, inicio + negra * corchea * 2.0, corchea * 1.8, frecuencia(tono), 0.22, "triangulo")
		# Melodía.
		for k in 8:
			var m: int = tema.melodia[c * 8 + k]
			if m == 0:
				continue
			var dura := corchea
			var j := k + 1
			while j < 8 and tema.melodia[c * 8 + j] == 0 and dura < corchea * 3.0:
				dura += corchea
				j += 1
			_nota(buffer, inicio + k * corchea, dura * 0.95, frecuencia(m), 0.11, tema.get("melodia_con", "cuadrada"))
		# Batería.
		for k in 8:
			var t := inicio + k * corchea
			if k % 4 == 0 or (tema.bateria == 2 and k % 4 == 3 and k > 0):
				_bombo(buffer, t)
			if k % 4 == 2:
				_caja(buffer, t, azar)
			if tema.bateria == 2 or k % 2 == 0:
				_platillo(buffer, t, azar, 0.035 if k % 2 == 0 else 0.022)
	return _a_wav(buffer, tema.fuerza, true)


## Fanfarria de victoria: arpegio que sube y un acorde largo con redoble.
static func fanfarria() -> AudioStreamWAV:
	var corchea := 30.0 / 150.0
	var largo := int((corchea * 6.0 + 2.2) * FRECUENCIA)
	var buffer := PackedFloat32Array()
	buffer.resize(largo)
	var azar := RandomNumberGenerator.new()
	azar.seed = 9
	var subida := [60, 64, 67, 72, 67, 72]
	for k in subida.size():
		_nota(buffer, k * corchea, corchea * 0.9, frecuencia(subida[k]), 0.16, "cuadrada")
		_nota(buffer, k * corchea, corchea * 0.9, frecuencia(subida[k] - 12), 0.1, "triangulo")
	var final := corchea * 6.0
	for nota in [60, 64, 67, 72, 76]:
		_nota(buffer, final, 2.0, frecuencia(nota), 0.07, "suave")
	_nota(buffer, final, 1.6, frecuencia(84), 0.12, "cuadrada")
	_nota(buffer, final, 2.0, frecuencia(36), 0.3, "triangulo")
	for k in 10:   # redoble
		_caja(buffer, corchea * 3.0 + k * corchea * 0.3, azar)
	_bombo(buffer, final)
	_platillo(buffer, final, azar, 0.12, 1.4)
	return _a_wav(buffer, 1.0, false)


## Olas del mar: ruido suave que va y viene. Se repite sin cortes.
static func olas() -> AudioStreamWAV:
	var segundos := 8.0
	var n := int(segundos * FRECUENCIA)
	var buffer := PackedFloat32Array()
	buffer.resize(n)
	var azar := RandomNumberGenerator.new()
	azar.seed = 11
	var filtrado := 0.0
	var mas_filtrado := 0.0
	for k in n:
		filtrado += (azar.randf_range(-1.0, 1.0) - filtrado) * 0.08
		mas_filtrado += (filtrado - mas_filtrado) * 0.2
		var t := k / float(n)
		# Dos olas por ciclo, que vuelven a empezar igual al final.
		var ola := 0.35 + 0.65 * pow(0.5 - 0.5 * cos(t * TAU * 2.0), 2.0)
		buffer[k] = mas_filtrado * ola * 2.2
	# Que el final empalme con el principio.
	var empalme := int(0.3 * FRECUENCIA)
	for k in empalme:
		var f := k / float(empalme)
		buffer[k] = buffer[k] * f + buffer[n - empalme + k] * (1.0 - f)
	return _a_wav(buffer.slice(0, n - empalme), 0.8, true)


# Suma una nota al buffer. Formas: "cuadrada" (melodía), "triangulo" (bajo), "suave" (acordes).
static func _nota(buffer: PackedFloat32Array, desde: float, dura: float, hz: float, fuerza: float,
		forma: String) -> void:
	var a := int(desde * FRECUENCIA)
	var n := mini(int(dura * FRECUENCIA), buffer.size() - a)
	var fase := 0.0
	var paso := hz / FRECUENCIA
	var ataque := 0.01 * FRECUENCIA if forma != "suave" else 0.12 * FRECUENCIA
	for k in n:
		var t := k / float(n)
		var sobre := minf(1.0, k / ataque)
		if forma == "suave":
			sobre *= 1.0 - t * 0.4
		else:
			sobre *= pow(1.0 - t, 0.6)
		var vibrato := 1.0 + (0.004 * sin(k * TAU * 5.5 / FRECUENCIA) if forma == "cuadrada" and k > 0.12 * FRECUENCIA else 0.0)
		fase = fmod(fase + paso * vibrato, 1.0)
		var v := 0.0
		match forma:
			"cuadrada":
				v = 1.0 if fase < 0.25 else -0.35   # pulso al 25 %: suena a consola antigua
			"triangulo":
				v = 4.0 * absf(fase - 0.5) - 1.0
			_:
				v = sin(fase * TAU) * 0.7 + sin(fase * TAU * 2.0) * 0.2
		buffer[a + k] += v * sobre * fuerza


static func _bombo(buffer: PackedFloat32Array, desde: float) -> void:
	var a := int(desde * FRECUENCIA)
	var n := mini(int(0.22 * FRECUENCIA), buffer.size() - a)
	var fase := 0.0
	for k in n:
		var t := k / float(n)
		fase += TAU * lerpf(120.0, 42.0, sqrt(t)) / FRECUENCIA
		buffer[a + k] += sin(fase) * pow(1.0 - t, 2.0) * 0.5


static func _caja(buffer: PackedFloat32Array, desde: float, azar: RandomNumberGenerator) -> void:
	var a := int(desde * FRECUENCIA)
	var n := mini(int(0.14 * FRECUENCIA), buffer.size() - a)
	for k in n:
		var t := k / float(n)
		var ruido := azar.randf_range(-1.0, 1.0)
		var tono := sin(TAU * 190.0 * k / FRECUENCIA) * 0.4
		buffer[a + k] += (ruido * 0.7 + tono) * pow(1.0 - t, 3.0) * 0.22


static func _platillo(buffer: PackedFloat32Array, desde: float, azar: RandomNumberGenerator, fuerza: float,
		dura := 0.05) -> void:
	var a := int(desde * FRECUENCIA)
	var n := mini(int(dura * FRECUENCIA), buffer.size() - a)
	var antes := 0.0
	for k in n:
		var ruido := azar.randf_range(-1.0, 1.0)
		buffer[a + k] += (ruido - antes) * pow(1.0 - k / float(n), 2.0) * fuerza   # solo lo agudo
		antes = ruido


static func _a_wav(buffer: PackedFloat32Array, fuerza: float, repetir: bool) -> AudioStreamWAV:
	var pico := 0.001
	for v in buffer:
		pico = maxf(pico, absf(v))
	var escala := fuerza * 0.9 / pico
	var datos := PackedByteArray()
	datos.resize(buffer.size() * 2)
	for k in buffer.size():
		datos.encode_s16(k * 2, int(clampf(buffer[k] * escala, -1.0, 1.0) * 32000.0))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = FRECUENCIA
	w.data = datos
	if repetir:
		w.loop_mode = AudioStreamWAV.LOOP_FORWARD
		w.loop_end = buffer.size()
	return w
