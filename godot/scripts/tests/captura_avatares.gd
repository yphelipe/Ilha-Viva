extends SceneTree
## Captura real dos dois avatares na cena do jogo: repouso, caminhada e as seis ferramentas (meio do golpe), 4 direcoes. Uso (xvfb):
## godot --path godot --resolution 1170x540 --rendering-driver opengl3 --audio-driver Dummy -s res://scripts/tests/captura_avatares.gd -- --saida=/tmp/avatares
var saida: String = "/tmp/avatares"
var main: Node

func foto(nome: String) -> void:
	for i in range(3):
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
	DirAccess.make_dir_recursive_absolute(saida)
	for suf in ["", ".tmp"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path("user://captura_avatares.json" + suf))
	main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	main.save_path = "user://captura_avatares.json"
	root.add_child(main)
	await process_frame
	await process_frame
	for c in main.get_children():
		if c.has_method("confirmar"):
			c.confirmar()
	await process_frame
	for c in main.get_children():
		if c.has_method("avancar"):
			while is_instance_valid(c) and not c.is_queued_for_deletion():
				c.avancar()
	await process_frame
	var s = main.sim
	s.clima_forcado = "sol"
	for c in main.get_children():
		if c.has_method("pular"):
			c.pular()
	for i in range(20):
		await process_frame
	s.loc = "fazenda"
	for av in ["feminino", "masculino"]:
		s.avatar = av
		for dir in ["baixo", "cima", "esq", "dir"]:
			s.facing = dir
			for i in range(6):
				await process_frame
			await foto("%s_repouso_%s" % [av, dir])
			for est in ["hoe", "water", "harvest", "chop", "mine", "scythe"]:
				var t: float = main.world.tocar_acao(est)
				var passos: int = int(clampf(t * 0.5, 0.05, 1.0) * 60.0)
				for i in range(passos):
					await process_frame
				await foto("%s_%s_%s" % [av, est, dir])
				for i in range(int(t * 60.0) + 6):
					await process_frame
	quit()
