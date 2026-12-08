extends SceneTree
## Capturas reais das telas novas (criacao com cor de roupa, introducao, cena de amizade, diario) para revisao visual. Uso (xvfb):
## godot --path godot --resolution 1170x540 --rendering-driver opengl3 --audio-driver Dummy -s res://scripts/tests/captura_ui.gd -- --saida=/tmp/ui
var saida: String = "/tmp/ui"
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
		DirAccess.remove_absolute(ProjectSettings.globalize_path("user://captura_ui.json" + suf))
	main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	main.save_path = "user://captura_ui.json"
	root.add_child(main)
	await process_frame
	await process_frame
	var cr: Node = null
	for c in main.get_children():
		if c.has_method("confirmar"):
			cr = c
	cr.escolher_roupa(1)
	await foto("ui_01_criacao_vermelho")
	cr.escolher_roupa(2)
	await foto("ui_02_criacao_verde")
	cr.confirmar()
	await process_frame
	await foto("ui_03_introducao")
	for c in main.get_children():
		if c.has_method("avancar"):
			while is_instance_valid(c) and not c.is_queued_for_deletion():
				c.avancar()
	await process_frame
	main.sim.clima_forcado = "sol"
	for i in range(20):
		await process_frame
	await foto("ui_04_jogo_roupa_verde")
	main.sim.vizinhos.amizades.teo.pontos = 280
	main.sim.conversar_com("teo")
	for i in range(5):
		await process_frame
	await foto("ui_05_evento_amizade")
	for c in main.get_children():
		if c.has_method("avancar"):
			while is_instance_valid(c) and not c.is_queued_for_deletion():
				c.avancar()
	await process_frame
	main._abrir_menu()
	await process_frame
	var menu: Node = null
	for c in main.get_children():
		if c.has_method("_ir"):
			menu = c
	await foto("ui_06_menu_mochila")
	menu._ir("diario")
	await foto("ui_07_diario")
	menu._ir("amigos")
	await foto("ui_08_amigos")
	await create_timer(0.3).timeout
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://captura_ui.json"))
	quit()
