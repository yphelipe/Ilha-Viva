extends SceneTree
## Limites isolados. As carreiras sem injeção passam por carreira_m10 e lar_m12.
const F=preload("res://scripts/sim/farm_sim.gd")
const O=preload("res://scripts/sim/obras_prop.gd")
const SLOT="user://obra_m13.json"
var n:=0
var erros:=0

func verificar(ok:bool,descricao:String):
	n+=1
	if not ok:
		erros+=1
		push_error(descricao)

func abrir():
	var r=F.new()
	var erro=r.carregar(SLOT)
	verificar(erro=="","recarga "+erro)
	return r

func oficina(s):
	s.loc="oficina"
	s.minute=610
	s.pos=F._centro(Vector2i(12,5))
	s.facing="cima"

func reserva(s,ativa:bool):
	verificar(s.lay.ativo("v21_reserva_lenha")==ativa and s.lay.bloqueada(Vector2i(62,17))==ativa,"toras e colisão "+str(ativa))

func reformas(modo:String):
	var s=F.nova_carreira_configurada(F.Perfis.criar(modo,"classico",true))
	oficina(s)
	verificar(not s.previa_reforma("ampliacao").ok,"sem verba")
	s.gold=3000
	s.vagas_galinheiro=6
	reserva(s,true)
	var p=s.previa_reforma("ampliacao","oficina")
	var antes=s.para_dict().duplicate(true)
	verificar(p.ok and p.preco==600 and p.etapa==6,"vagas e preço")
	verificar(not s.pagar_reforma(p,"oficina",func():return false).ok and s.para_dict()==antes,"falha na gravação")
	verificar(s.pagar_reforma(p,"oficina",s.salvar.bind(SLOT)).ok,"pagar")
	verificar(not s.pagar_reforma(p,"oficina",Callable()).ok and s.gold==2400,"duplo")
	reserva(s,false)
	s=abrir()
	reserva(s,false)
	verificar(s.entregas.ampliacao==1 and not s.previa_reforma("ampliacao").ok,"reserva máxima")
	s.dormir(false)
	reserva(s,true)
	verificar(s.vagas_galinheiro==8 and s.salvar(SLOT),"ampliação")
	s=abrir()
	verificar(s.vagas_galinheiro==8 and not s.previa_reforma("ampliacao").ok,"limite")
	oficina(s)
	s.tool_idx=F.Defs.TOOLS.find("enxada")
	var energia=s.custo_energia("lavrar")
	for k in ["roca","irrigacao","regador","machado","picareta","foice","enxada"]:
		p=s.previa_reforma("mel_"+k,"oficina")
		verificar(not p.is_empty() and p.ganho!="" and p.preco>0 and p.chegada>s.day,k)
	antes=s.para_dict().duplicate(true)
	verificar(not s.pagar_reforma(p,"oficina",func():return false).ok and s.para_dict()==antes,"falha de gravação da ferramenta")
	var caixa=s.gold
	verificar(p.ok and s.pagar_reforma(p,"oficina",s.salvar.bind(SLOT)).ok,"enxada "+str(p))
	s=abrir()
	verificar(s.gold==caixa-p.preco and s.custo_energia("lavrar")==energia and not s.pagar_reforma(p,"oficina",Callable()).ok,"empréstimo")
	s.dormir(false)
	oficina(s)
	verificar(s.comprar_servico("retirar_enxada","oficina").ok and not s.comprar_servico("retirar_enxada","oficina").ok,"retirada única")
	var nova=s.custo_energia("lavrar")
	verificar(nova<energia and p.ganho.contains("%d → %d"%[energia,nova]),"efeito real")
	print("M14_OFICINA ",modo," custo=",p.preco," energia=",energia,"→",nova)

func lote(modo:String,id:String,x:int):
	var s=F.nova_carreira_configurada(F.Perfis.criar(modo,"classico",true))
	s.loc="fazenda"
	s.day=10
	s.minute=610
	s.pos=F._centro(Vector2i(x,33))
	s.facing="cima"
	s.inv.madeira=30
	s.inv.pedra=20
	s.gold=3000
	s.vagas_galinheiro=6
	var lt=s.lay.gatilho(s.alvo()).lote
	var a=O.acesso(s,id,lt)
	verificar(a.livres>0 and a.livres==a.portas.size() and a.area.has_area(),"saída "+lt)
	var antes=s.para_dict().duplicate(true)
	verificar(O.encomendar(s,id,lt,func():return false).motivo=="falha_save" and s.para_dict()==antes,"reversão de materiais "+lt)
	verificar(O.encomendar(s,id,lt,s.salvar.bind(SLOT)).ok,"pedido "+lt)
	s=abrir()
	var p=O.projeto(id)
	verificar(not O.encomendar(s,id,lt).ok and s.gold==3000-p.custo.ouro and s.inv.madeira==30-p.custo.madeira and s.inv.pedra==20-p.custo.pedra,"débito único")
	for i in int(p.prazo):
		verificar(O.em_andamento(s.obras,id,lt),"obra antecipada")
		s.dormir(false)
	verificar(s.salvar(SLOT),"entrega")
	s=abrir()
	var volta=s.lay.portal_sala(id).retorno
	verificar(O.pronta(s.obras,id,lt) and volta+Vector2i.UP in a.portas and not s.lay.bloqueada(volta),"porta real "+lt)
	s.pos=F._centro(volta)
	for i in 180:
		s.mover(Vector2.UP,0.02)
		if s.loc==id:break
	verificar(s.loc==id,"entrada "+lt)
	for i in 180:
		s.mover(Vector2.DOWN,0.02)
		if s.loc=="fazenda":break
	verificar(s.loc=="fazenda" and s.celula()==volta,"retorno "+lt)
	s.loc=id
	s.facing="cima"
	if id=="celeiro":
		s.pos=F._centro(Vector2i(2,7))
		s.inv.racao=70
		verificar(O.silo_abastecer(s).ok and not O.silo_abastecer(s).ok and s.salvar(SLOT),"silo")
		s=abrir()
		verificar(s.silo==O.silo_cap() and s.inv.racao==70-s.silo,"capacidade silo")
	else:
		s.pos=F._centro(Vector2i(3,8))
		s.inv.semente_tomate=7
		for i in 6:verificar(O.est_plantar(s,"tomate").ok,"vaso")
		verificar(not O.est_plantar(s,"tomate").ok and s.inv.semente_tomate==1 and s.salvar(SLOT),"limite")
		s=abrir()
		for i in 6:s.dormir(false)
		s.loc=id
		s.pos=F._centro(Vector2i(3,8))
		s.facing="cima"
		verificar(O.est_colher(s).ok and not O.est_colher(s).ok and O.est_plantar(s,"tomate").ok,"colheita única e replantio")
	print("M13_LOTE ",modo," ",id," ",lt," ",a.area," ",a.portas," → ",volta)

func _initialize():
	for modo in ["historia","vida_livre"]:
		reformas(modo)
		for id in ["estufa","celeiro"]:
			for x in [6,16,32]:lote(modo,id,x)
	print("M13_FIM casos=",n," falhas=",erros)
	quit(1 if erros else 0)
