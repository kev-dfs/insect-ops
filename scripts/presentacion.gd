extends CanvasLayer
## La presentación al empezar una partida: mientras la cámara pasa volando sobre la isla, un panel
## muestra el mapa y los equipos en el orden de los turnos (J1 parte), quién es persona y quién bot,
## y con qué insectos juega cada uno. Solo se ve: la partida espera en "Prepárate…" mientras dura.

const Config = preload("res://scripts/config.gd")
const Estilo = preload("res://scripts/estilo.gd")

var panel: PanelContainer
var filas: Array[String] = []   # el texto de cada fila (pruebas)


## `orden`: equipos en el orden de los turnos. `bots` y `niveles`: por equipo. `tipos`: por equipo, sus insectos.
func _init(mapa: String, orden: Array, bots: Array, niveles: Array, tipos: Array, se_salta: bool) -> void:
	name = "Presentacion"
	layer = 3
	panel = PanelContainer.new()
	panel.add_theme_stylebox_override("panel", Estilo.panel(22))
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER_LEFT, Control.PRESET_MODE_MINSIZE, 40)
	panel.grow_vertical = Control.GROW_DIRECTION_BOTH
	add_child(panel)
	var columna := VBoxContainer.new()
	columna.add_theme_constant_override("separation", 8)
	panel.add_child(columna)
	columna.add_child(Estilo.encabezado("Insect Ops"))
	columna.add_child(_texto("Isla %s" % mapa, 34, Color.WHITE))
	columna.add_child(_texto("%d jugadores · %d insectos cada uno · por turnos, en este orden:" %
		[orden.size(), Config.POR_EQUIPO], 14, Estilo.GRIS))
	var tabla := GridContainer.new()
	tabla.columns = 4
	tabla.add_theme_constant_override("h_separation", 14)
	tabla.add_theme_constant_override("v_separation", 6)
	columna.add_child(tabla)
	for k in orden.size():
		var equipo: int = orden[k]
		var color := Estilo.legible(Config.COLORES_EQUIPO[equipo])
		var quien: String = "Bot %s" % Config.NIVELES[niveles[equipo]].to_lower() if bots[equipo] else "Persona"
		var bichos := ", ".join(tipos[equipo].map(func(t: int) -> String: return Config.NOMBRES[t]))
		tabla.add_child(_texto("J%d" % (k + 1), 18, Estilo.GRIS))
		tabla.add_child(_texto(Config.NOMBRES_EQUIPO[equipo], 20, color))
		tabla.add_child(_texto(quien, 15, Estilo.AMARILLO if not bots[equipo] else Estilo.GRIS))
		tabla.add_child(_texto(bichos, 14, Color(1, 1, 1, 0.85)))
		filas.append("J%d %s · %s · %s" % [k + 1, Config.NOMBRES_EQUIPO[equipo], quien, bichos])
	if se_salta:
		columna.add_child(_texto("Cualquier tecla o clic: empezar ya", 12, Estilo.GRIS))


func _texto(contenido: String, tamano: int, color: Color) -> Label:
	var t := Label.new()
	t.text = contenido
	t.add_theme_font_size_override("font_size", tamano)
	t.add_theme_color_override("font_color", color)
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t


## `queda`: segundos que le quedan. Entra y sale de a poco.
func mostrar(queda: float, total: float) -> void:
	panel.modulate.a = clampf((total - queda) / 0.6, 0.0, 1.0) * clampf(queda / 0.7, 0.0, 1.0)
	visible = queda > 0.0
