extends SceneTree
## Posições válidas no mapa de acf02925. Só realocar pés sobre bases novas.
const F=preload("res://scripts/sim/farm_sim.gd")
const V=preload("res://scripts/sim/baunilha.gd")

func _init():
	for modo in ["historia","vida_livre"]:
		var s:=F.nova_carreira_configurada(F.Perfis.criar(modo,"classico",true))
		s.loc="fazenda"
		s.day=112
		s.prog.stats[s.Natureza.VISTA]=110
		s.prog.stats[s.Natureza.CAIXAS[0]]=111
		var legado:Dictionary=s.para_dict().duplicate(true)
		var n:=0
		for o in s.lay.objects:
			if o.id not in ["tutor_poente","tutor_leste","cura","terreiro_cura"]: continue
			for b in o.bloqueia:
				var c:=Vector2i(o.x+b[0],o.y+b[1])
				var p:=F._centro(c)
				legado.pos=[p.x,p.y]
				assert(not s._pe_livre(p))
				assert(s.de_dict(legado)=="" and s._pe_livre(s.pos) and s.pos!=p,str(c))
				assert(s.inv==legado.inv and s.prog.stats==legado.progresso.stats and s.gold==legado.ouro)
				var livre:Vector2=s.pos
				assert(s.de_dict(s.para_dict())=="" and s.pos==livre)
				n+=1
		assert(n==24)
		for pos in [Vector2i(109,19),Vector2i(104,17),Vector2i(113,18)]:
			var pe:=F._centro(pos)
			legado.pos=[pe.x,pe.y]
			assert(s.de_dict(legado)=="" and s.pos==pe)
		s.prog.stats[V.FLORES[1]]=112
		s.prog.stats[V.SOL]=112
		s.dormir(false)
		assert(s.de_dict(s.para_dict())=="" and s.day==113)
		assert(V.fase(s,1)=="verde" and s.prog.stats[V.SOL]==112)
		for k in [V.TINA,V.ARCA,V.FLORES[0],V.CORTE[1],V.PAGO,V.B.AROMA]:
			var erro:Dictionary=s.para_dict().duplicate(true)
			erro.progresso.stats[k]=114
			assert(s.de_dict(erro)!="")
		for k in [V.TINA,V.ARCA,V.CORTE[1],V.B.AROMA]:
			var erro:Dictionary=s.para_dict().duplicate(true)
			erro.progresso.stats[k]=112
			assert(s.de_dict(erro)!="")
		print("LEGADO_BAUNILHA_OK ",modo," migrados=",n," dia=",s.day)
	quit()
