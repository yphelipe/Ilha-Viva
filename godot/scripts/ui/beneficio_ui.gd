extends CanvasLayer
## MM17-H1 | Casa de Beneficiamento (a cabana reformada): maquina generica de entrada -> tempo -> saida com capacidade. Receitas em data/projetos_propriedade.json.
const Defs = preload("res://scripts/sim/defs.gd")
const Estilo = preload("res://scripts/ui/estilo.gd")
const ObrasProp = preload("res://scripts/sim/obras_prop.gd")
const ItensUi = preload("res://scripts/ui/itens_ui.gd")
signal fechado
signal salvar_pedido
var sim: Object
var fonte: Font
var status: Label
var painel: NinePatchRect
var lista: Control
var lotes := 1
var seletor: Button
var botoes: Dictionary = {}
var rascunho: Dictionary = {}
var confirmacao: Dictionary = {}
var fila_pagina: int = 0
const LARG: float = 360.0
const PASSO: float = 34.0       # linha com icone 32 em 1:1
const MOTIVOS := {"maquina_cheia": "Todas as bancadas estão em uso.", "faltam_ingredientes": "Faltam ingredientes.", "casa_fechada": "A casa ainda não foi reformada.", "longe_da_maquina": "Aproxime-se da porta ou bancada."}

func abrir(s: Object, f: Font) -> void:
	sim = s
	fonte = f
	layer = 20
	Estilo.fundo(self, 0.5)
	var rec: Dictionary = ObrasProp.receitas()
	var alt: float = 96.0 + PASSO * rec.size()
	var vp: Vector2 = get_viewport().get_visible_rect().size
	painel = Estilo.painel(self, ((vp - Vector2(LARG, alt)) * 0.5).round(), Vector2(LARG, alt))
	Estilo.rotulo(painel, fonte, Vector2(14, 10), "Casa de Beneficiamento")
	seletor = Estilo.botao(painel, fonte, Vector2(LARG - 118, 6), Vector2(106, 18), "Lotes: 1", _alternar, false)
	seletor.name = "bancadas_lotes"
	lista = Control.new()
	lista.position = Vector2(0, 30)
	painel.add_child(lista)
	status = Estilo.rotulo(painel, fonte, Vector2(14, alt - 22), "")
	status.size = Vector2(LARG - 90, 16)
	Estilo.botao(painel, fonte, Vector2(LARG - 62, alt - 24), Vector2(50, 18), "Fechar", fechar_menu, false).name = "fechar"
	_monta()

func _alternar() -> void:
	lotes = 1 + lotes % ObrasProp.capacidade_beneficio()
	seletor.text = "Lotes: %d" % lotes
	status.text = ""
	_monta()

func _limpa_lista() -> void:
	for c in lista.get_children():
		lista.remove_child(c)
		c.queue_free()
	botoes.clear()

func _monta() -> void:
	_limpa_lista()
	rascunho.clear()
	confirmacao.clear()
	var livres: int = ObrasProp.capacidade_beneficio() - sim.beneficio.size()
	seletor.disabled = livres < 2
	lotes = clampi(lotes, 1, maxi(1,livres))
	seletor.text = "%d lote(s) | %d livres" % [lotes,livres] if livres else "Sem vagas"
	var y: float = 0.0
	var rec: Dictionary = ObrasProp.receitas()
	if status.text=="":
		status.text = "Vola · Após 4 farinhas ou fubás, use 5 insumos por 2 lotes."
	for rid in rec.keys():
		var r: Dictionary = rec[rid]
		var ing: Array = []
		for k in r.ing.keys():
			var precisa := ObrasProp.insumo(sim,String(rid),String(k),lotes)
			var falta := maxi(0, precisa - int(sim.inv.get(k,0)))
			var texto := "%s ×%d" % [Defs.ITENS[k].nome,precisa]
			ing.append(texto + (" · faltam %d" % falta if falta > 1 else (" · falta 1" if falta else " disponível")))
		var ic: Texture2D = ItensUi.icone(String(rid))
		if ic != null:                                  # icone PixelLab em 1:1, centrado numa celula 32x32 (nunca escalado)
			var tr: TextureRect = TextureRect.new()
			tr.texture = ic
			tr.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
			tr.size = Vector2(32, 32)
			tr.position = Vector2(12, y)
			lista.add_child(tr)
		var titulo := "%s x%d" % [String(r.rotulo), int(r.qtd) * lotes]
		var motivo := ObrasProp.ben_motivo(sim,String(rid),lotes)
		if motivo.is_empty():
			var saldo: int = sim.valor_item(rid,int(r.qtd)*lotes)
			for k in r.ing:
				saldo -= sim.valor_na_mochila(k,ObrasProp.insumo(sim,String(rid),String(k),lotes))
			titulo += " · Dif. hoje: %+d" % saldo
		Estilo.rotulo(lista, fonte, Vector2(50, y + 4), titulo)
		Estilo.rotulo(lista, fonte, Vector2(50, y + 14), ", ".join(ing) + (" | Dia %d" % (sim.day + int(r.dias)) if motivo.is_empty() else " | %d dia(s)" % int(r.dias)), Color(0.8, 0.74, 0.6))
		var b: Button = Estilo.botao(lista, fonte, Vector2(LARG - 78, y + 7), Vector2(66, 18), "Processar", func() -> void: _iniciar(String(rid)), false)
		b.name = "proc_" + String(rid)
		b.disabled = not motivo.is_empty()
		botoes[String(rid)] = b
		y += PASSO
	Estilo.rotulo(lista, fonte, Vector2(14, y + 6), "Bancadas %d/%d · %d produtos prontos" % [sim.beneficio.size(), ObrasProp.capacidade_beneficio(), ObrasProp.ben_prontos(sim)])
	Estilo.botao(lista,fonte,Vector2(120,y+20),Vector2(112,16),"Gerenciar",_gerenciar,false).name="bancadas_gerenciar"
	Estilo.botao(lista,fonte,Vector2(238,y+20),Vector2(110,16),"Lote misto",_abrir_misto,false).name="bancadas_misto"
	if ObrasProp.ben_prontos(sim) > 0:
		var rb: Button = Estilo.botao(lista, fonte, Vector2(14, y + 20), Vector2(96, 16), "Recolher", _recolher, false)
		rb.name = "recolher"

func _iniciar(rid: String) -> void:
	var r: Dictionary = ObrasProp.ben_iniciar(sim, rid, lotes)
	status.text = "Na bancada: %d un. para o dia %d." % [r.qtd, r.pronto] if r.ok else String(MOTIVOS.get(String(r.motivo), "Não deu."))
	# O botão ainda trata a soltura do dedo nesta pilha.
	_monta.call_deferred()
	if r.ok:
		salvar_pedido.emit()

func _recolher() -> void:
	var r: Dictionary = ObrasProp.ben_recolher(sim)
	if r.ok:
		var t: Array = []
		for k in r.itens.keys():
			t.append("%d %s" % [int(r.itens[k]), String(Defs.ITENS[k].nome).to_lower()])
		status.text = "Recolhido: " + ", ".join(t)
	else:
		status.text = "Libere espaço ou recolha uma bancada." if r.motivo == "limite_quantidade" else "Nada pronto."
	# O botão ainda trata a soltura do dedo nesta pilha.
	_monta.call_deferred()
	if r.ok:
		salvar_pedido.emit()

## Consultas de fila e rascunho não reservam itens nem avançam tempo.
func _rotulo_curto(pos: Vector2, texto: String, largura: int, cor: Color = Color(0.98,0.93,0.78)) -> Label:
	var l: Label = Estilo.rotulo(lista,fonte,pos,texto,cor)
	l.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	l.size.x=largura
	return l

func _gerenciar() -> void:
	_limpa_lista()
	seletor.disabled=true
	seletor.text="Bancadas"
	Estilo.rotulo(lista,fonte,Vector2(14,0),"Fila · %d/%d ocupadas" % [sim.beneficio.size(),ObrasProp.capacidade_beneficio()],Color(1,0.86,0.45))
	var snap: Array = sim.beneficio.duplicate(true)
	var pagina: Dictionary = ItensUi.recorte_pagina(snap,fila_pagina,3)
	fila_pagina=int(pagina.pagina)
	var y: int=19
	for n in range(pagina.ids.size()):
		var i: int=fila_pagina*3+n
		var e: Dictionary=pagina.ids[n]
		var pronto: bool=int(e.pronto)<=sim.day
		_rotulo_curto(Vector2(14,y),"%d. %s x%d" % [i+1,Defs.ITENS[e.r].nome,ObrasProp.ben_saida(e)],230)
		_rotulo_curto(Vector2(14,y+12),"Pronto para recolher" if pronto else "Disponível dia %d" % int(e.pronto),230,Color(0.73,0.94,0.84) if pronto else Color(0.8,0.74,0.6))
		var b: Button=Estilo.botao(lista,fonte,Vector2(258,y+3),Vector2(90,19),"Recolher",_recolher_slot.bind(i,snap),false)
		b.name="bancada_recolher_"+str(i)
		b.disabled=not pronto
		y+=30
	if snap.is_empty():
		Estilo.rotulo(lista,fonte,Vector2(14,30),"Nenhum lote em andamento.")
	var ant: Button=Estilo.botao(lista,fonte,Vector2(14,118),Vector2(40,18),"<",_mudar_fila.bind(-1),false)
	ant.name="fila_anterior"
	ant.disabled=fila_pagina==0
	Estilo.rotulo(lista,fonte,Vector2(63,122),"%d/%d" % [fila_pagina+1,pagina.total])
	var prox: Button=Estilo.botao(lista,fonte,Vector2(98,118),Vector2(40,18),">",_mudar_fila.bind(1),false)
	prox.name="fila_seguinte"
	prox.disabled=fila_pagina+1>=int(pagina.total)
	Estilo.botao(lista,fonte,Vector2(14,143),Vector2(140,20),"Voltar à produção",_monta,false).name="fila_voltar"
	Estilo.botao(lista,fonte,Vector2(204,143),Vector2(144,20),"Planejar lote misto",_abrir_misto,false).name="fila_misto"

func _mudar_fila(delta: int) -> void:
	fila_pagina+=delta
	_gerenciar()

func _recolher_slot(i: int, snapshot: Array) -> void:
	if sim.beneficio!=snapshot:
		status.text="Fila mudou. Confira a bancada."
		_gerenciar()
		return
	var r: Dictionary=ObrasProp.ben_recolher_selecao(sim,[i])
	status.text="Bancada recolhida." if r.ok else ("Libere espaço para esta saída." if r.motivo=="limite_quantidade" else "Bancada indisponível.")
	_gerenciar()
	if r.ok:
		salvar_pedido.emit()

func _abrir_misto() -> void:
	rascunho.clear()
	confirmacao.clear()
	status.text=""
	_misto()

func _alterar_misto(id: String,delta: int) -> void:
	var total: int=0
	for k in rascunho:
		total+=int(rascunho[k])
	if delta>0 and total>=ObrasProp.capacidade_beneficio()-sim.beneficio.size():
		return
	var n: int=maxi(0,int(rascunho.get(id,0))+delta)
	if n==0:
		rascunho.erase(id)
	else:
		rascunho[id]=n
	status.text=""
	_misto()

func _misto() -> void:
	_limpa_lista()
	seletor.disabled=true
	var livres: int=ObrasProp.capacidade_beneficio()-sim.beneficio.size()
	seletor.text="%d livres" % livres
	var total: int=0
	for id in rascunho:
		total+=int(rascunho[id])
	Estilo.rotulo(lista,fonte,Vector2(14,0),"Lote misto · %d/%d selecionadas" % [total,livres],Color(1,0.86,0.45))
	var y: int=19
	for id in ObrasProp.receitas():
		var r: Dictionary=ObrasProp.receitas()[id]
		var n: int=int(rascunho.get(id,0))
		var ing: Array=[]
		for k in r.ing:
			ing.append("%dx %s" % [ObrasProp.insumo(sim,String(id),String(k),maxi(1,n)),Defs.ITENS[k].nome])
		_rotulo_curto(Vector2(14,y),String(r.rotulo),210)
		_rotulo_curto(Vector2(14,y+10),", ".join(ing)+" · %d dia(s)" % int(r.dias),210,Color(0.8,0.74,0.6))
		var menos: Button=Estilo.botao(lista,fonte,Vector2(236,y),Vector2(34,20),"-",_alterar_misto.bind(String(id),-1),false)
		menos.name="misto_menos_"+String(id)
		menos.disabled=n==0
		Estilo.rotulo(lista,fonte,Vector2(282,y+5),str(n))
		var mais: Button=Estilo.botao(lista,fonte,Vector2(314,y),Vector2(34,20),"+",_alterar_misto.bind(String(id),1),false)
		mais.name="misto_mais_"+String(id)
		mais.disabled=total>=livres
		y+=23
	confirmacao=ObrasProp.ben_plano_misto(sim,rascunho)
	var resumo: String="Escolha o que produzir em cada vaga."
	if not rascunho.is_empty():
		var partes: Array=[]
		for k in confirmacao.get("reserva",{}):
			partes.append("%dx %s" % [confirmacao.reserva[k],Defs.ITENS[k].nome])
		resumo="Consome: "+", ".join(partes)
		if partes.is_empty():
			resumo=String(MOTIVOS.get(confirmacao.motivo,"Plano indisponível."))
	_rotulo_curto(Vector2(14,115),resumo,334,Color(1,0.86,0.45))
	if confirmacao.ok:
		_rotulo_curto(Vector2(14,127),"Última saída no dia %d. Confirme a reserva." % int(confirmacao.pronto),334)
	elif not confirmacao.get("faltam",{}).is_empty():
		var falta: Array=[]
		for k in confirmacao.faltam:
			falta.append("%dx %s" % [confirmacao.faltam[k],Defs.ITENS[k].nome])
		_rotulo_curto(Vector2(14,127),"Faltam: "+", ".join(falta),334,Color(1,0.65,0.55))
	Estilo.botao(lista,fonte,Vector2(14,143),Vector2(118,20),"Voltar",_monta,false).name="misto_voltar"
	var b: Button=Estilo.botao(lista,fonte,Vector2(204,143),Vector2(144,20),"Confirmar lotes",_confirmar_misto,false)
	b.name="misto_confirmar"
	b.disabled=not confirmacao.ok

func _confirmar_misto() -> void:
	var p: Dictionary=ObrasProp.ben_plano_misto(sim,rascunho)
	if not p.ok or p!=confirmacao:
		status.text="Plano mudou. Confira os débitos."
		_misto()
		return
	var r: Dictionary=ObrasProp.ben_iniciar_misto(sim,rascunho)
	status.text="Lotes reservados." if r.ok else "Não foi possível reservar."
	if r.ok:
		rascunho.clear()
		confirmacao.clear()
		_gerenciar()
		salvar_pedido.emit()
	else:
		_misto()

func fechar_menu() -> void:
	fechado.emit()
	queue_free()
