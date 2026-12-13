extends SceneTree
## Posições dirigidas para transações e saves. A rota de rua mede o percurso.
const F=preload("res://scripts/sim/farm_sim.gd")
const R=F.Frutos
const MAXIMO=F.EstoqueTx.MAX_PILHA
const ARVORE:=Vector2i(23,4)
const COZINHA:=Vector2i(54,18)
var s:=F.new()
var recusas:=0
var recargas:=0
var migrados:=0

func _init():
	call_deferred("rodar")

func mirar(c:Vector2i):
	s.loc="fazenda"
	s.tool_idx=F.Defs.TOOLS.find("mao")
	s.pos=F._centro(c+Vector2i.DOWN)
	s.facing="cima"
	assert(s._pe_livre(s.pos) and s.alvo()==c,str([s.pos,c]))

func agir(c:Vector2i,tipo:String) -> Dictionary:
	mirar(c)
	var ctx:=s.contexto()
	assert(ctx.tipo==tipo and ctx.ok,str(ctx))
	var r:=s.usar()
	assert(r.ok and r.tipo==ctx.tipo,str(r))
	# O mesmo orçamento de um gesto anterior nunca se liquida outra vez.
	if tipo.begins_with("frutos_"):
		var antes:=s.para_dict().duplicate(true)
		assert(not R.usar(s,ctx).ok and s.para_dict()==antes)
		recusas+=1
	return r

func recusar(c:Vector2i):
	mirar(c)
	var antes:=s.para_dict().duplicate(true)
	assert(not s.usar().ok and s.para_dict()==antes,str([c,s.contexto()]))
	recusas+=1

func invalido(dados:Dictionary):
	var antes:=s.para_dict().duplicate(true)
	var d:=antes.duplicate(true)
	d.progresso.stats.merge(dados,true)
	assert(s.de_dict(d)!="" and s.para_dict()==antes,str(dados))
	recusas+=1

func reabrir():
	var arquivo:="user://mm49_frutos_%d.json"%OS.get_process_id()
	assert(s.salvar(arquivo))
	var copia:=F.new()
	var erro:=copia.carregar(arquivo)
	assert(erro=="",erro)
	assert(copia.gold==s.gold and copia.inv==s.inv and copia.prog.stats==s.prog.stats)
	assert(copia.mercado==s.mercado and copia.pos==s.pos)
	assert(R.estado(copia)==R.estado(s) and R.estoque(copia)==R.estoque(s))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(arquivo))
	s=copia
	recargas+=1

func migracao():
	# Antes da bancada, um slot podia ocupar as duas metades e suas bordas.
	var modelo:=s.para_dict()
	for c in [R.TRIAGEM,R.CESTA]:
		assert(s.lay.objeto_em(c)=="triagem_pomar" and s.lay.bloqueada(c))
		for deslocamento in [Vector2.ZERO,Vector2(-10,0),Vector2(10,0),Vector2(0,5)]:
			var pe:Vector2=F._centro(c)+deslocamento
			assert(not s._pe_livre(pe))
			var legado:=modelo.duplicate(true)
			legado.pos=[pe.x,pe.y]
			assert(s.de_dict(legado)=="")
			assert(s._pe_livre(s.pos) and s.celula() in [R.TRIAGEM+Vector2i.DOWN,R.CESTA+Vector2i.DOWN])
			assert(s.inv==modelo.inv and s.prog.stats==modelo.progresso.stats and R.estado(s)=="vazio")
			migrados+=1
			reabrir()
		mirar(c)
		reabrir()
	assert(migrados==8)

func dia_de_feira():
	s=F.new()
	s.day=42
	s.minute=710
	assert(s.feira_aberta())
	mirar(COZINHA)
	assert(s.contexto().tipo=="ler")
	mirar(R.BANCA)
	assert(s.contexto().tipo=="frutos_info")
	assert(s.feira_feitas.is_empty())
	s.day=43
	mirar(COZINHA)
	assert(s.contexto().tipo=="mesa_praca")
	mirar(R.TRIAGEM)
	s.facing="baixo"
	assert(not s.contexto().tipo.begins_with("frutos_"))
	mirar(R.CESTA)
	s.tool_idx=0
	assert(not s.contexto().tipo.begins_with("frutos_"))

func rodar():
	migracao()
	dia_de_feira()
	s=F.nova_carreira_configurada(F.Perfis.criar("vida_livre","classico",true))
	s.day=84
	s.minute=620
	s.clima="chuva"
	invalido({R.FASE:R.Etapa.MESA})
	invalido({R.FIM:84})
	invalido({R.MODO:2})
	invalido({"frutos_falso":1})
	recusar(R.TRIAGEM)
	recusar(R.BANCA)
	recusar(R.CESTA)
	s.inv.laranja=MAXIMO-1
	recusar(ARVORE)
	assert(s.fruta_disponivel("pomar0"))
	s.inv.laranja=0
	agir(ARVORE,"colher_fruta")
	assert(s.inv.laranja==2 and not s.fruta_disponivel("pomar0"))
	reabrir()
	var ouro:=s.gold
	agir(R.TRIAGEM,"frutos_triar")
	assert(s.inv.laranja==0 and R.estado(s)=="mesa" and R.reacao(s,"bento")!="")
	recusar(R.TRIAGEM)
	recusar(R.PEDIDO)
	invalido({R.INICIO:85})
	invalido({R.INICIO:0})
	invalido({R.FASE:5})
	invalido({R.FASE:1.5})
	invalido({R.FIM:84,R.MODO:1})
	reabrir()
	agir(R.CESTA,"frutos_levar")
	assert(R.estado(s)=="cesta" and R.estoque(s)==0)
	recusar(R.CESTA)
	recusar(R.PEDIDO)
	s.dormir(false)
	assert(s.day==85 and s.estacao()==3 and R.estado(s)=="cesta")
	reabrir()
	agir(R.BANCA,"frutos_expor")
	assert(R.estado(s)=="exposto" and R.estoque(s)==2)
	reabrir()
	var racao:int=s.inv.racao
	s.inv.racao=MAXIMO-1
	recusar(R.PEDIDO)
	assert(R.estoque(s)==2 and s.gold==ouro)
	s.inv.racao=racao
	s.gold=F.MAX_OURO-63
	recusar(R.PEDIDO)
	s.gold=ouro
	assert(agir(R.PEDIDO,"frutos_entregar").ouro==64)
	assert(s.gold==ouro+64 and s.inv.racao==racao+2 and s.mercado.laranja==2)
	assert(R.estado(s)=="vendido" and R.estoque(s)==0 and R.encomenda(s))
	assert(R.reacao(s,"lucia").contains("geleia"))
	# No balcão real, o marco da primeira colheita conserva a prioridade.
	s.loc="mercearia"
	s.minute=620
	s.pos=F._centro(Vector2i(4,8))
	assert(s.contexto().tipo=="conversar" and s.contexto().morador=="lucia")
	var primeira:=s.conversar_com("lucia")
	assert(primeira.pontos>0 and not primeira.get("frutos",false))
	var retorno:=s.conversar_com("lucia")
	assert(retorno.pontos==0 and retorno.get("frutos",false) and retorno.texto.contains("geleia"))
	assert(s.gold==ouro+64 and s.inv.racao==racao+2)
	recusar(R.BANCA)
	recusar(R.PEDIDO)
	s.inv.laranja=2
	recusar(R.TRIAGEM)
	invalido({R.FIM:86})
	invalido({R.MODO:3})
	reabrir()
	recusar(R.PEDIDO)
	s.dormir(false)
	assert(s.gold==ouro+64 and R.estado(s)=="vazio" and R.reacao(s,"lucia").contains("ontem"))
	reabrir()
	agir(R.TRIAGEM,"frutos_triar")
	agir(R.CESTA,"frutos_levar")
	agir(R.BANCA,"frutos_expor")
	assert(agir(R.BANCA,"frutos_vender").ouro==36)
	assert(R.estoque(s)==1 and R.reacao(s,"teo")!="")
	recusar(R.PEDIDO)
	reabrir()
	s.dormir(false)
	assert(R.estoque(s)==1)
	s.mercado.laranja=12
	var varejo:=s.valor_item("laranja",1)+6
	assert(varejo<36 and agir(R.BANCA,"frutos_vender").ouro==varejo)
	assert(s.prog.stats.ouro_vendido==64+36+varejo and s.mercado.laranja==13)
	assert(s.gold==ouro+64+36+varejo and not R.encomenda(s))
	reabrir()
	recusar(R.PEDIDO)
	recusar(R.BANCA)
	assert(recusas>=30 and recargas>=15)
	print("ESTADO_FRUTOS_MM49_OK recusas=",recusas," recargas=",recargas," migrados=",migrados)
	quit()
