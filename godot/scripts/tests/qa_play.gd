extends Node
## QA em cena real (nao headless): joga a fatia por codigo (mesmas rotinas do jogador: mover/usar/dormir/salvar/recarregar),
## captura telas e imprime PASS/FAIL. Uso: godot --path godot -- --qa --qa-out=<pasta>
const FarmSim = preload("res://scripts/sim/farm_sim.gd")
const Art = preload("res://scripts/art.gd")
const Apoio = preload("res://scripts/world/apoio_solo.gd")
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
	_verificar_apoio_cena(nome)
	var img: Image = get_viewport().get_texture().get_image()
	img.save_png("%s/%s.png" % [saida, nome])
	print("FOTO ", nome, " ", img.get_size())

## Testa o apoio do renderer efetivo em cada captura de jogo.
func _verificar_apoio_cena(nome: String) -> void:
	var w: Node2D = main.world
	if w == null or w.jogador == null or w.jogador.texture == null:
		return
	var firme: bool = true
	if not w.acao_ativa():
		firme = absf(w.jogador.offset.y + float(Apoio.linha(w.jogador.texture))) <= 0.01
	for m in w._moradores.values():
		var sp: Sprite2D = m.sp
		if m.no.visible and sp.texture != null:
			firme = firme and absf(sp.offset.y + float(Apoio.linha(sp.texture))) <= 0.01
	for grupo in [w._galinhas, w._zebus]:
		for a in grupo:
			var sp: Sprite2D = a.sp
			if a.no.visible and sp.texture != null:
				firme = firme and absf(sp.position.y + float(Apoio.linha(sp.texture))) <= 0.01
	ok(firme, "apoio no plano físico da cena: " + nome)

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
			if v != alvo and s.loc == "fazenda" and (s.lay.gatilho(v).get("tipo", "") == "entrar_casa" or str(s.lay.gatilho(v).get("tipo", "")).begins_with("sala:")):
				continue
			if v != alvo and s.loc != "fazenda" and s.lay.sala_saida(v, s.loc):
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

## Rota de recuperação a partir do pé REAL, não do centro presumido.
## Só executada após uma tentativa falhar. A grade grossa é conservadora
## para planejar, mas dois corpos não se intersectam só por partilhar tile.
func _segmento_livre(s: Object, de: Vector2, ate: Vector2) -> bool:
	var d: Vector2 = ate - de
	var n: int = maxi(1, ceili(maxf(absf(d.x),absf(d.y))))
	var delta: Vector2 = d / float(n)
	var p: Vector2 = de
	for i in range(n):
		if not s._pe_livre(p + Vector2(delta.x,0)):
			return false
		p += delta
		if not s._pe_livre(p):
			return false
	return true

func _porta_intermediaria(s: Object, c: Vector2i, alvo: Vector2i) -> bool:
	if c == alvo:
		return false
	if s.loc != "fazenda":
		return s.lay.sala_saida(c,s.loc)
	var tipo: String = String(s.lay.gatilho(c).get("tipo",""))
	return tipo == "entrar_casa" or tipo.begins_with("sala:")

const SaidaFisica = preload("res://scripts/sim/trajeto_toque.gd")
func rota_recuperacao(alvo: Vector2i, evitadas: Dictionary) -> Array:
	var s: Object = main.sim
	var ini: Vector2i = s.celula()
	var fila: Array[Vector2i] = []
	var pais: Dictionary = {}
	var saidas := {}
	var corpos: Array = s._corpos_locais()
	for d in [Vector2i.ZERO,Vector2i.UP,Vector2i.DOWN,Vector2i.LEFT,Vector2i.RIGHT]:
		var v: Vector2i = ini + d
		if _porta_intermediaria(s,v,alvo) or evitadas.has(Vector4i(ini.x,ini.y,v.x,v.y)):
			continue
		if _segmento_livre(s,s.pos,FarmSim._centro(v)):
			fila.append(v)
			pais[v] = v
		elif d!=Vector2i.ZERO:
			var curva: Variant = SaidaFisica.lateral(s,v,corpos)
			if curva != null:
				fila.append(v)
				pais[v] = v
				saidas[v] = curva
	var cursor: int = 0
	while cursor < fila.size() and not pais.has(alvo):
		var c: Vector2i = fila[cursor]
		cursor += 1
		for d in [Vector2i.UP,Vector2i.DOWN,Vector2i.LEFT,Vector2i.RIGHT]:
			var v: Vector2i = c + d
			if pais.has(v) or _porta_intermediaria(s,v,alvo) or evitadas.has(Vector4i(c.x,c.y,v.x,v.y)):
				continue
			if s._bloqueada_fixa(v):
				continue
			if (s.bloqueada(c) or s.bloqueada(v)) and not _segmento_livre(s,FarmSim._centro(c),FarmSim._centro(v)):
				continue
			pais[v] = c
			fila.append(v)
	if not pais.has(alvo):
		return []
	var cam: Array = [alvo]
	var q: Vector2i = alvo
	while q != pais[q]:
		q = pais[q]
		cam.push_front(q)
	if saidas.has(q):
		cam.push_front(saidas[q])
	return cam

## Caminha de verdade pelo MESMO canal do joystick (touch.vetor): o jogo (main._process) move, anima e atualiza camera. Devolve true se chegou.
var passos_reais: int = 0
var espera_morador: int = 0
func _morador_em(c: Vector2i) -> bool:
	var v = main.sim.vizinhos
	for id in v.estado.keys():
		if v.presente(id) and v.celula(id) == c:
			return true
	return false
var distancia_andada: float = 0.0
func caminhar(c: Vector2i, local_final: String = "", limite_passo: float = INF) -> bool:
	var s: RefCounted = main.sim
	var origem: String = s.loc
	espera_morador = 0
	var evitadas: Dictionary = {}
	# A grade inclui pegadas de humanos e animais. Uma rota é um snapshot:
	# se um animal entrar nela, recalcular pelo estado atual em vez de forçar
	# o joystick contra o colisor. Limites impedem espera infinita.
	for tentativa in range(8):
		if s.loc != origem:
			main.touch.vetor = Vector2.ZERO
			await quadros(2)
			return local_final == "" or s.loc == local_final
		if s.celula() == c and s.pos.distance_to(FarmSim._centro(c)) < 0.8:
			main.touch.vetor = Vector2.ZERO
			await quadros(2)
			return local_final == "" or s.loc == local_final
		var trajeto: Array = rota(c) if tentativa == 0 else rota_recuperacao(c, evitadas)
		if trajeto.is_empty() and tentativa > 0:
			evitadas.clear()
			trajeto = rota_recuperacao(c, evitadas)
		# Recupera o alinhamento físico do pé antes de mudar de direção.
		if tentativa == 0 and (s.celula() == c or (not trajeto.is_empty() and s.pos.distance_to(FarmSim._centro(s.celula())) >= 0.8 and s._pe_livre(FarmSim._centro(s.celula())))):
			trajeto.push_front(s.celula())
		var replanejar: bool = trajeto.is_empty()
		for ponto in trajeto:
			var fim: Vector2 = ponto if ponto is Vector2 else FarmSim._centro(ponto)
			var etapa: Vector2i = FarmSim.cell_of(fim)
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
				# Só o canteiro exige amostras de 1/4 de célula. Na estrada,
				# manter a marcha normal para acompanhar a agenda da praça.
				var passo := minf(d.length(), limite_passo)
				main.touch.vetor = d.normalized() * minf(1.0, passo / (70.0 * dt))
				await get_tree().process_frame
				distancia_andada += antes.distance_to(s.pos)
				passos_reais += 1
				if not s._pe_livre(s.pos):
					falhas += 1
					print("FAIL pe dentro de colisor em ", s.pos)
					main.touch.vetor = Vector2.ZERO
					return false
				var imovel: bool = s.pos.distance_to(antes) < 0.01
				if imovel and _morador_em(etapa) and espera_morador < 900:
					espera_morador += 1
					parado = 0
					continue
				parado = parado + 1 if imovel else 0
				if parado > 20:
					replanejar = true
					break
			if s.loc != origem:
				main.touch.vetor = Vector2.ZERO
				await quadros(2)
				return local_final == "" or s.loc == local_final
			if s.pos.distance_to(fim) >= 0.8:
				replanejar = true
			if replanejar:
				var atual: Vector2i = s.celula()
				evitadas[Vector4i(atual.x,atual.y,etapa.x,etapa.y)] = true
				print("QA_ARESTA_BLOQUEADA ", atual, " -> ", etapa, " pos=", s.pos, " pausa=", main.pausado, " corpos=", s._corpos_locais())
				break
		main.touch.vetor = Vector2.ZERO
		if not replanejar and s.celula() == c:
			await quadros(2)
			return local_final == "" or s.loc == local_final
		print("QA_REPLANEJAR ", tentativa + 1, " alvo=", c, " pos=", s.pos, " bloqueada=", s.bloqueada(c))
		await quadros(8)
	print("FAIL rota esgotou replanejamentos para ", c, " em ", s.pos)
	return false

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
	# O temporizador pode terminar um quadro antes do último update do mundo.
	for quadro in 60:
		if main.acao_bloqueio <= 0 and not main.world.acao_ativa():
			break
		await get_tree().process_frame
	return {"ctx": ctx, "ok": main.sim.log.size() > antes and main._pendente.is_empty() and not main.world.acao_ativa()}

func meio_dia() -> void:
	main.sim.minute = 10.0 * 60.0     # apresentacao: fotos comparaveis (luz do dia), nao afeta a prova de circulacao

func rodar(m: Node) -> void:
	main = m
	saida = _arg("--qa-out=", "/tmp/qa")
	DirAccess.make_dir_recursive_absolute(saida)
	# Watchdog (H1): erro de script/loop preso nunca vira travamento silencioso; sai com QA_TIMEOUT explicito e codigo 2.
	var limite: float = float(_arg("--qa-limite=", "420"))
	get_tree().create_timer(limite).timeout.connect(func() -> void:
		print("QA_TIMEOUT falhas=", falhas + 1, " limite_s=", limite)
		get_tree().quit(2))
	var sim: RefCounted = main.sim
	sim.clima_forcado = "sol"
	await quadros(5)
	meio_dia()
	await foto("01_inicio")
	main.world.camera.zoom = Vector2(0.72, 0.72)
	await foto("00_mapa_geral")
	main.world.camera.zoom = Vector2.ONE
	await h1_cena(sim)
	# ---- dia 1 jogado de verdade: lavrar 3x2 no canteiro, plantar, regar (cada celula: anda ate ao lado, vira, usa a ferramenta com anim)
	var lavrados: int = 0
	var celulas: Array = []
	for dx in range(0, 3):
		for dy in range(0, 2):
			celulas.append(Vector2i(10 + dx, 12 + dy))
	for fase in [["enxada", 0], ["sementes", 2], ["regador", 1]]:
		for c in celulas:
			var base: Vector2i = Vector2i(c.x, c.y - 1) if c.y == 12 else Vector2i(c.x, c.y + 1)
			ok(await caminhar(base, "fazenda", 4.0), "anda ate %s para %s" % [str(base), fase[0]])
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
	# Despensa: caminhar ao móvel e operar a tela por eventos de toque.
	ok(await caminhar(Vector2i(12, 9), "casa"), "anda ate a despensa")
	await virar("dir")
	var sementes_antes: int = int(sim.inv.semente_nabo)
	ok(sim.contexto().tipo == "despensa", "contexto despensa no móvel")
	main._agir()
	await quadros(3)
	var arm: Node = tela_com("_mover_item")
	ok(arm != null and main.pausado, "despensa abre e pausa")
	if arm != null:
		var e_arm := InputEventScreenTouch.new()
		e_arm.index = 0
		e_arm.pressed = true
		arm.find_child("guardar_semente_nabo", true, false).gui_input.emit(e_arm)
		await quadros(2)
		ok(int(sim.despensa.get("semente_nabo", 0)) == 1 and int(sim.inv.semente_nabo) == sementes_antes - 1, "guardou semente por toque")
		await foto("05b_despensa")
		arm.find_child("retirar_semente_nabo", true, false).gui_input.emit(e_arm)
		await quadros(2)
		ok(sim.despensa.is_empty() and int(sim.inv.semente_nabo) == sementes_antes, "retirou sem perder itens")
		arm.fechar_menu()
		await quadros(2)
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
	ok(rac.ctx.get("tipo", "") == "alimentar" and sim.alimentadas == 2 and sim.inv.racao == 8, "deu racao as 2 galinhas (6 + 4 da missao Bom dia, galinhas - 2)")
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
	ok(cat != null and cat.botoes.size() == mini(sim.catalogo().size(), cat.POR_PAG) and cat.botoes.size() >= 4, "catalogo dinamico mostra a primeira pagina (%d de %d entradas)" % [cat.botoes.size(), sim.catalogo().size()])
	var ouro0: int = sim.gold
	var ev: InputEventScreenTouch = InputEventScreenTouch.new()
	ev.pressed = true
	ev.index = 0
	var i_racao: int = 0
	for i in sim.catalogo().size():
		if String(sim.catalogo()[i].id) == "racao":
			i_racao = i
	var pag_racao: int = i_racao / int(cat.POR_PAG)      # o catalogo pagina (5 por pagina): vai ate a pagina da racao pelo botao real
	for _p in pag_racao:
		cat._pag(1)
	await quadros(1)
	i_racao = i_racao % int(cat.POR_PAG)
	cat.botoes[i_racao].gui_input.emit(ev)      # racao pelo caminho de TOQUE nativo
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
	ok(sim.day == 3 and sim.inv.racao == 14 and sim.entregas.is_empty(), "dia 3: racao entregue (inv %d)" % sim.inv.racao)
	ok(await caminhar(Vector2i(8, 11), "fazenda"), "sai de casa")
	await mm03(sim)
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
	await h1_obras(sim)
	await h1_ferramentas(sim)
	await h1_lucia(sim)
	await h1_oficina_melhorias(sim)
	var salvou: bool = sim.salvar("user://qa_save.json")
	ok(salvou, "salvou")
	var s2: RefCounted = FarmSim.new()
	ok(s2.carregar("user://qa_save.json") == "", "recarregou")
	ok(s2.day == sim.day and s2.soil.size() == sim.soil.size() and s2.inv.racao == sim.inv.racao, "estado identico apos recarregar")
	var faltando: Array = Art.faltando
	print("ARTE_FALTANDO ", faltando.size(), " ", faltando.slice(0, 40))
	ok(faltando.is_empty(), "nenhuma arte faltando")
	# A cena ainda toca os sons da última ação. Interromper os loops antes
	# do quit e dar à thread de mixagem a mesma janela do teste de desempenho.
	main.set_process(false)
	for player in main.audio.find_children("*","AudioStreamPlayer",true,false):
		player.stop()
	await get_tree().create_timer(0.3).timeout
	print("QA_FIM falhas=", falhas)
	get_tree().quit(1 if falhas > 0 else 0)


# ---------------------------------------------------------------- MM03: moradores, flor, pesca, presente, fogao, menu (tudo caminhando)
func tela_com(metodo: String) -> Node:
	for ch in main.get_children():
		if ch is CanvasLayer and ch.has_method(metodo):
			return ch
	return null

func vizinha_livre(alvo: Vector2i, evitar_terreiro: bool = false) -> Array:
	var s: RefCounted = main.sim
	var dirs := {"cima": Vector2i.UP, "baixo": Vector2i.DOWN, "esq": Vector2i.LEFT, "dir": Vector2i.RIGHT}
	for d in dirs.keys():
		var c: Vector2i = alvo - dirs[d]          # celula de onde se olha "d" para o alvo
		# Aves podem ocupar o ponto entre o cálculo da rota e a chegada.
		if evitar_terreiro and s.bando.allowed.has(c):
			continue
		if not s.bloqueada(c) and s.lay.terreno(c) != "w" and not rota(c).is_empty():
			return [c, d]
	return []

func mm03(sim: RefCounted) -> void:
	print("--- MM03")
	sim.clima_forcado = "sol"; sim.clima = "sol"
	sim.minute = 7.5 * 60.0
	var vz = sim.vizinhos
	ok(not vz.presente("teo"), "Teo ainda nao esta no mapa antes de a rotina comecar")
	# ---- Teo sai da porta da casa dele no povoado (MM11-6) e vem andando pela estrada ate a lagoa (amostra quadro a quadro: sem salto)
	var anterior: Vector2 = Vector2.ZERO
	var maior_salto: float = 0.0
	var apareceu: bool = false
	var quadros_andando: int = 0
	var distancia_andando: float = 0.0   # criterio independente da taxa de quadros do runner (a contagem de quadros oscilou 91/68/59 na CI)
	for i in range(2600):
		await get_tree().process_frame
		if vz.presente("teo"):
			var p: Vector2 = vz.estado.teo.pos
			if apareceu:
				if p.distance_to(anterior) >= 3.0:
					print("QA_SALTO quadro=%d passo=%.2f de=%s para=%s" % [i, p.distance_to(anterior), str(anterior), str(p)])
				maior_salto = maxf(maior_salto, p.distance_to(anterior))
				if vz.andando("teo"):
					quadros_andando += 1
					distancia_andando += p.distance_to(anterior)
			else:
				apareceu = true
			anterior = p
			if vz.celula("teo") == Vector2i(65, 9):
				break
	ok(apareceu and vz.celula("teo") == Vector2i(65, 9), "Teo apareceu e chegou ao ponto da manha (lagoa do povoado) (%s)" % str(vz.celula("teo")))
	ok(maior_salto < 12.0 and distancia_andando > 90.0, "chegada continua: maior passo %.2f px/quadro (VEL x dt do quadro, <12; um teleporte passaria de 16 px), %d quadros andando, %.1f px percorridos andando (>90, independe do desempenho do runner)" % [maior_salto, quadros_andando, distancia_andando])
	await foto("30_teo_chega")
	# ---- anda ate o Teo e conversa
	var pos_teo: Array = vizinha_livre(vz.celula("teo"))
	ok(not pos_teo.is_empty(), "ha celula livre ao lado do Teo")
	ok(await caminhar(pos_teo[0], "fazenda"), "anda ate o Teo")
	await virar(pos_teo[1])
	var cteo: Dictionary = sim.contexto()
	ok(cteo.tipo == "conversar" and cteo.get("morador", "") == "teo", "de frente para o Teo: ofereceu Conversar (%s)" % cteo.get("rotulo", ""))
	main._agir()
	await quadros(4)
	var dlg: Node = tela_com("_menu_presentes")
	ok(dlg != null and main.pausado, "dialogo abriu e pausou o jogo")
	ok(dlg != null and dlg.find_child("retrato", true, false) != null, "dialogo do Teo mostra o retrato PixelLab")
	meio_dia_nao_pausa()
	await foto("31_dialogo_teo")
	ok(int(vz.amizades.teo.pontos) == 20, "primeira conversa rendeu +20")
	dlg._menu_presentes()
	await quadros(2)
	await foto("32_dialogo_presentes_vazio")
	dlg.fechar_menu()
	await quadros(3)
	ok(not main.pausado, "fechar o dialogo devolve o jogo")
	# ---- colher flor: caminha ate a mais proxima
	var melhor: String = ""
	var dmin: float = 9999.0
	var celf := Vector2i.ZERO
	for o in sim.lay.objects:
		if String(o.tipo) in ["flor", "flor2"]:
			var c := Vector2i(int(o.x), int(o.y))
			var d: float = Vector2(c - sim.celula()).length()
			if d < dmin and not vizinha_livre(c).is_empty():
				dmin = d; melhor = String(o.id); celf = c
	ok(melhor != "", "ha flor alcancavel (%s)" % melhor)
	var pf: Array = vizinha_livre(celf)
	ok(await caminhar(pf[0], "fazenda"), "anda ate a flor")
	await virar(pf[1])
	meio_dia_nao_pausa()
	await foto("33_flor_antes")
	var fr: Dictionary = await usar_ferramenta(3)
	ok(fr.ctx.get("tipo", "") == "colher_flor" and int(sim.inv.get("flor", 0)) >= 1, "colheu a flor (ctx %s)" % fr.ctx.get("tipo", ""))
	var idx: int = main.world._flores_ids.find(melhor)
	await quadros(3)
	ok(idx >= 0 and not main.world._flores[idx].visible, "a flor colhida sumiu da cena")
	await foto("34_flor_depois")
	# ---- pesca: anda ate a margem da lagoa e pesca de verdade
	var margem: Array = []
	var melhor_d: float = 9999.0
	for y in range(sim.lay.h):
		for x in range(sim.lay.w):
			var c := Vector2i(x, y)
			if sim.lay.terreno(c) != "w":
				continue
			for d in {"cima": Vector2i.UP, "baixo": Vector2i.DOWN, "esq": Vector2i.LEFT, "dir": Vector2i.RIGHT}.keys():
				var dv: Vector2i = {"cima": Vector2i.UP, "baixo": Vector2i.DOWN, "esq": Vector2i.LEFT, "dir": Vector2i.RIGHT}[d]
				var de: Vector2i = c - dv
				if not sim.bloqueada(de) and sim.lay.terreno(de) != "w":
					var dist: float = Vector2(de - sim.celula()).length()
					if dist < melhor_d and not rota(de).is_empty():   # MM21: a rota (BFS) so e calculada para candidatos mais proximos (o mapa tem 3x mais margem de agua)
						melhor_d = dist; margem = [de, d]
	ok(not margem.is_empty(), "ha margem de lagoa alcancavel")
	ok(await caminhar(margem[0], "fazenda"), "anda ate a margem da lagoa")
	await virar(margem[1])
	main._selecionar_ferramenta(3)
	ok(sim.contexto().tipo == "pescar", "de frente para a agua com a mao: pescar")
	var e0: int = sim.energy
	main._agir()
	await quadros(4)
	ok(main.pesca != null and sim.energy < e0, "mini-jogo de pesca abriu e custou energia")
	await foto("35_pesca_espera")
	for i in range(400):
		await get_tree().process_frame
		if main.pesca == null or main.pesca.fase == 1:
			break
	ok(main.pesca != null and main.pesca.fase == 1, "o peixe mordeu depois da espera")
	await foto("36_pesca_mordida")
	var antes_peixes: int = int(sim.inv.get("carpa", 0)) + int(sim.inv.get("truta", 0)) + int(sim.inv.get("bagre", 0))
	main._agir()
	await quadros(3)
	ok(main.pesca != null and main.pesca.fase == 2, "fisgou: o duelo da linha comeca")
	await foto("36b_pesca_duelo")
	var dq: int = 0
	while main.pesca != null and main.pesca.fase == 2 and dq < 1500:      # bot: acompanha o peixe com a mao no botao A
		var du = main.pesca.duelo
		main.touch.segurando_a = du.centro_zona() + du.zona_vel * 0.2 < du.peixe
		await get_tree().process_frame
		dq += 1
	main.touch.segurando_a = false
	ok(main.pesca != null and main.pesca.fase == 3, "venceu o duelo da linha (%d quadros)" % dq)
	var depois_peixes: int = int(sim.inv.get("carpa", 0)) + int(sim.inv.get("truta", 0)) + int(sim.inv.get("bagre", 0))
	ok(depois_peixes == antes_peixes + 1, "fisgou: +1 peixe no inventario")
	await foto("37_pesca_resultado")
	for i in range(120):
		await get_tree().process_frame
		if main.pesca == null:
			break
	ok(main.pesca == null and int(sim.xp.pesca) >= 4, "mini-jogo terminou e rendeu xp de pesca (%d)" % int(sim.xp.pesca))
	# ---- presente: procura o Teo onde estiver (a rotina o levou) e entrega o peixe pescado
	ok(await caminhar(Vector2i(22, 20), "fazenda"), "sai do corredor da lagoa para a estrada (nao bloquear o Teo)")
	for i in range(3000):                                  # relogio congelado so durante a espera (a QA roda com poucos quadros/s)
		sim.minute = 11.5 * 60.0
		await get_tree().process_frame
		if vz.presente("teo") and vz.celula("teo") == Vector2i(58, 21) and not vz.andando("teo"):
			break
	ok(vz.celula("teo") == Vector2i(58, 21), "Teo chegou ao almoco na praca e parou")
	ok(vz.presente("teo"), "Teo continua no mapa durante o dia (%s)" % str(vz.celula("teo")))
	var peixe: String = ""
	for k in ["truta", "carpa", "bagre"]:
		if int(sim.inv.get(k, 0)) > 0:
			peixe = k
	var pt: Array = vizinha_livre(vz.celula("teo"))
	ok(not pt.is_empty() and await caminhar(pt[0], "fazenda"), "anda ate o Teo com o peixe")
	await virar(pt[1])
	var contato: Dictionary = sim.contexto()
	print("QA_ALMOCO ", sim.hora_texto(), " jogador=", sim.celula(), " Teo=", vz.celula("teo"), " acao=", contato.tipo)
	ok(contato.tipo == "conversar" and contato.get("morador","") == "teo", "chegou com o peixe antes da saída de Teo")
	main._agir()
	await quadros(4)
	dlg = tela_com("_menu_presentes")
	ok(dlg != null, "dialogo de novo")
	if dlg == null:
		return
	var pts0: int = int(vz.amizades.teo.pontos)
	dlg._menu_presentes()
	await quadros(2)
	meio_dia_nao_pausa()
	await foto("38_presentear")
	var esperado: int = {"adora": 80, "gosta": 45, "neutro": 20, "nao_gosta": -20}[vz.reacao_de("teo", peixe)]
	dlg._dar(peixe)
	await quadros(2)
	ok(int(vz.amizades.teo.pontos) == pts0 + esperado and int(sim.inv.get(peixe, 0)) == 0, "presenteou %s: %+d amizade (reacao %s)" % [peixe, esperado, vz.reacao_de("teo", peixe)])
	await foto("39_presente_reacao")
	dlg.fechar_menu()
	await quadros(3)
	# ---- fogao: volta para casa andando e cozinha
	ok(await caminhar(Vector2i(7, 7), "casa"), "entra em casa para cozinhar")
	ok(await caminhar(Vector2i(12, 6), "casa"), "anda ate o fogao")
	await virar("cima")
	ok(sim.contexto().tipo == "cozinhar", "de frente para o fogao: cozinhar")
	main._agir()
	await quadros(4)
	var coz: Node = tela_com("_cozinhar")
	ok(coz != null, "tela de cozinha abriu")
	if coz == null:
		main.touch.vetor = Vector2.ZERO
		print("QA_FIM falhas=", falhas)
		get_tree().quit(1)
		return
	var ovos0: int = int(sim.inv.get("ovo", 0))
	var receita: String = "omelete" if sim.pode_cozinhar("omelete") else ""
	await foto("40_cozinha")
	if receita != "":
		coz._cozinhar(receita)
		await quadros(2)
		ok(int(sim.inv.get("omelete", 0)) == 1 and int(sim.inv.get("ovo", 0)) == ovos0 - 2, "cozinhou omelete com os ovos do galinheiro")
		await foto("41_cozinha_pronto")
	else:
		print("INFO sem ingredientes para omelete (ovos %d)" % ovos0)
	coz.fechar_menu()
	await quadros(3)
	# ---- menu pelo botao tatil do HUD
	var ev: InputEventScreenTouch = InputEventScreenTouch.new()
	ev.pressed = true
	ev.index = 3
	main.touch.ctl.size = get_viewport().get_visible_rect().size
	main.touch._layout()
	ev.position = main.touch.rect_menu.get_center()
	main.touch._input(ev)
	await quadros(4)
	var menu: Node = tela_com("_mochila")
	ok(menu != null and main.pausado, "toque no botao de menu abriu o menu e pausou")
	main.touch._input(ev)
	var up: InputEventScreenTouch = InputEventScreenTouch.new()
	up.pressed = false; up.index = 3; up.position = ev.position
	main.touch._input(up)
	meio_dia_nao_pausa()
	await foto("42_menu_mochila")
	if sim.energia_do_item("omelete") > 0 and int(sim.inv.get("omelete", 0)) > 0:
		sim.energy = 10
		menu._ir("mochila")
		await quadros(2)
		var sl: Node = menu.find_child("slot_omelete", true, false)
		ok(sl != null, "mochila: omelete aparece como slot da grade")
		sl.emit_signal("pressed")
		await quadros(2)
		var cb: Node = menu.find_child("comer_omelete", true, false)
		ok(cb != null and not cb.disabled, "botao comer omelete disponivel")
		cb.emit_signal("pressed")
		await quadros(2)
		ok(sim.energy > 10, "comer pelo menu recupera energia (%d)" % sim.energy)
		await foto("43_menu_comeu")
	menu._ir("pericias")
	await quadros(2)
	await foto("44_menu_pericias")
	menu._ir("amigos")
	await quadros(2)
	await foto("45_menu_amigos")
	menu._ir("opcoes")
	await quadros(2)
	await foto("46_menu_opcoes")
	menu.fechar_menu()
	await quadros(3)
	ok(not main.pausado, "fechar o menu devolve o jogo")
	ok(sim.salvar("user://qa_mm03.json"), "salvou o estado MM03")
	var s2: RefCounted = FarmSim.new()
	ok(s2.carregar("user://qa_mm03.json") == "" and int(s2.vizinhos.amizades.teo.pontos) == int(vz.amizades.teo.pontos) and int(s2.xp.pesca) == int(sim.xp.pesca), "recarregou amizade e perícias")
	# volta para fora para o restante do QA
	ok(await caminhar(Vector2i(8, 11), "fazenda"), "sai de casa de novo")
	sim.minute = 10.0 * 60.0

func meio_dia_nao_pausa() -> void:
	pass


# ---------------------------------------------------------------- MM17-H1-C5: cena dirigida em cena real (atores andam, camera segue, falas, pular, estado restaurado)
func h1_cena(sim: RefCounted) -> void:
	var p0: Vector2 = sim.pos
	var teo0: Dictionary = sim.vizinhos.estado.teo.duplicate(true)
	var cam0: Vector2 = main.world.camera.position
	ok(not sim.cena_vista("chegada_teo"), "cena inedita (Teo presente no inicio: %s)" % str(teo0.presente))
	var r: String = main.tocar_cena("chegada_teo")
	ok(r == "" and main.cena != null and main.pausado, "cena iniciou e congelou o jogo (%s)" % r)
	ok(main.tocar_cena("chegada_teo") == "ja ha cena", "nao inicia duas cenas ao mesmo tempo")
	await quadros(3)
	ok(bool(sim.vizinhos.estado.teo.presente), "Teo aparece na cena")
	ok(not main.hud.visible and not main.touch.visible, "HUD e controles escondidos durante a cena (cinema)")
	await foto("c5_01_inicio")
	var falas: int = 0
	var passo_max: float = 0.0
	var teo_ant: Vector2 = sim.vizinhos.estado.teo.pos
	var jog_ant: Vector2 = sim.pos
	var cam_max: float = 0.0
	var menor_x_teo: float = 9999.0
	for i in range(6000):
		await get_tree().process_frame
		if main.cena == null:
			break
		var t: Vector2 = sim.vizinhos.estado.teo.pos
		passo_max = maxf(passo_max, maxf(t.distance_to(teo_ant), sim.pos.distance_to(jog_ant)))
		teo_ant = t
		jog_ant = sim.pos
		menor_x_teo = minf(menor_x_teo, t.x)
		cam_max = maxf(cam_max, absf(main.world.camera.position.x - cam0.x))
		if main.cena._aguarda_fala:
			falas += 1
			if falas == 1:
				ok(main.cena.retrato.visible and main.cena.moldura.visible and main.cena.retrato.texture != null, "H1: Teo fala com o retrato PixelLab ao lado da caixa")
				await foto("c5_02_fala")
			elif falas == 2:
				ok(not main.cena.retrato.visible, "H1: a jogadora fala sem retrato (sem arte, sem placeholder)")
			while main.cena != null and main.cena._tempo_fala < 0.3:
				await get_tree().process_frame
			main.cena.confirmar()
			await get_tree().process_frame
	ok(main.cena == null and not main.pausado and main.hud.visible and main.touch.visible, "a cena terminou e devolveu o jogo (HUD de volta)")
	ok(falas == 3, "3 falas exibidas e confirmadas (%d)" % falas)
	var sons_fala: int = 0
	for t_s in main.audio.tocados:
		if String(t_s.nome) == "fala":
			sons_fala += 1
	ok(sons_fala >= 3, "H1: cada fala tocou o som 'fala' (%d)" % sons_fala)
	ok(passo_max < 16.0, "atores andam sem teleporte (maior passo por quadro %.1f px)" % passo_max)
	ok(menor_x_teo < 11.0 * 16.0 and cam_max > 16.0, "Teo andou ate perto do jogador (x %.0f) e a camera acompanhou (%.0f px)" % [menor_x_teo, cam_max])
	ok(sim.cena_vista("chegada_teo") and main.tocar_cena("chegada_teo") == "ja vista", "cena marcada como vista: nao repete")
	var t1: Dictionary = sim.vizinhos.estado.teo
	ok(sim.pos == p0 and t1.pos == teo0.pos and t1.presente == teo0.presente and t1.facing == teo0.facing and (t1.caminho as Array).size() == (teo0.caminho as Array).size() and main.world.foco_camera == null, "estado restaurado (jogador %s/%s, Teo %s/%s presente %s/%s, camera %s)" % [str(sim.pos), str(p0), str(t1.pos), str(teo0.pos), str(t1.presente), str(teo0.presente), str(main.world.foco_camera)])
	# pular: vai ao fim sem passar pelas falas e restaura igual (o Teo continua a rotina entre as duas execucoes: compara com o instante anterior)
	await quadros(2)
	teo0 = (sim.vizinhos.estado.teo as Dictionary).duplicate(true)
	p0 = sim.pos
	ok(main.tocar_cena("chegada_teo", true) == "" and main.cena != null, "reproducao forcada inicia")
	await quadros(2)
	main.cena.pular()
	# Pular restaura de forma síncrona. Dois quadros livres já incluem
	# a agenda normal e podem deslocar Teo em mais de meia célula.
	var t2: Dictionary = sim.vizinhos.estado.teo
	ok(main.cena == null and not main.pausado and sim.pos == p0 and t2.pos == teo0.pos and t2.caminho == teo0.caminho and t2.facing == teo0.facing and t2.presente == teo0.presente, "pular encerra na hora e restaura o estado (jogador %s/%s, Teo %s/%s)" % [str(sim.pos), str(p0), str(t2.pos), str(teo0.pos)])
	await quadros(2)
	ok(main.cena == null and not main.pausado and sim.pos == p0, "controle mantido ao retomar a rotina")
	await foto("c5_03_depois")

# ---------------------------------------------------------------- MM17-H1: obras da propriedade em cena real (caminhando, telas e botoes de verdade)
func h1_pressiona(tela: Node, nome: String) -> bool:
	# Em --qa a raiz protege os slots do jogador. A prova de obra exige
	# gravação real no perfil isolado antes de validar a baixa.
	if nome == "construir" and tela != null:
		tela.salvar = main.sim.salvar.bind("user://qa_obra_%d.json" % OS.get_process_id())
	var b: Node = tela.find_child(nome, true, false) if tela != null else null
	if b is Button and not (b as Button).disabled:
		(b as Button).pressed.emit()
		if nome == "construir":
			var disco := FarmSim.new()
			var erro := disco.carregar("user://qa_obra_%d.json" % OS.get_process_id())
			ok(erro=="" and disco.obras==main.sim.obras and disco.gold==main.sim.gold and disco.inv==main.sim.inv, "obra salva com caixa e materiais conciliados "+erro)
		return true
	return false

func h1_usar_mao() -> Dictionary:
	return await usar_ferramenta(3, 0.5)

## H1: machado/picareta/foice em cena real: anda ate o recurso, equipa, age pela entrada real, confere animacao, ganho e remocao do mapa.
func h1_ferramentas(sim: RefCounted) -> void:
	print("--- H1 ferramentas de recurso")
	sim.clima_forcado = "sol"; sim.clima = "sol"
	sim.loc = "fazenda"
	main.world.mostrar_local("fazenda")
	meio_dia()
	sim.energy = sim.energia_max()
	var casos := [["machado", "chop", "madeira", "toco_s"], ["picareta", "mine", "pedra", "pedra_gr"], ["foice", "scythe", "racao", "capim"]]
	for cs in casos:
		var alvo: Dictionary = {}
		for o in sim.lay.objects:
			var id: String = String(o.id)
			var casa: bool = id.begins_with(String(cs[3])) and o.has("recurso") and String(o.recurso.get("ferramenta", "")) == String(cs[0])
			if cs[3] == "capim":
				casa = String(o.tipo) == "capim_alto" and o.has("recurso") and not id.begins_with("costa_")
			if casa and sim.recurso_disponivel(id) and not vizinha_livre(Vector2i(int(o.x), int(o.y)), true).is_empty():
				alvo = o
				break
		ok(not alvo.is_empty(), "%s: ha alvo alcancavel andando" % String(cs[0]))
		if alvo.is_empty():
			continue
		var pv: Array = vizinha_livre(Vector2i(int(alvo.x), int(alvo.y)), true)
		ok(await caminhar(pv[0], "fazenda"), "%s: caminha ate o alvo" % String(cs[0]))
		await virar(String(pv[1]))
		var i_t: int = Defs.TOOLS.find(String(cs[0]))
		main._selecionar_ferramenta(i_t)
		var ctx: Dictionary = sim.contexto()
		ok(String(ctx.get("tipo", "")) == "coletar_recurso" and String(ctx.get("ferramenta", "")) == String(cs[0]), "%s: o contexto oferece a acao (%s)" % [String(cs[0]), String(ctx.get("rotulo", ""))])
		var q0: int = int(sim.inv.get(String(cs[2]), 0))
		var e0: int = sim.energy
		main._agir()
		await get_tree().create_timer(0.2).timeout
		ok(main.world.acao_ativa() and main.world._anim_acao == String(cs[1]), "%s: toca a animacao %s" % [String(cs[0]), String(cs[1])])
		await foto("h1_ferr_%s_acao" % String(cs[0]))
		await get_tree().create_timer(0.6).timeout
		ok(int(sim.inv.get(String(cs[2]), 0)) > q0 and sim.energy < e0 and not sim.recurso_disponivel(String(alvo.id)), "%s: rende %s, gasta energia e o alvo some do mapa" % [String(cs[0]), String(cs[2])])
		await foto("h1_ferr_%s_depois" % String(cs[0]))
	main._selecionar_ferramenta(Defs.TOOLS.find("mao"))

func h1_lucia(sim: RefCounted) -> void:
	print("--- H1 Lucia: ao fechar a loja sai pela porta e anda ate a praca (arte PixelLab propria)")
	sim.clima_forcado = "sol"; sim.clima = "sol"
	sim.loc = "fazenda"
	main.world.mostrar_local("fazenda")
	ok(await caminhar(Vector2i(60, 21), "fazenda"), "Lucia: jogadora chega a praca")
	sim.vizinhos.estado["lucia"].presente = false
	sim.vizinhos.estado["lucia"].caminho = []
	sim.vizinhos.estado["lucia"].wp = -1
	sim.minute = 1000.0
	await get_tree().create_timer(0.3).timeout
	ok(not sim.vizinhos.presente("lucia"), "Lucia: com a loja aberta (16:40) ela esta no balcao, nao na rua")
	sim.minute = 1205.0
	var t: float = 0.0
	var andou: bool = false
	var tex_ok: bool = false
	var chegou: bool = false
	var primeira: bool = true
	while t < 40.0 and not chegou:
		await get_tree().create_timer(0.25).timeout
		t += 0.25
		sim.minute = 1205.0
		if sim.vizinhos.presente("lucia"):
			var sp: Sprite2D = main.world._moradores["lucia"].sp
			if sim.vizinhos.andando("lucia"):
				andou = true
				if sp.texture != null and String(sp.texture.resource_path).contains("characters/lucia/anim_walk"):
					tex_ok = true
				if primeira and t > 2.0:
					primeira = false
					await foto("h1_lucia_andando")
			elif andou:
				chegou = true
	ok(andou, "Lucia: sai e anda pela rua apos o fechamento (%.1f s)" % t)
	ok(tex_ok, "Lucia: usa os quadros PixelLab characters/lucia/anim_walk")
	ok(chegou, "Lucia: chega ao destino na praca")
	if chegou:
		await foto("h1_lucia_na_praca")
		ok(not sim.lay.bloqueada(sim.vizinhos.celula("lucia")), "Lucia: parou numa celula livre")
		await h1_cena_social(sim)
	sim.vizinhos.estado["lucia"].presente = false
	sim.vizinhos.estado["lucia"].caminho = []
	sim.vizinhos.estado["lucia"].wp = -1
	meio_dia()

## H1: acontecimento social: Lucia parada na praca + jogadora perto + chegada do Teo vista => a cena dispara; ninguem teleporta; amizade +15 uma vez.
func h1_cena_social(sim: RefCounted) -> void:
	print("--- H1 cena social: Lucia na praca")
	sim.cena_marcar("chegada_teo")
	var antes: int = int(sim.vizinhos.amizades["lucia"].pontos)
	ok(not sim.cena_vista("lucia_praca"), "cena social inedita")
	ok(sim.cena_social_pronta() == "lucia_praca", "regra: Lucia parada perto da jogadora dispara a cena (%s)" % sim.cena_social_pronta())
	var p0: Vector2 = sim.pos
	var l0: Vector2 = sim.vizinhos.estado["lucia"].pos
	var r: String = main.tocar_cena("lucia_praca")
	ok(r == "" and main.cena != null and main.pausado, "cena social iniciou (%s)" % r)
	await quadros(3)
	ok(sim.pos == p0 and (sim.vizinhos.estado["lucia"].pos as Vector2) == l0, "ninguem teleportou ao iniciar (jogadora %s, Lucia %s)" % [str(sim.pos), str(sim.vizinhos.estado["lucia"].pos)])
	var falas: int = 0
	var com_retrato: int = 0
	for i in range(3000):
		await get_tree().process_frame
		if main.cena == null:
			break
		if main.cena._aguarda_fala:
			falas += 1
			if main.cena.retrato.visible:
				com_retrato += 1
			if falas == 1:
				await foto("h1_lucia_cena_fala")
			while main.cena != null and main.cena._tempo_fala < 0.3:
				await get_tree().process_frame
			main.cena.confirmar()
			await get_tree().process_frame
	ok(falas == 4 and main.cena == null and not main.pausado, "4 falas confirmadas e o jogo voltou (%d)" % falas)
	ok(com_retrato >= 1 and com_retrato < falas, "H1: so a Lucia fala com o retrato PixelLab (H1_retrato_lucia_b); a jogadora segue sem retrato, sem placeholder (%d de %d falas)" % [com_retrato, falas])
	ok(sim.pos == p0, "a jogadora termina onde comecou")
	ok(sim.cena_vista("lucia_praca") and int(sim.vizinhos.amizades["lucia"].pontos) - antes == 15, "cena marcada e amizade +15 (%d -> %d)" % [antes, int(sim.vizinhos.amizades["lucia"].pontos)])
	ok(sim.cena_social_pronta() == "", "nao dispara de novo")

func h1_obras(sim: RefCounted) -> void:
	print("--- H1 obras")
	sim.clima_forcado = "sol"; sim.clima = "sol"
	sim.loc = "fazenda"
	main.world.mostrar_local("fazenda")
	meio_dia()
	sim.gold += 3000
	sim.inv.madeira = int(sim.inv.get("madeira", 0)) + 40
	sim.inv.pedra = int(sim.inv.get("pedra", 0)) + 30
	sim.vagas_galinheiro = maxi(sim.vagas_galinheiro, 6)
	sim.day = maxi(sim.day, 3)
	# ---- coleta de pedra solta andando ate ela
	# A pé, o bando pode chegar antes do jogador. Mesmo critério usado na
	# prova de ferramentas. A disputa pelo tile tem ensaio em colisoes_atores.
	var pedra: Dictionary = {}
	for o in sim.lay.objects:
		if o.has("recurso") and String(o.tipo) == "pedra" and not vizinha_livre(Vector2i(int(o.x), int(o.y)), true).is_empty() and sim.recurso_disponivel(String(o.id)):
			pedra = o
			break
	ok(not pedra.is_empty(), "ha pedra coletavel alcancavel andando")
	if not pedra.is_empty():
		var pv: Array = vizinha_livre(Vector2i(int(pedra.x), int(pedra.y)), true)
		ok(await caminhar(pv[0], "fazenda"), "caminha ate a pedra solta")
		await virar(String(pv[1]))
		var p0: int = int(sim.inv.get("pedra", 0))
		await h1_usar_mao()
		ok(int(sim.inv.get("pedra", 0)) > p0 and not sim.recurso_disponivel(String(pedra.id)), "mao junta a pedra e ela some do mapa")
	# ---- reforma da cabana: ruina -> canteiro -> cabana
	ok(await caminhar(Vector2i(46, 9), "fazenda"), "caminha ate a ruina")
	await virar("cima")
	var ctx: Dictionary = sim.contexto()
	ok(String(ctx.get("tipo", "")) == "obra", "contexto da ruina oferece a reforma (%s)" % String(ctx.get("tipo", "")))
	await h1_usar_mao()
	var tela: Node = tela_com("_construir")
	ok(tela != null and main.pausado, "tela da obra abriu e pausou o jogo")
	await foto("h1_obra_dialogo_cabana")
	var ouro: int = sim.gold
	ok(h1_pressiona(tela, "construir") and sim.obras.has("reforma_cabana") and sim.gold == ouro - 480, "botao Construir cobra e registra a obra")
	await quadros(3)
	if is_instance_valid(tela):
		h1_pressiona(tela, "fechar")
	await quadros(3)
	ok(not main.pausado, "fechar a tela devolve o jogo")
	main.world.camera.zoom = Vector2(0.9, 0.9)
	await foto("h1_canteiro_cabana")
	main.world.camera.zoom = Vector2.ONE
	for i in range(3):
		sim.dormir(false)
		sim.loc = "fazenda"
	sim.minute = 10.0 * 60.0
	await quadros(4)
	ok(ObrasProp_pronta(sim, "reforma_cabana"), "reforma concluida apos o prazo (dormindo)")
	main.world.camera.zoom = Vector2(0.9, 0.9)
	await foto("h1_cabana_pronta")
	main.world.camera.zoom = Vector2.ONE
	# ---- Casa de Beneficiamento: processa e recolhe pela tela
	sim.inv.mandioca = int(sim.inv.get("mandioca", 0)) + 6
	ok(await caminhar(Vector2i(45, 10), "fazenda"), "caminha ate a Casa de Beneficiamento")
	await virar("cima")
	await h1_usar_mao()
	var ben: Node = tela_com("_iniciar")
	ok(ben != null and main.pausado, "tela do beneficiamento abriu")
	await foto("h1_beneficiamento")
	ok(h1_pressiona(ben, "proc_farinha") and sim.beneficio.size() == 1, "botao Processar inicia a farinha")
	await quadros(2)
	if is_instance_valid(ben):
		h1_pressiona(ben, "fechar")
	await quadros(3)
	sim.dormir(false)
	sim.loc = "fazenda"
	await quadros(3)
	await virar("cima")
	var f0: int = int(sim.inv.get("farinha", 0))
	ok(sim.contexto().get("tipo", "") == "ben_recolher", "com produto pronto o contexto da mao e recolher (%s)" % str(sim.contexto().get("tipo", "")))
	await h1_usar_mao()
	ok(int(sim.inv.get("farinha", 0)) > f0 and sim.beneficio.is_empty(), "mao recolhe a farinha pronta direto, sem abrir a tela")
	await quadros(3)
	# ---- celeiro no lote sul_a (andando ate a placa)
	ok(await caminhar(Vector2i(6, 33), "fazenda"), "caminha ate a placa do lote da Nascente")
	await virar("cima")
	await h1_usar_mao()
	tela = tela_com("_construir")
	ok(tela != null, "tela da obra do lote abriu")
	ok(tela != null and tela.find_child("proj_estufa", true, false) != null and tela.find_child("proj_celeiro", true, false) != null, "lote livre oferece escolha celeiro/estufa")
	if tela != null:
		h1_pressiona(tela, "proj_estufa")
		await quadros(2)
		h1_pressiona(tela, "proj_celeiro")
		await quadros(2)
	await foto("h1_obra_dialogo_lote")
	ok(h1_pressiona(tela, "construir") and ObrasProp_em_andamento(sim, "celeiro"), "Construir encomenda o celeiro no lote")
	await quadros(3)
	if is_instance_valid(tela):
		h1_pressiona(tela, "fechar")
	await quadros(3)
	await foto("h1_canteiro_celeiro")
	for i in range(4):
		sim.dormir(false)
		sim.loc = "fazenda"
	sim.minute = 10.0 * 60.0
	await quadros(4)
	ok(ObrasProp_pronta(sim, "celeiro"), "celeiro pronto apos o prazo")
	main.world.camera.zoom = Vector2(0.9, 0.9)
	await foto("h1_celeiro_pronto")
	main.world.camera.zoom = Vector2.ONE
	sim.inv.racao = 20
	ok(await caminhar(Vector2i(8, 32), "celeiro"), "entra no celeiro andando pela porta")
	await foto("h1_celeiro_interior")
	ok(await caminhar(Vector2i(2, 7), "celeiro"), "caminha ate o cocho de racao")
	await virar("cima")
	await h1_usar_mao()
	ok(sim.silo > 0, "mao abastece o silo dentro do celeiro (%d)" % sim.silo)
	await foto("h1_celeiro_cocho")
	ok(await caminhar(Vector2i(7, 9), "fazenda"), "sai do celeiro pelo portao")
	# ---- estufa de mudas no lote sul_b: obra, plantio no inverno pela tela, colheita fora de estacao
	sim.gold += 2000
	sim.inv.madeira = int(sim.inv.get("madeira", 0)) + 20
	sim.inv.pedra = int(sim.inv.get("pedra", 0)) + 12
	ok(await caminhar(Vector2i(16, 33), "fazenda"), "caminha ate a placa do lote do Meio")
	await virar("cima")
	await h1_usar_mao()
	tela = tela_com("_construir")
	ok(tela != null, "tela da obra da estufa abriu (lote livre)")
	if tela != null:
		var bsel: Node = tela.find_child("construir", true, false)
		ok(bsel != null, "ha botao Construir")
		ok(tela.find_child("proj_celeiro", true, false) == null, "celeiro ja construido: so a estufa resta neste lote")
	await foto("h1_obra_dialogo_estufa")
	var ouro_e: int = sim.gold
	ok(h1_pressiona(tela, "construir") and ObrasProp_em_andamento(sim, "estufa") and sim.gold == ouro_e - 1400, "Construir encomenda a estufa (1400)")
	await quadros(3)
	if is_instance_valid(tela):
		h1_pressiona(tela, "fechar")
	await quadros(3)
	for i in range(5):
		sim.dormir(false)
		sim.loc = "fazenda"
	sim.minute = 10.0 * 60.0
	await quadros(4)
	ok(ObrasProp_pronta(sim, "estufa"), "estufa pronta apos o prazo")
	main.world.camera.zoom = Vector2(0.9, 0.9)
	await foto("h1_estufa_pronta")
	main.world.camera.zoom = Vector2.ONE
	sim.day = 100                               # inverno: o campo recusa tomate, a estufa nao
	sim.clima_forcado = "sol"; sim.clima = "sol"
	sim.minute = 10.0 * 60.0
	sim.inv.semente_tomate = 6
	ok(not sim.planta_em_epoca("tomate"), "inverno: tomate fora de epoca no campo")
	ok(await caminhar(Vector2i(16, 32), "estufa"), "entra na estufa andando pela porta")
	await foto("h1_estufa_interior_vazia")
	ok(await caminhar(Vector2i(3, 8), "estufa"), "caminha ate o canteiro esquerdo")
	await virar("cima")
	await h1_usar_mao()
	var est: Node = tela_com("_plantar")
	ok(est != null and main.pausado, "tela da estufa abriu")
	if est != null:
		ok(h1_pressiona(est, "plantar_tomate"), "botao Plantar planta o tomate no vaso")
		for i in range(5):
			h1_pressiona(est, "plantar_tomate")
		await quadros(2)
		await foto("h1_estufa_vasos")
		ok(sim.estufa.size() == 6, "6 vasos plantados em pleno inverno (%d)" % sim.estufa.size())
		h1_pressiona(est, "fechar")
	await quadros(3)
	var pos_e: Vector2 = sim.pos
	for i in range(6):
		sim.dormir(false)
	sim.loc = "estufa"; sim.pos = pos_e; sim.facing = "cima"
	sim.day = 100 + 6
	sim.minute = 10.0 * 60.0
	await quadros(3)
	await foto("h1_estufa_vasos_prontos")
	var tm0: int = int(sim.inv.get("tomate", 0))
	await h1_usar_mao()
	ok(int(sim.inv.get("tomate", 0)) >= tm0 + 6 and sim.estufa.is_empty(), "mao colhe os tomates de inverno da estufa")
	ok(await caminhar(Vector2i(6, 9), "fazenda"), "sai da estufa pela porta")
	# ---- save/recarga com tudo pronto
	var arq: String = "user://qa_h1.json"
	ok(sim.salvar(arq), "salva com obras prontas (v12)")
	var s3: RefCounted = FarmSim.new()
	ok(s3.carregar(arq) == "" and s3.obras == sim.obras and s3.silo == sim.silo and s3.lay.ativo("cabana") and s3.lay.ativo("celeiro_sul_a"), "recarrega obras, silo e cena reconstruida")

func ObrasProp_pronta(sim: RefCounted, id: String) -> bool:
	return preload("res://scripts/sim/obras_prop.gd").pronta(sim.obras, id)

func ObrasProp_em_andamento(sim: RefCounted, id: String) -> bool:
	return preload("res://scripts/sim/obras_prop.gd").em_andamento(sim.obras, id)


## H1: balcao do Bento em cena real com as melhorias das tres ferramentas de recurso (paginas, rotulos cabendo, pedido pelo botao).
func h1_oficina_melhorias(sim: RefCounted) -> void:
	print("--- H1 oficina: melhorias de machado/picareta/foice")
	sim.loc = "oficina"
	main.world.mostrar_local("oficina")
	sim.pos = sim._centro(Vector2i(12, 5))
	sim.facing = "cima"
	sim.minute = 600.0
	sim.gold = 5000
	sim.xp["coleta"] = int(Defs.XP_NIVEL[5])
	await quadros(3)
	main._abrir_catalogo("oficina")
	await quadros(4)
	var cat: Node = null
	for ch in main.get_children():
		if ch.has_method("fechar_menu"):
			cat = ch
	ok(cat != null, "balcao da oficina abriu o catalogo")
	if cat == null:
		return
	var ids: Array = []
	for e in sim.catalogo_oficina():
		ids.append(String(e.id))
	var visto: Array = []
	var paginas: int = maxi(1, ceili(float(ids.size()) / float(cat.POR_PAG)))
	for p in paginas:
		for b in cat.botoes:
			visto.append(String(b.text))
			var preco_vis: bool = (b.get_node("preco") as Label).visible
			ok(not preco_vis or b.get_minimum_size().x <= b.size.x - 46.0, "rotulo nao colide com o preco: '%s' (%.0f de %.0f px uteis)" % [String(b.text), b.get_minimum_size().x, b.size.x - 46.0])
		await foto("h1_oficina_pag%d" % (p + 1))
		if p + 1 < paginas:
			cat._pag(1)
			await quadros(2)
	var achou: int = 0
	for t in ["Machado", "Picareta", "Foice"]:
		for v in visto:
			if v.find(t) >= 0:
				achou += 1
				break
	ok(achou == 3, "as tres melhorias aparecem nas paginas do balcao (%d/3; %d paginas)" % [achou, paginas])
	cat.fechar_menu()
	await quadros(3)
	var ouro0: int = sim.gold
	var r: Dictionary = sim.comprar_servico("mel_machado", "oficina")
	ok(r.ok and sim.gold == ouro0 - 255 and sim.prog.servicos.has("machado"), "pedido do machado pelo balcao: -255 e servico em curso")
	ok(not main.pausado, "fechar devolve o jogo")
