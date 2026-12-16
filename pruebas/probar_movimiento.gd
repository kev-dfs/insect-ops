extends SceneTree
## Pruebas de cómo se mueven los insectos: caminar, correr (Shift) con su aliento, saltar, el salto
## largo corriendo, el vuelo de la libélula (Espacio sube, Shift baja) y el gran salto del saltamontes.
## Imprime las medidas para poder revisarlas.

const Config = preload("res://scripts/config.gd")
const Mapa = preload("res://scripts/mapa.gd")
const Insecto = preload("res://scripts/insecto.gd")
const Partida = preload("res://scripts/partida.gd")
const InsectoVista = preload("res://scripts/insecto_vista.gd")
const FichaTurno = preload("res://scripts/ficha_turno.gd")

const PASO := 1.0 / 60.0

var fallas := 0


func _initialize() -> void:
	_correr()


func revisar(condicion: bool, que: String) -> void:
	print(("  ok    " if condicion else "  FALLA ") + que)
	if not condicion:
		fallas += 1


func _correr() -> void:
	_caminar_y_correr()
	_saltos()
	_vuelo()
	_aliento_por_turno()
	_aliento_a_la_vista()
	_escalones()
	print("RESULTADO: ", "TODO BIEN" if fallas == 0 else "%d FALLAS" % fallas)
	quit(1 if fallas > 0 else 0)


func _llano(largo := 60) -> Mapa:
	var m := Mapa.new()
	for x in range(1, largo):
		for z in range(1, 12):
			m.poner(Vector3i(x, 0, z), Mapa.PIEDRA)
	return m


func _en(m: Mapa, tipo := Config.Tipo.HORMIGA, x := 3.5) -> Insecto:
	var i := Insecto.new(tipo, 0, Vector3(x, 1.001, 6.5))
	i.en_suelo = true
	i.avanzar(PASO, m)
	return i


func _segundos(i: Insecto, m: Mapa, segundos: float, direccion := Vector2.RIGHT, correr := false) -> void:
	for k in int(segundos / PASO):
		i.avanzar(PASO, m, direccion, false, 0.0, correr)


func _caminar_y_correr() -> void:
	print("Caminar y correr")
	var m := _llano()
	var i := _en(m)
	_segundos(i, m, 1.0)
	var caminando := i.pos.x - 3.5
	revisar(absf(caminando - Config.VEL_CAMINAR) < 0.1, "camina %.2f bloques por segundo" % caminando)
	i = _en(m)
	_segundos(i, m, 1.0, Vector2.RIGHT, true)
	var corriendo := i.pos.x - 3.5
	revisar(absf(corriendo - Config.VEL_CAMINAR * Config.CORRER) < 0.15, "con Shift corre %.2f bloques por segundo" % corriendo)
	revisar(absf(i.aliento - (Config.ALIENTO - 1.0)) < 0.05, "y gasta aliento (le quedan %.2f s)" % i.aliento)
	_segundos(i, m, 3.0, Vector2.RIGHT, true)
	var antes := i.pos.x
	_segundos(i, m, 1.0, Vector2.RIGHT, true)
	revisar(i.aliento == 0.0 and absf(i.pos.x - antes - Config.VEL_CAMINAR) < 0.1, "sin aliento vuelve a caminar")
	i = _en(m)
	_segundos(i, m, 1.0, Vector2.ZERO, true)
	revisar(i.aliento == Config.ALIENTO, "quieto con Shift no gasta aliento")
	var largo := Config.ALIENTO * Config.VEL_CAMINAR * Config.CORRER + (40.0 - Config.ALIENTO) * Config.VEL_CAMINAR
	print("        en un turno de 40 s alcanza a recorrer unos %.0f bloques (sin Shift: %.0f)" % [largo, 40.0 * Config.VEL_CAMINAR])


# Salta y mide lo más alto y lo más lejos que llega antes de volver al suelo.
func _salto(m: Mapa, i: Insecto, correr: bool) -> Vector2:
	var desde := i.pos
	var alto := 0.0
	i.avanzar(PASO, m, Vector2.RIGHT, true, 0.0, correr)
	for k in 240:
		i.avanzar(PASO, m, Vector2.RIGHT, false, 0.0, correr)
		alto = maxf(alto, i.pos.y - desde.y)
		if i.en_suelo:
			break
	return Vector2(i.pos.x - desde.x, alto)


func _saltos() -> void:
	print("Saltos")
	var m := _llano()
	var normal := _salto(m, _en(m), false)
	revisar(normal.y > 1.0 and normal.y < 2.0, "el salto sube %.2f bloques (alcanza para 1, no para 2)" % normal.y)
	var largo := _salto(m, _en(m), true)
	revisar(largo.x > normal.x * 1.6, "saltar corriendo llega más lejos: %.1f bloques (sin correr %.1f)" % [largo.x, normal.x])
	# Subir un escalón de 1 bloque saltando sí; de 2 no.
	for alto in [1, 2]:
		var e := _llano()
		for y in range(1, alto + 1):
			for z in range(1, 12):
				e.poner(Vector3i(6, y, z), Mapa.PIEDRA)
		var i := _en(e)
		for k in 120:
			i.avanzar(PASO, e, Vector2.RIGHT, k % 30 == 0)
		revisar((i.pos.x > 6.0) == (alto == 1), "escalón de %d: %s" % [alto, "lo sube" if i.pos.x > 6.0 else "no lo sube"])
	# El gran salto del saltamontes.
	var s := _en(m, Config.Tipo.SALTAMONTES)
	s.usar_habilidad(m, Vector2.RIGHT, 0.0)
	var desde := s.pos
	var alto := 0.0
	for k in 400:
		s.avanzar(PASO, m, Vector2.RIGHT)
		alto = maxf(alto, s.pos.y - desde.y)
		if s.en_suelo and k > 5:
			break
	revisar(alto > 5.5 and s.pos.x - desde.x > 7.0, "gran salto: sube %.1f y avanza %.1f bloques" % [alto, s.pos.x - desde.x])


func _vuelo() -> void:
	print("Vuelo de la libélula")
	var m := _llano()
	var l := _en(m, Config.Tipo.LIBELULA)
	l.usar_habilidad(m, Vector2.RIGHT, 0.0)
	for k in 60:
		l.avanzar(PASO, m, Vector2.ZERO, false, 1.0)    # Espacio: sube
	var arriba := l.pos.y
	for k in 30:
		l.avanzar(PASO, m, Vector2.ZERO, false, -1.0)   # Shift: baja
	revisar(arriba > 4.0 and l.pos.y < arriba - 1.5, "Espacio sube (a %.1f) y Shift baja (a %.1f)" % [arriba, l.pos.y])
	l = _en(m, Config.Tipo.LIBELULA)
	l.usar_habilidad(m, Vector2.RIGHT, 0.0)
	var desde := l.pos.x
	for k in int(Config.VUELO_SEGUNDOS / PASO):
		l.avanzar(PASO, m, Vector2.RIGHT, false, 0.0)
	revisar(absf(l.pos.x - desde - Config.VUELO_VEL * Config.VUELO_SEGUNDOS) < 1.5,
		"vuela %.1f bloques en %.0f s" % [l.pos.x - desde, Config.VUELO_SEGUNDOS])


func _escalones() -> void:
	print("Escalones")
	var m := _llano()
	for x in range(6, 12):
		for z in range(1, 12):
			m.poner(Vector3i(x, 1, z), Mapa.PIEDRA)   # una terraza un bloque más alta
	var i := _en(m)
	_segundos(i, m, 3.0)
	revisar(i.pos.y > 1.9 and i.pos.x > 7.0 and i.vivo, "un escalón de un bloque se sube caminando, sin saltar")
	m = _llano()
	for z in range(1, 12):
		m.poner(Vector3i(6, 1, z), Mapa.PIEDRA)
		m.poner(Vector3i(6, 2, z), Mapa.PIEDRA)
	i = _en(m)
	_segundos(i, m, 3.0)
	revisar(i.pos.x < 6.0 and i.pos.y < 1.5, "una pared de dos bloques sigue pidiendo salto")
	m = _llano()
	for x in range(6, 12):
		m.poner(Vector3i(x, 1, 6), Mapa.PIEDRA)
	for x in range(3, 8):
		m.poner(Vector3i(x, 2, 6), Mapa.PIEDRA)   # techo bajo: arriba del escalón no cabe
	i = _en(m)
	_segundos(i, m, 2.0)
	revisar(i.pos.y < 1.5, "sin espacio arriba no sube")


func _aliento_a_la_vista() -> void:
	print("El aliento se ve siempre")
	var i := Insecto.new(Config.Tipo.HORMIGA, 0, Vector3(5, 2, 5))
	var v := InsectoVista.new(i)
	revisar(v._pixeles_aliento() > 0, "con el aliento lleno, la barra sobre el insecto igual se ve")
	var ficha := FichaTurno.new()
	ficha.mostrar(i, "disponible", false)
	revisar(ficha._aliento.value == Config.ALIENTO and ficha.aliento.text.begins_with("aliento"), "la ficha de abajo muestra el aliento")
	i.aliento = 1.0
	ficha.mostrar(i, "disponible", false)
	revisar(ficha._aliento.value == 1.0 and ficha.aliento.text == "aliento 1.0 s", "y baja al correr")
	v.free()
	ficha.free()


func _aliento_por_turno() -> void:
	print("Aliento por turno")
	var a := Insecto.new(Config.Tipo.HORMIGA, 0, Vector3.ZERO)
	var b := Insecto.new(Config.Tipo.HORMIGA, 1, Vector3.ZERO)
	var p := Partida.new([a, b])
	p.empezar(0)
	a.aliento = 0.0
	p._tomar(1)
	p._tomar(0)
	revisar(a.aliento == Config.ALIENTO, "cada turno parte con el aliento lleno")
