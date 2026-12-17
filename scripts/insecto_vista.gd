extends Node3D
## Dibuja un insecto armado con cubos. Mira hacia -Z.

const Config = preload("res://scripts/config.gd")
const Insecto = preload("res://scripts/insecto.gd")
const Nuevas = preload("res://scripts/habilidades_nuevas.gd")
const JardinVista = preload("res://scripts/jardin_vista.gd")

const OSCURO := Color(0.13, 0.11, 0.12)
const BLANCO := Color(0.97, 0.97, 0.97)
const BARRA := Vector2i(48, 7)    # la barra de vida sobre el insecto (en píxeles de su imagen)
const ALIENTO_ALTO := 3           # bajo la barra de vida, el aliento para correr (Shift), siempre
const COLOR_ALIENTO := Color(0.55, 0.9, 1.0)
const PIXEL := 0.00075            # tamaño de un píxel del número y de la barra (se ven igual de cerca que de lejos)

## Estilo jardín: las piezas del cuerpo son redondeadas y brillan un poco, como caparazón, y las
## armas son cosas del jardín (una caña, una bellota, un ají...). Lo prende el juego según el estilo.
static var redondo := false
static var _elipses := {}
static var _suaves := {}
static var _contorno: ShaderMaterial

var insecto: Insecto
## En el estilo jardín: la loma donde se apoya (el dibujo sube o baja hasta tocarla y se inclina).
var jardin: JardinVista
var _desnivel := 0.0
var _escalon := 0.0               # al subir un escalón caminando, el dibujo sube suave
var _y_antes := INF
var _normal := Vector3.UP
var cuerpo := Node3D.new()
var etiqueta := Label3D.new()
var efectos := Label3D.new()   # "Envenenado (2) · Pegado", bajo el número
var barra := Sprite3D.new()    # la vida como barra, bajo el número
var selector := Sprite3D.new() # en el mapa (M): triángulo verde que baja y sube sobre el que juega
static var _triangulo: ImageTexture
var _imagen_barra := Image.create(BARRA.x, BARRA.y + ALIENTO_ALTO, false, Image.FORMAT_RGBA8)
var _aliento_dibujado := -1
var _vida_max := 1
var _vida_dibujada := -1
var _color := Color.WHITE
var _hilo: MeshInstance3D       # la tela de la araña mientras la tira
var armas := Node3D.new()   # el arma que lleva en la mano (solo el activo)
var _tubos: Array[Node3D] = []
var _caparazon: MeshInstance3D
var _patas: Array[Node3D] = []
var _alas: Array[Node3D] = []
var _materiales := {}
var _tiempo := 0.0
var _embestida := Vector3.ZERO   # hacia dónde se lanza al atacar sin arma
var _impulso := 0.0              # lo que queda de esa embestida
# El salto: se estira al despegar, recoge o abre las patas en el aire y se aplasta al caer.
var _estiron := 0.0              # 1 al despegar, baja a 0
var _aplaste := 0.0              # 1 al aterrizar fuerte, baja a 0
var _en_aire := 0.0              # segundos en el aire
var _caida := 0.0                # lo más rápido que iba bajando (para saber cuánto aplastarse)
var _golpe := 0.0                # 1 al recibir daño, baja a 0: se sacude y se pone rojo
var _vida_antes := -1
var _paso := 0.0                 # fase del paso: avanza más rápido al correr
var _rojo := false
var golpes_vistos := 0           # cuántas veces reaccionó a un daño (para las pruebas)


func _init(i: Insecto) -> void:
	insecto = i
	add_child(cuerpo)
	var color: Color = Config.COLORES_EQUIPO[i.equipo]
	match i.tipo:
		Config.Tipo.LIBELULA: _libelula(color)
		Config.Tipo.SALTAMONTES: _saltamontes(color)
		Config.Tipo.HORMIGA: _hormiga(color)
		Config.Tipo.TERMITA: _termita(color)
		Config.Tipo.ABEJA: _abeja(color)
		Config.Tipo.ARANA: _arana(color)
		Config.Tipo.LUCIERNAGA: _luciernaga(color)
		_: _escarabajo(color)
	_crear_armas()
	_caparazon = _caja(Vector3(0, 0.48, 0.05), Vector3(0.86, 0.72, 0.96), Color(0.8, 0.95, 1.0, 0.3))
	_caparazon.visible = false
	# Sobre el insecto: el número chico y debajo una barra del color del equipo. Van en el mismo punto
	# y se separan en píxeles, para no encimarse cuando el insecto está lejos.
	_color = color
	_vida_max = maxi(i.vida, 1)
	etiqueta.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	etiqueta.font_size = 40
	etiqueta.fixed_size = true    # el número se lee igual de cerca que de lejos
	etiqueta.pixel_size = PIXEL
	etiqueta.outline_size = 10
	etiqueta.modulate = color
	etiqueta.position = Vector3(0, 1.15, 0)
	etiqueta.offset = Vector2(0, 34)   # sube el número sobre la barra
	add_child(etiqueta)
	# Como en el fútbol de consola: un triángulo invertido sobre el que manejas (solo en el mapa).
	selector.texture = triangulo()
	selector.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	selector.fixed_size = true
	selector.pixel_size = PIXEL * 1.8   # grande: se encuentra de una mirada
	selector.no_depth_test = true
	selector.shaded = false
	selector.render_priority = 2
	selector.position = etiqueta.position
	selector.visible = false
	add_child(selector)
	barra.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	barra.fixed_size = true
	barra.pixel_size = PIXEL * 3.0   # cada píxel de la barra, más grande: se ve nítida y gruesa
	barra.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	barra.shaded = false
	barra.position = etiqueta.position
	barra.texture = ImageTexture.create_from_image(_imagen_barra)
	add_child(barra)
	_dibujar_barra()
	efectos.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	efectos.font_size = 30
	efectos.fixed_size = true
	efectos.pixel_size = 0.00075
	efectos.outline_size = 10
	efectos.modulate = Color(0.75, 1.0, 0.55)
	efectos.position = Vector3(0, 1.0, 0)
	add_child(efectos)
	if i.tipo == Config.Tipo.ARANA:
		_hilo = _caja(Vector3.ZERO, Vector3(0.03, 0.03, 1.0), Color(0.95, 0.95, 0.95), self)
		_hilo.visible = false
	position = i.pos


func actualizar(delta: float, camina: bool, en_mapa := false, es_activo := false) -> void:
	visible = insecto.vivo or insecto.por_explotar
	_impulso = maxf(_impulso - delta * 3.0, 0.0)
	position = insecto.pos + _embestida * sin(_impulso * PI)
	if jardin != null:
		_apoyar(delta)   # en el jardín la loma ya lo sube suave
	else:
		var sube := insecto.pos.y - _y_antes
		if insecto.en_suelo and sube > 0.5 and sube < 1.2:
			_escalon -= sube
		_escalon = move_toward(_escalon, 0.0, delta * 7.0)
		position.y += _escalon
	_y_antes = insecto.pos.y
	# En el mapa completo se ven todos, aunque haya cerros delante.
	etiqueta.no_depth_test = en_mapa
	etiqueta.text = "%d" % insecto.vida
	selector.visible = en_mapa and es_activo and insecto.vivo
	if selector.visible:
		selector.offset = Vector2(0, 66 + absf(sin(_tiempo * 4.0)) * 12.0)   # rebota sobre el número (en píxeles del triángulo)
	if insecto.caparazon:
		etiqueta.text += " ◆"
	barra.no_depth_test = en_mapa
	barra.visible = etiqueta.visible and insecto.vivo
	if insecto.vida != _vida_dibujada or _pixeles_aliento() != _aliento_dibujado:
		_dibujar_barra()
	_caparazon.visible = insecto.caparazon
	efectos.no_depth_test = en_mapa
	efectos.text = " · ".join(Nuevas.efectos(insecto))
	efectos.visible = efectos.text != "" and insecto.vivo
	if _hilo != null:
		_dibujar_hilo()
	_tiempo += delta
	var corre: bool = camina and insecto.en_suelo and insecto.corriendo
	_paso += delta * (26.0 if corre else 16.0) if camina and insecto.en_suelo else 0.0
	_animar_salto(delta)
	_animar_cuerpo(delta, camina and insecto.en_suelo, corre)
	for k in _patas.size():
		var lado := -1.0 if _patas[k].position.x < 0 else 1.0
		var vaiven := sin(_paso + k * PI) * (0.6 if corre else 0.45) if camina and insecto.en_suelo else 0.0
		var abrir := 0.0    # + abre las patas hacia afuera (rodillas dobladas); - las junta bajo el cuerpo
		var atras := 0.0
		if not insecto.en_suelo and _en_aire > 0.05:
			var subiendo := clampf(insecto.vel.y / 6.0, -1.0, 1.0)
			abrir = -0.25 * maxf(subiendo, 0.0) + 0.4 * maxf(-subiendo, 0.0)   # sube recogido, baja abierto (y adelante)
			atras = 0.5 * maxf(subiendo, 0.0) - 0.45 * maxf(-subiendo, 0.0)   # al bajar, las estira adelante buscando el suelo
		abrir += 0.55 * _aplaste - 0.3 * _estiron
		atras += 0.35 * _estiron
		_patas[k].rotation.x = vaiven - atras   # rotation.x positivo lleva el pie hacia adelante
		_patas[k].rotation.z = lado * abrir
	for k in _alas.size():
		var lado := -1.0 if _alas[k].position.x < 0 else 1.0
		var aleteo := 0.35 if not insecto.en_suelo else 0.08
		_alas[k].rotation.z = lado * (0.18 + sin(_tiempo * (40.0 if not insecto.en_suelo else 9.0)) * aleteo)


# La barra: borde oscuro, fondo gris y lo lleno del color del equipo (se vuelve a dibujar solo si cambia la vida).
func _dibujar_barra() -> void:
	_vida_dibujada = insecto.vida
	_vida_max = maxi(_vida_max, insecto.vida)   # la termita se cura
	var lleno := roundi((BARRA.x - 2) * clampf(float(insecto.vida) / _vida_max, 0.0, 1.0))
	_imagen_barra.fill(Color.TRANSPARENT)
	_imagen_barra.fill_rect(Rect2i(0, 0, BARRA.x, BARRA.y), Color(0.04, 0.05, 0.07, 0.9))
	_imagen_barra.fill_rect(Rect2i(1, 1, BARRA.x - 2, BARRA.y - 2), Color(0.22, 0.25, 0.3, 0.9))
	# El aliento, siempre (lleno al empezar el turno, baja al correr).
	_aliento_dibujado = _pixeles_aliento()
	if _aliento_dibujado >= 0:
		_imagen_barra.fill_rect(Rect2i(0, BARRA.y, BARRA.x, ALIENTO_ALTO), Color(0.04, 0.05, 0.07, 0.9))
		_imagen_barra.fill_rect(Rect2i(1, BARRA.y, _aliento_dibujado, ALIENTO_ALTO - 1), COLOR_ALIENTO)
	if lleno > 0:
		_imagen_barra.fill_rect(Rect2i(1, 1, lleno, BARRA.y - 2), _color)
		_imagen_barra.fill_rect(Rect2i(1, 1, lleno, 2), _color.lightened(0.35))   # brillo arriba
	(barra.texture as ImageTexture).update(_imagen_barra)


# Cuánto aliento dibujar, en píxeles; -1 si no se muestra (fuera de juego).
func _pixeles_aliento() -> int:
	if not insecto.vivo:
		return -1
	return roundi((BARRA.x - 2) * insecto.aliento / Config.ALIENTO)


# Un hilo blanco desde la araña hasta donde se pegó la tela.
func _dibujar_hilo() -> void:
	_hilo.visible = not insecto.tela_ruta.is_empty()
	if not _hilo.visible:
		return
	var desde := Vector3.UP * 0.45
	var hasta := insecto.tela_ancla - insecto.pos
	var largo := desde.distance_to(hasta)
	if largo < 0.05:
		_hilo.visible = false
		return
	var arriba := Vector3.RIGHT if absf((hasta - desde).normalized().y) > 0.95 else Vector3.UP
	_hilo.transform = Transform3D(Basis.looking_at(hasta - desde, arriba) * Basis.from_scale(Vector3(1, 1, largo)),
		(desde + hasta) / 2.0)


func mostrar_arma(cual: int, inclinacion: float) -> void:
	armas.visible = cual >= 0
	armas.rotation.x = inclinacion
	for k in _tubos.size():
		_tubos[k].visible = k == cual


func _crear_armas() -> void:
	armas.position = Vector3(0.36, 0.62, 0.0)
	cuerpo.add_child(armas)
	if redondo:
		_crear_armas_jardin()
		return
	var verde := Color(0.25, 0.34, 0.2)
	var bazuca := Node3D.new()
	_caja(Vector3(0, 0, -0.05), Vector3(0.18, 0.18, 0.72), verde, bazuca)
	_caja(Vector3(0, 0, -0.44), Vector3(0.24, 0.24, 0.1), OSCURO, bazuca)
	_caja(Vector3(0, 0, 0.33), Vector3(0.22, 0.22, 0.07), OSCURO, bazuca)
	var metralleta := Node3D.new()
	_caja(Vector3(0, 0, 0.02), Vector3(0.14, 0.18, 0.34), Color(0.3, 0.31, 0.34), metralleta)
	_caja(Vector3(0, 0.03, -0.3), Vector3(0.06, 0.06, 0.34), OSCURO, metralleta)
	_caja(Vector3(0, -0.15, 0.04), Vector3(0.07, 0.16, 0.09), OSCURO, metralleta)
	var tnt := Node3D.new()
	_caja(Vector3(0, -0.02, -0.12), Vector3(0.28, 0.28, 0.28), Color(0.86, 0.16, 0.10), tnt)
	_caja(Vector3(0, -0.02, -0.12), Vector3(0.29, 0.09, 0.29), BLANCO, tnt)
	var granada := Node3D.new()
	_caja(Vector3(0, 0, -0.1), Vector3(0.2, 0.22, 0.2), Color(0.18, 0.42, 0.16), granada)
	_caja(Vector3(0, 0.14, -0.1), Vector3(0.07, 0.07, 0.07), Color(0.75, 0.76, 0.8), granada)
	var escopeta := Node3D.new()
	for lado in [-0.04, 0.04]:
		_caja(Vector3(lado, 0.02, -0.28), Vector3(0.07, 0.07, 0.5), OSCURO, escopeta)
	_caja(Vector3(0, -0.05, 0.1), Vector3(0.12, 0.14, 0.3), Color(0.55, 0.34, 0.16), escopeta)
	var mina := Node3D.new()
	_caja(Vector3(0, -0.02, -0.12), Vector3(0.34, 0.09, 0.34), Color(0.22, 0.24, 0.27), mina)
	_caja(Vector3(0, 0.05, -0.12), Vector3(0.1, 0.05, 0.1), Color(1.0, 0.15, 0.1), mina)
	var llamas := Node3D.new()
	_caja(Vector3(0, -0.02, 0.1), Vector3(0.22, 0.22, 0.34), Color(0.85, 0.3, 0.08), llamas)
	_caja(Vector3(0, 0, -0.3), Vector3(0.09, 0.09, 0.48), OSCURO, llamas)
	_caja(Vector3(0, 0, -0.57), Vector3(0.13, 0.13, 0.07), Color(1.0, 0.75, 0.15), llamas)
	var radio := Node3D.new()   # con la radio pide el ataque aéreo
	_caja(Vector3(0, 0, -0.08), Vector3(0.14, 0.26, 0.1), Color(0.25, 0.34, 0.2), radio)
	_caja(Vector3(0.04, 0.24, -0.08), Vector3(0.025, 0.24, 0.025), OSCURO, radio)
	var espina := Node3D.new()   # una cerbatana larga y delgada
	_caja(Vector3(0, 0, -0.2), Vector3(0.07, 0.07, 0.8), Color(0.36, 0.6, 0.24), espina)
	_caja(Vector3(0, 0, -0.62), Vector3(0.04, 0.04, 0.08), BLANCO, espina)
	var ramazo := Node3D.new()   # un palo
	_caja(Vector3(0, 0.12, -0.18), Vector3(0.08, 0.08, 0.62), Color(0.55, 0.34, 0.16), ramazo)
	_caja(Vector3(0.05, 0.15, -0.3), Vector3(0.05, 0.12, 0.05), Color(0.36, 0.6, 0.24), ramazo)
	var pina := Node3D.new()   # una piña café con su penacho
	_caja(Vector3(0, 0, -0.08), Vector3(0.2, 0.26, 0.2), Color(0.55, 0.34, 0.15), pina)
	_caja(Vector3(0, 0.17, -0.08), Vector3(0.08, 0.1, 0.08), Color(0.3, 0.62, 0.2), pina)
	var gota := Node3D.new()   # una gota de agua en una hoja
	_caja(Vector3(0, -0.04, -0.1), Vector3(0.26, 0.03, 0.3), Color(0.36, 0.6, 0.24), gota)
	_caja(Vector3(0, 0.06, -0.1), Vector3(0.16, 0.16, 0.16), Color(0.55, 0.8, 1.0), gota)
	var kamikaze := Node3D.new()   # una hormiguita con su carga roja
	_caja(Vector3(0, 0, -0.1), Vector3(0.12, 0.1, 0.3), Color(0.12, 0.1, 0.1), kamikaze)
	_caja(Vector3(0, 0.1, -0.06), Vector3(0.1, 0.1, 0.08), Color(0.85, 0.12, 0.1), kamikaze)
	for n in [bazuca, metralleta, tnt, granada, escopeta, mina, llamas, radio, espina, ramazo, pina, gota, kamikaze]:
		armas.add_child(n)
		_tubos.append(n)
	armas.visible = false


# Las mismas armas, en el orden de Armas.Arma, hechas con cosas del jardín.
func _crear_armas_jardin() -> void:
	var cana := Color(0.62, 0.66, 0.32)
	var cafe := Color(0.5, 0.32, 0.16)
	var cafe_oscuro := Color(0.3, 0.19, 0.1)
	var hoja := Color(0.36, 0.6, 0.24)
	var bazuca := Node3D.new()   # una caña de bambú: dispara bellotas
	_pieza("tubo", Vector3(0, 0, -0.04), Vector3(0.19, 0.8, 0.19), cana, bazuca, Vector3(PI / 2, 0, 0))
	for z in [-0.2, 0.18]:
		_pieza("tubo", Vector3(0, 0, z), Vector3(0.22, 0.05, 0.22), Color(0.48, 0.5, 0.22), bazuca, Vector3(PI / 2, 0, 0))
	_pieza("elipse", Vector3(0, 0, -0.44), Vector3(0.14, 0.14, 0.03), OSCURO, bazuca)
	var metralleta := Node3D.new()   # una vaina de arvejas
	_pieza("elipse", Vector3(0, 0, -0.08), Vector3(0.17, 0.13, 0.56), Color(0.42, 0.66, 0.26), metralleta)
	for z in [-0.26, -0.1, 0.06]:
		_pieza("elipse", Vector3(0, 0.06, z), Vector3(0.1, 0.1, 0.1), Color(0.62, 0.84, 0.38), metralleta)
	_pieza("tubo", Vector3(0, 0, 0.24), Vector3(0.03, 0.12, 0.03), hoja, metralleta, Vector3(PI / 2, 0, 0))
	var tnt := Node3D.new()   # un racimo de bayas rojas con su mecha
	for p in [Vector3(-0.07, -0.04, -0.12), Vector3(0.07, -0.04, -0.12), Vector3(0, 0.08, -0.12)]:
		_pieza("elipse", p, Vector3(0.17, 0.17, 0.17), Color(0.85, 0.14, 0.1), tnt)
	_pieza("tubo", Vector3(0, 0.2, -0.12), Vector3(0.025, 0.12, 0.025), Color(0.95, 0.85, 0.5), tnt)
	var granada := Node3D.new()   # una bellota
	_pieza("elipse", Vector3(0, -0.02, -0.1), Vector3(0.18, 0.22, 0.18), Color(0.66, 0.44, 0.2), granada)
	_pieza("elipse", Vector3(0, 0.08, -0.1), Vector3(0.21, 0.11, 0.21), cafe_oscuro, granada)
	_pieza("tubo", Vector3(0, 0.16, -0.1), Vector3(0.025, 0.07, 0.025), cafe_oscuro, granada)
	var escopeta := Node3D.new()   # dos cañas atadas
	for lado in [-0.045, 0.045]:
		_pieza("tubo", Vector3(lado, 0.02, -0.22), Vector3(0.08, 0.6, 0.08), cana, escopeta, Vector3(PI / 2, 0, 0))
	_pieza("elipse", Vector3(0, -0.04, 0.12), Vector3(0.14, 0.14, 0.28), cafe, escopeta)
	var mina := Node3D.new()   # un hongo rojo con pintas
	_pieza("tubo", Vector3(0, -0.06, -0.12), Vector3(0.1, 0.12, 0.1), Color(0.92, 0.9, 0.82), mina)
	_pieza("elipse", Vector3(0, 0.02, -0.12), Vector3(0.32, 0.14, 0.32), Color(0.85, 0.15, 0.1), mina)
	_pieza("elipse", Vector3(0.06, 0.08, -0.1), Vector3(0.06, 0.03, 0.06), BLANCO, mina)
	var llamas := Node3D.new()   # un ají
	_pieza("elipse", Vector3(0, 0, -0.18), Vector3(0.15, 0.15, 0.56), Color(0.86, 0.14, 0.06), llamas)
	_pieza("elipse", Vector3(0, 0, 0.1), Vector3(0.12, 0.1, 0.08), hoja, llamas)
	_pieza("tubo", Vector3(0, 0.03, 0.16), Vector3(0.03, 0.1, 0.03), hoja, llamas, Vector3(PI / 2, 0, 0))
	var radio := Node3D.new()   # una campanilla: con ella pide el ataque aéreo
	_pieza("tubo", Vector3(0, 0.04, -0.08), Vector3(0.03, 0.34, 0.03), hoja, radio)
	_pieza("elipse", Vector3(0, 0.26, -0.08), Vector3(0.17, 0.2, 0.17), Color(0.62, 0.52, 0.92), radio)
	_pieza("elipse", Vector3(0.07, 0.06, -0.08), Vector3(0.12, 0.03, 0.07), hoja, radio)
	var espina := Node3D.new()   # una cerbatana: un tallo largo y delgado
	_pieza("tubo", Vector3(0, 0, -0.2), Vector3(0.07, 0.8, 0.07), hoja, espina, Vector3(PI / 2, 0, 0))
	_pieza("elipse", Vector3(0, 0, -0.62), Vector3(0.04, 0.04, 0.1), BLANCO, espina)
	var ramazo := Node3D.new()   # un palo con una hoja
	_pieza("tubo", Vector3(0, 0.12, -0.18), Vector3(0.09, 0.66, 0.09), cafe, ramazo, Vector3(PI / 2, 0, 0))
	_pieza("elipse", Vector3(0.07, 0.17, -0.34), Vector3(0.14, 0.03, 0.22), hoja, ramazo)
	var pina := Node3D.new()   # una piña con escamas y penacho
	_pieza("elipse", Vector3(0, 0, -0.08), Vector3(0.2, 0.27, 0.2), Color(0.58, 0.36, 0.16), pina)
	for y in [-0.06, 0.05]:
		_pieza("elipse", Vector3(0, y, -0.08), Vector3(0.22, 0.05, 0.22), Color(0.42, 0.24, 0.1), pina)
	_pieza("elipse", Vector3(0, 0.17, -0.08), Vector3(0.08, 0.1, 0.08), hoja, pina)
	var gota := Node3D.new()   # una gota de rocío sobre una hoja
	_pieza("elipse", Vector3(0, -0.04, -0.1), Vector3(0.28, 0.03, 0.34), hoja, gota)
	_pieza("elipse", Vector3(0, 0.06, -0.1), Vector3(0.17, 0.19, 0.17), Color(0.6, 0.84, 1.0, 0.75), gota)
	var kamikaze := Node3D.new()   # una hormiguita con su carga roja
	for z in [-0.2, -0.08, 0.06]:
		_pieza("elipse", Vector3(0, 0, z), Vector3(0.11, 0.1, 0.13), Color(0.12, 0.1, 0.1), kamikaze)
	_pieza("elipse", Vector3(0, 0.1, -0.02), Vector3(0.11, 0.1, 0.11), Color(0.85, 0.12, 0.1), kamikaze)
	for n in [bazuca, metralleta, tnt, granada, escopeta, mina, llamas, radio, espina, ramazo, pina, gota, kamikaze]:
		armas.add_child(n)
		_tubos.append(n)
	armas.visible = false


## Una pieza del estilo jardín: "elipse" (redonda), "suave" (caja de esquinas redondas) o "tubo"
## (cilindro; `tam.y` es el largo). `giro` la rota (en radianes).
func _pieza(forma: String, donde: Vector3, tam: Vector3, color: Color, padre: Node3D,
		giro := Vector3.ZERO) -> MeshInstance3D:
	var n := _caja(donde, tam, color, padre)
	match forma:
		"elipse":
			n.mesh = _elipse(tam)
		"suave":
			n.mesh = suave(tam)
		"tubo":
			var tubo := CylinderMesh.new()
			tubo.top_radius = tam.x / 2.0
			tubo.bottom_radius = tam.x / 2.0
			tubo.height = tam.y
			tubo.radial_segments = 12
			tubo.rings = 1
			n.mesh = tubo
	n.rotation = giro
	return n


## Una caja de esquinas bien redondeadas (como una piedrita), del tamaño `tam`.
static func suave(tam: Vector3) -> ArrayMesh:
	if _suaves.has(tam):
		return _suaves[tam]
	var esfera := SphereMesh.new()
	esfera.radius = 0.5
	esfera.height = 1.0
	esfera.radial_segments = 20
	esfera.rings = 10
	var datos := esfera.get_mesh_arrays()
	var puntos: PackedVector3Array = datos[Mesh.ARRAY_VERTEX]
	for k in puntos.size():
		var p: Vector3 = puntos[k] * 2.0
		# Superelipsoide: cada eje se empuja hacia afuera; las caras quedan casi planas.
		p = Vector3(signf(p.x) * pow(absf(p.x), 0.45), signf(p.y) * pow(absf(p.y), 0.45), signf(p.z) * pow(absf(p.z), 0.45))
		puntos[k] = p * 0.5 * tam
	var herramienta := SurfaceTool.new()
	herramienta.begin(Mesh.PRIMITIVE_TRIANGLES)
	var indices: PackedInt32Array = datos[Mesh.ARRAY_INDEX]
	for k in indices:
		herramienta.add_vertex(puntos[k])
	herramienta.index()
	herramienta.generate_normals()
	var malla := herramienta.commit()
	_suaves[tam] = malla
	return malla


## Se lanza hacia `donde` y vuelve (solo se ve; no lo mueve de verdad).
func embestir(donde: Vector3) -> void:
	_embestida = (donde - insecto.pos) * 0.8
	_impulso = 1.0


func _caja(donde: Vector3, tam: Vector3, color: Color, padre: Node3D = cuerpo) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	var suave := redondo and padre != self and padre != armas and not armas.is_ancestor_of(padre)
	if suave:
		n.mesh = _elipse(tam)
	else:
		var malla := BoxMesh.new()
		malla.size = tam
		n.mesh = malla
	if not _materiales.has(color):
		var m := StandardMaterial3D.new()
		m.albedo_color = color
		m.roughness = 0.8
		if redondo:
			m.roughness = 0.35   # caparazón con un poco de brillo
			m.rim_enabled = true
			m.rim = 0.3
			m.next_pass = _material_contorno()   # borde oscuro: se distingue del pasto y las sombras
		if color.a < 1.0:
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			m.cull_mode = BaseMaterial3D.CULL_DISABLED
		# La emisión queda siempre prendida (en negro): el rojo del golpe solo cambia su fuerza.
		# Prenderla y apagarla obligaba a rearmar el material y daba un tirón de ~35 ms por golpe.
		m.emission_enabled = true
		m.emission = Color(1.0, 0.15, 0.1)
		m.emission_energy_multiplier = 0.0
		_materiales[color] = m
	n.material_override = _materiales[color]
	n.position = donde
	padre.add_child(n)
	return n


static func _material_contorno() -> ShaderMaterial:
	if _contorno == null:
		_contorno = ShaderMaterial.new()
		_contorno.shader = Shader.new()
		_contorno.shader.code = """
shader_type spatial;
render_mode cull_front, unshaded;
void vertex() { VERTEX += NORMAL * 0.025; }
void fragment() { ALBEDO = vec3(0.05, 0.04, 0.04); }
"""
	return _contorno


# Con el estilo jardín, el dibujo se apoya en la loma y se inclina con ella (hasta 25°). Las reglas
# siguen con su altura de bloques: esto solo mueve el dibujo.
func _apoyar(delta: float) -> void:
	_desnivel = lerpf(_desnivel, jardin.desnivel(insecto.pos), 1.0 - exp(-14.0 * delta))
	position.y += _desnivel
	var hacia := jardin.normal(insecto.pos) if insecto.en_suelo and insecto.vivo else Vector3.UP
	# lerp y no slerp: con normales casi iguales, slerp arma un eje impreciso y Godot reclama.
	_normal = _normal.lerp(hacia, 1.0 - exp(-10.0 * delta)).normalized()
	var angulo := minf(Vector3.UP.angle_to(_normal), deg_to_rad(25.0))
	var eje := Vector3.UP.cross(_normal)
	var escala := basis.get_scale()   # algunos son más grandes (la Langosta)
	var giro := Basis(eje.normalized(), angulo) if eje.length() > 0.001 and angulo > 0.001 else Basis.IDENTITY
	basis = giro.scaled(escala)


# Una esfera estirada al tamaño de la caja (la misma medida, sin esquinas).
static func _elipse(tam: Vector3) -> ArrayMesh:
	if _elipses.has(tam):
		return _elipses[tam]
	var esfera := SphereMesh.new()
	esfera.radius = 0.5
	esfera.height = 1.0
	esfera.radial_segments = 16
	esfera.rings = 8
	var datos := esfera.get_mesh_arrays()
	var puntos: PackedVector3Array = datos[Mesh.ARRAY_VERTEX]
	var normales: PackedVector3Array = datos[Mesh.ARRAY_NORMAL]
	for k in puntos.size():
		puntos[k] *= tam
		normales[k] = (normales[k] / tam.max(Vector3.ONE * 0.001)).normalized()
	datos[Mesh.ARRAY_VERTEX] = puntos
	datos[Mesh.ARRAY_NORMAL] = normales
	datos[Mesh.ARRAY_TANGENT] = null
	var malla := ArrayMesh.new()
	malla.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, datos)
	_elipses[tam] = malla
	return malla


# Estirarse al despegar y aplastarse al caer, en el cuerpo entero (las patas, en actualizar).
func _animar_salto(delta: float) -> void:
	if insecto.en_suelo:
		if _en_aire > 0.15:   # aterrizó (no cuenta un escalón)
			_aplaste = clampf(_caida / 9.0, 0.35, 1.0)
		_en_aire = 0.0
		_caida = 0.0
	else:
		if _en_aire == 0.0 and insecto.vel.y > 1.0:   # despegó
			_estiron = clampf(insecto.vel.y / 8.0, 0.5, 1.0)
		_en_aire += delta
		_caida = maxf(_caida, -insecto.vel.y)
	_estiron = maxf(_estiron - delta * 3.5, 0.0)
	_aplaste = maxf(_aplaste - delta * 4.0, 0.0)
	var a := sin(_aplaste * PI * 0.5)   # sale rápido y vuelve suave
	var e := sin(_estiron * PI * 0.5)
	cuerpo.scale = Vector3(1.0 + 0.16 * a - 0.08 * e, 1.0 - 0.24 * a + 0.16 * e, 1.0 + 0.16 * a - 0.08 * e)
	cuerpo.position.y = -0.1 * a


## Lo que se suma al salto: el rebote al caminar, inclinarse al correr, respirar quieto y el golpe
## (se sacude y se pone rojo un momento) cuando le quitan vida.
func _animar_cuerpo(delta: float, caminando: bool, corre: bool) -> void:
	if _vida_antes >= 0 and insecto.vida < _vida_antes:
		_golpe = 1.0
		golpes_vistos += 1
	_vida_antes = insecto.vida
	_golpe = maxf(_golpe - delta * 2.5, 0.0)
	if caminando:
		cuerpo.position.y += absf(sin(_paso)) * (0.07 if corre else 0.045)
		cuerpo.rotation.z = sin(_paso) * 0.05
	else:
		cuerpo.rotation.z = 0.0
		# Respira: casi nada, para que no parezca una estatua.
		cuerpo.scale.y *= 1.0 + sin(_tiempo * 2.6) * 0.018
	cuerpo.rotation.x = lerpf(cuerpo.rotation.x, -0.16 if corre else 0.0, 1.0 - exp(-10.0 * delta))
	if _golpe > 0.0:
		var sacudida := sin(_tiempo * 70.0) * 0.07 * _golpe
		cuerpo.position.x = sacudida
		cuerpo.rotation.z += sacudida * 1.5
	else:
		cuerpo.position.x = 0.0
	_colorear_golpe(_golpe)


# Rojo que se apaga: se usa la emisión de los materiales de este insecto (son solo suyos).
func _colorear_golpe(cuanto: float) -> void:
	if cuanto <= 0.0 and not _rojo:
		return
	_rojo = cuanto > 0.0
	for m: StandardMaterial3D in _materiales.values():
		m.emission_energy_multiplier = cuanto * 1.4


func _nodo(donde: Vector3, lista: Array[Node3D]) -> Node3D:
	var n := Node3D.new()
	n.position = donde
	cuerpo.add_child(n)
	lista.append(n)
	return n


func _ojos(y: float, z: float, separacion: float, tam: float) -> void:
	for lado in [-1.0, 1.0]:
		_caja(Vector3(lado * separacion, y, z), Vector3.ONE * tam, BLANCO)
		_caja(Vector3(lado * separacion, y, z - tam * 0.5), Vector3(tam * 0.5, tam * 0.55, 0.03), OSCURO)


func _seis_patas(ancho: float, alto: float, zs: Array) -> void:
	var k := 0
	for z in zs:
		for lado in [-1.0, 1.0]:
			var pata := _nodo(Vector3(lado * ancho, alto, z), _patas)
			_caja(Vector3(lado * 0.07, -0.02, 0), Vector3(0.16, 0.06, 0.06), OSCURO, pata)
			_caja(Vector3(lado * 0.15, -alto * 0.5, 0), Vector3(0.06, alto, 0.06), OSCURO, pata)
			k += 1


func _libelula(color: Color) -> void:
	_caja(Vector3(0, 0.45, -0.08), Vector3(0.28, 0.26, 0.34), color)
	_caja(Vector3(0, 0.52, -0.34), Vector3(0.3, 0.24, 0.22), color.darkened(0.2))
	_ojos(0.58, -0.43, 0.12, 0.17)
	for k in 4:
		_caja(Vector3(0, 0.45, 0.18 + k * 0.17), Vector3(0.14, 0.14, 0.15), color if k % 2 == 0 else OSCURO)
	for z in [-0.14, 0.06]:
		for lado in [-1.0, 1.0]:
			var ala := _nodo(Vector3(lado * 0.12, 0.6, z), _alas)
			_caja(Vector3(lado * 0.36, 0, 0), Vector3(0.68, 0.02, 0.15), Color(0.75, 0.93, 1.0, 0.6), ala)
	_seis_patas(0.12, 0.34, [-0.18, -0.04, 0.1])


func _saltamontes(color: Color) -> void:
	_caja(Vector3(0, 0.34, 0.08), Vector3(0.28, 0.24, 0.6), color)
	_caja(Vector3(0, 0.48, 0.14), Vector3(0.22, 0.05, 0.52), color.darkened(0.3))
	_caja(Vector3(0, 0.5, -0.3), Vector3(0.3, 0.34, 0.24), color.lightened(0.15))
	_ojos(0.6, -0.42, 0.09, 0.12)
	for lado in [-1.0, 1.0]:
		var antena := _caja(Vector3(lado * 0.09, 0.82, -0.36), Vector3(0.03, 0.36, 0.03), OSCURO)
		antena.rotation = Vector3(-0.5, 0, -lado * 0.3)
		# Patas traseras grandes y dobladas hacia arriba.
		var muslo := _caja(Vector3(lado * 0.22, 0.46, 0.22), Vector3(0.11, 0.13, 0.48), color.darkened(0.15))
		muslo.rotation.x = -0.75
		_caja(Vector3(lado * 0.25, 0.32, 0.45), Vector3(0.06, 0.64, 0.06), OSCURO)
	_seis_patas(0.13, 0.24, [-0.24, -0.04])


func _hormiga(color: Color) -> void:
	_caja(Vector3(0, 0.46, -0.3), Vector3(0.4, 0.34, 0.32), color)
	_caja(Vector3(0, 0.36, -0.02), Vector3(0.2, 0.2, 0.24), color.darkened(0.25))
	_caja(Vector3(0, 0.36, 0.14), Vector3(0.08, 0.08, 0.1), OSCURO)
	_caja(Vector3(0, 0.42, 0.34), Vector3(0.38, 0.34, 0.34), color)
	_ojos(0.52, -0.46, 0.11, 0.12)
	for lado in [-1.0, 1.0]:
		_caja(Vector3(lado * 0.11, 0.33, -0.5), Vector3(0.07, 0.07, 0.16), OSCURO)
		_caja(Vector3(lado * 0.13, 0.72, -0.34), Vector3(0.03, 0.22, 0.03), OSCURO)
		_caja(Vector3(lado * 0.13, 0.82, -0.44), Vector3(0.03, 0.03, 0.2), OSCURO)
	_seis_patas(0.11, 0.3, [-0.14, 0.0, 0.12])


func _termita(color: Color) -> void:
	# Cuerpo blando y claro, cabeza grande del color del equipo y mandíbulas.
	_caja(Vector3(0, 0.34, 0.2), Vector3(0.36, 0.28, 0.5), color.lightened(0.35))
	_caja(Vector3(0, 0.36, -0.08), Vector3(0.24, 0.2, 0.16), color.lightened(0.15))
	_caja(Vector3(0, 0.42, -0.3), Vector3(0.36, 0.3, 0.3), color)
	_ojos(0.5, -0.46, 0.1, 0.09)
	for lado in [-1.0, 1.0]:
		var mandibula := _caja(Vector3(lado * 0.09, 0.32, -0.52), Vector3(0.08, 0.07, 0.2), OSCURO)
		mandibula.rotation.y = lado * 0.4
		_caja(Vector3(lado * 0.12, 0.6, -0.4), Vector3(0.03, 0.2, 0.03), OSCURO).rotation.x = -0.4
	_seis_patas(0.14, 0.26, [-0.12, 0.06, 0.22])


func _abeja(color: Color) -> void:
	# Cuerpo a rayas (color del equipo y oscuro), aguijón y alas.
	_caja(Vector3(0, 0.48, -0.06), Vector3(0.32, 0.28, 0.26), color.darkened(0.15))
	_caja(Vector3(0, 0.5, -0.3), Vector3(0.26, 0.24, 0.2), OSCURO)
	_ojos(0.56, -0.41, 0.1, 0.11)
	for k in 3:
		_caja(Vector3(0, 0.46, 0.14 + k * 0.13), Vector3(0.38 - k * 0.06, 0.32 - k * 0.04, 0.13),
			color if k % 2 == 0 else OSCURO)
	_caja(Vector3(0, 0.44, 0.55), Vector3(0.05, 0.05, 0.14), OSCURO)   # aguijón
	for lado in [-1.0, 1.0]:
		var ala := _nodo(Vector3(lado * 0.12, 0.66, -0.02), _alas)
		_caja(Vector3(lado * 0.2, 0, 0.04), Vector3(0.38, 0.02, 0.24), Color(0.85, 0.95, 1.0, 0.6), ala)
		_caja(Vector3(lado * 0.07, 0.72, -0.34), Vector3(0.03, 0.2, 0.03), OSCURO).rotation.x = -0.5
	_seis_patas(0.12, 0.34, [-0.14, 0.0, 0.12])


func _arana(color: Color) -> void:
	# Dos partes redondeadas y ocho patas largas.
	_caja(Vector3(0, 0.44, 0.24), Vector3(0.5, 0.42, 0.5), color)
	_caja(Vector3(0, 0.66, 0.24), Vector3(0.22, 0.04, 0.3), color.lightened(0.3))   # dibujo en el lomo
	_caja(Vector3(0, 0.36, -0.16), Vector3(0.32, 0.24, 0.3), color.darkened(0.3))
	for x in [-0.1, -0.035, 0.035, 0.1]:
		_caja(Vector3(x, 0.44, -0.32), Vector3(0.05, 0.05, 0.03), BLANCO)
	for z in [-0.24, -0.12, 0.0, 0.12]:
		for lado in [-1.0, 1.0]:
			var pata := _nodo(Vector3(lado * 0.14, 0.38, z), _patas)
			_caja(Vector3(lado * 0.17, 0.08, 0), Vector3(0.34, 0.05, 0.05), OSCURO, pata).rotation.z = lado * 0.5
			_caja(Vector3(lado * 0.36, -0.12, 0), Vector3(0.05, 0.42, 0.05), OSCURO, pata)


func _luciernaga(color: Color) -> void:
	# Alas duras del color del equipo y la cola que brilla.
	_caja(Vector3(0, 0.4, -0.04), Vector3(0.3, 0.22, 0.34), color)
	_caja(Vector3(0, 0.44, -0.28), Vector3(0.24, 0.2, 0.18), OSCURO)
	_caja(Vector3(0, 0.5, -0.24), Vector3(0.28, 0.06, 0.16), Color(1.0, 0.45, 0.45))
	_ojos(0.5, -0.38, 0.09, 0.1)
	var cola := _caja(Vector3(0, 0.38, 0.26), Vector3(0.26, 0.2, 0.26), Color(1.0, 0.95, 0.35))
	var brillo := StandardMaterial3D.new()
	brillo.albedo_color = Color(1.0, 0.95, 0.35)
	brillo.emission_enabled = true
	brillo.emission = Color(1.0, 0.9, 0.2)
	brillo.emission_energy_multiplier = 2.5
	cola.material_override = brillo
	var luz := OmniLight3D.new()
	luz.light_color = Color(1.0, 0.9, 0.4)
	luz.light_energy = 0.8
	luz.omni_range = 2.5
	luz.position = Vector3(0, 0.4, 0.4)
	cuerpo.add_child(luz)
	for lado in [-1.0, 1.0]:
		var ala := _nodo(Vector3(lado * 0.08, 0.53, -0.02), _alas)
		_caja(Vector3(lado * 0.08, 0, 0.08), Vector3(0.15, 0.04, 0.4), color.darkened(0.2), ala)
		_caja(Vector3(lado * 0.07, 0.62, -0.36), Vector3(0.03, 0.22, 0.03), OSCURO).rotation.x = -0.6
	_seis_patas(0.12, 0.28, [-0.14, 0.0, 0.14])


func _escarabajo(color: Color) -> void:
	_caja(Vector3(0, 0.38, 0.08), Vector3(0.62, 0.3, 0.6), color)
	_caja(Vector3(0, 0.58, 0.1), Vector3(0.48, 0.12, 0.46), color)
	_caja(Vector3(0, 0.66, 0.1), Vector3(0.28, 0.06, 0.3), color.lightened(0.2))
	_caja(Vector3(0, 0.66, 0.11), Vector3(0.04, 0.09, 0.5), OSCURO)  # separación del caparazón
	_caja(Vector3(0, 0.36, -0.32), Vector3(0.34, 0.26, 0.22), OSCURO)
	_ojos(0.44, -0.43, 0.1, 0.11)
	var cuerno := _caja(Vector3(0, 0.62, -0.46), Vector3(0.09, 0.34, 0.09), OSCURO)
	cuerno.rotation.x = -0.6
	_caja(Vector3(0, 0.78, -0.57), Vector3(0.2, 0.08, 0.08), OSCURO)
	_seis_patas(0.27, 0.26, [-0.14, 0.08, 0.28])


## El triángulo del selector: verde, invertido, con borde oscuro (se dibuja una vez y se comparte).
static func triangulo() -> ImageTexture:
	if _triangulo != null:
		return _triangulo
	var ancho := 72
	var alto := 62
	var img := Image.create(ancho, alto, false, Image.FORMAT_RGBA8)
	var a := Vector2(4, 4)
	var b := Vector2(ancho - 4, 4)
	var c := Vector2(ancho / 2.0, alto - 4)
	for y in alto:
		for x in ancho:
			var p := Vector2(x + 0.5, y + 0.5)
			var d := minf(_lado(p, a, b), minf(_lado(p, b, c), _lado(p, c, a)))   # cuánto adentro está
			if d > 7.0:
				img.set_pixel(x, y, Color(0.42, 0.95, 0.32).lerp(Color(0.25, 0.78, 0.2), float(y) / alto))
			elif d > 0.0:
				img.set_pixel(x, y, Color(0.04, 0.08, 0.04, clampf(d, 0.0, 1.0)))
	_triangulo = ImageTexture.create_from_image(img)
	return _triangulo


# Distancia (con signo: + adentro) del punto al borde que va de `a` a `b`, en un triángulo horario.
static func _lado(p: Vector2, a: Vector2, b: Vector2) -> float:
	var borde := (b - a).normalized()
	return borde.cross(p - a)
