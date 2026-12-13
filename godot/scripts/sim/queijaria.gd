extends RefCounted
## Um único queijo fica na prensa ou na cesta até uma das entregas.
## Os três pontos usam só a metade sem gatilho dos objetos já existentes.
const Tx=preload("res://scripts/sim/estoque_tx.gd")
const Solo=preload("res://scripts/sim/manejo_solo.gd")
const PRENSA:=Vector2i(74,16)
const LOJA:=Vector2i(45,17)
const RANCHO:=Vector2i(43,44)
const POSTOS:={PRENSA:"vcaixote2",LOJA:"vcaixote1",RANCHO:"vs_rede"}
const OBRA:="queijaria_obra"
const INICIO:="queijaria_inicio"
const CESTA:="queijaria_cesta"
const ULTIMA:="queijaria_ultima"
const TOTAL:="queijaria_total"
const DESTINO:="queijaria_destino"
const QUEIJO:="queijo_fresco"
const CUSTO:={"madeira":2,"pedra":1}
const NOITES:=2
const RACAO:=8

static func estado(s:Object) -> String:
	var st:Dictionary=s.prog.stats
	if not st.has(OBRA):
		return "oficina"
	if not st.has(INICIO):
		return "livre"
	if st.has(CESTA):
		return "cesta"
	return "pronto" if s.day>=st[INICIO]+NOITES else "curando"

static func _acao(s:Object,tipo:String,rotulo:String,dica:String) -> Dictionary:
	return {"tipo":"queijaria_"+tipo,"rotulo":rotulo,"detalhe_hud":dica,"ok":tipo!="info",
		"dia":s.day,"ciclos":int(s.prog.stats.get(TOTAL,0))}

static func contexto(s:Object,c:Vector2i) -> Dictionary:
	if s.loc!="fazenda" or s.tool_name()!="mao" or s.facing!="cima" or not POSTOS.has(c) or s.celula()!=c+Vector2i.DOWN:
		return {}
	if s.lay.objeto_em(c)!=POSTOS[c] or not s.lay.gatilho(c).is_empty():
		return {}
	var fase:=estado(s)
	if c!=PRENSA:
		if fase!="cesta":
			return _acao(s,"info","Queijaria do vale","Prensa na lenha à direita da oficina")
		var loja:=c==LOJA
		var ouro:int=s.valor_item(QUEIJO,1)+(44 if loja else 12)
		var r:=_acao(s,"vender","Vender queijo a Lúcia","Vender a Lúcia · +%d ouro"%ouro) if loja else _acao(s,"rancho","Entregar ao rancho","Rancho · +%d ouro e %d rações"%[ouro,RACAO])
		r.ouro=ouro
		r.lote=s.prog.stats[INICIO]
		return r
	match fase:
		"oficina":
			if s.inv.get(QUEIJO,0)<1:
				return _acao(s,"info","Bento pede queijo fresco","Processe 2 leites no beneficiamento")
			if s.inv.get("madeira",0)<2 or s.inv.get("pedra",0)<1:
				return _acao(s,"info","Prensa de Bento","Traga 2 madeiras e 1 pedra")
			return _acao(s,"instalar","Montar a prensa","Montar · 2 madeiras e 1 pedra")
		"livre":
			if s.inv.get(QUEIJO,0)<1:
				return _acao(s,"info","Prensa livre","Traga 1 queijo fresco")
			if s.day>100000-NOITES:
				return _acao(s,"info","Fim do calendário","A cura exige 2 noites")
			return _acao(s,"prensar","Prensar 1 queijo fresco","Prensar 1 queijo · 2 noites")
		"curando":
			var faltam:int=s.prog.stats[INICIO]+NOITES-s.day
			return _acao(s,"info","Queijo em cura","Em cura · pronto amanhã" if faltam==1 else "Em cura · faltam 2 noites")
		"pronto":
			var r:=_acao(s,"retirar","Retirar queijo curado","Retirar queijo · escolha a entrega")
			r.lote=s.prog.stats[INICIO]
			return r
	return _acao(s,"info","Queijo na cesta","Caixote da loja ou caixa do rancho")

static func usar(s:Object,ctx:Dictionary) -> Dictionary:
	var erro:={"ok":false,"tipo":ctx.get("tipo",""),"motivo":"nada_aqui"}
	if not ctx.get("ok",false) or s.contexto()!=ctx or not s._pe_livre(s.pos):
		return erro
	var st:Dictionary=s.prog.stats
	var r:={"ok":true,"tipo":ctx.tipo}
	match ctx.tipo:
		"queijaria_instalar":
			if not Tx.lotes(s,["inv"],[CUSTO],[{}]).ok:
				return erro
			st[OBRA]=s.day
			r.msg="Prensa montada · use 1 queijo fresco"
		"queijaria_prensar":
			if not s._gastar(QUEIJO):
				return erro
			st[INICIO]=s.day
			r.msg="Queijo na prensa · volte em 2 noites"
		"queijaria_retirar":
			st[CESTA]=s.day
			r.msg="Leve ao caixote da loja ou do rancho"
		"queijaria_vender","queijaria_rancho":
			erro.motivo="limite_quantidade"
			var valor:int=ctx.ouro
			var rancho:bool=ctx.tipo=="queijaria_rancho"
			if not s._cabe_ouro(valor):
				return erro
			for chave in ["ouro_vendido","receita_processado"]:
				if int(st.get(chave,0))>s.MAX_OURO-valor:
					return erro
			if rancho and not s._receber("racao",RACAO):
				return erro
			if not s.carreira.is_empty():
				s.mercado[QUEIJO]=mini(Tx.MAX_PILHA,int(s.mercado.get(QUEIJO,0))+1)
			s.gold+=valor
			s.prog.somar("ouro_vendido",valor)
			s.prog.somar("receita_processado",valor)
			st.erase(INICIO)
			st.erase(CESTA)
			st[ULTIMA]=s.day
			st[DESTINO]=2 if rancho else 1
			s.prog.somar(TOTAL,1)
			r.ouro=valor
			r.msg="Rancho · +%d ouro e %d rações"%[valor,RACAO] if rancho else "Lúcia · +%d ouro"%valor
		_:
			return erro
	return r

static func validar(st:Dictionary,dia:int) -> bool:
	for chave in st:
		if chave.begins_with("queijaria_") and chave not in [OBRA,INICIO,CESTA,ULTIMA,TOTAL,DESTINO]:
			return false
	if not st.has(OBRA):
		return not (st.has(INICIO) or st.has(CESTA) or st.has(ULTIMA) or st.has(TOTAL) or st.has(DESTINO))
	if not Solo.inteiro(st[OBRA],1,dia):
		return false
	var inicio_min:=int(st[OBRA])
	if st.has(ULTIMA)!=st.has(TOTAL) or st.has(ULTIMA)!=st.has(DESTINO):
		return false
	if st.has(ULTIMA):
		if not Solo.inteiro(st[ULTIMA],inicio_min+NOITES,dia) or not Solo.inteiro(st[DESTINO],1,2):
			return false
		if not Solo.inteiro(st[TOTAL],1,floori(float(st[ULTIMA]-inicio_min)/NOITES)):
			return false
		inicio_min=int(st[ULTIMA])
	if not st.has(INICIO):
		return not st.has(CESTA)
	if not Solo.inteiro(st[INICIO],inicio_min,mini(dia,100000-NOITES)):
		return false
	return not st.has(CESTA) or Solo.inteiro(st[CESTA],int(st[INICIO])+NOITES,dia)
