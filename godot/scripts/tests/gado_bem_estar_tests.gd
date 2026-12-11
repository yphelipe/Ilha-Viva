extends SceneTree
## MM17: cuidado, quantidade produzida e persistência. Sem depender de sprites.
const F = preload("res://scripts/sim/farm_sim.gd")
const G = preload("res://scripts/sim/gado.gd")
const D = preload("res://scripts/sim/defs.gd")
const P = preload("res://scripts/sim/perfis_carreira.gd")
var checks: int = 0
var falhas: int = 0

func check(ok: bool, mensagem: String) -> void:
	checks += 1
	if not ok:
		falhas += 1
		push_error("FALHA: " + mensagem)

func _init() -> void:
	call_deferred("rodar")

func rodar() -> void:
	var z: Dictionary = G.novo(0, 1, true)
	check(z.bem_estar == 60 and z.leite_extra == 0, "novo animal tem estado inicial")
	z.afeto = 7
	z.bem_estar = 100
	var antes: Dictionary = z.duplicate(true)
	check(G.previsao(z, 1, true).novo_leite == 1 and z == antes, "previsão pura")
	var r: Dictionary = G.noite([z], 1, true)
	check(r.leite == 1 and r.extra == 0 and G.rendimento(z) == 1, "lote regular sem vínculo suficiente")
	check(G.escovar(z, 2) and z.afeto == 8 and G.rendimento(z) == 1, "escovação posterior não muda lote existente")
	G.alimentar(z, 2)
	r = G.noite([z], 2, true)
	check(r.leite == 1 and r.extra == 1 and G.rendimento(z) == 3, "novo lote recebe bônus ao produzir")
	G.alimentar(z, 3)
	r = G.noite([z], 3, true)
	check(r.leite == 0 and r.extra == 0 and G.rendimento(z) == 3, "estoque cheio não fabrica bônus")
	r = G.noite([z], 4, true)
	check(r.fome == 1 and z.bem_estar == 88 and z.afeto == 7 and G.rendimento(z) == 3, "fome não muda leite que já foi produzido")
	check(G.ordenhar(z) == 3 and G.ordenhar(z) == 0 and z.leite_extra == 0, "coleta exata sem duplicação")
	for dia in range(5, 20):
		G.noite([z], dia, true)
	check(z.bem_estar == 0 and z.afeto == 0 and z.leite == 0, "limites inferiores, sem remoção do animal")
	G.alimentar(z, 20)
	G.escovar(z, 20)
	r = G.noite([z], 20, true)
	check(z.bem_estar == 6 and r.leite == 1 and r.extra == 0, "recuperação possível, alimentação permite lote básico")
	var velho: Dictionary = G.novo(0, 1)
	velho.afeto = 8
	velho.leite = 2
	var rendimento_antigo: int = G.rendimento(velho)
	G.ativar_manejo(velho)
	check(G.rendimento(velho) == rendimento_antigo and velho.leite_extra == 1, "migração mantém produto disponível")
	var leg: Dictionary = G.novo(0, 1)
	leg.afeto = 8
	G.noite([leg], 1)
	check(not leg.has("bem_estar") and G.ordenhar(leg) == 2, "carreira legada mantém regra antiga")

	var dois: Array = [G.novo(0,1,true), G.novo(1,1,true)]
	var dia2: Dictionary = G.silo_amanhecer(dois, 2, 2, true)
	check(dia2.gasto == 2 and G.alimentada(dois[1],2) and not G.alimentada(dois[0],2), "silo escasso prioriza segundo animal no dia 2")
	var dia3: Dictionary = G.silo_amanhecer(dois, 2, 3, true)
	check(dia3.gasto == 2 and G.alimentada(dois[0],3) and not G.alimentada(dois[1],3), "silo alterna prioridade sem dupla cobrança")

	var s = F.nova_carreira_configurada(P.criar("vida_livre", "classico"))
	s.gold = 5000
	s.obras["celeiro"] = {"estado":"pronta","lote":"sul_a","pedido":1,"pronta":1}
	check(s.comprar("zebu").ok, "encomenda por carreira configurada")
	s.dormir(false)
	check(s.gado.size() == 1 and s.gado[0].bem_estar == 60, "entrega cria perfil de bem-estar")
	s.gado[0].afeto = 8
	s.gado[0].bem_estar = 75
	var ficha: Dictionary = s.status_gado()
	check(ficha.animais[0].novo_leite == 2 and ficha.leite_pronto == 0, "ficha prevê produção real sem confundir estoque")
	s.dormir(false)
	ficha = s.status_gado()
	check(ficha.leite_pronto == 2 and ficha.animais[0].leite == 2, "ficha e rendimento usam a mesma regra")
	check(ficha.animais[0].novo_leite == 0, "sem ração hoje previsão é zero")
	s.pintos = [0]
	check(s.alimentar_bando(1) == 1 and s.pintos_alimentados == 1, "nutrição juvenil coexistente")
	check(s.comprar("madeira").ok, "estoque comercial coexistente")
	var d: Dictionary = s.para_dict()
	check(d.versao == D.SAVE_VERSION_MANEJO and d.has("pintos_alimentados") and d.has("compras_lojas") and F.validar(d) == "", "v16 conserva campos das versões 14 e 15")
	var t = F.new()
	var j: Variant = JSON.parse_string(JSON.stringify(d))
	check(t.de_dict(j) == "" and t.para_dict() == d, "roundtrip JSON preserva bem-estar e leite produzido")
	var u = F.new()
	check(u.de_dict(d) == "", "carrega cópia para interação física")
	u.loc = "fazenda"
	for a in u.rebanho.donos:
		if int(a.slot) == 0 and bool(a.ativo):
			var cel: Vector2i = Vector2i(int(a.pos.x) / D.TILE, int(a.pos.y) / D.TILE)
			u.pos = F._centro(cel + Vector2i.DOWN)
			u.facing = "cima"
	u.tool_idx = D.TOOLS.find("mao")
	var ctx: Dictionary = u.contexto()
	check(ctx.get("tipo","") == "ordenhar_zebu" and String(ctx.get("rotulo","")).contains("(2)"), "contexto físico exibe rendimento correto")
	var leite0: int = int(u.inv.get("leite",0))
	check(u.usar().ok and int(u.inv.get("leite",0)) == leite0 + 2 and G.rendimento(u.gado[0]) == 0, "ordenha física transfere o leite fixado")
	var salvo: Dictionary = t.para_dict()
	for caso in [["bem_estar",-1],["bem_estar",101],["bem_estar",4.5],["leite_extra",3],["leite_extra",0.5]]:
		var ruim: Dictionary = d.duplicate(true)
		ruim.gado[0][caso[0]] = caso[1]
		check(t.de_dict(ruim) != "" and t.para_dict() == salvo, "recusa manejo inválido sem mutação " + str(caso))
	var antigo: Dictionary = d.duplicate(true)
	antigo.versao = D.SAVE_VERSION_CRIAS
	check(F.validar(antigo) != "", "v15 não pode descartar bem-estar")
	antigo.gado[0].erase("bem_estar")
	antigo.gado[0].erase("leite_extra")
	check(F.validar(antigo) == "" and t.de_dict(antigo) == "", "v15 com gado antigo carrega")
	var v: int = G.rendimento(t.gado[0])
	t.dormir(false)
	check(t.gado[0].has("bem_estar") and G.rendimento(t.gado[0]) == v, "migração no primeiro ciclo mantém leite existente")
	check(F.validar(t.para_dict()) == "", "save migrado válido")
	# Longa sequência de cuidados/fome e coleta, sem exceder armazenamento.
	var longo: Dictionary = G.novo(0, 1, true)
	for dia in range(1, 113):
		if dia % 4 != 0:
			G.alimentar(longo, dia)
		if dia % 3 != 0:
			G.escovar(longo, dia)
		G.noite([longo], dia, true)
		check(G.validar([longo], dia, 2, true) == "", "estado válido em ciclo longo")
		if dia % 2 == 0:
			var n: int = G.rendimento(longo)
			check(G.ordenhar(longo) == n and n <= 4, "produção limitada e consistente")
	print("GADO_BEM_ESTAR checks=%d falhas=%d" % [checks, falhas])
	if falhas == 0:
		print("GADO_BEM_ESTAR_OK")
	quit(0 if falhas == 0 else 1)
