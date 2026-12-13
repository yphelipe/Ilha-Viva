extends SceneTree
const F=preload("res://scripts/sim/farm_sim.gd")
const J=F.Janela
var s:=F.nova_carreira_configurada(F.Perfis.criar("vida_livre","classico",true))
var verificacoes:=0

func negar(i:int,e:String,cu:String):
	var antes:Dictionary=s.para_dict().duplicate(true)
	assert(J.agir(s,i,e,cu)!="")
	assert(antes==s.para_dict())
	verificacoes+=1

func voltar():
	s.loc="casa"
	s.pos=F._centro(Vector2i(7,4))
	s.tool_idx=F.Defs.TOOLS.find("mao")
	s.facing="cima"
	assert(s.contexto().tipo=="janela")

func recarregar():
	var d=JSON.parse_string(JSON.stringify(s.para_dict()))
	var outra:=F.new()
	assert(outra.de_dict(d)=="")
	assert(outra.inv==s.inv and outra.selecionados==s.selecionados and outra.prog.stats==s.prog.stats)
	s=outra

func _initialize():
	assert(F.validar(s.para_dict())=="")
	negar(0,"vazio","nabo")
	voltar()
	negar(0,"vazio","nabo")
	negar(0,"vazio","ovo")
	negar(-1,"vazio","milho")
	negar(2,"vazio","batata_doce")
	s.inv.nabo=2
	s.selecionados={"inv":{"nabo":{"selecionado":1}}}
	s.facing="dir"
	negar(0,"vazio","nabo")
	voltar()
	s.tool_idx=0
	negar(0,"vazio","nabo")
	voltar()
	s.water=0
	negar(0,"vazio","nabo")
	s.water=2
	assert(J.agir(s,0,"vazio","nabo")=="")
	assert(s.inv.nabo==1 and J.Tx.quantidade(s.selecionados,"inv","nabo")==1)
	negar(0,"vazio","nabo")
	assert(J.agir(s,1,"vazio","nabo")=="")
	assert(s.inv.nabo==0 and s.selecionados.is_empty() and s.water==0)
	negar(1,"seco","nabo")
	negar(1,"pronto","nabo")
	recarregar()
	s.clima_forcado="chuva"
	for i in 3: s.dormir(false)
	voltar()
	assert(J.estado(s,0)=="seco" and J.estado(s,1)=="seco")
	s.water=0
	negar(1,"seco","nabo")
	s.water=1
	negar(1,"seco","milho")
	assert(J.agir(s,1,"seco","nabo")=="" and s.water==0)
	negar(1,"seco","nabo")
	negar(1,"pronto","nabo")
	recarregar()
	s.dormir(false)
	voltar()
	assert(J.estado(s,1)=="pronto" and J.estado(s,0)=="seco")
	s.inv.semente_nabo=J.Tx.MAX_PILHA-2
	negar(1,"pronto","nabo")
	s.inv.semente_nabo=0
	assert(J.agir(s,1,"pronto","nabo")=="" and s.inv.semente_nabo==3)
	negar(1,"pronto","nabo")
	for cu in J.CULTURAS:
		s.inv[cu]=1
		var k:String=F.Defs.CROPS[cu].semente_item
		var antes:=int(s.inv.get(k,0))
		assert(J.agir(s,1,"vazio",cu)=="" and s.inv[cu]==0)
		s.dormir(false)
		voltar()
		assert(J.agir(s,1,"seco",cu)=="")
		s.dormir(false)
		voltar()
		assert(J.agir(s,1,"pronto",cu)=="" and int(s.inv[k])==antes+3)
		assert(J.guardou(s,cu))
		recarregar()
	assert(J.total(s)==6 and J.estado(s,0)=="seco")
	for erro in [{"janela_1_tipo":1},{"janela_1_inicio":1},{"janela_1_rega":2},{"janela_0_inicio":1.5},
			{"janela_0_inicio":-2},{"janela_0_rega":1},{"janela_0_rega":s.day+1},{"janela_0_tipo":0},
			{"janela_0_tipo":7},{"janela_0_inicio":s.day+1},{"janela_colecao":64},{"janela_2_tipo":3}]:
		var ruim:Dictionary=s.para_dict()
		ruim.progresso.stats.merge(erro,true)
		assert(F.validar(ruim)!="",str(erro))
		verificacoes+=1
	print("JANELA protecoes=",verificacoes," culturas=",J.total(s)," dia=",s.day)
	print("JANELA_OK")
	quit()
