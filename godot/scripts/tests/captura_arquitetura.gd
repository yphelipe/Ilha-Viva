extends SceneTree
## Capturas da cena real (casa_d + galinheiro) para comparacao lado a lado, antes/depois. Uso (xvfb):
## godot --path godot --resolution 1170x540 --rendering-driver opengl3 --audio-driver Dummy -s res://scripts/tests/captura_arquitetura.gd -- --saida=/tmp/arq
var saida: String = "/tmp/arq"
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
		DirAccess.remove_absolute(ProjectSettings.globalize_path("user://captura_arq.json" + suf))
	main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	main.save_path = "user://captura_arq.json"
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
	s.minute = 600.0
	main.pausado = true
	# 1) diante da porta do galinheiro; 2) entre casa e galinheiro (as duas construcoes no mesmo quadro); 3) o terreiro das galinhas
	var pontos: Array = [["porta_galinheiro", Vector2(18 * 16 + 8, 9 * 16 + 4)], ["casa_e_galinheiro", Vector2(12 * 16, 10 * 16)], ["terreiro", Vector2(22 * 16, 10 * 16)]]
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--pontos="):              # nome:x:y;nome:x:y (celulas)
			pontos = []
			for t in a.substr(9).split(";"):
				var q: PackedStringArray = t.split(":")
				pontos.append([q[0], Vector2(float(q[1]) * 16.0, float(q[2]) * 16.0)])
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--composto="):            # MM11: vazia | ativa | pronta (estado persistente da compostagem)
			var est: String = a.substr(11)
			s.composto = {"cama": 0, "residuos": 0, "noites": 2 if est == "ativa" else 0, "pronto": 2 if est == "pronta" else 0}
		if a.begins_with("--irrig="):               # MM11: cheio | vazio (rede de gotejo comprada)
			s.prog.melhorias.irrigacao = 1
			s.irrigacao.agua = 24 if a.substr(8) == "cheio" else 0
		if a.begins_with("--zoom="):
			main.world.camera.zoom = Vector2(float(a.substr(7)), float(a.substr(7)))
	for par in pontos:
		for i in range(4):
			s.pos = par[1]
			s.facing = "cima"
			main.world.atualizar(0.1)
			await process_frame
		await foto(String(par[0]))
	print("ARQ_CAPTURA_OK")
	quit(0)
