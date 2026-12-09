extends SceneTree
## MM16-A | Interior SEPARADO do Teo: de fora, pela porta, troca de area (fade), caminhada dentro e saida. Passo fixo, sem teletransporte. Passo fixo, sem teletransporte.
## xvfb-run -a -s "-screen 0 1170x540x24" godot --path godot --resolution 1170x540 --rendering-driver opengl3 --audio-driver Dummy -s res://scripts/tests/captura_teo_separado.gd -- --saida=/tmp/teo --hora=600 --clima=sol
var saida: String = "/tmp/teo"
var hora: float = 600.0
var clima: String = "sol"
var cada: int = 6
var main: Node
var maior_salto_cam: float = 0.0
var cam_ant: Vector2 = Vector2.ZERO

func foto(nome: String) -> void:
	for i in range(4):
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_viewport().get_texture().get_image().save_png("%s/%s.png" % [saida, nome])
	print("FOTO ", nome, " loc=", main.sim.loc, " cel=", main.sim.celula(), " pos=", main.sim.pos_no_mundo())

func passo(dir: Vector2, dt: float) -> void:
	var antes: Vector2 = main.sim.pos_no_mundo()
	main.sim.mover(dir, dt)
	if main.sim.loc != main._loc_vista:
		main._loc_vista = main.sim.loc
		main.world.mostrar_local(main.sim.loc)
	main.world.marcar_andando(dir != Vector2.ZERO)
	main.world.atualizar(dt)
	var d: float = antes.distance_to(main.sim.pos_no_mundo())
	if d > 1.5:
		print("SALTO ", d)
		maior_salto_cam = maxf(maior_salto_cam, d)

func _init() -> void:
	call_deferred("rodar")

func ate(dir: Vector2, alvo: float, eixo: String, nome: String, tick: int) -> void:
	var guarda: int = 0
	while guarda < 400:
		var v: float = main.sim.pos.x if eixo == "x" else main.sim.pos.y
		if (dir.x + dir.y > 0.0 and v >= alvo) or (dir.x + dir.y < 0.0 and v <= alvo):
			return
		passo(dir, 0.02)
		guarda += 1
		if tick > 0 and guarda % tick == 0:
			await foto("%s_%03d" % [nome, guarda])

func rodar() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--saida="):
			saida = a.substr(8)
		if a.begins_with("--hora="):
			hora = float(a.substr(7))
		if a.begins_with("--clima="):
			clima = a.substr(8)
	DirAccess.make_dir_recursive_absolute(saida)
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://captura_teo_separado.json"))
	main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	main.save_path = "user://captura_teo_separado.json"
	root.add_child(main)
	await process_frame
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
	main.sim.clima_forcado = clima
	main.sim.clima = clima
	main.sim.minute = hora
	main.pausado = true
	main.sim.pos = preload("res://scripts/sim/farm_sim.gd")._centro(Vector2i(60, 13))
	main.sim.facing = "cima"
	main.world.mostrar_local(main.sim.loc)
	main.world.atualizar(0.0)
	await foto("a_00_fora")
	var n: int = 0
	var k: int = 0
	for i in range(200):                       # fase A: da calcada ate cruzar a porta
		passo(Vector2.UP, 0.02)
		n += 1
		if main.sim.loc == "teo":
			break
	await foto("b_00_entrada_fade")
	for i in range(8):
		await process_frame
	await foto("b_01_dentro")
	await ate(Vector2.RIGHT, 122.0, "x", "c_leste", 0)
	await ate(Vector2.UP, 72.0, "y", "c_norte", 0)
	await foto("c_99_junto_ao_cesto")
	await ate(Vector2.DOWN, 126.0, "y", "d_sul", 0)
	await ate(Vector2.LEFT, 72.0, "x", "d_oeste", 0)
	await foto("d_99_ante_a_porta")
	for i in range(300):
		passo(Vector2.DOWN, 0.02)
		if main.sim.loc == "fazenda":
			break
	await foto("e_00_saida_fade")
	for i in range(12):
		await process_frame
	await foto("e_99_fora")
	print("RESULT loc_final=", main.sim.loc, " salto_max_cam=", maior_salto_cam)
	quit(0)
