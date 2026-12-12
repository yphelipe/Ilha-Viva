extends CanvasLayer
## Agenda comunitaria, somente consulta. Usa as mesmas fontes da simulacao.
const Mutirao = preload("res://scripts/sim/mutirao.gd")
const Estilo = preload("res://scripts/ui/estilo.gd")
signal fechado
var painel: NinePatchRect
const LARG: float = 328.0
const ALT: float = 232.0

func _linha(f: Font, y: float, t: String, cor: Color = Color(0.98,0.93,0.78)) -> Label:
	var l: Label = Estilo.rotulo(painel, f, Vector2(14,y), t, cor)
	l.size = Vector2(LARG-28,20)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l

func abrir(s: Object, f: Font) -> void:
	layer = 20
	Estilo.fundo(self, 0.45)
	var vp: Vector2 = get_viewport().get_visible_rect().size
	painel = Estilo.painel(self, ((vp - Vector2(LARG,ALT))*0.5).round(), Vector2(LARG,ALT))
	var destaque := Color(1,0.86,0.45)
	var a: Dictionary = s.agenda_povoado()
	_linha(f,9,"Quadro da praça",destaque).name = "titulo"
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
	Estilo.entrada(painel)

func fechar_menu() -> void:
	fechado.emit()
	queue_free()
