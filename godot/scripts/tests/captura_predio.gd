extends SceneTree
## Captura de construcoes em cena real (producao 15/12/2026): foca a camera em celulas (foco_camera), sem mover a protagonista.
## xvfb-run -a -s "-screen 0 1170x540x24" godot --path godot --resolution 1170x540 --rendering-driver opengl3 --audio-driver Dummy -s res://scripts/tests/captura_predio.gd -- --saida=/tmp/predios --lista=nome:cx:cy,... [--hora=600] [--clima=sol]
var saida: String = "/tmp/predios"
var lista: String = "casa_galinheiro:20:5"
var hora: float = 600.0
var clima: String = "sol"
var vagas: int = -1     # >=0: forca vagas_galinheiro (mostra o abrigo ampliado)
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
		if a.begins_with("--saida="): saida = a.substr(8)
		if a.begins_with("--lista="): lista = a.substr(8)
		if a.begins_with("--hora="): hora = float(a.substr(7))
		if a.begins_with("--clima="): clima = a.substr(8)
		if a.begins_with("--vagas="): vagas = int(a.substr(8))
	DirAccess.make_dir_recursive_absolute(saida)
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://captura_predio.json"))
	main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	main.save_path = "user://captura_predio.json"
	root.add_child(main)
	await process_frame
	await process_frame
	for c in main.get_children():
		if c.has_method("confirmar"): c.confirmar()
	for i in range(10):
		await process_frame
	for c in main.get_children():
		if c.has_method("avancar"):
			while is_instance_valid(c) and not c.is_queued_for_deletion():
				c.avancar()
	for i in range(20):
		await process_frame
	main.sim.clima_forcado = clima
	main.sim.minute = hora
	if vagas >= 0:
		main.sim.vagas_galinheiro = vagas
	print("PAUSADO ", main.pausado)
	if "--interiores" in OS.get_cmdline_user_args():
		var ids: Array = main.sim.lay.salas.keys()
		ids.append_array(["casa", "aviario"])
		for id in ids:
			var portal: Dictionary = main.sim.lay.portal_sala(String(id))
			if portal.is_empty():
				print("SEM_PORTAL ", id)
				continue
			main.sim.loc = String(id)
			main.sim.pos = main.sim._centro(portal.entrada)
			main.sim.facing = "cima"
			for i in range(40):
				await process_frame
			await foto("int_" + String(id))
		quit(0)
		return
	for item in lista.split(","):
		var p: PackedStringArray = item.split(":")
		if p.size() < 3:
			continue
		main.sim.pos = Vector2(int(p[1]), int(p[2])) * 16.0 + Vector2(8, 8)
		for i in range(150):      # a camera suaviza o deslocamento: sem esperar, o quadro sai no foco anterior
			await process_frame
		await foto(String(p[0]))
	quit(0)
