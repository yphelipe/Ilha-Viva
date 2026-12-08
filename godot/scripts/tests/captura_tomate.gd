extends SceneTree
## Captura real da 2a cultura (tomate) em todos os estagios ao lado do nabo, no verao. Uso (xvfb):
## godot --path godot --resolution 1170x540 --rendering-driver opengl3 --audio-driver Dummy -s res://scripts/tests/captura_tomate.gd -- --saida=/tmp/tomate
var saida: String = "/tmp/tomate"
var main: Node

func foto(nome: String) -> void:
	for i in range(4):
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
		DirAccess.remove_absolute(ProjectSettings.globalize_path("user://captura_tomate.json" + suf))
	main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	main.save_path = "user://captura_tomate.json"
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
	s.day = 40
	s.minute = 600.0
	var base := Vector2i(10, 12)
	# 4 estagios do tomate (idades 0,2,4,6) e do nabo (0,2,3,4)
	var t_idades: Array = [0, 2, 4, 6]
	var n_idades: Array = [0, 2, 3, 4]
	for i in range(4):
		s.soil[base + Vector2i(i * 2, 0)] = {"lavrado": true, "molhado": true, "cultura": "tomate", "idade": t_idades[i], "adubado": false}
		s.soil[base + Vector2i(i * 2, 2)] = {"lavrado": true, "molhado": true, "cultura": "nabo", "idade": n_idades[i], "adubado": false}
	s.pos = Vector2(base.x * 16 + 56, (base.y + 4) * 16)
	s.inv.semente_tomate = 5
	s.semente_sel = "tomate"
	s.tool_idx = 2
	s.facing = "cima"
	for i in range(20):
		await process_frame
	await foto("tomate_01_estagios")
	var ctx: Dictionary = s.contexto()
	print("CTX ", ctx.rotulo)
	main._selecionar_ferramenta(2)      # toque no slot ja selecionado alterna a semente
	for i in range(4):
		await process_frame
	await foto("tomate_02_alterna_semente")
	print("SEL ", s.semente_sel)
	quit()
