extends Node
## QA em cena real (nao headless): joga a fatia por codigo (mesmas rotinas do jogador: mover/usar/dormir/salvar/recarregar),
## captura telas e imprime PASS/FAIL. Uso: godot --path godot -- --qa --qa-out=<pasta>
const FarmSim = preload("res://scripts/sim/farm_sim.gd")
const Art = preload("res://scripts/art.gd")
const Defs = preload("res://scripts/sim/defs.gd")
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
	# SOMENTE para fotos de animacao/ambiente em posicao fixa; a circulacao e provada por caminhar().
	main.sim.pos = Vector2(c.x * 16 + 8, c.y * 16 + 14)

func rota(alvo: Vector2i) -> Array:
	var s: RefCounted = main.sim
	var ini: Vector2i = s.celula()
	var fila: Array[Vector2i] = [ini]
	var pais: Dictionary = {ini: ini}
	var cur: int = 0
	while cur < fila.size() and not pais.has(alvo):
		var c: Vector2i = fila[cur]
		cur += 1
		for d in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			var v: Vector2i = c + d
			if pais.has(v) or s.bloqueada(v):
				continue
			if v != alvo and s.loc == "fazenda" and s.lay.gatilho(v).get("tipo", "") == "entrar_casa":
				continue
			if v != alvo and s.loc == "casa" and s.lay.sala_saida(v):
				continue
			pais[v] = c
			fila.append(v)
	if not pais.has(alvo):
		return []
	var cam: Array = []
	var q: Vector2i = alvo
	while q != ini:
		cam.push_front(q)
		q = pais[q]
	return cam

## Caminha de verdade pelo MESMO canal do joystick (touch.vetor): o jogo (main._process) move, anima e atualiza camera. Devolve true se chegou.
var passos_reais: int = 0
var distancia_andada: float = 0.0
func caminhar(c: Vector2i, local_final: String = "") -> bool:
	var s: RefCounted = main.sim
	var origem: String = s.loc
	var trajeto: Array = rota(c)
	if trajeto.is_empty() and s.celula() != c:
		main.touch.vetor = Vector2.ZERO
		return false
	for etapa in trajeto:
		var fim: Vector2 = FarmSim._centro(etapa)
		var parado: int = 0
		for i in range(240):
			if s.loc != origem:
				main.touch.vetor = Vector2.ZERO
				await quadros(2)
				return local_final == "" or s.loc == local_final
			var d: Vector2 = fim - s.pos
			if d.length() < 0.8:
				break
			var antes: Vector2 = s.pos
			var dt: float = maxf(get_process_delta_time(), 0.001)
			main.touch.vetor = d.normalized() * minf(1.0, d.length() / (70.0 * dt))
			await get_tree().process_frame
			distancia_andada += antes.distance_to(s.pos)
			passos_reais += 1
			if not s._pe_livre(s.pos):
				falhas += 1
				print("FAIL pe dentro de colisor em ", s.pos)
			parado = parado + 1 if s.pos.distance_to(antes) < 0.01 else 0
			if parado > 20:
				main.touch.vetor = Vector2.ZERO
				print("FAIL travado a caminho de ", etapa, " em ", s.pos)
				return false
	main.touch.vetor = Vector2.ZERO
	await quadros(2)
	return local_final == "" or s.loc == local_final

## Vira para a direcao como o jogador faria: empurra o joystick por um quadro na direcao (o motor so conta movimento se andou).
func virar(d: String) -> void:
	var v: Vector2 = Vector2(Defs.DIRS[d])
	main.touch.vetor = v * 0.02
	await get_tree().process_frame
	main.touch.vetor = Vector2.ZERO
	await get_tree().process_frame

func usar_ferramenta(i: int, esperar: float = 0.7) -> Dictionary:
	main._selecionar_ferramenta(i)
	var antes: int = main.sim.log.size()
	var ctx: Dictionary = main.sim.contexto()
	main._agir()
	await get_tree().create_timer(esperar).timeout
	return {"ctx": ctx, "ok": main.sim.log.size() > antes}

func meio_dia() -> void:
	main.sim.minute = 10.0 * 60.0     # apresentacao: fotos comparaveis (luz do dia), nao afeta a prova de circulacao

func rodar(m: Node) -> void:
	main = m
	saida = _arg("--qa-out=", "/tmp/qa")
	DirAccess.make_dir_recursive_absolute(saida)
	var sim: RefCounted = main.sim
	sim.clima_forcado = "sol"
	await quadros(5)
	meio_dia()
	await foto("01_inicio")
	main.world.camera.zoom = Vector2(0.72, 0.72)
	await foto("00_mapa_geral")
	main.world.camera.zoom = Vector2.ONE
	# ---- dia 1 jogado de verdade: lavrar 3x2 no canteiro, plantar, regar (cada celula: anda ate ao lado, vira, usa a ferramenta com anim)
	var lavrados: int = 0
	var celulas: Array = []
	for dx in range(0, 3):
		for dy in range(0, 2):
			celulas.append(Vector2i(10 + dx, 12 + dy))
	for fase in [["enxada", 0], ["sementes", 2], ["regador", 1]]:
		for c in celulas:
			var base: Vector2i = Vector2i(c.x, c.y - 1) if c.y == 12 else Vector2i(c.x, c.y + 1)
			ok(await caminhar(base, "fazenda"), "anda ate %s para %s" % [str(base), fase[0]])
			await virar("baixo" if c.y == 12 else "cima")
			var r: Dictionary = await usar_ferramenta(fase[1])
			if fase[0] == "enxada" and r.ok:
				lavrados += 1
			ok(r.ok, "%s em %s (ctx %s)" % [fase[0], str(c), str(r.ctx.get("tipo", ""))])
	ok(lavrados == celulas.size(), "lavrou %d/%d celulas" % [lavrados, celulas.size()])
	ok(passos_reais > 150 and distancia_andada > 100.0, "caminhada real: %d quadros, %.0f px" % [passos_reais, distancia_andada])
	main.world.redesenhar()
	meio_dia()
	await foto("02_campo")
	# ---- ir dormir: porta da casa, cama (andando), dormir; sair pela porta; deve ser dia 2 com 1 dia de crescimento
	ok(await caminhar(Vector2i(7, 7), "casa"), "entra na casa pela porta")
	meio_dia()
	await foto("05_interior")
	ok(await caminhar(Vector2i(3, 6), "casa"), "chega ao pe da cama")
	await virar("cima")
	var dormiu: Dictionary = await usar_ferramenta(3)
	ok(sim.day == 2 and sim.loc == "casa", "dormiu: dia 2 (%s)" % sim.data_texto())
	ok(await caminhar(Vector2i(8, 11), "fazenda"), "sai pela porta")
	for c in celulas:
		ok(int(sim.soil.get(c, {}).get("idade", -1)) == 1, "cultura %s cresceu 1 dia" % str(c))
	# ---- galinheiro: ovos (ja prontos), depois racao; so alimentadas botam
	ok(await caminhar(Vector2i(18, 8), "fazenda"), "anda ate a porta do galinheiro")
	await virar("cima")
	meio_dia()
	await foto("04_galinheiro")
	var ovos: Dictionary = await usar_ferramenta(3)
	ok(ovos.ctx.get("tipo", "") == "ovos" and sim.inv.ovo == 2, "pegou 2 ovos (ctx %s)" % str(ovos.ctx.get("tipo", "")))
	var rac: Dictionary = await usar_ferramenta(3)
	ok(rac.ctx.get("tipo", "") == "alimentar" and sim.alimentadas == 2 and sim.inv.racao == 4, "deu racao as 2 galinhas")
	# ---- estrada inteira a pe ate a placa (catalogo): passa pela porteira, 20+ tiles
	var antes_px: float = distancia_andada
	ok(await caminhar(Vector2i(38, 19), "fazenda"), "anda pela porteira e pela estrada ate a placa")
	ok(distancia_andada - antes_px > 300.0, "trajeto longo percorrido: %.0f px" % (distancia_andada - antes_px))
	await virar("cima")
	ok(sim.contexto().tipo == "catalogo", "de frente para a placa: catalogo")
	main._agir()
	await quadros(4)
	ok(main.pausado, "menu do catalogo abriu e pausou o jogo")
	meio_dia_nao_pausa()
	await foto("20_catalogo")
	var cat: Node = null
	for ch in main.get_children():
		if ch.has_method("fechar_menu"):
			cat = ch
	ok(cat != null and cat.botoes.size() == 4, "catalogo com 4 itens")
	var ouro0: int = sim.gold
	var ev: InputEventScreenTouch = InputEventScreenTouch.new()
	ev.pressed = true
	ev.index = 0
	cat.botoes[1].gui_input.emit(ev)      # racao pelo caminho de TOQUE nativo
	await quadros(2)
	ok(sim.gold == ouro0 - 24 and int(sim.entregas.get("racao", 0)) == 6, "toque comprou racao: -24 moedas, entrega pendente")
	await foto("21_catalogo_compra")
	cat.fechar_menu()
	await quadros(3)
	ok(not main.pausado, "fechar devolve o jogo")
	# ---- voltar para casa andando, dormir; a entrega chega
	ok(await caminhar(Vector2i(7, 7), "casa"), "volta para casa andando")
	ok(await caminhar(Vector2i(3, 6), "casa"), "pe da cama")
	await virar("cima")
	await usar_ferramenta(3)
	ok(sim.day == 3 and sim.inv.racao == 10 and sim.entregas.is_empty(), "dia 3: racao entregue (inv %d)" % sim.inv.racao)
	ok(await caminhar(Vector2i(8, 11), "fazenda"), "sai de casa")
	# ---- crescimento ate os 4 estagios (estado, nao circulacao): dormir com regas
	for d in range(2):
		for c in sim.soil.keys():
			sim.soil[c].molhado = true
		sim.dormir(false)
		sim.loc = "fazenda"
	for c in sim.soil.keys():
		sim.soil[c].molhado = true
	sim.dormir(false)
	sim.loc = "fazenda"
	sim.pos = FarmSim._centro(Vector2i(11, 11))
	main.world.redesenhar()
	meio_dia()
	await foto("03_colheita")
	# ---- estacoes e clima (apresentacao de estados): mesma posicao, mesmo horario
	var galeria := [["10_primavera_sol", 5, "sol"], ["11_primavera_chuva", 6, "chuva"], ["12_verao", 40, "sol"], ["13_outono", 70, "nublado"], ["14_inverno_neve", 100, "neve"]]
	for g in galeria:
		sim.day = g[1]; sim.clima_forcado = g[2]; sim.clima = g[2]
		meio_dia()
		await quadros(4)
		await foto(String(g[0]))
	sim.day = 100; sim.clima_forcado = "sol"; sim.clima = "sol"
	meio_dia()
	await foto("15_inverno_sol")
	sim.day = 6; sim.clima_forcado = "sol"; sim.clima = "sol"
	# ---- animacoes de ferramenta em cena nas 4 direcoes (posicao fixa de proposito: o alvo e a animacao)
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
	var salvou: bool = sim.salvar("user://qa_save.json")
	ok(salvou, "salvou")
	var s2: RefCounted = FarmSim.new()
	ok(s2.carregar("user://qa_save.json") == "", "recarregou")
	ok(s2.day == sim.day and s2.soil.size() == sim.soil.size() and s2.inv.racao == sim.inv.racao, "estado identico apos recarregar")
	var faltando: Array = Art.faltando
	print("ARTE_FALTANDO ", faltando.size(), " ", faltando.slice(0, 40))
	ok(faltando.is_empty(), "nenhuma arte faltando")
	print("QA_FIM falhas=", falhas)
	get_tree().quit(1 if falhas > 0 else 0)

func meio_dia_nao_pausa() -> void:
	pass
