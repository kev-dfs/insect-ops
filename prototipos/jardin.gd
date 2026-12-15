extends SceneTree
## Abre el prototipo del jardín (ver jardin_vista.gd). Con -- --fotos=carpeta saca 4 fotos y se cierra.

const JardinVista = preload("res://prototipos/jardin_vista.gd")


func _initialize() -> void:
	var vista := JardinVista.new()
	root.add_child(vista)
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--fotos="):
			_fotos(vista, a.trim_prefix("--fotos="))


func _fotos(vista, carpeta: String) -> void:
	DirAccess.make_dir_recursive_absolute(carpeta)
	for caso in [["jardin_cerca", true, true], ["clasico_cerca", false, true],
			["jardin_isla", true, false], ["clasico_isla", false, false]]:
		vista.en_jardin = caso[1]
		vista.cerca = caso[2]
		vista._mostrar()
		await create_timer(1.5).timeout
		await RenderingServer.frame_post_draw
		root.get_viewport().get_texture().get_image().save_png(carpeta.path_join(caso[0] + ".png"))
	quit()
