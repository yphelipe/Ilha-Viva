extends SceneTree
## Captura real da pecuaria: zebu leiteiro do celeiro (abordagem, escova, leite pronto). Uso (xvfb):
## godot --path godot --resolution 1170x540 --rendering-driver opengl3 --audio-driver Dummy -s res://scripts/tests/captura_hud.gd -- --saida=/tmp/gado
const Defs = preload("res://scripts/sim/defs.gd")
var saida: String = "/tmp/gado"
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
		DirAccess.remove_absolute(ProjectSettings.globalize_path("user://captura_gado.json" + suf))
	main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	main.save_path = "user://captura_gado.json"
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
	# zebu comprado: celeiro pronto + encomenda + noite; depois o jogador chega ao animal-dono manso
	s.gold = 5000
	s.obras["celeiro"] = {"estado": "pronta", "lote": "sul_a", "pedido": 1, "pronta": 1}
	s.comprar("zebu")
	s.dormir(false)
	s.inv.racao = 6
	s.loc = "fazenda"
	s.tool_idx = Defs.TOOLS.find("mao")
	for i in range(40):
		s.tick_mundo(0.1)
		await process_frame
	var alvo_a: Dictionary = {}
	for a in s.rebanho.donos:
		if bool(a.ativo):
			alvo_a = a
	var c: Vector2i = Vector2i(int(alvo_a.pos.x) / 16, int(alvo_a.pos.y) / 16)
	s.pos = s._centro(c + Vector2i(0, 2))
	s.facing = "cima"
	for i in range(30):
		await process_frame
	await foto("zebu_do_celeiro_abordagem")
	s.usar()   # escovar (alimentada na chegada)
	for i in range(10):
		await process_frame
	await foto("zebu_do_celeiro_escovada")
	s.dormir(false)
	s.loc = "fazenda"
	s.pos = s._centro(c + Vector2i(0, 2))
	s.facing = "cima"
	s.tool_idx = Defs.TOOLS.find("mao")
	for i in range(30):
		await process_frame
	await foto("zebu_do_celeiro_leite_pronto")
	quit()
