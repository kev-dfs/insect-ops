extends RefCounted
## Dónde poner la cámara detrás de un insecto sin meterse en los bloques.

const Mapa = preload("res://scripts/mapa.gd")

const DISTANCIA := 5.0
const ALTO_MIRA := 2.1   # sobre las patas del insecto
const MARGEN := 0.3


## El giro (ángulo) para mirar en la dirección `d`, en el suelo. Es lo contrario de `frente`.
static func giro_hacia(d: Vector3) -> float:
	return atan2(-d.x, -d.z)


static func frente(giro: float, inclinacion: float) -> Vector3:
	return Vector3(-sin(giro) * cos(inclinacion), sin(inclinacion), -cos(giro) * cos(inclinacion))


## Devuelve { posicion, mirar }.
static func calcular(mapa: Mapa, pies: Vector3, giro: float, inclinacion: float) -> Dictionary:
	var adelante := frente(giro, inclinacion)
	var alto := _libre(mapa, pies + Vector3.UP * 0.5, Vector3.UP, ALTO_MIRA - 0.5)
	var pivote := pies + Vector3.UP * (0.5 + alto)
	var lejos := _libre(mapa, pivote, -adelante, DISTANCIA)
	var posicion := pivote - adelante * lejos
	# Con un muro a la espalda, la cámara sube para que el insecto se siga viendo.
	if lejos < 2.5:
		posicion += Vector3.UP * _libre(mapa, posicion, Vector3.UP, (2.5 - lejos) * 0.9)
	var mirar := pivote + adelante * 6.0
	if lejos < 2.5:
		mirar = mirar.lerp(pies + Vector3.UP * 0.4, (2.5 - lejos) / 2.5)
	return {"posicion": posicion, "mirar": mirar}


# Cuánto se puede avanzar (hasta `largo`) revisando también un poco a los lados.
static func _libre(mapa: Mapa, desde: Vector3, direccion: Vector3, largo: float) -> float:
	var d := direccion.normalized()
	var lado := d.cross(Vector3.UP if absf(d.y) < 0.9 else Vector3.RIGHT).normalized()
	var otro := d.cross(lado)
	var mejor := largo
	for corrido in [Vector3.ZERO, lado, -lado, otro, -otro]:
		var origen: Vector3 = desde + corrido * MARGEN * 0.7
		if mapa.solido(Vector3i(origen.floor())):
			continue
		var golpe := mapa.rayo(origen, d, largo + MARGEN)
		if not golpe.is_empty():
			mejor = minf(mejor, maxf(golpe.distancia - MARGEN, 0.0))
	return mejor
