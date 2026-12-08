extends SceneTree
## MM06: capturas reais da interface reformulada (HUD com barra integrada, Mochila em grade com item selecionado, despensa, catalogo, dialogo/presentes).
## xvfb-run -a -s "-screen 0 1170x540x24" godot --path godot --resolution 1170x540 --rendering-driver opengl3 --audio-driver Dummy -s res://scripts/tests/captura_ui2.gd -- --saida=/tmp/ui2
const Defs = preload("res://scripts/sim/defs.gd")
var saida: String = "/tmp/ui2"
var main: Node

func foto(nome: String) -> void:
	for i in range(8):
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_viewport().get_texture().get_image().save_png("%s/%s.png" % [saida, nome])
	print("FOTO ", nome)

func _init() -> void:
	call_deferred("rodar")

func _tela(metodo: String) -> Node:
	for c in main.get_children():
		if c.has_method(metodo):
			return c
	return null

func rodar() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--saida="):
			saida = a.substr(8)
	DirAccess.make_dir_recursive_absolute(saida)
	main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	main.save_path = "user://captura_ui2.json"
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
	for id in Defs.ITENS:
		main.sim.inv[id] = 1 + (hash(id) % 7)
	main.sim.inv.semente_nabo = 12
	main.sim.inv.ovo = 24
	main.sim.tool_idx = 2
	main.sim.energy = 40
	await foto("ui2_01_hud_barra")
	main._abrir_menu()
	await process_frame
	var menu: Node = _tela("_ir")
	menu.sel_item = "sopa_tomate"
	menu._ir("mochila")
	await foto("ui2_02_mochila_cheia")
	menu._selecionar("carpa")
	await foto("ui2_03_mochila_carpa_icone")
	menu._ir("diario")
	await foto("ui2_04_diario")
	menu.fechar_menu()
	await process_frame
	var arm: CanvasLayer = preload("res://scripts/ui/despensa.gd").new()
	main.add_child(arm)
	main.sim.loc = "casa"
	main.sim.pos = main.sim._centro(Vector2i(12, 9))
	arm.abrir(main.sim, main.fonte)
	arm._mover_item("ovo", true)
	await foto("ui2_05_despensa")
	arm.fechar_menu()
	await process_frame
	var cat: CanvasLayer = preload("res://scripts/ui/catalogo.gd").new()
	main.add_child(cat)
	main.sim.gold = 700
	cat.abrir(main.sim, main.fonte)
	await foto("ui2_06_catalogo")
	cat._pag(1)
	await foto("ui2_06b_catalogo_pag2")
	cat.fechar_menu()
	await process_frame
	var dlg: CanvasLayer = preload("res://scripts/ui/dialogo.gd").new()
	main.add_child(dlg)
	dlg.abrir(main.sim, main.fonte, "teo")
	await create_timer(1.5).timeout
	await foto("ui2_07_dialogo_teo")
	dlg._menu_presentes()
	await foto("ui2_08_dialogo_presentes")
	dlg.queue_free()
	await process_frame
	# propriedade: Roca do leste no degrau 2 (20 canteiros novos), com lavoura e cultivo, ao lado do canteiro original
	main.sim.loc = "fazenda"
	main.sim.prog.melhorias.roca = 2
	main.sim.lay.aplicar_expansoes(2)
	for x in range(22, 27):
		for y in range(13, 17):
			main.sim.soil[Vector2i(x, y)] = {"lavrado": true, "molhado": y % 2 == 0, "cultura": "nabo" if x % 2 == 0 and y >= 15 else "", "idade": 2, "adubado": false}
	main.sim.pos = main.sim._centro(Vector2i(20, 14))
	main.world.redesenhar()
	for i in range(12):
		await process_frame
	await foto("ui2_09_roca_do_leste")
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://captura_ui2.json"))
	quit()
