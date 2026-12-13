extends SceneTree
const F=preload("res://scripts/sim/farm_sim.gd")
const R=F.Receitas
const Q=F.Queijaria
const S=F.Secador
const M=F.Mares
const V=F.Viveiro
const T=F.Frutos
const N=F.Redes
var s=F.new()
var acoes:=0
var falhas:=0
func _init():
	call_deferred("rodar")

func checar(ok:bool,mensagem:String):
	if not ok:
		falhas+=1
		push_error(mensagem)

func usar(c:Vector2i,baixo:=false,ferramenta:="mao"):
	s.loc="fazenda"
	s.pos=F._centro(c+(Vector2i.UP if baixo else Vector2i.DOWN))
	s.facing="baixo" if baixo else "cima"
	s.tool_idx=F.Defs.TOOLS.find(ferramenta)
	var ctx=s.contexto()
	checar(s._pe_livre(s.pos) and s.alvo()==c and s.usar().ok,str([s.day,c,ctx]))
	acoes+=1

func recarga():
	var copia=F.new()
	var erro=copia.de_dict(JSON.parse_string(JSON.stringify(s.para_dict(),"",true,true)))
	checar(erro=="",erro)
	if erro=="": s=copia
	s.clima_forcado="sol"

func rodar():
	for modo in ["historia","vida_livre"]:
		s=F.nova_carreira_configurada(F.Perfis.criar(modo,"classico",true))
		s.clima_forcado="sol"
		s.clima="sol"
		for r in R.variantes().slice(15):
			checar(not R.disponivel(s,r.id),r.id+" bloqueio")
		s.inv.merge({"madeira":8,"pedra":4,"laranja":3,"milho":2,"queijo_fresco":2,"ovo":5,"bagre":2,"semente_milho":2,"semente_abobora":1},true)
		s.prog.stats["vara_entregue"]=1
		for x in [8,9]:
			s.semente_sel="nabo" if x==8 else "milho"
			usar(Vector2i(x,13),true,"enxada")
			usar(Vector2i(x,13),true,F.Defs.TOOLS[2])
			usar(Vector2i(x,13),true,"regador")
		usar(Q.PRENSA)
		usar(Q.PRENSA)
		usar(S.ESQ,true)
		usar(S.DIR,true)
		usar(S.ESQ,true)
		for c in [T.TRIAGEM,T.CESTA,T.BANCA,T.PEDIDO,N.ALVO,V.TRAVESSIA,V.CANTEIRO,M.BAIXIO]: usar(c)
		s.minute=720
		usar(M.BAIXIO)
		checar(s.pescar_resolver(true).ok,"pesca")
		s.dormir(false)
		usar(S.ESQ,true)
		for c in [M.MESA,M.BANCA,N.SECAGEM]: usar(c)
		recarga()
		for i in range(1,7):
			if i==2:
				for c in [M.BANCA,N.SECAGEM,Q.PRENSA,Q.RANCHO]: usar(c)
			if i<=4:
				usar(Vector2i(8,13),true,"regador" if i<4 else "mao")
			usar(Vector2i(9,13),true,"regador" if i<6 else "mao")
			s.dormir(false)
		s.day=57
		s.semente_sel="abobora"
		var c:=Vector2i(10,13)
		usar(c,true,"enxada")
		usar(c,true,F.Defs.TOOLS[2])
		for i in 8:
			usar(c,true,"regador")
			s.dormir(false)
		usar(c,true)
		recarga()
		for r in R.variantes().slice(15):
			checar(R.disponivel(s,r.id),modo+" "+r.id)
		print(modo," técnicas, dia final ",s.day)
	print("COZINHA_CIRCUITOS ações=",acoes," erros=",falhas)
	quit(int(falhas!=0))
