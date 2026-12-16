extends Node3D
## Pantalla del juego: muestra la partida y lee el teclado y el mouse.
## Las reglas están en partida.gd, insecto.gd y armas.gd.

signal salir_al_menu

const Config = preload("res://scripts/config.gd")
const Mapa = preload("res://scripts/mapa.gd")
const MapaVista = preload("res://scripts/mapa_vista.gd")
const JardinVista = preload("res://scripts/jardin_vista.gd")
const Escenario = preload("res://scripts/escenario.gd")
const Efectos = preload("res://scripts/efectos.gd")
const Insecto = preload("res://scripts/insecto.gd")
const InsectoVista = preload("res://scripts/insecto_vista.gd")
const Seguimiento = preload("res://scripts/camara_seguimiento.gd")
const Armas = preload("res://scripts/armas.gd")
const Partida = preload("res://scripts/partida.gd")
const Conquista = preload("res://scripts/conquista.gd")
const AvisosNuevos = preload("res://scripts/avisos_nuevos.gd")
const Radar = preload("res://scripts/radar.gd")
const ZonaAgua = preload("res://scripts/zona_agua.gd")
const MedidorAgua = preload("res://scripts/medidor_agua.gd")
const Recorrido = preload("res://scripts/recorrido.gd")
const Bot = preload("res://scripts/bot.gd")
const Sonidos = preload("res://scripts/sonidos.gd")
const Musica = preload("res://scripts/musica.gd")
const AguaVista = preload("res://scripts/agua_vista.gd")
const Marcador = preload("res://scripts/marcador.gd")
const Registro = preload("res://scripts/registro.gd")
const DanoJunto = preload("res://scripts/dano_junto.gd")
const RegistroVista = preload("res://scripts/registro_vista.gd")
const Ajustes = preload("res://scripts/ajustes.gd")
const Estilo = preload("res://scripts/estilo.gd")
const Presentacion = preload("res://scripts/presentacion.gd")
const PRESENTACION := 6.5         # segundos del paneo inicial
const Bitacora = preload("res://scripts/bitacora.gd")
const SelectorArmas = preload("res://scripts/selector_armas.gd")
const FichaTurno = preload("res://scripts/ficha_turno.gd")

const SENSIBILIDAD := 0.003
const COLORES := {
	Mapa.PASTO: Color(0.36, 0.65, 0.24),
	Mapa.TIERRA: Color(0.56, 0.38, 0.23),
	Mapa.PIEDRA: Color(0.54, 0.55, 0.58),
	Mapa.ARENA: Color(0.90, 0.80, 0.52),
	Mapa.CONCRETO: Color(0.74, 0.75, 0.74),
	Mapa.TNT: Color(0.86, 0.16, 0.10),
	Mapa.HIELO: Color(0.66, 0.86, 0.97),
	Mapa.MADERA: Color(0.72, 0.50, 0.26),
	Mapa.GOMA: Color(0.62, 0.88, 0.14),
	Mapa.METAL: Color(0.34, 0.40, 0.50),
}
const COLOR_FUEGO := Color(1.0, 0.52, 0.08)

var mapa := Mapa.new()
var efectos := Efectos.new()
## El dibujo del mapa en estilo jardín (null con el estilo clásico).
var jardin: JardinVista
# Que los golpes se sientan (solo se ve y se oye: no cambia la partida).
var _temblor := 0.0          # cuánto tiembla la cámara (0 a 1); baja solo
var _pausa_golpe := 0.0      # segundos que la partida queda quieta tras un golpe (fuera de red)
var _lento := 0.0            # segundos de verdad que quedan de cámara lenta
var _escala_antes := 1.0     # la velocidad del juego antes de la cámara lenta
var _azar_temblor := RandomNumberGenerator.new()   # propio: no mueve el azar de la partida
var camara := Camera3D.new()
var insectos: Array[Insecto] = []
var vistas: Array[InsectoVista] = []
var partida: Partida
var activo := -1
var equipos_bot := [false, false]   # uno por jugador: ¿lo maneja el computador?
var niveles_bot: Array = []         # nivel de cada jugador; si falta, nivel_bot
var tipos_elegidos: Array = []      # alternados: jugador 1, 2, 3..., 1, 2, 3...
var botones := {}                   # botones de pausa y final
var bot := Bot.new()
var nivel_bot := 1
var equipo_inicial := -1      # -1: se sortea quién parte
var _impacto := 0.0          # segundos que la cámara se queda mirando el golpe
var _toma_impacto := {}
var _agua_proxima := 0.0   # en qué segundo de la partida le toca subir al mar (al cambiar de turno)
var _suceso := 0.0           # segundos que la cámara muestra algo que pasa solo (un insecto que explota, TNT, mina)
var _toma_suceso := {}
var _mirada := Vector3.ZERO  # punto que mira la cámara cuando se mueve suave
const ESPERA_FINAL := 3.2     # segundos de celebración antes del panel final (un clic lo adelanta)
var conquista: Conquista      # la bandera del ganador, mientras se celebra
var abanderado: Insecto       # el insecto que celebra junto a ella
var espera_final := 0.0
var _giro_conquista := 0.0
var _objetivo_bot := Vector3.ZERO
## Lo que la simulación sabe de la persona que juega: hacia dónde apunta su mira. Lo llena el mando
## de cada paso (ver `paso`), así la partida no depende de la cámara de cada pantalla (juego en red).
var punto_mira := Vector3.ZERO
## En red, las acciones (saltar, disparar, elegir arma…) no se hacen al tiro: van en el próximo mando.
## null: partida local, todo se hace en el momento.
var red: Node = null
var _acciones: Array = []
var semilla := -1             # la de la partida; -1: al azar
var bots_quietos := false            # tutorial: los bots son muñecos que pasan su turno
var pasadas := 0                     # veces que la persona terminó su turno con Enter (tutorial)
var presentacion := false            # paneo y equipos al empezar (no en el tutorial, la historia ni las pruebas)
var parte := 0                       # el equipo que partió (J1 en el marcador)
var _intro := 0.0                    # lo que le queda a la presentación (solo se ve)
var _intro_vista: Presentacion
var _giro_intro := 0.0
var mision: Node = null              # modo historia: la misión en curso (mision.gd), que tiene su propio panel final
var direccion_forzada := Vector2.ZERO   # camina sola hacia acá (pruebas y tutorial)
var _pausa: Control
var _panel_final: Control
var viendo_mapa := false
var capturando := false      # recorrido automático (ver recorrido.gd)
var giro := 0.0
var inclinacion := -0.15
var giro_mapa := 0.6
var inclinacion_mapa := 0.9
var lejania := 36.0
var _quiere_saltar := false
var arma: int = Armas.Arma.BAZUCA
var carga := -1.0                    # -1: no está cargando la bazuca
var proyectil: Armas.Proyectil
var rafaga: Armas.Rafaga
var chorro := {}                     # lanzallamas encendido: { tiempo, tramos, quemado, danos, autor }
var _cohete: MeshInstance3D
var _guia: Array[MeshInstance3D] = []
var _barra := ProgressBar.new()        # la potencia del tiro mientras se carga
var _barra_relleno := StyleBoxFlat.new()
var _azar := RandomNumberGenerator.new()
var _mira := Label.new()
var ficha := FichaTurno.new()          # tarjeta del insecto que juega, abajo a la izquierda
var _aviso := Label.new()
var _mouse_suelto := Label.new()   # "Haz clic para tomar el mouse": el juego no lo tiene
var _ayuda := Label.new()
var ver_controles := false            # F1: muestra u oculta la ayuda de controles
var solo_isla := false                # F2 apretada: no se ve ningún recuadro ni texto, solo la isla
var _capas_ocultas: Array = []        # las capas que escondió F2, para volver a mostrarlas
var _momento_pantalla := 0.0          # pantalla limpia: segundos que quedan mostrando marcador, tarjeta y radar
var _vida_en_juego := -1              # la suma de vidas: si cambia, hubo daño o bajas
const MOMENTO_PANTALLA := 4.0
static var ayuda_vista := false        # la ayuda completa sale sola una vez: en el primer turno de una persona
var _ayuda_en_este_turno := false     # ...y es este (en la historia y el tutorial no: ya enseñan ellos)
var _turno := Label.new()
var _reloj := Label.new()
const ULTIMOS_SEGUNDOS := 5
var _ultimo_tic := -1
var _final := Label.new()
var _radar: Radar
var zona_agua: ZonaAgua          # lo que se inunda en la próxima subida (lámina que late)
var medidor_agua := MedidorAgua.new()   # sobre el radar: nivel, barra y cuánto falta
var _avisado_subida := -1      # nivel del mar del que ya se avisó «sube al terminar este turno»
var _marcador := Marcador.new()
var reloj_partida := 0.0             # segundos jugados
var _turnos := 0                     # turnos jugados (para la bitácora)
var _aviso_agua := false
var _reloj_polvo := 0.0               # cada cuánto sale polvo al correr
var _subita_hecha := false             # ya llegó la muerte súbita en esta partida
var _reloj_aviso := 0.0
var _bajas := {}
var _junto_rafaga := DanoJunto.new()   # el daño de la ráfaga en curso, un número por insecto
var registro := Registro.new()
var historial: RegistroVista
var _ajustes: Ajustes
var _rafaga_hirio := false           # hirió a alguien o encendió una TNT
var _pausado_antes := false          # el historial se abrió desde la pausa o ya en pausa
var _mouse_antes := Input.MOUSE_MODE_VISIBLE
var _muertes: Array = []             # los que van a explotar: [{insecto, espera}]
var _reloj_tnt := 0.0
var _tnt_cayendo := false
var _mina_nueva := {}   # la mina recién dejada: { celda, espera, armada, quien }; la retirada parte cuando se resuelve
var _fantasma := MeshInstance3D.new()  # dónde quedaría la TNT
var _mecha := Config.TNT_MECHA       # lo que falta para la siguiente TNT
var _eslabon := 0                    # cuántas van en la cadena
var _autor_cadena: Insecto
var _encendidas: Array[MeshInstance3D] = []  # el parpadeo sobre la TNT encendida
var _parpadeo := StandardMaterial3D.new()
var _reloj_parpadeo := 0.0
var _llamas: Array[MeshInstance3D] = []  # una sobre cada bloque que arde
var _fuego_material := StandardMaterial3D.new()
var _reloj_chispas := 0.0
var granada: Armas.Granada
var semillas: Array = []              # las semillas de la piña que todavía vuelan (Armas.Granada)
var _semillas_vista: Array[Node3D] = []
var kamikaze: Armas.Kamikaze          # la hormiga kamikaze mientras camina
var _kamikaze_nodo := Node3D.new()
var _gota_nodo := Node3D.new()
var _granada_forma := Node3D.new()
var _pina_forma := Node3D.new()
var _granada_nodo := Node3D.new()
var _granada_cuenta := Label3D.new()
var aereo := {}                       # el ataque aéreo en curso
var _marca := Vector3.ZERO            # dónde va a caer
var _rumbo_aereo := 0.0               # hacia dónde pasa el avión
const GIRO_AEREO_RUEDA := PI / 12.0    # 15° por paso de la rueda
var _marcas: Array[MeshInstance3D] = []
var _flecha: Array[Node3D] = []           # flechitas ">" que avanzan en el sentido del avión
var _flecha_material := StandardMaterial3D.new()
var _zonas: Array[MeshInstance3D] = []    # el área de daño real de cada bomba
var _avion_fantasma: Node3D                # dónde entra el avión
const FLECHITAS := 6                       # cuántas flechitas hay a lo largo de la pasada
const FLECHITA_PASO := 2.4                 # bloques entre una y otra
var _segundo_tiro := -1.0             # el segundo escopetazo del bot
var _minas_vista := {}                # celda -> nodo
var selector := SelectorArmas.new()   # arma elegida abajo y ventana de armas (Tab)
var _aviso_fuego := false
var _tnt_por_fuego := false           # la cadena la empezó el fuego, nadie la disparó


# Al salir de la ventana (Alt+Tab, clic en otra ventana) se suelta el mouse y se cancela la carga:
# así el clic para volver solo toma el mouse y no dispara sin querer.
func _notification(que: int) -> void:
	if que == NOTIFICATION_APPLICATION_FOCUS_OUT or que == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		if carga >= 0.0 and partida != null and me_toca():
			pedir(["cancelar"])


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_PAUSABLE
	Config.ANCHO = Config.lado_para(equipos_bot.size() * Config.POR_EQUIPO)
	lejania = Config.ANCHO * 1.1
	add_child(Escenario.new())
	InsectoVista.redondo = Ajustes.jardin()
	if Ajustes.jardin():
		jardin = JardinVista.new(mapa)
		jardin.por_cuadro = 2   # un cráter grande toca 4 trozos: se dibujan en 2 cuadros, sin tirón
		add_child(jardin)
	else:
		add_child(MapaVista.new(mapa))
	add_child(AguaVista.new(mapa))
	zona_agua = ZonaAgua.new(mapa)
	add_child(zona_agua)
	add_child(efectos)
	efectos.estallo.connect(_al_estallar)
	add_child(camara)
	camara.fov = 70.0
	_crear_pantalla()
	_crear_proyectil()
	var carpeta := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--captura="):
			carpeta = a.trim_prefix("--captura=")
	capturando = carpeta != ""
	_crear_paneles()
	nueva_partida(12345 if capturando else (semilla if semilla >= 0 else randi()), tipos_elegidos.duplicate())
	if capturando:
		var recorrido := Recorrido.new()
		add_child(recorrido)
		recorrido.correr(self, carpeta)


## `tipos` alterna jugadores: 1, 2, 3..., 1, 2, 3...
func nueva_partida(semilla: int, tipos: Array = []) -> void:
	Bitacora.contexto = "armando la partida (semilla %d)" % semilla
	mapa.generar(semilla)
	# Todo el azar de la partida sale de la semilla: así, en red, cada computador calcula lo mismo.
	_azar.seed = semilla
	bot.azar.seed = semilla
	Bitacora.anotar("Mapa: semilla %d, %s, %d de lado" % [semilla, Mapa.Estilo.keys()[mapa.estilo], Config.ANCHO])
	for v in vistas:
		v.queue_free()
	vistas.clear()
	Sonidos.musica(Musica.tema_de(mapa.estilo))   # cada estilo de isla con su música
	if conquista != null:
		conquista.queue_free()
	conquista = null
	abanderado = null
	espera_final = 0.0
	insectos.clear()
	_bajas.clear()
	_junto_rafaga = DanoJunto.new()
	mapa.detonadas.clear()
	_muertes.clear()
	_tnt_cayendo = false
	_eslabon = 0
	_autor_cadena = null
	_aviso_fuego = false
	_tnt_por_fuego = false
	_mecha = Config.TNT_MECHA
	proyectil = null
	rafaga = null
	chorro = {}
	granada = null
	_granada_nodo.visible = false
	_terminar_aereo()
	_segundo_tiro = -1.0
	_cohete.visible = false
	viendo_mapa = false
	var azar := RandomNumberGenerator.new()
	azar.seed = semilla
	var lugares := Insecto.posiciones_iniciales(mapa, Config.POR_EQUIPO * equipos_bot.size(), azar)
	if tipos.is_empty():
		# Sin elección previa (pruebas y recorrido), cada equipo se arma al azar.
		for k in lugares.size():
			tipos.append(azar.randi_range(0, 3))
	for k in lugares.size():
		var i := Insecto.new(tipos[k % tipos.size()], k % equipos_bot.size(), lugares[k])
		insectos.append(i)
		var v := InsectoVista.new(i)
		v.jardin = jardin
		# Todos parten mirando al centro de la isla.
		i.mirada = Seguimiento.giro_hacia(Vector3(Config.ANCHO / 2.0, 0, Config.ANCHO / 2.0) - i.pos)
		v.cuerpo.rotation.y = i.mirada
		add_child(v)
		vistas.append(v)
	_radar.insectos = insectos
	registro.preparar(insectos)
	historial.jugadores = equipos_bot.size()
	historial.filtro = "todo"
	reloj_partida = 0.0
	_agua_proxima = Config.AGUA_DESDE
	_aviso_agua = false
	_subita_hecha = false
	partida = Partida.new(insectos)
	parte = equipo_inicial if equipo_inicial >= 0 else azar.randi_range(0, equipos_bot.size() - 1)
	partida.empezar(parte)
	_marcador.preparar(insectos, equipos_bot, parte)
	_empezar_presentacion()
	registro.anotar(0.0, "Sorteo: parte %s" % registro.equipo(parte))
	_avisar("Sorteo: parte %s" % Config.NOMBRES_EQUIPO[parte])
	activo = -1
	_seguir_turno()


## El paneo sobre la isla con los equipos. La partida espera en "Prepárate…" lo mismo en todos los
## computadores; lo que se ve (cámara y panel) es de cada uno, y en una partida local se puede saltar.
func _empezar_presentacion() -> void:
	_calentar_dibujos()
	if _intro_vista != null:
		_intro_vista.queue_free()
		_intro_vista = null
	_intro = 0.0
	if not presentacion:
		return
	partida.esperar(PRESENTACION)
	_intro = PRESENTACION
	var tipos: Array = []
	for i: Insecto in insectos:
		while tipos.size() <= i.equipo:
			tipos.append([])
		tipos[i.equipo].append(i.tipo)
	var orden := Array(range(equipos_bot.size())).map(func(k: int) -> int: return (parte + k) % equipos_bot.size())
	_intro_vista = Presentacion.new(Config.NOMBRES_MAPA[mapa.estilo], orden, equipos_bot,
		range(equipos_bot.size()).map(func(e: int) -> int: return _nivel_de(e)), tipos, red == null)
	add_child(_intro_vista)
	# Termina detrás del primero que juega: parte del lado contrario y da casi media vuelta.
	_giro_intro = insectos[partida.activo].mirada + PI - 1.9


# Lo que da un tirón la primera vez que se dibuja, dibujado un instante al empezar (invisible o
# diminuto, frente a la cámara): los números de daño y, si se juega con él, el abejorro y las
# abejitas del ataque aéreo. Solo es dibujo: no toca la partida ni el azar.
func _calentar_dibujos() -> void:
	if not is_inside_tree():
		return
	efectos.numero(camara.global_position - camara.global_transform.basis.z * 3.0, "-0123456789", Color(1, 1, 1, 0))
	if not Config.activa(Armas.Arma.AEREO):
		return
	var muestras: Array[Node3D] = [_crear_avion(Config.COLORES_EQUIPO[0]), _crear_abejita()]
	for n in muestras:
		n.scale = Vector3.ONE * 0.01
		n.position = Vector3(0, 0, -2)
		camara.add_child(n)
	for k in 3:
		await get_tree().process_frame
	for n in muestras:
		if is_instance_valid(n):
			n.queue_free()


func presentando() -> bool:
	return _intro > 0.0


## Corta la presentación (una tecla o clic, solo en una partida local).
func saltar_presentacion() -> void:
	if _intro <= 0.0 or red != null:
		return
	_intro = 0.0
	partida._pausa = minf(partida._pausa, 0.3)
	_intro_vista.mostrar(0.0, PRESENTACION)


# Vuela alrededor de la isla, alto, y al final baja detrás del insecto que parte.
func _camara_intro(delta: float) -> void:
	_intro = maxf(_intro - delta, 0.0)
	_intro_vista.mostrar(_intro, PRESENTACION)
	var t := 1.0 - _intro / PRESENTACION
	var centro := Vector3(Config.ANCHO / 2.0, 2.0, Config.ANCHO / 2.0)
	var angulo := _giro_intro + t * 1.9
	var lejos := Config.ANCHO * lerpf(0.95, 0.7, t)
	var vuelo := centro + Vector3(sin(angulo) * lejos, Config.ANCHO * lerpf(0.55, 0.35, t), cos(angulo) * lejos)
	var toma := _elegir_toma()
	var baja := smoothstep(0.7, 1.0, t)
	camara.position = vuelo.lerp(toma.posicion, baja)
	# Mira un poco a la izquierda de la isla: así queda a la derecha, sin el panel encima.
	var izquierda := Vector3(-cos(angulo), 0.0, sin(angulo))
	_mirada = (centro + izquierda * Config.ANCHO * 0.32).lerp(toma.mirar, baja)
	camara.look_at(_mirada)


# Cuando cambia el turno, la cámara pasa al insecto que juega.
func _seguir_turno() -> void:
	if activo == partida.activo:
		return
	activo = partida.activo
	_revisar_agua()
	if Config.SUBITA_DESDE > 0.0 and not _subita_hecha and reloj_partida >= Config.SUBITA_DESDE:
		_muerte_subita()
	_avanzar_fuego()
	registro.turno(reloj_partida, partida.actual())
	AvisosNuevos.al_empezar_turno(self)   # veneno, pegado y encandilado
	_turnos += 1
	_momento_pantalla = MOMENTO_PANTALLA
	if _ayuda_en_este_turno:
		ayuda_vista = true
	_ayuda_en_este_turno = not ayuda_vista and not es_turno_bot() and not bots_quietos and mision == null
	giro = insectos[activo].mirada
	inclinacion = -0.15
	carga = -1.0
	viendo_mapa = false
	arma = Armas.Arma.CUERPO
	for k in Armas.NOMBRES.size():
		if _disponible(k):
			arma = k
			break
	if arma == Armas.Arma.AEREO:
		_iniciar_marca()
	_segundo_tiro = -1.0
	Armas.armar_minas(mapa)   # las que se dejaron antes ya pueden saltar
	_mina_nueva = {}
	bot.nivel = _nivel_de(partida.actual().equipo)
	Sonidos.tocar("turno")
	bot.nuevo_turno()
	_impacto = 0.0
	_suceso = 0.0


# --- Agua ---

# El mar sube al cambiar de turno, para que nadie se ahogue a mitad del suyo, y nunca más de un
# bloque por cambio: "cada X segundos" cuenta desde que subió. Si el turno es más largo que X,
# sube una vez por turno (antes se ponía al día y subía varios bloques de golpe).
func _revisar_agua() -> void:
	if Config.AGUA_DESDE <= 0.0:
		return
	if reloj_partida >= _agua_proxima and mapa.subir_agua():
		_agua_proxima = reloj_partida + Config.AGUA_CADA
		Sonidos.tocar("agua")
		Sonidos.musica("tension")
		_avisar("¡Sube el agua!")
		registro.anotar(reloj_partida, "El agua subió (nivel %d)" % mapa.nivel_agua, Registro.AGUA)
	bot.agua_viene = reloj_partida + Config.TURNO_SEGUNDOS >= _agua_proxima


## Muerte súbita: todos los insectos vivos quedan con muy poca vida y cualquier golpe los bota.
func _muerte_subita() -> void:
	_subita_hecha = true
	for i: Insecto in insectos:
		if i.vivo and i.vida > Config.SUBITA_VIDA:
			i.vida = Config.SUBITA_VIDA
	Sonidos.tocar("sirena")
	Sonidos.musica("tension")
	_avisar("¡Muerte súbita! Todos quedan con %d de vida" % Config.SUBITA_VIDA)
	registro.anotar(reloj_partida, "¡Muerte súbita! Todos quedan con %d de vida" % Config.SUBITA_VIDA, Registro.AGUA)


# En cada cambio de turno el fuego avanza un paso.
func _avanzar_fuego() -> void:
	if mapa.fuego.is_empty():
		_aviso_fuego = false
		return
	var res := Armas.avanzar_fuego(mapa, insectos)
	Sonidos.tocar("fuego")
	for k in range(0, res.borrados.size(), maxi(1, res.borrados.size() / 20)):
		efectos.escombros(Vector3(res.borrados[k]) + Vector3.ONE * 0.5, COLOR_FUEGO, 6)
	for herido in res.heridos:
		_mostrar_dano(herido.insecto, herido.dano)
		registro.dano_solo(reloj_partida, herido.insecto, herido.dano, "fuego",
			"%s perdió %d de vida por el fuego" % [registro.nombre(herido.insecto), herido.dano])
	if not mapa.detonadas.is_empty() and _autor_cadena == null:
		_autor_cadena = partida.actual()
		_tnt_por_fuego = true


func _texto_agua() -> String:
	if Config.SUBITA_DESDE > 0.0:
		if _subita_hecha:
			return "¡Muerte súbita!"
		var queda := Config.SUBITA_DESDE - reloj_partida
		return "Muerte súbita al terminar el turno" if queda <= 0.0 else "Muerte súbita en %s" % _minutos(ceili(queda))
	if Config.AGUA_DESDE <= 0.0:
		return "Sin límite de tiempo"
	var falta := _agua_proxima - reloj_partida
	var antes := "El agua sube" if mapa.nivel_agua == 0 else "Agua nivel %d · sube" % mapa.nivel_agua
	return "%s al terminar el turno" % antes if falta <= 0.0 else "%s en %s" % [antes, _minutos(ceili(falta))]


## Cuánto le queda al turno que se juega (en el disparo, se cuentan los segundos para esconderse).
func _queda_turno() -> float:
	match partida.fase:
		Partida.Fase.APUNTAR:
			return partida.tiempo + Config.RETIRADA_SEGUNDOS
		Partida.Fase.DISPARO:
			return Config.RETIRADA_SEGUNDOS
		Partida.Fase.RETIRADA:
			return partida.retirada
	return 0.0


## El medidor del agua, la zona por inundar en el radar y la lámina sobre la isla. Con tiempo:
## la zona se ve tenue en el radar siempre, y late (también en la isla) cuando sube al terminar este turno.
func _mostrar_agua(fin: bool) -> void:
	var hay := Config.AGUA_DESDE > 0.0 and Config.SUBITA_DESDE <= 0.0 and not fin
	medidor_agua.visible = hay and _radar.visible
	medidor_agua.modulate.a = _radar.modulate.a
	if not hay:
		zona_agua.fuerza = 0.0
		_radar.peligro = 0.0
		return
	zona_agua.revisar()
	var falta := _agua_proxima - reloj_partida
	var pronto := falta <= _queda_turno() and mapa.nivel_agua < Config.ALTO - 3
	var periodo := Config.AGUA_DESDE if mapa.nivel_agua == 0 else Config.AGUA_CADA
	var texto := "sube al terminar el turno" if pronto else "sube en %s" % _minutos(ceili(falta))
	medidor_agua.mostrar(mapa.nivel_agua, 1.0 - falta / periodo, texto, pronto, zona_agua.cuantas())
	_radar.zona = zona_agua.zona
	_radar.version_zona = zona_agua.version_zona
	_radar.peligro = 1.0 if pronto else clampf(1.0 - falta / 60.0, 0.1, 0.6)   # tenue siempre; más fuerte al acercarse
	var fuerza := 1.0 if pronto else (0.5 if falta < 30.0 else 0.0)
	if viendo_mapa:
		fuerza = maxf(fuerza, 0.6)   # en el mapa completo se ve siempre, como la zona en un battle royale
	zona_agua.fuerza = fuerza
	if pronto and _avisado_subida != mapa.nivel_agua and partida.fase == Partida.Fase.APUNTAR:
		_avisado_subida = mapa.nivel_agua
		if zona_agua.cuantas() > 0:
			Sonidos.tocar("turno")
			_avisar("¡El agua sube al terminar este turno! Sal de lo celeste")


static func _minutos(segundos: int) -> String:
	return "%d:%02d" % [segundos / 60, segundos % 60]


func _nivel_de(equipo: int) -> int:
	return niveles_bot[equipo] if equipo < niveles_bot.size() else nivel_bot


func es_turno_bot() -> bool:
	return equipos_bot[partida.actual().equipo]


## Los equipos cuyos secretos (lo que marca su luciérnaga) se pueden mostrar en esta pantalla.
## En red: el equipo de este computador. En un PC con una sola persona: el de ella. Con varias
## personas en el mismo PC: el del turno, si juega una persona; en el turno de un bot, ninguno.
func equipos_que_ven() -> Array:
	if red != null:
		var yo := str(multiplayer.get_unique_id())
		return range(equipos_bot.size()).filter(func(e: int) -> bool: return e < red.duenos.size() and red.duenos[e] == yo)
	var personas := range(equipos_bot.size()).filter(func(e: int) -> bool: return not equipos_bot[e])
	if personas.size() <= 1:
		return personas
	return [] if es_turno_bot() else [partida.actual().equipo]


func _tecla(codigo: Key) -> float:
	if _escribiendo():
		return 0.0
	return float(Input.is_physical_key_pressed(codigo))


## Se está escribiendo en el chat: las teclas son letras, no movimientos.
func _escribiendo() -> bool:
	return get_viewport() != null and get_viewport().gui_get_focus_owner() is LineEdit


func frente_en_suelo() -> Vector2:
	return Vector2(-sin(giro), -cos(giro))


func _physics_process(delta: float) -> void:
	if red != null:
		red.paso_de_red(delta)   # en red, el paso lo da partida_red.gd cuando llega el mando
	elif _pausa_golpe > 0.0:
		_pausa_golpe -= delta    # el golpe congela un instante (lo que se apretó espera en la cola)
	else:
		paso(delta, mando_local(delta))


## Lo que la persona de esta pantalla quiere hacer en este paso: hacia dónde moverse, hacia dónde
## apunta y lo que apretó. Lee teclado y cámara; la simulación (`paso`) no los lee nunca.
func mando_local(delta: float) -> Dictionary:
	var mando := {"giro": giro, "inclinacion": inclinacion, "direccion": Vector2.ZERO, "subir": 0.0, "correr": false,
		"marca": _marca, "rumbo": _rumbo_aereo, "acciones": _acciones}
	_acciones = []
	if partida == null or partida.fase == Partida.Fase.FIN:
		return mando
	var yo := partida.actual()
	if apuntando_aereo():
		var avance := frente_en_suelo() * (_tecla(KEY_W) - _tecla(KEY_S))
		var costado := Vector2(cos(giro), -sin(giro)) * (_tecla(KEY_D) - _tecla(KEY_A))
		_mover_marca((avance + costado) * 14.0 * delta)
		mando.marca = _marca
	elif partida.puede_moverse() and not viendo_mapa and aereo.is_empty():   # con el lanzallamas se puede caminar
		var x := _tecla(KEY_D) - _tecla(KEY_A)
		var y := _tecla(KEY_W) - _tecla(KEY_S)
		var derecha := Vector2(cos(giro), -sin(giro))
		if yo.gran_salto:
			y = 1.0 - _tecla(KEY_S)   # salta hacia adelante; S lo frena
		if yo.volando > 0.0:
			# Vuela hacia donde mira; con Espacio sube y con Shift baja.
			mando.direccion = frente_en_suelo() * y * cos(inclinacion) + derecha * x
			mando.subir = y * sin(inclinacion) + _tecla(KEY_SPACE) - _tecla(KEY_SHIFT)
		else:
			mando.direccion = (frente_en_suelo() * y + derecha * x).limit_length(1.0)
			mando.correr = _tecla(KEY_SHIFT) > 0.0
	if direccion_forzada != Vector2.ZERO and partida.puede_moverse():
		mando.direccion = direccion_forzada
	# Mientras sale el chorro del lanzallamas, la llama sigue a la mira.
	if (partida.puede_atacar() or not chorro.is_empty()) and not es_turno_bot():
		mando.mira = objetivo()
	return mando


## Un paso de la partida. Todo lo que cambia el juego pasa aquí, con lo que trae `mando`
## (ver `mando_local`); en red, todos los computadores dan los mismos pasos con los mismos mandos.
func paso(delta: float, mando: Dictionary) -> void:
	if partida.fase != Partida.Fase.FIN:
		reloj_partida += delta
		# Un aviso cuando falta un minuto (o la mitad, si el plazo es corto).
		var plazo := Config.AGUA_DESDE if Config.AGUA_DESDE > 0.0 else Config.SUBITA_DESDE
		var antes := minf(60.0, plazo / 2.0)
		if plazo > 0.0 and not _aviso_agua and reloj_partida >= plazo - antes:
			_aviso_agua = true
			Sonidos.tocar("turno")
			_avisar("¡Ojo! %s en %s" % ["El agua sube" if Config.AGUA_DESDE > 0.0 else "Muerte súbita",
				_minutos(ceili(plazo - reloj_partida))])
	var yo := partida.actual()
	var direccion := Vector2.ZERO
	var subir := 0.0
	var correr := false
	if es_turno_bot() and bots_quietos:
		if partida.fase == Partida.Fase.APUNTAR:
			partida.pasar()
	elif es_turno_bot():
		var orden := _jugar_bot(delta)
		direccion = orden.get("direccion", Vector2.ZERO)
		subir = orden.get("subir", 0.0)
	elif not mando.is_empty():
		giro = mando.giro
		inclinacion = mando.inclinacion
		_marca = mando.marca
		_rumbo_aereo = mando.rumbo
		punto_mira = mando.get("mira", punto_mira)
		for a: Array in mando.acciones:
			accion(a)
		direccion = mando.direccion
		subir = mando.subir
		correr = mando.get("correr", false)
	for k in insectos.size():
		var i := insectos[k]
		if not i.vivo and not i.por_explotar:
			continue
		var es_activo := k == activo
		if es_activo and _quiere_saltar and i.en_suelo:
			Sonidos.tocar("salto")
		var festeja := i == abanderado and conquista != null and conquista.tiempo > Conquista.SUBE
		var dano := i.avanzar(delta, mapa, direccion if es_activo else Vector2.ZERO,
			(es_activo and _quiere_saltar) or festeja, subir if es_activo else 0.0, es_activo and correr)
		# Hacia dónde mira: hacia donde camina, cava o apunta (con el lanzallamas, a la llama).
		if es_activo and not chorro.is_empty():
			i.mirada = giro
		elif Vector2(i.vel.x, i.vel.z).length() > 0.1:
			i.mirada = Seguimiento.giro_hacia(i.vel)
		elif not i.tunel.is_empty():
			i.mirada = Seguimiento.giro_hacia(i.tunel[0].destino - i.pos)
		elif es_activo and partida.puede_moverse():
			i.mirada = giro
		if dano > 0:
			_mostrar_dano(i, dano)
			registro.dano_solo(reloj_partida, i, dano, "caida", "%s perdió %d de vida al caer" % [registro.nombre(i), dano])
		for roto in i.rotos:
			efectos.escombros(Vector3(roto[0]) + Vector3.ONE * 0.5, _color_de(roto[1]), 3)
		i.rotos.clear()
	_quiere_saltar = false
	_mover_proyectil(delta)
	_avanzar_armas(delta)
	_mover_granada(delta)
	_mover_semillas(delta)
	_mover_kamikaze(delta)
	_avanzar_aereo(delta)
	_avanzar_mina_nueva(delta)
	_avanzar_segundo_tiro(delta)
	if partida.fase != Partida.Fase.FIN:
		Armas.revisar_minas(mapa, insectos)
	_revisar_bajas()
	_avanzar_cadena(delta)
	_avanzar_muertes(delta)
	_caer_tnt(delta)
	_impacto = maxf(_impacto - delta, 0.0)
	_suceso = maxf(_suceso - delta, 0.0)
	var fase_antes := partida.fase
	partida.avanzar(delta, _algo_pasa())
	if not partida.puede_atacar():
		carga = -1.0
	if fase_antes == Partida.Fase.APUNTAR and partida.fase == Partida.Fase.RESOLVER and partida.tiempo <= 0.0:
		registro.anotar(reloj_partida, "A %s se le acabó el tiempo" % registro.nombre(partida.actual()), Registro.FALLO)
	if partida.fase == Partida.Fase.FIN and fase_antes != Partida.Fase.FIN:
		registro.anotar(reloj_partida, "Empate" if partida.resultado == Partida.EMPATE
			else "Gana %s" % registro.equipo(partida.resultado), Registro.OTRO, {"equipo": partida.resultado})
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		Sonidos.musica("")   # silencio para la fanfarria
		if partida.resultado == Partida.EMPATE or not _celebrar():
			Sonidos.tocar("fin")
			viendo_mapa = true
	_seguir_turno()


# Aplica lo que decide el bot y devuelve su orden (trae hacia dónde moverse).
func _jugar_bot(delta: float) -> Dictionary:
	if not partida.puede_atacar():
		return {}
	bot.quedan = range(Armas.NOMBRES.size()).map(func(k: int) -> int: return partida.quedan(k))
	var orden := bot.actualizar(delta, partida.actual(), mapa, insectos)
	if orden.has("giro"):
		giro = lerp_angle(giro, orden.giro, 1.0 - exp(-6.0 * delta))
	if orden.has("inclinacion"):
		inclinacion = lerpf(inclinacion, orden.inclinacion, 1.0 - exp(-6.0 * delta))
	if orden.has("giro_ya"):
		giro = orden.giro_ya
		inclinacion = orden.inclinacion_ya
	if orden.get("habilidad", false):
		_usar_habilidad()
	if orden.get("saltar", false):
		_quiere_saltar = true
	var uso := _uso_del_bot(orden)
	if not uso.is_empty():
		if uso.has("giro"):
			giro = uso.giro
		if uso.has("objetivo"):
			_objetivo_bot = uso.objetivo
		if _ejecutar(uso.arma, uso.get("a"), uso.get("b")):
			match uso.arma:
				Armas.Arma.ESCOPETA:
					_segundo_tiro = 0.7
				Armas.Arma.MINA, Armas.Arma.TNT:
					var sitio := Vector3(uso.a) + Vector3.ONE * 0.5
					_quedarse_mirando(sitio, sitio + Vector3(5.0, 6.0, 5.0), 1.6)
	elif orden.get("pasar", false):
		_avisar("%s no tiene a nadie a tiro" % Config.NOMBRES_EQUIPO[partida.actual().equipo])
		registro.anotar(reloj_partida, "%s no tiene a nadie a tiro y pasa" % registro.nombre(partida.actual()), Registro.FALLO,
			{"autor": partida.actual()})
		partida.pasar()
	return orden


## Qué arma usa el bot según su orden: {arma, a, b (lo que pide `_ejecutar`), giro, objetivo}, o {}.
func _uso_del_bot(orden: Dictionary) -> Dictionary:
	var boca := _boca()
	if orden.has("metralleta"):
		return {"arma": Armas.Arma.METRALLETA, "giro": Seguimiento.giro_hacia(orden.metralleta - boca),
			"objetivo": orden.metralleta}
	if orden.has("bazuca"):
		return {"arma": Armas.Arma.BAZUCA, "a": orden.bazuca, "giro": orden.giro}
	if orden.has("granada"):
		return {"arma": Armas.Arma.GRANADA, "a": orden.granada, "giro": orden.giro}
	if orden.has("pina"):
		return {"arma": Armas.Arma.PINA, "a": orden.pina, "giro": orden.giro}
	if orden.has("kamikaze"):
		return {"arma": Armas.Arma.KAMIKAZE, "giro": orden.kamikaze}
	if orden.has("escopeta"):
		return {"arma": Armas.Arma.ESCOPETA, "a": orden.escopeta, "giro": Seguimiento.giro_hacia(orden.escopeta - boca),
			"objetivo": orden.escopeta}
	if orden.has("llamas"):
		return {"arma": Armas.Arma.LANZALLAMAS, "a": orden.llamas, "giro": Seguimiento.giro_hacia(orden.llamas - boca),
			"objetivo": orden.llamas}
	if orden.has("aereo"):
		return {"arma": Armas.Arma.AEREO, "a": orden.aereo, "b": orden.rumbo}
	if orden.has("espina"):
		return {"arma": Armas.Arma.ESPINA, "a": orden.espina, "giro": Seguimiento.giro_hacia(orden.espina - boca),
			"objetivo": orden.espina}
	for clave: String in ["ramazo", "cuerpo"]:
		if orden.has(clave):
			return {"arma": Armas.Arma.RAMAZO if clave == "ramazo" else Armas.Arma.CUERPO, "a": orden[clave],
				"giro": Seguimiento.giro_hacia(orden[clave].pos - partida.actual().pos)}
	for clave: String in ["mina", "tnt"]:
		if orden.has(clave):
			var celda: Vector3i = orden[clave]
			return {"arma": Armas.Arma.MINA if clave == "mina" else Armas.Arma.TNT, "a": celda,
				"giro": Seguimiento.giro_hacia(Vector3(celda) + Vector3.ONE * 0.5 - boca)}
	return {}


func _mostrar_dano(i: Insecto, dano: int) -> void:
	Sonidos.tocar("dano")
	var fuerza := clampf(dano / 50.0, 0.0, 1.0)   # 50: un bazucazo de lleno
	efectos.numero(i.pos + Vector3.UP * 1.2, "-%d" % dano, Config.COLORES_EQUIPO[i.equipo], 0.85 + 0.65 * fuerza)
	sacudir(0.25 + 0.55 * fuerza)
	# El ataque aéreo congela una sola vez: con 5 bombas seguidas, frenar en cada golpe se sentía como lag.
	if dano >= 10 and not aereo.get("congelo", false):
		congelar(0.03 + 0.09 * fuerza)
		if not aereo.is_empty():
			aereo.congelo = true
	if dano >= 40:
		Sonidos.tocar("remate")


## La cámara tiembla con `fuerza` (0 a 1). Si ya temblaba más, sigue igual.
func sacudir(fuerza: float) -> void:
	_temblor = maxf(_temblor, clampf(fuerza, 0.0, 1.0))


## La partida queda quieta un instante, como si el golpe la frenara. Solo jugando en este
## computador: en red todos tienen que avanzar igual.
func congelar(segundos: float) -> void:
	if red == null:
		_pausa_golpe = maxf(_pausa_golpe, segundos)


## Cámara lenta por unos segundos de verdad (no de juego). No en red, por lo mismo.
func camara_lenta(segundos: float) -> void:
	if red != null or _lento > 0.0:
		return
	_escala_antes = Engine.time_scale
	Engine.time_scale = _escala_antes * 0.35
	_lento = segundos


func _quitar_lento() -> void:
	if _lento > 0.0:
		_lento = 0.0
		Engine.time_scale = _escala_antes


# Cada explosión hace temblar la cámara según su tamaño y lo cerca que está.
func _al_estallar(donde: Vector3, radio: float) -> void:
	var cerca := clampf(1.0 - (camara.global_position.distance_to(donde) - 8.0) / 40.0, 0.2, 1.0)
	sacudir(clampf((radio - 0.5) / 3.0, 0.0, 1.0) * cerca)


# El temblor y la cámara lenta, con el tiempo de verdad.
func _sentir_golpes(delta: float) -> void:
	if _lento > 0.0:
		_lento -= delta / maxf(Engine.time_scale, 0.01)
		if _lento <= 0.0:
			_lento = 0.0
			Engine.time_scale = _escala_antes
	_temblor = maxf(_temblor - delta * 2.2, 0.0)
	var t := _temblor * _temblor if Ajustes.con_temblor() else 0.0
	camara.h_offset = _azar_temblor.randf_range(-1.0, 1.0) * 0.35 * t
	camara.v_offset = _azar_temblor.randf_range(-1.0, 1.0) * 0.35 * t


func _exit_tree() -> void:
	_quitar_lento()


# Avisa una sola vez por cada insecto que queda fuera.
func _revisar_bajas() -> void:
	for i in insectos:
		if i.vivo or _bajas.has(i):
			continue
		_bajas[i] = true
		# Si queda fuera a medio ataque, primero su daño y después la baja.
		_junto_rafaga.anotar(registro, reloj_partida, i)
		for curso: Dictionary in [chorro, aereo]:
			if not curso.is_empty():
				curso.junto.anotar(registro, reloj_partida, i)
		registro.baja(reloj_partida, i, "agua" if i.al_agua else "fuera")
		Sonidos.tocar("fuera")
		sacudir(0.7)
		camara_lenta(0.7)   # se celebra: un momento en cámara lenta
		var motivo := "cayó al agua" if i.al_agua else "quedó fuera"
		if i.al_agua:
			Sonidos.tocar("agua")
		else:
			_muertes.append({"insecto": i, "espera": Config.MUERTE_ESPERA, "paciencia": Config.MUERTE_PACIENCIA})
		_avisar("%s (%s) %s" % [Config.NOMBRES[i.tipo], Config.NOMBRES_EQUIPO[i.equipo], motivo])
		efectos.destello(i.pos + Vector3.UP * 0.3, 0.8)


# La TNT encendida explota de a una, y cada una más fuerte que la anterior.
func _avanzar_cadena(delta: float) -> void:
	if mapa.detonadas.is_empty():
		if _eslabon >= 2:
			registro.anotar(reloj_partida, "¡Explotaron %d TNT en cadena!" % _eslabon, Registro.EXPLOSION,
				{"causa": "tnt", "cuantas": _eslabon, "autor": _autor_cadena})
		_eslabon = 0
		_autor_cadena = null
		_tnt_por_fuego = false
		_mecha = Config.TNT_MECHA
		return
	_mecha -= delta
	if _mecha > 0.0:
		return
	_mecha = Config.TNT_MECHA
	if mapa.minas.has(mapa.detonadas[0]):
		_estallar_mina()
		return
	if _autor_cadena == null:
		_autor_cadena = partida.actual()   # nadie la disparó a propósito: cuenta el del turno
	if _eslabon == 0:
		registro.anotar(reloj_partida, "¡El fuego hizo estallar TNT!" if _tnt_por_fuego
			else "¡%s hizo estallar TNT!" % registro.nombre(_autor_cadena), Registro.EXPLOSION,
			{"causa": "tnt", "autor": null if _tnt_por_fuego else _autor_cadena})
	var radio := Config.TNT_ALCANCE + Armas.extra_de_cadena(_eslabon)
	var res := Armas.estallar_tnt(mapa, insectos, _eslabon)
	_eslabon += 1
	Sonidos.tocar("tnt")
	for centro: Vector3 in res.tnt:
		efectos.destello(centro, radio)
		_mirar_suceso(centro, centro + Vector3(7.0, 9.0, 7.0), 1.6)
	_avisar("¡TNT!" if _eslabon == 1 else "¡TNT x%d!" % _eslabon)
	_mostrar_explosion(res, _autor_cadena)


func _estallar_mina() -> void:
	var dueno: Insecto = mapa.minas[mapa.detonadas[0]].dueno
	var res := Armas.estallar_tnt(mapa, insectos)
	var centro: Vector3 = Vector3.ZERO
	for h in res.heridos:
		centro = h.insecto.pos
	Sonidos.tocar("explosion")
	_avisar("¡Mina!")
	registro.anotar(reloj_partida, "¡Saltó una mina de %s!" % registro.nombre(dueno), Registro.EXPLOSION,
		{"causa": "mina", "autor": dueno})
	for k in range(0, res.escombros.size(), maxi(1, res.escombros.size() / 30)):
		efectos.destello(Vector3(res.escombros[k][0]) + Vector3.ONE * 0.5, 0.6)
		break
	if centro != Vector3.ZERO:
		efectos.destello(centro, Config.MINA_ALCANCE * 0.6)
		_mirar_suceso(centro, centro + Vector3(7.0, 9.0, 7.0), 1.6)
	_mostrar_explosion(res, dueno)


# El que quedó fuera termina de volar y de caer, y recién ahí explota. Uno por uno.
func _avanzar_muertes(delta: float) -> void:
	for m: Dictionary in _muertes:
		m.paciencia -= delta
	# El que terminó en el agua ya no explota.
	_muertes = _muertes.filter(func(m: Dictionary) -> bool: return not m.insecto.al_agua)
	# Como en los juegos de gusanos: primero termina todo el ataque y después explotan.
	if not mapa.detonadas.is_empty() or _atacando():
		return
	if not _muertes.is_empty():
		# La cámara va al primero que va a explotar (y lo sigue si todavía va volando).
		var siguiente: Insecto = _muertes[0].insecto
		for m: Dictionary in _muertes:
			if m.insecto.en_suelo or m.paciencia <= 0.0:
				siguiente = m.insecto
				break
		_mirar_suceso(siguiente.pos, siguiente.pos + Vector3(5.0, 6.0, 5.0), 0.3)
	for m: Dictionary in _muertes:
		var i: Insecto = m.insecto
		if not i.en_suelo and m.paciencia > 0.0:
			continue
		m.espera -= delta
		if m.espera > 0.0:
			return
		_muertes.erase(m)
		i.por_explotar = false
		var centro := i.pos + Vector3.UP * 0.2   # a la altura de las patas: el hueco se nota en el suelo
		var res := Armas.explosion_muerte(mapa, insectos, centro)
		Sonidos.tocar("explosion")
		efectos.destello(centro, Config.MUERTE_ALCANCE)
		_mirar_suceso(centro, centro + Vector3(5.0, 6.0, 5.0), 1.6)   # para ver a quién alcanzó
		_mostrar_explosion(res, i)
		return


## ¿Sigue en curso algún ataque? El disparo en el aire, el segundo escopetazo por venir o el
## golpe recién dado (la cámara lo muestra).
func _atacando() -> bool:
	return _ocupado() or _segundo_tiro >= 0.0 or _impacto > 0.0


## ¿Pasa algo que el turno tiene que esperar? Un ataque, una TNT o mina por estallar, alguien
## volando hacia su explosión o un suceso que la cámara está mostrando.
func _algo_pasa() -> bool:
	return _atacando() or _suceso > 0.0 or not _muertes.is_empty() or _tnt_cayendo or not mapa.detonadas.is_empty()


func _caer_tnt(delta: float) -> void:
	_reloj_tnt += delta
	if _reloj_tnt < Config.TNT_CAIDA:
		return
	_reloj_tnt = 0.0
	var res := mapa.caer_tnt(func(celda: Vector3i) -> bool: return Armas.hay_insecto(insectos, celda))
	_tnt_cayendo = res.movio
	for punto: Vector3 in res.al_agua:
		Sonidos.tocar("agua")
		efectos.escombros(punto, Color(0.6, 0.82, 1.0), 14)
		registro.anotar(reloj_partida, "Un explosivo cayó al agua", Registro.FALLO)


# Dónde quedaría la TNT de la persona, según hacia dónde mira la mira.
func _lugar_tnt() -> Variant:
	return Armas.lugar_tnt(mapa, insectos, _boca(), punto_mira - _boca())


func _dejar_tnt(celda: Vector3i) -> void:
	mapa.poner(celda, Mapa.TNT)
	_tnt_cayendo = true
	Sonidos.tocar("salto")
	registro.anotar(reloj_partida, "%s dejó una TNT" % registro.nombre(partida.actual()), Registro.OTRO,
		{"autor": partida.actual(), "causa": "tnt"})
	partida.termino_disparo()


# Un destello que va y viene sobre cada TNT que está por explotar.
func _dibujar_encendidas(delta: float) -> void:
	_reloj_parpadeo += delta
	_parpadeo.albedo_color.a = 0.25 + 0.55 * absf(sin(_reloj_parpadeo * 14.0))
	while _encendidas.size() < mapa.detonadas.size():
		var n := MeshInstance3D.new()
		var caja := BoxMesh.new()
		caja.size = Vector3.ONE * 1.06
		caja.material = _parpadeo
		n.mesh = caja
		if jardin != null:   # en el jardín los bloques son redondeados: el destello también
			n.mesh = InsectoVista.suave(Vector3.ONE * 1.06)
			n.material_override = _parpadeo
		add_child(n)
		_encendidas.append(n)
	for k in _encendidas.size():
		_encendidas[k].visible = k < mapa.detonadas.size()
		if _encendidas[k].visible:
			var mina := mapa.minas.has(mapa.detonadas[k])
			_encendidas[k].position = Vector3(mapa.detonadas[k]) + Vector3(0.5, 0.15 if mina else 0.5, 0.5)
			_encendidas[k].scale = Vector3(0.55, 0.3, 0.55) if mina else Vector3.ONE


# Llamas sobre lo que arde, con chispas de vez en cuando.
func _dibujar_fuego(delta: float) -> void:
	_fuego_material.albedo_color.a = 0.35 + 0.2 * sin(_reloj_parpadeo * 9.0)
	while _llamas.size() < mapa.fuego.size():
		var n := MeshInstance3D.new()
		var caja := BoxMesh.new()
		caja.size = Vector3(1.08, 1.2, 1.08)
		caja.material = _fuego_material
		n.mesh = caja
		if jardin != null:   # en el jardín, una llama redonda en vez de un cubo
			n.mesh = InsectoVista._elipse(Vector3(1.0, 1.3, 1.0))
			n.material_override = _fuego_material
		add_child(n)
		_llamas.append(n)
	var ardiendo := mapa.fuego.keys()
	for k in _llamas.size():
		_llamas[k].visible = k < ardiendo.size()
		if _llamas[k].visible:
			_llamas[k].position = Vector3(ardiendo[k]) + Vector3(0.5, 0.6, 0.5)
	_reloj_chispas += delta
	if _reloj_chispas > 0.25 and not ardiendo.is_empty():
		_reloj_chispas = 0.0
		var p: Vector3i = ardiendo[randi() % ardiendo.size()]
		efectos.escombros(Vector3(p) + Vector3(0.5, 1.1, 0.5), COLOR_FUEGO, 3)


func _process(delta: float) -> void:
	Bitacora.contexto = _contexto()
	_dibujar_encendidas(delta)
	_dibujar_fuego(delta)
	_dibujar_minas()
	_dibujar_marcas()
	if jardin != null:
		jardin.marcar_insectos(insectos.filter(func(i: Insecto) -> bool: return i.vivo).map(
			func(i: Insecto) -> Vector3: return i.pos))
	for k in vistas.size():
		var i := insectos[k]
		var camina := Vector2(i.vel.x, i.vel.z).length() > 0.1
		vistas[k].actualizar(delta, camina, viendo_mapa, k == activo)
		if camina and i.corriendo and i.en_suelo:
			_reloj_polvo -= delta
			if _reloj_polvo <= 0.0:
				_reloj_polvo = 0.07
				efectos.polvo(i.pos + Vector3.UP * 0.08)
		vistas[k].cuerpo.rotation.y = lerp_angle(vistas[k].cuerpo.rotation.y, i.mirada, 1.0 - exp(-12.0 * delta))
		var armado := k == activo and partida.fase in [Partida.Fase.APUNTAR, Partida.Fase.DISPARO]
		vistas[k].mostrar_arma(arma if armado else -1, inclinacion)
	if viendo_mapa:
		giro_mapa += (_tecla(KEY_D) - _tecla(KEY_A)) * delta * 1.6
		inclinacion_mapa = clampf(inclinacion_mapa + (_tecla(KEY_W) - _tecla(KEY_S)) * delta, 0.3, 1.5)
	_mover_camara(delta)
	_sentir_golpes(delta)
	_dibujar_guia()
	_refrescar_pantalla(delta)


## El ganador conquista la isla: bandera junto a su insecto con más vida, que salta de alegría.
func _celebrar() -> bool:
	var vivos := insectos.filter(func(i: Insecto) -> bool:
		return i.equipo == partida.resultado and i.vivo and not i.por_explotar)
	if vivos.is_empty():
		return false
	vivos.sort_custom(func(a: Insecto, b: Insecto) -> bool: return a.vida > b.vida)
	abanderado = vivos[0]
	# El costado con el suelo más parejo con sus pies.
	var mejor := Vector3.ZERO
	var diferencia := INF
	for lado in [Vector3(1, 0, 0), Vector3(-1, 0, 0), Vector3(0, 0, 1), Vector3(0, 0, -1)]:
		var p: Vector3 = abanderado.pos + lado * 1.0
		var d := absf(mapa.altura(floori(p.x), floori(p.z)) - abanderado.pos.y)
		if d < diferencia:
			diferencia = d
			mejor = Vector3(p.x, mapa.altura(floori(p.x), floori(p.z)), p.z)
	conquista = Conquista.new(Config.COLORES_EQUIPO[partida.resultado])
	conquista.position = mejor
	add_child(conquista)
	var desde := camara.position - mejor
	_giro_conquista = atan2(desde.x, desde.z)
	espera_final = ESPERA_FINAL
	viendo_mapa = false
	Sonidos.tocar("victoria")
	return true


# Gira despacio alrededor de la bandera, un poco desde arriba.
func _camara_conquista(delta: float) -> void:
	_giro_conquista += delta * 0.3
	var centro := conquista.position + Vector3.UP * 1.6
	var toma := centro + Vector3(sin(_giro_conquista) * 5.5, 2.4, cos(_giro_conquista) * 5.5)
	if espera_final <= 0.0:   # con el panel a la derecha, la bandera queda a la izquierda
		centro += camara.global_transform.basis.x * 1.8
	var k := 1.0 - exp(-3.0 * delta)
	camara.position = camara.position.lerp(toma, k)
	_mirada = _mirada.lerp(centro, k)
	camara.look_at(_mirada)


func _mover_camara(delta: float) -> void:
	if _intro > 0.0:
		_camara_intro(delta)
		return
	if conquista != null and not viendo_mapa:
		_camara_conquista(delta)
		return
	if viendo_mapa:
		var centro := Vector3(Config.ANCHO / 2.0, 2.0, Config.ANCHO / 2.0)
		var hacia := Vector3(sin(giro_mapa) * cos(inclinacion_mapa), sin(inclinacion_mapa),
			cos(giro_mapa) * cos(inclinacion_mapa))
		camara.position = centro + hacia * lejania
		camara.look_at(centro)
		_mirada = centro
		return
	var toma := _elegir_toma()
	# En el turno del bot y al cambiar de turno, la cámara se desliza.
	if es_turno_bot() or _resolviendo() or partida.fase == Partida.Fase.CAMBIO or not aereo.is_empty() or apuntando_aereo() \
			or (_suceso > 0.0 and partida.fase != Partida.Fase.APUNTAR):
		var k := 1.0 - exp(-5.0 * delta)
		camara.position = camara.position.lerp(toma.posicion, k)
		_mirada = _mirada.lerp(toma.mirar, k)
	else:
		camara.position = toma.posicion
		_mirada = toma.mirar
	if camara.position.distance_to(_mirada) > 0.1:
		# Mirando justo hacia abajo (el ataque aéreo), "arriba" no sirve de referencia: se usa el norte.
		var vertical := absf((_mirada - camara.position).normalized().dot(Vector3.UP)) > 0.995
		camara.look_at(_mirada, Vector3.FORWARD if vertical else Vector3.UP)


# Qué muestra la cámara: el insecto, el cohete del bot o su blanco.
func _elegir_toma() -> Dictionary:
	if not aereo.is_empty():
		# De costado, mirando primero al avión y después a donde caen las bombas.
		var costado := Vector3(-aereo.d.z, 0, aereo.d.x)
		var baja := smoothstep(1.2, 3.6, aereo.tiempo)
		return {"posicion": _despejar(aereo.centro + costado * 25.0 + Vector3.UP * 17.0),
			"mirar": aereo.centro + Vector3.UP * lerpf(10.0, 2.0, baja)}
	if apuntando_aereo():
		var atras := frente_en_suelo()
		return {"posicion": _marca - Vector3(atras.x, 0, atras.y) * 12.0 + Vector3.UP * 24.0, "mirar": _marca}
	# Lo que pasa solo (insectos que explotan, TNT, minas) se muestra siempre, salvo mientras apuntas.
	if _suceso > 0.0 and (es_turno_bot() or partida.fase != Partida.Fase.APUNTAR):
		return _toma_suceso
	# En el turno del bot, y en el tuyo una vez que terminó la retirada, la cámara sigue lo que todavía
	# anda suelto (granada, kamikaze, cohete) y muestra dónde explotó.
	if es_turno_bot() or _resolviendo():
		if _impacto > 0.0:
			return _toma_impacto
		if granada != null:
			return {"posicion": vista_libre(granada.pos, granada.pos + Vector3(4.0, 5.0, 4.0)), "mirar": granada.pos}
		if kamikaze != null:
			return {"posicion": vista_libre(kamikaze.pos, kamikaze.pos - kamikaze.rumbo * 4.0 + Vector3.UP * 3.0),
				"mirar": kamikaze.pos}
		if proyectil != null:
			var rumbo := Vector3(proyectil.vel.x, 0, proyectil.vel.z).normalized()
			return {"posicion": _despejar(proyectil.pos - rumbo * 6.0 + Vector3.UP * 3.5), "mirar": proyectil.pos}
		if es_turno_bot() and (rafaga != null or not chorro.is_empty() or _segundo_tiro >= 0.0):
			return _toma_de_lejos(_boca(), _objetivo_bot)
		if es_turno_bot() and partida.puede_atacar() and bot.presentando() and bot.rival != null:
			return _toma_de_lejos(_boca(), bot.rival.pos)
	return Seguimiento.calcular(mapa, vistas[activo].position, giro, inclinacion)


## El color de la barra de potencia: verde con poca carga, amarillo a la mitad, rojo al tope.
static func color_potencia(carga_actual: float) -> Color:
	var verde := Color(0.45, 0.85, 0.3)
	var amarillo := Color(1.0, 0.8, 0.15)
	var rojo := Color(0.95, 0.3, 0.12)
	if carga_actual < 0.5:
		return verde.lerp(amarillo, carga_actual * 2.0)
	return amarillo.lerp(rojo, (carga_actual - 0.5) * 2.0)


func _resolviendo() -> bool:
	return partida.fase == Partida.Fase.RESOLVER


# Vista desde el costado y desde arriba, con los dos puntos a la vista.
func _toma_de_lejos(desde: Vector3, hasta: Vector3) -> Dictionary:
	var medio := (desde + hasta) / 2.0
	var distancia := desde.distance_to(hasta)
	var lado := Vector3(hasta.z - desde.z, 0, desde.x - hasta.x).normalized()
	var posicion := medio + lado * (distancia * 0.45 + 5.0) + Vector3.UP * (distancia * 0.45 + 8.0)
	posicion.y = maxf(posicion.y, 13.0)
	return {"posicion": posicion, "mirar": medio}


func _despejar(p: Vector3) -> Vector3:
	while mapa.solido(Vector3i(p.floor())):
		p.y += 1.0
	return p


## Dónde poner la cámara para ver `punto` sin que un cerro lo tape. Prueba primero `desde`; si algo
## tapa, da la vuelta alrededor del punto (8 lados, a la misma distancia) y, si no, sube más.
func vista_libre(punto: Vector3, desde: Vector3) -> Vector3:
	var ojo := punto + Vector3.UP * 0.5   # se mira al insecto o a la explosión, no al suelo
	var lejos := Vector2(desde.x - punto.x, desde.z - punto.z)
	var alto := desde.y - punto.y
	var radio := maxf(lejos.length(), 3.0)
	var angulo := lejos.angle()
	var mejor := _despejar(desde)
	var mejor_libre := -1.0
	for subir in [0.0, 4.0, 9.0]:
		for k in 8:
			# 0, +45°, -45°, +90°, -90°…: lo más parecido a la toma pedida primero.
			var giro := angulo + (ceili(k / 2.0) * (1 if k % 2 == 1 else -1)) * PI / 4.0
			var p := _despejar(punto + Vector3(cos(giro) * radio, alto + subir, sin(giro) * radio))
			var hacia := p - ojo
			var golpe := mapa.rayo(ojo, hacia, hacia.length())
			if golpe.is_empty():
				return p
			if golpe.distancia > mejor_libre:   # si todo tapa, la que deja ver más
				mejor_libre = golpe.distancia
				mejor = p
	return mejor


## La cámara muestra algo que pasa solo, a cualquiera que juegue. Si ya mostraba algo, sigue con lo nuevo
## y alarga la espera; el turno no cambia hasta que termine.
func _mirar_suceso(punto: Vector3, desde: Vector3, segundos: float) -> void:
	_toma_suceso = {"posicion": vista_libre(punto, desde), "mirar": punto}
	_suceso = maxf(_suceso, segundos)


func _quedarse_mirando(punto: Vector3, desde: Vector3, segundos: float) -> void:
	_toma_impacto = {"posicion": vista_libre(punto, desde), "mirar": punto}
	_impacto = segundos


func _unhandled_input(evento: InputEvent) -> void:
	# Durante la celebración, un clic o una tecla muestra el panel final.
	if espera_final > 0.0 and evento.is_pressed() and (evento is InputEventKey or evento is InputEventMouseButton):
		espera_final = 0.0
		get_viewport().set_input_as_handled()
		return
	if evento is InputEventKey and _escribiendo():
		return
	if presentando() and evento.is_pressed() and (evento is InputEventKey or evento is InputEventMouseButton):
		if red == null:
			saltar_presentacion()
			get_viewport().set_input_as_handled()
			# Esc es para pausar: salta la presentación y abre la pausa de una vez.
			if evento is InputEventKey and evento.physical_keycode == KEY_ESCAPE:
				_pausar(true)
		return
	if evento is InputEventKey and evento.physical_keycode == KEY_F2 and not evento.echo:
		solo_isla = evento.pressed
		return
	var capturado := Input.mouse_mode == Input.MOUSE_MODE_CAPTURED
	if _entrada_selector(evento):
		return
	if evento is InputEventKey and evento.pressed and not evento.echo:
		if evento.physical_keycode == KEY_ESCAPE:
			_pausar(true)
			return
		if evento.physical_keycode == KEY_H:
			historial.alternar_corto()   # el corto no pausa
		if evento.physical_keycode == KEY_J:
			abrir_historial()
			return
		if evento.physical_keycode == KEY_F1:
			ver_controles = not ver_controles
			return
	if partida.fase == Partida.Fase.FIN:
		if evento is InputEventKey and evento.pressed and evento.physical_keycode == KEY_R:
			_jugar_otra_vez()
		return
	if not me_toca() and not viendo_mapa:
		if not (evento is InputEventKey and evento.pressed and evento.physical_keycode == KEY_M):
			return
	if evento is InputEventMouseMotion and (capturado or capturando):
		if apuntando_aereo():
			var derecha := Vector2(cos(giro), -sin(giro))
			_mover_marca((derecha * evento.relative.x - frente_en_suelo() * evento.relative.y) * 0.04)
		elif viendo_mapa:
			giro_mapa -= evento.relative.x * SENSIBILIDAD
			inclinacion_mapa = clampf(inclinacion_mapa + evento.relative.y * SENSIBILIDAD, 0.3, 1.5)
		else:
			giro -= evento.relative.x * SENSIBILIDAD
			inclinacion = clampf(inclinacion - evento.relative.y * SENSIBILIDAD, -1.1, 1.0)
	elif evento is InputEventMouseButton:
		_entrada_mouse(evento, capturado)
	elif evento is InputEventKey and evento.pressed and not evento.echo:
		match evento.physical_keycode:
			KEY_SPACE:
				if not viendo_mapa and partida.puede_moverse() and not apuntando_aereo():
					pedir(["saltar"])
			KEY_Q:
				# También mientras carga la bazuca o la granada: el disparo sigue cargando
				# (por ejemplo, el Saltamontes salta y suelta en el aire).
				if not viendo_mapa:
					pedir(["habilidad"])
			KEY_ENTER, KEY_KP_ENTER:
				pedir(["pasar"])
			KEY_M:
				viendo_mapa = not viendo_mapa
				if carga >= 0.0:
					pedir(["cancelar"])
			_ when TECLAS_GRUPO.has(evento.physical_keycode):
				_elegir_del_grupo(TECLAS_GRUPO[evento.physical_keycode])


# Clics y rueda: soltar o cargar el disparo, girar el avión, acercar el mapa o cambiar de arma.
func _entrada_mouse(evento: InputEventMouseButton, capturado: bool) -> void:
	if not evento.pressed:
		if evento.button_index == MOUSE_BUTTON_LEFT and carga >= 0.0:
			pedir(["soltar"])
		return
	if not capturado and not capturando:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED  # el primer clic solo toma el mouse
		return
	match evento.button_index:
		MOUSE_BUTTON_LEFT:
			if not viendo_mapa:
				pedir(["apretar"])
		MOUSE_BUTTON_RIGHT:
			if apuntando_aereo():
				_rumbo_aereo += PI / 4.0
		MOUSE_BUTTON_WHEEL_UP:
			if viendo_mapa:
				lejania = maxf(lejania - Config.ANCHO * 0.08, Config.ANCHO * 0.4)
			elif apuntando_aereo():
				_rumbo_aereo += GIRO_AEREO_RUEDA
			else:
				pedir(["rotar", -1])
		MOUSE_BUTTON_WHEEL_DOWN:
			if viendo_mapa:
				lejania = minf(lejania + Config.ANCHO * 0.08, Config.ANCHO * 2.0)
			elif apuntando_aereo():
				_rumbo_aereo -= GIRO_AEREO_RUEDA
			else:
				pedir(["rotar", 1])


# Las teclas 1 a 5 eligen una columna del selector (ver SelectorArmas.GRUPOS); otra vez, la de abajo.
const TECLAS_GRUPO := {KEY_1: 0, KEY_2: 1, KEY_3: 2, KEY_4: 3, KEY_5: 4}


func _elegir_del_grupo(g: int) -> void:
	var disponibles := range(Armas.Arma.CUERPO + 1).map(func(k: int) -> bool: return _disponible(k))
	var k := SelectorArmas.del_grupo(g, arma, disponibles)
	if k < 0:
		Sonidos.tocar("clic")   # en esa columna no queda nada
		return
	pedir(["arma", k])


# Tab abre el selector; con él abierto, Esc o Tab lo cierran y las teclas de arma eligen.
# Devuelve true si el evento ya se usó.
func _entrada_selector(evento: InputEvent) -> bool:
	if not evento is InputEventKey or evento.echo:
		return selector.abierto() and evento is InputEventMouseButton
	var tecla: Key = evento.physical_keycode
	if tecla == KEY_TAB:
		if evento.pressed:
			if selector.abierto():
				selector.cerrar()
			elif partida.fase != Partida.Fase.FIN and not es_turno_bot() and not capturando_selector_prohibido():
				_dibujar_barra_armas(false)   # con los usos al día
				selector.abrir()
		else:
			selector.soltar_tab()
		return true
	if not selector.abierto() or not evento.pressed:
		return false
	if tecla == KEY_ESCAPE:
		selector.cerrar()
		return true
	if TECLAS_GRUPO.has(tecla):
		_elegir_del_grupo(TECLAS_GRUPO[tecla])
		selector.cerrar()
		return true
	return false


## Un número que resume la partida (insectos, turno, agua y bloques). En red, si dos computadores
## sacan números distintos en el mismo paso, calcularon algo distinto.
func huella() -> int:
	var datos := [partida.activo, partida.fase, mapa.nivel_agua, hash(mapa.bloques), mapa.fuego.size()]
	for i in insectos:
		datos.append([i.pos.snapped(Vector3.ONE * 0.001), i.vida, i.vivo])
	return hash(datos)


## ¿Esta pantalla controla el turno de ahora? (No, si juega un bot o, en red, otra persona.)
func me_toca() -> bool:
	return not es_turno_bot() and (red == null or red.me_toca())


## En línea: alguien se desconectó y un bot juega su equipo desde ahora (en el mismo paso en todos los
## computadores). Si era su turno, el bot lo sigue desde donde quedó.
func pasar_a_bot(equipo: int, nivel := 1) -> void:
	if equipo >= equipos_bot.size() or equipos_bot[equipo]:
		return
	equipos_bot[equipo] = true
	while niveles_bot.size() <= equipo:
		niveles_bot.append(nivel_bot)
	niveles_bot[equipo] = nivel
	var quien := registro.equipo(equipo)
	registro.anotar(reloj_partida, "%s se desconectó: ahora lo juega un bot" % quien, Registro.OTRO)
	_avisar("%s se desconectó: ahora lo juega un bot" % Config.NOMBRES_EQUIPO[equipo])
	Sonidos.tocar("turno")
	if partida != null and partida.actual().equipo == equipo:
		carga = -1.0
		_acciones = []
		bot.nivel = nivel
		bot.nuevo_turno()


## Lo que pide la persona de esta pantalla (saltar, disparar, elegir arma…). En una partida local se hace
## al tiro; en red se guarda para el próximo mando, y lo hacen todos los computadores en el mismo paso.
func pedir(a: Array) -> void:
	if red != null and not red.me_toca():
		return   # en red, solo pide quien juega
	if red == null:
		accion(a)
	else:
		_acciones.append(a)


## Hace una acción de la persona que juega. Es parte de la simulación: no mira teclado ni cámara.
func accion(a: Array) -> void:
	match a[0]:
		"saltar":
			_quiere_saltar = true
		"habilidad":
			_usar_habilidad()
		"pasar":
			_pasar()
		"arma":
			_elegir_arma(a[1])
		"rotar":
			_rotar_arma(a[1])
		"apretar":
			_apretar_disparo()
		"soltar":
			if carga >= 0.0 and partida.actual().tunel.is_empty():
				_soltar_bazuca()
			else:
				carga = -1.0   # metido en su túnel no se dispara: se pierde la carga
		"cancelar":
			carga = -1.0


func _usar_habilidad() -> void:
	var yo := partida.actual()
	if partida.usar_habilidad(mapa, frente_en_suelo(), inclinacion):
		Sonidos.tocar("habilidad")
		_avisar("%s: %s" % [Config.NOMBRES[yo.tipo], Config.NOMBRES_HABILIDAD[yo.tipo].to_lower()])
		registro.anotar(reloj_partida, "%s usó: %s" % [registro.nombre(yo), Config.NOMBRES_HABILIDAD[yo.tipo].to_lower()],
			Registro.HABILIDAD, {"autor": yo})
		AvisosNuevos.habilidad(self, yo)   # lo que hicieron roer y el destello


# La persona termina su turno sin esperar el reloj.
func _pasar() -> void:
	var sin_atacar := partida.fase == Partida.Fase.APUNTAR
	if es_turno_bot() or not partida.pasar():
		return
	pasadas += 1
	if sin_atacar:
		registro.anotar(reloj_partida, "%s pasó el turno sin atacar" % registro.nombre(partida.actual()), Registro.FALLO,
			{"autor": partida.actual()})
	carga = -1.0
	_avisar("%s terminó su turno" % Config.NOMBRES_EQUIPO[partida.actual().equipo])


# --- Armas ---

## El ataque sin arma siempre está; las armas, si se eligieron y quedan usos.
func _disponible(cual: int) -> bool:
	return cual == Armas.Arma.CUERPO or (Config.activa(cual) and partida.quedan(cual) != 0)


func nombre_arma(cual: int) -> String:
	return Config.NOMBRES_ATAQUE[partida.actual().tipo] if cual == Armas.Arma.CUERPO else Armas.NOMBRES[cual]


## Para la bitácora: qué está pasando ahora en la partida.
func _contexto() -> String:
	if partida == null or activo < 0:
		return "partida"
	var i := partida.actual()
	return "turno %d, %s de %s%s, fase %s, arma %s, %d:%02d de partida" % [_turnos, Config.NOMBRES[i.tipo],
		Config.NOMBRES_EQUIPO[i.equipo], " (bot)" if es_turno_bot() else "", Partida.Fase.keys()[partida.fase],
		nombre_arma(arma), int(reloj_partida) / 60, int(reloj_partida) % 60]


func _elegir_arma(cual: int) -> void:
	# Con la escopeta a medias no se puede cambiar.
	if carga >= 0.0 or not partida.puede_atacar() or partida.escopetazos > 0 or es_turno_bot():
		return
	if not _disponible(cual):
		if Config.activa(cual):
			_avisar("Ya no te quedan: %s" % Armas.NOMBRES[cual])
		return
	var antes := arma
	arma = cual
	if arma == Armas.Arma.AEREO and antes != arma:
		_iniciar_marca()


func _rotar_arma(sentido: int) -> void:
	for paso in range(1, Armas.Arma.CUERPO + 1):
		var k := posmod(arma + sentido * paso, Armas.Arma.CUERPO + 1)
		if _disponible(k):
			_elegir_arma(k)
			return


## ¿Hay un disparo en el aire (cohete, ráfaga, granada, bombas del avión o llamas)? Mientras, no
## se puede disparar otro. Es la base de `_atacando` y `_algo_pasa`.
func _ocupado() -> bool:
	return proyectil != null or rafaga != null or granada != null or not aereo.is_empty() or not chorro.is_empty() \
		or not semillas.is_empty() or kamikaze != null


func _apretar_disparo() -> void:
	if not partida.puede_atacar() or not partida.actual().tunel.is_empty() or _ocupado():
		return
	match arma:
		Armas.Arma.BAZUCA, Armas.Arma.GRANADA, Armas.Arma.PINA, Armas.Arma.GOTA:
			carga = 0.0   # se carga mientras se mantiene apretado; sale en _soltar_bazuca
		Armas.Arma.TNT, Armas.Arma.MINA:
			var celda: Variant = _lugar_tnt()
			if celda == null or (arma == Armas.Arma.MINA and mapa.minas.has(celda)):
				_avisar("Ahí no se puede dejar %s" % ("la mina" if arma == Armas.Arma.MINA else "la TNT"))
			else:
				_ejecutar(arma, celda)
		Armas.Arma.AEREO:
			_ejecutar(arma, _marca, Vector2(-sin(_rumbo_aereo), -cos(_rumbo_aereo)))
		Armas.Arma.CUERPO, Armas.Arma.RAMAZO:
			var victima := Armas.objetivo_cuerpo(insectos, partida.actual(), frente_en_suelo())
			if victima == null:
				_avisar("No hay ningún rival pegado a ti")
			else:
				_ejecutar(arma, victima)
		_:
			_ejecutar(arma, punto_mira)   # metralleta, escopeta, lanzallamas, espina y kamikaze: hacia la mira


## El único camino para usar un arma, para la persona y para el bot: empieza el ataque, gasta el uso
## y lo hace. `a` y `b` según el arma: velocidad (bazuca, granada), punto (escopeta, llamas, espina),
## celda (TNT, mina), víctima (golpe, ramazo) o centro y rumbo (ataque aéreo). False si no se pudo.
func _ejecutar(cual: int, a: Variant = null, b: Variant = null) -> bool:
	if cual == Armas.Arma.ESCOPETA:
		# Dos tiros: gasta el uso en el primero y el ataque termina en el segundo.
		if not partida.puede_atacar():
			return false
		arma = cual
		_tirar_escopeta(a)
		return true
	if not partida.atacar_con(cual):
		return false
	arma = cual
	match cual:
		Armas.Arma.BAZUCA:
			_lanzar(a)
		Armas.Arma.GRANADA:
			_lanzar_granada(a)
		Armas.Arma.METRALLETA:
			rafaga = Armas.Rafaga.new()
			_junto_rafaga = DanoJunto.new(partida.actual(), "metralleta")
		Armas.Arma.TNT:
			_dejar_tnt(a)
		Armas.Arma.MINA:
			_dejar_mina(a)
		Armas.Arma.LANZALLAMAS:
			_lanzar_llamas(a - _boca())
		Armas.Arma.AEREO:
			_pedir_aereo(a, b)
		Armas.Arma.ESPINA:
			_tirar_espina(a)
		Armas.Arma.PINA:
			_lanzar_granada(a, true)
		Armas.Arma.GOTA:
			_lanzar(a, true)
		Armas.Arma.KAMIKAZE:
			_soltar_kamikaze()
		Armas.Arma.CUERPO, Armas.Arma.RAMAZO:
			_golpear(a, cual == Armas.Arma.RAMAZO)
	return true


# Los últimos segundos del turno: tic por segundo (los 3 últimos, más agudo), el número en rojo
# que late y la música un poco más rápida.
func _apuro(fin: bool) -> void:
	var segundos := ceili(partida.tiempo)
	var apurado := not fin and partida.fase == Partida.Fase.APUNTAR and segundos <= ULTIMOS_SEGUNDOS \
		and not presentando() and partida.tiempo > 0.0
	if apurado and segundos != _ultimo_tic:
		_ultimo_tic = segundos
		Sonidos.tocar("tac" if segundos <= 3 else "tic")
	if not apurado:
		_ultimo_tic = -1
	Sonidos.apurar(apurado)
	var latido := partida.tiempo - floorf(partida.tiempo) if apurado else 0.0
	_reloj.pivot_offset = _reloj.size / 2.0
	_reloj.scale = Vector2.ONE * (1.0 + 0.3 * latido * latido)
	_reloj.add_theme_color_override("font_color", Color(1.0, 0.3, 0.25) if apurado else Color.WHITE)


# La espina: un solo tiro recto que termina el ataque.
func _tirar_espina(punto: Vector3) -> void:
	var tirador := partida.actual()
	var origen := _boca()
	var res := Armas.espinazo(mapa, insectos, tirador, origen, punto - origen)
	Sonidos.tocar("escopeta")
	efectos.estela(origen, res.punto)
	efectos.destello(res.punto, 0.4)
	_mostrar_explosion(res, tirador)
	if res.heridos.is_empty():
		registro.anotar(reloj_partida, "La espina de %s no le dio a nadie" % registro.nombre(tirador), Registro.FALLO,
			{"autor": tirador, "causa": "espina"})
	partida.termino_disparo()


# Dos tiros por turno; entre uno y otro se puede apuntar y caminar.
func _tirar_escopeta(punto: Vector3) -> void:
	var tirador := partida.actual()
	if partida.escopetazos == 0:
		partida.gastar(Armas.Arma.ESCOPETA)
	partida.escopetazos += 1
	var origen := _boca()
	var res := Armas.escopetazo(mapa, insectos, tirador, origen, punto - origen)
	Sonidos.tocar("escopeta")
	for k in 5:
		var desvio := Vector3(randf() - 0.5, randf() - 0.5, randf() - 0.5) * 0.7
		efectos.estela(origen, res.punto + desvio)
	efectos.destello(res.punto, 0.55)
	_mostrar_explosion(res, tirador)
	if res.heridos.is_empty():
		registro.anotar(reloj_partida, "El escopetazo de %s no le dio a nadie" % registro.nombre(tirador), Registro.FALLO,
			{"autor": tirador, "causa": "escopeta"})
	# Si el primero ya dejó fuera al último rival, no hace falta el segundo: la partida se resuelve.
	var sin_rivales := insectos.all(func(i: Insecto) -> bool:
		return i.equipo == tirador.equipo or not i.vivo or i.vida <= 0)
	if partida.escopetazos >= 2 or sin_rivales:
		if partida.atacar():
			partida.termino_disparo()
			if sin_rivales:
				partida.retirada = 0.0
	else:
		_avisar("Te queda un tiro de escopeta")


func _avanzar_segundo_tiro(delta: float) -> void:
	if _segundo_tiro < 0.0:
		return
	_segundo_tiro -= delta
	if _segundo_tiro > 0.0:
		return
	_segundo_tiro = -1.0
	if partida.puede_atacar():
		_tirar_escopeta(_objetivo_bot)
		var toma := _toma_de_lejos(_boca(), _objetivo_bot)
		_quedarse_mirando(toma.mirar, toma.posicion, 1.4)


## Enciende el lanzallamas: el chorro dura Config.LLAMA_DURACION y se avanza en _avanzar_chorro.
func _lanzar_llamas(_direccion: Vector3) -> void:
	chorro = {"tiempo": 0.0, "tramos": 0, "quemado": {}, "junto": DanoJunto.new(partida.actual(), "llamas"),
		"autor": partida.actual()}


func _avanzar_chorro(delta: float) -> void:
	if chorro.is_empty():
		return
	var tirador: Insecto = chorro.autor
	chorro.tiempo += delta
	var origen := _boca()
	if es_turno_bot() and bot.rival != null and bot.rival.vivo:
		_objetivo_bot = bot.rival.caja().get_center()   # el bot sigue a su blanco
	var apunta := _objetivo_bot if es_turno_bot() else punto_mira
	var direccion := (apunta - origen).normalized()
	if direccion == Vector3.ZERO:
		direccion = Vector3(frente_en_suelo().x, 0, frente_en_suelo().y)
	efectos.llama(origen, direccion, Armas.largo_llama(mapa, origen, direccion))
	# El chorro quema en pulsos, a mitad de cada tramo. En cada uno pasa todo junto: el daño, el
	# empujón, el sonido y el número chico. Al terminar sale el total grande.
	var total := Config.LLAMA_PULSOS
	var tramo := Config.LLAMA_DURACION / total
	while chorro.tramos < total and (chorro.tramos + 0.5) * tramo <= chorro.tiempo:
		chorro.tramos += 1
		Sonidos.tocar("llamas")
		var res := Armas.lanzallamas(mapa, insectos, tirador, origen, direccion, 1.0 / total, chorro.quemado)
		for herido in res.heridos:
			chorro.junto.sumar(herido.insecto, herido.dano)
			if herido.dano > 0:
				var quemado: Insecto = herido.insecto
				efectos.numero(quemado.pos + Vector3.UP * 0.9, "-%d" % herido.dano, Config.COLORES_EQUIPO[quemado.equipo], 0.6)
		res.heridos = []   # el total grande sale al terminar el chorro
		_mostrar_explosion(res, tirador, false)
	if chorro.tiempo >= Config.LLAMA_DURACION or not tirador.vivo:
		var termino := chorro
		chorro = {}
		efectos.humo_llama(origen + direccion * 1.5)
		var junto: DanoJunto = termino.junto
		for i: Insecto in junto.danos:
			_mostrar_dano(i, junto.danos[i])
		junto.anotar_todos(registro, reloj_partida)
		if not junto.hirio():
			registro.anotar(reloj_partida, "El lanzallamas de %s no quemó a nadie" % registro.nombre(tirador), Registro.FALLO,
			{"autor": tirador, "causa": "llamas"})
		partida.termino_disparo()
		if es_turno_bot():
			var toma := _toma_de_lejos(origen, origen + direccion * Config.LLAMA_ALCANCE)
			_quedarse_mirando(toma.mirar, toma.posicion, 1.4)




func _golpear(victima: Insecto, con_ramazo := false) -> void:
	var yo := partida.actual()
	var ataque: String = "Ramazo" if con_ramazo else Config.NOMBRES_ATAQUE[yo.tipo]
	vistas[activo].embestir(victima.pos)
	var res := Armas.ramazo(yo, victima) if con_ramazo else Armas.atacar_cuerpo(yo, victima, mapa)
	Sonidos.tocar("golpe")
	efectos.destello(victima.pos + Vector3.UP * 0.4, 0.7)
	_avisar("¡%s!" % ataque)
	_mostrar_explosion(res, yo)
	partida.termino_disparo()
	if es_turno_bot():
		_quedarse_mirando(victima.pos, victima.pos + Vector3(4.0, 4.5, 4.0), 1.6)


func _lanzar_granada(velocidad: Vector3, pina := false) -> void:
	granada = Armas.Granada.new(_boca(), velocidad, partida.actual())
	granada.pina = pina
	_granada_forma.visible = not pina
	_pina_forma.visible = pina
	_granada_nodo.position = granada.pos
	_granada_nodo.visible = true
	Sonidos.tocar("salto")
	partida.termino_disparo()


func _mover_granada(delta: float) -> void:
	if granada == null:
		return
	var punto: Variant = granada.avanzar(delta, mapa)
	_granada_nodo.position = granada.pos
	_granada_cuenta.text = str(maxi(ceili(granada.mecha - granada.tiempo), 1))
	if not granada.terminado:
		return
	var autor := granada.tirador
	var que := "La piña" if granada.pina else "La granada"
	var causa := "pina" if granada.pina else "granada"
	if punto != null:
		var res := Armas.explotar_pina(mapa, insectos, punto, autor) if granada.pina \
			else Armas.explotar_granada(mapa, insectos, punto)
		Sonidos.tocar("explosion")
		efectos.destello(punto, Config.PINA_CRATER if granada.pina else Config.GRANADA_CRATER)
		_mostrar_explosion(res, autor)
		for s: Armas.Granada in res.get("semillas", []):
			semillas.append(s)
			var n := _cubo(Vector3(0.14, 0.18, 0.14), Color(0.5, 0.32, 0.14), Vector3.ZERO)
			n.position = s.pos
			add_child(n)
			_semillas_vista.append(n)
		if res.heridos.is_empty() and mapa.detonadas.is_empty() and not granada.pina:
			registro.anotar(reloj_partida, "%s de %s no hirió a nadie" % [que, registro.nombre(autor)], Registro.FALLO,
			{"autor": autor, "causa": causa})
		_quedarse_mirando(punto, punto + Vector3(6.0, 8.0, 6.0), 1.8)
	elif granada.al_agua:
		Sonidos.tocar("agua")
		_quedarse_mirando(granada.pos, granada.pos + Vector3(6.0, 8.0, 6.0), 1.4)   # para ver que cayó al agua
		efectos.escombros(granada.pos, Color(0.6, 0.82, 1.0), 14)
		registro.anotar(reloj_partida, "%s de %s cayó al agua" % [que, registro.nombre(autor)], Registro.FALLO,
			{"autor": autor, "causa": causa})
	granada = null
	_granada_nodo.visible = false


# Las semillas de la piña: rebotan un poco y estallan una tras otra.
func _mover_semillas(delta: float) -> void:
	for k in range(semillas.size() - 1, -1, -1):
		var s: Armas.Granada = semillas[k]
		var punto: Variant = s.avanzar(delta, mapa)
		_semillas_vista[k].position = s.pos
		if not s.terminado:
			continue
		if punto != null:
			var res := Armas.explotar_semilla(mapa, insectos, punto)
			Sonidos.tocar("explosion")
			efectos.destello(punto, Config.SEMILLA_CRATER)
			_mostrar_explosion(res, s.tirador)
		elif s.al_agua:
			efectos.escombros(s.pos, Color(0.6, 0.82, 1.0), 4)
		_semillas_vista[k].queue_free()
		_semillas_vista.remove_at(k)
		semillas.remove_at(k)


## Suelta la hormiga kamikaze a los pies, mirando hacia donde mira el insecto.
func _soltar_kamikaze() -> void:
	var yo := partida.actual()
	var frente := Seguimiento.frente(giro, 0.0)
	frente.y = 0.0
	kamikaze = Armas.Kamikaze.new(yo.pos + frente.normalized() * 0.6 + Vector3.UP * 0.05, frente, yo)
	_kamikaze_nodo.position = kamikaze.pos
	_kamikaze_nodo.visible = true
	Sonidos.tocar("mina")
	_avisar("¡Corre, hormiguita!")
	partida.termino_disparo()


func _mover_kamikaze(delta: float) -> void:
	if kamikaze == null:
		return
	var punto: Variant = kamikaze.avanzar(delta, mapa, insectos)
	_kamikaze_nodo.position = kamikaze.pos + Vector3.UP * absf(sin(kamikaze.tiempo * 18.0)) * 0.04
	_kamikaze_nodo.rotation.y = Seguimiento.giro_hacia(kamikaze.rumbo)
	if not kamikaze.terminado:
		return
	var autor := kamikaze.tirador
	if punto != null:
		var res := Armas.explotar_kamikaze(mapa, insectos, punto)
		Sonidos.tocar("explosion")
		efectos.destello(punto, Config.KAMIKAZE_CRATER)
		_mostrar_explosion(res, autor)
		if res.heridos.is_empty() and mapa.detonadas.is_empty():
			registro.anotar(reloj_partida, "La hormiga kamikaze de %s no hirió a nadie" % registro.nombre(autor),
				Registro.FALLO, {"autor": autor, "causa": "kamikaze"})
		_quedarse_mirando(punto, punto + Vector3(6.0, 8.0, 6.0), 1.8)
	elif kamikaze.al_agua:
		Sonidos.tocar("agua")
		_quedarse_mirando(kamikaze.pos, kamikaze.pos + Vector3(6.0, 8.0, 6.0), 1.4)   # para ver que cayó al agua
		efectos.escombros(kamikaze.pos, Color(0.6, 0.82, 1.0), 10)
		registro.anotar(reloj_partida, "La hormiga kamikaze de %s se cayó al agua" % registro.nombre(autor),
			Registro.FALLO, {"autor": autor, "causa": "kamikaze"})
	kamikaze = null
	_kamikaze_nodo.visible = false


func _dejar_mina(celda: Vector3i) -> void:
	Armas.poner_mina(mapa, celda, partida.actual())
	_tnt_cayendo = true
	Sonidos.tocar("mina")
	registro.anotar(reloj_partida, "%s dejó una mina" % registro.nombre(partida.actual()), Registro.OTRO,
		{"autor": partida.actual(), "causa": "mina"})
	# Primero se ve cómo se arma (y si salta), recién después parte la retirada. Mientras se arma ya
	# se puede ir alejando: la explosión alcanza a quien esté cerca, también a quien la dejó.
	_mina_nueva = {"celda": celda, "espera": Config.MINA_ARMADO, "armada": false, "quien": partida.actual()}
	var centro := Vector3(celda) + Vector3(0.5, 0.3, 0.5)
	_mirar_suceso(centro, centro + Vector3(4.0, 5.0, 4.0), Config.MINA_ARMADO + 0.2)
	_avisar("La mina se arma en %d…" % ceili(Config.MINA_ARMADO))


# La mina recién dejada: cuenta hasta armarse; armada, si hay un rival encima salta (y se mira);
# cuando todo terminó, empieza la retirada.
func _avanzar_mina_nueva(delta: float) -> void:
	if _mina_nueva.is_empty():
		return
	var celda: Vector3i = _mina_nueva.celda
	if not _mina_nueva.armada:
		if not mapa.minas.has(celda):   # se cayó o la reventó otra cosa: sigue el turno
			_mina_nueva = {}
			partida.termino_disparo()
			return
		var antes := ceili(_mina_nueva.espera)
		_mina_nueva.espera -= delta
		if _mina_nueva.espera > 0.0:
			if ceili(_mina_nueva.espera) < antes:
				_avisar("La mina se arma en %d…" % ceili(_mina_nueva.espera))
			return
		_mina_nueva.armada = true
		Armas.armar_mina(mapa, celda, _mina_nueva.quien)
		Armas.revisar_minas(mapa, insectos)
		Sonidos.tocar("mina")
		_avisar("¡Mina armada!" if mapa.detonadas.is_empty() else "¡Mina!")
		return
	if mapa.detonadas.is_empty() and _suceso <= 0.0 and _muertes.is_empty():
		_mina_nueva = {}
		partida.termino_disparo()


# Una plancha con una luz: fija mientras se arma, parpadeando cuando ya salta.
func _dibujar_minas() -> void:
	for celda: Vector3i in _minas_vista.keys():
		if not mapa.minas.has(celda):
			_minas_vista[celda].queue_free()
			_minas_vista.erase(celda)
	var encendida := fmod(_reloj_parpadeo, 0.6) < 0.3
	for celda: Vector3i in mapa.minas:
		if not _minas_vista.has(celda):
			var nodo := Node3D.new()
			if jardin != null:   # un hongo rojo; las pintas blancas parpadean cuando está armado
				var hongo := Node3D.new()
				hongo.add_child(_forma("tubo", Vector3(0.2, 0.2, 0.2), Color(0.92, 0.9, 0.82), Vector3(0, 0.1, 0)))
				hongo.add_child(_forma("elipse", Vector3(0.62, 0.26, 0.62), Color(0.82, 0.14, 0.1), Vector3(0, 0.24, 0)))
				nodo.add_child(hongo)
				var pintas := Node3D.new()
				for p in [Vector3(0.12, 0.35, 0.05), Vector3(-0.1, 0.35, -0.1), Vector3(-0.04, 0.36, 0.14)]:
					pintas.add_child(_forma("elipse", Vector3(0.1, 0.05, 0.1), Color(1.0, 0.97, 0.85), p, true))
				nodo.add_child(pintas)
			else:
				nodo.add_child(_cubo(Vector3(0.62, 0.14, 0.62), Color(0.2, 0.22, 0.26), Vector3(0, 0.07, 0)))
				nodo.add_child(_cubo(Vector3(0.18, 0.1, 0.18), Color(1.0, 0.12, 0.08), Vector3(0, 0.18, 0)))
			add_child(nodo)
			_minas_vista[celda] = nodo
		_minas_vista[celda].position = Vector3(celda) + Vector3(0.5, 0.0, 0.5)
		_minas_vista[celda].get_child(1).visible = not mapa.minas[celda].armada or encendida


# Un cubo de color que brilla igual de día o a la sombra.
func _cubo(tam: Vector3, color: Color, donde: Vector3) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	var malla := BoxMesh.new()
	malla.size = tam
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	malla.material = m
	n.mesh = malla
	n.position = donde
	return n


# Una pieza del estilo jardín: "elipse", "suave" (caja redondeada) o "tubo" (`tam.y` es el largo).
# `brilla`: se ve igual a la sombra (las pintas del hongo, la mecha).
func _forma(forma: String, tam: Vector3, color: Color, donde: Vector3, brilla := false,
		giro := Vector3.ZERO) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	match forma:
		"elipse":
			n.mesh = InsectoVista._elipse(tam)
		"suave":
			n.mesh = InsectoVista.suave(tam)
		_:
			var tubo := CylinderMesh.new()
			tubo.top_radius = tam.x / 2.0
			tubo.bottom_radius = tam.x / 2.0
			tubo.height = tam.y
			tubo.radial_segments = 12
			tubo.rings = 1
			n.mesh = tubo
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = 0.6
	if color.a < 1.0:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	if brilla:
		m.emission_enabled = true
		m.emission = color
		m.emission_energy_multiplier = 0.8
	n.material_override = m
	n.position = donde
	n.rotation = giro
	return n


# --- Ataque aéreo ---

## ¿La persona está eligiendo dónde bombardear?
func apuntando_aereo() -> bool:
	return arma == Armas.Arma.AEREO and partida != null and partida.puede_atacar() and aereo.is_empty() \
		and not viendo_mapa and not es_turno_bot() and partida.quedan(Armas.Arma.AEREO) != 0


# La marca parte sobre el rival más cercano.
func _iniciar_marca() -> void:
	var yo := partida.actual()
	var donde := yo.pos + Vector3(frente_en_suelo().x, 0, frente_en_suelo().y) * 10.0
	var menor := INF
	for i in insectos:
		if i.vivo and i.equipo != yo.equipo and yo.pos.distance_to(i.pos) < menor:
			menor = yo.pos.distance_to(i.pos)
			donde = i.pos
	_marca = donde
	_rumbo_aereo = giro
	_mover_marca(Vector2.ZERO)


func _mover_marca(cuanto: Vector2) -> void:
	_marca.x = clampf(_marca.x + cuanto.x, 1.0, Config.ANCHO - 1.0)
	_marca.z = clampf(_marca.z + cuanto.y, 1.0, Config.ANCHO - 1.0)
	_marca.y = maxf(mapa.altura(floori(_marca.x), floori(_marca.z)), Config.NIVEL_AGUA)


# Donde cae cada bomba: un punto rojo al centro y, alrededor, todo lo que alcanza a dañar.
func _dibujar_marcas() -> void:
	var ver := apuntando_aereo()
	var d := Vector3(-sin(_rumbo_aereo), 0, -cos(_rumbo_aereo))
	_dibujar_flecha(ver, d)
	for k in _marcas.size():
		_marcas[k].visible = ver
		_zonas[k].visible = ver
		if ver:
			var p := Armas.blanco_aereo(mapa, _marca, d, k)
			_marcas[k].position = p + Vector3.UP * 0.15
			_marcas[k].scale = Vector3.ONE * (1.0 + 0.15 * sin(_reloj_parpadeo * 8.0 - k))
			_zonas[k].position = p + Vector3.UP * 0.1


# Flechitas blancas que avanzan por la línea de las bombas, en el sentido de la pasada,
# y el avión chico por donde entra.
func _dibujar_flecha(ver: bool, d: Vector3) -> void:
	var largo := FLECHITAS * FLECHITA_PASO
	var corre := fmod(_reloj_parpadeo * 2.5, FLECHITA_PASO)
	for k in _flecha.size():
		_flecha[k].visible = ver
		if not ver:
			continue
		var avance := -largo / 2.0 + k * FLECHITA_PASO + corre
		var p: Vector3 = _marca + d * avance
		var alto := mapa.altura(floori(p.x), floori(p.z))
		_flecha[k].position = Vector3(p.x, maxf(alto, Config.NIVEL_AGUA) + 0.14, p.z)
		_flecha[k].rotation.y = Seguimiento.giro_hacia(d)
		# Aparecen y se desvanecen en las puntas, para que se note que avanzan.
		var borde := minf(avance + largo / 2.0, largo / 2.0 - avance) / FLECHITA_PASO
		_flecha[k].scale = Vector3.ONE * clampf(borde, 0.05, 1.0)
	if ver:
		_flecha_material.albedo_color = Color(1, 1, 1, 0.9)
		if _avion_fantasma == null:
			_avion_fantasma = _crear_avion(Config.COLORES_EQUIPO[partida.actual().equipo])
			_avion_fantasma.scale = Vector3.ONE * 0.4
			add_child(_avion_fantasma)
		var entrada := _marca - d * 10.0
		var alto := 0
		for paso in range(-12, -7):
			var q := _marca + d * paso
			alto = maxi(alto, mapa.altura(floori(q.x), floori(q.z)))
		_avion_fantasma.position = Vector3(entrada.x, alto + 3.0, entrada.z)
		_avion_fantasma.rotation.y = Seguimiento.giro_hacia(d)
	elif _avion_fantasma != null:
		_avion_fantasma.queue_free()
		_avion_fantasma = null


func _pedir_aereo(centro: Vector3, rumbo: Vector2) -> void:
	var d := Vector3(rumbo.x, 0, rumbo.y).normalized()
	var avion := _crear_avion(Config.COLORES_EQUIPO[partida.actual().equipo])
	add_child(avion)
	avion.position = Vector3(centro.x, Config.AEREO_ALTURA + 1.9, centro.z) - d * Config.AEREO_ENTRADA   # las abejitas salen bajo sus patas
	avion.rotation.y = Seguimiento.giro_hacia(d)
	aereo = {"tiempo": 0.0, "pendientes": Armas.bombas_aereas(mapa, centro, rumbo), "en_vuelo": [],
		"centro": centro, "d": d, "avion": avion, "autor": partida.actual(), "fin": 0.0, "heridos": false,
		"recibido": {}, "junto": DanoJunto.new(partida.actual(), "aereo")}
	Sonidos.tocar("avion")
	_avisar("¡Ataque aéreo!")
	registro.anotar(reloj_partida, "%s pidió un ataque aéreo" % registro.nombre(partida.actual()), Registro.OTRO,
		{"autor": partida.actual(), "causa": "aereo"})


func _avanzar_aereo(delta: float) -> void:
	if aereo.is_empty():
		return
	aereo.tiempo += delta
	aereo.avion.position += aereo.d * Config.AEREO_VELOCIDAD * delta
	_aletear(aereo.avion, aereo.tiempo)
	var pendientes: Array = aereo.pendientes
	while not pendientes.is_empty() and pendientes[0].espera <= aereo.tiempo:
		var b: Dictionary = pendientes.pop_front()
		var nodo := _crear_abejita()
		nodo.position = b.pos
		add_child(nodo)
		aereo.en_vuelo.append([Armas.Proyectil.new(b.pos, b.vel), nodo])
		Sonidos.tocar("abejita")
	for par: Array in aereo.en_vuelo.duplicate():
		var bomba: Armas.Proyectil = par[0]
		var nodo: Node3D = par[1]
		var impacto: Variant = bomba.avanzar(delta, mapa, insectos)
		nodo.position = bomba.pos
		if absf(bomba.vel.normalized().y) < 0.99:
			nodo.look_at(bomba.pos + bomba.vel)
		_aletear(nodo, aereo.tiempo + nodo.get_instance_id() % 7)   # las abejitas también aletean (sin humo)
		if impacto != null:
			var res := Armas.explotar_bomba(mapa, insectos, impacto, bomba.previo, aereo.recibido)
			aereo.heridos = aereo.heridos or not res.heridos.is_empty()
			for h in res.heridos:
				aereo.junto.sumar(h.insecto, h.dano)
			Sonidos.tocar("explosion")
			efectos.destello(impacto, Config.AEREO_CRATER + 0.5)
			_mostrar_explosion(res, aereo.autor, false)
		elif bomba.terminado and bomba.al_agua:
			Sonidos.tocar("agua")
			efectos.escombros(bomba.pos, Color(0.6, 0.82, 1.0), 14)
		if bomba.terminado:
			nodo.queue_free()
			aereo.en_vuelo.erase(par)
	if pendientes.is_empty() and aereo.en_vuelo.is_empty():
		aereo.fin += delta
		if aereo.fin >= 1.2:
			aereo.junto.anotar_todos(registro, reloj_partida)
			if not aereo.heridos:
				registro.anotar(reloj_partida, "El ataque aéreo de %s no hirió a nadie" % registro.nombre(aereo.autor), Registro.FALLO,
			{"autor": aereo.autor, "causa": "aereo"})
			_terminar_aereo()
			partida.termino_disparo()




func _terminar_aereo() -> void:
	if aereo.is_empty():
		return
	aereo.avion.queue_free()
	for par: Array in aereo.en_vuelo:
		par[1].queue_free()
	aereo = {}


# El que hace el ataque aéreo: un abejorro grande, peludo y a rayas, con una franja del color de
# quien lo pidió. Mira hacia -Z. En el jardín es redondo; en el estilo de cubos, de bloques.
# Sus alas (nodos "ala_izq" y "ala_der") aletean con _aletear.
func _crear_avion(color: Color) -> Node3D:
	var abejorro := Node3D.new()
	var negro := Color(0.1, 0.09, 0.08)
	var amarillo := Color(0.98, 0.78, 0.18)
	var pieza := func(tam: Vector3, tono: Color, donde: Vector3) -> MeshInstance3D:
		var p: MeshInstance3D = _forma("elipse", tam, tono, donde) if InsectoVista.redondo else _cubo(tam * 0.85, tono, donde)
		abejorro.add_child(p)
		return p
	# El abdomen a rayas (atrás, +Z), el tórax peludo y la cabeza con sus ojos.
	pieza.call(Vector3(2.3, 2.1, 3.0), amarillo, Vector3(0, 0, 1.3))
	pieza.call(Vector3(2.4, 2.2, 0.5), negro, Vector3(0, 0, 0.7))
	pieza.call(Vector3(2.2, 2.0, 0.5), color, Vector3(0, 0, 1.5))   # la franja del equipo
	pieza.call(Vector3(1.6, 1.4, 0.6), negro, Vector3(0, 0, 2.55))
	pieza.call(Vector3(2.1, 2.0, 1.8), Color(0.2, 0.16, 0.1), Vector3(0, 0.1, -0.6))
	pieza.call(Vector3(1.9, 0.7, 1.4), amarillo, Vector3(0, 0.85, -0.6))   # el "cuello" peludo
	pieza.call(Vector3(1.4, 1.3, 1.1), negro, Vector3(0, 0.0, -1.8))
	for lado in [-1.0, 1.0]:
		pieza.call(Vector3(0.45, 0.55, 0.4), Color(0.35, 0.3, 0.3), Vector3(lado * 0.5, 0.25, -2.2))
		# Patitas colgando.
		pieza.call(Vector3(0.18, 0.9, 0.18), negro, Vector3(lado * 0.55, -1.2, -0.4))
		pieza.call(Vector3(0.18, 0.8, 0.18), negro, Vector3(lado * 0.45, -1.1, 0.5))
		# Las alas: un pivote en el lomo y el ala transparente hacia el costado.
		var pivote := Node3D.new()
		pivote.name = "ala_der" if lado > 0 else "ala_izq"
		pivote.position = Vector3(lado * 0.6, 1.0, -0.6)
		abejorro.add_child(pivote)
		var ala: MeshInstance3D = _forma("elipse", Vector3(3.0, 0.08, 1.3), Color(0.92, 0.96, 1.0, 0.72),
			Vector3(lado * 1.5, 0, 0.3)) if InsectoVista.redondo \
			else _cubo(Vector3(2.6, 0.08, 1.1), Color(0.9, 0.95, 1.0), Vector3(lado * 1.3, 0, 0.3))
		pivote.add_child(ala)
	return abejorro


# Las alas suben y bajan rápido (zumbido).
func _aletear(abejorro: Node3D, tiempo: float) -> void:
	var angulo := sin(tiempo * 40.0) * 0.5
	for nombre in ["ala_izq", "ala_der"]:
		var ala := abejorro.get_node_or_null(nombre) as Node3D
		if ala != null:
			ala.rotation.z = angulo if nombre == "ala_izq" else -angulo


# Lo que lanza el abejorro: una abejita kamikaze que baja en picada, la cabeza adelante (-Z),
# el aguijón atrás y las alitas pegadas al lomo. Revienta al llegar.
func _crear_abejita() -> Node3D:
	var nodo := Node3D.new()
	var negro := Color(0.1, 0.09, 0.08)
	var amarillo := Color(0.98, 0.78, 0.18)
	var pieza := func(tam: Vector3, tono: Color, donde: Vector3) -> void:
		nodo.add_child(_forma("elipse", tam, tono, donde) if InsectoVista.redondo else _cubo(tam * 0.85, tono, donde))
	pieza.call(Vector3(0.4, 0.4, 0.55), amarillo, Vector3(0, 0, 0.12))
	pieza.call(Vector3(0.42, 0.42, 0.12), negro, Vector3(0, 0, 0.12))
	pieza.call(Vector3(0.3, 0.3, 0.12), negro, Vector3(0, 0, 0.34))
	pieza.call(Vector3(0.3, 0.3, 0.3), negro, Vector3(0, 0, -0.25))
	pieza.call(Vector3(0.06, 0.06, 0.18), negro, Vector3(0, 0, 0.46))   # el aguijón
	for lado in [-1.0, 1.0]:
		var pivote := Node3D.new()
		pivote.name = "ala_der" if lado > 0 else "ala_izq"
		pivote.position = Vector3(lado * 0.08, 0.2, 0.0)
		nodo.add_child(pivote)
		pivote.add_child(_forma("elipse", Vector3(0.38, 0.04, 0.2), Color(0.92, 0.96, 1.0, 0.75), Vector3(lado * 0.19, 0, 0))
			if InsectoVista.redondo else _cubo(Vector3(0.34, 0.04, 0.18), Color(0.92, 0.96, 1.0), Vector3(lado * 0.17, 0, 0)))
	return nodo


func _boca() -> Vector3:
	return Armas.boca(partida.actual())


func _velocidad_tiro(cuanta_carga: float) -> Vector3:
	var alza := clampf(inclinacion + Config.BAZUCA_ELEVACION, -1.4, 1.45)
	return Seguimiento.frente(giro, alza) * Armas.velocidad_bazuca(cuanta_carga)


func _velocidad_granada(cuanta_carga: float) -> Vector3:
	var alza := clampf(inclinacion + Config.BAZUCA_ELEVACION, -1.4, 1.45)
	return Seguimiento.frente(giro, alza) * Armas.velocidad_granada(cuanta_carga)


func _soltar_bazuca() -> void:
	var potencia := carga
	carga = -1.0
	if arma in [Armas.Arma.GRANADA, Armas.Arma.PINA]:   # la piña se lanza como la granada
		_ejecutar(arma, _velocidad_granada(potencia))
	else:
		_ejecutar(arma, _velocidad_tiro(potencia))


func _lanzar(velocidad: Vector3, gota := false) -> void:
	proyectil = Armas.Proyectil.new(_boca(), velocidad, partida.actual())
	proyectil.gota = gota
	_cohete.position = proyectil.pos
	_cohete.visible = not gota
	_gota_nodo.position = proyectil.pos
	_gota_nodo.visible = gota
	Sonidos.tocar("bazuca")
	partida.termino_disparo()


func _mover_proyectil(delta: float) -> void:
	if proyectil == null:
		return
	var rumbo := proyectil.vel
	var impacto: Variant = proyectil.avanzar(delta, mapa, insectos)
	_cohete.position = proyectil.pos
	_gota_nodo.position = proyectil.pos
	if proyectil.vel.length() > 0.1:
		_cohete.look_at(proyectil.pos + proyectil.vel,
			Vector3.UP if absf(proyectil.vel.normalized().y) < 0.99 else Vector3.RIGHT)
	if impacto != null and proyectil.gota:
		_salpicar(proyectil.previo)
	elif impacto != null:
		explotar(impacto, rumbo, proyectil.previo)
	elif proyectil.terminado and proyectil.al_agua:
		var que := "La gota" if proyectil.gota else "El cohete"
		registro.anotar(reloj_partida, "%s de %s cayó al agua" % [que, registro.nombre(proyectil.tirador)], Registro.FALLO,
			{"autor": proyectil.tirador, "causa": "gota" if proyectil.gota else "bazuca"})
		Sonidos.tocar("agua")
		efectos.escombros(proyectil.pos, Color(0.6, 0.82, 1.0), 14)
	if proyectil.terminado:
		var atras := Vector3(rumbo.x, 0, rumbo.z).normalized()
		_quedarse_mirando(proyectil.pos, proyectil.pos - atras * 7.0 + Vector3.UP * 8.0, 2.2)
		proyectil = null
		_cohete.visible = false
		_gota_nodo.visible = false


## La gota de rocío al chocar: salpica, empuja y apaga el fuego. No daña.
func _salpicar(centro: Vector3) -> void:
	var autor := proyectil.tirador if proyectil != null else partida.actual()
	var res := Armas.salpicar(mapa, insectos, centro)
	Sonidos.tocar("agua")
	efectos.escombros(centro, Color(0.6, 0.85, 1.0), 18)
	var texto := "La gota de %s " % registro.nombre(autor)
	if res.empujados.is_empty() and res.apagados == 0:
		registro.anotar(reloj_partida, texto + "no mojó a nadie", Registro.FALLO, {"autor": autor, "causa": "gota"})
		return
	var partes := []
	if not res.empujados.is_empty():
		partes.append("empujó a " + ", ".join(res.empujados.map(func(i: Insecto) -> String: return registro.nombre(i))))
	if res.apagados > 0:
		partes.append("apagó %d %s" % [res.apagados, "bloque en llamas" if res.apagados == 1 else "bloques en llamas"])
	registro.anotar(reloj_partida, texto + " y ".join(partes), Registro.OTRO, {"autor": autor, "causa": "gota"})


func explotar(centro: Vector3, rumbo := Vector3.ZERO, origen: Variant = null) -> void:
	var res := Armas.explotar(mapa, insectos, centro, rumbo, origen)
	Sonidos.tocar("explosion")
	efectos.destello(centro, Config.BAZUCA_CRATER)
	var autor := proyectil.tirador if proyectil != null else partida.actual()
	_mostrar_explosion(res, autor)
	if res.heridos.is_empty() and mapa.detonadas.is_empty():
		registro.anotar(reloj_partida, "La bazuca de %s no hirió a nadie" % registro.nombre(autor), Registro.FALLO,
			{"autor": autor, "causa": "bazuca"})


# De qué color saltan los pedazos.
func _color_de(t: int) -> Color:
	if t == Mapa.PASTO and mapa.estilo == Mapa.Estilo.NEVADO:
		return Color(0.93, 0.95, 0.98)
	return COLORES[t]


# Escombros, daños y el estallido de cada TNT. `autor` es quien la provocó.
func _mostrar_explosion(res: Dictionary, autor: Insecto, anotar := true) -> void:
	var escombros: Array = res.escombros
	var salto := maxi(1, escombros.size() / 30)
	for k in range(0, escombros.size(), salto):
		efectos.escombros(Vector3(escombros[k][0]) + Vector3.ONE * 0.5, _color_de(escombros[k][1]))
	for herido in res.heridos:
		_mostrar_dano(herido.insecto, herido.dano)
		if not anotar:
			continue
		if _tnt_por_fuego and herido.causa == "tnt":
			registro.dano_solo(reloj_partida, herido.insecto, herido.dano, "tnt",
				"%s perdió %d de vida con una TNT que prendió el fuego" % [registro.nombre(herido.insecto), herido.dano])
		else:
			registro.dano(reloj_partida, autor, herido.insecto, herido.dano, herido.causa)
	if not mapa.fuego.is_empty() and not _aviso_fuego:
		_aviso_fuego = true
		Sonidos.tocar("fuego")
		_avisar("¡La explosión prendió la madera!")
		registro.anotar(reloj_partida, "La explosión de %s prendió la madera" % registro.nombre(autor), Registro.OTRO,
			{"autor": autor, "causa": "fuego"})
	# Si encendió TNT, la cadena queda a su nombre.
	if not mapa.detonadas.is_empty() and _autor_cadena == null:
		_autor_cadena = autor


## Hacia dónde apunta la mira (el centro de la pantalla).
func objetivo() -> Vector3:
	var medio := get_viewport().get_visible_rect().size / 2.0
	var origen := camara.project_ray_origin(medio)
	var direccion := camara.project_ray_normal(medio)
	# Se ignora lo que haya entre la cámara y el insecto.
	origen += direccion * maxf((_boca() - origen).dot(direccion), 0.0)
	return Armas.trazar(mapa, insectos, partida.actual(), origen, direccion).punto


func _avanzar_armas(delta: float) -> void:
	if carga >= 0.0:
		carga = minf(carga + delta / Config.BAZUCA_TIEMPO_CARGA, 1.0)
	_avanzar_chorro(delta)
	if rafaga == null:
		return
	var tirador := partida.actual()
	for n in rafaga.avanzar(delta):
		var apunta := _objetivo_bot if es_turno_bot() else punto_mira
		var direccion := Armas.dispersar(apunta - _boca(), _azar)
		var res := Armas.bala(mapa, insectos, tirador, _boca(), direccion)
		Sonidos.tocar("bala")
		if res.roto:
			Sonidos.tocar("bloque")
		efectos.estela(_boca() + direccion * 0.5, res.punto)
		if res.get("encendio", false):
			_rafaga_hirio = true   # la TNT hace el resto
			if _autor_cadena == null:
				_autor_cadena = tirador
		if res.insecto != null:
			_junto_rafaga.sumar(res.insecto, res.dano)
			_rafaga_hirio = true
		elif res.bloque != null:
			efectos.escombros(res.punto, _color_de(res.tipo), 6 if res.roto else 1)
	# Un solo número por insecto al terminar la ráfaga.
	if rafaga.restantes == 0 or not tirador.vivo:
		rafaga = null
		partida.termino_disparo()
		if es_turno_bot():
			var toma := _toma_de_lejos(_boca(), _objetivo_bot)
			_quedarse_mirando(toma.mirar, toma.posicion, 1.4)
		for i: Insecto in _junto_rafaga.danos:
			_mostrar_dano(i, _junto_rafaga.danos[i])
		_junto_rafaga.anotar_todos(registro, reloj_partida)
		if not _rafaga_hirio:
			registro.anotar(reloj_partida, "La metralleta de %s no hirió a nadie" % registro.nombre(tirador), Registro.FALLO,
			{"autor": tirador, "causa": "metralleta"})
		_junto_rafaga = DanoJunto.new()
		_rafaga_hirio = false


## Las piezas de cada arma que se ven en el aire (y las marcas para apuntar), una vez por partida.
func _crear_proyectil() -> void:
	_crear_cohete()
	_crear_fantasma()
	_crear_lanzables()
	_crear_marcas_aereo()


func _crear_cohete() -> void:
	_cohete = MeshInstance3D.new()
	var malla := BoxMesh.new()
	malla.size = Vector3(0.18, 0.18, 0.42)
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.16, 0.18, 0.14)
	m.emission_enabled = true
	m.emission = Color(0.9, 0.4, 0.1)
	m.emission_energy_multiplier = 0.5
	malla.material = m
	_cohete.mesh = malla
	if jardin != null:
		# Una bellota que sale de la caña: la punta adelante (-Z) y el sombrerito atrás.
		_cohete.mesh = InsectoVista._elipse(Vector3(0.22, 0.22, 0.38))
		var cuerpo_bellota := StandardMaterial3D.new()
		cuerpo_bellota.albedo_color = Color(0.68, 0.45, 0.2)
		cuerpo_bellota.roughness = 0.5
		_cohete.material_override = cuerpo_bellota
		_cohete.add_child(_forma("elipse", Vector3(0.26, 0.26, 0.16), Color(0.32, 0.2, 0.1), Vector3(0, 0, 0.12)))
		_cohete.add_child(_forma("tubo", Vector3(0.04, 0.1, 0.04), Color(0.32, 0.2, 0.1), Vector3(0, 0, 0.22),
			false, Vector3(PI / 2, 0, 0)))
	_cohete.visible = false
	add_child(_cohete)


# La caja roja donde va a quedar la TNT o la mina.
func _crear_fantasma() -> void:
	var caja := BoxMesh.new()
	caja.size = Vector3.ONE * 1.02
	var rojo := StandardMaterial3D.new()
	rojo.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	rojo.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	rojo.albedo_color = Color(1.0, 0.25, 0.15, 0.4)
	caja.material = rojo
	_fantasma.mesh = caja
	if jardin != null:
		_fantasma.mesh = InsectoVista.suave(Vector3.ONE * 1.02)
		_fantasma.material_override = rojo
	_fantasma.visible = false
	add_child(_fantasma)
	_parpadeo.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_parpadeo.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_parpadeo.albedo_color = Color(1.0, 0.95, 0.7, 0.5)


# Granada, piña, gota y hormiga kamikaze.
func _crear_lanzables() -> void:
	if jardin != null:
		_crear_lanzables_jardin()
		return
	_granada_forma.add_child(_cubo(Vector3(0.3, 0.34, 0.3), Color(0.18, 0.46, 0.16), Vector3.ZERO))
	_granada_forma.add_child(_cubo(Vector3(0.1, 0.1, 0.1), Color(0.8, 0.82, 0.86), Vector3(0, 0.22, 0)))
	_granada_nodo.add_child(_granada_forma)
	# La piña: escamas cafés y un penacho verde.
	_pina_forma.add_child(_cubo(Vector3(0.34, 0.42, 0.34), Color(0.55, 0.34, 0.15), Vector3.ZERO))
	_pina_forma.add_child(_cubo(Vector3(0.36, 0.08, 0.36), Color(0.42, 0.24, 0.1), Vector3(0, 0.08, 0)))
	_pina_forma.add_child(_cubo(Vector3(0.36, 0.08, 0.36), Color(0.42, 0.24, 0.1), Vector3(0, -0.1, 0)))
	_pina_forma.add_child(_cubo(Vector3(0.12, 0.2, 0.12), Color(0.3, 0.62, 0.2), Vector3(0, 0.3, 0)))
	_granada_nodo.add_child(_pina_forma)
	# La gota: azul clarita, casi transparente.
	var agua := _cubo(Vector3(0.28, 0.32, 0.28), Color(0.55, 0.8, 1.0), Vector3.ZERO)
	((agua.mesh as BoxMesh).material as StandardMaterial3D).emission_enabled = true
	((agua.mesh as BoxMesh).material as StandardMaterial3D).emission = Color(0.3, 0.6, 1.0)
	_gota_nodo.add_child(agua)
	_gota_nodo.add_child(_cubo(Vector3(0.14, 0.14, 0.14), Color(0.7, 0.9, 1.0), Vector3(0, 0.2, 0)))
	_gota_nodo.visible = false
	add_child(_gota_nodo)
	# La hormiga kamikaze: chiquita, negra, con una mecha encendida en la espalda.
	_kamikaze_nodo.add_child(_cubo(Vector3(0.18, 0.16, 0.18), Color(0.12, 0.1, 0.1), Vector3(0, 0.12, -0.14)))
	_kamikaze_nodo.add_child(_cubo(Vector3(0.12, 0.1, 0.1), Color(0.12, 0.1, 0.1), Vector3(0, 0.1, 0.0)))
	_kamikaze_nodo.add_child(_cubo(Vector3(0.2, 0.18, 0.2), Color(0.12, 0.1, 0.1), Vector3(0, 0.13, 0.14)))
	_kamikaze_nodo.add_child(_cubo(Vector3(0.14, 0.18, 0.08), Color(0.85, 0.12, 0.1), Vector3(0, 0.3, 0.14)))
	_kamikaze_nodo.add_child(_cubo(Vector3(0.04, 0.12, 0.04), Color(1.0, 0.8, 0.2), Vector3(0, 0.44, 0.14)))
	_kamikaze_nodo.visible = false
	add_child(_kamikaze_nodo)
	_granada_cuenta.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_granada_cuenta.fixed_size = true
	_granada_cuenta.no_depth_test = true
	_granada_cuenta.font_size = 56
	_granada_cuenta.pixel_size = 0.0009
	_granada_cuenta.outline_size = 16
	_granada_cuenta.modulate = Color(1.0, 0.85, 0.2)
	_granada_cuenta.position = Vector3(0, 0.8, 0)
	_granada_nodo.add_child(_granada_cuenta)
	_granada_nodo.visible = false
	add_child(_granada_nodo)


# Lo mismo en el estilo jardín: una bellota, una piña, una gota de rocío y la hormiguita.
func _crear_lanzables_jardin() -> void:
	var cafe_oscuro := Color(0.32, 0.2, 0.1)
	_granada_forma.add_child(_forma("elipse", Vector3(0.3, 0.36, 0.3), Color(0.68, 0.45, 0.2), Vector3(0, -0.03, 0)))
	_granada_forma.add_child(_forma("elipse", Vector3(0.34, 0.17, 0.34), cafe_oscuro, Vector3(0, 0.12, 0)))
	_granada_forma.add_child(_forma("tubo", Vector3(0.04, 0.12, 0.04), cafe_oscuro, Vector3(0, 0.24, 0)))
	_granada_nodo.add_child(_granada_forma)
	_pina_forma.add_child(_forma("elipse", Vector3(0.34, 0.44, 0.34), Color(0.58, 0.36, 0.16), Vector3.ZERO))
	for y in [-0.1, 0.06]:
		_pina_forma.add_child(_forma("elipse", Vector3(0.37, 0.08, 0.37), Color(0.42, 0.24, 0.1), Vector3(0, y, 0)))
	_pina_forma.add_child(_forma("elipse", Vector3(0.12, 0.18, 0.12), Color(0.3, 0.62, 0.2), Vector3(0, 0.27, 0)))
	_granada_nodo.add_child(_pina_forma)
	_gota_nodo.add_child(_forma("elipse", Vector3(0.3, 0.3, 0.3), Color(0.55, 0.82, 1.0, 0.8), Vector3.ZERO, true))
	_gota_nodo.add_child(_forma("elipse", Vector3(0.14, 0.2, 0.14), Color(0.55, 0.82, 1.0, 0.8), Vector3(0, 0.16, 0), true))
	_gota_nodo.visible = false
	add_child(_gota_nodo)
	var negro := Color(0.12, 0.1, 0.1)
	for z in [-0.15, 0.0, 0.15]:
		_kamikaze_nodo.add_child(_forma("elipse", Vector3(0.17, 0.15, 0.18), negro, Vector3(0, 0.12, z)))
	_kamikaze_nodo.add_child(_forma("elipse", Vector3(0.15, 0.15, 0.13), Color(0.85, 0.12, 0.1), Vector3(0, 0.27, 0.13)))
	_kamikaze_nodo.add_child(_forma("tubo", Vector3(0.03, 0.12, 0.03), Color(1.0, 0.8, 0.2), Vector3(0, 0.4, 0.13), true))
	_kamikaze_nodo.visible = false
	add_child(_kamikaze_nodo)
	_granada_cuenta.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_granada_cuenta.fixed_size = true
	_granada_cuenta.no_depth_test = true
	_granada_cuenta.font_size = 56
	_granada_cuenta.pixel_size = 0.0009
	_granada_cuenta.outline_size = 16
	_granada_cuenta.modulate = Color(1.0, 0.85, 0.2)
	_granada_cuenta.position = Vector3(0, 0.8, 0)
	_granada_nodo.add_child(_granada_cuenta)
	_granada_nodo.visible = false
	add_child(_granada_nodo)


# Los anillos donde caen las bombas y las flechitas del rumbo del avión.
func _crear_marcas_aereo() -> void:
	var anillo := TorusMesh.new()
	anillo.inner_radius = 0.18   # el punto donde cae la bomba
	anillo.outer_radius = 0.34
	var rojo_marca := StandardMaterial3D.new()
	rojo_marca.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	rojo_marca.albedo_color = Color(1.0, 0.12, 0.08)
	rojo_marca.no_depth_test = true
	anillo.material = rojo_marca
	for k in Config.AEREO_BOMBAS:
		var n := MeshInstance3D.new()
		n.mesh = anillo
		n.visible = false
		add_child(n)
		_marcas.append(n)
	_flecha_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_flecha_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_flecha_material.no_depth_test = true
	# Cada flechita es una ">" de dos palitos, que apunta hacia -Z (adelante).
	var palito := BoxMesh.new()
	palito.size = Vector3(0.16, 0.05, 0.85)
	palito.material = _flecha_material
	for k in FLECHITAS:
		var n := Node3D.new()
		for lado in [-1.0, 1.0]:
			var p := MeshInstance3D.new()
			p.mesh = palito
			p.position = Vector3(lado * 0.27, 0, 0.28)
			p.rotation.y = lado * 0.75   # las puntas se juntan adelante
			n.add_child(p)
		n.visible = false
		add_child(n)
		_flecha.append(n)
	# El área que daña cada bomba: un círculo rojo transparente con borde.
	var area := CylinderMesh.new()
	area.top_radius = Config.AEREO_ALCANCE_DANO
	area.bottom_radius = Config.AEREO_ALCANCE_DANO
	area.height = 0.02
	area.radial_segments = 40
	var rojo_suave := StandardMaterial3D.new()
	rojo_suave.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	rojo_suave.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	rojo_suave.albedo_color = Color(1.0, 0.15, 0.1, 0.16)
	rojo_suave.no_depth_test = true
	rojo_suave.render_priority = -1
	area.material = rojo_suave
	var borde := TorusMesh.new()
	borde.inner_radius = Config.AEREO_ALCANCE_DANO - 0.08
	borde.outer_radius = Config.AEREO_ALCANCE_DANO
	borde.rings = 40
	var rojo_borde := rojo_suave.duplicate()
	rojo_borde.albedo_color = Color(1.0, 0.25, 0.2, 0.55)
	borde.material = rojo_borde
	for k in Config.AEREO_BOMBAS:
		var z := MeshInstance3D.new()
		z.mesh = area
		var b := MeshInstance3D.new()
		b.mesh = borde
		z.add_child(b)
		z.visible = false
		add_child(z)
		_zonas.append(z)
	_fuego_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_fuego_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_fuego_material.albedo_color = COLOR_FUEGO
	var punto := SphereMesh.new()
	punto.radius = 0.06
	punto.height = 0.12
	var blanco := StandardMaterial3D.new()
	blanco.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	blanco.albedo_color = Color.WHITE
	punto.material = blanco
	for k in 7:
		var n := MeshInstance3D.new()
		n.mesh = punto
		n.visible = false
		add_child(n)
		_guia.append(n)


# Guía corta: muestra cómo parte el tiro, no dónde va a caer.
func _dibujar_guia() -> void:
	var ver := arma in [Armas.Arma.BAZUCA, Armas.Arma.GRANADA, Armas.Arma.PINA, Armas.Arma.GOTA] and not viendo_mapa \
		and partida.puede_atacar() \
		and not es_turno_bot()
	var celda: Variant = null
	if arma in [Armas.Arma.TNT, Armas.Arma.MINA] and not viendo_mapa and partida.puede_atacar() and not es_turno_bot():
		celda = _lugar_tnt()
	_fantasma.visible = celda != null
	if celda != null:
		_fantasma.position = Vector3(celda as Vector3i) + Vector3.ONE * 0.5
	var cuanta := carga if carga >= 0.0 else 0.5
	var v := _velocidad_granada(cuanta) if arma in [Armas.Arma.GRANADA, Armas.Arma.PINA] else _velocidad_tiro(cuanta)
	for k in _guia.size():
		var t := (k + 1) * 0.05
		_guia[k].visible = ver
		_guia[k].position = _boca() + v * t + Vector3.DOWN * Config.GRAVEDAD * t * t / 2.0


# --- Textos en pantalla ---

func _crear_pantalla() -> void:
	var capa := CanvasLayer.new()
	add_child(capa)
	for texto: Label in [_ayuda, _turno, _reloj, _aviso, _mira, _mouse_suelto]:
		texto.add_theme_color_override("font_outline_color", Color.BLACK)
		texto.add_theme_constant_override("outline_size", 6)
		capa.add_child(texto)
	_ayuda.position = Vector2(16, 12)
	_ayuda.add_theme_font_size_override("font_size", 15)
	capa.add_child(ficha)
	ficha.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT, Control.PRESET_MODE_MINSIZE, 16)
	ficha.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_arriba_al_centro(_turno, 8, 24)
	_arriba_al_centro(_reloj, 36, 44)
	_arriba_al_centro(_aviso, 150, 30)
	_mouse_suelto.text = "El mouse está fuera del juego: haz clic para volver (ese clic no dispara)"
	_mouse_suelto.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
	_arriba_al_centro(_mouse_suelto, 196, 20)
	_mira.text = "+"
	_centrar(_mira, 30)
	_radar = Radar.new(mapa)
	capa.add_child(_radar)
	capa.add_child(_marcador)
	_radar.size = _radar.custom_minimum_size
	_radar.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT, Control.PRESET_MODE_KEEP_SIZE, 16)
	capa.add_child(medidor_agua)
	# Justo encima del radar, del mismo ancho (si el texto es más alto, crece hacia arriba).
	medidor_agua.anchor_left = 1.0
	medidor_agua.anchor_right = 1.0
	medidor_agua.anchor_top = 1.0
	medidor_agua.anchor_bottom = 1.0
	medidor_agua.grow_vertical = Control.GROW_DIRECTION_BEGIN
	medidor_agua.offset_right = -16.0
	medidor_agua.offset_left = -16.0 - Radar.LADO
	medidor_agua.offset_bottom = -16.0 - Radar.LADO - 6.0
	medidor_agua.offset_top = medidor_agua.offset_bottom - 50.0
	_barra.show_percentage = false
	_barra.max_value = 1.0
	_barra.step = 0.0
	_barra.custom_minimum_size = Vector2(320, 22)
	# Redondeada y con borde, como el resto de la interfaz; el color va de verde a rojo con la carga.
	var fondo_barra := StyleBoxFlat.new()
	fondo_barra.bg_color = Color(Estilo.FONDO, 0.85)
	fondo_barra.border_color = Estilo.BORDE
	fondo_barra.set_border_width_all(2)
	fondo_barra.set_corner_radius_all(11)
	_barra.add_theme_stylebox_override("background", fondo_barra)
	_barra_relleno.set_corner_radius_all(9)
	_barra_relleno.set_expand_margin_all(-3)
	_barra.add_theme_stylebox_override("fill", _barra_relleno)
	var titulo_barra := Label.new()
	titulo_barra.text = "POTENCIA"
	titulo_barra.add_theme_font_size_override("font_size", 13)
	titulo_barra.add_theme_color_override("font_color", Estilo.AMARILLO)
	titulo_barra.add_theme_color_override("font_outline_color", Color.BLACK)
	titulo_barra.add_theme_constant_override("outline_size", 5)
	titulo_barra.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titulo_barra.size = Vector2(320, 18)
	titulo_barra.position = Vector2(0, -20)
	_barra.add_child(titulo_barra)
	capa.add_child(_barra)
	_barra.size = _barra.custom_minimum_size
	_barra.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM, Control.PRESET_MODE_KEEP_SIZE, 92)
	var capa_armas := CanvasLayer.new()
	capa_armas.layer = 2
	add_child(capa_armas)
	capa_armas.add_child(selector)
	selector.elegida.connect(func(k: int) -> void: pedir(["arma", k]))


func _crear_paneles() -> void:
	_final.add_theme_font_size_override("font_size", 48)
	_final.add_theme_constant_override("outline_size", 6)
	# Con nombres en línea ("Maximiliano (Turquesa)") el título no cabe en una línea: se parte y se achica.
	_final.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_final.custom_minimum_size.x = 440
	_final.add_theme_color_override("font_outline_color", Color.BLACK)
	_panel_final = _panel(_final, [["otra", "Jugar otra vez", _jugar_otra_vez],
		["estadisticas_final", "Estadísticas", abrir_historial.bind("estadisticas")],
		["historial_final", "Historial", abrir_historial],
		["menu", "Volver al menú", func() -> void: salir_al_menu.emit()]])
	_panel_final.visible = false
	var titulo := Label.new()
	titulo.text = "Pausa"
	titulo.add_theme_font_size_override("font_size", 38)
	_pausa = _panel(titulo, [["seguir", "Seguir jugando", _pausar.bind(false)],
		["historial", "Historial", abrir_historial],
		["ajustes", "Ajustes", _ver_ajustes.bind(true)],
		["salir_menu", "Volver al menú", func() -> void: salir_al_menu.emit()]])
	_pausa.process_mode = Node.PROCESS_MODE_ALWAYS   # sus botones andan en pausa
	_pausa.visible = false

	var capa := CanvasLayer.new()
	capa.layer = 3
	capa.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(capa)
	_ajustes = Ajustes.new()
	capa.add_child(_ajustes)
	_ajustes.visible = false
	_ajustes.cerrar.connect(_ver_ajustes.bind(false))
	botones["volver_ajustes"] = _ajustes.botones["volver_ajustes"]

	historial = RegistroVista.new(registro)
	add_child(historial)
	historial.cerrada.connect(_historial_cerrado)
	botones["cerrar_historial"] = historial.boton_cerrar


func _ver_ajustes(si: bool) -> void:
	_ajustes.visible = si
	_pausa.visible = not si


## La partida se detiene mientras se lee el historial.
func abrir_historial(pestana := "lista") -> void:
	_pausado_antes = get_tree().paused
	_mouse_antes = Input.mouse_mode
	get_tree().paused = true
	carga = -1.0
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	historial.abrir(pestana)


func _historial_cerrado() -> void:
	get_tree().paused = _pausado_antes
	Input.mouse_mode = _mouse_antes


# Un cuadro al centro con un título y botones.
func _panel(titulo: Label, opciones: Array) -> Control:
	var capa := CanvasLayer.new()
	capa.layer = 2
	add_child(capa)
	var centro := CenterContainer.new()
	capa.add_child(centro)
	centro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	centro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var fondo := PanelContainer.new()
	fondo.add_theme_stylebox_override("panel", Estilo.panel(28))
	fondo.custom_minimum_size.x = 380
	centro.add_child(fondo)
	var columna := VBoxContainer.new()
	columna.add_theme_constant_override("separation", 12)
	fondo.add_child(columna)
	columna.add_child(Estilo.encabezado("Insect Ops"))
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	columna.add_child(titulo)
	for opcion in opciones:
		var b := Button.new()
		b.text = opcion[1]
		b.add_theme_font_size_override("font_size", 24)
		b.pressed.connect(Sonidos.tocar.bind("clic"))
		b.pressed.connect(opcion[2])
		Estilo.boton(b, opcion[0])
		columna.add_child(b)
		botones[opcion[0]] = b
	return centro


func _pausar(si: bool) -> void:
	solo_isla = false
	_ver_solo_isla(false)
	get_tree().paused = si
	_pausa.visible = si
	_quitar_lento()
	carga = -1.0
	if si:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _jugar_otra_vez() -> void:
	if mision != null:
		mision.reintentar()   # la misma isla y los mismos equipos
		return
	if red != null:
		_avisar("En red, la revancha se arma desde la sala (pronto)")
		return
	nueva_partida(randi(), tipos_elegidos.duplicate())


func _arriba_al_centro(texto: Label, desde_arriba: float, tamano: int) -> void:
	texto.add_theme_font_size_override("font_size", tamano)
	texto.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	texto.offset_top = desde_arriba
	texto.grow_horizontal = Control.GROW_DIRECTION_BOTH


func _centrar(texto: Label, tamano: int) -> void:
	texto.add_theme_font_size_override("font_size", tamano)
	texto.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	texto.grow_horizontal = Control.GROW_DIRECTION_BOTH
	texto.grow_vertical = Control.GROW_DIRECTION_BOTH


# El arma elegida abajo y, si está abierto, el selector.
func _dibujar_barra_armas(fin: bool) -> void:
	var ver := not fin and not es_turno_bot() and not capturando_selector_prohibido() and not presentando() \
		and not _hay_dialogo()
	if not ver:
		selector.cerrar()
		selector.mostrar_indicador(false)
		return
	var usos := []
	var disponibles := []
	var activas := []
	for k in Armas.Arma.CUERPO + 1:
		usos.append(-1 if k == Armas.Arma.CUERPO else partida.quedan(k))
		disponibles.append(_disponible(k))
		activas.append(k == Armas.Arma.CUERPO or Config.activa(k))
	selector.mostrar(arma, partida.actual().tipo, usos, disponibles, activas)
	selector.mostrar_indicador(not viendo_mapa)


## Mientras corre un disparo (ráfaga, chorro, escopeta a medias) no se cambia de arma.
func capturando_selector_prohibido() -> bool:
	return carga >= 0.0 or partida.escopetazos > 0 or _ocupado()


func _avisar(texto: String) -> void:
	_aviso.text = texto
	_reloj_aviso = 3.0


## ¿Está hablando un personaje de la historia? Entonces se ve solo el diálogo y de quién es el turno.
func _hay_dialogo() -> bool:
	return mision != null and mision.hablando()


func _refrescar_pantalla(delta: float) -> void:
	_reloj_aviso -= delta
	_aviso.visible = _reloj_aviso > 0.0 and not _hay_dialogo()
	_mouse_suelto.visible = Input.mouse_mode != Input.MOUSE_MODE_CAPTURED and not capturando and me_toca() \
		and partida.fase != Partida.Fase.FIN and not get_tree().paused and not presentando() and not _hay_dialogo()
	var fin := partida.fase == Partida.Fase.FIN
	_mira.visible = not fin and not viendo_mapa and not es_turno_bot() and not apuntando_aereo() and aereo.is_empty() \
		and not presentando() and not _hay_dialogo()
	_dibujar_barra_armas(fin)
	# La mira se apaga cuando la metralleta no alcanza.
	var lejos: bool = _mira.visible and arma == Armas.Arma.METRALLETA \
		and _boca().distance_to(objetivo()) > Config.METRALLETA_ALCANCE
	_mira.modulate = Color(1, 1, 1, 0.35) if lejos else Color.WHITE
	_barra.visible = carga >= 0.0
	_barra.value = maxf(carga, 0.0)
	_barra_relleno.bg_color = color_potencia(_barra.value)

	var i := partida.actual()
	var color: Color = Config.COLORES_EQUIPO[i.equipo]
	_turno.text = "Turno de %s · %s%s" % [Config.NOMBRES_EQUIPO[i.equipo], Config.NOMBRES[i.tipo],
		" (bot %s)" % Config.NIVELES[_nivel_de(i.equipo)].to_lower() if es_turno_bot() else ""]
	_turno.add_theme_color_override("font_color", color)
	# Con nombres largos en línea no choca con el marcador de la derecha.
	_turno.add_theme_font_size_override("font_size", 24 if _turno.text.length() <= 40 else 19)
	match partida.fase:
		Partida.Fase.APUNTAR: _reloj.text = str(ceili(partida.tiempo))
		Partida.Fase.RETIRADA: _reloj.text = "" if es_turno_bot() else "¡Escóndete! %d  (Enter: listo)" % ceili(partida.retirada)
		Partida.Fase.CAMBIO: _reloj.text = "Prepárate…"
		_: _reloj.text = ""
	_apuro(fin)
	_turno.visible = not fin
	_reloj.visible = not fin and not _hay_dialogo()

	var estado := "usada" if partida.habilidad_usada else "disponible"
	if i.mojado:
		estado = "mojado"
	if i.volando > 0.0:
		estado = "quedan %.1f s" % i.volando
	ficha.mostrar(i, estado, es_turno_bot())

	espera_final = maxf(espera_final - delta, 0.0)
	_panel_final.visible = fin and espera_final <= 0.0 and mision == null
	# Con bandera, el panel va a la derecha para no taparla.
	_panel_final.anchor_left = 0.5 if conquista != null else 0.0
	if fin:
		var empate := partida.resultado == Partida.EMPATE
		var ganador: String = "" if empate else Config.NOMBRES_EQUIPO[partida.resultado]
		_final.text = "¡Empate!" if empate else "¡%s\nconquistó la isla!" % ganador
		_final.add_theme_font_size_override("font_size", 48 if ganador.length() <= 12 else 36)
		_final.add_theme_color_override("font_color",
			Color.WHITE if empate else Config.COLORES_EQUIPO[partida.resultado])

	_ayuda.visible = not fin and not presentando() and not _hay_dialogo()   # en el paneo y al hablar, limpia
	if viendo_mapa:
		_ayuda.text = "MAPA COMPLETO\nMouse o A/D/W/S: girar   Rueda: acercar\nM: volver"
	elif ver_controles or (_ayuda_en_este_turno and mision == null):   # la historia enseña los controles a su modo
		_ayuda.text = "WASD: caminar   Shift: correr   Espacio: saltar   Q: habilidad\n" \
			+ "Clic: disparar   Tab o 1-5: armas (otra vez: la siguiente)\n" \
			+ "M: mapa   Enter: pasar   H / J: historial   Esc: pausa\n" \
			+ "F1: %s   F2 (mantener): ver solo la isla" % ("ocultar" if ver_controles else "fijar esta ayuda")
	else:
		_ayuda.text = "F1: controles"
	if apuntando_aereo():
		_ayuda.text = "ATAQUE AÉREO\nMouse o WASD: mover la marca\nRueda: girar 15°   Clic derecho: girar 45°\n" \
			+ "Las flechitas: hacia dónde pasa el abejorro\nClic izquierdo: ¡bombardear!\nTab o 1-5: otra arma"
	# Los avisos del historial van justo debajo de la ayuda.
	historial.arriba = (_ayuda.position.y + _ayuda.get_combined_minimum_size().y + 8.0) if _ayuda.visible else 12.0
	_marcador.activo = activo
	_marcador.tiempo = "Partida %s" % _minutos(int(reloj_partida))
	_marcador.agua = _texto_agua()
	_marcador.refrescar()
	_radar.activo = activo
	_radar.giro = giro_mapa if viendo_mapa else giro
	_mostrar_agua(fin)
	_radar.refrescar()
	_ordenar_recuadros(delta, fin)
	_ver_solo_isla(solo_isla)


# Marcador, tarjeta y radar: en pantalla limpia aparecen solo un momento al cambiar de turno y
# cuando hay daño o bajas. Si tapan al insecto que juega o la mira, se vuelven casi transparentes.
func _ordenar_recuadros(delta: float, fin: bool) -> void:
	var vida := 0
	for i: Insecto in insectos:
		vida += i.vida if i.vivo else 0
	if _vida_en_juego >= 0 and vida != _vida_en_juego:
		_momento_pantalla = MOMENTO_PANTALLA
	_vida_en_juego = vida
	_momento_pantalla = maxf(_momento_pantalla - delta, 0.0)
	var ver := not fin and (not Ajustes.limpia() or _momento_pantalla > 0.0 or viendo_mapa)
	_marcador.visible = ver
	ficha.visible = ver and not presentando()
	_radar.visible = ver
	# Lo que no hay que tapar: el insecto que juega y la mira.
	var cuidar: Array[Vector2] = [get_viewport().get_visible_rect().size / 2.0]
	var yo := partida.actual().pos + Vector3.UP * 0.5
	if not camara.is_position_behind(yo):
		cuidar.append(camara.unproject_position(yo))
	var apuntando := carga >= 0.0 or apuntando_aereo()
	for par in [[_marcador, 1.0], [ficha, 1.0], [_radar, 1.0 if apuntando else 0.75]]:
		var recuadro: Control = par[0]
		var tapa := false
		for p in cuidar:
			tapa = tapa or recuadro.get_global_rect().grow(8.0).has_point(p)
		recuadro.modulate.a = move_toward(recuadro.modulate.a, 0.3 if tapa else par[1], delta * 4.0)


## F2: esconde todos los textos y recuadros (también la vida sobre los insectos) y al soltarla vuelven.
func _ver_solo_isla(ocultar: bool) -> void:
	if ocultar and _capas_ocultas.is_empty():
		for capa: CanvasLayer in find_children("*", "CanvasLayer", true, false):
			if capa.visible:
				capa.visible = false
				_capas_ocultas.append(capa)
	elif not ocultar and not _capas_ocultas.is_empty():
		for capa: CanvasLayer in _capas_ocultas:
			if is_instance_valid(capa):
				capa.visible = true
		_capas_ocultas.clear()
	for v in vistas:
		v.etiqueta.visible = not ocultar
		if ocultar:
			v.efectos.visible = false
			v.barra.visible = false
