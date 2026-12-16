extends CenterContainer
## Ajustes generales del juego: el volumen de todo, el de la música y cuánto se ve en la pantalla
## de juego. La misma ventana se usa en el menú principal y en la pausa.

signal cerrar

const Sonidos = preload("res://scripts/sonidos.gd")
const Estilo = preload("res://scripts/estilo.gd")
const Bitacora = preload("res://scripts/bitacora.gd")

var botones := {}
## Pantalla limpia: marcador, tarjeta y radar se esconden y aparecen solo un momento cuando pasa algo.
static var pantalla_limpia := false
## Temblor de la cámara con las explosiones y los golpes (se puede apagar si marea).
static var temblor := true
static var _temblor_leido := false
## Estilo de dibujo: "jardin" (lomas, pasto, insectos redondeados) o "clasico" (bloques).
static var estilo := "jardin"
static var _estilo_leido := false
static var _leido := false
var _volumen := Label.new()
var _musica := Label.new()


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var fondo := PanelContainer.new()
	fondo.add_theme_stylebox_override("panel", Estilo.panel(28))
	add_child(fondo)
	var columna := VBoxContainer.new()
	columna.add_theme_constant_override("separation", 16)
	fondo.add_child(columna)
	columna.add_child(Estilo.encabezado("Insect Ops"))
	var titulo := Label.new()
	titulo.text = "Ajustes"
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titulo.add_theme_font_size_override("font_size", 36)
	columna.add_child(titulo)
	_volumen.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_volumen.add_theme_font_size_override("font_size", 22)
	_volumen.text = "Sonido %d %%" % Sonidos.volumen
	columna.add_child(_volumen)
	var barra := HSlider.new()
	barra.max_value = 100
	barra.step = 10
	barra.value = Sonidos.volumen
	barra.custom_minimum_size = Vector2(320, 24)
	barra.value_changed.connect(_cambiar)
	columna.add_child(barra)
	_musica.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_musica.add_theme_font_size_override("font_size", 22)
	_musica.text = "Música %d %%" % Sonidos.volumen_musica
	columna.add_child(_musica)
	var barra_musica := HSlider.new()
	barra_musica.max_value = 100
	barra_musica.step = 10
	barra_musica.value = Sonidos.volumen_musica
	barra_musica.custom_minimum_size = Vector2(320, 24)
	barra_musica.value_changed.connect(_cambiar_musica)
	columna.add_child(barra_musica)
	var pantalla := Button.new()
	pantalla.add_theme_font_size_override("font_size", 18)
	pantalla.tooltip_text = "Completa: se ve todo.\nLimpia: el marcador, la tarjeta y el radar aparecen solo\nun momento al cambiar de turno o cuando pasa algo."
	pantalla.text = _texto_pantalla()
	pantalla.pressed.connect(Sonidos.tocar.bind("clic"))
	pantalla.pressed.connect(func() -> void:
		cambiar_pantalla(not limpia())
		pantalla.text = _texto_pantalla())
	Estilo.boton(pantalla, "pantalla")
	columna.add_child(pantalla)
	botones["pantalla"] = pantalla
	var sacudir := Button.new()
	sacudir.add_theme_font_size_override("font_size", 18)
	sacudir.tooltip_text = "La cámara tiembla con las explosiones y los golpes fuertes.\nApágalo si te marea."
	sacudir.text = _texto_temblor()
	sacudir.pressed.connect(Sonidos.tocar.bind("clic"))
	sacudir.pressed.connect(func() -> void:
		cambiar_temblor(not con_temblor())
		sacudir.text = _texto_temblor())
	Estilo.boton(sacudir, "temblor")
	columna.add_child(sacudir)
	botones["temblor"] = sacudir
	var dibujo := Button.new()
	dibujo.add_theme_font_size_override("font_size", 18)
	dibujo.tooltip_text = "Jardín: lomas, pasto e insectos redondeados.\nClásico: todo de bloques, como antes.\nSolo cambia el dibujo; se ve desde la próxima partida."
	dibujo.text = _texto_estilo()
	dibujo.pressed.connect(Sonidos.tocar.bind("clic"))
	dibujo.pressed.connect(func() -> void:
		cambiar_estilo("clasico" if jardin() else "jardin")
		dibujo.text = _texto_estilo())
	Estilo.boton(dibujo, "estilo")
	columna.add_child(dibujo)
	botones["estilo"] = dibujo
	var registros := Button.new()
	registros.text = "Abrir carpeta de registros"
	registros.tooltip_text = "Ahí quedan godot.log e insect-ops.log, para revisar si algo falla"
	registros.add_theme_font_size_override("font_size", 18)
	registros.pressed.connect(Sonidos.tocar.bind("clic"))
	registros.pressed.connect(abrir_registros)
	Estilo.boton(registros, "registros")
	columna.add_child(registros)
	botones["registros"] = registros
	var volver := Button.new()
	volver.text = "Volver"
	volver.add_theme_font_size_override("font_size", 26)
	volver.pressed.connect(Sonidos.tocar.bind("clic"))
	volver.pressed.connect(func() -> void: cerrar.emit())
	Estilo.boton(volver, "volver_ajustes")
	columna.add_child(volver)
	botones["volver_ajustes"] = volver


static func _texto_pantalla() -> String:
	return "Pantalla: limpia" if limpia() else "Pantalla: completa"


## Si la pantalla de juego va limpia (se lee del archivo de ajustes la primera vez).
static func limpia() -> bool:
	if not _leido:
		_leido = true
		var ajustes := ConfigFile.new()
		if ajustes.load(Sonidos.AJUSTES) == OK:
			pantalla_limpia = ajustes.get_value("pantalla", "limpia", false) == true
	return pantalla_limpia


static func cambiar_pantalla(nueva: bool, guardar := true) -> void:
	_leido = true
	pantalla_limpia = nueva
	if guardar:
		var ajustes := ConfigFile.new()
		ajustes.load(Sonidos.AJUSTES)
		ajustes.set_value("pantalla", "limpia", nueva)
		ajustes.save(Sonidos.AJUSTES)


static func _texto_estilo() -> String:
	return "Estilo: jardín" if jardin() else "Estilo: clásico"


## Si se dibuja con el estilo jardín (se lee del archivo de ajustes la primera vez).
static func jardin() -> bool:
	if not _estilo_leido:
		_estilo_leido = true
		var ajustes := ConfigFile.new()
		if ajustes.load(Sonidos.AJUSTES) == OK:
			estilo = str(ajustes.get_value("pantalla", "estilo", "jardin"))
	return estilo != "clasico"


static func cambiar_estilo(nuevo: String, guardar := true) -> void:
	_estilo_leido = true
	estilo = nuevo
	if guardar:
		var ajustes := ConfigFile.new()
		ajustes.load(Sonidos.AJUSTES)
		ajustes.set_value("pantalla", "estilo", nuevo)
		ajustes.save(Sonidos.AJUSTES)


static func _texto_temblor() -> String:
	return "Temblor de cámara: sí" if con_temblor() else "Temblor de cámara: no"


## Si la cámara tiembla con los golpes (se lee del archivo de ajustes la primera vez).
static func con_temblor() -> bool:
	if not _temblor_leido:
		_temblor_leido = true
		var ajustes := ConfigFile.new()
		if ajustes.load(Sonidos.AJUSTES) == OK:
			temblor = ajustes.get_value("pantalla", "temblor", true) == true
	return temblor


static func cambiar_temblor(nuevo: bool, guardar := true) -> void:
	_temblor_leido = true
	temblor = nuevo
	if guardar:
		var ajustes := ConfigFile.new()
		ajustes.load(Sonidos.AJUSTES)
		ajustes.set_value("pantalla", "temblor", nuevo)
		ajustes.save(Sonidos.AJUSTES)


## Abre la carpeta con los registros en el explorador de archivos.
static func abrir_registros() -> void:
	var carpeta := ProjectSettings.globalize_path(Bitacora.RUTA.get_base_dir())
	DirAccess.make_dir_recursive_absolute(carpeta)
	OS.shell_open(carpeta)


func _cambiar(v: float) -> void:
	Sonidos.cambiar_volumen(int(v))
	_volumen.text = "Sonido %d %%" % Sonidos.volumen
	Sonidos.tocar("clic")


func _cambiar_musica(v: float) -> void:
	Sonidos.cambiar_musica(int(v))
	_musica.text = "Música %d %%" % Sonidos.volumen_musica


func _input(evento: InputEvent) -> void:
	if is_visible_in_tree() and evento is InputEventKey and evento.pressed and not evento.echo \
			and evento.physical_keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		cerrar.emit()
