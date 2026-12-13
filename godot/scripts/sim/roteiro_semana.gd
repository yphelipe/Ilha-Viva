extends RefCounted
## Consulta efêmera do Diário. A meta mede ações e a estimativa mede
## canteiros. Não incluir compra, colheita futura ou prêmio no progresso.
const V = preload("res://scripts/sim/semana_vila.gd")
const Safra = preload("res://scripts/sim/previsao_safra.gd")
const D = preload("res://scripts/sim/defs.gd")
const Piso = preload("res://scripts/sim/passagens_roca.gd")

static func janela(s:Object) -> String:
	if s.feira_aberta():
		return "A feira ocupa a praça. Volte ao quadro fora da feira."
	if s.minute < 480:
		return "O quadro abre às 8h. As inscrições contam o dia de hoje."
	if s.minute >= 1080:
		return "Quadro fechado. Atendimento das 8h às 18h, fora da feira."
	return "Quadro aberto até as 18h, fora da feira. Use a mão para cima."

static func estoque(s:Object) -> String:
	if s.prog.stats.has(V.TROCA):
		return "Cesta recebida no dia %d. A troca só vale uma vez." % s.prog.stats[V.TROCA]
	var peixes:=0
	for peixe in V.PEIXES:
		peixes+=int(s.inv.get(peixe,0))
	return "Cesta de Lúcia    %d/%d nabos    ou    %d/%d peixes e %d/%d flores" % [
		s.inv.get("nabo",0),V.NABOS,peixes,V.PESCA,s.inv.get("flor",0),V.FLORES]

static func horta(s:Object,noites:int) -> Dictionary:
	var p:=Safra.consultar(s)
	var rega:=0
	var sem_rega:=0
	for i in range(clampi(noites,0,Safra.HORIZONTE)+1):
		rega+=Safra.total(p.dias[i].manual.prontas)
		sem_rega+=Safra.total(p.dias[i].auto.prontas)
	var prontas:=Safra.total(p.dias[0].manual.prontas)
	var dica:="Nenhuma planta precisa de água agora."
	if prontas>0:
		dica="Use a mão para colher. Só contam as colheitas feitas após a inscrição."
	elif p.regar>0:
		dica="Encha o regador antes de voltar à horta." if s.water<=0 else "Regue os canteiros secos antes de dormir."
	elif p.plantadas==0:
		var escolhida:String=s.cultura_para_plantar()
		var plano:Dictionary=s.previsao_plantio(escolhida)
		if plano.estado=="fora_epoca":
			dica="Confira a estação em Planejar antes de semear ao ar livre."
		elif plano.sementes==0:
			dica="Sem sementes? Leve um legume aos vasos da janela de Almir."
		elif plano.estado=="risco_estacao":
			dica="A virada da estação ameaça esta safra. Veja Planejar."
		elif plano.noites>noites:
			dica="Com rega e sem adubo, a nova safra viria depois do prazo."
		else:
			dica="%s na mochila. Com rega diária e sem adubo, %d noites." % [D.ITENS[D.CROPS[escolhida].semente_item].nome,plano.noites]
	return {"prontas":prontas,"regar":p.regar,"manual":rega,"auto":sem_rega,"dica":dica}

## Destino de trabalho em pé, com o alvo à frente. Nunca conduzir a
## enxada sobre caminhos desenhados. Dar preferência à colheita e à rega.
static func canteiro(s:Object,plantar:bool) -> Dictionary:
	var origem:Vector2i=s.celula() if s.loc=="fazenda" else s.lay.spawn
	var opcoes:=[[],[],[],[]]
	var cultura:String=s.cultura_para_plantar()
	var com_semente:bool=plantar and s.planta_em_epoca(cultura) and s.inv.get(D.CROPS[cultura].semente_item,0)>0
	for c in s.soil:
		var solo:Dictionary=s.soil[c]
		var id:String=solo.get("cultura","")
		if D.CROPS.has(id):
			if solo.idade>=D.CROPS[id].dias:
				opcoes[0].append(c)
			elif not solo.molhado and s.water>0:
				opcoes[1].append(c)
		elif com_semente and solo.get("lavrado",false):
			opcoes[2].append(c)
	if com_semente and s.estacao()!=3:
		var pedras:=Piso.ler(s)
		for y in Piso.LINHAS:
			for x in Piso.COLUNAS:
				var c:=Piso.AREA.position+Vector2i(x,y)
				if not (int(pedras[y]) & (1<<x)) and Piso.livre(s,c):
					opcoes[3].append(c)
	for i in opcoes.size():
		var melhor:={}
		var custo:=INF
		for c in opcoes[i]:
			if s.lay.objeto_em(c)!="" or not s.lay.gatilho(c).is_empty():
				continue
			for rumo in [Vector2i.UP,Vector2i.DOWN,Vector2i.LEFT,Vector2i.RIGHT]:
				var pe:Vector2i=c-rumo
				if s.lay.bloqueada(pe) or not s.lay.gatilho(pe).is_empty():
					continue
				var dist:=origem.distance_squared_to(pe)
				if dist>=custo:
					continue
				custo=dist
				var direcao:String={Vector2i.UP:"cima",Vector2i.DOWN:"baixo",Vector2i.LEFT:"a esquerda",Vector2i.RIGHT:"a direita"}[rumo]
				var nome:String=["Colher","Regar","Plantar","Lavrar"][i]
				var ferramenta:String=["Mão","Regador","Sementes","Enxada"][i]
				melhor={"pe":pe,"alvo":c,"acao":nome,"chegada":"%s para %s" % [ferramenta,direcao]}
		if not melhor.is_empty():
			return melhor
	return {}

## A assistência é uma escolha da sessão, cancelada ao escolher qualquer
## outro destino. Uma ação nunca consome a próxima semente nem equipa o item.
static func orientar(s:Object,ponto:Dictionary) -> void:
	var g=s.guia
	if ponto.is_empty():
		g.definir(s,"")
		return
	if g.destino==g.MARCA and g.marca==ponto.pe and g.dia==s.day:
		g.nome_marca=ponto.acao
		g.ao_chegar=ponto.chegada
	else:
		g.marcar(s,ponto.pe,ponto.acao,ponto.chegada)
	g.caderno="semana"

static func avancar(s:Object) -> void:
	if s.guia.caderno!="semana":
		return
	if V.estado(s)=="premio":
		s.guia.definir(s,"praca")
	elif V.estado(s)=="ativo" and s.prog.stats[V.R]==1:
		orientar(s,canteiro(s,V.avancos(s.prog.stats)[0]<V.ROTAS[1].metas[0][1]))
	else:
		s.guia.definir(s,"")
