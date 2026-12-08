extends SceneTree
## Feira sazonal em cena real: aviso da manha, Diario com a proxima feira e a caixa de remessa com precos de feira.
## xvfb-run -a -s "-screen 0 1170x540x24" godot --path godot --resolution 1170x540 --rendering-driver opengl3 --audio-driver Dummy -s res://scripts/tests/captura_feira.gd -- --saida=/tmp/feira
const Defs = preload("res://scripts/sim/defs.gd")
var saida: String = "/tmp/feira"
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
	main.save_path = "user://captura_feira.json"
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
	main.sim.day = 12
	main.sim.inv.nabo = 6
	main.sim.inv.flor = 3
	main.sim.inv.ovo = 8
	main.sim.inv.truta = 2
	main.sim.dormir(false)
	main._novo_dia()
	await foto("feira_01_aviso_da_manha")
	main._abrir_menu()
	await process_frame
	var menu: Node = _tela("_ir")
	menu._ir("diario")
	await foto("feira_02_diario_proxima_feira")
	menu.fechar_menu()
	await process_frame
	var rem: CanvasLayer = preload("res://scripts/ui/remessa.gd").new()
	main.add_child(rem)
	main.sim.loc = "fazenda"
	main.sim.pos = main.sim._centro(Vector2i(int(main.sim.lay.remessa[0]), int(main.sim.lay.remessa[1]) + 1)) if "remessa" in main.sim.lay else main.sim.pos
	rem.abrir(main.sim, main.fonte)
	await foto("feira_03_remessa_precos")
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://captura_feira.json"))
	quit()
