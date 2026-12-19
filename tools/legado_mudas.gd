extends SceneTree
## Os dois ciclos de maré usam o mesmo canal aberto e a mesma saída.
const F=preload("res://scripts/sim/farm_sim.gd")
const G=preload("res://scripts/sim/guia_mundo.gd")
const R=preload("res://scripts/sim/rota_mudas.gd")

func _init():
	for modo in ["historia","vida_livre"]:
		var s:=F.nova_carreira_configurada(F.Perfis.criar(modo,"classico",true))
		s.loc="fazenda"
		var base:Dictionary=s.para_dict().duplicate(true)
		var n:=0
		for o in s.lay.objects:
			if o.id not in ["estufim","entreposto","mb_mangueira_080","mb_mangueira_117","mb_mangueira_118","mb_jacaranda_115"]: continue
			for b in o.bloqueia:
				var c:=Vector2i(o.x+b[0],o.y+b[1])
				var p:=F._centro(c)
				base.pos=[p.x,p.y]
				assert(not s._pe_livre(p))
				assert(s.de_dict(base)=="" and s._pe_livre(s.pos) and s.pos!=p,str(c))
				assert(s.inv==base.inv and s.prog.stats==base.progresso.stats and s.gold==base.ouro)
				var pe:Vector2=s.pos
				assert(s.de_dict(s.para_dict())=="" and s.pos==pe)
				n+=1
		assert(n==32,str(n))
		for k in [R.CORTE,R.REGA,R.PESO,R.ENVIO,R.PRIMEIRA,R.COMENTARIO]:
			var ruim:=base.duplicate(true)
			ruim.progresso.stats[k]=2
			assert(F.new().de_dict(ruim)!="")
		for hora in [420,830]:
			s.minute=hora
			assert(s.Mares.alta(s)==(hora==830))
			var guia:=G.new()
			guia.marcar(s,Vector2i(7,9))
			preload("res://scripts/tests/malha_ilha.gd").conferir(s,guia.distancias)
			assert(s.lay.mundo.destinos.size()==50)
			for xy in s.lay.mundo.destinos.values():
				assert(guia.distancias.has(Vector2i(xy[0],xy[1])),str(xy))
			for x in range(25,37):
				assert(s.lay.rows[54][x]=="w" and s.lay.mundo.agua[54][x]=="S")
			for x in range(24,38):
				assert(guia.distancias.has(Vector2i(x,60)))
		print("LEGADO_MUDAS_OK ",modo," bases=",n," mares=2 destinos=50")
	quit()
