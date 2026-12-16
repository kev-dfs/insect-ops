extends RefCounted
## Turnos, tiempo, retirada y resultado. No dibuja nada.

const Config = preload("res://scripts/config.gd")
const Mapa = preload("res://scripts/mapa.gd")
const Insecto = preload("res://scripts/insecto.gd")
const Nuevas = preload("res://scripts/habilidades_nuevas.gd")

enum Fase { APUNTAR, DISPARO, RETIRADA, RESOLVER, CAMBIO, FIN }
const SIN_RESULTADO := -1
const EMPATE := -2

var insectos: Array
var activo := 0
var fase: int = Fase.CAMBIO
var tiempo := Config.TURNO_SEGUNDOS
var retirada := 0.0
var habilidad_usada := false
var escopetazos := 0             # tiros de escopeta que van en este turno
var _gastadas := {}              # [jugador, arma] -> veces que la usó
var resultado := SIN_RESULTADO   # número del jugador ganador, o EMPATE
var jugadores := 2
var _ultimo := {}                # jugador -> último insecto suyo que jugó
var _pausa := 0.0
var _espera := 0.0
var al_empezar := {}              # lo que le pasó al insecto del turno al empezar: veneno, pegado, encandilado
var forzar := SIN_RESULTADO       # modo historia: la misión ya se decidió; termina al cambiar de turno


func _init(lista: Array) -> void:
	insectos = lista
	for i: Insecto in lista:
		jugadores = maxi(jugadores, i.equipo + 1)


func empezar(equipo := 0) -> void:
	_ultimo = {}
	_gastadas = {}
	resultado = SIN_RESULTADO
	_tomar(_siguiente_de(equipo))


## Alarga el "Prepárate…" del primer turno (la presentación de la partida). Es parte de la simulación:
## en red se llama igual en todos los computadores.
func esperar(segundos: float) -> void:
	_pausa = maxf(_pausa, segundos)


func actual() -> Insecto:
	return insectos[activo]


func puede_moverse() -> bool:
	return fase in [Fase.APUNTAR, Fase.DISPARO, Fase.RETIRADA] and actual().vivo


func puede_atacar() -> bool:
	return fase == Fase.APUNTAR and actual().vivo


## Antes de atacar, o en los segundos para esconderse (para escapar más lejos, taparse o encandilar).
## La fuerza de hormiga no: solo sirve para el ataque, que ya pasó.
func puede_habilidad() -> bool:
	if habilidad_usada or escopetazos != 0 or not actual().vivo:
		return false
	return fase == Fase.APUNTAR or (fase == Fase.RETIRADA and actual().tipo != Config.Tipo.HORMIGA)


## Usos que le quedan al jugador del turno; -1: sin límite.
func quedan(arma: int, equipo := -1) -> int:
	if arma >= Config.ARMAS_USOS.size() or Config.ARMAS_USOS[arma] < 0:
		return -1
	var e := actual().equipo if equipo < 0 else equipo
	return maxi(Config.ARMAS_USOS[arma] - _gastadas.get([e, arma], 0), 0)


## Empieza el ataque con esa arma y gasta un uso. Es el único camino para atacar con un arma,
## para la persona y para el bot (así ninguna se olvida de gastar). False si no se puede atacar.
func atacar_con(arma: int) -> bool:
	if not atacar():
		return false
	gastar(arma)
	return true


func gastar(arma: int) -> void:
	var clave := [actual().equipo, arma]
	_gastadas[clave] = _gastadas.get(clave, 0) + 1


func usar_habilidad(mapa: Mapa, frente: Vector2, inclinacion: float) -> bool:
	if not puede_habilidad():
		return false
	var yo := actual()
	var pudo := Nuevas.usar(yo, mapa, insectos, frente, inclinacion) if Nuevas.es_nuevo(yo.tipo) \
		else yo.usar_habilidad(mapa, frente, inclinacion)
	if not pudo:
		return false
	habilidad_usada = true
	return true


## Se apretó el gatillo (solo hay un ataque por turno).
func atacar() -> bool:
	if not puede_atacar():
		return false
	fase = Fase.DISPARO
	return true


## Terminar el turno ya: sin atacar, o sin esperar la retirada.
func pasar() -> bool:
	if not fase in [Fase.APUNTAR, Fase.RETIRADA]:
		return false
	_cerrar()
	return true


## Terminó de disparar: quedan unos segundos para esconderse.
func termino_disparo() -> void:
	if fase == Fase.DISPARO:
		fase = Fase.RETIRADA
		retirada = Config.RETIRADA_SEGUNDOS


## `hay_disparos` indica que todavía va un cohete o una ráfaga.
func avanzar(delta: float, hay_disparos: bool) -> void:
	match fase:
		Fase.APUNTAR:
			tiempo = maxf(tiempo - delta, 0.0)
			if tiempo <= 0.0 or not actual().vivo:
				_cerrar()
		Fase.DISPARO:
			if not actual().vivo:
				_cerrar()
		Fase.RETIRADA:
			retirada = maxf(retirada - delta, 0.0)
			if retirada <= 0.0 or not actual().vivo:
				_cerrar()
		Fase.RESOLVER:
			# Se espera a que todo termine de caer antes de sacar cuentas.
			_espera += delta
			if (not hay_disparos and _todos_quietos()) or _espera > 15.0:
				_pasar_turno()
		Fase.CAMBIO:
			if not hay_disparos:
				_pausa -= delta
			# El agua puede dejar fuera a alguien justo al cambiar de turno.
			if not actual().vivo or _quedan().size() <= 1 or forzar != SIN_RESULTADO:
				_cerrar()
			elif _pausa <= 0.0:
				fase = Fase.APUNTAR


func _cerrar() -> void:
	fase = Fase.RESOLVER
	_espera = 0.0
	actual().volando = 0.0


func _todos_quietos() -> bool:
	return insectos.all(func(i: Insecto) -> bool:
		return not i.vivo or (i.en_suelo and i.volando <= 0.0 and i.tunel.is_empty() and not Nuevas.moviendose(i)
			and Vector2(i.vel.x, i.vel.z).length() < 0.2))


func _vivos(equipo: int) -> int:
	return insectos.filter(func(i: Insecto) -> bool: return i.vivo and i.equipo == equipo).size()


func _quedan() -> Array:
	return range(jugadores).filter(func(e: int) -> bool: return _vivos(e) > 0)


func _pasar_turno() -> void:
	if forzar != SIN_RESULTADO:
		fase = Fase.FIN
		resultado = forzar
		return
	var quedan := _quedan()
	if quedan.size() <= 1:
		fase = Fase.FIN
		resultado = quedan[0] if quedan.size() == 1 else EMPATE
		return
	for paso in range(1, jugadores + 1):
		var siguiente := (actual().equipo + paso) % jugadores
		if siguiente in quedan:
			_tomar(_siguiente_de(siguiente))
			return


# El siguiente insecto vivo del equipo, en orden y dando la vuelta.
func _siguiente_de(equipo: int) -> int:
	for paso in range(1, insectos.size() + 1):
		var k: int = posmod(_ultimo.get(equipo, -1) + paso, insectos.size())
		if insectos[k].vivo and insectos[k].equipo == equipo:
			return k
	return activo


func _tomar(indice: int) -> void:
	if activo < insectos.size():
		Nuevas.terminar_turno(actual())   # se le pasan el pegado y el encandilado
	activo = indice
	_ultimo[actual().equipo] = indice
	actual().caparazon = false   # dura hasta su próximo turno
	actual().aliento = Config.ALIENTO
	Insecto.golpe_fuerte = false   # la fuerza de hormiga dura solo su turno
	habilidad_usada = false
	escopetazos = 0
	tiempo = Config.TURNO_SEGUNDOS
	al_empezar = Nuevas.empezar_turno(actual())   # veneno
	if actual().mojado:   # la gota: este turno sin Q ni estamina
		actual().aliento = 0.0
		habilidad_usada = true
	if actual().encandilado:
		tiempo = maxf(Config.TURNO_SEGUNDOS - Config.DESTELLO_MENOS, Config.TURNO_MINIMO)
	fase = Fase.CAMBIO
	_pausa = Config.PAUSA_ENTRE_TURNOS
