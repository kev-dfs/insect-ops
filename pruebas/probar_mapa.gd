extends SceneTree
## Pruebas del mapa. Se corren con PROBAR.bat

const Config = preload("res://scripts/config.gd")
const Mapa = preload("res://scripts/mapa.gd")
const Insecto = preload("res://scripts/insecto.gd")
const MapaVista = preload("res://scripts/mapa_vista.gd")

var fallas := 0


func _init() -> void:
	_generacion()
	_explosion()
	_balas()
	_rayo()
	_dibujo()
	_tamanos()
	_por_inundar()
	print("RESULTADO: ", "TODO BIEN" if fallas == 0 else "%d FALLAS" % fallas)
	quit(1 if fallas > 0 else 0)


func revisar(condicion: bool, que: String) -> void:
	print(("  ok    " if condicion else "  FALLA ") + que)
	if not condicion:
		fallas += 1


# El aviso del agua dice justo lo que se va a inundar: ni más ni menos.
func _por_inundar() -> void:
	print("Lo que se inunda al subir el agua")
	var iguales := true
	var hubo := 0
	for semilla in [3, 8, 21, 40]:
		var m := Mapa.new()
		m.generar(semilla)
		for vez in 3:
			var aviso := m.por_inundar()
			var secas := PackedByteArray()
			secas.resize(Config.ANCHO * Config.ANCHO)
			for x in Config.ANCHO:
				for z in Config.ANCHO:
					secas[x + Config.ANCHO * z] = 1 if m.altura(x, z) > 0 and not m.inundada(x, z) else 0
			m.subir_agua()
			for x in Config.ANCHO:
				for z in Config.ANCHO:
					var k := x + Config.ANCHO * z
					var se_inundo := secas[k] == 1 and m.inundada(x, z)
					if se_inundo != (aviso[k] == 1):
						iguales = false
					hubo += aviso[k]
	revisar(iguales and hubo > 0, "lo marcado es justo lo que queda bajo el agua (%d columnas en 12 subidas)" % hubo)


func _bloque_de(t: int) -> Mapa:
	var m := Mapa.new()
	for x in range(8, 24):
		for y in range(0, 10):
			for z in range(8, 24):
				m.poner(Vector3i(x, y, z), t)
	return m


func _generacion() -> void:
	print("Generación (20 mapas)")
	var borde_libre := true
	var tamano := true
	var tres_tipos := true
	for semilla in 20:
		var m := Mapa.new()
		m.generar(semilla)
		var tierra_firme := 0
		for x in Config.ANCHO:
			for z in Config.ANCHO:
				if m.altura(x, z) > 0:
					tierra_firme += 1
				if (x == 0 or z == 0 or x == Config.ANCHO - 1 or z == Config.ANCHO - 1) and m.altura(x, z) > 0:
					borde_libre = false
		tamano = tamano and tierra_firme > 450
		for t in [Mapa.PASTO, Mapa.TIERRA, Mapa.PIEDRA]:
			tres_tipos = tres_tipos and m.bloques.count(t) > 0
	revisar(borde_libre, "hay agua en todo el borde")
	revisar(tamano, "la isla tiene al menos 450 columnas de suelo")
	revisar(tres_tipos, "hay pasto, tierra y piedra")
	var a := Mapa.new()
	var b := Mapa.new()
	a.generar(1)
	b.generar(2)
	revisar(a.bloques != b.bloques, "dos semillas dan mapas distintos")


func _explosion() -> void:
	print("Explosión")
	var m := _bloque_de(Mapa.TIERRA)   # en tierra el cráter es de 2
	var centro := Vector3(16.5, 5.5, 16.5)
	m.trozos_sucios.clear()
	var borrados := m.explotar(centro)
	revisar(borrados.size() == 33, "borra un hueco (%d bloques)" % borrados.size())
	revisar(not m.solido(Vector3i(18, 5, 16)), "borra un bloque justo a 2 de distancia")
	revisar(m.solido(Vector3i(19, 5, 16)), "no borra un bloque a 3 de distancia")
	revisar(not m.trozos_sucios.is_empty(), "marca qué redibujar")
	m.explotar(Vector3(12.5, 0.5, 12.5))
	revisar(not m.solido(Vector3i(12, 0, 12)), "también destruye la capa del fondo")


func _balas() -> void:
	print("Balas")
	for caso in [[Mapa.TIERRA, 3, "tierra"], [Mapa.PASTO, 3, "pasto"], [Mapa.PIEDRA, 5, "piedra"]]:
		var m := _bloque_de(caso[0])
		var p := Vector3i(10, 9, 10)
		for i in caso[1] - 1:
			m.golpear(p)
		var entero := m.solido(p)
		var rompe := m.golpear(p)
		revisar(entero and rompe and not m.solido(p), "%s se rompe justo con %d balas" % [caso[2], caso[1]])


func _rayo() -> void:
	print("Puntería")
	var m := Mapa.new()
	m.poner(Vector3i(10, 3, 10), Mapa.PIEDRA)
	var golpe := m.rayo(Vector3(10.5, 12.0, 10.5), Vector3.DOWN)
	revisar(not golpe.is_empty() and golpe.bloque == Vector3i(10, 3, 10) and golpe.normal == Vector3i.UP, "desde arriba toca la cara superior")
	golpe = m.rayo(Vector3(2.0, 3.5, 10.5), Vector3.RIGHT)
	revisar(not golpe.is_empty() and absf(golpe.distancia - 8.0) < 0.001, "de lado mide bien la distancia")
	revisar(m.rayo(Vector3(2.0, 8.5, 10.5), Vector3.RIGHT).is_empty(), "si pasa por encima no toca nada")


func _dibujo() -> void:
	print("Dibujo")
	var m := Mapa.new()
	m.generar(3)
	var vista := MapaVista.new(m)
	var inicio := Time.get_ticks_msec()
	vista.actualizar()
	print("  mapa completo: %d ms" % (Time.get_ticks_msec() - inicio))
	m.explotar(Vector3(16, m.altura(16, 16), 16))
	var sucios := m.trozos_sucios.size()
	inicio = Time.get_ticks_msec()
	vista.actualizar()
	var demora := Time.get_ticks_msec() - inicio
	revisar(demora < 100, "tras una explosión redibuja %d trozos en %d ms" % [sucios, demora])
	vista.free()


func _tamanos() -> void:
	print("Tamaño según los insectos")
	var lados: Array = [2, 6, 12, 16, 24, 32].map(func(n: int) -> int: return Config.lado_para(n))
	revisar(lados == [48, 48, 72, 80, 96, 112], "2, 6, 12, 16, 24 y 32 insectos: %s" % str(lados))
	Config.ANCHO = 112
	var azar := RandomNumberGenerator.new()
	for semilla in [1, 2, 3]:
		var m := Mapa.new()
		m.generar(semilla)
		azar.seed = semilla
		var lugares := Insecto.posiciones_iniciales(m, 32, azar)
		var isla := m.isla_principal()
		var minima := INF
		var cerca := 0
		for a in lugares.size():
			for b in a:
				var d := Vector2(lugares[a].x - lugares[b].x, lugares[a].z - lugares[b].z).length()
				if d <= Insecto.PAREJA_CERCA.y + 0.01:
					cerca += 1   # las parejas: una de cada 4
				else:
					minima = minf(minima, d)
		var en_isla := lugares.all(func(p: Vector3) -> bool: return isla.has(Vector2i(floori(p.x), floori(p.z))))
		revisar(lugares.size() == 32 and en_isla and minima >= 5.5 and cerca == Insecto.parejas(32),
			"mapa %d: 32 en la isla principal, %d parejas y los demás separados %.1f o más" % [semilla, cerca, minima])
	Config.ANCHO = 32
