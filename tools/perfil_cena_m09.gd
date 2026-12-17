extends SceneTree
## Comparar revisões já importadas em processos separados com a mesma janela:
## godot --path godot --resolution 1170x540 --disable-vsync --audio-driver Dummy \
##     -s ../tools/perfil_cena_m09.gd -- --novo
## --abertura encerra após o primeiro quadro. --terreno compara pixels antes/depois.
## As medidas são da cena em desktop, sem inicialização do sistema nem do motor.

func _init() -> void:
	call_deferred("medir")

func medir() -> void:
	var args := OS.get_cmdline_user_args()
	assert("--novo" in args)
	seed(909)
	if "--terreno" in args:
		terreno()
		quit()
		return
	var inicio := Time.get_ticks_usec()
	var jogo = load("res://scenes/main.tscn").instantiate()
	jogo.save_path = "user://perfil_cena_m09_%d.json" % OS.get_process_id()
	root.add_child(jogo)
	jogo.set_process(false)
	jogo._process(0.0)
	await RenderingServer.frame_post_draw
	print("ABERTURA_MS ", (Time.get_ticks_usec() - inicio) * 0.001)
	if "--abertura" not in args:
		# Passo fixo mantém hora e estado do mundo iguais nos três ensaios.
		var quadros := []
		var processos := []
		for i in 180:
			var t := Time.get_ticks_usec()
			jogo._process(1.0 / 60.0)
			var fim := Time.get_ticks_usec()
			await RenderingServer.frame_post_draw
			if i >= 60:
				quadros.append((Time.get_ticks_usec() - t) * 0.001)
				processos.append((fim - t) * 0.001)
		print("QUADROS_MS ", resumo(quadros))
		print("PROCESS_MS ", resumo(processos))
		print("CHAMADAS ", Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
	await preload("encerrar_m08.gd").liberar(jogo)
	quit()

func terreno() -> void:
	var sim = load("res://scripts/sim/farm_sim.gd").new()
	var mundo = load("res://scripts/world/world_view.gd").new()
	mundo.sim = sim
	var tempos := []
	for nivel in 3:
		sim.lay.aplicar_expansoes(nivel)
		var controle := ""
		for i in 7:
			var inicio := Time.get_ticks_usec()
			var tx: Texture2D = mundo._compoe_grama(sim.lay)
			var duracao := (Time.get_ticks_usec() - inicio) * 0.001
			var hash := HashingContext.new()
			hash.start(HashingContext.HASH_SHA256)
			hash.update(tx.get_image().get_data())
			var sha := hash.finish().hex_encode()
			if i == 0:
				controle = sha
				print("TERRENO ", nivel, " ", tx.get_size(), " ", sha)
			else:
				assert(sha == controle)
				tempos.append(duracao)
	mundo.free()
	print("RECOMPOSICAO_MS ", resumo(tempos))

func resumo(valores: Array) -> Dictionary:
	valores.sort()
	var n := valores.size()
	return {"n": n, "mediana": (valores[n / 2] + valores[(n - 1) / 2]) * 0.5,
		"p95": valores[ceili(n * 0.95) - 1]}
