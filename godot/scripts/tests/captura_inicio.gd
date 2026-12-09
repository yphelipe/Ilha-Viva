extends SceneTree
## MM16-E: capturas reais do inicio da nova carreira (carta, HUD com 250 moedas, diario com galinheiro vazio, balcao da mercearia).
## xvfb-run -a -s "-screen 0 1170x540x24" godot --path godot --resolution 1170x540 --rendering-driver opengl3 --audio-driver Dummy -s res://scripts/tests/captura_inicio.gd -- --saida=/tmp/inicio
const Defs = preload("res://scripts/sim/defs.gd")
var saida: String = "/tmp/inicio"
var main: Node

func foto(nome: String) -> void:
	for i in range(8):
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_viewport().get_texture().get_image().save_png("%s/%s.png" % [saida, nome])
	print("FOTO ", nome)

func _tela(metodo: String) -> Node:
	for c in main.get_children():
		if c.has_method(metodo):
			return c
	return null

func _init() -> void:
	call_deferred("rodar")

func rodar() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--saida="):
			saida = a.substr(8)
	DirAccess.make_dir_recursive_absolute(saida)
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://captura_inicio.json"))
	main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	main.save_path = "user://captura_inicio.json"
	root.add_child(main)
	await process_frame
	main.sim.clima_forcado = "sol"
	print("INICIO ", main.sim.inicio, " ouro=", main.sim.gold, " galinhas=", main.sim.galinhas)
	for c in main.get_children():
		if c.has_method("confirmar"):
			c.confirmar()
	for i in range(10):
		await process_frame
	await foto("inicio_01_carta")
	for c in main.get_children():
		if c.has_method("avancar"):
			while is_instance_valid(c) and not c.is_queued_for_deletion():
				c.avancar()
	for i in range(20):
		await process_frame
	await foto("inicio_02_hud_dia1")
	main.sim.prog.missoes_ok = ["chegada", "lavrar", "plantar", "regar"]
	main._abrir_menu()
	await process_frame
	var menu: Node = _tela("_ir")
	menu._ir("diario")
	await foto("inicio_03_diario_galinheiro_vazio")
	menu.fechar_menu()
	await process_frame
	main.sim.loc = "mercearia"
	main.sim.pos = main.sim._centro(Vector2i(6, 7))
	main.sim.facing = "cima"
	main.sim.minute = 600.0
	main._abrir_catalogo("mercearia")
	await foto("inicio_04_mercearia_primavera")
	var cat: Node = _tela("_comprar")
	cat._comprar("racao")
	await foto("inicio_05_compra_racao_balcao")
	quit(0)
