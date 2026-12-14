extends CanvasLayer
const Caderno = preload("res://scripts/sim/caderno.gd")
const Divisoria = preload("res://scripts/sim/divisoria.gd")
## Dialogo com morador: fala (clima/estacao/amizade), "Presentear" (escolhe item da mochila) e "Despedir". A regra vive na FarmSim/Moradores.
const Mutirao = preload("res://scripts/sim/mutirao.gd")
const Defs = preload("res://scripts/sim/defs.gd")
const Estilo = preload("res://scripts/ui/estilo.gd")
const Moradores = preload("res://scripts/sim/moradores.gd")
const Art = preload("res://scripts/art.gd")
const Retratos = preload("res://scripts/ui/retratos.gd")
const ItensUi = preload("res://scripts/ui/itens_ui.gd")
signal fechado
signal familia
signal partilhou
signal loja(modo: String)          # MM17: pede a main para abrir o catalogo do morador (Teo: equipamento de pesca)
var sim: Object
var fonte: Font
var id: String = ""
var caixa: NinePatchRect
var texto: Label
var nome: Label
var opcoes: Control
var retrato: TextureRect
const LARG: float = 366.0
const COLS_ITENS: int = 10
const CAP_ITENS: int = 24
var itens_pagina: int = 0
const RETRATO_X: float = 74.0                # espaco reservado ao retrato (quando o morador tem arte de retrato)
const ALT: float = 92.0

func abrir(s: Object, f: Font, morador: String) -> void:
	sim = s
	fonte = f
	id = morador
	layer = 20
	var vp: Vector2 = get_viewport().get_visible_rect().size
	var tex: Texture2D = Retratos.textura(id)
	var tem: bool = tex != null
	var larg: float = LARG + (RETRATO_X if tem else 0.0)
	var dx: float = RETRATO_X if tem else 0.0
	caixa = Estilo.painel(self, Vector2((vp.x - larg) * 0.5, vp.y - ALT - 10).round(), Vector2(larg, ALT))
	if tem:
		var moldura: ColorRect = ColorRect.new()
		moldura.color = Color(0.17, 0.10, 0.06)
		moldura.position = Vector2(8, 10)
		moldura.size = Vector2(68, 68)
		moldura.mouse_filter = Control.MOUSE_FILTER_IGNORE
		caixa.add_child(moldura)
		retrato = TextureRect.new()
		retrato.texture = tex
		Retratos.configurar(retrato)
		retrato.position = Vector2(10, 12)
		retrato.name = "retrato"
		caixa.add_child(retrato)
	caixa.mouse_filter = Control.MOUSE_FILTER_STOP
	caixa.gui_input.connect(_pular)
	nome = Estilo.rotulo(caixa, fonte, Vector2(14 + dx, 8), "", Color(1, 0.86, 0.45))
	texto = Estilo.rotulo(caixa, fonte, Vector2(14 + dx, 22), "")
	texto.size = Vector2(larg - 28 - dx, 30)
	texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	opcoes = Control.new()
	opcoes.position = Vector2(12 + dx, ALT - 26)
	Estilo.entrada(caixa)
	caixa.add_child(opcoes)
	if id in ["kanto","bako"]:
		nome.text="Kanto · Tinturaria" if id=="kanto" else "Bako · Trançado"
		texto.text=sim.Tinturaria.fala(sim) if id=="kanto" else sim.Fibras.fala(sim)
		var proposta:String=sim.Fibras.convite(sim,id)
		if proposta!="":
			var fase:int=sim.Fibras.fase(sim)
			var dia:int=sim.day
			var btn:=Estilo.botao(opcoes,fonte,Vector2(94,0),Vector2(194,18),proposta,_fibras.bind(fase,dia),false)
			btn.name="trocar_fibras"
		_digita()
		Estilo.botao(opcoes,fonte,Vector2.ZERO,Vector2(86,18),"Despedir",fechar_menu,false).name="despedir"
		return
	var r: Dictionary = sim.conversar_com(id)
	if r.has("expressao"):
		_expressao(r.expressao)
	elif r.get("mesa",false):
		_expressao("feliz")
	nome.text = "%s  (%s)" % [r.nome, _tier_txt(r.tier)]
	texto.text = String(r.texto) + ("   +%d amizade" % int(r.pontos) if int(r.pontos) > 0 else "")
	_menu_principal()

func _fibras(fase:int,dia:int):
	var botao:=opcoes.get_node("trocar_fibras") as Button
	if botao.disabled: return
	botao.disabled=true
	texto.text=sim.Fibras.conversar(sim,id,fase,dia)
	_digita()
	partilhou.emit()

func _expressao(e: String) -> void:
	if is_instance_valid(retrato):
		retrato.texture = Retratos.textura(id, e)

func _tier_txt(t: String) -> String:
	return {"desconhecido": "desconhecido", "conhecido": "conhecido", "amigo": "amigo", "proximo": "próximo"}.get(t, t)

func _limpa() -> void:
	for c in opcoes.get_children():
		opcoes.remove_child(c)          # sai da arvore na hora: nomes dos novos botoes nao colidem com os antigos
		c.queue_free()

var _tw: Tween
## Cresce a caixa para cima (ancora embaixo) e posiciona as opcoes; _menu_principal volta ao tamanho normal.
func _altura(alt: float, y_opcoes: float) -> void:
	caixa.size.y = alt
	caixa.position.y = roundf(get_viewport().get_visible_rect().size.y - alt - 10.0)
	opcoes.position.y = y_opcoes


## Maquina de escrever: ~80 caracteres/s (no maximo 1,2 s); tocar na caixa mostra o texto inteiro.
func _digita() -> void:
	if _tw != null and _tw.is_valid():
		_tw.kill()
	texto.visible_ratio = 0.0
	var dur: float = clampf(texto.text.length() * 0.012, 0.15, 1.2)
	_tw = texto.create_tween()
	_tw.tween_property(texto, "visible_ratio", 1.0, dur)

func _pular(ev: InputEvent) -> void:
	if (ev is InputEventScreenTouch or ev is InputEventMouseButton) and ev.pressed:
		if _tw != null and _tw.is_valid():
			_tw.kill()
		texto.visible_ratio = 1.0

func _menu_principal() -> void:
	itens_pagina = 0
	_digita()
	_limpa()
	_altura(ALT, ALT - 26.0)
	Estilo.botao(opcoes, fonte, Vector2(0, 0), Vector2(66, 18), "Presentear", _menu_presentes, false).name = "presentear"
	Estilo.botao(opcoes, fonte, Vector2(70, 0), Vector2(66, 18), "Despedir", fechar_menu, false).name = "despedir"
	var p_atual: Dictionary = sim.pedido_ativo()
	if id == "teo" or (not p_atual.is_empty() and sim.dono_pedido(p_atual) == id):
		var p: Dictionary = p_atual
		var rot: String = "Pedido"
		if not p.is_empty() and sim.dono_pedido(p) == id and int(sim.inv.get(String(p.item), 0)) >= int(p.qtd):
			rot = "Entregar"
		Estilo.botao(opcoes, fonte, Vector2(140, 0), Vector2(66, 18), rot, _pedido, false).name = "pedido"
	if Mutirao.disponivel(sim,id):
		Estilo.botao(opcoes,fonte,Vector2(210,0),Vector2(66,18),"Mutirão",_mutirao,false).name = "mutirao"
	if id == "bento" and Divisoria.disponivel(sim):
		Estilo.botao(opcoes,fonte,Vector2(280,0),Vector2(66,18),"Cocho",_cocho,false).name = "cocho"
	if id == "teo" and sim.pesca_liberada():
		Estilo.botao(opcoes, fonte, Vector2(210, 0), Vector2(66, 18), "Pesca", _abrir_loja_teo, false).name = "pesca"
	if sim.feira_aberta() and not Moradores.barraca_de(id, sim.feira_evento()).is_empty():
		Estilo.botao(opcoes, fonte, Vector2(280, 0), Vector2(66, 18), "Concurso", _menu_concurso, false).name = "concurso"

	if id=="teo" and sim.prog.stats.has(sim.Lar.VOTOS) and not sim.feira_aberta():
		Estilo.botao(opcoes,fonte,Vector2(280,0),Vector2(66,18),"Família",_familia,false).name="familia"
	if Caderno.disponivel(sim,id):
		_altura(ALT+23, ALT-26)
		Estilo.botao(opcoes,fonte,Vector2(0,22),Vector2(130,18),"Receita de família",_pagina,false).name = "pagina"

	if id=="teo" and sim._perto_do_morador(id):
		var etapa:int=sim.RedesTeo.fase(sim)
		var pedido_rede:="Rede do barco"
		if etapa==sim.RedesTeo.ENTREGA: pedido_rede="Entregar rede · 45"
		if etapa<sim.RedesTeo.FEITO:
			_altura(ALT+23, ALT-26)
			Estilo.botao(opcoes,fonte,Vector2(140,22),Vector2(140,18),pedido_rede,_rede.bind(etapa),false).name="rede_teo"

	if sim.Hortas.encontro(sim,id):
		_altura(ALT+23, ALT-26)
		Estilo.botao(opcoes,fonte,Vector2(140,22),Vector2(140,18),"Caldo da terça",_caldo,false).name="caldo"

	if sim.Vigia.presente(sim,id):
		_altura(ALT+23, ALT-26)
		Estilo.botao(opcoes,fonte,Vector2(284,22),Vector2(62,18),"Vigia",_vigia,false).name="vigia"

func _rede(etapa:int):
	var botao:=opcoes.get_node("rede_teo") as Button
	if botao.disabled: return
	botao.disabled=true
	texto.text=sim.RedesTeo.falar(sim,etapa)
	_digita()
	partilhou.emit()

func _vigia() -> void:
	_limpa()
	_altura(ALT+22, ALT-4)
	texto.size.y=58
	texto.text=sim.Vigia.fala(sim,id)
	_digita()
	if sim.Vigia.pode(sim,id):
		var acao:="Entregar materiais" if id=="bento" else "Abrir o livro"
		Estilo.botao(opcoes,fonte,Vector2.ZERO,Vector2(142,21),acao,_confirmar_vigia,false).name="vigia_sim"
	Estilo.botao(opcoes,fonte,Vector2(152,0),Vector2(106,21),"Despedir",fechar_menu,false).name="despedir"

func _confirmar_vigia() -> void:
	var resposta:String=sim.Vigia.confirmar(sim,id)
	if resposta.is_empty():
		_vigia()
		return
	_limpa()
	texto.text=resposta
	_digita()
	Estilo.botao(opcoes,fonte,Vector2(152,0),Vector2(106,21),"Despedir",fechar_menu,false).name="despedir"

func _caldo() -> void:
	_limpa()
	texto.text="Vola deixou o pilão. Que legume vamos levar à panela? Uma unidade da mochila."
	_digita()
	for i in 3:
		var cu: String=["nabo","milho","tomate"][i]
		var b:=Estilo.botao(opcoes,fonte,Vector2(i*84,0),Vector2(80,20),Defs.CROPS[cu].nome,_servir.bind(cu),false)
		b.name="caldo_"+cu
		b.disabled=sim.inv.get(cu,0)<1
	Estilo.botao(opcoes,fonte,Vector2(255,0),Vector2(80,20),"Voltar",_menu_principal,false)

func _servir(cu: String) -> void:
	var fala: String=sim.Hortas.servir(sim,id,cu)
	if fala!="":
		texto.text=fala
		_expressao("feliz")
		partilhou.emit()
	_menu_principal()

func _familia() -> void:
	fechar_menu()
	familia.emit()

func _pagina() -> void:
	_limpa()
	var pagina: Array = Caderno.PAGINAS[id]
	var item: String = pagina[0]
	texto.text = "%s · Traga 1 %s para aprender. Na mochila: %d." % [pagina[2],Defs.ITENS[item].nome,sim.inv.get(item,0)]
	_digita()
	var b := Estilo.botao(opcoes,fonte,Vector2.ZERO,Vector2(140,20),"Entregar e aprender",_aprender,false)
	b.name = "aprender"
	b.disabled = sim.inv.get(item,0) < 1
	Estilo.botao(opcoes,fonte,Vector2(150,0),Vector2(70,20),"Voltar",_menu_principal,false)

func _aprender() -> void:
	if Caderno.aprender(sim,id):
		texto.text = Caderno.PAGINAS[id][1]+" Veja Técnicas no fogão."
		_expressao("feliz")
		nome.text = "%s  (%s)" % [Moradores.DADOS[id].nome,_tier_txt(sim.vizinhos.tier(id))]
	else:
		texto.text = "Confira a mochila e fale comigo pessoalmente."
	_menu_principal()

func _cocho() -> void:
	_limpa()
	texto.text = "Uma divisória deixa você alimentar os pintos primeiro.\n4 madeiras e 1 pedra. Instale no galinheiro pela aba Animais."
	_digita()
	Estilo.botao(opcoes,fonte,Vector2.ZERO,Vector2(116,18),"Entregar materiais",_fabricar_cocho,false).name = "fabricar_cocho"
	Estilo.botao(opcoes,fonte,Vector2(126,0),Vector2(70,18),"Voltar",_menu_principal,false)

func _fabricar_cocho() -> void:
	texto.text = "Divisória pronta! Abra Animais diante da porta do galinheiro." if Divisoria.fabricar(sim) else "Confira o horário e traga 4 madeiras e 1 pedra."
	_menu_principal()

func _mutirao() -> void:
	_limpa()
	var insumos: Dictionary = Mutirao.PROJETOS[id].insumos
	var lista: Array = []
	var cabe := true
	for k in insumos:
		var n := int(sim.inv.get(k,0))
		cabe = cabe and n >= int(insumos[k])
		lista.append("%s %d/%d" % [Defs.ITENS[k].nome,n,insumos[k]])
	var fala := "Faço o suporte para o barril da mata. Você instala?" if id == "bento" else "Preparo três refeições para amanhã. Uma por dia no banco da mata."
	texto.text = fala + "\n" + " · ".join(lista) + " · Normais primeiro."
	_digita()
	var b := Estilo.botao(opcoes,fonte,Vector2.ZERO,Vector2(120,18),"Entregar materiais" if cabe else "Faltam materiais",_contribuir,false)
	b.name = "contribuir"
	b.disabled = not cabe
	Estilo.botao(opcoes,fonte,Vector2(128,0),Vector2(72,18),"Voltar",_menu_principal,false).name = "voltar_mutirao"

func _contribuir() -> void:
	if Mutirao.contribuir(sim,id):
		texto.text = Mutirao.objetivo(sim)
	else:
		texto.text = "Confira os materiais e o horário de atendimento."
	_menu_principal()

func _abrir_loja_teo() -> void:
	loja.emit("teo")
	fechar_menu()

## Concurso da feira (MM07): grade com os itens da mochila que o concurso aceita; tocar inscreve. Uma inscricao por feira.
func _menu_concurso() -> void:
	_limpa()
	var ev: Dictionary = sim.feira_evento()
	var c: Dictionary = ev.concurso
	var ja: bool = sim.feira_feitas.has(sim._chave_concurso())
	var elegiveis: Array = [] if ja else ItensUi.ids_filtrados(sim.inv, c.tipos)
	var recorte: Dictionary = ItensUi.recorte_pagina(elegiveis, itens_pagina, CAP_ITENS)
	itens_pagina = int(recorte.pagina)
	var n: int = 0
	for k in recorte.ids:
		var item: String = String(k)
		var sl: Button = Estilo.slot(opcoes, fonte, Vector2((n % COLS_ITENS) * Estilo.PASSO_SLOT, (n / COLS_ITENS) * Estilo.PASSO_SLOT), Vector2(Estilo.SLOT_ITEM, Estilo.SLOT_ITEM), "concurso_" + item, func() -> void: _inscrever(item))
		sl.mostrar(ItensUi.dados_slot(item, int(sim.inv[item])))
		sl.tooltip_text = String(Defs.ITENS[item].nome)
		n += 1
	if ja:
		texto.text = "%s: você já se inscreveu neste ano." % c.rotulo
	elif n == 0:
		texto.text = "%s: traga um produto seu (%s). Prêmios: %d / %d / %d de ouro." % [c.rotulo, ", ".join(c.tipos), int(c.premios[0]), int(c.premios[1]), int(c.premios[2])]
	else:
		texto.text = "%s. Toque no que quer inscrever. Prêmios: %d / %d / %d." % [c.rotulo, int(c.premios[0]), int(c.premios[1]), int(c.premios[2])]
	_digita()
	_fecha_grade_itens(n, int(recorte.total), true)

func _inscrever(item: String) -> void:
	var r: Dictionary = sim.concurso_inscrever(item)
	if r.ok:
		texto.text = "%s: %dº lugar (%d pontos). %s   +%d ouro" % [r.rotulo, int(r.posicao), int(r.pontos), r.fala, int(r.ouro)]
	else:
		texto.text = {"fechada": "A feira já fechou.", "ja_inscrito": "Você já se inscreveu.", "item_invalido": "Isso não entra no concurso."}.get(String(r.motivo), "Não deu.")
	_menu_principal()

## Pedido semanal do Teo: mostra o que ele precisa e, com os itens na mochila, entrega pela recompensa.
func _pedido() -> void:
	var p: Dictionary = sim.pedido_ativo()
	if id == "lucia" and p.get("morador") == id and p.item == "nabo" and int(sim.inv.get("nabo",0)) >= p.qtd:
		_limpa()
		texto.text = "Faço sopa hoje. Posso levar %d nabos por %d de ouro?" % [p.qtd,sim.recompensa_pedido(p)]
		_digita()
		Estilo.botao(opcoes,fonte,Vector2.ZERO,Vector2(90,18),"Entregar",_resolver_pedido,false)
		Estilo.botao(opcoes,fonte,Vector2(96,0),Vector2(90,18),"Guardar",fechar_menu,false)
		return
	_resolver_pedido()

func _resolver_pedido() -> void:
	var p: Dictionary = sim.pedido_ativo()
	var n: String = String(Moradores.DADOS[id].nome)
	if p.is_empty() or sim.dono_pedido(p) != id:
		texto.text = n + ": Não tenho pedido para você nesta semana."
		_digita()
		return
	var nome_item: String = String(Defs.ITENS[String(p.item)].nome).to_lower()
	if int(sim.inv.get(String(p.item), 0)) >= int(p.qtd):
		var r: Dictionary = sim.entregar_pedido(id)
		if r.ok:
			texto.text = "%s: Obrigado!   +%d ouro, +%d amizade" % [n, int(r.ouro), int(r.pontos)]
		else:
			texto.text = n + ": Hoje não dá. Volte ao atendimento."
		_menu_principal()
		return
	texto.text = "%s: Preciso de %d %s até o dia %d. Pago %d de ouro. (você tem %d)" % [n, int(p.qtd), nome_item, int(p.prazo), sim.recompensa_pedido(p), int(sim.inv.get(String(p.item), 0))]
	_digita()

## Presentes: grade de slots (10 por linha) com os itens da mochila que servem de presente; tocar entrega. O nome vem na dica (mouse) e na fala depois de dar.
func _menu_presentes() -> void:
	_limpa()
	var elegiveis: Array = []
	for k in ItensUi.ids_ordenados(sim.inv):
		if not String(Defs.ITENS[k].tipo) in ["semente", "racao"]:
			elegiveis.append(k)
	var recorte: Dictionary = ItensUi.recorte_pagina(elegiveis, itens_pagina, CAP_ITENS)
	itens_pagina = int(recorte.pagina)
	var n: int = 0
	for k in recorte.ids:
		var item: String = String(k)
		var sl: Button = Estilo.slot(opcoes, fonte, Vector2((n % COLS_ITENS) * Estilo.PASSO_SLOT, (n / COLS_ITENS) * Estilo.PASSO_SLOT), Vector2(Estilo.SLOT_ITEM, Estilo.SLOT_ITEM), "dar_" + item, func() -> void: _dar(item))
		sl.mostrar(ItensUi.dados_slot(item, int(sim.inv[item])))
		sl.tooltip_text = String(Defs.ITENS[item].nome)
		n += 1
	texto.text = "Toque num item para presentear." if n > 0 else "Você não tem nada para dar."
	_digita()
	_fecha_grade_itens(n, int(recorte.total), false)

## Espaço calculado pelo número de linhas; não encobre o texto nem a borda inferior.
func _fecha_grade_itens(n: int, paginas: int, concurso: bool) -> void:
	var linhas: int = ceili(float(n if paginas <= 1 else CAP_ITENS) / COLS_ITENS)
	var fim: float = linhas * Estilo.PASSO_SLOT
	_altura(maxf(ALT, 58.0 + fim + 26.0), 58.0)
	Estilo.botao(opcoes, fonte, Vector2(0, fim + 2.0), Vector2(46, 16), "Voltar", _menu_principal, false).name = "voltar"
	if paginas > 1:
		var prev: Button = Estilo.botao(opcoes, fonte, Vector2(64, fim + 2.0), Vector2(62, 16), "Anterior", func() -> void: _pagina_itens(-1, concurso), false)
		prev.name = "itens_anterior"
		prev.disabled = itens_pagina == 0
		var contador: Label = Estilo.rotulo(opcoes, fonte, Vector2(138, fim + 5.0), "%d/%d" % [itens_pagina + 1, paginas])
		contador.name = "itens_contador"
		var prox: Button = Estilo.botao(opcoes, fonte, Vector2(196, fim + 2.0), Vector2(62, 16), "Próxima", func() -> void: _pagina_itens(1, concurso), false)
		prox.name = "itens_seguinte"
		prox.disabled = itens_pagina + 1 >= paginas

func _pagina_itens(delta: int, concurso: bool) -> void:
	itens_pagina += delta
	if concurso:
		_menu_concurso()
	else:
		_menu_presentes()

func _dar(item: String) -> void:
	var r: Dictionary = sim.presentear(id, item)
	if r.ok:
		texto.text = "%s   (%+d amizade%s)" % [r.texto, int(r.pontos), ", aniversário!" if r.aniversario else ""]
		_expressao("feliz" if int(r.pontos) > 0 else ("triste" if int(r.pontos) < 0 else "neutro"))
	else:
		texto.text = {"ja_presenteou_hoje": "Já dei um presente hoje. Volte amanhã.", "limite_semanal": "Muitos presentes esta semana.", "sem_item": "Você não tem isso.", "item_invalido": "Isso não serve de presente."}.get(String(r.motivo), "Não deu.")
		texto.text = String(Moradores.DADOS[id].nome) + ": " + texto.text if r.motivo in ["ja_presenteou_hoje", "limite_semanal"] else texto.text
	_menu_principal()

func fechar_menu() -> void:
	fechado.emit()
	queue_free()
