extends CanvasLayer
## Agenda comunitaria, somente consulta. Usa as mesmas fontes da simulacao.
const Mutirao = preload("res://scripts/sim/mutirao.gd")
const Cooperativa = preload("res://scripts/sim/cooperativa_vila.gd")
const Estilo = preload("res://scripts/ui/estilo.gd")
signal fechado
signal salvar_pedido
var painel: NinePatchRect
var sim: Object
var fonte: Font
var projeto: String = "horta"
var pendente: String = ""
var feedback: Label
const LARG: float = 328.0
const ALT: float = 232.0

func _linha(f: Font, y: float, t: String, cor: Color = Color(0.98,0.93,0.78)) -> Label:
	var l: Label = Estilo.rotulo(painel, f, Vector2(14,y), t, cor)
	l.size = Vector2(LARG-28,20)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l

func abrir(s: Object, f: Font) -> void:
	sim=s
	fonte=f
	layer = 20
	Estilo.fundo(self, 0.45)
	var vp: Vector2 = get_viewport().get_visible_rect().size
	painel = Estilo.painel(self, ((vp - Vector2(LARG,ALT))*0.5).round(), Vector2(LARG,ALT))
	_agenda(s,f)
	Estilo.entrada(painel)

func _agenda(s: Object,f: Font) -> void:
	var destaque := Color(1,0.86,0.45)
	var a: Dictionary = s.agenda_povoado()
	Estilo.rotulo(painel,f,Vector2(14,9),"Quadro da praça",destaque).name = "titulo"
	Estilo.botao(painel,f,Vector2(218,7),Vector2(96,18),"Cooperativa",_abrir_cooperativa,false).name = "abrir_cooperativa"
	_linha(f,27,"Pedido da semana",destaque)
	var p: Dictionary = a.pedido
	if p.is_empty():
		_linha(f,40,"Nenhum pedido ativo.")
		_linha(f,54,"Conheça os moradores. Novos pedidos chegam na semana.")
	else:
		_linha(f,40,"%s: %d × %s" % [p.nome_morador,int(p.qtd),p.nome_item]).name = "pedido"
		_linha(f,53,"Na mochila: %d/%d  |  Recompensa: %d moedas" % [int(p.tem),int(p.qtd),int(p.ouro)])
		_linha(f,66,"Prazo: hoje" if int(p.dias_restantes)==0 else "Prazo: %d dia(s) após hoje" % int(p.dias_restantes))
		_linha(f,79,String(p.destino))
	_linha(f,99,"Feiras e comércio",destaque)
	var pf: Dictionary = a.feira
	if not pf.is_empty():
		var quando: String = ("agora aberta" if a.feira_aberta else "hoje") if int(pf.dias)==0 else "em %d dia(s)" % int(pf.dias)
		_linha(f,112,"%s: %s" % [pf.feira.nome,quando]).name = "feira"
		_linha(f,125,"+%d%% em %s" % [int(pf.feira.bonus),pf.feira.premia])
	_linha(f,141,"Mercearia 8h-20h: " + ("aberta" if a.mercearia_aberta else "fechada"))
	_linha(f,153,"Oficina 7h-18h: " + ("aberta" if a.oficina_aberta else "fechada"))
	_linha(f,171,"Mutirão da mata",destaque)
	_linha(f,184,Mutirao.objetivo(s)).name = "objetivo_mutirao"
	_linha(f,210,"Cozinha na barraca a oeste · 8h–18h",destaque)
	Estilo.botao(painel,f,Vector2(LARG-60,ALT-22),Vector2(48,16),"Fechar",fechar_menu,false).name = "fechar"

func _limpar() -> void:
	for c in painel.get_children():
		painel.remove_child(c)
		c.queue_free()

func _abrir_cooperativa() -> void:
	pendente = ""
	_cooperativa()

func _escolher_projeto(id: String) -> void:
	projeto = id
	pendente = ""
	_cooperativa()

func _voltar_agenda() -> void:
	pendente = ""
	_limpar()
	_agenda(sim,fonte)

func _doar(slot: int, opcao: int) -> void:
	var chave := "d:%d:%d" % [slot,opcao]
	if pendente!=chave:
		pendente=chave
		_cooperativa("Entrega definitiva. Toque novamente para confirmar.")
		return
	pendente=""
	var ok := Cooperativa.doar(sim,projeto,slot,opcao)
	_cooperativa("Contribuição registrada." if ok else "Entrega indisponível. Confira os itens e o horário.")
	if ok:
		salvar_pedido.emit()

func _trocar() -> void:
	if pendente!="t":
		pendente="t"
		_cooperativa("Confirme a troca de recursos.")
		return
	pendente=""
	var ok := Cooperativa.trocar(sim,projeto)
	_cooperativa("Troca concluída. Disponível novamente em sete dias." if ok else "Não foi possível realizar a troca.")
	if ok:
		salvar_pedido.emit()

func falha_save() -> void:
	if feedback!=null and is_instance_valid(feedback):
		feedback.text="Falha ao salvar. Salve pelo menu; a sessão foi preservada."

func _cooperativa(msg: String = "") -> void:
	_limpar()
	var f: Font = fonte
	var destaque := Color(1,0.86,0.45)
	var verde := Color(0.73,0.94,0.84)
	Estilo.rotulo(painel,f,Vector2(14,9),"Cooperativa da vila",destaque)
	Estilo.botao(painel,f,Vector2(244,7),Vector2(70,18),"Voltar",_voltar_agenda,false).name="coop_voltar"
	var x := 14
	for id in Cooperativa.PROJETOS:
		var p: Dictionary = Cooperativa.PROJETOS[id]
		var nomes := {"horta":"Horta","reserva":"Alimentos","oficios":"Ofícios"}
		var bt: Button = Estilo.botao(painel,f,Vector2(x,29),Vector2(98,19),"%s %d/3" % [nomes[id],Cooperativa.total(sim.prog.stats,String(id))],_escolher_projeto.bind(String(id)),false)
		bt.name="coop_"+String(id)
		bt.disabled=id==projeto
		x+=101
	var p: Dictionary = Cooperativa.PROJETOS[projeto]
	for i in p.slots.size():
		var y: int = 53+int(i)*38
		var feita := Cooperativa.escolha(sim.prog.stats,projeto,i)
		Estilo.rotulo(painel,f,Vector2(14,y),"Entrega %d · escolha uma opção" % (i+1) if feita<0 else "Entrega %d · concluída" % (i+1),verde if feita>=0 else destaque)
		if feita>=0:
			var o: Dictionary = p.slots[i][feita]
			Estilo.rotulo(painel,f,Vector2(14,y+14),"%d × %s doados" % [int(o.qtd),Cooperativa.D.ITENS[o.item].nome])
		else:
			for j in p.slots[i].size():
				var o: Dictionary = p.slots[i][j]
				var token := "d:%d:%d" % [i,j]
				var texto := "%d× %s (%d)" % [int(o.qtd),Cooperativa.D.ITENS[o.item].nome,int(sim.inv.get(o.item,0))]
				if pendente==token:
					texto="Confirmar "+str(o.qtd)+"×"
				var b: Button = Estilo.botao(painel,f,Vector2(14+j*151,y+12),Vector2(147,21),texto,_doar.bind(i,j),false)
				b.name="coop_doar_%d_%d" % [i,j]
				b.disabled=Cooperativa.motivo_doar(sim,projeto,i,j)!=""
	var motivo := Cooperativa.motivo_trocar(sim,projeto)
	Estilo.rotulo(painel,f,Vector2(14,169),"Troca semanal: "+String(p.troca),destaque)
	feedback=_linha(f,181,msg if msg!="" else (motivo if motivo!="" else "Troca disponível. Sem prazo para as doações."),verde)
	var b: Button = Estilo.botao(painel,f,Vector2(14,204),Vector2(214,18),"Confirmar troca" if pendente=="t" else "Trocar recursos",_trocar,false)
	b.name="coop_trocar"
	b.disabled=motivo!=""
	Estilo.botao(painel,f,Vector2(244,204),Vector2(70,18),"Fechar",fechar_menu,false).name="fechar"

func fechar_menu() -> void:
	fechado.emit()
	queue_free()
