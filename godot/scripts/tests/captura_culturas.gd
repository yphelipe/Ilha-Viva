extends SceneTree
## MM17: captura real de todas as culturas em 4 estagios, lado a lado com o protagonista, no campo da fazenda (escala e leitura em cena).
## xvfb-run -a -s "-screen 0 1170x540x24" godot --path godot --resolution 1170x540 --rendering-driver opengl3 --audio-driver Dummy -s res://scripts/tests/captura_culturas.gd -- --saida=/tmp/culturas
const Defs = preload("res://scripts/sim/defs.gd")
var saida: String = "/tmp/culturas"
var main: Node

func _init() -> void:
	call_deferred("rodar")

func rodar() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--saida="):
			saida = a.substr(8)
	DirAccess.make_dir_recursive_absolute(saida)
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://captura_culturas.json"))
	main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	main.save_path = "user://captura_culturas.json"
	root.add_child(main)
	await process_frame
	for c in main.get_children():
		if c.has_method("confirmar"):
			c.confirmar()
	for c in main.get_children():
		if c.has_method("avancar"):
			c.encerrar() if c.has_method("encerrar") else c.avancar()
	await process_frame
	var s: Object = main.sim
	s.clima_forcado = "sol"
	s.loc = "fazenda"
	var culturas: Array = Defs.CROPS.keys()
	var x0: int = 17
	var y0: int = 13
	for i in range(culturas.size()):
		var cu: String = culturas[i]
		var dias: int = int(Defs.CROPS[cu].dias)
		for est in range(4):
			var c := Vector2i(x0 + est * 2 + (i / 3) * 9, y0 + (i % 3) * 2)   # duas colunas de 3 culturas: tudo no enquadramento
			var idade: int = [0, dias / 3 + 1, dias * 2 / 3 + 1, dias][est]
			s.soil[c] = {"lavrado": true, "molhado": true, "cultura": cu, "idade": idade}
	s.pos = s._centro(Vector2i(x0 - 2, y0 + 2))
	s.facing = "dir"
	main.world.redesenhar()
	for i in range(30):
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_viewport().get_texture().get_image().save_png("%s/culturas_campo.png" % saida)
	print("FOTO culturas_campo ", culturas)
	quit(0)
