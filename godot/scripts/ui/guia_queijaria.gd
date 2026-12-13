extends RefCounted
const UI=preload("res://scripts/ui/estilo.gd")
const Q=preload("res://scripts/sim/queijaria.gd")
const Guia=preload("res://scripts/sim/guia_mundo.gd")
const OURO:=Color("ffdf90")
const VERDE:=Color("baf0c5")
const POSTOS:={Q.PRENSA:"Prensa",Q.LOJA:"Mercearia",Q.RANCHO:"Rancho"}
const FASES:={"oficina":"Montagem","livre":"Prensa livre","curando":"Em cura","pronto":"Pronto para retirar","cesta":"Na cesta"}

static func _guiar(menu:CanvasLayer,c:Vector2i) -> void:
	menu.sim.guia.marcar(menu.sim,c+Vector2i.DOWN,POSTOS[c],"Chegou · Mão para cima")
	menu.fechar_menu()

static func proximo(s:Object) -> Vector2i:
	if Q.estado(s)!="cesta":
		return Q.PRENSA
	var melhor:=Q.LOJA
	var minimo:=2147483647
	for c in [Q.LOJA,Q.RANCHO]:
		var g:=Guia.new()
		g.marcar(s,c+Vector2i.DOWN)
		var passos:int=g.distancias.get(s.celula(),minimo)
		if passos<minimo:
			minimo=passos
			melhor=c
	return melhor

static func abrir(menu:CanvasLayer) -> void:
	var s:Object=menu.sim
	var f:Font=menu.fonte
	var corpo:Control=menu.corpo
	var fase:=Q.estado(s)
	var valor:int=s.valor_item(Q.QUEIJO,1)
	var pista:="Processe 2 leites no beneficiamento e leve o queijo fresco à prensa."
	match fase:
		"livre": pista="Coloque 1 queijo fresco na prensa. A cura leva duas noites."
		"curando": pista="Volte amanhã para retirar o queijo." if s.day>s.prog.stats[Q.INICIO] else "Volte à prensa depois de duas noites."
		"pronto": pista="Retire o queijo na prensa e escolha onde fazer a entrega."
		"cesta": pista="Escolha um dos dois destinos. O valor pode mudar até a entrega."
	if fase in ["oficina","livre"] and not s.prog.stats.has(s.SemanaVila.TROCA) and s.inv.get(Q.QUEIJO,0)==0:
		pista="Sem queijo? Em Insumos, guie até a Troca da vila ou produza na cabana."
	elif fase=="oficina" and s.inv.get(Q.QUEIJO,0)>0:
		pista="Você já tem o queijo. Monte a prensa e use a mão outra vez para iniciar."
	UI.rotulo(corpo,f,Vector2.ZERO,"Queijaria do vale   ·   "+FASES[fase],OURO).name="queijaria_fase"
	UI.rotulo(corpo,f,Vector2(0,17),pista,VERDE).name="queijaria_pista"
	UI.rotulo(corpo,f,Vector2(0,33),"Na mochila    ·    Queijo fresco %d    ·    Madeira %d    ·    Pedra %d"%[s.inv.get(Q.QUEIJO,0),s.inv.get("madeira",0),s.inv.get("pedra",0)])
	var nomes:=["Lenha à direita da oficina" if fase=="oficina" else "Prensa ao lado da oficina","Caixote da mercearia de Lúcia","Caixa de mudas do Rancho da Foz"]
	var dados:=["Montagem com 2 madeiras e 1 pedra" if fase=="oficina" else "Um queijo por vez na prensa","Hoje, %d de ouro"%(valor+44),"Hoje, %d de ouro e %d rações"%[valor+12,Q.RACAO]]
	var i:=0
	for c in POSTOS:
		var y:=54+i*35
		UI.botao(corpo,f,Vector2(0,y),Vector2(123,27),"Guiar · "+POSTOS[c],_guiar.bind(menu,c),false).name="queijaria_"+String(POSTOS[c]).to_lower()
		UI.rotulo(corpo,f,Vector2(136,y),nomes[i],OURO)
		UI.rotulo(corpo,f,Vector2(136,y+14),dados[i])
		i+=1
	var alvo:=proximo(s)
	var titulo:="Entrega mais perto · " if fase=="cesta" and s.loc=="fazenda" else "Próximo passo · "
	UI.botao(corpo,f,Vector2(0,168),Vector2(202,26),titulo+POSTOS[alvo],_guiar.bind(menu,alvo),false).name="queijaria_proxima"
	UI.botao(corpo,f,Vector2(282,168),Vector2(128,26),"Voltar às rotas",menu._ir.bind("rotas"),false,true).name="queijaria_voltar"
	UI.botao(corpo,f,Vector2(208,168),Vector2(68,26),"Insumos",preload("res://scripts/ui/guia_insumos.gd").abrir.bind(menu),false,true).name="queijaria_insumos"
	menu.status.text="Entregas %d   ·   Use a mão para cima na metade direita de cada posto."%s.prog.stats.get(Q.TOTAL,0)
