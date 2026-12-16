extends "toques_mm42.gd"
## Toque de verdade no mesmo HUD da MM42. Testa inclusive a compra das
## duas ampliações de uma vez. O pedido nunca é convertido em vaga na carga.
const MAX_PILHA := preload("res://scripts/sim/estoque_tx.gd").MAX_PILHA
const NINHO := Vector2(279,118)
const PE := Vector2i(18,8)
var arquivo: String

func conferir(vagas: int, pendentes: int) -> void:
	m.world.atualizar(0.1)
	var srv = m.world._servico
	var t = srv.terreiro
	assert(s.vagas_galinheiro == vagas and int(s.entregas.get("ampliacao",0)) == pendentes)
	# Um estado de fachada por vez (arte PixelLab): obra > conjunto abrigo+alpendre > abrigo > fachada base.
	assert(srv.abrigo.is_visible_in_tree() == (vagas >= 6 and vagas != 8 and not (pendentes > 0 and vagas + 2*pendentes == 8)))
	var fachada_visivel := 0
	for estado in [srv.abrigo, srv.terreiro.obra_ninho, srv.terreiro.obra_saida, srv.terreiro.alpendre]:
		if estado.is_visible_in_tree():
			fachada_visivel += 1
	assert(fachada_visivel <= 1)
	assert(t.alpendre.is_visible_in_tree() == (vagas == 8))
	assert(t.obra_ninho.is_visible_in_tree() == (pendentes > 0 and vagas == 4))
	assert(t.obra_saida.is_visible_in_tree() == (pendentes > 0 and vagas == 6 and vagas + 2*pendentes == 8))
	assert(t.ovos.is_visible_in_tree() == (s.ovos_prontos > 0))
	assert(t.lote.is_visible_in_tree() == (s.ovos_prontos > 1))
	assert(s.bando.acesso == Vector2i(21,8))
	for x in range(18,22):
		var pe := Vector2i(x,8)
		assert(s._pe_livre(F._centro(pe),[]))
		assert(s.lay.bloqueada(pe + Vector2i.UP) == (x != 18))
		var ponto: Vector2 = [NINHO, Vector2(311,121), Vector2(325,121), Vector2(342,131)][x-18]
		assert(m.world.manejo_sob_toque(ponto,pe) == pe + Vector2i.UP)
	assert(m.world.manejo_sob_toque(Vector2(270,109),PE) == PE)
	assert(m.world.manejo_sob_toque(NINHO,PE+Vector2i.DOWN) == PE+Vector2i.DOWN)
	srv.mostrar_exterior(false,s)
	assert(not t.cesto.is_visible_in_tree() and m.world.manejo_sob_toque(NINHO,PE) == PE)
	srv.mostrar_exterior(true,s)

func reabrir(vagas: int, pendentes: int) -> void:
	var ouro: int = s.gold
	var itens: Dictionary = s.inv.duplicate()
	assert(s.salvar(arquivo) and s.carregar(arquivo) == "")
	assert(s.gold == ouro and s.inv == itens)
	conferir(vagas,pendentes)

func manejo() -> void:
	var srv = m.world._servico
	var t = srv.terreiro
	await preparar(PE)
	dedo(NINHO,true)
	dedo(NINHO,false,true)
	assert(s.ovos_prontos == 1 and s.inv.ovo == MAX_PILHA)
	clique(NINHO)
	assert(s.ovos_prontos == 1 and s.inv.ovo == MAX_PILHA)
	reabrir(4,0)
	s.inv.ovo = 0
	await preparar(PE)
	clique(NINHO)
	clique(NINHO)
	assert(s.inv.ovo == 1 and s.inv.racao == 1 and s.chocando.is_empty())
	reabrir(4,0)
	assert(not t.ovos.visible and not t.lote.visible)
	await preparar(Vector2i(19,8))
	clique(Vector2(311,121))
	clique(Vector2(311,121))
	assert(s.alimentadas == 1 and s.inv.racao == 0)
	reabrir(4,0)
	assert(t.porcao.is_visible_in_tree() and t.porcao.region_rect.size.x == 14 and not srv.racao_servida.visible)
	await preparar(Vector2i(20,8))
	clique(Vector2(325,121))
	assert(s.alimentadas == 1 and s.inv.racao == 0)
	s.inv.racao = 2
	clique(Vector2(325,121))
	clique(Vector2(325,121))
	reabrir(4,0)
	assert(s.alimentadas == 2 and s.inv.racao == 1)
	assert(not t.porcao.visible and srv.racao_servida.is_visible_in_tree())
	await preparar(PE)
	clique(NINHO)
	assert(s.inv.ovo == 1 and s.chocando.is_empty())

func ampliar() -> void:
	s.gold = 1800
	s.loc = "oficina"
	s.pos = F._centro(Vector2i(12,5))
	s.facing = "cima"
	assert(s.comprar_servico("ampliacao","oficina").ok and s.gold == 1200)
	s.loc = "fazenda"
	s.pos = F._centro(PE)
	reabrir(4,1)
	await preparar(Vector2i(21,8))
	clique(Vector2(342,131))
	assert(m.hud.confirmacao.text.begins_with("Abrigo") and s.chocando.is_empty())
	s.dormir(false)
	s.loc = "fazenda"
	s.pos = F._centro(Vector2i(18,10))
	s.minute = 675
	s.clima = "sol"
	reabrir(6,0)
	assert(s.ovos_prontos == 2 and m.world._servico.terreiro.lote.is_visible_in_tree())
	assert(s.comprar("ampliacao").ok and s.gold == 600)
	reabrir(6,1)
	assert(s.comprar("ampliacao").motivo == "ampliacao_maxima" and s.gold == 600)
	s.dormir(false)
	s.loc = "fazenda"
	s.pos = F._centro(Vector2i(18,10))
	s.minute = 675
	s.clima = "sol"
	reabrir(8,0)
	assert(s.comprar("ampliacao").motivo == "ampliacao_maxima" and s.gold == 600)
	for tempo in ["sol","chuva","sol"]:
		s.clima = tempo
		for i in 700:
			s.tick_mundo(0.05)
			for b in s.bando.birds:
				assert(b.abrigada or s.bando.pe_livre(b.pos))
		conferir(8,0)
		assert(m.world._servico.abertura.visible == (tempo == "sol"))
	s.minute = 1280
	for i in 700:
		s.tick_mundo(0.05)
	conferir(8,0)
	assert(m.world.varanda.pontos.galinheiro.janela.visible and not m.world._servico.abertura.visible)

func compostagem() -> void:
	var srv = m.world._servico
	var respiga: Sprite2D = srv.terreiro.respiga
	assert(respiga.global_position == Vector2(237,112) and respiga.scale == Vector2.ONE)
	for x in [14,15]:
		assert(s._pe_livre(F._centro(Vector2i(x,9)),[]))
		assert(s.lay.gatilho(Vector2i(x,8)).tipo == "composteira")
	s.composto.cama = F.Compostagem.CUSTO
	s.composto.residuos = F.Compostagem.CUSTO
	await preparar(Vector2i(14,9))
	s.facing = "cima"
	assert(not respiga.visible and s.contexto().tipo == "iniciar_composto")
	assert(s.usar().ok and s.composto.cama == 0 and s.composto.residuos == 0)
	for noite in F.Compostagem.NOITES:
		reabrir(8,0)
		assert(s.estado_composteira() == "ativa" and respiga.is_visible_in_tree())
		assert(s.composto.noites == F.Compostagem.NOITES - noite)
		s.dormir(false)
		s.loc = "fazenda"
		s.pos = F._centro(Vector2i(15,9))
		s.facing = "cima"
	reabrir(8,0)
	assert(s.estado_composteira() == "pronta" and respiga.is_visible_in_tree())
	srv.mostrar_exterior(false,s)
	assert(not respiga.visible)
	srv.mostrar_exterior(true,s)
	await preparar(Vector2i(15,10))
	s.facing = "cima"
	assert(s.recolher_composto().motivo == "longe")
	clique(Vector2(237,96))
	assert(s.composto.pronto == F.Compostagem.RENDIMENTO and respiga.visible)
	await preparar(Vector2i(15,9))
	s.facing = "cima"
	assert(s.contexto().tipo == "recolher_adubo")
	s.inv.adubo = MAX_PILHA
	assert(s.usar().motivo == "limite_quantidade")
	reabrir(8,0)
	assert(respiga.visible and s.inv.adubo == MAX_PILHA)
	s.inv.adubo = 0
	assert(s.usar().ok and not s.usar().ok)
	reabrir(8,0)
	assert(not respiga.visible and s.inv.adubo == F.Compostagem.RENDIMENTO)
	print("RESPIGA_MM49_OK ",s.avatar)

func rodar() -> void:
	for pessoa in ["feminino","masculino"]:
		arquivo = "user://mm49_terreiro_" + pessoa + ".json"
		s = F.new()
		s.avatar = pessoa
		s.day = 68
		s.minute = 675
		s.alimentadas = 0
		s.ovos_prontos = 1
		s.inv.ovo = MAX_PILHA
		s.inv.racao = 1
		assert(s.salvar(arquivo))
		m.save_path = arquivo
		root.add_child(m)
		m.set_process(false)
		await process_frame
		assert(m._escolher_titulo(true))
		s = m.sim
		assert(s.avatar == pessoa)
		conferir(4,0)
		await manejo()
		await ampliar()
		s.vagas_galinheiro = 4
		s.gold = 1200
		assert(s.comprar("ampliacao").ok and s.comprar("ampliacao").ok and s.gold == 0)
		reabrir(4,2)
		s.dormir(false)
		s.loc = "fazenda"
		s.pos = F._centro(Vector2i(18,10))
		reabrir(8,0)
		await compostagem()
		m.queue_free()
		await process_frame
		if pessoa == "feminino":
			m = Main.new()
		print("BAIAS_MM49_OK ", pessoa)
	print("TERREIRO_MM49_OK")
	quit()
