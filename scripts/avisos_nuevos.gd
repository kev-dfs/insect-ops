extends RefCounted
## Lo que el juego muestra de los insectos nuevos: el daño del veneno, los avisos de
## pegado y encandilado, lo que hicieron roer y el destello, y las marcas de la luciérnaga.
## `j` es el juego (juego.gd), sin tipo para no cargarlo dos veces.

const Config = preload("res://scripts/config.gd")
const Registro = preload("res://scripts/registro.gd")
const LuzLuciernaga = preload("res://scripts/luz_luciernaga.gd")

const VERDE := Color(0.45, 1.0, 0.45)


## Al empezar cada turno (después de anotar el turno en el historial).
static func al_empezar_turno(j) -> void:
	if not j.has_node("LuzLuciernaga"):
		var luz := LuzLuciernaga.new(j)
		luz.name = "LuzLuciernaga"
		j.add_child(luz)
	var e: Dictionary = j.partida.al_empezar
	var i = j.partida.actual()
	if e.get("veneno", 0) > 0:
		j._mostrar_dano(i, e.veneno)
		j.registro.dano_solo(j.reloj_partida, i, e.veneno, "veneno",
			"%s perdió %d de vida por el veneno" % [j.registro.nombre(i), e.veneno])
	if e.get("encandilado", false):
		j._avisar("%s está encandilado: su turno dura menos" % Config.NOMBRES[i.tipo])
		j.registro.anotar(j.reloj_partida, "%s está encandilado: su turno dura menos" % j.registro.nombre(i),
			Registro.OTRO, {"victima": i})
	if e.get("mojado", false):
		j._avisar("%s está mojado: este turno no tiene Q ni puede correr" % Config.NOMBRES[i.tipo])
		j.registro.anotar(j.reloj_partida, "%s está mojado: sin habilidad ni estamina este turno" % j.registro.nombre(i),
			Registro.OTRO, {"victima": i})
	if e.get("pegado", false):
		j._avisar("%s está pegado: este turno no puede caminar" % Config.NOMBRES[i.tipo])
		j.registro.anotar(j.reloj_partida, "%s está pegado en la tela: no puede caminar" % j.registro.nombre(i),
			Registro.OTRO, {"victima": i})


## Después de usar una habilidad, lo que hizo (si es de las nuevas).
static func habilidad(j, yo) -> void:
	var r: Dictionary = yo.resultado_habilidad
	match yo.tipo:
		Config.Tipo.TERMITA:
			if r.get("cura", 0) > 0:
				j.efectos.numero(yo.pos + Vector3.UP * 1.2, "+%d" % r.cura, VERDE)
				j.registro.anotar(j.reloj_partida, "%s se comió %d bloques y recuperó %d de vida" % [
					j.registro.nombre(yo), r.comidos, r.cura], Registro.HABILIDAD, {"autor": yo})
		Config.Tipo.LUCIERNAGA:
			var tocados: Array = r.get("encandilados", [])
			if tocados.is_empty():
				j._avisar("El destello no encandiló a nadie")
			else:
				j._avisar("Encandiló a %d %s" % [tocados.size(), "rival" if tocados.size() == 1 else "rivales"])
			for o in tocados:
				j.registro.anotar(j.reloj_partida, "%s encandiló a %s" % [j.registro.nombre(yo), j.registro.nombre(o)],
					Registro.HABILIDAD, {"autor": yo, "victima": o})
