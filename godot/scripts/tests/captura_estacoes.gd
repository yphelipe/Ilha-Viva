extends SceneTree
## MM27: mesma câmera, hora e céu nas quatro estações. Uso (xvfb):
## godot --path godot --resolution 1170x540 --rendering-driver opengl3 --audio-driver Dummy -s res://scripts/tests/captura_estacoes.gd -- --saida=/tmp/estacoes
const Defs = preload("res://scripts/sim/defs.gd")
var saida: String = "/tmp/estacoes"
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
		DirAccess.remove_absolute(ProjectSettings.globalize_path("user://captura_estacoes.json" + suf))
	main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	main.save_path = "user://captura_estacoes.json"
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
	s.tool_idx = Defs.TOOLS.find("mao")
	s.minute = 600.0
	for ponto in [
		["folhas",16,20], ["campo", 17,16], ["praca",60,19], ["pomar",19,41],
		["lagoa",30,17], ["lago",108,10], ["fonte",66,9]
	]:
		s.pos = s._centro(Vector2i(ponto[1],ponto[2]))
		s.facing = "dir" if ponto[0] == "lago" else ("baixo" if ponto[0] == "folhas" else "cima")
		for data in [[36,"verao"],[68,"outono"],[91,"inverno"],[113,"degelo"]]:
			s.day = data[0]
			s.minute = 600.0
			s.clima = "sol"
			main.world.redesenhar()
			await foto(ponto[0]+"_"+data[1])
	for aba in ["composto","pesqueiros","voltas","planejar"]:
		s.day = 68 if aba=="composto" else 91
		main.world.redesenhar()
		for i in 5:
			await process_frame
		main._abrir_menu()
		var menu = main.get_child(-1)
		menu._ir(aba)
		await create_timer(0.45).timeout
		await foto(aba)
		menu.fechar_menu()
		await process_frame
	main.set_process(false)
	for canal in main.audio.get_children():
		if canal is AudioStreamPlayer:
			canal.stop()
	await create_timer(0.35).timeout
	main.queue_free()
	await process_frame
	await process_frame
	print("ESTACOES_CAPTURA_OK")
	quit()
