extends SceneTree
## Testes de estado com posição dirigida. O percurso mede a caminhada real.
const F=preload("res://scripts/sim/farm_sim.gd")
const R=F.Redes
const M=F.Mares
const MAXIMO=F.EstoqueTx.MAX_PILHA
var s:=F.new()
var recusas:=0

func _init():
	call_deferred("rodar")

func mirar(c:Vector2i):
	s.loc="fazenda"
	s.tool_idx=F.Defs.TOOLS.find("mao")
	s.pos=F._centro(c+Vector2i.DOWN)
	s.facing="cima"
	assert(s._pe_livre(s.pos) and s.alvo()==c)

func agir(c:Vector2i,tipo:String):
	mirar(c)
	var ctx:=s.contexto()
	assert(ctx.tipo=="redes_"+tipo and ctx.ok,str(ctx))
	var r:=s.usar()
	assert(r.ok and r.tipo==ctx.tipo,str(r))

func recusar(c:Vector2i):
	mirar(c)
	var antes:=s.para_dict().duplicate(true)
	assert(not s.usar().ok and s.para_dict()==antes)
	recusas+=1

func invalido(dados:Dictionary):
	var d:=s.para_dict().duplicate(true)
	var antes:=s.para_dict().duplicate(true)
	d.progresso.stats.merge(dados,true)
	assert(s.de_dict(d)!="" and s.para_dict()==antes,str(dados))
	recusas+=1

func reabrir():
	var copia:=F.new()
	var d:Dictionary=JSON.parse_string(JSON.stringify(s.para_dict(),"",true,true))
	var erro:=copia.de_dict(d)
	assert(erro=="",erro)
	assert(copia.gold==s.gold and copia.inv==s.inv and copia.prog.stats==s.prog.stats)
	assert(R.estado(copia)==R.estado(s) and R.lote(copia)==R.lote(s))
	s=copia

func rodar():
	# Um save legado sem obra não ganha materiais nem muda a posição.
	reabrir()
	assert(R.estado(s)=="terreno" and R.lote(s)=="vazio")
	invalido({R.PEIXE:1})
	invalido({R.OBRA:0})
	invalido({R.OBRA:2})
	invalido({"redes_lote_extra":1})
	s.day=27
	s.inv.madeira=4
	s.inv.pedra=0
	s.inv.bagre=3
	s.inv.carpa=1
	s.clima="chuva"
	s.clima_forcado="chuva"
	recusar(R.ALVO)
	s.inv.pedra=2
	mirar(R.ALVO)
	s.tool_idx=0
	assert(not s.usar().ok and R.estado(s)=="terreno")
	agir(R.ALVO,"construir")
	assert(s.inv.madeira==2 and s.inv.pedra==1 and R.estado(s)=="obra")
	assert(R.reacao(s,"bento")!="")
	recusar(R.ALVO)
	recusar(R.SECAGEM)
	reabrir()
	invalido({R.INICIO:27,R.PEIXE:1})
	invalido({R.MELHORIA:27})
	s.clima_forcado="chuva"
	s.dormir(false)
	assert(R.estado(s)=="aberta" and s.day==28 and s.clima=="chuva")
	recusar(R.ALVO)
	var ouro:=s.gold
	s.gold=F.MAX_OURO
	recusar(R.VENDA)
	s.gold=ouro
	agir(R.VENDA,"vender")
	assert(s.gold==ouro+18 and s.inv.bagre==2 and R.reacao(s,"teo")!="")
	agir(R.SECAGEM,"secar")
	assert(s.inv.bagre==1 and R.lote(s)=="secando")
	recusar(R.SECAGEM)
	reabrir()
	invalido({R.PEIXE:0})
	invalido({R.PEIXE:4})
	invalido({R.INICIO:29})
	invalido({R.ULTIMA:28,R.PRIMEIRA:28,R.TOTAL:1})
	s.clima_forcado="chuva"
	s.dormir(false)
	assert(s.day==29 and R.lote(s)=="pronto")
	reabrir()
	s.inv.adubo=MAXIMO
	recusar(R.BANCA)
	recusar(R.SECAGEM)
	s.inv.adubo=0
	s.gold=F.MAX_OURO-41
	recusar(R.SECAGEM)
	s.gold=ouro+18
	agir(R.SECAGEM,"entregar")
	assert(R.entregas(s)==1 and s.gold==ouro+60 and s.inv.adubo==1 and R.sobras(s)==0)
	assert(R.reacao(s,"lucia")!="")
	recusar(R.BANCA)
	agir(R.ALVO,"ampliar")
	assert(R.estado(s)=="ampliando" and s.inv.madeira==0 and s.inv.pedra==0)
	recusar(R.ALVO)
	agir(R.SECAGEM,"secar")
	assert(s.inv.bagre==0 and s.inv.carpa==1)
	reabrir()
	s.clima_forcado="chuva"
	s.dormir(false)
	assert(R.estado(s)=="ampliada" and R.lote(s)=="pronto")
	# A premiação pendente da MM47 tem prioridade sobre o peixe seco.
	var original:Dictionary=s.prog.stats.duplicate(true)
	s.prog.stats.merge({M.ABERTURA:26,M.PESCA:26,M.CALDO:28,M.DECISAO:29,M.ESCOLHA:1,F.Viveiro.ABERTURA:26})
	reabrir()
	mirar(R.BANCA)
	assert(s.contexto().tipo=="mares_premio" and R.lote(s)=="pronto")
	mirar(R.SECAGEM)
	assert(s.contexto().tipo=="redes_entregar")
	s.prog.stats=original
	agir(R.BANCA,"entregar")
	assert(R.entregas(s)==2 and s.gold==ouro+102 and s.inv.adubo==2 and R.sobras(s)==1)
	reabrir()
	invalido({R.TOTAL:3})
	invalido({R.SOBRAS:2})
	invalido({R.MELHORIA:28})
	invalido({R.INICIO:29,R.PEIXE:2})
	var racao:int=s.inv.racao
	s.inv.racao=MAXIMO
	recusar(R.COLETA)
	s.inv.racao=racao
	agir(R.COLETA,"coletar")
	assert(s.inv.racao==racao+1 and R.sobras(s)==0)
	recusar(R.COLETA)
	reabrir()
	assert(s.inv.racao==racao+1 and R.entregas(s)==2 and R.sobras(s)==0)
	assert(recusas>=25)
	# O balcão acompanha a saturação da carreira, não contorna o mercado.
	s=F.nova_carreira_configurada(F.Perfis.criar("vida_livre","classico",true))
	s.inv.madeira=2
	s.inv.pedra=1
	s.inv.carpa=2
	agir(R.ALVO,"construir")
	s.dormir(false)
	s.mercado.carpa=10
	ouro=s.gold
	var preco:=s.valor_item("carpa",1)
	assert(preco<s.preco_venda("carpa"))
	agir(R.VENDA,"vender")
	assert(s.gold==ouro+preco and s.mercado.carpa==11 and s.inv.carpa==1)
	reabrir()
	assert(s.mercado.carpa==11 and s.inv.carpa==1 and s.prog.stats.ouro_vendido==preco)
	print("REDES_ESTADO_MM48_OK recusas=",recusas)
	quit()
