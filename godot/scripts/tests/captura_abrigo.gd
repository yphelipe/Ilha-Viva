extends SceneTree
## Captura real da pecuaria: zebu leiteiro do celeiro (abordagem, escova, leite pronto). Uso (xvfb):
## godot --path godot --resolution 1170x540 --rendering-driver opengl3 --audio-driver Dummy -s res://scripts/tests/captura_hud.gd -- --saida=/tmp/abrigo
const Defs = preload("res://scripts/sim/defs.gd")
var saida: String = "/tmp/abrigo"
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
		DirAccess.remove_absolute(ProjectSettings.globalize_path("user://captura_abrigo.json" + suf))
	main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	main.save_path = "user://captura_abrigo.json"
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
	s.gold = 5000
	s.obras["celeiro"] = {"estado": "pronta", "lote": "sul_a", "pedido": 1, "pronta": 1}
	s.comprar("zebu")
	s.dormir(false)
	s.loc = "fazenda"
	s.tool_idx = Defs.TOOLS.find("mao")
	var dono: Dictionary = {}
	for a in s.rebanho.donos:
		if bool(a.ativo):
			dono = a
	s.pos = s._centro(Vector2i(9, 36))
	s.facing = "cima"
	s.minute = 1290.0
	var n: int = 0
	var fotos: Array = []
	while n < 1400:
		s.minute = 1290.0
		s.tick_mundo(0.25)
		n += 1
		if n % 2 == 0:
			await process_frame
		var c: Vector2i = Vector2i(floori(float(dono.pos.x) / 16.0), floori(float(dono.pos.y) / 16.0))
		if n % 200 == 0:
			print("t=%ds zebu em %s estado=%s" % [n / 4, c, dono.estado])
		if c.y >= 31 and not fotos.has("chegando") and absf(c.x - 9) < 14:
			fotos.append("chegando")
			await foto("zebu_rumo_ao_celeiro")
		if s.rebanho.pontos_abrigo.has(c):
			break
	for i in range(30):
		await process_frame
	await foto("zebu_abrigado_no_celeiro")
	print("ABRIGO_CAPTURA chegou=%s passos=%d" % [s.rebanho.pontos_abrigo.has(Vector2i(floori(float(dono.pos.x) / 16.0), floori(float(dono.pos.y) / 16.0))), n])
	quit()
