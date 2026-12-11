extends SceneTree
const FarmSim = preload("res://scripts/sim/farm_sim.gd")
const Defs = preload("res://scripts/sim/defs.gd")
const Caixa = preload("res://scripts/ui/remessa.gd")
const Menu = preload("res://scripts/ui/menu_jogo.gd")
const ItensUi = preload("res://scripts/ui/itens_ui.gd")
const EstoqueTx = preload("res://scripts/sim/estoque_tx.gd")
var checks: int = 0
var falhas: int = 0

func check(c: bool, m: String) -> void:
	checks += 1
	if not c:
		falhas += 1
		push_error("FALHA: " + m)

func _init() -> void:
	call_deferred("rodar")

func toque(tela: Node, nome: String) -> void:
	var b = tela.find_child(nome, true, false)
	check(b != null and not b.disabled, "botao acessivel: " + nome)
	if b == null or b.disabled:
		return
	var ev := InputEventScreenTouch.new()
	ev.pressed = true
	ev.index = 0
	b.gui_input.emit(ev)

func abrir(s: Object) -> CanvasLayer:
	var c = Caixa.new()
	root.add_child(c)
	c.abrir(s, ThemeDB.fallback_font)
	return c

func _transacoes() -> void:
	var a: Dictionary = {"nabo": 4}
	var b: Dictionary = {"ovo": EstoqueTx.MAX_PILHA}
	var antes_a: Dictionary = a.duplicate()
	var antes_b: Dictionary = b.duplicate()
	var p: Dictionary = EstoqueTx.planejar([a,b], [{"nabo":2},{}], [{},{"nabo":2}])
	check(p.ok and a == antes_a and b == antes_b and p.valores[0].nabo == 2 and p.valores[1].nabo == 2,"planejamento puro entre estoques")
	check(not EstoqueTx.aplicar([a,b],[{"nabo":2},{}],[{},{"ovo":1}],[false,true]).ok and a == antes_a and b == antes_b,"última saída cheia cancela toda a transação")
	check(not EstoqueTx.aplicar([a,a],[{"nabo":1},{}],[{},{"nabo":1}],[false,true]).ok and a == antes_a,"alias de estoque recusado")
	check(not EstoqueTx.aplicar([a],[{"nabo":5}],[{"nabo":5}],[false]).ok and a == antes_a,"entrada do mesmo lote não financia retirada")
	for q in [-1,1.5,"2",NAN,INF,2147483648]:
		check(not EstoqueTx.aplicar([a],[{"nabo":q}],[{}],[false]).ok and a == antes_a,"quantidade inválida não altera estoque")
	check(not EstoqueTx.aplicar([a],[{}],[{"inexistente":1}],[false]).ok and a == antes_a,"ID desconhecido não entra")
	check(EstoqueTx.aplicar([a,b],[{"nabo":4},{}],[{},{"nabo":4}],[false,true]).ok and a.nabo == 0 and b.nabo == 4,"transferência conserva itens e zeros da mochila")
	check(EstoqueTx.aplicar([a,b],[{},{"nabo":4}],[{"nabo":4},{}],[false,true]).ok and a == antes_a and b == antes_b,"retorno conserva quantidade e remove zero da despensa")
	# Verifica todas as distribuições de duas pilhas pequenas. Sem estado global ou RNG.
	for origem in range(5):
		for destino in range(5):
			for q in range(6):
				var esq: Dictionary = {"nabo":origem}
				var dir: Dictionary = {"nabo":destino}
				var r: Dictionary = EstoqueTx.aplicar([esq,dir],[{"nabo":q},{}],[{},{"nabo":q}],[false,false])
				check(bool(r.ok) == (q <= origem) and int(esq.nabo)+int(dir.nabo)==origem+destino and int(esq.nabo)==(origem-q if q<=origem else origem),"conservação em distribuição %d/%d/%d" % [origem,destino,q])
	var cheia = FarmSim.new()
	cheia.pos=FarmSim._centro(Vector2i(4,11))
	cheia.facing="cima"
	cheia.inv.nabo=EstoqueTx.MAX_PILHA
	cheia.remessa.nabo=1
	var snap: Dictionary=cheia.para_dict().duplicate(true)
	check(cheia.cotar_remessa({}) == -1 and not cheia.configurar_remessa({}).ok and cheia.para_dict()==snap,"remessa: retirar tudo não pode exceder pilha")
	check(cheia.cotar_remessa({"nabo":EstoqueTx.MAX_PILHA+1}) == -1,"remessa: plano acima de limite")
	var cotacao: int=cheia.cotar_remessa({"nabo":EstoqueTx.MAX_PILHA})
	check(cotacao>=0 and cheia.configurar_remessa({"nabo":EstoqueTx.MAX_PILHA}).ok and int(cheia.inv.nabo)==1 and int(cheia.remessa.nabo)==EstoqueTx.MAX_PILHA,"remessa: distribuição válida de estoque combinado grande")
	var reaberto=FarmSim.new()
	check(reaberto.de_dict(JSON.parse_string(JSON.stringify(cheia.para_dict())))=="" and reaberto.inv==cheia.inv and reaberto.remessa==cheia.remessa,"remessa grande continua válida no save")

func rodar() -> void:
	_transacoes()
	var s = FarmSim.new()
	s.clima_forcado = "sol"
	s.inv.nabo = 3
	s.inv.ovo = 2
	s.inv.truta = 1
	var original: Dictionary = s.para_dict()
	check(not s.configurar_remessa({"nabo": 1}).ok and s.para_dict() == original, "recusa remessa remota")
	s.pos = FarmSim._centro(Vector2i(4,11))
	s.facing = "cima"
	var base: Dictionary = s.para_dict()
	for plano in [{"nabo":4}, {"nabo":-1}, {"nabo":1.5}, {"nabo":"1"}, {"racao":1}, {"desconhecido":0}, {"nabo":1,"ovo":3}]:
		check(not s.configurar_remessa(plano).ok and s.para_dict() == base, "plano invalido sem efeito parcial: " + str(plano))
	check(s.usar().ok and s.para_dict() == base, "abrir caixa sem efeito")
	var c = abrir(s)
	await process_frame
	toque(c, "mais_nabo")
	toque(c, "tudo_ovo")
	check(s.para_dict() == base and c.plano.nabo == 1 and c.plano.ovo == 2, "rascunho e cotacao sem mutacao")
	check(s.cotar_remessa(c.plano) == 64, "cotacao soma preco dos produtos")
	toque(c, "cancelar")
	await process_frame
	check(s.para_dict() == base, "cancelar preserva tudo")
	c = abrir(s)
	await process_frame
	toque(c, "mais_nabo")
	toque(c, "tudo_ovo")
	toque(c, "confirmar")
	await process_frame
	check(s.inv.nabo == 2 and s.inv.ovo == 0 and s.inv.truta == 1 and s.gold == int(base.ouro), "selecao preserva produtos e nao adianta dinheiro")
	check(s.remessa == {"nabo":1,"ovo":2}, "caixa guarda quantidades selecionadas")
	c = abrir(s)
	await process_frame
	toque(c, "menos_ovo")
	toque(c, "confirmar")
	await process_frame
	check(s.inv.ovo == 1 and s.remessa.ovo == 1, "retirada antes da venda")
	var path := "user://qa_remessa_mm04.json"
	check(s.salvar(path), "salva remessa pendente")
	var l = FarmSim.new()
	check(l.carregar(path) == "" and l.remessa == s.remessa and l.inv == s.inv, "reabre remessa exata")
	var ouro: int = l.gold
	l.dormir(false)
	check(l.gold == ouro + 52 and l.remessa.is_empty(), "recebe apenas a selecao na manha")
	l.dormir(false)
	check(l.gold == ouro + 52, "nao vende duas vezes")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	var d: Dictionary = s.para_dict()
	for ruim in [{"ovo":-1},{"racao":1},{"ovo":"2"},{"ovo":1.5}]:
		d.remessa = ruim
		check(FarmSim.validar(d) != "", "save de remessa invalido recusado")
	# Inventário completo: nenhuma categoria fica inacessível por falta de espaço.
	var full = FarmSim.new()
	full.energy = 30
	for id in Defs.ITENS:
		full.inv[id] = 2
	var m = Menu.new()
	root.add_child(m)
	m.abrir(full, ThemeDB.fallback_font, {})
	await process_frame
	var antes_ui: Dictionary = full.para_dict().duplicate(true)
	var ordem: Array = ItensUi.ids_ordenados(full.inv)
	var encontrados: Array = []
	var paginas: int = maxi(1, ceili(float(ordem.size()) / Menu.MOCHILA_CAP))
	for pg in range(paginas):
		check(m.mochila_pagina == pg, "página real da mochila %d" % pg)
		for btn in m.corpo.find_children("slot_*", "Button", true, false):
			encontrados.append(String(btn.dados.id))
		check(m.find_child("mochila_seguinte",true,false).disabled == (pg+1==paginas), "limite da próxima página")
		if pg+1<paginas:
			toque(m,"mochila_seguinte")
			await process_frame
	check(encontrados == ordem and encontrados.size() == Defs.ITENS.size(),"todos os IDs acessíveis uma vez por navegação real")
	for pg in range(paginas-1):
		toque(m,"mochila_anterior")
		await process_frame
	check(m.mochila_pagina == 0 and m.find_child("mochila_anterior",true,false).disabled,"retorna à primeira página")
	var grupos: Array = []
	for g in range(1,Menu.MOCHILA_GRUPOS.size()):
		toque(m,"mochila_grupo_%d" % g)
		await process_frame
		var ids_grupo: Array = ItensUi.ids_filtrados(full.inv,Menu.MOCHILA_GRUPOS[g][1])
		var pg_grupo: int = maxi(1,ceili(float(ids_grupo.size())/Menu.MOCHILA_CAP))
		for pg in range(pg_grupo):
			for btn in m.corpo.find_children("slot_*","Button",true,false):
				grupos.append(String(btn.dados.id))
			if pg+1<pg_grupo:
				toque(m,"mochila_seguinte")
				await process_frame
	grupos.sort()
	var ordenada: Array = ordem.duplicate()
	ordenada.sort()
	check(grupos == ordenada,"filtros particionam catálogo sem esconder nem duplicar IDs")
	check(full.para_dict() == antes_ui,"navegar e filtrar não altera save")
	# Ensaio genérico com 97 IDs sintéticos, sem adicioná-los ao catálogo jogável.
	var fixture: Array = []
	for i in range(97):
		fixture.append("teste_%d" % i)
	var unido: Array = []
	for p in range(5):
		var recorte: Dictionary = ItensUi.recorte_pagina(fixture,p,24)
		unido.append_array(recorte.ids)
	check(unido == fixture and ItensUi.recorte_pagina(fixture,99,24).pagina==4,"97 IDs: sem truncar, limite de página")
	check(ItensUi.recorte_pagina([],-1,24)=={"pagina":0,"total":1,"ids":[]},"coleção vazia")
	# Último grupo contém os pratos; encontrar salada por páginas se crescer.
	while m.find_child("slot_salada",true,false)==null and not m.find_child("mochila_anterior",true,false).disabled:
		toque(m,"mochila_anterior")
		await process_frame
	while m.find_child("slot_salada",true,false)==null and not m.find_child("mochila_seguinte",true,false).disabled:
		toque(m,"mochila_seguinte")
		await process_frame
	toque(m, "slot_salada")
	await process_frame
	check(m.sel_item == "salada" and m.find_child("comer_salada", true, false) != null, "selecionar mostra o botao de comer")
	toque(m, "comer_salada")
	check(full.inv.salada == 1 and m.sel_item == "salada", "comer preserva a selecao")
	full.energy = 0
	m._ir("mochila")
	toque(m,"comer_salada")
	await process_frame
	check(full.inv.salada == 0 and m.sel_item != "salada" and m.find_child("comer_salada",true,false)==null,"consumir último item corrige seleção")
	m.queue_free()
	await process_frame
	print("ECONOMIA_TESTES checks=", checks, " falhas=", falhas)
	if falhas == 0:
		print("ECONOMIA_TESTES_OK")
	quit(0 if falhas == 0 else 1)
