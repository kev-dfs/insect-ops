extends SceneTree
## Pruebas de la Sala: elegir en paralelo, permisos, listos y votación de mapa.

const Config = preload("res://scripts/config.gd")
const Sala = preload("res://scripts/sala.gd")

var fallas := 0


func _init() -> void:
	_paralelo()
	_permisos()
	_votacion()
	print("RESULTADO: ", "TODO BIEN" if fallas == 0 else "%d FALLAS" % fallas)
	quit(1 if fallas > 0 else 0)


func revisar(condicion: bool, que: String) -> void:
	print(("  ok    " if condicion else "  FALLA ") + que)
	if not condicion:
		fallas += 1


func _jugadores() -> Array:
	return [{"bot": false}, {"bot": true, "nivel": 2}, {"bot": false}]


func _paralelo() -> void:
	print("Elegir en paralelo")
	var s := Sala.new(_jugadores(), 2)
	revisar(s.jugadores[1].listo and s.jugadores[1].equipo.size() == 2, "el bot parte sorteado y listo")
	revisar(not s.todos_listos(), "las personas todavía no")
	revisar(s.elegir(Sala.LOCAL, 2, 3) and s.elegir(Sala.LOCAL, 0, 1), "se puede elegir en cualquier columna y orden")
	revisar(not s.marcar_listo(Sala.LOCAL, 0, true), "no se puede estar listo con el equipo incompleto")
	s.elegir(Sala.LOCAL, 0, 1)
	revisar(not s.elegir(Sala.LOCAL, 0, 4), "  ni elegir de más (se puede repetir insecto)")
	revisar(s.marcar_listo(Sala.LOCAL, 0, true), "con el equipo completo, ¡Listo!")
	revisar(s.siguiente_pendiente(Sala.LOCAL) == 2, "la siguiente columna pendiente es la 3")
	s.quitar(Sala.LOCAL, 0, 0)
	revisar(not s.jugadores[0].listo, "quitar uno deja de estar listo")
	s.elegir(Sala.LOCAL, 0, 5)
	s.marcar_listo(Sala.LOCAL, 0, true)
	s.elegir(Sala.LOCAL, 2, 6)
	s.marcar_listo(Sala.LOCAL, 2, true)
	revisar(s.todos_listos() and s.equipos()[0] == [1, 5] and s.equipos()[2] == [3, 6], "todos listos: %s" % [s.equipos()])
	revisar(not s.hay_votacion(), "en local no hay votación")


func _permisos() -> void:
	print("Permisos (para jugar en línea)")
	var lista := [{"bot": false, "dueno": "ana"}, {"bot": false, "dueno": "beto"}, {"bot": true}]
	var s := Sala.new(lista, 1)
	s.anfitrion = "ana"
	revisar(s.elegir("ana", 0, 2) and not s.elegir("ana", 1, 2), "cada uno elige solo en su columna")
	revisar(not s.marcar_listo("ana", 1, true) and not s.quitar("beto", 0, 0), "  y no toca la de otro")
	revisar(not s.elegir("ana", 2, 0), "nadie cambia al bot")
	revisar(s.puede_cambiar_reglas("ana") and not s.puede_cambiar_reglas("beto"), "solo el anfitrión cambia las reglas")
	revisar(s.hay_votacion(), "con dos dueños, hay votación de mapa")


func _votacion() -> void:
	print("Votación de mapa")
	var lista := [{"bot": false, "dueno": "a"}, {"bot": false, "dueno": "b"}, {"bot": false, "dueno": "c"},
		{"bot": false, "dueno": "d"}]
	var s := Sala.new(lista, 1)
	revisar(s.mapa_votado(1, 3) == 3, "si nadie vota, queda el mapa que había")
	s.votar("a", 0, 1)
	s.votar("b", 1, 1)
	s.votar("c", 2, 2)
	revisar(s.mapa_votado(1, 0) == 1, "gana el más votado")
	revisar(not s.votar("a", 3, 2), "no se vota por otro")
	s.votar("d", 3, 2)
	var r := s.mapa_votado(42, 0)
	revisar(r in [1, 2] and s.mapa_votado(42, 0) == r, "empate: se sortea, siempre igual con la misma semilla (%d)" % r)
	var distintos := {}
	for semilla in 20:
		distintos[s.mapa_votado(semilla, 0)] = true
	revisar(distintos.size() == 2, "  y con otras semillas puede salir cualquiera de los empatados")
