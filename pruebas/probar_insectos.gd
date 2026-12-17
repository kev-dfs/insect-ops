extends SceneTree
## Pruebas de movimiento, caídas, agua, posiciones de partida y cámara.

const Config = preload("res://scripts/config.gd")
const Mapa = preload("res://scripts/mapa.gd")
const Insecto = preload("res://scripts/insecto.gd")
const Seguimiento = preload("res://scripts/camara_seguimiento.gd")

const PASO := 1.0 / 60.0
var fallas := 0


func _init() -> void:
	_movimiento()
	_caidas()
	_partida()
	_camara()
	print("RESULTADO: ", "TODO BIEN" if fallas == 0 else "%d FALLAS" % fallas)
	quit(1 if fallas > 0 else 0)


func revisar(condicion: bool, que: String) -> void:
	print(("  ok    " if condicion else "  FALLA ") + que)
	if not condicion:
		fallas += 1


# Suelo plano de 1 bloque de alto (se camina a la altura 1).
func _llano() -> Mapa:
	var m := Mapa.new()
	for x in range(4, 28):
		for z in range(4, 28):
			m.poner(Vector3i(x, 0, z), Mapa.PIEDRA)
	return m


func _correr(i: Insecto, m: Mapa, segundos: float, dir := Vector2.ZERO, saltar := false) -> void:
	for k in int(segundos / PASO):
		i.avanzar(PASO, m, dir, saltar and k == 0)


func _nuevo(tipo: int = Config.Tipo.HORMIGA, pos := Vector3(10.5, 1.001, 10.5)) -> Insecto:
	return Insecto.new(tipo, 0, pos)


func _movimiento() -> void:
	print("Movimiento")
	var m := _llano()
	var i := _nuevo()
	_correr(i, m, 1.0, Vector2.RIGHT)
	revisar(absf(i.pos.x - (10.5 + Config.VEL_CAMINAR)) < 0.1 and i.en_suelo, "camina 2 bloques por segundo (llegó a %.2f)" % i.pos.x)
	for z in range(4, 28):
		m.poner(Vector3i(16, 1, z), Mapa.TIERRA)
		m.poner(Vector3i(16, 2, z), Mapa.TIERRA)
	_correr(i, m, 3.0, Vector2.RIGHT)
	revisar(i.pos.x < 15.75 and i.pos.y < 1.05, "una pared de 2 lo detiene si no salta")
	for z in range(4, 28):
		m.poner(Vector3i(16, 2, z), Mapa.AIRE)
	_correr(i, m, 0.7, Vector2.RIGHT)
	revisar(i.pos.y > 1.9 and i.pos.x > 16.0, "un escalón de 1 lo sube caminando (quedó en y=%.2f)" % i.pos.y)
	i = _nuevo()
	for z in range(4, 28):
		m.poner(Vector3i(13, 1, z), Mapa.TIERRA)
		m.poner(Vector3i(13, 2, z), Mapa.TIERRA)
	_correr(i, m, 2.5, Vector2.RIGHT, true)
	revisar(i.pos.x < 12.75, "no sube un muro de 2 bloques")
	i = _nuevo(Config.Tipo.HORMIGA, Vector3(10.5, 12.0, 10.5))
	i.vel.y = -200.0
	_correr(i, _llano(), 2.0)
	revisar(i.pos.y >= 1.0 and i.en_suelo, "cayendo muy rápido no atraviesa el suelo")


func _caidas() -> void:
	print("Caídas y agua")
	for caso in [[3, 0], [4, 10], [5, 20], [8, 50]]:
		var i := _nuevo(Config.Tipo.HORMIGA, Vector3(10.5, 1.001 + caso[0], 10.5))
		_correr(i, _llano(), 2.0)
		revisar(i.vida == 100 - caso[1], "caída de %d bloques quita %d" % [caso[0], caso[1]])
	var l := _nuevo(Config.Tipo.LIBELULA, Vector3(10.5, 9.0, 10.5))
	_correr(l, _llano(), 2.0)
	revisar(l.vida == 80, "la libélula no se daña al caer")
	var s := _nuevo()
	_correr(s, _llano(), 1.0, Vector2.ZERO, true)
	revisar(s.vida == 100 and s.en_suelo, "saltar en el lugar no daña")
	var m := _llano()
	var i := _nuevo()
	_correr(i, m, 0.2)
	m.explotar(Vector3(10.5, 0.5, 10.5))
	_correr(i, m, 1.5)
	revisar(not i.vivo and i.al_agua, "si se destruye el piso cae al agua y queda fuera")
	i = _nuevo(Config.Tipo.ESCARABAJO, Vector3(27.5, 1.001, 10.5))
	_correr(i, _llano(), 3.0, Vector2.RIGHT)
	revisar(not i.vivo and i.al_agua and i.vida == 0, "si camina fuera de la isla cae al agua")


func _partida() -> void:
	print("Lugares de partida (30 mapas)")
	var bien := true
	var minima := 99.0
	var parejas_bien := true
	for semilla in 30:
		var m := Mapa.new()
		m.generar(semilla)
		var azar := RandomNumberGenerator.new()
		azar.seed = semilla
		var lugares := Insecto.posiciones_iniciales(m, 6, azar)
		bien = bien and lugares.size() == 6
		for a in lugares.size():
			var i := Insecto.new(Config.Tipo.HORMIGA, 0, lugares[a])
			_correr(i, m, 0.5)
			bien = bien and i.vivo and i.en_suelo and i.pos.distance_to(lugares[a]) < 0.1
		# Uno de cada 4 parte cerca de otro (la pareja); los demás, separados.
		var cerca := 0
		for a in lugares.size():
			for b in range(a + 1, lugares.size()):
				var d := Vector2(lugares[a].x - lugares[b].x, lugares[a].z - lugares[b].z).length()
				if d < 5.0:
					cerca += 1
					parejas_bien = parejas_bien and d >= Insecto.PAREJA_CERCA.x - 0.01
				else:
					minima = minf(minima, d)
		parejas_bien = parejas_bien and cerca == Insecto.parejas(6)
	revisar(bien, "los 6 aparecen apoyados en suelo firme")
	revisar(parejas_bien, "con 6, una pareja parte cerca (entre 2,5 y 4,5 bloques) en todos los mapas")
	revisar(minima >= 5.0, "los demás quedan separados (lo más cerca: %.1f bloques)" % minima)


func _camara() -> void:
	print("Cámara")
	var m := _llano()
	var pies := Vector3(10.5, 1.001, 10.5)
	var toma := Seguimiento.calcular(m, pies, 0.0, -0.15)
	revisar(absf(toma.posicion.z - pies.z - Seguimiento.DISTANCIA) < 0.3, "sin obstáculos queda a 5 bloques detrás")
	for x in range(6, 16):
		for y in range(1, 8):
			m.poner(Vector3i(x, y, 12), Mapa.PIEDRA)
	toma = Seguimiento.calcular(m, pies, 0.0, -0.15)
	revisar(toma.posicion.z < 12.0 and not m.solido(Vector3i(toma.posicion.floor())), "con un muro detrás se acerca sin meterse")
	var hacia: Vector3 = pies + Vector3.UP * 0.4 - toma.posicion
	revisar(m.rayo(toma.posicion, hacia, hacia.length()).is_empty(), "y sigue viendo al insecto")
