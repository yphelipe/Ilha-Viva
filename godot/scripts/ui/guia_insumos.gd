extends RefCounted
## Consulta o mundo no momento de abrir a ficha. As rotas só indicam o caminho.
const UI=preload("res://scripts/ui/estilo.gd")
const O=preload("res://scripts/sim/obras_prop.gd")
const D=preload("res://scripts/sim/defs.gd")
const Q=preload("res://scripts/sim/queijaria.gd")
const S=preload("res://scripts/sim/secador.gd")
const Tx=preload("res://scripts/sim/estoque_tx.gd")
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
		texto="Celeiro na placa · "+O.custo_texto("celeiro")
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
	var pista:="Reforma desde o dia %d · "%min_dia+O.custo_texto("reforma_cabana")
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

## As rotas são opcionais. A marca fica na posição dos pés, inclusive
## na margem, onde a bandeja em si fica sobre a água.
static func guiar_bandeja(menu:CanvasLayer,lado:Vector2i) -> void:
	if lado==S.ESQ:
		menu._guiar("secador")
		return
	menu.sim.guia.marcar(menu.sim,lado+Vector2i.UP,"Cais direito","Chegou · Mão para baixo")
	menu.fechar_menu()

static func _atalho(menu:CanvasLayer,id:String,texto:String,acao:Callable,segunda:=false) -> void:
	var x:=134 if segunda else 0
	var b:=UI.botao(menu.corpo,menu.fonte,Vector2(x,169),Vector2(128,26),texto,acao,false,true)
	b.name="insumos_"+id

static func _aviso(menu:CanvasLayer,texto:String) -> void:
	UI.rotulo(menu.corpo,menu.fonte,Vector2(0,177),texto,OURO).name="insumos_aviso"

static func _troca_ou_aviso(menu:CanvasLayer,aviso:String) -> void:
	var s:Object=menu.sim
	if s.prog.stats.has(s.SemanaVila.TROCA):
		_aviso(menu,aviso)
		return
	_atalho(menu,"troca","Quadro · Troca da vila",_marcar.bind(menu,Vector2i(60,19),"Quadro"))
	UI.rotulo(menu.corpo,menu.fonte,Vector2(135,169),"%d nabos ou"%s.SemanaVila.NABOS,OURO)
	UI.rotulo(menu.corpo,menu.fonte,Vector2(135,183),"%d peixes + %d flores"%[s.SemanaVila.PESCA,s.SemanaVila.FLORES],OURO)
	menu.status.text="Sete dias > Troca da vila · 1 queijo e 2 milhos · 8h às 18h, fora da feira."

static func _cais(menu:CanvasLayer) -> void:
	var s:Object=menu.sim
	var fase:=S.estado(s)
	if fase in ["inicio","base"]:
		if not Tx.planejar([s.inv],[S.CUSTO],[{}]).ok:
			_aviso(menu,"Cada etapa pede 2 madeiras e 1 pedra.")
		elif fase=="inicio":
			_atalho(menu,"base","Guiar até a base",guiar_bandeja.bind(menu,S.ESQ))
		else:
			_atalho(menu,"cobertura","Guiar até a cobertura",guiar_bandeja.bind(menu,S.DIR))
	elif fase=="secando":
		_aviso(menu,"Amanhã, recolha "+String(S.RECEITAS[S.receita(s)].produto)+".")
	elif fase=="pronto":
		var receita:Dictionary=S.RECEITAS[S.receita(s)]
		if not Tx.planejar([s.inv],[{}],[receita.entra]).ok:
			_aviso(menu,"Abra espaço para "+String(receita.produto)+" antes de retirar.")
		else:
			_atalho(menu,"retirar","Guiar · "+String(receita.produto),guiar_bandeja.bind(menu,receita.lado))
	else:
		var opcao:=false
		for id in S.RECEITAS:
			var receita:Dictionary=S.RECEITAS[id]
			if Tx.planejar([s.inv],[receita.sai],[{}]).ok:
				_atalho(menu,id,"Guiar · Secar "+id,guiar_bandeja.bind(menu,receita.lado),opcao)
				opcao=true
		if not opcao:
			_troca_ou_aviso(menu,"Separe 1 milho ou 1 laranja para secar.")

static func _prensa(menu:CanvasLayer) -> void:
	var s:Object=menu.sim
	var fase:=Q.estado(s)
	var prensa:=_marcar.bind(menu,Q.PRENSA+Vector2i.DOWN,"Prensa")
	match fase:
		"cesta":
			_atalho(menu,"loja","Guiar · Lúcia",_marcar.bind(menu,Q.LOJA+Vector2i.DOWN,"Mercearia"))
			_atalho(menu,"rancho","Guiar · Rancho",_marcar.bind(menu,Q.RANCHO+Vector2i.DOWN,"Rancho"),true)
		"pronto":
			_atalho(menu,"retirar","Guiar · Retirar queijo",prensa)
		"curando":
			var noites:int=s.prog.stats[Q.INICIO]+Q.NOITES-s.day
			_aviso(menu,"Volte amanhã à prensa." if noites==1 else "A cura termina em %d noites."%noites)
		_:
			if s.inv.get(Q.QUEIJO,0)<1:
				_troca_ou_aviso(menu,"Leve 1 queijo fresco à prensa.")
			elif fase=="oficina" and not Tx.planejar([s.inv],[Q.CUSTO],[{}]).ok:
				_aviso(menu,"Separe os materiais da prensa.")
			else:
				_atalho(menu,"prensa","Guiar · Montar prensa" if fase=="oficina" else "Guiar · Prensar queijo",prensa)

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
	if queijo:
		menu.status.text="Materiais da prensa. Siga a rota e use a mão para cima ao chegar."
		_prensa(menu)
	else:
		menu.status.text="Materiais das etapas restantes. Nas bandejas, use a mão para baixo."
		_cais(menu)
