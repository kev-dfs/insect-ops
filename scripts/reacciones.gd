extends Node3D
## Lo que le da vida a la partida sin cambiar las reglas: globos sobre los insectos y sonidos.
## - Al atacar, el insecto grita algo según el arma ("¡Aleluya!" con la granada, con coro).
## - Al recibir daño, cara de enojo; sus rivales que miran, cara de risa.
## - Si el que juega se queda quieto pensando, una nube con "mmm…" (los bots, mientras calculan).
## - Los últimos 5 segundos del turno suenan con un tic cada segundo (ver juego.gd).
## Solo mira la partida (el historial y el estado): no cambia nada, así en línea no se desfasa.

const Config = preload("res://scripts/config.gd")
const Insecto = preload("res://scripts/insecto.gd")
const Registro = preload("res://scripts/registro.gd")
const Partida = preload("res://scripts/partida.gd")
const Armas = preload("res://scripts/armas.gd")
const Iconos = preload("res://scripts/iconos.gd")
const Sonidos = preload("res://scripts/sonidos.gd")
const Bot = preload("res://scripts/bot.gd")

const DURA := 1.8             # segundos que se ve un globo
const PENSAR_DESDE := 5.0     # segundos quieto antes de la nube de "mmm…"
const BOT_PENSAR_DESDE := 1.2
const ALTO := 2.3             # sobre el insecto (sobre su número de vida)
# Lo que grita al atacar, por arma (en el orden de Armas.Arma) y el sonido que lo acompaña.
const GRITOS := [
	["¡Fuego!", ""], ["¡Ratatatá!", ""], ["¡Ojo, que explota!", ""], ["¡Aleluya!", "coro"],
	["¡Pum!", ""], ["Mira dónde pisas…", ""], ["¡A la parrilla!", ""], ["¡Cúbranse!", "sirena"],
	["Ni lo vio venir", ""], ["¡Jonrón!", ""], ["¡Semillas para todos!", ""], ["¡A refrescarse!", ""],
	["¡Corre, hormiguita!", ""],
]

var juego: Node
var _globos := {}             # insecto -> {nodo, queda}
var _quieto := 0.0
var _antes := {}              # pos y giro del que juega, para saber si se movió
var _fase_antes := -1
var _ultimo_enojo := -10.0    # para no repetir el sonido de golpe en golpe (metralleta)
var gritos_dados: Array[String] = []   # (pruebas)
var caras_puestas: Array[String] = []  # (pruebas)


func _init(el_juego: Node) -> void:
	juego = el_juego
	name = "Reacciones"


func _ready() -> void:
	juego.registro.anotada.connect(linea)


func linea(l: Dictionary) -> void:
	if l.tipo != Registro.DANO:
		return
	var v: Insecto = l.get("victima")
	var autor: Insecto = l.get("autor")
	if v == null:
		return
	if v.vivo:
		poner(v, "cara_enojada", "")
		if juego.reloj_partida - _ultimo_enojo > 0.8:
			_ultimo_enojo = juego.reloj_partida
			Sonidos.tocar("enojo")
	if autor == null or autor == v:
		return
	var rieron := false
	for i: Insecto in juego.insectos:
		if i.vivo and i.equipo == autor.equipo and i != autor and not _globos.has(i):
			poner(i, "cara_risa", "")
			rieron = true
	if rieron:
		Sonidos.tocar("risa")


## Un globo sobre el insecto: una cara (ícono) o un texto. Reemplaza el que tenga.
func poner(i: Insecto, cara: String, texto: String, dura := DURA) -> void:
	quitar(i)
	var nodo: Node3D
	if cara != "":
		var s := Sprite3D.new()
		s.texture = Iconos.textura(cara)
		s.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		s.fixed_size = true
		s.pixel_size = 0.0075 * 12.0 / Iconos.LADO   # el mismo tamaño que tenía el ícono de 12 píxeles
		s.no_depth_test = true
		s.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		s.render_priority = 5
		nodo = s
		caras_puestas.append(cara)
	else:
		var t := Label3D.new()
		t.text = texto
		t.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		t.fixed_size = true
		t.pixel_size = 0.0016
		t.font_size = 34
		t.outline_size = 12
		t.no_depth_test = true
		t.modulate = Color(1.0, 0.95, 0.75)
		t.render_priority = 5
		nodo = t
	add_child(nodo)
	nodo.position = i.pos + Vector3.UP * ALTO
	_globos[i] = {"nodo": nodo, "queda": dura, "dura": dura}


func quitar(i: Insecto) -> void:
	if _globos.has(i):
		_globos[i].nodo.queue_free()
		_globos.erase(i)


func gritar(i: Insecto, arma: int) -> void:
	var texto: String = "¡%s!" % Config.NOMBRES_ATAQUE[i.tipo] if arma >= GRITOS.size() else GRITOS[arma][0]
	poner(i, "", texto)
	gritos_dados.append(texto)
	if arma < GRITOS.size() and GRITOS[arma][1] != "":
		Sonidos.tocar(GRITOS[arma][1])


func _process(delta: float) -> void:
	if juego.partida == null:
		return
	var p: Partida = juego.partida
	var yo: Insecto = p.actual()
	# Al pasar de apuntar a disparar: el grito del arma.
	if _fase_antes == Partida.Fase.APUNTAR and p.fase == Partida.Fase.DISPARO:
		gritar(yo, juego.arma)
	_fase_antes = p.fase
	_pensar(delta, p, yo)
	for i: Insecto in _globos.keys():
		var g: Dictionary = _globos[i]
		g.queda -= delta
		if g.queda <= 0.0 or not (i.vivo or i.por_explotar):
			quitar(i)
			continue
		var nodo: Node3D = g.nodo
		nodo.position = i.pos + Vector3.UP * (ALTO + 0.15 * sin((g.dura - g.queda) * 6.0))
		var aparece := clampf((g.dura - g.queda) / 0.15, 0.0, 1.0)   # crece al aparecer
		nodo.scale = Vector3.ONE * lerpf(0.4, 1.0, aparece)
		if nodo is Label3D:
			(nodo as Label3D).modulate.a = clampf(g.queda / 0.3, 0.0, 1.0)
			(nodo as Label3D).outline_modulate.a = (nodo as Label3D).modulate.a
		else:
			(nodo as Sprite3D).modulate.a = clampf(g.queda / 0.3, 0.0, 1.0)


# La nube de pensar: la persona quieta en su turno, o el bot calculando.
func _pensar(delta: float, p: Partida, yo: Insecto) -> void:
	var ahora := {"pos": yo.pos, "giro": juego.giro, "inclinacion": juego.inclinacion}
	var se_movio: bool = _antes.is_empty() or _antes.pos.distance_to(ahora.pos) > 0.02 \
		or absf(_antes.giro - ahora.giro) > 0.01 or absf(_antes.inclinacion - ahora.inclinacion) > 0.01
	_antes = ahora
	var apuntando: bool = p.fase == Partida.Fase.APUNTAR and not juego.presentando() and juego.carga < 0.0
	if not apuntando or se_movio and not juego.es_turno_bot():
		_quieto = 0.0
	else:
		_quieto += delta
	var desde: float = BOT_PENSAR_DESDE if juego.es_turno_bot() else PENSAR_DESDE
	var calculando: bool = not juego.es_turno_bot() or juego.bot.paso == Bot.Paso.BUSCAR
	var tiene_nube: bool = _globos.has(yo) and _globos[yo].get("pensando", false)
	if apuntando and calculando and _quieto >= desde and not tiene_nube and not _globos.has(yo):
		poner(yo, "pensando", "", 99.0)
		_globos[yo].pensando = true
		Sonidos.tocar("mmm")
	elif tiene_nube and (not apuntando or not calculando or _quieto < desde):
		quitar(yo)
