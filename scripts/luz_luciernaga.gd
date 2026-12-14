extends Node3D
## Mientras haya una luciérnaga en juego, marca con un rombo amarillo que brilla las
## minas y la TNT (también la escondida) que tiene a menos de LUZ_ALCANCE bloques.

const Nuevas = preload("res://scripts/habilidades_nuevas.gd")

const CADA := 0.25        # segundos entre revisión y revisión

var juego                 # juego.gd
var marcadas: Array[Vector3i] = []   # lo que se está marcando (lo revisan las pruebas)
var _marcas: Array[MeshInstance3D] = []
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


func revisar() -> void:
	marcadas = Nuevas.iluminadas(juego.mapa, juego.insectos)
	while _marcas.size() < marcadas.size():
		var m := MeshInstance3D.new()
		m.mesh = _malla
		m.rotation.z = PI   # la punta hacia abajo, señalando el bloque
		add_child(m)
		_marcas.append(m)
	for k in _marcas.size():
		_marcas[k].visible = k < marcadas.size()
		if k < marcadas.size():
			var c := marcadas[k]
			# Sobre el suelo de esa columna: la TNT escondida queda bajo tierra.
			var y := maxf(c.y + 1.4, juego.mapa.altura(c.x, c.z) + 0.6)
			_marcas[k].set_meta("y", y)
			_marcas[k].position = Vector3(c.x + 0.5, y, c.z + 0.5)
