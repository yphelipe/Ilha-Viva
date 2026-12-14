extends SceneTree
## Gravação exterior sem nenhuma chave nova, simulando um pé na antiga clareira.
const F=preload("res://scripts/sim/farm_sim.gd")
const N=preload("res://scripts/sim/rotas_natureza.gd")

func _init():
	for modo in ["historia","vida_livre"]:
		var s:=F.nova_carreira_configurada(F.Perfis.criar(modo,"classico",true))
		s.loc="fazenda"
		s.day=112
		s.prog.stats[N.ENTREGA]=111
		s.inv.salicornia=1
		var d:Dictionary=s.para_dict()
		var n:=0
		for o in s.lay.objects:
			if o.id not in ["apiario","cume","caixa_poente","caixa_nascente"]: continue
			for b in o.bloqueia:
				var c:=Vector2i(o.x+b[0],o.y+b[1])
				var p:=F._centro(c)
				d.pos=[p.x,p.y]
				assert(not s._pe_livre(p))
				assert(s.de_dict(d)=="" and s._pe_livre(s.pos) and s.pos!=p,str(c))
				assert(s.inv==d.inv and s.prog.stats==d.progresso.stats and s.gold==d.ouro)
				var livre:Vector2=s.pos
				assert(s.de_dict(s.para_dict())=="" and s.pos==livre)
				n+=1
		assert(n==25)
		s.pos=F._centro(Vector2i(98,10))
		s.prog.stats[N.VISTA]=111
		s.prog.stats[N.CAIXAS[0]]=s.day
		s.prog.stats[N.FILTRO]=N.Broa.agora(s)+30
		s.dormir(false)
		assert(s.day==113 and s.de_dict(s.para_dict())=="")
		assert(N.fase(s,0)==2 and N.Broa.estado(s,N.FILTRO)==2)
		assert(s.prog.stats.get(N.ENTREGA,0)==111)
		for k in [N.CAIXAS[0],N.FILTRO,N.Broa.MEL]:
			var erro:Dictionary=s.para_dict()
			erro.progresso.stats[k]=-1
			assert(s.de_dict(erro)!="")
		print("LEGADO_SERRA_OK ",modo," migrados=",n," dia=",s.day)
	quit()
