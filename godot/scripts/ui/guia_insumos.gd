extends RefCounted
## Consulta o mundo no momento de abrir a ficha. As rotas só indicam o caminho.
const UI=preload("res://scripts/ui/estilo.gd")
const O=preload("res://scripts/sim/obras_prop.gd")
const D=preload("res://scripts/sim/defs.gd")
const Q=preload("res://scripts/sim/queijaria.gd")
const S=preload("res://scripts/sim/secador.gd")
const OURO:=Color("ffdf90")
const VERDE:=Color("baf0c5")

static func _marcar(menu:CanvasLayer,alvo:Vector2i,nome:String) -> void:
	var s:Object=menu.sim
	s.guia.marcar(s,alvo,nome,"Chegou · Mão para cima")
	menu.fechar_menu()

static func _linha(menu:CanvasLayer,n:int,id:String,nome:String,titulo:String,texto:String,acao:Callable) -> void:
	var y:=25+n*35
	var b:=UI.botao(menu.corpo,menu.fonte,Vector2(0,y),Vector2(116,28),nome,acao,false,true)
	b.name="buscar_"+id
	b.disabled=not acao.is_valid()
	UI.rotulo(menu.corpo,menu.fonte,Vector2(125,y),titulo,VERDE).name="estoque_"+id
	UI.rotulo(menu.corpo,menu.fonte,Vector2(125,y+14),texto).name="dica_"+id

## Seleciona apenas pontos de coleta livres para a mão. Não atribui uma
## posição ao personagem, nem registra uma colheita só por olhar o mapa.
static func _coleta(s:Object,id:String) -> Vector2i:
	var origem:Vector2i=s.celula() if s.loc=="fazenda" else s.lay.spawn
	var escolhido:=Vector2i(-1,-1)
	var menor:=INF
	for o in s.lay.objects:
		if id=="laranja":
			if o.tipo!="pomar" or not s.fruta_disponivel(o.id):
				continue
		elif o.get("recurso",{}).get("item","")!=id or o.recurso.get("ferramenta","")!="" or not s.recurso_disponivel(o.id):
			continue
		var alvo:=Vector2i(o.x,o.y)
		if s.lay.objeto_em(alvo)!=o.id or not s.lay.gatilho(alvo).is_empty():
			continue
		var pe:=alvo+Vector2i.DOWN
		if s.lay.bloqueada(pe) or not s.lay.gatilho(pe).is_empty():
			continue
		var distancia:=origem.distance_squared_to(pe)
		if distancia<menor:
			menor=distancia
			escolhido=pe
	return escolhido

static func _materiais(menu:CanvasLayer,queijo:bool) -> void:
	var s:Object=menu.sim
	var etapas:=int(Q.estado(s)=="oficina") if queijo else int({"inicio":2,"base":1}.get(S.estado(s),0))
	var custo:Dictionary=Q.CUSTO if queijo else S.CUSTO
	for id in ["madeira","pedra"]:
		var madeira:bool=id=="madeira"
		var nome:String=D.ITENS[id].nome
		var ponto:=_coleta(s,id)
		var estoque:int=s.inv.get(id,0)
		var falta:=maxi(0,etapas*int(custo[id])-estoque)
		var info:="%s na mochila   %d    ·    Ainda falta   %d"%[nome,estoque,falta]
		var onde:="Galhos" if madeira else "Pedras"
		var acao:=_marcar.bind(menu,ponto,onde)
		var texto:="Recolha com a mão livre ou compre na oficina."
		if ponto.x<0:
			onde="Oficina"
			texto="Sem coleta à mão. Consulte o estoque de Bento."
			acao=menu._guiar.bind("oficina")
		_linha(menu,2 if madeira else 3,id,onde,info,texto,acao)

static func _obra(menu:CanvasLayer,tipo:String,nome:String) -> Callable:
	var s:Object=menu.sim
	for o in s.lay.objects:
		if not s.lay.ativo(o.id):
			continue
		for g in o.get("gatilhos",[]):
			if g.tipo!=tipo:
				continue
			if tipo=="obra_lote" and O.lote_ocupado_por(s.obras,g.lote)!="":
				continue
			var pe:=Vector2i(o.x+g.dx,o.y+g.dy)+Vector2i.DOWN
			if not s.lay.bloqueada(pe):
				return _marcar.bind(menu,pe,nome)
	return Callable()

static func _leite(menu:CanvasLayer) -> void:
	var s:Object=menu.sim
	var vagas:int=O.projeto("celeiro").pre.vagas_min
	var fonte:="Mercearia"
	var texto:="Encomende um zebu com Lúcia e compre ração."
	var acao:Callable=menu._guiar.bind("mercearia")
	if s.vagas_galinheiro<vagas:
		fonte="Oficina"
		texto="Amplie o galinheiro até %d vagas com Bento."%vagas
		acao=menu._guiar.bind("oficina")
		if s.entregas.get("ampliacao",0)>0:
			fonte="Aguardar"
			texto="A ampliação chega amanhã. Confira as vagas."
			acao=Callable()
	elif not s.obras.has("celeiro"):
		fonte="Lote livre"
		texto="Na placa do lote, escolha o celeiro."
		acao=_obra(menu,"obra_lote",fonte)
	elif O.em_andamento(s.obras,"celeiro"):
		fonte="Aguardar"
		texto="Noites até o celeiro ficar pronto   %d"%(s.obras.celeiro.pronta-s.day)
		acao=Callable()
	elif not s.gado.is_empty():
		fonte="Zebus"
		texto="Alimente e ordenhe de perto. Leite pronto   %d"%s.status_gado().leite_pronto
		acao=menu._ir.bind("gado")
	elif s.entregas.get("zebu",0)>0:
		fonte="Aguardar"
		texto="O zebu chega amanhã. Separe ração."
		acao=Callable()
	_linha(menu,0,"leite",fonte,"Leite na mochila   %d    ·    Zebus   %d"%[s.inv.get("leite",0),s.gado.size()],texto,acao)
	var pronta:=O.pronta(s.obras,"reforma_cabana")
	var min_dia:int=O.projeto("reforma_cabana").pre.dia_min
	var receita:Dictionary=O.receitas()[Q.QUEIJO]
	var pista:="Reforme a cabana a partir do dia %d."%min_dia
	if pronta:
		pista="Processe %d leites. Retire após %d noite."%[receita.ing.leite,receita.dias]
		var prazo:=2147483647
		for lote in s.beneficio:
			if lote.r==Q.QUEIJO:
				prazo=mini(prazo,lote.pronto)
		if prazo!=2147483647:
			pista="Seu queijo está pronto. Recolha na cabana." if prazo<=s.day else "Há queijo em preparo. Volte amanhã."
		elif s.beneficio.size()>=O.capacidade_beneficio():
			pista="Bancadas cheias. Recolha os lotes prontos."
	elif O.em_andamento(s.obras,"reforma_cabana"):
		pista="Noites até a reforma ficar pronta   %d"%(s.obras.reforma_cabana.pronta-s.day)
	_linha(menu,1,"queijo","Cabana","Queijo fresco na mochila   %d"%s.inv.get(Q.QUEIJO,0),pista,_obra(menu,"beneficio" if pronta else "obra","Cabana"))

static func _safra(menu:CanvasLayer) -> void:
	var s:Object=menu.sim
	var milho:Dictionary=s.previsao_plantio("milho")
	var pista:="Compre sementes com Lúcia e regue o plantio."
	var destino:="Mercearia"
	var acao:Callable=menu._guiar.bind("mercearia")
	if milho.estado!="seguro":
		pista="Há risco de perder a safra. Prefira a estufa." if milho.estado=="risco_estacao" else "Plante na primavera ou verão, ou na estufa."
		destino="Plantio"
		acao=menu._ir.bind("safra")
	elif milho.sementes>0:
		pista="Lavre e plante. Mantenha úmido por %d noites."%milho.noites
		destino="Plantio"
		acao=menu._ir.bind("safra")
	_linha(menu,0,"milho",destino,"Milho na mochila   %d    ·    Sementes   %d"%[s.inv.get("milho",0),milho.sementes],pista,acao)
	var arvore:=_coleta(s,"laranja")
	pista="Colha na laranjeira com a mão livre."
	acao=_marcar.bind(menu,arvore,"Laranjeira")
	if arvore.x<0:
		pista="Volte no verão ou no outono." if s.estacao() not in D.FRUTA_ESTACOES else "As árvores estão descansando. Tente depois."
		acao=Callable()
	_linha(menu,1,"laranja","Laranjeira","Laranja na mochila   %d"%s.inv.get("laranja",0),pista,acao)

static func abrir(menu:CanvasLayer) -> void:
	menu._limpa()
	var queijo:bool=menu.aba=="queijaria"
	UI.rotulo(menu.corpo,menu.fonte,Vector2.ZERO,"Da ordenha à prensa" if queijo else "Da colheita ao secador",OURO).name="origem_insumos"
	if queijo:
		_leite(menu)
	else:
		_safra(menu)
	_materiais(menu,queijo)
	var nome:="Voltar à queijaria" if queijo else "Voltar ao secador"
	UI.botao(menu.corpo,menu.fonte,Vector2(272,169),Vector2(138,26),nome,menu._ir.bind(menu.aba),false,true).name="insumos_voltar"
	UI.rotulo(menu.corpo,menu.fonte,Vector2(0,177),"A conta inclui só a montagem da prensa." if queijo else "A conta inclui as etapas restantes do secador.")
	menu.status.text="Toque à esquerda para consultar ou traçar a rota. Siga as direções lá fora."
