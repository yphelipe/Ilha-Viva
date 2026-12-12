extends SceneTree
## MM17-H1 | Obras da propriedade: encomenda atomica, prazo, troca ruina->cabana, celeiro em lote, silo, beneficiamento, coleta de materiais, save v12.
const FarmSim = preload("res://scripts/sim/farm_sim.gd")
const ObrasProp = preload("res://scripts/sim/obras_prop.gd")
const Defs = preload("res://scripts/sim/defs.gd")
const Colecoes = preload("res://scripts/sim/colecoes.gd")
const EstoqueTx = preload("res://scripts/sim/estoque_tx.gd")
var checks: int = 0
var falhas: int = 0

func _init() -> void:
	call_deferred("rodar")

func check(ok: bool, msg: String) -> void:
	checks += 1
	if not ok:
		falhas += 1
		push_error("FALHA: " + msg)

func ficar(s: Object, c: Vector2i, dir: String) -> void:
	s.loc = "fazenda"
	s.pos = FarmSim._centro(c)
	s.facing = dir

## Coloca o jogador DENTRO de uma sala (celeiro/estufa) numa celula local, de frente para `dir`.
func dentro(s: Object, sala: String, c: Vector2i, dir: String) -> void:
	s.loc = sala
	s.pos = FarmSim._centro(c)
	s.facing = dir

func novo() -> Object:
	var s = FarmSim.new()
	s.clima_forcado = "sol"
	return s

func rodar() -> void:
	root.content_scale_size = Vector2i(480, 270)
	root.size = Vector2i(480, 270)
	await process_frame
	var s = novo()
	check(s.obras.is_empty() and s.silo == 0 and s.beneficio.is_empty(), "estado inicial sem obras")
	check(s.lay.ativo("ruina") and not s.lay.ativo("cabana"), "inicio: ruina presente, cabana ausente")
	check(s.lay.ativo("placa_lote_a") and not s.lay.ativo("placa_obra_a") and not s.lay.ativo("celeiro_sul_a"), "inicio: lote livre com placa de venda")
	# ---- recusas sem efeito (atomicidade)
	var antes: Dictionary = s.para_dict().duplicate(true)
	check(String(ObrasProp.encomendar(s, "reforma_cabana").motivo) == "longe_da_obra", "longe da ruina: recusa")
	ficar(s, Vector2i(46, 9), "cima")
	check(String(s.lay.gatilho(s.alvo()).get("tipo", "")) == "obra", "gatilho da ruina existe em (46,8)")
	check(String(ObrasProp.encomendar(s, "reforma_cabana").motivo) == "pre_dia", "dia 1: recusa pre_dia")
	s.day = 3
	s.gold = 100
	check(String(ObrasProp.encomendar(s, "reforma_cabana").motivo) == "sem_moedas", "sem moedas")
	s.gold = 480
	check(String(ObrasProp.encomendar(s, "reforma_cabana").motivo) == "sem_madeira", "sem madeira")
	s.inv.madeira = 10
	check(String(ObrasProp.encomendar(s, "reforma_cabana").motivo) == "sem_pedra", "sem pedra")
	check(String(ObrasProp.encomendar(s, "inexistente").motivo) == "projeto_desconhecido", "projeto desconhecido")
	check(String(ObrasProp.encomendar(s, "reforma_cabana", "sul_a").motivo) == "lote_invalido", "obra fixa nao aceita lote")
	check(s.gold == 480 and int(s.inv.madeira) == 10 and s.obras.is_empty(), "recusas nao cobram nada")
	# ---- encomenda valida
	s.inv.pedra = 6
	var r: Dictionary = ObrasProp.encomendar(s, "reforma_cabana")
	check(r.ok, "encomenda reforma da cabana")
	check(s.gold == 0 and int(s.inv.madeira) == 0 and int(s.inv.pedra) == 0, "cobra moedas e materiais")
	check(ObrasProp.em_andamento(s.obras, "reforma_cabana") and not ObrasProp.pronta(s.obras, "reforma_cabana"), "obra em andamento")
	check(String(ObrasProp.encomendar(s, "reforma_cabana").motivo) == "ja_encomendada", "nao encomenda duas vezes")
	check(s.lay.ativo("ruina") and s.lay.ativo("canteiro_cabana_b") and not s.lay.ativo("cabana"), "durante a obra: ruina + canteiro, sem cabana")
	# ---- save no meio da obra (v12) e recarga
	var d: Dictionary = s.para_dict()
	check(int(d.versao) == Defs.SAVE_VERSION_OBRAS, "save com obra usa versao 12")
	check(FarmSim.validar(d) == "", "save v12 valido: " + FarmSim.validar(d))
	var s2 = novo()
	check(s2.de_dict(d) == "", "recarrega save v12")
	check(ObrasProp.em_andamento(s2.obras, "reforma_cabana") and int(s2.obras.reforma_cabana.pronta) == 3 + 3, "obra em andamento sobrevive ao save")
	check(s2.gold == 0, "moedas preservadas")
	# ---- prazo: 3 dias
	s.dormir(false)
	check(not ObrasProp.pronta(s.obras, "reforma_cabana"), "dia +1: ainda em obra")
	s.dormir(false)
	check(not ObrasProp.pronta(s.obras, "reforma_cabana"), "dia +2: ainda em obra")
	s.dormir(false)
	check(ObrasProp.pronta(s.obras, "reforma_cabana"), "dia +3: obra pronta")
	check(s.lay.ativo("cabana") and not s.lay.ativo("ruina") and not s.lay.ativo("canteiro_cabana_b"), "pronta: cabana substitui ruina e canteiro")
	check(s.bloqueada(Vector2i(43, 4)) and s.bloqueada(Vector2i(43, 8 - 3)), "cabana bloqueia a propria pegada")
	var s3 = novo()
	check(s3.de_dict(s.para_dict()) == "" and ObrasProp.pronta(s3.obras, "reforma_cabana") and s3.lay.ativo("cabana"), "obra pronta sobrevive ao save e reconstroi a cena")
	# ---- seguranca: obra que termina sobre o jogador o realoca para um pe livre (sem prender)
	var sp = novo()
	sp.day = 3
	sp.gold = 480
	sp.inv.madeira = 10
	sp.inv.pedra = 6
	ficar(sp, Vector2i(46, 9), "cima")
	check(ObrasProp.encomendar(sp, "reforma_cabana").ok, "encomenda para teste de realocacao")
	sp.pos = FarmSim._centro(Vector2i(49, 7))     # celula que so vira solida com a cabana pronta (canteiro nao a cobre em colisao... o jogador esta dentro dela ao fim)
	sp.loc = "fazenda"
	for i in range(3):
		sp.dormir(false)
	check(ObrasProp.pronta(sp.obras, "reforma_cabana"), "obra do teste de realocacao concluiu")
	check(sp._pe_livre(sp.pos) and not sp.bloqueada(sp.celula()), "jogador dentro da nova pegada e realocado para pe livre")
	# ---- Casa de Beneficiamento
	ficar(s, Vector2i(45, 10), "cima")
	check(String(s.lay.gatilho(s.alvo()).get("tipo", "")) == "beneficio", "gatilho da maquina")
	check(String(ObrasProp.ben_iniciar(s, "farinha").motivo) == "faltam_ingredientes", "sem mandioca: recusa")
	s.inv.mandioca = 7
	var ben_antes: Dictionary = s.para_dict().duplicate(true)
	# Duas bancadas, um comando. A saída fica reservada até caber inteira.
	var dupla := novo()
	check(dupla.de_dict(ben_antes) == "", "reabre na máquina")
	for invalido in [false, "2", 1.5, 0, 3, INF]:
		check(not ObrasProp.ben_iniciar(dupla,"farinha",invalido).ok and dupla.para_dict() == ben_antes, "quantidade de lotes inválida")
	dupla.inv.mandioca = 5
	var sem_insumos: Dictionary = dupla.para_dict()
	check(not ObrasProp.ben_iniciar(dupla,"farinha",2).ok and dupla.para_dict() == sem_insumos, "não inicia metade da encomenda")
	var amostra := novo()
	check(amostra.de_dict(sem_insumos) == "", "reabre para comparar venda")
	check(amostra._receber("mandioca",1,true) and amostra.valor_na_mochila("mandioca",6) == amostra.valor_item("mandioca",6) + 9,"alternativa inclui seleção")
	dupla.inv.mandioca = 7
	var tela = preload("res://scripts/ui/beneficio_ui.gd").new()
	root.add_child(tela)
	tela.abrir(dupla,ThemeDB.fallback_font)
	var toque := InputEventScreenTouch.new()
	toque.pressed = true
	tela.seletor.gui_input.emit(toque)
	await process_frame
	check(tela.lotes == 2 and not tela.botoes.farinha.disabled, "duas bancadas por toque")
	check(tela.seletor.text.contains("2 livres"), "mostra capacidade antes da reserva")
	var comparou := false
	for linha in tela.lista.get_children():
		if linha is Label and linha.text.contains("Dif. hoje: +190"):
			comparou = true
	check(comparou, "mostra diferença entre vender seis raízes e quatro farinhas")
	if OS.get_environment("MM22C_OUT") != "" and DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(OS.get_environment("MM22C_OUT") + "/oferta_mm23.png")
	tela.botoes.farinha.gui_input.emit(toque)
	await process_frame
	check(dupla.beneficio.size() == 2 and dupla.inv.mandioca == 1 and tela.botoes.farinha.disabled, "reserva seis raízes e ocupa duas bancadas")
	check(tela.seletor.disabled and tela.seletor.text == "Sem vagas", "bloqueia seleção sem vaga")
	if OS.get_environment("MM22C_OUT") != "" and DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(OS.get_environment("MM22C_OUT") + "/bancadas.png")
	tela.fechar_menu()
	var fila_dupla: Dictionary = dupla.para_dict()
	check(fila_dupla.versao == 20 and fila_dupla.beneficio[0].qtd == 2, "saída registrada na contratação")
	var migrar := fila_dupla.duplicate(true)
	migrar.versao = 12
	for lote in migrar.beneficio:
		lote.erase("qtd")
	check(dupla.de_dict(migrar) == "" and dupla.para_dict() == fila_dupla, "migra lotes v12 sem cobrar")
	for q in [0, 1.5, 3, "2", true]:
		var ruim := fila_dupla.duplicate(true)
		ruim.beneficio[0].qtd = q
		check(dupla.de_dict(ruim) != "" and dupla.para_dict() == fila_dupla, "recusa rendimento adulterado")
	check(not ObrasProp.ben_recolher(dupla).ok and dupla.para_dict() == fila_dupla, "sem coleta antecipada")
	dupla.dormir(false)
	dupla.inv.farinha = EstoqueTx.MAX_PILHA-3
	var cheia: Dictionary = dupla.para_dict()
	check(dupla.de_dict(JSON.parse_string(JSON.stringify(cheia))) == "" and not ObrasProp.ben_recolher(dupla).ok and dupla.para_dict() == cheia, "salva e conserva quatro saídas")
	dupla.inv.farinha -= 1
	check(ObrasProp.ben_recolher(dupla).ok and dupla.inv.farinha == EstoqueTx.MAX_PILHA and not ObrasProp.ben_recolher(dupla).ok, "recolhe as duas bancadas uma vez")
	check(ObrasProp.ben_iniciar(s, "farinha").ok, "inicia farinha (3 mandioca)")
	check(int(s.inv.mandioca) == 4 and s.beneficio.size() == 1, "consome ingredientes, ocupa a fila")
	check(String(ObrasProp.ben_iniciar(s, "farinha").motivo) == "maquina_cheia" or ObrasProp.capacidade_beneficio() > 1, "capacidade da maquina respeitada")
	if ObrasProp.capacidade_beneficio() > 1:
		ObrasProp.ben_iniciar(s, "farinha")
	check(String(ObrasProp.ben_recolher(s).motivo) == "nada_pronto", "antes do prazo nao recolhe")
	check(not Colecoes.descoberto(s.prog.stats, "farinha"), "caderno: encomendar ou esperar nao registra produto")
	s.dormir(false)
	# Dois produtos prontos: recusa total quando só um não cabe.
	var lotes_mistos = novo()
	check(lotes_mistos.de_dict(s.para_dict())=="","fixture de máquina real")
	lotes_mistos.beneficio=[{"r":"farinha","pronto":lotes_mistos.day},{"r":"queijo_fresco","pronto":lotes_mistos.day}]
	lotes_mistos.inv.queijo_fresco=EstoqueTx.MAX_PILHA
	var estoque_antes: Dictionary=lotes_mistos.para_dict().duplicate(true)
	check(ObrasProp.ben_recolher(lotes_mistos).motivo=="limite_quantidade" and lotes_mistos.para_dict()==estoque_antes,"máquina cheia preserva os dois lotes, XP e descobertas")
	var reaberto_lotes=novo()
	check(reaberto_lotes.de_dict(JSON.parse_string(JSON.stringify(estoque_antes)))=="" and reaberto_lotes.beneficio.size()==2,"fila recusada sobrevive ao save")
	reaberto_lotes.inv.queijo_fresco=0
	var recebidos: Dictionary=ObrasProp.ben_recolher(reaberto_lotes)
	check(recebidos.ok and reaberto_lotes.beneficio.is_empty() and int(reaberto_lotes.inv.queijo_fresco)==int(recebidos.itens.queijo_fresco) and int(reaberto_lotes.inv.farinha)==int(estoque_antes.inv.get("farinha",0))+int(recebidos.itens.farinha),"recolhe os dois produtos após liberar espaço")
	check(ObrasProp.ben_recolher(reaberto_lotes).motivo=="nada_pronto","lotes recolhidos não se repetem")
	var qtd0: int = int(s.inv.get("farinha", 0))
	var rr: Dictionary = ObrasProp.ben_recolher(s)
	check(rr.ok and int(s.inv.farinha) > qtd0, "dia seguinte: recolhe farinha")
	check(s.beneficio.is_empty(), "fila esvazia ao recolher")
	check(Colecoes.descoberto(s.prog.stats, "farinha") and int(s.prog.stats.get("beneficiou_farinha", 0)) == int(s.inv.farinha) - qtd0, "caderno: somente produtos efetivamente recolhidos contam")
	check(ben_antes != s.para_dict(), "estado mudou")
	# Cadeia leiteira: compra/ordenha registradas no gado_tests; bancada real transforma leite.
	s.inv.leite = 2
	var d_queijo: Dictionary = s.para_dict().duplicate(true)
	check(ObrasProp.ben_iniciar(s, "queijo_fresco").ok and int(s.inv.leite) == 0, "queijo consome dois leites")
	check(ObrasProp.ben_recolher(s).motivo == "nada_pronto" and not Colecoes.descoberto(s.prog.stats, "queijo_fresco"), "queijo exige esperar e recolher")
	var save_queijo = novo()
	check(save_queijo.de_dict(s.para_dict()) == "" and save_queijo.beneficio.size() == 1 and save_queijo.beneficio[0].r == "queijo_fresco", "fila de queijo persiste no save")
	s.dormir(false)
	check(ObrasProp.ben_recolher(s).ok and int(s.inv.queijo_fresco) == 1 and Colecoes.descoberto(s.prog.stats, "queijo_fresco"), "recolher registra queijo")
	check(s.para_dict() != d_queijo and s.preco_venda("queijo_fresco") >= 185, "produto vendavel com valor agregado")
	# ---- celeiro em lote
	ficar(s, Vector2i(6, 33), "cima")
	check(String(s.lay.gatilho(s.alvo()).get("lote", "")) == "sul_a", "placa do lote sul_a")
	s.gold = 2000
	s.inv.madeira = 40
	s.inv.pedra = 30
	s.vagas_galinheiro = 4
	check(String(ObrasProp.encomendar(s, "celeiro", "sul_a").motivo) == "pre_vagas", "celeiro exige vagas do galinheiro")
	s.vagas_galinheiro = 6
	check(String(ObrasProp.encomendar(s, "celeiro", "sul_z").motivo) == "lote_invalido", "lote inexistente")
	s.soil[Vector2i(5, 28)] = {"lavrado": true, "molhado": false}
	check(String(ObrasProp.encomendar(s, "celeiro", "sul_a").motivo) == "terreno_ocupado", "lote lavrado nao recebe obra")
	s.soil.erase(Vector2i(5, 28))
	ficar(s, Vector2i(6, 29), "baixo")
	s.pos = FarmSim._centro(Vector2i(6, 31))
	var gj: Dictionary = s.lay.gatilho(Vector2i(6, 32))
	check(String(gj.get("tipo", "")) == "obra_lote", "gatilho obra_lote")
	s.pos = FarmSim._centro(Vector2i(6, 33))
	s.facing = "cima"
	var ouro0: int = s.gold
	check(ObrasProp.encomendar(s, "celeiro", "sul_a").ok, "encomenda o celeiro no lote sul_a")
	check(s.gold == ouro0 - 900 and int(s.inv.madeira) == 24 and int(s.inv.pedra) == 20, "cobra 900 / 16 madeira / 10 pedra")
	check(s.lay.ativo("placa_obra_a") and not s.lay.ativo("placa_lote_a") and s.lay.ativo("canteiro_sul_a"), "lote vira canteiro com placa de obra")
	check(String(ObrasProp.encomendar(s, "celeiro", "sul_b").motivo) == "ja_encomendada", "so um celeiro")
	for i in range(4):
		s.dormir(false)
	check(ObrasProp.pronta(s.obras, "celeiro", "sul_a") and s.lay.ativo("celeiro_sul_a") and not s.lay.ativo("canteiro_sul_a"), "celeiro pronto em 4 dias")
	# ---- silo
	ficar(s, Vector2i(8, 33), "cima")
	check(String(s.lay.gatilho(s.alvo()).get("tipo", "")) == "sala:celeiro", "a porta do celeiro leva ao interior")
	var portal_c: Dictionary = s.lay.portal_sala("celeiro")
	check(not portal_c.is_empty() and portal_c.retorno == Vector2i(8, 33), "portal do celeiro derivado do edificio erguido (retorno %s)" % str(portal_c.get("retorno", "")))
	dentro(s, "celeiro", Vector2i(2, 7), "cima")
	check(s.lay.sala_gatilho(s.alvo(), "celeiro") == "silo" and String(s.contexto().get("tipo", "")) in ["silo", "silo_info"], "dentro do celeiro o cocho e o silo")
	s.inv.racao = 0
	check(String(ObrasProp.silo_abastecer(s).motivo) == "sem_racao", "silo sem racao no inventario")
	s.inv.racao = 100
	var sv: Dictionary = ObrasProp.silo_abastecer(s)
	check(sv.ok and s.silo == ObrasProp.silo_cap() and int(s.inv.racao) == 100 - ObrasProp.silo_cap(), "silo enche ate a capacidade")
	check(String(ObrasProp.silo_abastecer(s).motivo) == "silo_cheio", "silo cheio recusa")
	var silo0: int = s.silo
	s.dormir(false)
	check(s.silo <= silo0, "silo alimenta o bando ao amanhecer (nunca aumenta sozinho)")
	# ---- estufa de mudas (lote sul_b): vasos fora de estacao, sem regar
	var sq = novo()
	sq.day = 5
	sq.gold = 3000
	sq.inv.madeira = 40
	sq.inv.pedra = 30
	ficar(sq, Vector2i(16, 33), "cima")
	check(String(ObrasProp.encomendar(sq, "estufa", "sul_b").motivo) == "pre_dia", "estufa exige dia 8")
	check(sq.gold == 3000, "recusa da estufa nao cobra")
	s.gold = 3000
	s.inv.madeira = 40
	s.inv.pedra = 30
	ficar(s, Vector2i(16, 33), "cima")
	check(String(ObrasProp.encomendar(s, "estufa", "sul_a").motivo) == "lote_ocupado", "lote do celeiro nao recebe a estufa")
	check(String(s.lay.gatilho(s.alvo()).get("lote", "")) == "sul_b", "placa do lote sul_b")
	var ouro_e: int = s.gold
	check(ObrasProp.encomendar(s, "estufa", "sul_b").ok, "encomenda a estufa no lote sul_b")
	check(s.gold == ouro_e - 1400 and int(s.inv.madeira) == 22 and int(s.inv.pedra) == 20, "cobra 1400 / 18 madeira / 10 pedra")
	check(s.lay.ativo("placa_obra_b") and s.lay.ativo("canteiro_sul_b") and not s.lay.ativo("estufa_sul_b"), "lote sul_b vira canteiro (qualquer projeto)")
	for i in range(5):
		s.dormir(false)
	check(ObrasProp.pronta(s.obras, "estufa", "sul_b") and s.lay.ativo("estufa_sul_b") and not s.lay.ativo("canteiro_sul_b"), "estufa pronta em 5 dias")
	ficar(s, Vector2i(16, 33), "cima")
	check(String(s.lay.gatilho(s.alvo()).get("tipo", "")) == "sala:estufa" and not s.lay.portal_sala("estufa").is_empty(), "a porta da estufa leva ao interior")
	# travessia real pela porta (movimento, sem teleporte): entra, vaso visivel no layout, sai pelo mesmo limiar
	var pt = novo()
	pt.de_dict(s.para_dict())
	pt.minute = 600.0
	pt.loc = "fazenda"
	pt.pos = FarmSim._centro(Vector2i(16, 33))
	for i in range(180):
		pt.mover(Vector2.UP, 0.02)
		if pt.loc != "fazenda":
			break
	check(pt.loc == "estufa" and pt.celula() == Vector2i(6, 8), "entra na estufa andando pela porta (%s %s)" % [pt.loc, str(pt.celula())])
	for i in range(180):
		pt.mover(Vector2.DOWN, 0.02)
		if pt.loc == "fazenda":
			break
	check(pt.loc == "fazenda" and pt.celula() == Vector2i(16, 33), "sai da estufa andando e volta ao lote")
	# colisao interna: canteiro e barril bloqueiam, corredor livre
	check(pt.lay.sala_bloqueada(Vector2i(3, 6), "estufa") and pt.lay.sala_bloqueada(Vector2i(5, 4), "estufa") and not pt.lay.sala_bloqueada(Vector2i(7, 6), "estufa"), "canteiros/barril bloqueiam; corredor livre")
	dentro(s, "estufa", Vector2i(3, 8), "cima")
	check(s.lay.sala_gatilho(s.alvo(), "estufa") == "estufa", "dentro da estufa o canteiro e o ponto de plantio")
	s.day = 100          # inverno: nada pode ser plantado no campo
	s.estufa = []
	check(s.estacao() == 3 and not s.planta_em_epoca("tomate"), "inverno: campo recusa tomate")
	s.inv.semente_tomate = 0
	check(String(ObrasProp.est_plantar(s, "tomate").motivo) == "sem_sementes", "estufa sem semente recusa")
	s.inv.semente_tomate = 9
	for i in range(ObrasProp.est_cap()):
		check(ObrasProp.est_plantar(s, "tomate").ok, "vaso %d plantado no inverno" % (i + 1))
	check(String(ObrasProp.est_plantar(s, "tomate").motivo) == "estufa_cheia" and int(s.inv.semente_tomate) == 9 - ObrasProp.est_cap(), "7o vaso recusado sem consumir semente")
	var antes_est: Dictionary = s.para_dict().duplicate(true)
	check(String(ObrasProp.est_colher(s).motivo) == "nada_pronto" and s.para_dict() == antes_est, "antes do prazo nada a colher (sem efeito)")
	var s5 = novo()
	check(s5.de_dict(s.para_dict()) == "" and s5.estufa.size() == ObrasProp.est_cap(), "estufa com vasos sobrevive ao save v12")
	for i in range(6):
		s.dormir(false)
	check(ObrasProp.est_prontos(s) == ObrasProp.est_cap(), "6 dias depois todos prontos")
	var t0: int = int(s.inv.get("tomate", 0))
	var estufa_erro=novo()
	check(estufa_erro.de_dict(s.para_dict())=="","fixture de estufa pronta")
	estufa_erro.inv.tomate=EstoqueTx.MAX_PILHA
	var estufa_antes: Dictionary=estufa_erro.para_dict().duplicate(true)
	check(ObrasProp.est_colher(estufa_erro).motivo=="limite_quantidade" and estufa_erro.para_dict()==estufa_antes,"estufa não perde cultivos ou concede XP se não couber")
	estufa_erro.inv.tomate=0
	check(ObrasProp.est_colher(estufa_erro).ok and int(estufa_erro.inv.tomate)==ObrasProp.est_cap() and estufa_erro.estufa.is_empty(),"estufa recolhe todos quando cabe")
	check(s.contexto().get("tipo", "") == "estufa_colher", "contexto da mao e colher")
	check(s.usar().ok and int(s.inv.tomate) == t0 + ObrasProp.est_cap() and s.estufa.is_empty(), "colhe os 6 tomates de inverno")
	check(Colecoes.descoberto(s.prog.stats, "tomate") and int(s.prog.stats.get("colheu_estufa_tomate", 0)) == ObrasProp.est_cap(), "caderno: estufa registra cultura sem alterar o contador legado de colheita")
	var rv: Dictionary = s.para_dict().duplicate(true)
	rv.estufa = [{"c": "cultura_falsa", "pronto": 5}]
	check(FarmSim.validar(rv) != "", "vaso com cultura invalida rejeitado")
	rv = s.para_dict().duplicate(true)
	rv.estufa = [{"c": "nabo", "pronto": 5}, {"c": "nabo", "pronto": 5}, {"c": "nabo", "pronto": 5}, {"c": "nabo", "pronto": 5}, {"c": "nabo", "pronto": 5}, {"c": "nabo", "pronto": 5}, {"c": "nabo", "pronto": 5}]
	check(FarmSim.validar(rv) != "", "estufa acima da capacidade rejeitada")
	var lucro_dia: float = 0.0
	for cid in Defs.CROPS.keys():
		var cr2: Dictionary = Defs.CROPS[cid]
		lucro_dia = maxf(lucro_dia, float(int(cr2.venda) - int(cr2.semente)) / float(cr2.dias) * float(ObrasProp.est_cap()))
	check(lucro_dia <= 80.0, "lucro maximo da estufa (%.0f/dia) nao passa de 80 moedas/dia" % lucro_dia)
	# ---- save final e rejeicao de corrupcao
	var df: Dictionary = s.para_dict()
	check(FarmSim.validar(df) == "", "save final valido")
	var ruim: Dictionary = df.duplicate(true)
	ruim.obras.celeiro.estado = "voando"
	check(FarmSim.validar(ruim) != "", "estado invalido rejeitado")
	ruim = df.duplicate(true)
	ruim.obras.celeiro.lote = "lote_que_nao_existe"
	check(FarmSim.validar(ruim) != "", "lote invalido rejeitado")
	ruim = df.duplicate(true)
	ruim.obras.fantasma = {"estado": "pronta", "lote": "", "pedido": 1, "pronta": 2}
	check(FarmSim.validar(ruim) != "", "obra desconhecida rejeitada")
	ruim = df.duplicate(true)
	ruim.silo = 100000
	check(FarmSim.validar(ruim) != "", "silo acima da capacidade rejeitado")
	# ---- coleta de materiais: pedra some (nao rebrota), galhada rebrota
	var s4 = novo()
	var achou_pedra: bool = false
	var achou_galho: bool = false
	for o in s4.lay.objects:
		if o.has("recurso") and not achou_pedra and String(o.tipo) == "pedra":
			achou_pedra = true
			var c: Vector2i = Vector2i(int(o.x), int(o.y))
			ficar(s4, c + Vector2i(0, 1), "cima")
			s4.tool_idx = 3
			var m0: int = int(s4.inv.get("pedra", 0))
			var ru: Dictionary = s4.usar() if s4.recurso_disponivel(String(o.id)) else {"ok": false}
			check(ru.ok and int(s4.inv.get("pedra", 0)) > m0, "coleta pedra solta: " + String(o.id))
			check(not s4.recurso_disponivel(String(o.id)) and not s4.bloqueada(c), "pedra coletada some do mapa e da colisao")
		if o.has("recurso") and not achou_galho and String(o.tipo) == "galhada":
			achou_galho = true
			check(int(o.recurso.get("rebrota", 0)) > 0, "galhada tem prazo de rebrota")
	check(achou_pedra and achou_galho, "layout tem pedras e galhadas coletaveis")
	# ---- segurança do contexto físico: uma placa não autoriza encomenda em outro lote.
	var contexto = novo()
	contexto.day = 10
	contexto.gold = 5000
	contexto.inv.madeira = 100
	contexto.inv.pedra = 100
	contexto.vagas_galinheiro = 6
	ficar(contexto, Vector2i(6,33), "cima")
	var estado0: Dictionary = contexto.para_dict().duplicate(true)
	check(ObrasProp.encomendar(contexto,"estufa","sul_b").motivo=="obra_local_incorreto" and contexto.para_dict()==estado0,"placa A nao autoriza estufa B; recusa atomica")
	check(ObrasProp.encomendar(contexto,"celeiro","sul_c").motivo=="obra_local_incorreto" and contexto.para_dict()==estado0,"placa A nao autoriza celeiro C")
	check(ObrasProp.encomendar(contexto,"reforma_cabana").motivo=="obra_local_incorreto" and contexto.para_dict()==estado0,"placa de lote nao autoriza reforma fixa")
	ficar(contexto,Vector2i(46,9),"cima")
	estado0=contexto.para_dict().duplicate(true)
	check(ObrasProp.encomendar(contexto,"estufa","sul_a").motivo=="obra_local_incorreto" and contexto.para_dict()==estado0,"ruina nao autoriza obra de lote")
	ficar(contexto,Vector2i(16,33),"cima")
	check(ObrasProp.encomendar(contexto,"estufa","sul_b").ok and String(contexto.obras.estufa.lote)=="sul_b","placa correta autoriza a obra")
	# ---- placa do lote: com varios projetos oferece escolha; projeto ja encomendado em outro lote sai da lista
	var s7 = novo()
	var c7: Dictionary = s7._ctx_obra("", "sul_c")
	check(String(c7.get("tipo", "")) == "obra" and String(c7.rotulo).begins_with("Obras do lote"), "lote livre com 2 projetos oferece escolha")
	s7.obras["celeiro"] = {"estado": "andamento", "lote": "sul_a", "pedido": 1, "pronta": 99}
	var c8: Dictionary = s7._ctx_obra("", "sul_c")
	check(String(c8.get("projeto", "")) == "estufa" and String(c8.rotulo) == "Construir a estufa de mudas", "celeiro ja existe em outro lote: a placa passa a oferecer so a estufa (%s)" % String(c8.get("rotulo", "")))
	s7.obras["estufa"] = {"estado": "andamento", "lote": "sul_b", "pedido": 1, "pronta": 99}
	check(String(s7._ctx_obra("", "sul_c").get("tipo", "")) == "nada", "lote livre sem projeto restante: nada a oferecer")
	# ---- balanceamento: beneficiar compensa (+25%..+60% sobre vender cru), mas nao domina a economia
	for rid in ObrasProp.receitas().keys():
		var rc: Dictionary = ObrasProp.receitas()[rid]
		var cru: int = 0
		for k in rc.ing.keys():
			cru += int(Defs.ITENS[k].venda) * int(rc.ing[k])
		var pronto: int = int(Defs.ITENS[rid].venda) * int(rc.qtd)
		var margem: float = float(pronto) / float(cru) - 1.0
		check(margem >= 0.25 and margem <= 0.60, "margem de beneficiar %s fica entre +25%% e +60%% (%.0f%%)" % [rid, margem * 100.0])
		check(int(rc.dias) >= 1, "receita %s leva ao menos um dia" % rid)
	var ganho_dia: int = 0
	for rid in ObrasProp.receitas().keys():
		var rc2: Dictionary = ObrasProp.receitas()[rid]
		var cru2: int = 0
		for k in rc2.ing.keys():
			cru2 += int(Defs.ITENS[k].venda) * int(rc2.ing[k])
		ganho_dia = maxi(ganho_dia, int(Defs.ITENS[rid].venda) * int(rc2.qtd) - cru2)
	check(ganho_dia * ObrasProp.capacidade_beneficio() <= 220, "ganho extra maximo por dia (%d) nao passa de 220 moedas" % (ganho_dia * ObrasProp.capacidade_beneficio()))
	print("OBRAS_PROP checks=", checks, " falhas=", falhas)
	if falhas == 0:
		print("OBRAS_PROP_OK")
	quit(1 if falhas > 0 else 0)
