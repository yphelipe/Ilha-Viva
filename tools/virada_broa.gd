extends SceneTree
## Teste de estado, complementar ao percurso por analógico em rota_broa.
const F=preload("res://scripts/sim/farm_sim.gd")
const B=preload("res://scripts/sim/broa.gd")

func posto(s:Object,local:String,x:int,y:int):
	s.loc=local
	s.pos=F._centro(Vector2i(x,y))
	s.facing="dir" if local=="fazenda" else "cima"
	s.tool_idx=F.Defs.TOOLS.find("mao")
	assert(s._pe_livre(s.pos))

func aplicar(s:Object,op:String):
	var ctx:Dictionary=s.contexto()
	assert(ctx.get("op")==op,str(ctx))
	assert(B.usar(s,ctx).ok)
	var saldo:Dictionary=s.para_dict()
	assert(not B.usar(s,ctx).ok and s.para_dict()==saldo)
	assert(s.de_dict(saldo)=="" and s.para_dict()==saldo)

func _init():
	for modo in ["historia","vida_livre"]:
		var s:=F.nova_carreira_configurada(F.Perfis.criar(modo,"classico",true))
		s.day=4*F.Defs.DIAS_ESTACAO
		s.minute=1270
		posto(s,"moinho",10,7)
		assert(s.contexto().tipo=="ler")
		assert(s._receber("milho",3))
		aplicar(s,"moer")
		assert(s._receber("fuba",2))
		posto(s,"padaria",9,6)
		aplicar(s,"assar")
		assert(B.estado(s,B.MOAGEM)==1 and B.estado(s,B.FORNO)==1)
		var invalido:Dictionary=s.para_dict()
		invalido.progresso.stats[B.FORNO]=-1
		assert(s.de_dict(invalido)!="")
		posto(s,"fazenda",58,28)
		s.dormir(false)
		assert(s.estacao()==0 and s.de_dict(s.para_dict())=="")
		assert(B.estado(s,B.MOAGEM)==2 and B.estado(s,B.FORNO)==2)
		posto(s,"padaria",9,6)
		aplicar(s,"tirar")
		posto(s,"moinho",19,6)
		aplicar(s,"levar")
		assert(s.inv.fuba==2 and s.inv.broa==1)
		posto(s,"fazenda",52,18)
		var ouro:int=s.gold
		s.gold=F.MAX_OURO
		var ctx:Dictionary=s.contexto()
		assert(not B.usar(s,ctx).ok and s.inv.broa==1 and s.gold==F.MAX_OURO)
		s.gold=ouro
		aplicar(s,"vender")
		assert(s.gold==ouro+ctx.preco and not s.inv.get("broa",0))
		print("VIRADA_BROA_OK ",modo," dia=",s.day," receita=",ctx.preco)
	quit()
