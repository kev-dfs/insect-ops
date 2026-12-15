extends RefCounted
## El rival del computador. Decide qué hacer en su turno; no dibuja nada.

const Config = preload("res://scripts/config.gd")
const Mapa = preload("res://scripts/mapa.gd")
const Insecto = preload("res://scripts/insecto.gd")
const Armas = preload("res://scripts/armas.gd")
const Nuevas = preload("res://scripts/habilidades_nuevas.gd")
const Seguimiento = preload("res://scripts/camara_seguimiento.gd")

enum Paso { PENSAR, HABILIDAD, BUSCAR, CAMINAR, APUNTAR }

const ALCANCE_METRALLETA := 12.0
const TIRO_BUENO := 28.0            # puntaje desde el que no vale la pena caminar
const ALCANCE_TIRO := 23.0          # bazuca más explosión
const RESERVA := 4.0                # segundos que se guarda para apuntar y disparar
const BLANCOS_DIFICIL := 3
const PRESENTACION := 1.4           # segundos mostrando a quién le apunta
const APUNTE := 0.8                 # segundos apuntando antes de disparar
const ALZAS := [-0.3, -0.1, 0.05, 0.2, 0.35, 0.5, 0.65, 0.8, 0.95, 1.1, 1.25]
const CARGAS := 21
const PRUEBAS_POR_PASO := 8
const CARGAS_GRANADA := 9
const PRUEBA_GRANADA := 0.3         # aunque la bazuca rinda, a veces compara con la granada
const PRUEBA_PINA := 0.4            # con un tiro de granada elegido, a veces lanza la piña
const AEREO_BUENO := 40.0           # puntaje desde el que vale la pena gastar el ataque aéreo
const _TIC := 1.0 / 60.0            # el mismo paso que usa el juego
const VALOR_BLOQUE := [3.0, 5.0, 8.0]   # puntaje por bloque roto de la estructura, por nivel (como ese daño)
const VALOR_DERRIBO := 60.0         # de más, si con eso la estructura queda en el suelo

var nivel := 1                      # 0 fácil, 1 normal, 2 difícil
var azar := RandomNumberGenerator.new()
var paso: int = Paso.PENSAR
var rival: Insecto
var _reloj := 0.0
var _prueba := 0
var _blancos: Array = []
var _mejor := {}
var _plan := {}
var _ya_camino := false
var _caminando := 0.0
var _revision := 0.0
var _desde := Vector3.ZERO
var _transcurrido := 0.0
var _ruta: Array[Vector3] = []
var agua_viene := false              # el juego avisa que el mar está por subir
var _subiendo := false
var quedan: Array = Config.ARMAS_USOS.duplicate()  # usos que le quedan de cada arma; -1: sin límite
var _aereo := {}                     # el mejor bombardeo de este turno
var _con_granada := false            # ya está probando tiros de granada
var _a_golpear := false              # sin armas a distancia: camina hasta pegarse al rival
## Historia: los bloques que el bot quiere romper (el hormiguero que defiendes). Cada tiro se valora
## por el daño a tus insectos y por los bloques que rompe; el bot elige el que más rinde.
var estructura: Array[Vector3i] = []
var _mapa: Mapa                      # el del turno (para saber qué queda de la estructura)
var _senuelo: Insecto                # blanco de mentira en el centro de la estructura, para apuntarle


func nuevo_turno() -> void:
	paso = Paso.PENSAR
	_reloj = 0.8
	_ya_camino = false
	_subiendo = false
	_transcurrido = 0.0
	_ruta.clear()
	_plan = {}
	rival = null
	_aereo = {}
	_con_granada = false
	_a_golpear = false


func _puede(arma: int) -> bool:
	return Config.activa(arma) and quedan[arma] != 0


## No le queda nada que dispare de lejos: solo el golpe sin arma (y TNT o mina, que se dejan al lado).
func sin_distancia() -> bool:
	return not [Armas.Arma.BAZUCA, Armas.Arma.GRANADA, Armas.Arma.METRALLETA, Armas.Arma.ESCOPETA,
		Armas.Arma.LANZALLAMAS, Armas.Arma.AEREO, Armas.Arma.ESPINA, Armas.Arma.PINA, Armas.Arma.KAMIKAZE].any(_puede)


## Está mostrando el blanco antes de disparar (para que la cámara lo enseñe).
func presentando() -> bool:
	return paso == Paso.APUNTAR and _reloj > APUNTE


## Devuelve lo que quiere hacer en este instante. Claves posibles: direccion,
## subir, saltar, habilidad, pasar (terminar sin atacar), giro, inclinacion (se llega de a poco), giro_ya,
## inclinacion_ya (al instante), bazuca (velocidad), metralleta (punto), tnt (celda), granada (velocidad),
## escopeta (punto), llamas (punto), aereo (centro) con rumbo, mina (celda), cuerpo (insecto),
## espina (punto), ramazo (insecto).
func actualizar(delta: float, yo: Insecto, mapa: Mapa, insectos: Array) -> Dictionary:
	var orden := {}
	_mapa = mapa
	_transcurrido += delta
	# Se acaba el tiempo del turno: deja de buscar y decide con lo que tiene.
	if paso in [Paso.BUSCAR, Paso.CAMINAR] and _transcurrido > Config.TURNO_SEGUNDOS - RESERVA \
			and yo.en_suelo and rival != null:
		_ya_camino = true
		_decidir(yo, mapa, insectos, orden)
		return orden
	if paso == Paso.PENSAR:
		_reloj -= delta
		if _reloj > 0.0:
			return orden
		# El caparazón lo usa en todos los niveles.
		if yo.tipo == Config.Tipo.ESCARABAJO and not yo.caparazon:
			orden.habilidad = true
		rival = _elegir_rival(yo, insectos, _explorar(mapa, yo))
		if rival == null:
			return orden
		# Con un rival pegado, el golpe sin arma: siempre si lo bota o lo remata.
		var victima := _a_mano(yo, mapa, insectos)
		if victima != null:
			rival = victima
			_apuntar({"cuerpo": victima})
			return orden
		# Si el agua lo va a alcanzar, primero busca altura.
		if agua_viene and yo.en_suelo and yo.pos.y < mapa.superficie() + 1.0:
			paso = Paso.CAMINAR
			_subiendo = true
			_ya_camino = true
			_caminando = 0.0
			_revision = 0.0
			_desde = yo.pos
			return orden
		# Las habilidades (túnel, vuelo, salto…) son para acercarse a un insecto; con la estructura de
		# blanco no se usan: si no, la hormiga se la comería por dentro con un túnel.
		if yo.tipo != Config.Tipo.ESCARABAJO and azar.randf() < Config.BOT_USA_HABILIDAD[nivel] \
				and rival != _senuelo and not _de_cerca(yo, mapa, insectos):
			_plan = planear_habilidad(yo, mapa, insectos)
		if _plan.is_empty():
			_empezar_a_buscar(yo, insectos)
		else:
			paso = Paso.HABILIDAD
			_reloj = 0.0
		return orden
	if rival == null or not rival.vivo:
		paso = Paso.PENSAR
		_reloj = 0.0
		return orden
	orden.giro = Seguimiento.giro_hacia(rival.pos - yo.pos)
	match paso:
		Paso.HABILIDAD:
			_usar_plan(delta, yo, mapa, insectos, orden)
		Paso.BUSCAR:
			# Puede haber quedado pegado a un rival al caminar o saltar.
			var pegado: Insecto = _a_mano(yo, mapa, insectos) if _prueba == 0 and not _con_granada else null
			if pegado != null:
				rival = pegado
				_apuntar({"cuerpo": pegado})
			elif not _con_granada and _de_cerca(yo, mapa, insectos):
				_apuntar(_tiro_corto(yo, insectos))
			else:
				var cargas := CARGAS_GRANADA if _con_granada else CARGAS
				for n in PRUEBAS_POR_PASO:
					if _prueba >= ALZAS.size() * cargas * _blancos.size():
						_decidir(yo, mapa, insectos, orden)
						break
					if _con_granada:
						_probar_granada(yo, mapa, insectos)
					else:
						_probar_tiro(yo, mapa, insectos)
		Paso.CAMINAR:
			_caminar(delta, yo, mapa, insectos, orden)
		Paso.APUNTAR:
			_reloj -= delta
			if _mejor.has("alza"):
				orden.giro = _mejor.giro
				orden.inclinacion = clampf(_mejor.alza - Config.BAZUCA_ELEVACION, -1.1, 1.0)
			else:
				orden.inclinacion = -0.15
				if _mejor.has("kamikaze"):
					orden.giro = _mejor.kamikaze   # mira hacia donde va a soltar la hormiga
			if _reloj <= 0.0:
				_disparar(yo, orden)
				paso = Paso.PENSAR
				_reloj = 99.0   # ya atacó: espera su próximo turno
	return orden


func _elegir_rival(yo: Insecto, insectos: Array, rutas: Dictionary = {}) -> Insecto:
	var mejor: Insecto = null
	var puntaje := INF
	var todos := insectos
	# La estructura también es un blanco (si tiene con qué romperla de lejos).
	var senuelo := senuelo_estructura(_mapa) if not sin_distancia() else null
	if senuelo != null:
		todos = insectos + [senuelo]
	for i: Insecto in todos:
		if not i.vivo or i.equipo == yo.equipo:
			continue
		# Prefiere al que está cerca (caminando) y al que tiene poca vida.
		var lejos := yo.pos.distance_to(i.pos)
		if not rutas.is_empty() and lejos > ALCANCE_TIRO:
			var pasos: float = rutas.pasos[_celda(i.pos)]
			lejos = pasos if pasos >= 0.0 else lejos * 2.0
		var p := lejos + i.vida * 0.05
		if p < puntaje:
			puntaje = p
			mejor = i
	return mejor


func _plano(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


# --- Rutas por el terreno ---

func _celda(p: Vector3) -> int:
	var x := clampi(floori(p.x), 0, Config.ANCHO - 1)
	var z := clampi(floori(p.z), 0, Config.ANCHO - 1)
	return x + z * Config.ANCHO


## Recorre el terreno desde el insecto, subiendo de a 1 y bajando sin hacerse
## daño. Devuelve pasos (-1: no se llega), origen de cada celda y el orden.
func _explorar(mapa: Mapa, yo: Insecto) -> Dictionary:
	var lado := Config.ANCHO
	var alturas := mapa.alturas.duplicate()
	var pasos := PackedFloat32Array()
	pasos.resize(lado * lado)
	pasos.fill(-1.0)
	var origen := PackedInt32Array()
	origen.resize(lado * lado)
	var inicio := _celda(yo.pos)
	pasos[inicio] = 0.0
	alturas[inicio] = floori(yo.pos.y + 0.1)   # puede estar bajo un techo
	var cola: Array[int] = [inicio]
	# Alrededor de una mina armada no se pasa.
	var minado := {}
	for m: Vector3i in mapa.minas:
		if mapa.minas[m].armada:
			for dx in [-1, 0, 1]:
				for dz in [-1, 0, 1]:
					minado[m.x + dx + (m.z + dz) * lado] = true
	var k := 0
	while k < cola.size():
		var c := cola[k]
		k += 1
		var cx := c % lado
		var cz := c / lado
		for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1),
				Vector2i(1, 1), Vector2i(1, -1), Vector2i(-1, 1), Vector2i(-1, -1)]:
			var x: int = cx + d.x
			var z: int = cz + d.y
			if x < 0 or z < 0 or x >= lado or z >= lado or pasos[x + z * lado] >= 0.0:
				continue
			var v := x + z * lado
			var h := alturas[v]
			if minado.has(v) or h < 1 or h - alturas[c] > 1 or alturas[c] - h > Config.CAIDA_SIN_DANO \
					or (mapa.nivel_agua > 0 and mapa.inundada(x, z)):
				continue
			# En diagonal no se puede rozar una esquina más alta.
			if d.x != 0 and d.y != 0 and (alturas[x + cz * lado] > alturas[c]
					or alturas[cx + z * lado] > alturas[c]):
				continue
			pasos[v] = pasos[c] + (1.414 if d.x != 0 and d.y != 0 else 1.0)
			origen[v] = c
			cola.append(v)
	return {"pasos": pasos, "origen": origen, "orden": cola, "alturas": alturas, "inicio": inicio}


## Camino hasta el primer lugar a tiro del rival; si no hay, hasta lo más cerca.
func _trazar_ruta(mapa: Mapa, yo: Insecto) -> Array[Vector3]:
	var r := _explorar(mapa, yo)
	var lado := Config.ANCHO
	var meta := -1
	var cerca := INF
	if _subiendo:
		# El lugar alto más cercano; si no hay, el más alto al que llegue.
		var seguro := ceili(mapa.superficie()) + 2
		for c: int in r.orden:
			if meta < 0 or r.alturas[c] > r.alturas[meta]:
				meta = c
			if r.alturas[c] >= seguro:
				break
	for c: int in ([] if _subiendo else r.orden):
		var d := Vector2(c % lado + 0.5 - rival.pos.x, c / lado + 0.5 - rival.pos.z).length()
		if d <= (1.0 if _a_golpear else 10.0):   # para pegar, hasta quedar al lado
			meta = c
			break
		if d < cerca:
			cerca = d
			meta = c
	var camino: Array[Vector3] = []
	while meta >= 0 and meta != r.inicio:
		camino.append(Vector3(meta % lado + 0.5, r.alturas[meta], meta / lado + 0.5))
		meta = r.origen[meta]
	camino.reverse()
	return camino


# ¿Se ve a `blanco` desde ese lugar, a tiro de metralleta?
func _a_la_vista(desde: Vector3, yo: Insecto, mapa: Mapa, insectos: Array, blanco: Insecto) -> bool:
	if desde.distance_to(blanco.pos) > ALCANCE_METRALLETA:
		return false
	var origen := desde + Vector3.UP * Armas.BOCA
	return Armas.trazar(mapa, insectos, yo, origen, blanco.caja().get_center() - origen).insecto == blanco


# Las armas de cerca que sirven desde donde está.
func _armas_cortas(yo: Insecto, insectos: Array, blanco: Insecto) -> Array:
	var distancia := yo.pos.distance_to(blanco.pos)
	var opciones := []
	if _puede(Armas.Arma.METRALLETA):
		opciones.append("metralleta")
	if _puede(Armas.Arma.ESPINA):
		opciones.append("espina")
	if _puede(Armas.Arma.ESCOPETA) and distancia <= Config.ESCOPETA_ALCANCE - 0.5:
		opciones.append("escopeta")
	if _puede(Armas.Arma.LANZALLAMAS) and distancia <= Config.LLAMA_ALCANCE - 0.5:
		# No si hay un compañero en la misma dirección.
		var hacia := blanco.pos - yo.pos
		if not insectos.any(func(i: Insecto) -> bool:
				return i.vivo and i != yo and i.equipo == yo.equipo and yo.pos.distance_to(i.pos) <= Config.LLAMA_ALCANCE \
					and hacia.angle_to(i.pos - yo.pos) < Config.LLAMA_APERTURA + 0.2):
			opciones.append("llamas")
	return opciones


func _tiro_corto(yo: Insecto, insectos: Array) -> Dictionary:
	var opciones := _armas_cortas(yo, insectos, rival)
	return {opciones[azar.randi_range(0, opciones.size() - 1)]: true}


# El rival al que conviene pegarle sin arma, o null.
func _a_mano(yo: Insecto, mapa: Mapa, insectos: Array) -> Insecto:
	for i: Insecto in insectos:
		if not i.vivo or i.equipo == yo.equipo or not Armas.alcanza(yo, i):
			continue
		if al_borde(yo, i, mapa) or i.vida <= Config.ATAQUE_DANO[yo.tipo] or sin_distancia() or azar.randf() < 0.5:
			return i
	return null


## ¿Un empujón desde `yo` mandaría a `i` al agua o fuera de la isla?
func al_borde(yo: Insecto, i: Insecto, mapa: Mapa) -> bool:
	var lejos := Vector2(i.pos.x - yo.pos.x, i.pos.z - yo.pos.z).normalized()
	return [2.0, 3.0, 4.0, 5.0].any(func(d: float) -> bool:
		var x := floori(i.pos.x + lejos.x * d)
		var z := floori(i.pos.z + lejos.y * d)
		return mapa.altura(x, z) == 0 or mapa.inundada(x, z))


## Un rival a la vista para la espina (tiro recto y largo): el más débil de los que se ven, o null.
func blanco_espina(yo: Insecto, mapa: Mapa, insectos: Array) -> Insecto:
	if not _puede(Armas.Arma.ESPINA):
		return null
	var origen := yo.pos + Vector3.UP * Armas.BOCA
	var mejor: Insecto = null
	for i: Insecto in insectos:
		if not i.vivo or i.equipo == yo.equipo or yo.pos.distance_to(i.pos) > Config.ESPINA_ALCANCE - 1.0:
			continue
		if Armas.trazar(mapa, insectos, yo, origen, i.caja().get_center() - origen, Config.ESPINA_ALCANCE).insecto != i:
			continue
		if mejor == null or i.vida < mejor.vida:
			mejor = i
	return mejor


# Si puede usar un arma de cerca deja elegido al rival (en difícil, al más débil).
func _de_cerca(yo: Insecto, mapa: Mapa, insectos: Array) -> bool:
	var candidatos: Array = [rival]
	if nivel >= 2:
		candidatos = insectos.filter(func(i: Insecto) -> bool: return i.vivo and i.equipo != yo.equipo)
		candidatos.sort_custom(func(a: Insecto, b: Insecto) -> bool: return a.vida < b.vida)
	for i: Insecto in candidatos:
		if _a_la_vista(yo.pos, yo, mapa, insectos, i) and not _armas_cortas(yo, insectos, i).is_empty():
			rival = i
			return true
	return false


func _apuntar(tiro: Dictionary) -> void:
	_mejor = tiro
	paso = Paso.APUNTAR
	_reloj = PRESENTACION + APUNTE


# --- Habilidades de movimiento ---

## Busca cómo acercarse o quedar con línea de tiro usando su habilidad.
## Devuelve {} si no le conviene.
func planear_habilidad(yo: Insecto, mapa: Mapa, insectos: Array) -> Dictionary:
	match yo.tipo:
		Config.Tipo.SALTAMONTES: return _planear_salto(yo, mapa, insectos)
		Config.Tipo.LIBELULA: return _planear_vuelo(yo, mapa, insectos)
		Config.Tipo.HORMIGA: return _planear_excavacion(yo, mapa)
		Config.Tipo.TERMITA: return _planear_roer(yo, mapa)
		Config.Tipo.ABEJA: return _planear_rasante(yo, mapa, insectos)
		Config.Tipo.ARANA: return _planear_tela(yo, mapa, insectos)
		Config.Tipo.LUCIERNAGA: return _planear_destello(yo, mapa, insectos)
	return {}


# Termita: roe si hay bloques blandos entre ella y su rival (o madera, si le falta vida).
func _planear_roer(yo: Insecto, mapa: Mapa) -> Dictionary:
	if not yo.en_suelo:
		return {}
	var hacia := Vector2(rival.pos.x - yo.pos.x, rival.pos.z - yo.pos.z).normalized()
	var comidos := Nuevas.que_roeria(yo, mapa, hacia)
	if comidos.is_empty():
		return {}
	var madera := comidos.filter(func(c: Vector3i) -> bool: return mapa.tipo(c) == Mapa.MADERA).size()
	var cerca := absf(rival.pos.y - yo.pos.y) < 1.5 and yo.pos.distance_to(rival.pos) < 10.0
	if not cerca and (madera == 0 or yo.vida >= Config.vida_de(yo.tipo)):
		return {}
	return {"frente": hacia, "llega": yo.pos}


# Abeja: vuela recto hacia su rival si así queda más cerca y no termina en el agua.
func _planear_rasante(yo: Insecto, mapa: Mapa, insectos: Array) -> Dictionary:
	var hacia := Vector2(rival.pos.x - yo.pos.x, rival.pos.z - yo.pos.z).normalized()
	var c := _copia(yo)
	if not Nuevas.rasante(c, mapa, hacia):
		return {}
	for k in 400:
		c.avanzar(_TIC, mapa)
		if not c.vivo or (not Nuevas.moviendose(c) and c.en_suelo):
			break
	if not c.vivo or not c.en_suelo or c.al_agua:
		return {}
	if c.pos.distance_to(rival.pos) > yo.pos.distance_to(rival.pos) - 2.0 \
			and _valor_lugar(c.pos, yo, mapa, insectos) <= 0.0:
		return {}
	return {"frente": hacia, "llega": c.pos}


# Araña: si su rival está más arriba, trepa con la tela hacia él.
func _planear_tela(yo: Insecto, mapa: Mapa, insectos: Array) -> Dictionary:
	if rival.pos.y < yo.pos.y + 2.0:
		return {}
	var hacia := Vector2(rival.pos.x - yo.pos.x, rival.pos.z - yo.pos.z).normalized()
	for alza in [0.3, 0.6, 0.9, 0.15]:
		var c := _copia(yo)
		if not Nuevas.tela(c, mapa, hacia, alza):
			continue
		for k in 400:
			c.avanzar(_TIC, mapa)
			if not c.vivo or (not Nuevas.moviendose(c) and c.en_suelo):
				break
		if c.vivo and c.en_suelo and c.pos.y > yo.pos.y + 1.0 \
				and (c.pos.distance_to(rival.pos) < yo.pos.distance_to(rival.pos)
				or _valor_lugar(c.pos, yo, mapa, insectos) > 0.0):
			return {"frente": hacia, "alza": alza, "llega": c.pos}
	return {}


# Luciérnaga: destello si encandila a 2 o más rivales.
func _planear_destello(yo: Insecto, mapa: Mapa, insectos: Array) -> Dictionary:
	if Nuevas.a_encandilar(yo, mapa, insectos).size() < 2:
		return {}
	return {"llega": yo.pos}


func _copia(yo: Insecto) -> Insecto:
	var c := Insecto.new(yo.tipo, yo.equipo, yo.pos)
	c.vida = yo.vida
	c.en_suelo = true
	return c


# Qué tan bueno es quedar en `p`. Menos de 0: no sirve.
func _valor_lugar(p: Vector3, yo: Insecto, mapa: Mapa, insectos: Array) -> float:
	var distancia := p.distance_to(rival.pos)
	var ahora := yo.pos.distance_to(rival.pos)
	if distancia > 3.0 and _a_la_vista(p, yo, mapa, insectos, rival):
		return 100.0 - absf(distancia - 6.0)
	if distancia < ahora - 4.0 and distancia > 3.0:
		return ahora - distancia
	return -1.0


func _planear_salto(yo: Insecto, mapa: Mapa, insectos: Array) -> Dictionary:
	if not yo.en_suelo:
		return {}
	var recto := Vector2(rival.pos.x - yo.pos.x, rival.pos.z - yo.pos.z).normalized()
	var mejor := {}
	var valor := 0.0
	for desvio in [0.0, 0.5, -0.5, 1.0, -1.0, 1.7, -1.7, PI]:
		for fuerza in [1.0, 0.6, 0.3]:
			var direccion: Vector2 = recto.rotated(desvio) * fuerza
			var c := _copia(yo)
			c.usar_habilidad(mapa, recto, 0.0)
			for k in 240:
				c.avanzar(_TIC, mapa, direccion if c.gran_salto else Vector2.ZERO)
				if not c.vivo or (not c.gran_salto and c.en_suelo and Vector2(c.vel.x, c.vel.z).length() < 0.1):
					break
			if not c.vivo or c.gran_salto:
				continue
			var v := _valor_lugar(c.pos, yo, mapa, insectos)
			if v > valor:
				valor = v
				mejor = {"direccion": direccion, "llega": c.pos}
	return mejor


# Cómo se maneja en el aire para llegar a `destino`: primero sube, después avanza.
func _timon(c: Insecto, mapa: Mapa, destino: Vector3) -> Dictionary:
	var falta := Vector2(destino.x - c.pos.x, destino.z - c.pos.z)
	if falta.length() < 0.25:
		return {"direccion": Vector2.ZERO, "subir": 0.0}
	var techo := destino.y
	for k in range(0, 7):
		var p := Vector2(c.pos.x, c.pos.z) + falta.limit_length(k * 0.6)
		techo = maxf(techo, mapa.altura(floori(p.x), floori(p.y)))
	if c.pos.y < techo + 0.3:
		return {"direccion": falta.normalized() * 0.35, "subir": 1.0}
	return {"direccion": falta.limit_length(1.0), "subir": 0.0}


func _planear_vuelo(yo: Insecto, mapa: Mapa, insectos: Array) -> Dictionary:
	var lugares: Array = []
	for radio in [4.0, 6.0, 8.0]:
		for k in 8:
			var p: Vector3 = rival.pos + Vector3(radio, 0, 0).rotated(Vector3.UP, k * TAU / 8.0)
			var x := floori(p.x)
			var z := floori(p.z)
			var h := mapa.altura(x, z)
			if h < 1 or mapa.inundada(x, z):
				continue
			var lugar := Vector3(x + 0.5, h + 0.001, z + 0.5)
			if Vector2(lugar.x - yo.pos.x, lugar.z - yo.pos.z).length() > 9.0:
				continue
			var v := _valor_lugar(lugar, yo, mapa, insectos)
			if v > 0.0:
				lugares.append([v, lugar])
	lugares.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0])
	# Ensaya el vuelo completo: tiene que terminar vivo y en un lugar que sirva.
	for candidato in lugares.slice(0, 5):
		var c := _copia(yo)
		c.usar_habilidad(mapa, Vector2.UP, 0.0)
		for k in 420:
			var t: Dictionary = _timon(c, mapa, candidato[1]) if c.volando > 0.0 else {"direccion": Vector2.ZERO, "subir": 0.0}
			c.avanzar(_TIC, mapa, t.direccion, false, t.subir)
			if not c.vivo or (c.volando <= 0.0 and c.en_suelo and Vector2(c.vel.x, c.vel.z).length() < 0.1):
				break
		if c.vivo and c.en_suelo and _valor_lugar(c.pos, yo, mapa, insectos) > 0.0:
			return {"destino": candidato[1], "llega": c.pos}
	return {}


func _planear_excavacion(yo: Insecto, mapa: Mapa) -> Dictionary:
	if not yo.en_suelo:
		return {}
	var hacia := Vector2(rival.pos.x - yo.pos.x, rival.pos.z - yo.pos.z).normalized()
	var alza := -0.8 if rival.pos.y < yo.pos.y - 1.5 else 0.0
	var c := _copia(yo)
	if not c.usar_habilidad(mapa, hacia, alza) or _pica_tnt_a_la_vista(mapa, c.tunel):
		return {}
	var final: Vector3 = c.tunel[-1].destino
	if final.distance_to(rival.pos) > yo.pos.distance_to(rival.pos) - 1.5:
		return {}
	# Al salir tiene que haber suelo, no agua.
	for y in range(floori(final.y) - 1, -1, -1):
		if mapa.solido(Vector3i(floori(final.x), y, floori(final.z))):
			return {"frente": hacia, "alza": alza, "llega": final}
	return {}


# La TNT escondida no la conoce; la que se ve, no la pica.
static func _pica_tnt_a_la_vista(mapa: Mapa, tunel: Array) -> bool:
	return tunel.any(func(tramo: Dictionary) -> bool:
		return tramo.romper.any(func(p: Vector3i) -> bool: return mapa.tipo(p) == Mapa.TNT and _se_ve(mapa, p)))


static func _se_ve(mapa: Mapa, p: Vector3i) -> bool:
	const LADOS := [Vector3i.UP, Vector3i.DOWN, Vector3i.LEFT, Vector3i.RIGHT, Vector3i.FORWARD, Vector3i.BACK]
	return LADOS.any(func(d: Vector3i) -> bool: return not mapa.solido(p + d))


func _usar_plan(delta: float, yo: Insecto, mapa: Mapa, insectos: Array, orden: Dictionary) -> void:
	if _reloj == 0.0:
		orden.habilidad = true
		var frente: Vector2 = _plan.get("frente", Vector2.UP)
		orden.giro_ya = atan2(-frente.x, -frente.y) if _plan.has("frente") else orden.giro
		orden.inclinacion_ya = _plan.get("alza", 0.0)
	_reloj += delta
	if _plan.has("direccion"):
		orden.direccion = _plan.direccion
	elif _plan.has("destino"):
		var t := _timon(yo, mapa, _plan.destino)
		orden.direccion = t.direccion
		orden.subir = t.subir
	# Cuando termina de moverse, busca el tiro.
	if _reloj > 0.5 and yo.en_suelo and yo.volando <= 0.0 and not yo.gran_salto and yo.tunel.is_empty() \
			and not Nuevas.moviendose(yo) \
			or _reloj > 6.0:
		orden.erase("direccion")
		orden.erase("subir")
		_empezar_a_buscar(yo, insectos)


# --- Bazuca ---

func _empezar_a_buscar(yo: Insecto, insectos: Array) -> void:
	paso = Paso.BUSCAR
	_prueba = 0
	_mejor = {"puntaje": 0.0}
	_blancos = []
	_con_granada = false
	if not _puede(Armas.Arma.BAZUCA) and not _lanzable():
		return
	# En difícil compara tiros contra los rivales más cercanos; si no, contra uno.
	var candidatos: Array = [rival]
	if nivel >= 2:
		candidatos = insectos.filter(func(i: Insecto) -> bool: return i.vivo and i.equipo != yo.equipo)
		candidatos.sort_custom(func(a: Insecto, b: Insecto) -> bool:
			return _plano(yo.pos, a.pos) < _plano(yo.pos, b.pos))
		candidatos = candidatos.slice(0, BLANCOS_DIFICIL)
	_blancos = candidatos.filter(func(i: Insecto) -> bool: return _plano(yo.pos, i.pos) <= ALCANCE_TIRO)
	var senuelo := senuelo_estructura(_mapa)
	if senuelo != null and _plano(yo.pos, senuelo.pos) <= ALCANCE_TIRO:
		_blancos.append(senuelo)
	_con_granada = not _puede(Armas.Arma.BAZUCA)


## Tiene algo que se lanza con curva y rebota: la granada o la piña (vuelan igual).
func _lanzable() -> bool:
	return _puede(Armas.Arma.GRANADA) or _puede(Armas.Arma.PINA)


## Un rival al que la hormiga kamikaze llega caminando derecho (null si no hay).
## Simula su caminata entera: sube escalones, cae por orillas y explota al topar.
func blanco_kamikaze(yo: Insecto, mapa: Mapa, insectos: Array) -> Insecto:
	if not _puede(Armas.Arma.KAMIKAZE):
		return null
	var mejor: Insecto = null
	for i: Insecto in insectos:
		if not i.vivo or i.equipo == yo.equipo or _plano(yo.pos, i.pos) > Config.KAMIKAZE_VEL * Config.KAMIKAZE_TIEMPO:
			continue
		var hacia := Vector3(i.pos.x - yo.pos.x, 0.0, i.pos.z - yo.pos.z).normalized()
		var hormiga := Armas.Kamikaze.new(yo.pos + hacia * 0.6 + Vector3.UP * 0.05, hacia, yo)
		var punto: Variant = null
		while not hormiga.terminado:
			punto = hormiga.avanzar(0.1, mapa, insectos)
		if punto == null or (punto as Vector3).distance_to(i.caja().get_center()) > 1.5:
			continue
		# Que no se lleve a un compañero de pasada.
		if insectos.any(func(c: Insecto) -> bool: return c.vivo and c.equipo == yo.equipo and c != yo \
				and (punto as Vector3).distance_to(c.pos) < Config.KAMIKAZE_ALCANCE_DANO):
			continue
		if mejor == null or i.vida < mejor.vida:
			mejor = i
	return mejor


## Un insecto de mentira en el centro de lo que queda de la estructura, para apuntarle como a uno
## más (null si no hay o ya cayó). No está en la lista de insectos: no recibe daño ni se cuenta.
func senuelo_estructura(mapa: Mapa) -> Insecto:
	var en_pie := estructura if mapa == null else estructura.filter(func(c: Vector3i) -> bool: return mapa.solido(c))
	if en_pie.is_empty():
		return null
	var centro := Vector3.ZERO
	for c: Vector3i in en_pie:
		centro += Vector3(c) + Vector3(0.5, 0.0, 0.5)
	centro /= en_pie.size()
	if _senuelo == null:
		_senuelo = Insecto.new(Config.Tipo.HORMIGA, -1, centro)
	_senuelo.pos = centro
	_senuelo.vivo = true
	return _senuelo


## Cuánto vale romper la estructura con una explosión en `centro`.
func valor_estructura(centro: Vector3, mapa: Mapa, crater: float, dano: int) -> float:
	if estructura.is_empty() or mapa == null:
		return 0.0
	var en_pie := 0
	var rotos := 0
	for c: Vector3i in estructura:
		if not mapa.solido(c):
			continue
		en_pie += 1
		if centro.distance_to(Vector3(c) + Vector3.ONE * 0.5) <= mapa.alcance_roto(mapa.tipo(c), crater, Config.balas_de(dano)):
			rotos += 1
	return rotos * VALOR_BLOQUE[nivel] + (VALOR_DERRIBO if rotos > 0 and rotos == en_pie else 0.0)


# Sin tiro, y con el rival a mano: le deja la TNT o la mina al lado (null si no puede).
func _celda_junto(yo: Insecto, mapa: Mapa, insectos: Array, arma: int) -> Variant:
	if not _puede(arma) or yo.pos.distance_to(rival.pos) > Config.TNT_PONER_ALCANCE + 1.5:
		return null
	var celda: Variant = Armas.lugar_tnt(mapa, insectos, Armas.boca(yo), rival.pos + Vector3.UP * 0.1 - Armas.boca(yo))
	if celda == null or mapa.minas.has(celda):
		return null
	var centro := Vector3(celda as Vector3i) + Vector3.ONE * 0.5
	return celda if centro.distance_to(rival.pos) < centro.distance_to(yo.pos) else null


## Cuánto conviene una explosión en `centro`: daño a rivales menos daño propio.
## Cuenta también la TNT a la vista que alcance.
static func valorar(centro: Vector3, yo: Insecto, insectos: Array, mapa: Mapa = null,
		origen := Vector3.ZERO) -> float:
	var total := _valor_estallido(centro, origen, yo, insectos, mapa,
		Config.BAZUCA_DANO, Config.BAZUCA_ALCANCE_DANO)
	if mapa != null:
		for p: Vector3i in mapa.tnts:
			var c := Vector3(p) + Vector3.ONE * 0.5
			if centro.distance_to(c) <= mapa.alcance_roto(Mapa.TNT, Config.BAZUCA_CRATER,
					Config.balas_de(Config.BAZUCA_DANO)) and _se_ve(mapa, p):
				total += _valor_estallido(c, c, yo, insectos, mapa, Config.TNT_DANO, Config.TNT_ALCANCE)
	return total


static func _valor_estallido(centro: Vector3, origen: Vector3, yo: Insecto, insectos: Array, mapa: Mapa,
		maximo: int, alcance: float) -> float:
	var total := 0.0
	for i: Insecto in insectos:
		if not i.vivo:
			continue
		var caja := i.caja()
		var fuerza := 1.0 - centro.distance_to(centro.clamp(caja.position, caja.end)) / alcance
		if fuerza > 0.0 and mapa != null:
			fuerza *= mapa.deja_pasar(origen, caja.get_center())
		if fuerza <= 0.0:
			continue
		var dano := maximo * fuerza * (0.5 if i.caparazon else 1.0)
		if i.equipo != yo.equipo:
			total += minf(dano, i.vida) + (30.0 if dano >= i.vida else 0.0)
		else:
			total -= dano * (2.0 if i == yo else 1.5)
	return total


# Simula un tiro de bazuca y se queda con el mejor.
func _probar_tiro(yo: Insecto, mapa: Mapa, insectos: Array) -> void:
	var blanco: Insecto = _blancos[_prueba / (ALZAS.size() * CARGAS)]
	var resto := _prueba % (ALZAS.size() * CARGAS)
	var alza: float = ALZAS[resto / CARGAS]
	var carga := (resto % CARGAS) / float(CARGAS - 1)
	var giro := Seguimiento.giro_hacia(blanco.pos - yo.pos)
	_prueba += 1
	var tiro := Armas.Proyectil.new(Armas.boca(yo),
		Seguimiento.frente(giro, alza) * Armas.velocidad_bazuca(carga), yo)
	var impacto: Variant = null
	while not tiro.terminado:
		impacto = tiro.avanzar(0.05, mapa, insectos)
	if impacto == null:
		return
	var puntaje := valorar(impacto, yo, insectos, mapa, tiro.previo) \
		+ valor_estructura(impacto, mapa, Config.BAZUCA_CRATER, Config.BAZUCA_DANO)
	if puntaje > _mejor.puntaje:
		_mejor = {"puntaje": puntaje, "alza": alza, "carga": carga, "giro": giro, "blanco": blanco}


func _decidir(yo: Insecto, mapa: Mapa, insectos: Array, orden: Dictionary) -> void:
	if _aereo.is_empty() and _puede(Armas.Arma.AEREO):
		_aereo = _planear_aereo(yo, mapa, insectos)
		# Se gasta una sola vez: cuando rinde más que el tiro, o a veces aunque no.
		if _aereo.valor >= AEREO_BUENO and (_aereo.valor > _mejor.get("puntaje", 0.0) or azar.randf() < 0.35):
			rival = _aereo.blanco
			_apuntar(_aereo)
			return
	if sin_distancia() and _ir_a_golpear(yo, mapa, insectos, orden):
		return
	if (_mejor.get("puntaje", 0.0) < TIRO_BUENO or azar.randf() < PRUEBA_GRANADA) and not _con_granada \
			and _lanzable() and not _blancos.is_empty() \
			and _transcurrido < Config.TURNO_SEGUNDOS - RESERVA:
		# La bazuca no rinde (o, a veces, para variar): prueba con la granada, que pasa por arriba y
		# rebota, y se queda con el mejor de los dos tiros.
		_con_granada = true
		_prueba = 0
		paso = Paso.BUSCAR
		return
	# La hormiga kamikaze: si caminando derecho llega a un rival y ningún tiro rinde lo que ella.
	if _mejor.get("puntaje", 0.0) < Config.KAMIKAZE_DANO * 0.7:
		var alcanzado := blanco_kamikaze(yo, mapa, insectos)
		if alcanzado != null:
			rival = alcanzado
			_apuntar({"kamikaze": Seguimiento.giro_hacia(alcanzado.pos - yo.pos)})
			return
	# La espina: si hay un rival a la vista y ningún cohete rinde lo que ella, un tiro recto.
	if _mejor.get("puntaje", 0.0) < Config.ESPINA_DANO * 0.8:
		var visto := blanco_espina(yo, mapa, insectos)
		if visto != null:
			rival = visto
			_apuntar({"espina": true})
			return
	if _mejor.get("puntaje", 0.0) < TIRO_BUENO and not _ya_camino:
		paso = Paso.CAMINAR
		_ya_camino = true
		_caminando = 0.0
		_revision = 0.0
		_desde = yo.pos
		_ruta.clear()
		return
	if _mejor.has("blanco"):
		rival = _mejor.blanco
		_apuntar(_mejor)
	elif _puede(Armas.Arma.METRALLETA) and yo.pos.distance_to(rival.pos) <= Config.METRALLETA_ALCANCE:
		# Ningún cohete sirve: con la metralleta va rompiendo lo que tape.
		_apuntar({"metralleta": true})
	elif _aereo.get("valor", 0.0) >= 10.0:
		rival = _aereo.blanco
		_apuntar(_aereo)
	else:
		var mina: Variant = _celda_junto(yo, mapa, insectos, Armas.Arma.MINA)
		var celda: Variant = _celda_junto(yo, mapa, insectos, Armas.Arma.TNT)
		if mina != null:
			orden.mina = mina
		elif celda != null:
			orden.tnt = celda
		else:
			orden.pasar = true
		paso = Paso.PENSAR
		_reloj = 99.0


# Sin armas a distancia: le pega si lo alcanza; si puede, le deja una mina o TNT al lado;
# si no, camina hasta pegarse (una vez por turno). Devuelve false si ya lo intentó y no llegó.
func _ir_a_golpear(yo: Insecto, mapa: Mapa, insectos: Array, orden: Dictionary) -> bool:
	if Armas.alcanza(yo, rival):
		_apuntar({"cuerpo": rival})
		return true
	for arma: int in [Armas.Arma.MINA, Armas.Arma.TNT]:
		var celda: Variant = _celda_junto(yo, mapa, insectos, arma)
		if celda != null:
			orden["mina" if arma == Armas.Arma.MINA else "tnt"] = celda
			paso = Paso.PENSAR
			_reloj = 99.0
			return true
	if _a_golpear or not yo.en_suelo:
		return false
	_a_golpear = true
	_ya_camino = true
	paso = Paso.CAMINAR
	_caminando = 0.0
	_revision = 0.0
	_desde = yo.pos
	_ruta.clear()
	return true


# Prueba una línea de bombas sobre cada rival, en cuatro direcciones.
func _planear_aereo(yo: Insecto, mapa: Mapa, insectos: Array) -> Dictionary:
	var mejor := {"valor": 0.0}
	var blancos := insectos.duplicate()
	var senuelo := senuelo_estructura(mapa)
	if senuelo != null:
		blancos.append(senuelo)
	for i: Insecto in blancos:
		if not i.vivo or i.equipo == yo.equipo:
			continue
		for k in 4:
			var rumbo := Vector2.RIGHT.rotated(k * PI / 4.0)
			var d := Vector3(rumbo.x, 0, rumbo.y)
			var valor := 0.0
			for n in Config.AEREO_BOMBAS:
				var punto := Armas.blanco_aereo(mapa, i.pos, d, n) + Vector3.UP * 0.2
				valor += _valor_estallido(punto, punto, yo, insectos, mapa,
					Config.AEREO_DANO, Config.AEREO_ALCANCE_DANO) \
					+ valor_estructura(punto, mapa, Config.AEREO_CRATER, Config.AEREO_DANO)
			if valor > mejor.valor:
				mejor = {"valor": valor, "aereo": i.pos, "rumbo": rumbo, "blanco": i}
	return mejor


# Simula un lanzamiento de granada, con sus rebotes, y se queda con el mejor.
func _probar_granada(yo: Insecto, mapa: Mapa, insectos: Array) -> void:
	var blanco: Insecto = _blancos[_prueba / (ALZAS.size() * CARGAS_GRANADA)]
	var resto := _prueba % (ALZAS.size() * CARGAS_GRANADA)
	var alza: float = ALZAS[resto / CARGAS_GRANADA]
	var carga := (resto % CARGAS_GRANADA) / float(CARGAS_GRANADA - 1)
	var giro := Seguimiento.giro_hacia(blanco.pos - yo.pos)
	_prueba += 1
	var tiro := Armas.Granada.new(Armas.boca(yo), Seguimiento.frente(giro, alza) * Armas.velocidad_granada(carga), yo)
	var punto: Variant = null
	while not tiro.terminado:
		punto = tiro.avanzar(1.0 / 30.0, mapa)
	if punto == null:
		return
	var puntaje := 0.9 * (_valor_estallido(punto, punto, yo, insectos, mapa,
		Config.GRANADA_DANO, Config.GRANADA_ALCANCE_DANO)
		+ valor_estructura(punto, mapa, Config.GRANADA_CRATER, Config.GRANADA_DANO))
	if puntaje > _mejor.puntaje:
		_mejor = {"puntaje": puntaje, "alza": alza, "carga": carga, "giro": giro, "blanco": blanco, "granada": true}


# --- Caminar ---

func _caminar(delta: float, yo: Insecto, mapa: Mapa, insectos: Array, orden: Dictionary) -> void:
	if _caminando == 0.0:
		_ruta = _trazar_ruta(mapa, yo)
	_caminando += delta
	_revision += delta
	var atascado := false
	if _revision >= 1.0:
		atascado = yo.pos.distance_to(_desde) < 0.4
		_desde = yo.pos
		_revision = 0.0
	while not _ruta.is_empty() and _plano(yo.pos, _ruta[0]) < 0.45:
		_ruta.pop_front()
	var maxima := clampf(Config.TURNO_SEGUNDOS - 9.0, 3.0, 20.0)
	if _a_golpear:
		# Para pegar no basta con verlo: sigue hasta alcanzarlo, mientras quede turno.
		maxima = Config.TURNO_SEGUNDOS - RESERVA - _transcurrido + _caminando
	var listo := _caminando >= maxima or atascado or _ruta.is_empty() \
		or (_a_golpear and yo.en_suelo and Armas.alcanza(yo, rival)) \
		or (not _subiendo and not _a_golpear and _caminando > 1.0 and yo.en_suelo \
			and _a_la_vista(yo.pos, yo, mapa, insectos, rival))
	if listo:
		if yo.en_suelo:
			_subiendo = false
			if _a_golpear and Armas.alcanza(yo, rival):
				_apuntar({"cuerpo": rival})
			else:
				_empezar_a_buscar(yo, insectos)
		return
	var direccion := Vector2(_ruta[0].x - yo.pos.x, _ruta[0].z - yo.pos.z).normalized()
	orden.direccion = direccion
	orden.giro = atan2(-direccion.x, -direccion.y)
	var frente := yo.pos + Vector3(direccion.x, 0, direccion.y) * 0.6
	if yo.en_suelo and mapa.solido(Vector3i(floori(frente.x), floori(yo.pos.y + 0.1), floori(frente.z))):
		orden.saltar = true


## Hacia dónde dar el paso sin caer al agua ni hacerse daño. Vector2.ZERO: a ningún lado.
func camino_seguro(mapa: Mapa, yo: Insecto, destino: Vector3) -> Vector2:
	var recto := Vector2(destino.x - yo.pos.x, destino.z - yo.pos.z)
	if recto.length() < 2.0:
		return Vector2.ZERO
	recto = recto.normalized()
	for desvio in [0.0, 0.7, -0.7, 1.4, -1.4]:
		var d: Vector2 = recto.rotated(desvio)
		if _se_puede_pisar(mapa, yo.pos, d, 0.7) and _se_puede_pisar(mapa, yo.pos, d, 1.3):
			return d
	return Vector2.ZERO


func _se_puede_pisar(mapa: Mapa, pos: Vector3, d: Vector2, cuanto: float) -> bool:
	var x := floori(pos.x + d.x * cuanto)
	var z := floori(pos.z + d.y * cuanto)
	var y := floori(pos.y + 0.1)
	# Un muro de 2 o más no se puede subir.
	if mapa.solido(Vector3i(x, y, z)) and mapa.solido(Vector3i(x, y + 1, z)):
		return false
	# Tiene que haber suelo sin caer más de 3 bloques.
	for baja in range(0, Config.CAIDA_SIN_DANO + 2):
		if mapa.solido(Vector3i(x, y - baja, z)):
			return not mapa.hay_agua(Vector3(x + 0.5, y - baja + 1.001, z + 0.5))
	return false


func _disparar(yo: Insecto, orden: Dictionary) -> void:
	if _mejor.has("cuerpo"):
		if Armas.alcanza(yo, rival) and _puede(Armas.Arma.RAMAZO) and al_borde(yo, rival, _mapa):
			orden.ramazo = rival   # empuja mucho más que el golpe: al agua
		elif Armas.alcanza(yo, rival):
			orden.cuerpo = rival
		else:
			orden.pasar = true
		return
	if _mejor.has("aereo"):
		var corrido: Vector3 = Vector3(azar.randfn(), 0.0, azar.randfn()) * Config.BOT_ERROR_METRALLETA[nivel] * 3.0
		orden.aereo = _mejor.aereo + corrido
		orden.rumbo = _mejor.rumbo
		return
	if _mejor.has("escopeta"):
		var falla := Vector3(azar.randfn(), azar.randfn() * 0.6, azar.randfn())
		orden.escopeta = rival.caja().get_center() + falla * Config.BOT_ERROR_METRALLETA[nivel]
		return
	if _mejor.has("llamas"):
		orden.llamas = rival.caja().get_center()
		return
	if _mejor.has("kamikaze"):
		orden.kamikaze = _mejor.kamikaze
		return
	if _mejor.has("espina"):
		# De lejos se nota más el pulso: el error crece con la distancia.
		var lejos: float = clampf(yo.pos.distance_to(rival.pos) / 12.0, 0.5, 2.5)
		var desvio: Vector3 = Vector3(azar.randfn(), azar.randfn() * 0.5, azar.randfn()) * Config.BOT_ERROR_METRALLETA[nivel] * 0.5 * lejos
		orden.espina = rival.caja().get_center() + desvio
		return
	if _mejor.has("metralleta"):
		var error := Vector3(azar.randfn(), azar.randfn() * 0.6, azar.randfn())
		orden.metralleta = rival.caja().get_center() + error * Config.BOT_ERROR_METRALLETA[nivel]
		return
	var desvio: float = Config.BOT_ERROR_ANGULO[nivel]
	var giro: float = _mejor.giro + azar.randfn(0.0, desvio)
	var alza: float = _mejor.alza + azar.randfn(0.0, desvio * 0.5)
	var carga := clampf(_mejor.carga + azar.randfn(0.0, Config.BOT_ERROR_CARGA[nivel]), 0.0, 1.0)
	orden.giro = giro
	if _mejor.has("granada"):
		var lanzar := Seguimiento.frente(giro, alza) * Armas.velocidad_granada(carga)
		# La piña vuela igual y además siembra: a veces (o si ya no hay granadas) va ella.
		if _puede(Armas.Arma.PINA) and (not _puede(Armas.Arma.GRANADA) or azar.randf() < PRUEBA_PINA):
			orden.pina = lanzar
		else:
			orden.granada = lanzar
	else:
		orden.bazuca = Seguimiento.frente(giro, alza) * Armas.velocidad_bazuca(carga)
