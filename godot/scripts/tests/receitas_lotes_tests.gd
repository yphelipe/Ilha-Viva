extends SceneTree
## MM18: produção em lote, despensa explícita e cotação por quantidade.
const F = preload("res://scripts/sim/farm_sim.gd")
const D = preload("res://scripts/sim/defs.gd")
const R = preload("res://scripts/sim/receitas.gd")
const P = preload("res://scripts/sim/perfis_carreira.gd")
const Prog = preload("res://scripts/sim/progresso.gd")
const Cozinha = preload("res://scripts/ui/cozinha.gd")
var checks: int = 0
var falhas: int = 0

func check(ok: bool, msg: String) -> void:
	checks += 1
	if not ok:
		falhas += 1
		push_error("FALHA: " + msg)

func _init() -> void:
	call_deferred("rodar")

func nova() -> Object:
	var s = F.nova_carreira_configurada(P.criar("vida_livre","classico"))
	s.loc = "casa"
	s.pos = F._centro(Vector2i(12,6))
	s.facing = "cima"
	s.tool_idx = D.TOOLS.find("mao")
	for m in Prog.MISSOES:
		s.prog.missoes_ok.append(String(m.id))
	return s

func rodar() -> void:
	check(R.validar_catalogo(D.RECEITAS) == "", "receitas conhecidas com ingredientes e saídas válidas")
	var mal: Array = D.RECEITAS.duplicate(true)
	mal[0].ing.omelete = 1
	check(R.validar_catalogo(mal) != "", "receita não pode consumir seu próprio produto")
	var s = nova()
	s.inv.ovo = 3
	s.despensa.ovo = 7
	s.remessa.ovo = 4
	check(s.lay.sala_fogao(s.alvo()) and s._pe_livre(s.pos), "fixture no acesso físico do fogão")
	var antes: Dictionary = s.para_dict()
	var plano: Dictionary = s.plano_receita("omelete",5,true)
	check(plano.ok and plano.maximo == 5 and plano.mochila.ovo == 3 and plano.despensa.ovo == 7 and plano.qtd == 5, "planejamento divide insumos entre fontes")
	check(s.para_dict() == antes, "consulta não consome ingredientes")
	check(not s.pode_cozinhar("omelete",5,false), "despensa nunca usada sem autorização")
	check(not s.cozinhar("omelete",6,true).ok and s.para_dict() == antes, "remessa não conta e lote insuficiente não altera recursos")
	for q in [0,-1,1.5,21,"5"]:
		check(not s.cozinhar("omelete",q,true).ok and s.para_dict() == antes,"quantidade inválida sem alteração")
	s.loc = "fazenda"
	check(not s.cozinhar("omelete",5,true).ok and int(s.inv.ovo) == 3, "não cozinha à distância")
	s.loc = "casa"
	s.facing = "baixo"
	check(not s.cozinhar("omelete",5,true).ok and int(s.inv.ovo) == 3, "lote exige fogão físico")
	s.facing = "cima"
	var prod: Dictionary = s.cozinhar("omelete",5,true)
	check(prod.ok and prod.qtd == 5 and int(s.inv.omelete) == 5, "lote produz quantidade exata")
	check(int(s.inv.ovo) == 0 and not s.despensa.has("ovo") and int(s.remessa.ovo) == 4, "consumo sem duplicar ou tocar remessa")
	check(int(s.xp.culinaria) == 25 and int(s.prog.stats.cozinhou_omelete) == 5, "XP e contadores equivalem a cinco lotes")
	check(not s.cozinhar("omelete",1,true).ok, "não repete sem ingredientes")
	# Fabricar conserva bônus de bancada por lote e não gera XP de cozinha.
	var t = nova()
	t.prog.melhorias.cozinha = 1
	t.inv.nabo = 2
	t.despensa.flor = 2
	var esperado: int = 2*(5+t.prog.extra_fabricacao())
	var p: Dictionary = t.cozinhar("racao",2,true)
	check(p.ok and int(t.inv.racao) == esperado and int(t.xp.culinaria) == 0 and int(t.prog.stats.fabricou_racao) == 2,"fabricação respeita rendimento e eventos")
	var salvo: Dictionary = t.para_dict()
	var l = F.new()
	check(l.de_dict(JSON.parse_string(JSON.stringify(salvo))) == "" and l.para_dict() == salvo, "save conserva produção, mochila e despensa")
	# Limite de saída, sem consumo parcial.
	t.inv.ovo = 2
	t.inv.omelete = R.MAX_PILHA
	antes = t.para_dict()
	check(not t.cozinhar("omelete").ok and t.para_dict() == antes,"pilha cheia recusa atomicamente")
	# Cotação usa a mesma função do mercado para o volume total.
	var e = nova()
	e.mercado = {"ovo":12,"omelete":7}
	antes = e.para_dict()
	var cot: Dictionary = e.cotacao_receita("omelete",20)
	check(cot.insumos == e.valor_item("ovo",40) and cot.venda == e.valor_item("omelete",20),"cotação respeita demanda e saturação")
	check(e.para_dict() == antes and e.cotacao_receita("omelete",21).is_empty(),"cotação pura e limitada")
	# Aprendizado via carta ou perícia, sem bloquear nenhuma receita antiga.
	var raw: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(R.ARQUIVO))
	check(R.validar_variantes(raw) == "" and R.variantes().size() == 15,"quinze técnicas autorais válidas, incluindo oito flexíveis")
	var bad: Dictionary = raw.duplicate(true)
	bad.receitas[0].saida = "item_inexistente"
	check(R.validar_variantes(bad) != "","saída desconhecida recusada")
	bad = raw.duplicate(true)
	bad.receitas[0].condicoes = [{"tipo":"climas","valores":["sol"]}]
	check(R.validar_variantes(bad) != "","técnica aprendida não pode depender de condição transitória")
	var v = nova()
	v.inv.bagre = 2
	v.inv.nabo = 1
	antes = v.para_dict()
	check(not v.cozinhar("caldo_bagre").ok and v.cozinhar("caldo_bagre").motivo == "receita_bloqueada" and v.para_dict() == antes,"receita por carta bloqueada antes de ler")
	v.prog.somar("pescou",1)
	v.dormir(false)
	check(v.ler_carta("teo_pescaria").ok,"carta efetivamente recebida e lida")
	v.loc = "casa"
	v.pos = F._centro(Vector2i(12,6))
	v.facing = "cima"
	check(v.cozinhar("caldo_bagre").ok and int(v.inv.get("caldo_peixe",0)) == 1 and not v.inv.has("caldo_bagre"),"técnica gera prato existente, sem item fantasma")
	check(int(v.prog.stats.get("cozinhou_caldo_peixe",0)) == 1 and int(v.prog.stats.get("variacao_caldo_bagre",0)) == 1,"registro de produção e técnica")
	v.inv.milho = 1
	check(not v.pode_cozinhar("racao_milho"),"ração alternativa exige perícia")
	v.xp.agricultura = D.XP_NIVEL[3]
	var racao_antes: int = int(v.inv.get("racao",0))
	check(v.cozinhar("racao_milho").ok and int(v.inv.racao) == racao_antes+16+v.prog.extra_fabricacao() and int(v.inv.milho) == 0,"perícia libera técnica de produção")
	var v2 = F.new()
	check(v2.de_dict(JSON.parse_string(JSON.stringify(v.para_dict()))) == "" and R.disponivel(v2,"caldo_bagre") and R.disponivel(v2,"racao_milho"),"aprendizado preservado ao reabrir")
	for dia in range(1,113):
		v2.day = dia
		for id in ["caldo_bagre","salada_pomar"]:
			var q: Dictionary = v2.cotacao_receita(id)
			var feira: bool = not v2.feira_do_dia().is_empty()
			check(q.venda <= q.insumos if not feira else q.venda*100 <= q.insumos*125,"alternativas culinárias respeitam margem nominal")
	# Compatibilidade e UI.
	var leg = F.new()
	leg.loc = "casa"
	leg.inv.ovo = 1
	leg.despensa.ovo = 1
	check(not leg.pode_cozinhar("omelete") and not leg.cozinhar("omelete").ok,"chamada legada continua sem usar despensa")
	root.content_scale_size = Vector2i(480,270)
	root.size = Vector2i(480,270)
	var u = nova()
	u.inv.ovo = 2
	u.despensa.ovo = 8
	var ui = Cozinha.new()
	root.add_child(ui)
	ui.abrir(u,ThemeDB.fallback_font)
	await process_frame
	check(ui.lotes == 1 and not ui.usar_despensa, "UI começa no modo unitário seguro")
	var ids_cozinha: Array = []
	for receita in D.RECEITAS:
		if receita.get("cat","cozinhar") == "cozinhar":
			ids_cozinha.append(String(receita.id))
	var todos_botoes: Array = []
	var estado_ui: Dictionary = u.para_dict().duplicate(true)
	var total_paginas: int = maxi(1,ceili(float(ids_cozinha.size())/Cozinha.POR_PAG))
	for pg in range(total_paginas):
		check(ui.pagina == pg and ui.botoes.size() <= Cozinha.POR_PAG,"página com capacidade fixa")
		todos_botoes.append_array(ui.botoes.keys())
		check(ui.seguinte.disabled == (pg+1==total_paginas),"controle seguinte respeita limite")
		if pg+1<total_paginas:
			ui.seguinte.emit_signal("pressed")
			await process_frame
	check(todos_botoes == ids_cozinha and u.para_dict()==estado_ui,"todas as receitas acessíveis sem consumir")
	if total_paginas>1:
		var ultima_pagina: int = ui.pagina
		ui.find_child("cozinha_lotes",true,false).emit_signal("pressed")
		await process_frame
		ui.find_child("cozinha_despensa",true,false).emit_signal("pressed")
		await process_frame
		check(ui.pagina==ultima_pagina and ui.lotes==5 and ui.usar_despensa and u.para_dict()==estado_ui,"alterar lote e despensa preserva página e estoque")
		ui.find_child("cat_fabricar",true,false).emit_signal("pressed")
		await process_frame
		check(ui.pagina==0 and ui.aba=="fabricar","trocar aba reinicia página")
		ui.find_child("cat_cozinhar",true,false).emit_signal("pressed")
		await process_frame
		check(ui.pagina==0 and ui.find_child("cozinhar_omelete",true,false)!=null,"volta à primeira receita")
		# Restaura modo inicial usando controles, para a regressão preexistente.
		for i in range(3):
			ui.find_child("cozinha_lotes",true,false).emit_signal("pressed")
		ui.find_child("cozinha_despensa",true,false).emit_signal("pressed")
		await process_frame
	ui.find_child("cozinha_lotes",true,false).emit_signal("pressed")
	await process_frame
	check(ui.lotes == 5 and ui.find_child("cozinhar_omelete",true,false).disabled,"lote sem estoque suficiente desabilitado")
	ui.find_child("cozinha_despensa",true,false).emit_signal("pressed")
	await process_frame
	var botao: Node = ui.find_child("cozinhar_omelete",true,false)
	check(botao != null and not botao.disabled, "opt-in habilita lote com estoque doméstico")
	if botao != null:
		botao.emit_signal("pressed")
	await process_frame
	check(int(u.inv.get("omelete",0)) == 5 and u.despensa.is_empty(),"UI produz lote real")
	check(ui.painel.size.y <= 270 and ui.painel.size.x <= 480,"painel cabe na resolução base")
	ui.find_child("cat_variantes",true,false).emit_signal("pressed")
	await process_frame
	check(ui.aba == "variantes" and ui.find_child("cozinhar_caldo_bagre",true,false).disabled,"aba mostra técnicas ainda não aprendidas")
	u.xp.agricultura = D.XP_NIVEL[3]
	u.inv.milho = 5
	ui._ir("variantes")
	await process_frame
	check(not ui.find_child("cozinhar_racao_milho",true,false).disabled,"técnica aprendida aparece disponível")
	ui.queue_free()
	await process_frame
	print("RECEITAS_LOTES checks=%d falhas=%d" % [checks,falhas])
	if falhas == 0:
		print("RECEITAS_LOTES_OK")
	quit(0 if falhas == 0 else 1)
