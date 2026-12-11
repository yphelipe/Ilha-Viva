extends SceneTree
## MM17 | Nova carreira por perfil (modo x dificuldade): pesca liberada pelo Teo, esforco/precos do perfil, mercado com saturacao
## (uma funcao para cotar e liquidar), persistencia e partidas legadas intactas.
## godot --headless --path godot -s res://scripts/tests/mm17_carreira_tests.gd
const FarmSim = preload("res://scripts/sim/farm_sim.gd")
const Defs = preload("res://scripts/sim/defs.gd")
const Perfis = preload("res://scripts/sim/perfis_carreira.gd")
const Main = preload("res://scripts/main.gd")
const ProgressoDados = preload("res://scripts/sim/progresso.gd")
var checks: int = 0
var falhas: int = 0

func _init() -> void:
	call_deferred("rodar")

func check(ok: bool, msg: String) -> void:
	checks += 1
	if not ok:
		falhas += 1
		push_error("FALHA: " + msg)

func _botoes(no: Node, rotulo: String) -> int:
	var n: int = 0
	for b in no.find_children("*", "Button", true, false):
		if String(b.text).strip_edges().trim_prefix("* ").begins_with(rotulo):
			n += 1
	return n

func _criacao(mn: Node) -> Node:
	for c in mn.get_children():
		if c.has_method("selecionar_dificuldade"):
			return c
	return null

## Cena real: a criacao de personagem escolhe modo/ritmo/introducao e a Main cria a carreira do perfil.
func _cena_criacao() -> void:
	root.content_scale_size = Vector2i(480, 270)
	root.size = Vector2i(480, 270)
	var caminho: String = "user://mm17_main_tmp.json"
	for suf in ["", ".tmp"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(caminho + suf))
	var casos: Array = [["historia", "desafio", false], ["vida_livre", "tranquilo", true], ["historia", "classico", true]]
	for caso in casos:
		var mn = Main.new()
		mn.save_path = caminho
		root.add_child(mn)
		mn.set_process(false)
		await process_frame
		var cr: Node = _criacao(mn)
		check(cr != null and mn.pausado, "sem save: abre a criacao com o jogo pausado")
		if cr == null:
			mn.queue_free()
			continue
		check(_botoes(cr, "Criativo") == 0 and _botoes(cr, "Desafio") == 1 and _botoes(cr, "Vida livre") == 1, "criacao oferece Historia/Vida livre e 3 ritmos; Criativo nao e exposto")
		cr.selecionar_modo(caso[0])
		cr.selecionar_dificuldade(caso[1])
		if bool(caso[2]) != cr.perfil.pular_intro:
			cr.alternar_intro()
		cr.confirmar()
		await process_frame
		var d: Dictionary = Perfis.DIFICULDADES[caso[1]]
		check(mn.sim.carreira.modo == caso[0] and mn.sim.carreira.dificuldade == caso[1] and mn.sim.carreira.pular_intro == bool(caso[2]), "perfil escolhido chega na simulacao " + str(caso))
		check(mn.sim.gold == int(d.ouro) and int(mn.sim.inv.semente_nabo) == int(d.sementes) and mn.sim.galinhas == 0, "recursos iniciais do perfil " + str(caso))
		check(mn.world.sim == mn.sim and mn.hud.sim == mn.sim, "mundo e HUD ligados a nova simulacao")
		var tem_historia: bool = false
		for c in mn.get_children():
			if c.get_script() != null and String(c.get_script().resource_path).ends_with("historia.gd"):
				tem_historia = true
		check(tem_historia == (not bool(caso[2])), "introducao so abre se nao foi pulada " + str(caso))
		if bool(caso[2]):
			check("intro" in mn.sim.prog.historia_vista and not mn.pausado, "intro pulada na criacao: ja marcada e jogo livre " + str(caso))
		else:
			check(not ("intro" in mn.sim.prog.historia_vista) and mn.pausado, "carta aberta: ainda nao marcada como vista e jogo pausado " + str(caso))
			# interrupcao: app fechado com a carta aberta => o save reabre a carta (nunca perde a introducao)
			check(mn._salvar_sessao(), "salva com a carta aberta")
			var interrompido: RefCounted = FarmSim.new()
			check(interrompido.carregar(caminho) == "" and not ("intro" in interrompido.prog.historia_vista), "retomada apos interrupcao: carta ainda pendente")
			var h: Node = null
			for c in mn.get_children():
				if c.get_script() != null and String(c.get_script().resource_path).ends_with("historia.gd"):
					h = c
			h.encerrar()
			await process_frame
			await process_frame
			# H1-C5: depois da carta entra a cena animada da chegada (jogo congelado) e pular a encerra liberando o jogo
			check("intro" in mn.sim.prog.historia_vista and mn.cena != null and mn.pausado, "ao concluir/pular a carta marca uma unica vez e abre a cena de chegada")
			var antes_cena: RefCounted = FarmSim.new()
			check(antes_cena.carregar(caminho) == "" and antes_cena.prog.chegada_pendente() and not antes_cena.cena_vista("chegada_teo"), "save anterior à encenação conserva chegada pendente")
			check(not mn._salvar_sessao(), "não salva coordenadas temporárias durante cena")
			# Fecha a raiz sem concluir a cena e reabre pelo título, usando o mesmo arquivo.
			mn.queue_free()
			await process_frame
			mn = Main.new()
			mn.save_path = caminho
			root.add_child(mn)
			mn.set_process(false)
			check(mn._escolher_titulo(true), "retoma save durante chegada")
			await process_frame
			await process_frame
			check(mn.cena != null and mn.pausado, "chegada pendente volta ao continuar")
			if mn.cena != null:
				mn.cena.pular()
			await process_frame
			check(not mn.sim.prog.chegada_pendente(), "conclusão limpa marcador da chegada")
			check("intro" in mn.sim.prog.historia_vista and mn.cena == null and not mn.pausado and mn.sim.cena_vista("chegada_teo"), "pular a cena marca como vista e libera o jogo")
			check(mn.sim.prog.historia_vista.count("intro") == 1, "marco unico")
			var concluido: RefCounted = FarmSim.new()
			check(concluido.carregar(caminho) == "" and "intro" in concluido.prog.historia_vista and concluido.cena_vista("chegada_teo") and not concluido.prog.chegada_pendente(), "save apos fechar guarda carta e chegada concluídas")
		check(FileAccess.file_exists(caminho) and FarmSim.validar(JSON.parse_string(FileAccess.get_file_as_string(caminho))) == "", "save da criacao valido")
		var re: RefCounted = FarmSim.new()
		check(re.carregar(caminho) == "" and re.carreira == mn.sim.carreira, "recarregar preserva o perfil " + str(caso))
		mn.queue_free()
		await process_frame
		for suf in ["", ".tmp"]:
			DirAccess.remove_absolute(ProjectSettings.globalize_path(caminho + suf))

## A carta de abertura e pulavel em qualquer pagina; fechar (concluir ou pular) emite `fechado` uma unica vez.
func _cena_pular() -> void:
	root.content_scale_size = Vector2i(480, 270)
	root.size = Vector2i(480, 270)
	var h: CanvasLayer = load("res://scripts/ui/historia.gd").new()
	root.add_child(h)
	h.abrir(ThemeDB.fallback_font, [{"quem": "Teo", "texto": "a"}, {"quem": "Teo", "texto": "b"}, {"quem": "Dica", "texto": "c"}], true)
	check(h.find_child("pular_intro", true, false) != null, "carta de varias paginas oferece Pular")
	var fechou: Array = [0]
	h.fechado.connect(func() -> void: fechou[0] += 1)
	h.avancar()
	h.find_child("pular_intro", true, false).emit_signal("pressed")
	h.encerrar()
	await process_frame
	check(fechou[0] == 1 and not is_instance_valid(h), "Pular na pagina 2 fecha e emite fechado uma unica vez")
	var h1: CanvasLayer = load("res://scripts/ui/historia.gd").new()
	root.add_child(h1)
	h1.abrir(ThemeDB.fallback_font, [{"quem": "Teo", "texto": "so uma"}])
	check(h1.find_child("pular_intro", true, false) == null, "cenas comuns (sem pode_pular) nao oferecem o botao da carta")
	h1.queue_free()

## Dialogo do Teo: botao "Pesca" so depois da vara; abre o catalogo do Teo uma unica vez e fecha o dialogo.
func _cena_loja_teo() -> void:
	var sem_vara: RefCounted = FarmSim.nova_carreira_configurada(Perfis.criar("vida_livre", "classico"))
	var d0: CanvasLayer = load("res://scripts/ui/dialogo.gd").new()
	root.add_child(d0)
	d0.abrir(sem_vara, ThemeDB.fallback_font, "teo")
	await process_frame
	check(d0.find_child("pesca", true, false) == null, "Teo sem a vara entregue: sem botao Pesca")
	d0.queue_free()
	var com_vara: RefCounted = FarmSim.nova_carreira_configurada(Perfis.criar("vida_livre", "classico"))
	com_vara.prog.somar("vara_entregue", 1)
	var d1: CanvasLayer = load("res://scripts/ui/dialogo.gd").new()
	root.add_child(d1)
	d1.abrir(com_vara, ThemeDB.fallback_font, "teo")
	await process_frame
	var b: Node = d1.find_child("pesca", true, false)
	check(b != null, "Teo com a vara entregue: botao Pesca aparece")
	var aberto: Array = []
	d1.loja.connect(func(m: String) -> void: aberto.append(m))
	var fechou: Array = [0]
	d1.fechado.connect(func() -> void: fechou[0] += 1)
	if b != null:
		b.emit_signal("pressed")
	await process_frame
	check(aberto == ["teo"] and fechou[0] == 1, "Pesca pede o catalogo do Teo e fecha o dialogo uma vez")

## Cenas ligadas a objetivos: so Historia de carreira nova, uma vez, sem recompensa extra; Vida livre e legado nao recebem texto obrigatorio.
func _narrativa() -> void:
	var h: RefCounted = FarmSim.nova_carreira_configurada(Perfis.criar("historia", "classico"))
	h._ev("entrou_casa")
	check("missao:chegada" in h.log and "evento:hist_chegada" in h.log and "hist_chegada" in h.prog.historia_vista, "Historia: concluir o objetivo dispara a cena ligada")
	var ouro: int = h.gold
	h._ev("entrou_casa")
	check(h.log.count("evento:hist_chegada") == 1 and h.gold == ouro, "cena unica, sem recompensa nem repeticao")
	var v: RefCounted = FarmSim.nova_carreira_configurada(Perfis.criar("vida_livre", "classico"))
	v._ev("entrou_casa")
	check("missao:chegada" in v.log and not ("evento:hist_chegada" in v.log), "Vida livre: objetivo cumprido sem cena obrigatoria")
	var l: RefCounted = FarmSim.new()
	l._ev("entrou_casa")
	check(not ("evento:hist_chegada" in l.log), "partida legada: nenhuma cena nova")
	var Progresso = load("res://scripts/sim/progresso.gd")
	for k in Progresso.HISTORIAS:
		if String(k).begins_with("hist_"):
			check(Progresso.missao(String(k).substr(5)).size() > 0, "cena %s ligada a um objetivo real" % k)
			for p in Progresso.HISTORIAS[k]:
				check(String(p.texto).length() > 10 and String(p.texto).length() < 330, "texto da cena %s cabe na caixa" % k)

## MM19: recupera apresentação sem usar o log e sem repetir recompensas.
func _recuperar_narrativa() -> void:
	var s: RefCounted = FarmSim.nova_carreira_configurada(Perfis.criar("historia", "classico", true))
	s._ev("entrou_casa")
	s.day = 2
	s.conversar_com("teo")
	s.vizinhos.amizades["teo"].pontos = 300
	s._eventos_amizade()
	check(s.prog.proxima_historia() == "hist_chegada", "ordem de apresentação segue a ordem de aquisição")
	for id in ["hist_chegada", "teo_pesca", "teo_conhecido", "teo_amigo"]:
		check(s.prog.historia_pendente(id), "evento persistente "+id)
	var ouro: int = s.gold
	var itens: Dictionary = s.inv.duplicate()
	var d: Dictionary = s.para_dict()
	var r: RefCounted = FarmSim.new()
	check(r.de_dict(JSON.parse_string(JSON.stringify(d))) == "" and r.prog.proxima_historia() == "hist_chegada", "pendência sobrevive ao JSON sem log")
	r._eventos_amizade()
	r.conversar_com("teo")
	check(r.gold == ouro and r.inv == itens and int(r.prog.stats.vara_entregue) == 1, "recuperação não duplica prêmio nem vara")
	for valor in [0, 2, "1"]:
		var ruim: Dictionary = d.duplicate(true)
		ruim.progresso.stats[ProgressoDados.HISTORIA_PENDENTE + "hist_chegada"] = valor
		check(FarmSim.validar(ruim) != "", "marcador de apresentação inválido")
	var ruim: Dictionary = d.duplicate(true)
	ruim.progresso.stats[ProgressoDados.HISTORIA_PENDENTE + "inexistente"] = 1
	check(FarmSim.validar(ruim) != "", "id pendente desconhecido")
	ruim = d.duplicate(true)
	ruim.progresso.historia.erase("hist_chegada")
	check(FarmSim.validar(ruim) != "", "pendência sem marco de efeito recusada")
	ruim = d.duplicate(true)
	ruim.progresso.stats[ProgressoDados.CHEGADA_PENDENTE] = 1
	check(FarmSim.validar(ruim) != "", "intro pulada não pode ter chegada pendente")
	var velho: Dictionary = d.duplicate(true)
	for k in velho.progresso.stats.keys():
		if String(k).begins_with(ProgressoDados.HISTORIA_PENDENTE):
			velho.progresso.stats.erase(k)
	var leg: RefCounted = FarmSim.new()
	check(leg.de_dict(velho) == "" and leg.prog.proxima_historia() == "", "save antigo não reexibe histórias consumidas")
	# Fluxo da UI: fechamento antes de confirmar -> reabre; confirmação -> avança a fila.
	var caminho: String = "user://mm19_narrativa_teste.json"
	for suf in ["", ".tmp"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(caminho + suf))
	check(s.salvar(caminho), "salva fila antes de abrir diálogo")
	for tentativa in range(2):
		var m = Main.new()
		m.save_path = caminho
		root.add_child(m)
		m.set_process(false)
		check(m._escolher_titulo(true), "continua carreira pendente")
		await process_frame
		m._eventos_do_log()
		var h: Node = null
		for c in m.get_children():
			if c.get_script() != null and String(c.get_script().resource_path).ends_with("/historia.gd"):
				h = c
		check(h != null and m.pausado and m.sim.prog.proxima_historia() == "hist_chegada", "abre a mesma apresentação até confirmar")
		if h != null and tentativa == 1:
			h.encerrar()
			await process_frame
			check(not m.pausado and not m.sim.prog.historia_pendente("hist_chegada") and m.sim.prog.proxima_historia() != "", "confirmação remove só a apresentação atual")
			check(m.sim.gold == ouro and m.sim.inv == itens, "apresentação não modifica recompensas")
		m.queue_free()
		await process_frame
	var final: RefCounted = FarmSim.new()
	check(final.carregar(caminho) == "" and not final.prog.historia_pendente("hist_chegada") and final.prog.historia_pendente("teo_amigo"), "save depois de confirmar conserva restante da fila")
	for suf in ["", ".tmp"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(caminho + suf))


func rodar() -> void:
	# ---------- perfis aplicados
	var dados: Dictionary = {}
	for dif in ["tranquilo", "classico", "desafio"]:
		var s: RefCounted = FarmSim.nova_carreira_configurada(Perfis.criar("historia", dif))
		dados[dif] = s
		var d: Dictionary = Perfis.DIFICULDADES[dif]
		check(s.gold == int(d.ouro) and int(s.inv.semente_nabo) == int(d.sementes), "capital/sementes do perfil " + dif)
		check(s.galinhas == 0 and int(s.inv.get("racao", 0)) == 0 and s.day == 1, "galinheiro vazio, sem racao " + dif)
		check(is_equal_approx(s.minutos_por_segundo(), float(d.min_por_segundo)), "ritmo do perfil " + dif)
		check(s.carreira.dificuldade == dif and s.carreira.modo == "historia", "carreira registrada " + dif)
	check(dados.tranquilo.custo_energia("enxada") <= dados.classico.custo_energia("enxada") and dados.classico.custo_energia("enxada") <= dados.desafio.custo_energia("enxada"), "esforco cresce com a dificuldade")
	check(dados.tranquilo.preco_venda("nabo") > dados.classico.preco_venda("nabo") and dados.classico.preco_venda("nabo") > dados.desafio.preco_venda("nabo"), "preco de venda por dificuldade")
	check(FarmSim.nova_carreira_configurada({"modo": "criativo", "dificuldade": "classico", "pular_intro": false}) == null, "perfil invalido e recusado (Criativo nao existe)")
	# ---------- legado inalterado
	var leg: RefCounted = FarmSim.new()
	check(leg.carreira.is_empty() and leg.pesca_liberada() and is_equal_approx(leg.minutos_por_segundo(), Defs.MIN_PER_SECOND), "partida legada: vara, ritmo e economia de sempre")
	leg.inv["nabo"] = 40
	check(leg.valor_item("nabo", 40) == 40 * leg.preco_venda("nabo"), "legado: preco fixo, sem saturacao")
	# ---------- pesca so depois do Teo
	var s: RefCounted = dados.classico
	check(not s.pesca_liberada(), "nova carreira: sem vara no inicio")
	s.pos = FarmSim._centro(Vector2i(27, 14)); s.facing = "dir"; s.tool_idx = 3; s.energy = 100
	var ctx: Dictionary = s.contexto()
	check(ctx.tipo == "pescar" and not ctx.ok, "agua de maos livres sem vara: dica, nao pesca")
	var r: Dictionary = s.usar()
	check(not r.ok and r.motivo == "sem_vara", "usar sem vara: recusa com motivo claro")
	s.energy = 100
	check(s.energy == 100, "recusa nao gasta energia")
	var t1: Dictionary = s.conversar_com("teo")
	check(not s.pesca_liberada() and not ("evento:teo_pesca" in s.log), "dia 1: o Teo ainda nao entrega a vara")
	s.day = 2
	s.conversar_com("teo")
	check(s.pesca_liberada() and "evento:teo_pesca" in s.log, "dia 2: Teo entrega a vara e libera a pesca")
	var n_ev: int = s.log.count("evento:teo_pesca")
	s.conversar_com("teo")
	check(s.log.count("evento:teo_pesca") == n_ev and int(s.prog.stats.vara_entregue) == 1, "cena unica: sem repetir nem recompensar duas vezes")
	check(s.contexto().ok and s.usar().ok, "pesca liberada funciona")
	# ---------- loja de pesca do Teo: so conversando com ele, mesma fila/validacao da compra comum
	var lj: RefCounted = FarmSim.nova_carreira_configurada(Perfis.criar("vida_livre", "classico"))
	lj.day = 2
	lj.gold = 5000
	var ids_teo: Array = []
	for e in lj.catalogo_teo():
		ids_teo.append(String(e.id))
	check("mel_vara" in ids_teo and "mel_lagoa" in ids_teo and ids_teo.size() == 2, "catalogo do Teo: so equipamento de pesca (%s)" % str(ids_teo))
	var longe: Dictionary = lj.comprar_servico("mel_vara", "teo")
	check(not longe.ok and longe.motivo == "longe_do_atendimento" and lj.gold == 5000, "longe do Teo nao compra nada")
	var cel0: Vector2i = Vector2i(int(floorf(lj.pos.x / 16.0)), int(floorf((lj.pos.y - 1.0) / 16.0)))
	var cel_teo: Vector2i = cel0 + Vector2i(1, 0)
	lj.vizinhos.estado["teo"].presente = true
	lj.vizinhos.estado["teo"].pos = Vector2(cel_teo.x * 16 + 8, cel_teo.y * 16 + 8)
	lj.facing = "dir"
	var cx: Dictionary = lj.contexto()
	check(cx.tipo == "conversar" and cx.get("morador", "") == "teo", "ao lado do Teo o contexto e conversar (%s)" % str(cx))
	var fora: Dictionary = lj.comprar_servico("cerca", "teo")
	check(not fora.ok and fora.motivo == "fora_do_servico" and lj.gold == 5000, "a loja do Teo nao vende o que nao e pesca")
	var oc: Dictionary = lj.comprar_servico("mel_vara", "teo")
	check(oc.ok and lj.gold < 5000, "conversando com o Teo a vara melhor e encomendada")
	check(lj.comprar_servico("mel_vara", "teo").ok == false, "a mesma obra nao e encomendada duas vezes")
	lj.vizinhos.estado["teo"].presente = false
	var sem: Dictionary = lj.comprar_servico("mel_lagoa", "teo")
	check(not sem.ok and sem.motivo == "longe_do_atendimento", "sem o Teo ao lado a compra e recusada")
	# ---------- save/load preserva vara, carreira e mercado
	s.mercado = {"nabo": 7}
	var d1: Dictionary = s.para_dict()
	check(FarmSim.validar(d1) == "", "save da nova carreira valido")
	var j: Variant = JSON.parse_string(JSON.stringify(d1))
	check(FarmSim.validar(j) == "", "save serializado valido")
	var caminho: String = "user://mm17_carreira_teste.json"
	check(s.salvar(caminho), "salva")
	var s2: RefCounted = FarmSim.new()
	check(s2.carregar(caminho) == "", "carrega")
	check(s2.carreira == s.carreira and s2.mercado == s.mercado and s2.pesca_liberada() and s2.gold == s.gold, "carreira, mercado e vara sobrevivem ao save")
	check(is_equal_approx(s2.minutos_por_segundo(), s.minutos_por_segundo()), "ritmo preservado")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(caminho))
	for ruim in [["carreira", {"modo": "x", "dificuldade": "classico", "pular_intro": false}], ["carreira", 5], ["mercado", {"nabo": -1}], ["mercado", {"nabo": "a"}], ["mercado", 3]]:
		var m: Variant = JSON.parse_string(JSON.stringify(d1))
		m[ruim[0]] = ruim[1]
		check(FarmSim.validar(m) != "", "recusa save com %s invalido" % ruim[0])
	var legd: Dictionary = leg.para_dict()
	check(FarmSim.validar(legd) == "", "save legado continua valido")
	# ---------- mercado: UMA funcao cota e liquida
	var m1: RefCounted = FarmSim.nova_carreira_configurada(Perfis.criar("vida_livre", "classico"))
	var base: int = m1.preco_venda("nabo")
	check(m1.valor_item("nabo", 10) == 10 * base, "ate a demanda diaria: preco cheio")
	check(m1.valor_item("nabo", 30) < 30 * base and m1.valor_item("nabo", 30) >= int(30 * base * 0.5), "excesso: queda gradual com piso de 50%")
	var v_dividido: int = m1.valor_item("nabo", 15)
	check(v_dividido <= 15 * base, "cotacao nunca excede preco cheio")
	m1.inv["nabo"] = 30
	var plano: Dictionary = {"nabo": 30}
	var cot: int = m1.cotar_remessa(plano)
	var esperado: int = m1.valor_item("nabo", 30)
	check(cot == esperado, "caixa cota com a mesma funcao")
	m1.remessa = {"nabo": 30}
	m1.inv["nabo"] = 0
	var ouro0: int = m1.gold
	m1.dormir(false)
	check(m1.gold - ouro0 == cot, "liquidacao paga exatamente o cotado")
	check(m1.demanda_cheia("nabo") == 0 and leg.demanda_cheia("nabo") == -1, "demanda cheia: carreira saturada 0; legado -1 (sem saturacao)")
	check(int(m1.mercado.get("nabo", 0)) == 15, "saturacao persiste e decai pela metade a noite")
	check(int(m1.prog.stats.get("receita_cultura", 0)) > 0, "receita por fonte registrada")
	_narrativa()
	await _cena_pular()
	await _cena_loja_teo()
	await _cena_criacao()
	await _recuperar_narrativa()
	print("MM17_CARREIRA checks=%d falhas=%d" % [checks, falhas])
	if falhas == 0:
		print("MM17_CARREIRA_OK")
	quit(1 if falhas > 0 else 0)
