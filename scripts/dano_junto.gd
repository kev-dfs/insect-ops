extends RefCounted
## Junta el daño de un ataque que pega muchas veces (la ráfaga, el chorro, el bombardeo) para
## mostrar y anotar un solo número por insecto, no uno por bala.
##     var junto := DanoJunto.new(autor, "metralleta")
##     junto.sumar(victima, 2)              # en cada golpe
##     junto.anotar(registro, hora, victima) # si queda fuera a medio ataque: el daño antes que la baja
##     junto.anotar_todos(registro, hora)    # al terminar

const Insecto = preload("res://scripts/insecto.gd")

var autor: Insecto
var causa: String
var danos := {}        # Insecto -> todo lo que le quitó este ataque
var _anotado := {}     # Insecto -> cuánto de eso ya está en el registro


func _init(quien: Insecto = null, por := "") -> void:
	autor = quien
	causa = por


func sumar(victima: Insecto, dano: int) -> void:
	danos[victima] = danos.get(victima, 0) + dano


func hirio() -> bool:
	return not danos.is_empty()


## Anota lo que falta de `victima` en una sola línea (nada si ya está todo anotado).
func anotar(registro: RefCounted, hora: float, victima: Insecto) -> void:
	var falta: int = danos.get(victima, 0) - _anotado.get(victima, 0)
	if falta > 0:
		_anotado[victima] = danos[victima]
		registro.dano(hora, autor, victima, falta, causa)


func anotar_todos(registro: RefCounted, hora: float) -> void:
	for victima: Insecto in danos:
		anotar(registro, hora, victima)
