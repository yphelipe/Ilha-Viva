extends SceneTree
## Sonda estática, nunca usada para jogar ou gravar o perfil de carreira.
const F=preload("res://scripts/sim/farm_sim.gd")
func _init():
	var s=F.nova_carreira_configurada(F.Perfis.criar("vida_livre","classico",true))
	s.loc="fazenda"
	s.tool_idx=F.Defs.TOOLS.find("mao")
	s.guia.marcar(s,Vector2i(7,9))
	var ds:Dictionary=s.lay.mundo.destinos
	var pontos:={}
	for id in ds:
		var p:=Vector2i(ds[id][0],ds[id][1])
		if s.guia.distancias.has(p): pontos[p]=id
	var regioes:={}
	var paradas:={}
	var totais:={}
	for c in s.guia.distancias:
		var reg:String=s.lay.regiao(c).get("id","fora")
		regioes[c]=reg
		if not totais.has(reg): totais[reg]=[0,0,0,0]
		totais[reg][0]+=1
		if c in pontos: totais[reg][1]+=1
		s.pos=F._centro(c)
		for dir in F.Defs.DIRS:
			s.facing=dir
			var ctx:Dictionary=s.contexto()
			if ctx.ok:
				paradas[c]=true
				if ctx.tipo=="conversar": totais[reg][3]+=1
		if c in paradas: totais[reg][2]+=1
	if OS.has_environment("DESVIO"):
		for c in paradas.keys()+pontos.keys():
			for d in s.guia.RUMOS:
				paradas[c+d]=true
	var maximos:={}
	for fim in pontos:
		s.guia.marcar(s,fim)
		for inicio in pontos:
			var c:Vector2i=inicio
			var trecho:=[]
			var reg:=""
			while c!=fim:
				if regioes[c]!=reg or c in pontos or c in paradas:
					trecho=[]
					reg=regioes[c]
				if c not in pontos and c not in paradas:
					trecho.append(c)
					if trecho.size()>maximos.get(reg,[0])[0]:
						maximos[reg]=[trecho.size(),pontos[inicio],pontos[fim],trecho.duplicate()]
				for d in s.guia.RUMOS:
					if s.guia.distancias.get(c+d,-1)==s.guia.distancias[c]-1:
						c+=d
						break
	print("DESTINOS ",pontos.size()," / ",ds.size())
	for reg in totais:
		print(reg," ",totais[reg]," ",maximos.get(reg,[]))
	quit()
