extends SceneTree
## Pruebas de la música hecha por código y de su volumen.

const Musica = preload("res://scripts/musica.gd")
const Sonidos = preload("res://scripts/sonidos.gd")

var fallas := 0


func _initialize() -> void:
	_correr_todo()


func _correr_todo() -> void:
	await process_frame
	_temas()
	await _reproductor()
	print("RESULTADO: ", "TODO BIEN" if fallas == 0 else "%d FALLAS" % fallas)
	quit(1 if fallas > 0 else 0)


func revisar(condicion: bool, que: String) -> void:
	print(("  ok    " if condicion else "  FALLA ") + que)
	if not condicion:
		fallas += 1


func _temas() -> void:
	print("Temas")
	for nombre: String in Musica.TEMAS:
		var tema: Dictionary = Musica.TEMAS[nombre]
		revisar(tema.melodia.size() == tema.acordes.size() * 8, "%s: 8 corcheas de melodía por compás" % nombre)
		var w := Musica.crear(nombre)
		var segundos := w.data.size() / 2.0 / Musica.FRECUENCIA
		var esperado: float = 30.0 / tema.tempo * 8.0 * tema.acordes.size()
		revisar(absf(segundos - esperado) < 0.01 and w.loop_mode == AudioStreamWAV.LOOP_FORWARD,
			"  dura %.1f s y se repite sin cortes" % segundos)
		var esperado_pico: float = tema.fuerza * 0.9 * 32000.0
		revisar(absf(_pico(w) - esperado_pico) < 400.0, "  su fuerza es la pedida (%d) y no satura" % _pico(w))
	var f := Musica.fanfarria()
	revisar(f.loop_mode == AudioStreamWAV.LOOP_DISABLED and f.data.size() / 2.0 / Musica.FRECUENCIA > 2.5,
		"la fanfarria suena una vez y dura más de 2,5 s")
	revisar(Musica.olas().loop_mode == AudioStreamWAV.LOOP_FORWARD, "las olas se repiten")
	var por_estilo := range(6).map(func(e: int) -> String: return Musica.tema_de(e))
	revisar(por_estilo == ["partida", "partida", "valles", "ruinas", "nevado", "ruinas"]
		and por_estilo.all(func(t: String) -> bool: return Musica.TEMAS.has(t)),
		"cada estilo de isla tiene su tema (%s)" % ", ".join(por_estilo))


func _reproductor() -> void:
	print("Reproductor")
	var s := Sonidos.new()
	root.add_child(s)
	Sonidos.cambiar_musica(50, false)
	Sonidos.musica("menu")
	for k in 600:   # se arma en otro hilo
		if s._temas.has("menu"):
			break
		await create_timer(0.05).timeout
	await process_frame
	revisar(s._musica[s._sonando].playing and s._musica[s._sonando].stream == s._temas["menu"],
		"suena el tema del menú apenas está listo")
	for k in 600:
		if s._temas.has("olas"):
			break
		await create_timer(0.05).timeout
	await process_frame
	revisar(s._olas.playing, "y de fondo, las olas")
	for k in 600:
		if s._temas.has("partida") and s._sonidos.has("victoria"):
			break
		await create_timer(0.05).timeout
	var antes := s._sonando
	Sonidos.musica("partida")
	revisar(s._sonando != antes and s._musica[s._sonando].stream == s._temas["partida"], "cambia al de la partida")
	for k in 120:
		s._process(1.0 / 60.0)
	revisar(not s._musica[antes].playing, "  y el anterior se apaga de a poco")
	revisar(s._musica[s._sonando].volume_db > -20.0, "  el nuevo sube")
	Sonidos.musica("")
	for k in 180:
		s._process(1.0 / 60.0)
	revisar(not s._musica[0].playing and not s._musica[1].playing, "silencio para la fanfarria")
	Sonidos.cambiar_musica(0, false)
	Sonidos.musica("menu")
	for k in 60:
		s._process(1.0 / 60.0)
	revisar(s._musica[s._sonando].volume_db <= -59.0, "con la música en 0 no se oye")
	s.queue_free()
	await process_frame


func _pico(w: AudioStreamWAV) -> int:
	var pico := 0
	for k in range(0, w.data.size(), 2):
		pico = maxi(pico, absi(w.data.decode_s16(k)))
	return pico
