extends SceneTree
const F = preload("res://scripts/sim/farm_sim.gd")
const D = preload("res://scripts/sim/defs.gd")
const P = preload("res://scripts/sim/perfis_carreira.gd")
const Prof = preload("res://scripts/sim/profissoes.gd")
const Gado = preload("res://scripts/sim/gado.gd")
const Avatares = preload("res://scripts/sim/avatares.gd")
const Menu = preload("res://scripts/ui/menu_jogo.gd")
const Prog = preload("res://scripts/sim/progresso.gd")
var checks: int = 0
var falhas: int = 0

func check(ok: bool, msg: String) -> void:
	checks += 1
	if not ok:
		falhas += 1
		push_error("FALHA: " + msg)

func _init() -> void:
	call_deferred("rodar")
	create_timer(90.0).timeout.connect(func() -> void:
		push_error("PROFISSOES_TIMEOUT: teste não encerrou")
		quit(2))

func nova() -> Object:
	var s = F.nova_carreira_configurada(P.criar("vida_livre","classico"))
	for m in Prog.MISSOES:
		s.prog.missoes_ok.append(String(m.id))
	return s

func rodar() -> void:
	var raw: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(Prof.ARQUIVO))
	check(Prof.validar_catalogo(raw) == "","catálogo de oito profissões")
	var bad: Dictionary = raw.duplicate(true)
	bad.pericias.agricultura[1].efeito = "venda_cultura"
	check(Prof.validar_catalogo(bad) != "","não duplicar efeito de escolha")
	bad = raw.duplicate(true)
	bad.pericias.pesca[0].graus = [30,100]
	check(Prof.validar_catalogo(bad) != "","bônus acima do limite recusado")
	var s = nova()
	var antes: Dictionary = s.para_dict()
	check(not s.escolher_profissao("agricultura","horticultor").ok and s.para_dict() == antes,"escolha antes do nível 5 recusada")
	var leg = F.new()
	leg.xp.agricultura = D.XP_NIVEL[5]
	check(not leg.escolher_profissao("agricultura","horticultor").ok,"carreira legada preservada")
	for p in D.PERICIAS:
		for e in Prof.opcoes(p):
			var v = nova()
			v.xp[p] = D.XP_NIVEL[5]
			check(v.escolher_profissao(p,e.id).ok,"escolha válida "+String(e.id))
			check(v.beneficio_profissional(e.efeito) == int(e.graus[0]),"benefício no nível 5")
			antes = v.para_dict()
			check(not v.escolher_profissao(p,e.id).ok and v.para_dict() == antes,"não repetir escolha")
			v.xp[p] = D.XP_NIVEL[10]
			check(v.beneficio_profissional(e.efeito) == int(e.graus[1]),"mesma profissão evolui no nível 10")
			check(F.validar(v.para_dict()) == "","v17 válido")
	# Efeitos de venda e estoque, não modificam preço de insumos não vendáveis.
	s.xp.agricultura = D.XP_NIVEL[5]
	var base: int = s.preco_base_venda("nabo")
	check(s.escolher_profissao("agricultura","horticultor").ok,"horticultura")
	check(s.preco_base_venda("nabo") == roundi(float(base)*1.08) and s.preco_base_venda("ovo") == 12,"bônus restrito à categoria")
	check(not s.escolher_profissao("agricultura","criador").ok,"escolhas mutuamente exclusivas")
	s.xp.pesca = D.XP_NIVEL[5]
	var janela: float = s.pesca_janela()
	check(s.escolher_profissao("pesca","pescador_calmo").ok and is_equal_approx(s.pesca_janela(),janela+0.2),"pescador amplia janela")
	s.xp.culinaria = D.XP_NIVEL[5]
	s.loc = "casa"
	s.pos = F._centro(Vector2i(12,6))
	s.facing = "cima"
	s.inv.nabo = 2
	s.inv.flor = 2
	check(s.escolher_profissao("culinaria","artesao_insumos").ok,"artesão selecionado")
	var r: Dictionary = s.cozinhar("racao",2)
	check(r.ok and r.qtd == 12,"artesão acrescenta uma unidade por lote")
	var cozinheiro = nova()
	cozinheiro.xp.culinaria = D.XP_NIVEL[5]
	var energia: int = cozinheiro.energia_do_item("omelete")
	check(cozinheiro.escolher_profissao("culinaria","cozinheiro").ok and cozinheiro.energia_do_item("omelete") == roundi(float(energia)*1.1),"energia maior sem alterar preço")
	# Exercita os efeitos restantes nas operações reais.
	for caso in [["agricultura","criador","ovo"],["pesca","comerciante_peixe","truta"],["coleta","feirante","laranja"]]:
		var mercador = nova()
		mercador.xp[caso[0]] = D.XP_NIVEL[5]
		var preco: int = mercador.preco_base_venda(caso[2])
		check(mercador.escolher_profissao(caso[0],caso[1]).ok and mercador.preco_base_venda(caso[2]) == roundi(float(preco)*1.08),"benefício real de venda "+String(caso[1]))
	var coletor = nova()
	coletor.xp.coleta = D.XP_NIVEL[5]
	check(coletor.escolher_profissao("coleta","extrativista").ok,"coletor especializado")
	var colheu: bool = false
	for o in coletor.lay.objects:
		var rec: Dictionary = o.get("recurso",{})
		# Esta fixture exercita recursos que exigem ferramenta, não pedras ou galhos soltos.
		if not rec.get("item","") in ["madeira","pedra"] or not rec.get("ferramenta","") in ["machado","picareta"]:
			continue
		var alvo := Vector2i(int(o.x),int(o.y))
		for dir in D.DIRS:
			var pe: Vector2i = alvo-Vector2i(D.DIRS[dir])
			coletor.pos = F._centro(pe)
			coletor.facing = dir
			coletor.tool_idx = D.TOOLS.find(rec.ferramenta)
			if not coletor._pe_livre(coletor.pos):
				continue
			var ctx: Dictionary = coletor.contexto()
			if ctx.get("tipo","") != "coletar_recurso" or ctx.get("recurso","") != o.id or not ctx.ok:
				continue
			var id: String = String(rec.item)
			var qtd0: int = int(coletor.inv.get(id,0))
			var qtd: int = int(rec.qtd) + coletor.nivel("coleta")/6 + coletor.prog.extra_ferramenta(String(rec.ferramenta)) + 1
			colheu = coletor.usar().ok and int(coletor.inv.get(id,0)) == qtd0+qtd
			break
		if colheu:
			break
	check(colheu,"coletor recebe bônus ao usar ferramenta no recurso real")

	# A demanda exibida deve concordar com a cotação marginal real.
	var mercado_original: Dictionary = s.mercado.duplicate()
	var preco_cheio: int = s.preco_venda("nabo")
	for sat in [0, 9, 10, 11, 19]:
		s.mercado.nabo = sat
		var n_cheias: int = s.demanda_cheia("nabo")
		check(n_cheias == maxi(0,11-sat),"demanda cheia inclui limite real "+str(sat))
		check(s.valor_item("nabo",n_cheias) == n_cheias*preco_cheio,"quantidade anunciada a preço cheio")
		check(s.valor_item("nabo",n_cheias+1) < (n_cheias+1)*preco_cheio,"próxima unidade recebe desconto")
	s.mercado = mercado_original
	# Teste de cotação antiga por força bruta versus cálculo limitado.
	for id in ["nabo","ovo","truta","flor","omelete"]:
		for sat in [0,1,5,10,18,50,100000]:
			s.mercado[id] = sat
			for n in [0,1,5,12,40,100]:
				var soma: int = 0
				for i in range(n):
					soma += maxi(1,int(floor(float(s.preco_venda(id))*s.fator_mercado(id,sat+i))))
				check(s.valor_item(id,n) == soma,"mercado equivalente "+id)
	s.mercado.nabo = 100000
	check(s.valor_item("nabo",2147483647) == 2147483647*maxi(1,int(floor(float(s.preco_venda("nabo"))*0.5))),"pilha máxima usa preço de piso sem loop")
	# Coexistência do novo formato com os sistemas anteriores e o rig MM19.
	check(Avatares.disponivel("masculino"),"rig masculino completo disponível")
	s.avatar = "masculino"
	s.mercado.clear()
	s.obras["celeiro"] = {"estado":"pronta","lote":"sul_a","pedido":1,"pronta":1}
	s.gado = [Gado.novo(0,s.day,true)]
	s.pintos = [0]
	s.alimentar_bando(1)
	s.gold = 5000
	check(s.comprar("madeira").ok,"estoque comercial coexistente")
	var d: Dictionary = s.para_dict()
	check(d.versao == D.SAVE_VERSION_PROFISSOES and d.has("gado") and d.has("compras_lojas") and d.has("pintos_alimentados"),"v17 preserva v14-v16")
	check(d.get("avatar","") == "masculino","v17 preserva escolha v13")
	var l = F.new()
	check(l.de_dict(JSON.parse_string(JSON.stringify(d))) == "" and l.para_dict() == d,"roundtrip de profissões e subsistemas")
	check(l.avatar == "masculino","avatar masculino recuperado junto de profissões, gado, estoque e crias")
	var combinado = F.new()
	check(combinado.de_dict(d) == "" and combinado._receber("nabo",1,true), "lote após v17")
	combinado.inv.truta = 2147483647
	combinado.vizinhos.amizades.teo.pontos = 300
	combinado._eventos_amizade()
	var completo: Dictionary = combinado.para_dict()
	var retomado = F.new()
	check(completo.versao == 21 and completo.premios.has("teo_amigo") and retomado.de_dict(JSON.parse_string(JSON.stringify(completo))) == "" and retomado.para_dict() == completo, "v21 preserva prêmio, narrativa e subsistemas de v17")
	antes = l.para_dict()
	for id in ["inexistente", 123, null]:
		var avatar_ruim: Dictionary = d.duplicate(true)
		avatar_ruim.avatar = id
		check(l.de_dict(avatar_ruim) != "" and l.para_dict() == antes,"avatar inválido não altera carreira v17")
	var feminino: Dictionary = d.duplicate(true)
	feminino.erase("avatar")
	var outra = F.new()
	check(outra.de_dict(feminino) == "" and outra.avatar == Avatares.PADRAO and outra.para_dict() == feminino,"v17 sem avatar mantém padrão e outros sistemas")
	var legado = F.new().para_dict()
	check(outra.de_dict(legado) == "" and outra.avatar == Avatares.PADRAO and outra.profissoes.is_empty(),"save legado não herda especialização ou avatar")
	for caso in [{"agricultura":"inexistente"},{"pesca":"horticultor"},{}]:
		var ruim: Dictionary = d.duplicate(true)
		ruim.profissoes = caso
		check(l.de_dict(ruim) != "" and l.para_dict() == antes,"estado profissional inválido recusado")
	var ruim: Dictionary = d.duplicate(true)
	ruim.xp.agricultura = 0
	check(F.validar(ruim) != "","profissão sem XP não carrega")
	ruim = d.duplicate(true)
	ruim.versao = D.SAVE_VERSION_MANEJO
	check(F.validar(ruim) != "","v16 não pode ignorar escolha")
	var t = nova()
	t.xp.coleta = D.XP_NIVEL[5]
	root.content_scale_size = Vector2i(480,270)
	root.size = Vector2i(480,270)
	var menu = Menu.new()
	root.add_child(menu)
	menu.abrir(t,ThemeDB.fallback_font,{})
	menu._ir("pericias")
	check(menu.find_child("abrir_profissoes",true,false) != null,"perícias oferece especializações")
	menu._abrir_profissoes("coleta")
	await process_frame
	var b: Node = menu.find_child("profissao_feirante",true,false)
	check(b != null and not b.disabled,"opção acessível")
	if b != null:
		b.emit_signal("pressed")
	await process_frame
	check(t.profissoes.is_empty(),"primeiro toque não compromete escolha")
	var confirmar: Node = menu.find_child("profissao_confirmar",true,false)
	check(confirmar != null,"confirmação explícita")
	if confirmar != null:
		confirmar.emit_signal("pressed")
	await process_frame
	check(t.profissoes.get("coleta","") == "feirante","confirmação grava profissão")
	menu.queue_free()
	await process_frame
	print("PROFISSOES checks=%d falhas=%d" % [checks,falhas])
	if falhas == 0:
		print("PROFISSOES_OK")
	quit(0 if falhas == 0 else 1)
