extends SceneTree
## UI MM03: clica nos botoes reais de menu, mochila (comer), pericias, amigos, opcoes, dialogo (presentear), cozinha, pesca (maquina de estados) e no botao de menu do HUD tatil.
const FarmSim = preload("res://scripts/sim/farm_sim.gd")
const Defs = preload("res://scripts/sim/defs.gd")
const MenuJogo = preload("res://scripts/ui/menu_jogo.gd")
const Dialogo = preload("res://scripts/ui/dialogo.gd")
const Cozinha = preload("res://scripts/ui/cozinha.gd")
const PescaView = preload("res://scripts/ui/pesca_view.gd")
const Touch = preload("res://scripts/ui/touch.gd")
const Criacao = preload("res://scripts/ui/criacao.gd")
const Progresso = preload("res://scripts/sim/progresso.gd")
const Colecoes = preload("res://scripts/sim/colecoes.gd")
const Avatares = preload("res://scripts/sim/avatares.gd")
var checks: int = 0
var falhas: int = 0
var fonte: Font

func check(c: bool, m: String) -> void:
	checks += 1
	if not c:
		falhas += 1
		push_error("FALHA: " + m)

func _init() -> void:
	call_deferred("rodar")

func _achar(no: Node, nome: String) -> Node:
	return no.find_child(nome, true, false)

## Catalogo paginado (8 por pagina): procura o item na pagina atual e, se nao estiver, percorre as paginas (MM14: 2 sementes novas empurram melhorias para a pagina 2).
func _vai(cat: CanvasLayer, nome: String) -> Node:
	var n: Node = _achar(cat, nome)
	if n != null:
		return n
	var paginas: int = maxi(1, ceili(float(cat.sim.catalogo().size()) / 8.0))
	for p in range(paginas):
		cat.pagina = p
		cat._monta("")
		n = _achar(cat, nome)
		if n != null:
			return n
	return null

func _clica(b: Node) -> void:
	b.emit_signal("pressed")

func _textos(no: Node) -> String:
	var t: String = ""
	for c in no.find_children("*", "Label", true, false):
		t += (c as Label).text + "\n"
	for c in no.find_children("*", "Button", true, false):
		t += "[" + (c as Button).text + "]"
	return t

func rodar() -> void:
	# Headless: fixa o viewport logico do projeto, nao o tamanho residual do driver dummy.
	root.content_scale_size = Vector2i(480, 270)
	root.size = Vector2i(480, 270)
	await process_frame
	fonte = ThemeDB.fallback_font
	await _menu()
	await _manejo_leiteiro()
	await _itens_e_slots()
	await _dialogo()
	await _cozinha()
	await _pesca()
	await _touch()
	await _criacao()
	await _diario_historia_catalogo()
	await _caderno_descobertas()
	await _planejamento_agricola()
	print("UI_CHECKS=%d" % checks)
	if falhas > 0:
		print("UI_FALHAS=%d" % falhas)
		quit(1)
	else:
		print("UI_TESTES_OK")
		quit(0)

## Layout: nenhum botao se sobrepoe a outro e nenhum texto passa da borda do painel.
func _layout_ok(raiz: Node, painel: Control, rotulo: String) -> void:
	var caixa: Rect2 = Rect2(Vector2.ZERO, painel.size)
	var botoes: Array = raiz.find_children("*", "Button", true, false)
	var ruins: Array = []
	for i in range(botoes.size()):
		var ri: Rect2 = Rect2(botoes[i].global_position, botoes[i].size)
		if not Rect2(painel.global_position, painel.size).encloses(ri):
			ruins.append("botao '%s' fora do painel" % botoes[i].text)
		for j in range(i + 1, botoes.size()):
			var rj: Rect2 = Rect2(botoes[j].global_position, botoes[j].size)
			if ri.intersects(rj):
				ruins.append("'%s' x '%s' sobrepoem" % [botoes[i].text, botoes[j].text])
	for l in raiz.find_children("*", "Label", true, false):
		var lab: Label = l
		if lab.text == "" or not lab.is_visible_in_tree():
			continue
		var larg: float = lab.size.x if lab.autowrap_mode != TextServer.AUTOWRAP_OFF else lab.get_minimum_size().x
		var dir: float = lab.global_position.x + larg - (painel.global_position.x + painel.size.x)
		var rl: Rect2 = Rect2(lab.global_position, Vector2(larg, lab.get_minimum_size().y))
		for bt in botoes:
			if bt.is_ancestor_of(lab) or not (bt as Control).is_visible_in_tree():
				continue
			if rl.intersects(Rect2(bt.global_position, bt.size).grow(-1.0)):      # texto solto por cima de um botao/slot (hotbar x cabecalho da mochila)
				ruins.append("texto '%s' sobre o botao '%s'" % [lab.text.substr(0, 24), bt.name])
				break
		if dir > 0.5:
			ruins.append("texto '%s' passa %.0f px da borda (pos %s tam %s)" % [lab.text.substr(0, 24), dir, str(lab.global_position), str(lab.size)])
	check(ruins.is_empty(), "layout %s: %s" % [rotulo, str(ruins)])

func _painel_de(layer: Node) -> Control:
	for ch in layer.get_children():
		if ch is NinePatchRect:
			return ch
	return null

func _manejo_leiteiro() -> void:
	var s = FarmSim.new()
	var m: CanvasLayer = MenuJogo.new()
	root.add_child(m)
	m.abrir(s, fonte, {"vol_musica": 0.8, "vol_ambiente": 0.8, "vol_efeitos": 0.8})
	await process_frame
	_clica(_achar(m, "aba_aves"))
	await process_frame
	_layout_ok(m, _painel_de(m), "animais/galinhas")
	_clica(_achar(m, "abrir_gado"))
	await process_frame
	check(m.aba == "gado" and _textos(m).contains("Construa o celeiro"), "ficha sem celeiro explica desbloqueio")
	_layout_ok(m, _painel_de(m), "animais/sem_celeiro")
	s.obras["celeiro"] = {"estado": "pronta", "lote": "sul_a", "pedido": 1, "pronta": 1}
	m._ir("gado")
	await process_frame
	_layout_ok(m, _painel_de(m), "animais/celeiro_vazio")
	s.gold = 5000
	s.inv.racao = 20
	s.comprar("zebu")
	s.comprar("zebu")
	s.dormir(false)
	m._ir("gado")
	await process_frame
	var antes: Dictionary = s.para_dict().duplicate(true)
	check(_textos(m).contains("Mimosa") and _textos(m).contains("Baunilha") and _textos(m).contains("Ração:"), "ficha mostra as duas zebus e o estoque")
	var b: Button = _achar(m, "manejar_zebu_0") as Button
	check(b != null and b.disabled, "manejo a distancia desabilitado")
	_layout_ok(m, _painel_de(m), "animais/duas_zebus")
	check(s.para_dict() == antes, "consultar animais nao altera save")
	_clica(_achar(m, "voltar_aves"))
	await process_frame
	check(m.aba == "aves", "retorna ao bando")
	m.queue_free()
	await process_frame

func _menu() -> void:
	var s = FarmSim.new()
	s.clima_forcado = "sol"
	s.energy = 30
	s.inv.nabo = 2; s.inv.truta = 1; s.inv.semente_nabo = 3
	var cfg: Dictionary = {"vol_musica": 0.8, "vol_ambiente": 0.8, "vol_efeitos": 0.8}
	var m: CanvasLayer = MenuJogo.new()
	root.add_child(m)
	m.abrir(s, fonte, cfg)
	await process_frame
	var sn: Button = _achar(m, "slot_nabo") as Button
	var st: Button = _achar(m, "slot_truta") as Button
	var ss: Button = _achar(m, "slot_semente_nabo") as Button
	check(sn != null and st != null and ss != null and sn.dados.qtd == 2 and st.dados.qtd == 1 and ss.dados.qtd == 3, "mochila: grade com um slot por item e a quantidade")
	var ocupados: int = m.corpo.find_children("slot_*", "Button", true, false).size()
	var vazios: int = m.corpo.find_children("vazio_*", "Button", true, false).size()
	check(sn.size == Vector2(32, 32), "mochila: slot 32 px com alvo de toque ampliado")
	check(ocupados == 4 and ocupados + vazios == MenuJogo.MOCHILA_CAP, "grade 12x2: 24 slots, 4 ocupados, o resto vazio (%d+%d)" % [ocupados, vazios])
	check(m.sel_item == "semente_nabo" and _textos(m).contains("Semente de nabo  x3") and _textos(m).contains("Plante em solo arado"), "painel de informacao mostra o item selecionado")
	_clica(_achar(m, "ferr_regador"))
	await process_frame
	check(s.tool_idx == 1 and (_achar(m, "ferr_regador") as Button).dados.sel, "barra de ferramentas da mochila equipa a ferramenta")
	s.tool_idx = 0
	check(_achar(m, "comer_semente_nabo") == null, "semente nao tem botao de comer")
	var painel: Control = m.corpo.get_parent()
	for aba_id in ["mochila", "diario", "pericias", "amigos", "opcoes"]:
		m._ir(aba_id)
		await process_frame
		_layout_ok(m, painel, "menu/" + aba_id)
	m._ir("mochila")
	await process_frame
	_clica(_achar(m, "slot_nabo"))
	await process_frame
	var cn: Button = _achar(m, "comer_nabo") as Button
	check(cn != null and not cn.disabled and cn.text.contains("+12"), "botao comer nabo mostra o ganho")
	_clica(cn)
	await process_frame
	check(s.energy == 42 and s.inv.nabo == 1, "clicar em comer consome o nabo e recupera energia")
	check(_textos(m).contains("Energia +12"), "feedback do comer na tela")
	s.energy = Defs.ENERGY_MAX
	m._ir("mochila")
	await process_frame
	check((_achar(m, "comer_nabo") as Button).disabled, "energia cheia: comer desabilitado")
	_clica(_achar(m, "aba_pericias"))
	await process_frame
	check(_textos(m).contains("Agricultura  nível 0") and _textos(m).contains("Culinária"), "aba de pericias mostra as quatro")
	s.xp.pesca = 80
	m._ir("pericias")
	await process_frame
	check(_textos(m).contains("Pesca  nível 3"), "nivel refletido na aba de pericias")
	_clica(_achar(m, "aba_amigos"))
	await process_frame
	check(_textos(m).contains("Teo - Desconhecido (0)") and _textos(m).contains("Verão 12"), "aba de amigos mostra Teo, amizade e aniversario")
	for id in ["lucia","teo","bento"]:
		for prefixo in ["perfil_","data_"]:
			var linha:Label=_achar(m,prefixo+id)
			check(linha!=null and linha.get_theme_font("font").get_string_size(linha.text,HORIZONTAL_ALIGNMENT_LEFT,-1,linha.get_theme_font_size("font_size")).x<=312,"Amigos: linha completa "+prefixo+id)
	var inicio_dia:int=s.day
	var inicio_hora:float=s.minute
	s.day=61
	s.minute=610
	m._ir("amigos")
	await process_frame
	check(_achar(m,"data_lucia").text.contains("Aniversário hoje") and m._local_amigo("lucia")=="Mercearia","Lúcia no balcão e aniversário em outono 5")
	s.minute=1250
	check(m._local_amigo("bento")=="Fora do expediente","Bento fechou a oficina")
	s.day=inicio_dia
	s.minute=inicio_hora
	m._ir("amigos")
	await process_frame
	var antes_mem: Dictionary = s.para_dict().duplicate(true)
	_clica(_achar(m,"presentes_teo"))
	await process_frame
	check(m.aba=="presentes_mem" and _textos(m).contains("Dica conhecida") and _textos(m).contains("0 presentes distintos"),"caderno de gostos distingue dica inicial")
	_layout_ok(m,_painel_de(m),"menu/caderno de gostos")
	check(s.para_dict()==antes_mem,"consultar gostos não muda save")
	_clica(_achar(m,"voltar_presentes"))
	await process_frame
	check(m.aba=="amigos","volta à vila")
	s.inv.truta=1
	check(s.presentear("teo","truta").ok,"presente para caderno")
	m._ir("amigos")
	_clica(_achar(m,"presentes_teo"))
	await process_frame
	check(_textos(m).contains("Truta · Adorou") and _textos(m).contains("Entregas: 1"),"caderno mostra reação observada")
	_layout_ok(m,_painel_de(m),"menu/caderno após presente")
	_clica(_achar(m,"aba_diario"))
	await process_frame
	var antes_cal: Dictionary = s.para_dict().duplicate(true)
	_clica(_achar(m,"abrir_calendario"))
	await process_frame
	check(m.aba=="calendario" and m.cal_ano==1 and m.cal_est==0 and m.cal_dia==1,"abre calendário na data atual")
	check((_achar(m,"cal_dia_13") as Button).text.contains("F"),"feira marcada")
	_layout_ok(m,_painel_de(m),"menu/calendario")
	_clica(_achar(m,"cal_dia_13"))
	await process_frame
	check(_textos(m).contains("Feira das Sementes"),"detalhe de feira")
	_layout_ok(m,_painel_de(m),"menu/calendario/feira")
	_clica(_achar(m,"cal_seguinte"))
	await process_frame
	_clica(_achar(m,"cal_dia_12"))
	await process_frame
	check(m.cal_est==1 and _textos(m).contains("Aniversários: Teo"),"aniversário da próxima estação")
	_clica(_achar(m,"cal_hoje"))
	await process_frame
	check(m.cal_est==0 and m.cal_dia==1 and s.para_dict()==antes_cal,"navegação é consulta pura")
	_clica(_achar(m,"cal_voltar"))
	await process_frame
	check(m.aba=="diario","retorno ao diário")
	_clica(_achar(m, "aba_opcoes"))
	await process_frame
	var recebido: Array = []
	m.volume_mudou.connect(func(bus: String, v: float) -> void: recebido.append([bus, v]))
	var sl: HSlider = _achar(m, "vol_musica") as HSlider
	sl.value = 0.3
	check(recebido == [["musica", 0.3]] and absf(float(cfg.vol_musica) - 0.3) < 0.001, "slider de volume emite e atualiza a configuracao")
	var salvou: Array = [false]
	m.salvar_pedido.connect(func() -> void: salvou[0] = true)
	_clica(_achar(m, "salvar"))
	check(salvou[0], "botao salvar pede o salvamento")
	var fechou: Array = [false]
	m.fechado.connect(func() -> void: fechou[0] = true)
	_clica(_achar(m, "fechar"))
	await process_frame
	check(fechou[0], "fechar emite o sinal e libera o menu")
	check(not is_instance_valid(m) or m.is_queued_for_deletion(), "menu foi liberado")
	# mochila vazia
	var v = FarmSim.new()
	v.inv = {"semente_nabo": 0, "nabo": 0, "ovo": 0, "racao": 0}
	var m2: CanvasLayer = MenuJogo.new()
	root.add_child(m2)
	m2.abrir(v, fonte, cfg)
	await process_frame
	check(_textos(m2).contains("vazia"), "mochila vazia avisa")
	m2.queue_free()

func _dialogo() -> void:
	var s = FarmSim.new()
	s.clima_forcado = "sol"
	s.inv.truta = 1; s.inv.nabo = 1; s.inv.racao = 2
	var d: CanvasLayer = Dialogo.new()
	root.add_child(d)
	d.abrir(s, fonte, "teo")
	await process_frame
	check(_textos(d).contains("Teo") and d.texto.text != "" and d.texto.text.contains("+20 amizade"), "dialogo mostra o nome, a fala e o ganho da 1a conversa")
	check(int(s.vizinhos.amizades.teo.pontos) == 20, "abrir o dialogo conversa pela FarmSim")
	_layout_ok(d, d.caixa, "dialogo/principal")
	check(d.caixa.get_node_or_null("retrato") != null and (d.caixa.get_node("retrato") as TextureRect).texture != null, "dialogo do Teo mostra o retrato PixelLab")
	check(d.texto.position.x > 60.0 and d.texto.position.x + d.texto.size.x <= d.caixa.size.x, "texto do dialogo fica ao lado do retrato, dentro da caixa")
	_clica(_achar(d, "presentear"))
	await process_frame
	_layout_ok(d, d.caixa, "dialogo/presentes")
	check(_achar(d, "dar_truta") != null and _achar(d, "dar_nabo") != null and _achar(d, "dar_racao") == null, "lista de presentes exclui racao e sementes")
	_clica(_achar(d, "dar_truta"))
	await process_frame
	check(s.inv.truta == 0 and int(s.vizinhos.amizades.teo.pontos) == 100 and d.texto.text.contains("perfeito"), "presente adorado: item consumido, +80 e reacao do Teo na tela")
	_clica(_achar(d, "presentear"))
	await process_frame
	_clica(_achar(d, "dar_nabo"))
	await process_frame
	check(s.inv.nabo == 1 and d.texto.text.contains("hoje"), "segundo presente no dia e recusado e o item volta intacto")
	var fechou: Array = [false]
	d.fechado.connect(func() -> void: fechou[0] = true)
	_clica(_achar(d, "despedir"))
	check(fechou[0], "despedir fecha")
	# sem itens
	var v = FarmSim.new()
	v.inv = {"semente_nabo": 1, "nabo": 0, "ovo": 0, "racao": 1}
	var d2: CanvasLayer = Dialogo.new()
	root.add_child(d2)
	d2.abrir(v, fonte, "teo")
	_clica(_achar(d2, "presentear"))
	await process_frame
	check(d2.texto.text.contains("nada para dar"), "sem itens presenteaveis: avisa")
	d2.queue_free()

func _cozinha() -> void:
	var s = FarmSim.new()
	s.clima_forcado = "sol"
	s.loc = "casa"
	s.inv.ovo = 2; s.inv.nabo = 0
	var c: CanvasLayer = Cozinha.new()
	root.add_child(c)
	c.abrir(s, fonte)
	await process_frame
	_layout_ok(c, _painel_de(c), "cozinha")
	check(_textos(c).contains("Prato 22 | insumos 24") and _textos(c).contains("Energia +35"), "cozinha explica energia e cotacao dos insumos e prato")
	check(not (_achar(c, "cozinhar_omelete") as Button).disabled and (_achar(c, "cozinhar_ensopado") as Button).disabled and (_achar(c, "cozinhar_salada") as Button).disabled, "so a receita com ingredientes suficientes fica habilitada")
	_clica(_achar(c, "cozinhar_omelete"))
	await process_frame
	check(s.inv.omelete == 1 and s.inv.ovo == 0 and _textos(c).contains("Pronto: Omelete"), "cozinhar pelo botao produz o prato e consome os ovos")
	check((_achar(c, "cozinhar_omelete") as Button).disabled, "sem ovos, o botao desabilita")
	# Segunda página: mantém layout e acesso ao final do catálogo.
	if not c.seguinte.disabled:
		_clica(c.seguinte)
		await process_frame
		check(c.pagina == 1 and _achar(c,"cozinhar_sopa_tomate")!=null,"cozinha: próxima página mostra receitas adicionais")
		_layout_ok(c,_painel_de(c),"cozinha/pagina_2")
		_clica(c.anterior)
		await process_frame
	# fora de casa a FarmSim recusa mesmo com o botao forcado
	s.loc = "fazenda"; s.inv.ovo = 2
	c._cozinhar("omelete")
	check(_textos(c).contains("Só dá para cozinhar em casa") and s.inv.ovo == 2, "fora de casa: recusa sem consumir")
	c.queue_free()

func _pesca() -> void:
	var s = FarmSim.new()
	s.clima_forcado = "sol"
	s.pescas = 1; s._pesca_seed = 12345
	# acerto: espera -> mordida -> apertar
	var p: CanvasLayer = PescaView.new()
	root.add_child(p)
	p.abrir(s, fonte, Vector2(100, 100))
	var mordeu: Array = [0]
	p.mordeu.connect(func() -> void: mordeu[0] += 1)
	var res: Array = []
	p.terminou.connect(func(r: Dictionary) -> void: res.append(r))
	p._process(0.1)
	check(p.fase == PescaView.Fase.ESPERA and mordeu[0] == 0, "comeca esperando")
	p._process(s.pesca_espera())
	check(p.fase == PescaView.Fase.MORDIDA and mordeu[0] == 1, "depois da espera o peixe morde (um unico aviso)")
	p.apertar()
	check(p.fase == PescaView.Fase.DUELO and p.duelo != null and s.inv.get("carpa", 0) + s.inv.get("truta", 0) + s.inv.get("bagre", 0) == 0, "fisgar na janela abre o duelo da linha (ainda sem peixe)")
	p.apertar()
	check(p.fase == PescaView.Fase.DUELO, "apertar durante o duelo nao o encerra")
	var n_q: int = 0
	while p.fase == PescaView.Fase.DUELO and n_q < 3000:                  # bot que acompanha o peixe
		p.segurar(p.duelo.centro_zona() + p.duelo.zona_vel * 0.2 < p.duelo.peixe)
		p._process(1.0 / 60.0)
		n_q += 1
	check(p.fase == PescaView.Fase.FIM and p.resultado.ok and int(s.inv.get(p.resultado.peixe, 0)) == 1, "vencer o duelo traz o peixe (%d quadros)" % n_q)
	p.apertar()
	check(int(s.inv.get(p.resultado.peixe, 0)) == 1, "apertar de novo nao duplica o peixe")
	p._process(1.2)
	await process_frame
	check(res.size() == 1 and res[0].ok, "resultado entregue uma unica vez (%d, fase %d, fim_t %.2f)" % [res.size(), p.fase if is_instance_valid(p) else -1, p._fim_t if is_instance_valid(p) else -1.0])
	# duelo perdido: nunca segura A -> a linha afrouxa, nada no inventario, so xp de consolo
	var sd = FarmSim.new(); sd.clima_forcado = "sol"; sd.pescas = 1; sd._pesca_seed = 777
	var pd: CanvasLayer = PescaView.new()
	root.add_child(pd)
	pd.abrir(sd, fonte, Vector2(100, 100))
	pd._process(sd.pesca_espera()); pd.apertar()
	var nd: int = 0
	while pd.fase == PescaView.Fase.DUELO and nd < 3000:
		pd.segurar(false); pd._process(1.0 / 60.0); nd += 1
	check(pd.fase == PescaView.Fase.FIM and not pd.resultado.ok and pd.msg.contains("afrouxou"), "duelo parado: o peixe escapa (%d quadros)" % nd)
	check(sd.inv.get("carpa", 0) + sd.inv.get("truta", 0) + sd.inv.get("bagre", 0) == 0 and int(sd.xp.pesca) == 1, "duelo perdido: nada entra e rende 1 xp")
	pd._process(1.2)
	# cedo demais
	var s2 = FarmSim.new(); s2.clima_forcado = "sol"
	var p2: CanvasLayer = PescaView.new()
	root.add_child(p2)
	p2.abrir(s2, fonte, Vector2(100, 100))
	p2._process(0.2)
	p2.apertar()
	check(p2.fase == PescaView.Fase.FIM and not p2.resultado.ok and p2.msg.contains("Cedo"), "apertar antes da mordida: peixe desconfia")
	check(s2.inv.get("carpa", 0) + s2.inv.get("truta", 0) + s2.inv.get("bagre", 0) == 0, "nada entra no inventario")
	p2._process(2.0); p2.queue_free()
	# tarde demais
	var s3 = FarmSim.new(); s3.clima_forcado = "sol"
	var p3: CanvasLayer = PescaView.new()
	root.add_child(p3)
	p3.abrir(s3, fonte, Vector2(100, 100))
	p3._process(s3.pesca_espera())
	check(p3.fase == PescaView.Fase.MORDIDA, "mordeu")
	p3._process(s3.pesca_janela() + 0.05)
	check(p3.fase == PescaView.Fase.FIM and not p3.resultado.ok and p3.msg.contains("Escapou"), "janela expirada: escapou")
	p3.queue_free()
	# nivel maior = janela maior
	var s4 = FarmSim.new()
	var j0: float = s4.pesca_janela()
	s4.xp.pesca = 320
	check(s4.pesca_janela() > j0 + 0.4, "pericia de pesca alarga a janela")

func _touch() -> void:
	var t: CanvasLayer = Touch.new()
	root.add_child(t)
	t.iniciar(fonte)
	t.ctl.size = Vector2(480, 270)
	t._layout()
	check(t.rect_menu.size.x >= 18 and t.rect_menu.position.x > 400 and t.rect_menu.position.y < 20, "botao de menu no canto superior direito, com alvo de toque razoavel")
	var abriu: Array = [0]
	t.menu.connect(func() -> void: abriu[0] += 1)
	var ev: InputEventScreenTouch = InputEventScreenTouch.new()
	ev.index = 0
	ev.pressed = true
	ev.position = t.rect_menu.get_center()
	t._input(ev)
	check(abriu[0] == 1, "toque no botao de menu abre o menu")
	var up: InputEventScreenTouch = InputEventScreenTouch.new()
	up.index = 0; up.pressed = false; up.position = ev.position
	t._input(up)
	var fora: InputEventScreenTouch = InputEventScreenTouch.new()
	fora.index = 1; fora.pressed = true; fora.position = Vector2(300, 150)
	t._input(fora)
	check(abriu[0] == 1, "toque fora do botao nao abre o menu")
	t.queue_free()

func _criacao() -> void:
	var c: CanvasLayer = Criacao.new()
	root.add_child(c)
	c.abrir(fonte, "Fazendeira", "Minha Fazenda")
	await process_frame
	_layout_ok(c, _painel_de(c), "criacao")
	check(_achar(c, "avatar_feminino") != null and _achar(c, "avatar_masculino") != null, "seletor de avatar existe")
	check(not (_achar(c, "avatar_feminino") as Button).disabled and (_achar(c, "avatar_masculino") as Button).disabled == (not Avatares.disponivel("masculino")), "masculino so habilita com rig completo")
	if not Avatares.disponivel("masculino"):
		c.escolher_avatar("masculino")
		check(c.avatar == "feminino", "sem rig masculino nao inventa substituto")
	var res: Array = []
	c.concluido.connect(func(n: String, f: String) -> void: res.append([n, f]))
	c.campo_nome.text = "   "
	_clica(_achar(c, "comecar"))
	check(res.is_empty() and c.aviso.text.contains("nome não é válido"), "nome vazio: recusa e explica")
	c.campo_nome.text = "Lia"
	c.campo_fazenda.text = "Vale<>"
	_clica(_achar(c, "comecar"))
	check(res.is_empty() and c.aviso.text.contains("fazenda"), "fazenda invalida: recusa e explica")
	c.campo_fazenda.text = "  Vale   Verde "
	check(c.roupa == 0 and _achar(c, "roupa_5") != null and c.previa.material == null, "criacao oferece 6 cores de roupa; a original nao usa shader")
	_clica(_achar(c, "roupa_2"))
	check(c.roupa == 2 and c.previa.material != null and _achar(c, "roupa_2").text == "•" and _achar(c, "roupa_0").text == "", "escolher cor marca a amostra e muda a previa")
	c.escolher_roupa(99)
	check(c.roupa == 2, "indice de roupa invalido e ignorado")
	_clica(_achar(c, "comecar"))
	check(res == [["Lia", "Vale Verde"]] and c.roupa == 2, "nomes validos: confirma normalizado e guarda a cor escolhida")
	check(c.campo_nome.max_length == 14, "campo limita o tamanho digitado")
	await process_frame
	check(not is_instance_valid(c) or c.is_queued_for_deletion(), "tela liberada")

func _caderno_descobertas() -> void:
	var s = FarmSim.new()
	var base: Vector2i = Colecoes.progresso(s.prog.stats)
	check(base.x == 0 and base.y >= 24, "caderno: novo jogo sem descobertas, catalogo inicial completo")
	var ids: Array = []
	for g in range(Colecoes.GRUPOS.size()):
		for e in Colecoes.entradas(g, s.prog.stats):
			check(not ids.has(e.id) and Defs.ITENS.has(e.id), "catalogo de descoberta unico e real: " + String(e.id))
			ids.append(e.id)
	# Um presente/compra nao comprova a atividade; dinheiro e inventario nao definem descobertas.
	s.inv.carpa = 10
	s.inv.madeira = 10
	s.prog.contar("comprou_madeira")
	check(not Colecoes.descoberto(s.prog.stats, "carpa") and not Colecoes.descoberto(s.prog.stats, "madeira"), "posse e compra nao contam como coleta/pesca")
	# Estatisticas de uma carreira anterior: as evidencias ja salvas continuam valendo.
	s.prog.contar("colheu_nabo")
	s.prog.contar("colheu_nabo")
	s.prog.contar("pescou_truta")
	s.prog.contar("colher_flor")
	check(Colecoes.progresso(s.prog.stats).x == 3, "repetir colheita nao duplica descoberta")
	s.loc = "casa"
	s.inv.ovo = 2
	var pre: Dictionary = s.para_dict().duplicate(true)
	check(not s.cozinhar("receita_falsa").ok and s.para_dict() == pre, "receita invalida nao cria descoberta")
	check(s.cozinhar("omelete").ok and Colecoes.descoberto(s.prog.stats, "omelete"), "cozinha real registra a descoberta")
	var save: Dictionary = JSON.parse_string(JSON.stringify(s.para_dict()))
	var loaded = FarmSim.new()
	check(loaded.de_dict(save) == "" and Colecoes.progresso(loaded.prog.stats).x == 4, "descobertas persistem usando stats existentes")
	var m: CanvasLayer = MenuJogo.new()
	root.add_child(m)
	m.abrir(loaded, fonte, {"vol_musica": 0.8, "vol_ambiente": 0.8, "vol_efeitos": 0.8})
	await process_frame
	_clica(_achar(m, "aba_diario"))
	await process_frame
	var antes: Dictionary = loaded.para_dict().duplicate(true)
	_clica(_achar(m, "abrir_colecoes"))
	await process_frame
	check(m.aba == "colecoes" and _textos(m).contains("4/%d registradas" % base.y), "caderno acessivel pelo diario com progresso")
	for g in range(Colecoes.GRUPOS.size()):
		var b: Button = _achar(m, "colecao_grupo_" + str(g)) as Button
		if not b.disabled:
			_clica(b)
		await process_frame
		check(m.colecao_grupo == g, "troca de grupo pelo botao")
		_layout_ok(m, _painel_de(m), "colecoes/" + str(g))
		for n in range(mini(Colecoes.entradas(g, loaded.prog.stats).size(), 8)):
			var e: Dictionary = Colecoes.entradas(g, loaded.prog.stats)[n]
			check(_achar(m, "descoberta_" + String(e.id)) != null, "entrada visivel: " + String(e.id))
	_clica(_achar(m,"abrir_memorias"))
	await process_frame
	check(m.aba=="memorias_lugar" and _textos(m).contains("0/12"),"memórias no diário")
	check((_achar(m,"memoria_vbarco") as Button).disabled,"pista não descoberta")
	_layout_ok(m,_painel_de(m),"memórias/pistas")
	check((_achar(m,"memorias_anterior") as Button).disabled,"primeira página sem retorno")
	_clica(_achar(m,"memorias_proxima"))
	await process_frame
	check(m.memoria_pagina==1 and _achar(m,"memoria_mb_placa_221")!=null and _achar(m,"memoria_vs_rede")!=null,"quatro novas pistas na página dois")
	check((_achar(m,"memoria_vs_rede") as Button).disabled and (_achar(m,"memorias_proxima") as Button).disabled,"pista bloqueada e última página")
	_layout_ok(m,_painel_de(m),"memórias/pistas página dois")
	_clica(_achar(m,"memorias_anterior"))
	await process_frame
	check(m.memoria_pagina==0 and _achar(m,"memoria_vbarco")!=null,"retorno às oito memórias anteriores")
	_clica(_achar(m,"memorias_voltar"))
	await process_frame
	_clica(_achar(m, "colecoes_voltar"))
	await process_frame
	check(m.aba == "diario" and loaded.para_dict() == antes, "consulta de colecoes nao altera save, itens ou moedas")
	# Fixture apenas para a interface; a suíte de simulação usa os gatilhos reais.
	loaded.prog.stats["ler"]=1
	loaded.prog.stats["memoria_lugar_vbarco"]=1
	m._ir("colecoes")
	_clica(_achar(m,"abrir_memorias"))
	await process_frame
	_clica(_achar(m,"memoria_vbarco"))
	await process_frame
	check(_textos(m).contains("Remendos de maré") and _achar(m,"memoria_rota")!=null,"leitura de memória descoberta")
	_layout_ok(m,_painel_de(m),"memórias/detalhe")
	loaded.prog.stats["ler"]=2
	loaded.prog.stats["memoria_lugar_vs_rede"]=1
	_clica(_achar(m,"memorias_lista"))
	await process_frame
	_clica(_achar(m,"memorias_proxima"))
	await process_frame
	_clica(_achar(m,"memoria_vs_rede"))
	await process_frame
	check(_textos(m).contains("As mudas da associação"),"nova memória legível")
	_layout_ok(m,_painel_de(m),"memórias/detalhe da página dois")
	_clica(_achar(m,"memorias_lista"))
	await process_frame
	check(m.memoria_pagina==1 and _achar(m,"memoria_vs_rede")!=null,"detalhe retorna à página de origem")
	m.queue_free()
	await process_frame

func _diario_historia_catalogo() -> void:
	# ---- Diario: objetivos ativos com progresso, total e equipamento
	var s = FarmSim.new()
	s.clima_forcado = "sol"
	var m: CanvasLayer = MenuJogo.new()
	root.add_child(m)
	m.abrir(s, fonte, {"vol_musica": 0.8, "vol_ambiente": 0.8, "vol_efeitos": 0.8})
	await process_frame
	_clica(_achar(m, "aba_diario"))
	await process_frame
	var tx: String = _textos(m)
	check(tx.contains("0 / %d cumpridos" % Progresso.MISSOES.size()) and tx.contains("Conhecer a casa   0/1") and tx.contains("Regador de lata"), "diario: total, objetivo inicial e equipamento (%s)" % tx.substr(0, 80))
	_layout_ok(m, m.corpo.get_parent(), "menu/diario_inicio")
	s.prog.missoes_ok = ["chegada", "lavrar", "plantar", "regar"]
	s.prog.stats = {"lavrar": 3, "colher": 1}
	m._ir("diario")
	await process_frame
	tx = _textos(m)
	check(tx.contains("4 / %d" % Progresso.MISSOES.size()) and tx.contains("Bom dia, galinhas   0/1") and tx.contains("Primeira colheita   1/3"), "diario reflete progresso (cumpridas, 1/3 colhidos)")
	check(not tx.contains("Conhecer a casa"), "missao cumprida some da lista")
	_layout_ok(m, m.corpo.get_parent(), "menu/diario_meio")
	s.ovos_prontos=1
	m._ir("diario")
	await process_frame
	check(_textos(m).contains("Recolher ovo   0/1") and s.ovos_prontos==1,"ninho pronto orienta recolha sem retirar o ovo")
	s.ovos_prontos=0
	s.prog.missoes_ok = Progresso_tutorial()
	m._ir("diario")
	await process_frame
	_layout_ok(m, m.corpo.get_parent(), "menu/diario_tres_ativas")
	var barras: int = 0
	for c in m.corpo.get_children():
		if c is ColorRect:
			barras += 1
	check(barras <= 2 * 3, "no maximo 3 objetivos (2 barras cada), vi %d" % barras)
	m.queue_free()
	# ---- Historia: paginas, contador, ultima fecha
	var h: CanvasLayer = preload("res://scripts/ui/historia.gd").new()
	root.add_child(h)
	h.abrir(fonte, [{"quem": "A", "texto": "um"}, {"quem": "B", "texto": "dois"}, {"quem": "C", "texto": "tres"}])
	await process_frame
	var fechou: Array = [false]
	h.fechado.connect(func() -> void: fechou[0] = true)
	check(_textos(h).contains("1 / 3") and _textos(h).contains("um"), "historia comeca na pagina 1")
	_layout_ok(h, _painel_de(h), "historia")
	var bt: Button = _achar(h, "continuar") as Button
	check(bt.text == "Continuar", "botao Continuar nas paginas intermediarias")
	_clica(bt)
	await process_frame
	check(_textos(h).contains("2 / 3") and _textos(h).contains("dois") and not fechou[0], "avanca para a pagina 2 sem fechar")
	_clica(bt)
	await process_frame
	check(bt.text == "Começar" and _textos(h).contains("tres") and not fechou[0], "ultima pagina muda o rotulo")
	_clica(bt)
	check(fechou[0], "clicar na ultima pagina fecha")
	# ---- Catalogo dinamico: melhorias, compra pelo botao, trava por nivel, rebuild
	var k = FarmSim.new()
	k.clima_forcado = "sol"
	k.gold = 500
	var cat: CanvasLayer = preload("res://scripts/ui/catalogo.gd").new()
	root.add_child(cat)
	cat.abrir(k, fonte)
	await process_frame
	_layout_ok(cat, cat.painel, "catalogo")
	check(_vai(cat, "item_mel_regador") != null and _vai(cat, "item_mel_enxada") != null and _vai(cat, "item_mel_vara") != null, "catalogo mostra as 3 melhorias")
	check((_vai(cat, "item_mel_enxada") as Button).disabled == (500 < 400) and not (_vai(cat, "item_mel_regador") as Button).disabled, "botao habilita conforme as moedas")
	_clica(_vai(cat, "item_mel_regador"))
	await process_frame
	check(k.gold == 150 and int(k.entregas.mel_regador) == 1, "comprar pelo botao cobra e agenda a entrega")
	var confirma: bool = _textos(cat).contains("Comprado")     # antes de _vai(): paginar remonta a tela e limpa a mensagem
	check(_vai(cat, "item_mel_regador") == null and confirma, "apos comprar a melhoria some e a tela confirma")
	_layout_ok(cat, cat.painel, "catalogo_apos_compra")
	check((_vai(cat, "item_mel_enxada") as Button).disabled, "150 moedas: enxada (400) desabilitada")
	cat.queue_free()
	# degrau com exigencia de nivel: botao desabilitado e texto explica
	var k2 = FarmSim.new()
	k2.gold = 5000
	k2.prog.melhorias.regador = 1
	var cat2: CanvasLayer = preload("res://scripts/ui/catalogo.gd").new()
	root.add_child(cat2)
	cat2.abrir(k2, fonte)
	await process_frame
	var trava: Button = _vai(cat2, "item_mel_regador") as Button
	check(trava != null and trava.disabled and trava.text.contains("exige agricultura 3"), "regador de aco: desabilitado e mostra a exigencia")
	_layout_ok(cat2, cat2.painel, "catalogo_trava")
	cat2._comprar("mel_regador")
	check(k2.gold == 5000 and k2.entregas.is_empty() and _textos(cat2).contains("Falta nível"), "forcar a compra: recusa, nao cobra e explica")
	cat2.queue_free()

func Progresso_tutorial() -> Array:
	return preload("res://scripts/sim/progresso.gd").TUTORIAL.duplicate()

## MM06: apresentacao dos itens (todas as categorias tem sigla/cor/ordem), slot, HUD integrado, catalogo paginado e dialogo com presentes em grade.
func _itens_e_slots() -> void:
	var ItensUi = preload("res://scripts/ui/itens_ui.gd")
	var Estilo = preload("res://scripts/ui/estilo.gd")
	var siglas: Dictionary = {}
	var tudo_ok: bool = true
	for id in Defs.ITENS.keys():
		var tipo: String = String(Defs.ITENS[id].tipo)
		var sg: String = ItensUi.sigla(id)
		tudo_ok = tudo_ok and tipo in ItensUi.ORDEM_TIPO and ItensUi.CORES_TIPO.has(tipo) and ItensUi.AJUDA.has(tipo) and ItensUi.SIGLAS.has(id) and sg.length() <= 3 and not siglas.has(sg)
		siglas[sg] = id
	check(tudo_ok, "todo item do jogo tem categoria, cor, ajuda e sigla unica de ate 3 letras (novo item sem apresentacao reprova)")
	var inv: Dictionary = {"prato_x": 1, "sopa_tomate": 1, "nabo": 2, "semente_nabo": 3, "carpa": 1, "ovo": 0}
	check(ItensUi.ids_ordenados(inv) == ["semente_nabo", "nabo", "carpa", "sopa_tomate"], "ordem da grade: categoria e depois a ordem do catalogo; itens zerados/desconhecidos fora")
	var d: Dictionary = ItensUi.dados_slot("carpa", 3)
	check(d.icone != null and d.sigla == "", "carpa PixelLab cabe no slot 32 em escala 1:1")
	# MM10-4: icones PixelLab 32 por item - os aprovados cabem no slot em 1:1; os reprovados continuam com sigla (nunca arte ruim integrada)
	var com_icone: Array = ["muda_salina","vagem_verde","baunilha","broa_flor","salicornia","favo_serra","mel_serra","broa", "milho", "abobora", "laranja", "semente_milho", "semente_abobora", "nabo", "tomate", "ovo", "racao", "flor", "carpa", "bagre", "semente_tomate", "omelete", "ensopado", "salada", "truta_ervas", "bolinho_bagre", "sopa_tomate", "adubo", "truta", "caldo_peixe", "molho_peixe", "mandioca", "semente_mandioca", "madeira", "pedra", "farinha", "fuba", "achard", "batata_doce", "semente_batata_doce", "leite", "aloe", "semente_nabo", "queijo_fresco"]
	var natureza:={"muda_salina":Vector2(16,26),"vagem_verde":Vector2(15,26),"baunilha":Vector2(16,26),"broa_flor":Vector2(24,23),"salicornia":Vector2(20,20),"favo_serra":Vector2(20,26),"mel_serra":Vector2(24,24)}
	for iid in natureza:
		var recurso:Dictionary=ItensUi.dados_slot(iid,2,true)
		check(recurso.qtd==2 and recurso.icone!=null and recurso.icone.get_size()==natureza[iid],"dimensão nativa de "+iid)
		var pequeno:Dictionary=ItensUi.dados_slot(iid,2,false,Estilo.SLOT_COMPACTO)
		check(pequeno.icone==null and pequeno.sigla==ItensUi.sigla(iid),"sigla compacta de "+iid)
		check(ItensUi.descricao(iid)!=ItensUi.AJUDA[Defs.ITENS[iid].tipo],"pista própria de "+iid)
	for iid in ["semente_nabo","queijo_fresco"]:
		var pilha:Dictionary=ItensUi.dados_slot(iid,12,true)
		check(pilha.qtd==12 and pilha.icone!=null and pilha.icone.get_size()==(Vector2(24,24) if iid=="semente_nabo" else Vector2(22,20)), "ícone e quantidade de "+iid)
		var curto:Dictionary=ItensUi.dados_slot(iid,12,false,Estilo.SLOT_COMPACTO)
		check(curto.icone==null and curto.sigla==ItensUi.sigla(iid),"grade compacta sem recorte de "+iid)
	for iid in com_icone:
		var di: Dictionary = ItensUi.dados_slot(iid, 1)
		check(di.icone != null and di.sigla == "", "icone PixelLab de %s cabe no slot (1:1)" % iid)
	for iid in Defs.ITENS:
		check(com_icone.count(iid)==1,"exatamente um ícone de inventário para "+iid)
	check(com_icone.size()==Defs.ITENS.size(),"catálogo completo com %d ícones"%com_icone.size())
	var compacto: Dictionary = ItensUi.dados_slot("carpa", 3, false, Estilo.SLOT_COMPACTO)
	check(compacto.icone == null and compacto.sigla == "Crp", "catalogo compacto conserva fallback sem reamostrar")
	var r: Rect2 = Rect2(10, 12, Estilo.SLOT_ITEM, Estilo.SLOT_ITEM)
	var ic: Texture2D = ItensUi.icone("carpa")
	if ic != null:
		var ir: Rect2 = Rect2(Estilo.pos_icone(ic, r), ic.get_size())
		check(r.grow(-2).encloses(ir), "icone original centralizado sem invadir a moldura")
	var img: Image = Image.create(29, 29, false, Image.FORMAT_RGBA8)
	var grande: Texture2D = ImageTexture.create_from_image(img)
	check(not Estilo.cabe_icone(grande, r.size), "icone acima da area util 28x28 rejeitado")
	check(ItensUi.icone("carpa") != null and ItensUi.icone("carpa").get_width() > 20, "icone grande real aparece no painel de informacao")
	# HUD: slots integrados desenham os mesmos dados da mochila
	var sim = FarmSim.new()
	sim.tool_idx = 2
	var Hud = preload("res://scripts/ui/hud.gd")
	var h = Hud.new()
	root.add_child(h)
	h.iniciar(sim, fonte)
	await process_frame
	check(h.slot_em(h._rect_slot(1, h.raiz.size).get_center()) == 1 and h.slot_em(h._rect_slot(2, h.raiz.size).get_center() + Vector2(0, -3)) == 2, "HUD: toque no slot seleciona (o selecionado sobe 3 px)")
	h.queue_free()
	# MM10-A: informacao curta e fiel a regra economica, com folga dentro da moldura.
	var info = FarmSim.new()
	info.energy = 20
	for id in Defs.ITENS:
		info.inv[id] = 1
	var mi: CanvasLayer = MenuJogo.new()
	root.add_child(mi)
	mi.abrir(info, fonte, {"vol_musica": 0.8, "vol_ambiente": 0.8, "vol_efeitos": 0.8})
	await process_frame
	# H1: ferramenta melhorada mostra "+N" no slot (o icone e o mesmo em todos os niveis); a base e o servico no Bento (nivel emprestado) nao mostram
	check(not mi._dados_ferramenta(Defs.TOOLS.find("machado")).has("nivel") or int(mi._dados_ferramenta(Defs.TOOLS.find("machado")).nivel) == 0, "machado base: sem etiqueta de nivel")
	info.prog.melhorias["machado"] = 2
	check(int(mi._dados_ferramenta(Defs.TOOLS.find("machado")).get("nivel", 0)) == 2, "machado nivel 2: etiqueta +2")
	info.prog.servicos["machado"] = {"dias": 2}
	check(int(mi._dados_ferramenta(Defs.TOOLS.find("machado")).get("nivel", 0)) == 0, "machado no servico do Bento (emprestado): sem etiqueta")
	info.prog.servicos.erase("machado")
	info.prog.melhorias.erase("machado")
	var ordem_ui: Array = ItensUi.ids_ordenados(info.inv)
	for id in ordem_ui:
		var pg_alvo: int = ordem_ui.find(id) / MenuJogo.MOCHILA_CAP
		if mi.mochila_pagina != pg_alvo:
			mi.mochila_pagina = pg_alvo
			mi.sel_item = ""
			mi._ir("mochila")
			await process_frame
			_layout_ok(mi, _painel_de(mi), "mochila/pagina_%d" % pg_alvo)
		var b: Node = _achar(mi, "slot_" + String(id))
		check(b != null, "item acessivel: " + String(id))
		if b == null:
			continue
		_clica(b)
		await process_frame
		var desc: Label = _achar(mi, "info_descricao") as Label
		check(desc != null and desc.get_line_count() <= 2 and desc.position.y + desc.size.y <= 196.0, "descricao dentro da caixa: " + String(id))
	check(not ItensUi.descricao("sopa_tomate").contains("vale mais"), "descricao nao promete lucro culinario")
	info.day = 71 # feira da colheita: pratos +30%
	mi._ir("mochila")
	await process_frame
	mi.sel_item = "sopa_tomate"
	mi._ir("mochila")
	await process_frame
	_clica(_achar(mi, "slot_sopa_tomate"))
	await process_frame
	check(_textos(mi).contains("vale 260 (feira)") and not _textos(mi).contains("vale 200"), "mochila mostra cotacao da feira, igual a remessa")
	mi.queue_free()
	# catalogo paginado: 8 por pagina, anterior/seguinte, compra preserva a pagina
	var k = FarmSim.new()
	k.gold = 99999
	for m in Defs.MELHORIAS.keys():
		k.prog.melhorias[m] = 0
	var cat: CanvasLayer = preload("res://scripts/ui/catalogo.gd").new()
	root.add_child(cat)
	cat.abrir(k, fonte)
	await process_frame
	var total: int = k.catalogo().size()
	check(total > 8 and _achar(cat, "seguinte") != null and not (_achar(cat, "seguinte") as Button).disabled, "catalogo com %d entradas e paginado" % total)
	check(cat.painel.size.y <= 270.0, "painel do catalogo cabe na altura de 270 px (%d)" % int(cat.painel.size.y))
	_clica(_achar(cat, "seguinte"))
	await process_frame
	check(cat.pagina == 1 and _achar(cat, "item_semente_nabo") == null and (_achar(cat, "anterior") as Button).disabled == false, "segunda pagina mostra as demais entradas")
	_layout_ok(cat, cat.painel, "catalogo_pag2")
	cat.queue_free()
	# dialogo: presentes em grade (slots), digitacao pulada ao tocar, caixa volta ao tamanho normal
	var g = FarmSim.new()
	for id in Defs.ITENS.keys():
		g.inv[id] = 1
	var dlg: CanvasLayer = Dialogo.new()
	root.add_child(dlg)
	dlg.abrir(g, fonte, "teo")
	await process_frame
	var altura0: float = dlg.caixa.size.y
	var ev := InputEventScreenTouch.new()
	ev.pressed = true
	dlg._pular(ev)
	check(dlg.texto.visible_ratio == 1.0, "tocar na caixa mostra a fala inteira")
	dlg._menu_presentes()
	await process_frame
	var slots: Array = dlg.opcoes.find_children("dar_*", "Button", true, false)
	_layout_ok(dlg, dlg.caixa, "dialogo/presentes_completos")
	check(slots.size() >= 13 and slots.size() <= Dialogo.CAP_ITENS and dlg.caixa.size.y > altura0, "presentes: grade paginada e caixa cresce para cima")
	var lista_presentes: Array = []
	for iid in ItensUi.ids_ordenados(g.inv):
		if not Defs.ITENS[iid].tipo in ["semente","racao"]:
			lista_presentes.append(iid)
	var vistos_presentes: Array = []
	var antes_presentes: Dictionary = g.para_dict().duplicate(true)
	for pg in range(ceili(float(lista_presentes.size())/Dialogo.CAP_ITENS)):
		for btn in dlg.opcoes.find_children("dar_*","Button",true,false):
			vistos_presentes.append(String(btn.dados.id))
		var prox: Button = _achar(dlg,"itens_seguinte") as Button
		if prox != null and not prox.disabled:
			_clica(prox)
			await process_frame
			_layout_ok(dlg,dlg.caixa,"presentes/pagina_%d" % (pg+1))
	check(vistos_presentes==lista_presentes,"todos os presentes acessíveis, inclusive além de 24")
	check(g.para_dict()==antes_presentes,"paginar presentes não consome itens nem amizade")
	var bottom: float = dlg.caixa.position.y + dlg.caixa.size.y
	check(bottom <= dlg.get_viewport().get_visible_rect().size.y and dlg.caixa.position.y >= 0.0, "caixa de presentes cabe inteira no viewport (y=%s, fim=%s, viewport=%s)" % [dlg.caixa.position.y, bottom, dlg.get_viewport().get_visible_rect().size])
	var y_aberto: float = dlg.caixa.position.y
	await create_timer(0.16).timeout
	check(is_equal_approx(dlg.caixa.position.y, y_aberto), "fade nao sobrescreve a ancora da grade aberta imediatamente")
	check(is_equal_approx(dlg.caixa.position.y + dlg.caixa.size.y, roundf(dlg.get_viewport().get_visible_rect().size.y - 10.0)), "borda inferior ancorada 10 px do viewport apos a animacao")
	dlg._menu_principal()
	check(is_equal_approx(dlg.caixa.size.y, altura0), "voltar restaura a altura da caixa")
	dlg.queue_free()


func _planejamento_agricola() -> void:
	var s = FarmSim.new()
	s.day = 80 # outono 24: nabo pode amadurecer na manha do dia 28
	var antes: Dictionary = s.para_dict().duplicate(true)
	var previsao: Array = s.previsao_semana()
	check(previsao.size() == 7 and previsao[0].dia == 81 and previsao[6].dia == 87, "previsao: sete dias futuros consecutivos")
	check(previsao[0].clima == s.previsao() and previsao[4].estacao == 3 and previsao[4].dia_estacao == 1, "previsao atravessa virada de estacao")
	check(s.previsao_plantio("nabo").estado == "seguro" and s.previsao_plantio("nabo").colheita_dia == 84, "plantio: ultimo dia seguro do nabo")
	check(s.previsao_plantio("nabo", 81).estado == "risco_estacao", "plantio: perde cultura se amanhece no inverno")
	check(s.previsao_plantio("tomate", 1).estado == "fora_epoca", "plantio: tomate fora da primavera")
	check(s.previsao_plantio("nabo", 28).estado == "seguro", "plantio: atravessa estacoes ambas permitidas")
	check(s.previsao_plantio("inexistente").estado == "invalida" and s.previsao_plantio("nabo", 0).estado == "invalida", "plantio: consulta invalida segura")
	var r: Dictionary = s.resumo_lavoura()
	check(r.plantadas == 0 and r.maduras == 0 and r.regar == 0, "resumo inicial da lavoura")
	check(s.para_dict() == antes, "planejamento nao altera estado salvo")
	var m: CanvasLayer = MenuJogo.new()
	root.add_child(m)
	m.abrir(s, fonte, {"vol_musica": 0.8, "vol_ambiente": 0.8, "vol_efeitos": 0.8})
	await process_frame
	var aba: Node = _achar(m, "aba_planejar")
	check(aba != null, "planejamento acessivel pelo menu")
	if aba != null:
		_clica(aba)
		await process_frame
		var txt: String = _textos(m)
		check(txt.contains("próximos 7 dias") and txt.contains("Outono 28") and txt.contains("Risco:"), "planejamento: clima, colheita e aviso visiveis")
		_layout_ok(m, _painel_de(m), "menu/planejar")
		_clica(_achar(m,"abrir_pesca"))
		await process_frame
		check(_textos(m).contains("Enseada") and _textos(m).contains("Lago da mata"),"pesqueiros no calendário")
		_layout_ok(m,_painel_de(m),"menu/pesqueiros")
		_clica(_achar(m,"voltar_pesca"))
	check(s.para_dict() == antes, "abrir planejamento nao altera estado")
	m.queue_free()
