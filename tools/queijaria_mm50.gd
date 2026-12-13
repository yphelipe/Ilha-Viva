extends SceneTree
## Alvos reais com posicionamento dirigido. Não substitui o teste de toque.
const F=preload("res://scripts/sim/farm_sim.gd")
const Q=F.Queijaria
var s:=F.new()
var recusas:=0
var recargas:=0
var acoes:=0

func _init():
	call_deferred("rodar")

func mirar(c:Vector2i):
	s.loc="fazenda"
	s.tool_idx=F.Defs.TOOLS.find("mao")
	s.pos=F._centro(c+Vector2i.DOWN)
	s.facing="cima"
	assert(s._pe_livre(s.pos) and s.alvo()==c,str(c))

func agir(c:Vector2i,tipo:String)->Dictionary:
	mirar(c)
	var ctx:=s.contexto()
	assert(ctx.ok and ctx.tipo=="queijaria_"+tipo,str(ctx))
	var r:=s.usar()
	assert(r.ok and r.tipo==ctx.tipo and r.msg!="",str(r))
	acoes+=1
	var salvo:=s.para_dict().duplicate(true)
	assert(not Q.usar(s,ctx).ok and s.para_dict()==salvo)
	recusas+=1
	return r

func recusar(c:Vector2i):
	mirar(c)
	var salvo:=s.para_dict().duplicate(true)
	assert(not s.usar().ok and s.para_dict()==salvo,str(s.contexto()))
	recusas+=1

func reabrir():
	var arq:="user://queijaria_%d.json"%OS.get_process_id()
	assert(s.salvar(arq))
	var nova:=F.new()
	var erro:=nova.carregar(arq)
	assert(erro=="",erro)
	assert(nova.inv==s.inv and nova.prog.stats==s.prog.stats and nova.gold==s.gold)
	assert(nova.mercado==s.mercado and Q.estado(nova)==Q.estado(s))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(arq))
	s=nova
	recargas+=1

func invalido(parcial:Dictionary):
	var antes:=s.para_dict().duplicate(true)
	var d:=antes.duplicate(true)
	d.progresso.stats.merge(parcial,true)
	assert(s.de_dict(d)!="" and s.para_dict()==antes,str(parcial))
	recusas+=1

func rodar():
	reabrir()
	s=F.nova_carreira_configurada(F.Perfis.criar("vida_livre","classico",true))
	s.day=83
	s.minute=650
	s.clima="chuva"
	for c in [Q.PRENSA,Q.LOJA,Q.RANCHO]:
		recusar(c)
		assert(s.lay.gatilho(c).is_empty())
		mirar(c+Vector2i.LEFT)
		assert(s.contexto().tipo=="ler",str(s.contexto()))
		mirar(c)
		s.tool_idx=0
		assert(not s.contexto().tipo.begins_with("queijaria_"))
	invalido({Q.INICIO:82})
	invalido({"queijaria_falsa":1})
	invalido({Q.OBRA:84})
	s.inv.queijo_fresco=2
	s.inv.madeira=2
	s.inv.pedra=0
	recusar(Q.PRENSA)
	s.inv.pedra=1
	agir(Q.PRENSA,"instalar")
	assert(s.inv.madeira==0 and s.inv.pedra==0 and s.inv.queijo_fresco==2)
	reabrir()
	mirar(Q.PRENSA)
	var ordem_antiga:=s.contexto()
	agir(Q.PRENSA,"prensar")
	assert(s.inv.queijo_fresco==1 and Q.estado(s)=="curando")
	recusar(Q.PRENSA)
	invalido({Q.CESTA:83})
	invalido({Q.INICIO:82})
	invalido({Q.TOTAL:1})
	s.dormir(false)
	recusar(Q.PRENSA)
	reabrir()
	s.dormir(false)
	assert(s.estacao()==3 and Q.estado(s)=="pronto")
	recusar(Q.LOJA)
	agir(Q.PRENSA,"retirar")
	recusar(Q.PRENSA)
	reabrir()
	invalido({Q.CESTA:84})
	var ouro:=s.gold
	var racao:int=s.inv.racao
	s.inv.racao=F.EstoqueTx.MAX_PILHA-7
	recusar(Q.RANCHO)
	s.inv.racao=racao
	s.gold=F.MAX_OURO-1
	recusar(Q.LOJA)
	recusar(Q.RANCHO)
	s.gold=ouro
	var preco:=s.valor_item(Q.QUEIJO,1)+12
	assert(agir(Q.RANCHO,"rancho").ouro==preco)
	assert(s.gold==ouro+preco and s.inv.racao==racao+8 and s.mercado.queijo_fresco==1)
	recusar(Q.LOJA)
	recusar(Q.RANCHO)
	mirar(Q.PRENSA)
	var intacto:=s.para_dict().duplicate(true)
	assert(not Q.usar(s,ordem_antiga).ok and s.para_dict()==intacto)
	recusas+=1
	invalido({Q.TOTAL:2})
	invalido({Q.DESTINO:3})
	invalido({Q.INICIO:84})
	reabrir()
	agir(Q.PRENSA,"prensar")
	s.dormir(false)
	s.dormir(false)
	s.dormir(false)
	agir(Q.PRENSA,"retirar")
	s.dormir(false)
	reabrir()
	mirar(Q.LOJA)
	var velha:=s.contexto()
	s.mercado.queijo_fresco=20
	assert(not Q.usar(s,velha).ok and Q.estado(s)=="cesta")
	recusas+=1
	var venda:=s.valor_item(Q.QUEIJO,1)+44
	assert(agir(Q.LOJA,"vender").ouro==venda)
	recusar(Q.RANCHO)
	recusar(Q.LOJA)
	recusar(Q.PRENSA)
	assert(s.prog.stats[Q.TOTAL]==2 and s.prog.stats[Q.DESTINO]==1)
	assert(s.prog.stats.receita_processado==venda+preco and s.prog.stats.ouro_vendido==venda+preco)
	assert(s.gold==ouro+preco+venda and s.inv.racao==racao+8 and s.inv.queijo_fresco==0)
	reabrir()
	print("QUEIJARIA_MM50_OK acoes=",acoes," recusas=",recusas," recargas=",recargas)
	quit()
