extends SceneTree
## MM14-C | Sequencia de fauna: posiciona a protagonista, forca o rebanho a andar e fotografa N quadros (passo de simulacao fixo, sem teletransporte).
## xvfb-run -a -s "-screen 0 1170x540x24" godot --path godot --resolution 1170x540 --rendering-driver opengl3 --audio-driver Dummy -s res://scripts/tests/captura_povoado.gd -- --saida=/tmp/povo --lista=nome:x:y:dir:loc,...
## `loc` opcional (fazenda|casa|<sala>); sem --lista usa as vistas padrao do povoado.
var saida: String = "/tmp/povo"
var lista: String = "campina:68:20:baixo"
var n_fotos: int = 16
var passo: float = 0.5
var hora: float = 600.0
var falhas: int = 0
var permitir_invalida: bool = false
var main: Node

func foto(nome: String) -> void:
	for i in range(10):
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
		if a.begins_with("--lista="):
			lista = a.substr(8)
		if a.begins_with("--hora="):
			hora = float(a.substr(7))
		if a.begins_with("--n="):
			n_fotos = int(a.substr(4))
		if a.begins_with("--passo="):
			passo = float(a.substr(8))
		if a == "--permitir-posicao-invalida":
			permitir_invalida = true
	DirAccess.make_dir_recursive_absolute(saida)
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://captura_povoado.json"))   # sempre partir de jogo novo
	main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	main.save_path = "user://captura_povoado.json"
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
	main.sim.minute = hora
	for item in lista.split(","):
		var p: PackedStringArray = item.split(":")
		var cel := Vector2i(int(p[1]), int(p[2]))
		main.sim.loc = "fazenda"
		main.sim.pos = Vector2(cel * 16) + Vector2(8, 8)
		main.sim.facing = String(p[3])
		for a in main.sim.rebanho.animais:
			a.estado = "andar"
			a.alvo = a.pos
			main.sim.rebanho._novo_alvo(a)
		for k in range(n_fotos):
			for j in range(int(passo / 0.1)):
				main.sim.rebanho.tick(0.1, hora, Vector2(-9999.0, -9999.0))
			var linha: String = ""
			for a in main.sim.rebanho.animais:
				linha += " %s=(%.1f,%.1f %s %s q%d)" % [a.id, a.pos.x, a.pos.y, a.estado, a.facing, main.sim.rebanho.quadro(a)]
			print("T", k, linha)
			await foto("%s_%02d" % [p[0], k])
	quit(0)
