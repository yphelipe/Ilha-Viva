extends SceneTree
const FarmSim = preload("res://scripts/sim/farm_sim.gd")
const Defs = preload("res://scripts/sim/defs.gd")
const Caixa = preload("res://scripts/ui/remessa.gd")
const Menu = preload("res://scripts/ui/menu_jogo.gd")
const ItensUi = preload("res://scripts/ui/itens_ui.gd")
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

func rodar() -> void:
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
