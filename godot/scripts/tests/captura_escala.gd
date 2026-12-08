extends SceneTree
## Comparacao lado a lado, DENTRO DO JOGO, da protagonista com o Teo (parado e andando, 4 direcoes). Uso (xvfb):
## godot --path godot --resolution 1170x540 --rendering-driver opengl3 --audio-driver Dummy -s res://scripts/tests/captura_escala.gd -- --saida=/tmp/escala
var saida: String = "/tmp/escala"
var main: Node

func foto(nome: String) -> void:
	for i in range(3):
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_viewport().get_texture().get_image().save_png("%s/%s.png" % [saida, nome])

func _init() -> void:
	call_deferred("rodar")

func rodar() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--saida="):
			saida = a.substr(8)
	DirAccess.make_dir_recursive_absolute(saida)
	for suf in ["", ".tmp"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path("user://captura_escala.json" + suf))
	main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	main.save_path = "user://captura_escala.json"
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
	s.day = 1
	s.minute = 430.0
	s.vizinhos.novo_dia(1)
	var st: Dictionary = s.vizinhos.estado["teo"]
	st.presente = true
	var base: Vector2 = Vector2(20 * 16 + 8, 13 * 16 + 14)   # meio do mapa: a camera centraliza (sem encostar na borda)
	main.pausado = true      # a sim nao mexe no Teo: so o quadro apresentado muda; a visao e atualizada a mao
	for modo in ["parado", "andando"]:
		for dir in ["baixo", "esq", "dir", "cima"]:
			for fase in range(1 if modo == "parado" else 3):
				for i in range(3 if fase == 0 else 2 + fase):
					s.pos = base
					s.facing = dir
					st.pos = base + Vector2(22, 0)
					st.facing = dir
					st.caminho = [] if modo == "parado" else [Vector2i(60, 26)]
					main.world.atualizar(0.1 if modo == "andando" else 0.0)
					await process_frame
				await foto("escala_%s_%s_%d" % [modo, dir, fase])
	print("ESCALA_CAPTURA_OK")
	quit(0)
