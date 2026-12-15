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
			["jardin_isla", true, false], ["clasico_isla", false, false], ["jardin_crater", true, true],
			["clasico_crater", false, true], ["jardin_insecto", true, true], ["clasico_insecto", false, true],
			["jardin_paseo", true, true], ["clasico_paseo", false, true]]:
		vista.seguir_paseo = caso[0].ends_with("paseo")
		vista.lejos = 0.32 if caso[0].ends_with("insecto") else (0.55 if caso[0].ends_with("paseo") else 1.0)
		if caso[0] == "jardin_crater":
			vista.bombazo()
			vista.bombazo()
		vista.en_jardin = caso[1]
		vista.cerca = caso[2]
		vista._mostrar()
		await create_timer(1.5).timeout
		await RenderingServer.frame_post_draw
		root.get_viewport().get_texture().get_image().save_png(carpeta.path_join(caso[0] + ".png"))
	quit()
