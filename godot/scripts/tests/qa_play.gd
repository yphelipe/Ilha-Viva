extends Node
## QA em cena real (nao headless): joga a fatia por codigo (mesmas rotinas do jogador: mover/usar/dormir/salvar/recarregar),
## captura telas e imprime PASS/FAIL. Uso: godot --path godot -- --qa --qa-out=<pasta>
const FarmSim = preload("res://scripts/sim/farm_sim.gd")
const Art = preload("res://scripts/art.gd")
var main: Node
var saida: String = "/tmp/qa"
var falhas: int = 0

func _arg(prefixo: String, padrao: String) -> String:
	for a in OS.get_cmdline_user_args():
		if a.begins_with(prefixo):
			return a.substr(prefixo.length())
	return padrao

func ok(c: bool, nome: String) -> void:
	print(("PASS " if c else "FAIL ") + nome)
	if not c:
		falhas += 1

func quadros(n: int) -> void:
	for i in n:
		await get_tree().process_frame

func foto(nome: String) -> void:
	await quadros(3)
	await RenderingServer.frame_post_draw
	var img: Image = get_viewport().get_texture().get_image()
	img.save_png("%s/%s.png" % [saida, nome])
	print("FOTO ", nome, " ", img.get_size())

func ir(c: Vector2i) -> void:
	main.sim.pos = Vector2(c.x * 16 + 8, c.y * 16 + 14)

func rodar(m: Node) -> void:
	main = m
	saida = _arg("--qa-out=", "/tmp/qa")
	DirAccess.make_dir_recursive_absolute(saida)
	var sim: RefCounted = main.sim
	await quadros(5)
	ir(Vector2i(sim.lay.spawn.x, sim.lay.spawn.y))
	await foto("01_inicio")
	# lavrar 3x2, plantar, regar
	var alvo0: Vector2i = sim.alvo()
	sim.tool_idx = 0
	var lavrados: int = 0
	for dx in range(0, 3):
		for dy in range(0, 2):
			var c: Vector2i = Vector2i(10 + dx, 12 + dy)
			if sim.lay.terreno(c) == "f":
				ir(Vector2i(c.x, c.y - 1))
				sim.facing = "baixo"
				var r: Dictionary = sim.usar()
				if r.ok:
					lavrados += 1
	ok(lavrados > 0, "lavrou %d celulas" % lavrados)
	for c in sim.soil.keys():
		if sim.soil[c].lavrado:
			ir(Vector2i(c.x, c.y - 1)); sim.facing = "baixo"
			sim.tool_idx = 2; ok(sim.usar().ok, "plantou")
			sim.tool_idx = 1; sim.usar()
	main.world.redesenhar()
	await foto("02_campo")
	await foto("02b_campo_regado")
	# crescimento: 4 dias dormindo (regando todo dia) para ver os estagios
	for d in range(3):
		sim.dormir(false)
		for c in sim.soil.keys():
			if sim.soil[c].lavrado:
				ir(Vector2i(c.x, c.y - 1)); sim.facing = "baixo"; sim.tool_idx = 1; sim.usar()
		sim.loc = "fazenda"
		main.world.redesenhar()
		await foto("03_dia%d" % (sim.day))
	ir(Vector2i(18, 8)); sim.facing = "cima"
	main.world.camera.position = sim.pos
	await foto("04_galinheiro")
	ir(Vector2i(19, 17)); sim.facing = "baixo"
	await foto("04b_cerca_porteira")
	# animacoes de ferramenta em cena (meio do movimento) nas 4 direcoes
	sim.loc = "fazenda"
	main.world.mostrar_local("fazenda")
	ir(Vector2i(10, 15))
	for a in ["hoe", "water", "harvest"]:
		for dirn in ["baixo", "cima", "dir", "esq"]:
			sim.facing = dirn
			main.world.tocar_acao(a)
			await get_tree().create_timer(0.22).timeout
			await foto("anim_%s_%s" % [a, dirn])
			await get_tree().create_timer(0.5).timeout
	sim.loc = "casa"; sim.pos = sim.pos.round()
	ir(Vector2i(4, 5)); main.world.mostrar_local("casa")
	await foto("05_interior")
	var salvou: bool = sim.salvar("user://qa_save.json")
	ok(salvou, "salvou")
	var s2: RefCounted = FarmSim.new()
	ok(s2.carregar("user://qa_save.json") == "", "recarregou")
	ok(s2.day == sim.day and s2.soil.size() == sim.soil.size(), "estado identico apos recarregar")
	var faltando: Array = Art.faltando
	print("ARTE_FALTANDO ", faltando.size(), " ", faltando.slice(0, 40))
	ok(faltando.is_empty(), "nenhuma arte faltando")
	print("QA_FIM falhas=", falhas)
	get_tree().quit(1 if falhas > 0 else 0)
