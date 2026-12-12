extends SceneTree
## Metricas de linha de base (Linux/xvfb, NAO e aparelho): boot, frametime ocioso/andando, memoria e vazamento de nos/objetos ao abrir e fechar telas 25x.
## Orcamentos folgados de proposito: o objetivo e pegar regressao grossa e vazamento, nao medir o S23.
var checks: int = 0
var falhas: int = 0
var main: Node

func check(c: bool, m: String) -> void:
	checks += 1
	if not c:
		falhas += 1
		push_error("FALHA: " + m)

func _init() -> void:
	call_deferred("rodar")

func _frames(n: int, vetor: Vector2 = Vector2.ZERO) -> Array:
	var tempos: Array = []
	for i in range(n):
		if main.touch != null:
			main.touch.vetor = vetor
		var t0: int = Time.get_ticks_usec()
		await process_frame
		tempos.append(float(Time.get_ticks_usec() - t0) / 1000.0)
	return tempos

func _p(a: Array, q: float) -> float:
	var b: Array = a.duplicate()
	b.sort()
	return float(b[int(float(b.size() - 1) * q)])

func rodar() -> void:
	create_timer(150.0).timeout.connect(func() -> void:
		push_error("FALHA: perf_tests excedeu 150 s")
		quit(2))
	for suf in ["", ".tmp"]:                           # resto de execucao interrompida faria o jogo abrir o titulo em vez da criacao
		DirAccess.remove_absolute(ProjectSettings.globalize_path("user://perf_save.json" + suf))
	var t_boot: int = Time.get_ticks_msec()
	main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	main.save_path = "user://perf_save.json"
	root.add_child(main)
	await process_frame
	await process_frame
	for c in main.get_children():                      # sem save, o jogo abre a criacao: confirma com os nomes padrao
		if c.has_method("confirmar"):
			c.confirmar()
	await process_frame
	var intro: Node = null
	for c in main.get_children():                      # a introducao (carta do tio) abre apos a criacao e pausa o jogo
		if c.has_method("avancar"):
			intro = c
	check(intro != null and main.pausado and not ("intro" in main.sim.prog.historia_vista), "apos a criacao abre a introducao, pausada e AINDA NAO marcada como vista")
	# interrupcao: o app fecha com a carta aberta; o save no disco reabre a carta (a protecao do save nao some)
	var interrompido: RefCounted = main.sim.get_script().new()
	check(interrompido.carregar("user://perf_save.json") == "" and not ("intro" in interrompido.prog.historia_vista), "retomada apos interrupcao: a carta ainda esta pendente no save")
	var paginas: int = 0
	while intro != null and is_instance_valid(intro) and not intro.is_queued_for_deletion() and paginas < 10:
		intro.avancar()
		paginas += 1
	await process_frame
	# Na recuperação há uma página extra que explica o galinheiro vazio.
	var esperadas := 4 if main.sim.inicio == "classico" else 5
	check(paginas == esperadas, "introdução fecha na última página (%d de %d)" % [paginas, esperadas])
	check("intro" in main.sim.prog.historia_vista and main.sim.prog.historia_vista.count("intro") == 1, "ao fechar a carta o marco e gravado uma unica vez")
	var concluido: RefCounted = main.sim.get_script().new()
	check(concluido.carregar("user://perf_save.json") == "" and "intro" in concluido.prog.historia_vista, "o save apos fechar guarda a introducao como vista")
	await process_frame
	check(main.cena != null and main.pausado, "H1-C5: depois da carta entra a cena animada da chegada (jogo congelado)")
	main.cena.pular()
	await process_frame
	check(main._sessao_pronta and not main.pausado and main.cena == null, "apos a criacao o jogo esta em andamento")
	var boot_ms: float = float(Time.get_ticks_msec() - t_boot)
	main.sim.clima_forcado = "sol"
	for i in range(30):
		await process_frame
	print("PERF_STEP boot ok")
	var ocioso: Array = await _frames(300)
	print("PERF_STEP ocioso ok")
	var andando: Array = await _frames(300, Vector2(0.7, 0.4))
	main.touch.vetor = Vector2.ZERO
	print("PERF_STEP andando ok")
	var mem_mb: float = float(Performance.get_monitor(Performance.MEMORY_STATIC)) / 1048576.0
	var tex_mb: float = float(Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED)) / 1048576.0
	var draws: float = float(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
	print("PERF boot_ms=%.0f ocioso_media_ms=%.2f ocioso_p95_ms=%.2f andando_media_ms=%.2f andando_p95_ms=%.2f mem_estatica_mb=%.1f texturas_mb=%.1f draw_calls=%.0f nos=%d" % [boot_ms, _avg(ocioso), _p(ocioso, 0.95), _avg(andando), _p(andando, 0.95), mem_mb, tex_mb, draws, int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))])
	check(boot_ms < 15000.0, "boot ate o primeiro quadro < 15 s (%.0f ms)" % boot_ms)
	check(_p(ocioso, 0.95) < 100.0 and _p(andando, 0.95) < 100.0, "p95 de frametime < 100 ms no render por software")
	check(mem_mb < 400.0, "memoria estatica < 400 MB (%.1f)" % mem_mb)
	check(draws < 450.0, "chamadas de desenho < 450 (grama base composta em 1 textura; eram ~561) (%.0f)" % draws)
	check(tex_mb < 128.0, "memoria de texturas < 128 MB (%.1f)" % tex_mb)
	# vazamento: abre/fecha cada tela 25x; nos e objetos devem voltar ao patamar inicial
	for t in range(3):
		await process_frame
	var nos0: int = int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
	var obj0: int = int(Performance.get_monitor(Performance.OBJECT_COUNT))
	for i in range(25):
		main.sim.inv.nabo = 2
		main._abrir_menu()
		await process_frame
		var m: Node = main.get_children().filter(func(c: Node) -> bool: return c.has_method("_mochila"))[0]
		for aba in ["mapa", "pericias", "amigos", "opcoes", "mochila"]:
			m._ir(aba)
			await process_frame
		m.fechar_menu()
		await process_frame
		main._abrir_dialogo("teo")
		await process_frame
		var d: Node = main.get_children().filter(func(c: Node) -> bool: return c.has_method("_menu_presentes"))[0]
		d._menu_presentes()
		await process_frame
		d.fechar_menu()
		await process_frame
		main._abrir_catalogo()
		await process_frame
		var c: Node = main.get_children().filter(func(c2: Node) -> bool: return c2.has_method("_comprar"))[0]
		c.fechar_menu()
		await process_frame
	for t in range(5):
		await process_frame
	var nos1: int = int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
	var obj1: int = int(Performance.get_monitor(Performance.OBJECT_COUNT))
	print("PERF vazamento nos %d -> %d, objetos %d -> %d" % [nos0, nos1, obj0, obj1])
	check(nos1 - nos0 <= 3, "abrir/fechar menu, dialogo e catalogo 25x nao vaza nos (%d -> %d)" % [nos0, nos1])
	check(obj1 - obj0 <= 60, "nem objetos (%d -> %d)" % [obj0, obj1])
	check(not main.pausado, "jogo despausado ao final")
	# log aparado: milhares de acoes nao fazem a lista crescer sem limite
	for i in range(900):
		main.sim.log.append("lavrar")
	await process_frame
	check(main.sim.log.size() <= 450, "log de eventos e aparado (%d)" % main.sim.log.size())
	main.queue_free()
	await process_frame
	await create_timer(0.3).timeout   # thread de audio solta os playbacks de forma assincrona
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://perf_save.json"))
	if falhas > 0:
		print("PERF_FALHAS=%d" % falhas)
		quit(1)
	else:
		print("PERF_TESTES_OK")
		quit(0)

func _avg(a: Array) -> float:
	var s: float = 0.0
	for v in a:
		s += float(v)
	return s / float(maxi(1, a.size()))
