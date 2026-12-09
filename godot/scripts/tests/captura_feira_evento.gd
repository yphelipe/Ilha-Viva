extends SceneTree
## Feira como acontecimento em cena real: Teo na barraca da praca, dialogo com o botao Concurso, resultado do concurso.
## xvfb-run -a -s "-screen 0 1170x540x24" godot --path godot --resolution 1170x540 --rendering-driver opengl3 --audio-driver Dummy -s res://scripts/tests/captura_feira_evento.gd -- --saida=/tmp/feira_evento
const Defs = preload("res://scripts/sim/defs.gd")
var saida: String = "/tmp/feira_evento"
var main: Node

func foto(nome: String) -> void:
	for i in range(8):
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
		DirAccess.remove_absolute(ProjectSettings.globalize_path("user://captura_feira_evento.json" + suf))
	main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	main.save_path = "user://captura_feira_evento.json"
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
	var s = main.sim
	s.prog.missoes_ok = preload("res://scripts/sim/progresso.gd").TUTORIAL.duplicate()
	s.day = 13                      # Feira das Sementes
	s.minute = 360.0
	s.vizinhos.novo_dia(13)
	s.inv.nabo = 4
	var n: int = 0
	while s.minute < 640.0 and n < 40000:
		s.minute += 0.5
		s.tick_mundo(0.5)
		n += 1
	var pc: Array = s.feira_evento().praca
	print("TEO presente=", s.vizinhos.presente("teo"), " celula=", s.vizinhos.celula("teo"), " praca=", pc, " feira_aberta=", s.feira_aberta())
	# a camera segue o jogador: leva o jogador para perto da praca (celula ao lado do Teo)
	s.pos = Vector2((int(pc[0]) - 2) * Defs.TILE + Defs.TILE * 0.5, int(pc[1]) * Defs.TILE + Defs.TILE - 2)
	s.facing = "dir"
	for i in range(30):
		await process_frame
	await foto("feira_evento_01_teo_na_barraca")
	main._abrir_dialogo("teo")
	for i in range(40):
		await process_frame
	await foto("feira_evento_02_dialogo_com_botao_concurso")
	for c in main.get_children():
		if c.has_method("_menu_concurso"):
			c._menu_concurso()
			for i in range(30):
				await process_frame
			await foto("feira_evento_03_menu_concurso")
			c._inscrever("nabo")
			for i in range(60):
				await process_frame
			await foto("feira_evento_04_resultado")
	quit(0)
