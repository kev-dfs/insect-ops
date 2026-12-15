extends Node3D
## Mientras haya una luciérnaga en juego, marca con un rombo amarillo que brilla las
## minas y la TNT (también la escondida) que tiene a menos de LUZ_ALCANCE bloques.
## Sobre el rombo, un letrero dice qué es ("TNT" o "MINA"), para que no parezca un cursor.
## Solo se ve en la pantalla del dueño de la luciérnaga (ver juego.equipos_que_ven).

const Nuevas = preload("res://scripts/habilidades_nuevas.gd")

const CADA := 0.25        # segundos entre revisión y revisión

var juego                 # juego.gd
var marcadas: Array[Vector3i] = []   # lo que se está marcando (lo revisan las pruebas)
var _marcas: Array[MeshInstance3D] = []
var _letreros: Array[Label3D] = []
var _reloj := 0.0
var _tiempo := 0.0
var _malla := PrismMesh.new()


func _init(j) -> void:
	juego = j
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = Color(1.0, 0.9, 0.25)
	_malla.size = Vector3(0.28, 0.3, 0.28)
	_malla.material = material


func _process(delta: float) -> void:
	_tiempo += delta
	_reloj -= delta
	if _reloj <= 0.0:
		_reloj = CADA
		revisar()
	for k in _marcas.size():
		_marcas[k].rotation.y = _tiempo * 2.0
		_marcas[k].position.y = _marcas[k].get_meta("y") + sin(_tiempo * 3.0 + k) * 0.08
		_letreros[k].position = _marcas[k].position + Vector3.UP * 0.4


func revisar() -> void:
	# Solo alumbra para su dueño: el rival no ve lo que marca la luciérnaga de otro equipo.
	var ven: Array = juego.equipos_que_ven()
	marcadas = Nuevas.iluminadas(juego.mapa, juego.insectos.filter(func(o) -> bool: return o.equipo in ven))
	while _marcas.size() < marcadas.size():
		var m := MeshInstance3D.new()
		m.mesh = _malla
		m.rotation.z = PI   # la punta hacia abajo, señalando el bloque
		add_child(m)
		_marcas.append(m)
		var letrero := Label3D.new()
		letrero.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		letrero.fixed_size = true
		letrero.pixel_size = 0.0008
		letrero.font_size = 40
		letrero.outline_size = 12
		letrero.modulate = Color(1.0, 0.9, 0.25)
		add_child(letrero)
		_letreros.append(letrero)
	for k in _marcas.size():
		_marcas[k].visible = k < marcadas.size()
		_letreros[k].visible = _marcas[k].visible
		if k < marcadas.size():
			var c := marcadas[k]
			# Sobre el suelo de esa columna: la TNT escondida queda bajo tierra.
			var y := maxf(c.y + 1.4, juego.mapa.altura(c.x, c.z) + 0.6)
			_marcas[k].set_meta("y", y)
			_marcas[k].position = Vector3(c.x + 0.5, y, c.z + 0.5)
			_letreros[k].text = "MINA" if juego.mapa.minas.has(c) else "TNT"
