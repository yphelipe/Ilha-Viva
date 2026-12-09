extends SceneTree
## MM15-A | Caminhada continua na casa do Teo: de fora, pela porta, ate o piso interno e de volta. Passo fixo, sem teletransporte.
## xvfb-run -a -s "-screen 0 1170x540x24" godot --path godot --resolution 1170x540 --rendering-driver opengl3 --audio-driver Dummy -s res://scripts/tests/captura_teo_continuo.gd -- --saida=/tmp/teo --hora=600 --clima=sol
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

func rodar() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--saida="):
			saida = a.substr(8)
		if a.begins_with("--hora="):
			hora = float(a.substr(7))
		if a.begins_with("--clima="):
			clima = a.substr(8)
	DirAccess.make_dir_recursive_absolute(saida)
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://captura_teo_continuo.json"))
	main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	main.save_path = "user://captura_teo_continuo.json"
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
	var entrou: bool = false
	var ult: Vector2 = Vector2.ZERO
	for i in range(400):                 # fase A: da fora ate o primeiro piso (a mesa fecha a coluna da porta)
		passo(Vector2.UP, 0.02)
		n += 1
		if n % cada == 0:
			k += 1
			await foto("a_%02d_entrando" % k)
		if main.sim.loc == "teo" and main.sim.pos_no_mundo() == ult:
			entrou = true
			break
		ult = main.sim.pos_no_mundo()
	await foto("b_00_dentro")
	for i in range(48):                  # fase B: rodeia a mesa pelo leste, vai ate o fogao e a cama
		passo(Vector2.RIGHT, 0.02)
		if i % 16 == 15:
			await foto("b_01_leste_%d" % i)
	for i in range(100):
		passo(Vector2.UP, 0.02)
		if i % 25 == 24:
			await foto("b_02_norte_%d" % i)
	for i in range(60):
		passo(Vector2.LEFT, 0.02)
		if i % 20 == 19:
			await foto("b_03_oeste_%d" % i)
	for i in range(60):                  # volta
		passo(Vector2.DOWN, 0.02)
	var guarda: int = 0
	while main.sim.pos_no_mundo().x > 968.0 and guarda < 200:      # alinha ao centro da coluna da porta (x=2 -> 960..976)
		passo(Vector2.LEFT, 0.02)
		guarda += 1
	await foto("c_00_na_porta")
	n = 0
	k = 0
	for i in range(500):
		passo(Vector2.DOWN, 0.02)
		n += 1
		if n % cada == 0:
			k += 1
			await foto("c_%02d_saindo" % k)
		if main.sim.loc == "fazenda" and main.sim.celula().y >= 12:
			break
	await foto("c_99_fora")
	print("RESULT entrou=", entrou, " salto_max=", maior_salto_cam, " loc_final=", main.sim.loc)
	quit(0)
