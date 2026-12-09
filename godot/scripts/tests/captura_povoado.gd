extends SceneTree
## Capturas do povoado em cena real (MM12): posiciona a protagonista em celulas e fotografa a vista de jogo.
## xvfb-run -a -s "-screen 0 1170x540x24" godot --path godot --resolution 1170x540 --rendering-driver opengl3 --audio-driver Dummy -s res://scripts/tests/captura_povoado.gd -- --saida=/tmp/povo --lista=nome:x:y:dir:loc,...
## `loc` opcional (fazenda|casa|<sala>); sem --lista usa as vistas padrao do povoado.
var saida: String = "/tmp/povo"
var lista: String = "praca:57:20:baixo,mercearia:50:23:cima,casa_teo:58:15:cima,estrada:36:20:dir"
var hora: float = 600.0
var main: Node

func foto(nome: String) -> void:
	for i in range(10):
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_viewport().get_texture().get_image().save_png("%s/%s.png" % [saida, nome])
	print("FOTO ", nome)

func _init() -> void:
	call_deferred("rodar")

func rodar() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--saida="):
			saida = a.substr(8)
		if a.begins_with("--lista="):
			lista = a.substr(8)
		if a.begins_with("--hora="):
			hora = float(a.substr(7))
	DirAccess.make_dir_recursive_absolute(saida)
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://captura_povoado.json"))   # sempre partir de jogo novo
	main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	main.save_path = "user://captura_povoado.json"
	root.add_child(main)
	await process_frame
	main.sim.clima_forcado = "sol"
	for c in main.get_children():
		if c.has_method("confirmar"):
			c.confirmar()
	for c in main.get_children():
		if c.has_method("avancar"):
			while is_instance_valid(c) and not c.is_queued_for_deletion():
				c.avancar()
	for i in range(20):
		await process_frame
	main.sim.prog.missoes_ok = preload("res://scripts/sim/progresso.gd").TUTORIAL.duplicate()
	main.sim.minute = hora
	for item in lista.split(","):
		var p: PackedStringArray = item.split(":")
		if p.size() < 4:
			continue
		if p.size() > 4:
			main.sim.loc = String(p[4])
		else:
			main.sim.loc = "fazenda"
		main.sim.pos = preload("res://scripts/sim/farm_sim.gd")._centro(Vector2i(int(p[1]), int(p[2])))
		main.sim.facing = String(p[3])
		await foto(String(p[0]))
	quit()
