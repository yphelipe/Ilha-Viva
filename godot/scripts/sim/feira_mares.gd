extends RefCounted
## A maré muda a atividade no baixio, nunca a colisão da passagem.
const V=preload("res://scripts/sim/viveiro_comunitario.gd")
const Mesa=preload("res://scripts/sim/mesa_mares.gd")
const Tx=preload("res://scripts/sim/estoque_tx.gd")
const Solo=preload("res://scripts/sim/manejo_solo.gd")
const BAIXIO:=Vector2i(59,61)
const BANCA:=Vector2i(66,64)
const MESA:=Vector2i(74,60)
const ABERTURA:="mares_inicio"
const PESCA:="mares_pesca"
const CALDO:="mares_caldo"
const DECISAO:="mares_decisao"
const ESCOLHA:="mares_escolha"
const PRIMEIRO:="mares_primeiro"
const ULTIMO:="mares_ultimo"
const TOTAL:="mares_ciclos"
const MEMORIA:="mares_memoria"
const RODADA:=[ABERTURA,PESCA,CALDO,DECISAO,ESCOLHA]
const HISTORICO:=[PRIMEIRO,ULTIMO,TOTAL,MEMORIA]

static func alta(s:Object) -> bool:
	return int(s.minute)%720<360

static func ciclos(s:Object) -> int:
	return int(s.prog.stats.get(TOTAL,0))

static func escolha(s:Object) -> String:
	var st:Dictionary=s.prog.stats
	return ["","casa","feira"][int(st.get(ESCOLHA,st.get(MEMORIA,0)))]

static func estado(s:Object) -> String:
	var st:Dictionary=s.prog.stats
	if not st.has(ABERTURA):
		return "fim" if st.get(ULTIMO,0)==s.day else "inicio"
	if st.has(DECISAO):
		return "espera" if st[DECISAO]==s.day else "premio"
	if not st.has(PESCA):
		return "pesca"
	if V.estado(s)!="pronto":
		return "mudas"
	# O caldo pode ter sido consumido, guardado ou vendido entre visitas.
	if not st.has(CALDO) or int(s.inv.get("caldo_peixe",0))<1:
		return "cozinha"
	return "escolha"

static func _acao(tipo:String,rotulo:String,dica:String) -> Dictionary:
	return {"tipo":"mares_"+tipo,"rotulo":rotulo,"detalhe_hud":dica,"ok":tipo!="info"}

static func contexto(s:Object,c:Vector2i) -> Dictionary:
	if c not in [BAIXIO,BANCA,MESA] or s.loc!="fazenda" or s.tool_name()!="mao":
		return {}
	var fase:=estado(s)
	# Na alta, o baixio usa a pesca normal com vara, cota, energia e habitat.
	if c==BAIXIO and alta(s):
		return {}
	match fase:
		"inicio":
			if c==BAIXIO and not alta(s):
				return _acao("abrir","Ler as marcas da maré","A vila espera um caldo de peixe")
			return _acao("info","Encontre o baixio a oeste","Maré baixa · 6–12h e 18–24h")
		"pesca":
			if not s.pesca_liberada():
				return _acao("info","Converse com Teo","É preciso uma vara para pescar")
			return _acao("info","Pesque no baixio na alta","12–18h ou após meia-noite")
		"mudas":
			match V.estado(s):
				"fechado":
					return _acao("info","Abra o viveiro a oeste","Comece na travessia do rancho")
				"plantado":
					return _acao("info","Mudas prontas amanhã","Volte à mesa com peixe e ovo")
			return _acao("info","Semeie no viveiro a oeste","Deixe o lote crescer uma noite")
		"cozinha":
			if c==MESA:
				if Mesa.peixe(s)=="":
					return _acao("info","Traga um peixe","Pesque no baixio na alta")
				if s.inv.get("ovo",0)<1:
					return _acao("info","Traga um ovo","Confira o ninho na fazenda")
				return _acao("cozinhar","Preparar caldo da maré","Usa 1 "+Mesa.peixe(s)+" e 1 ovo")
			return _acao("info","Cozinhe na mesa a leste","Leve 1 peixe e 1 ovo")
		"escolha":
			if c==MESA:
				return _acao("reservar","Reservar mudas para casa","Usa o caldo · +2 sementes de nabo")
			if c==BANCA:
				return _acao("abastecer","Servir o caldo e as mudas","Usa o caldo · +1 adubo da vila")
			return _acao("info","Escolha quando quiser","Mesa para casa ou banca para a vila")
		"espera":
			return _acao("info","Volte amanhã à banca","A vila separou sua parte")
		"premio":
			if c==BANCA:
				return _acao("premio","Receber a parte da feira","+3 rações · primeira feira" if ciclos(s)==0 else "+1 ração para o bando")
			return _acao("info","Sua parte está na banca","Entre o baixio e a mesa")
	return _acao("info","Feira encerrada","Amanhã volte na maré baixa")

static func usar(s:Object,ctx:Dictionary) -> Dictionary:
	var st:Dictionary=s.prog.stats
	var falha:={"tipo":ctx.tipo,"ok":false,"motivo":"nada_aqui"}
	if not ctx.ok or contexto(s,s.alvo())!=ctx:
		return falha
	var r:={"tipo":ctx.tipo,"ok":true}
	match ctx.tipo:
		"mares_abrir":
			st[ABERTURA]=s.day
			r.msg="Pesque aqui na alta · 12–18h"
		"mares_cozinhar":
			var preparo:=Mesa.cozinhar(s)
			if not preparo.ok:
				falha.motivo=preparo.motivo
				return falha
			st[CALDO]=s.day
			r.msg="Casa na mesa ou vila na banca"
		"mares_reservar","mares_abastecer":
			var feira:bool=ctx.tipo=="mares_abastecer"
			var itens:={"adubo":1} if feira else {"semente_nabo":2}
			var tx:=Tx.lotes(s,["inv"],[{"caldo_peixe":1}],[itens])
			if not tx.ok:
				falha.motivo=tx.motivo
				return falha
			st.erase(V.PLANTIO)
			if feira:
				if not st.has(V.PRIMEIRA):
					st[V.PRIMEIRA]=s.day
				st[V.ULTIMA]=s.day
				st[V.TOTAL]=V.entregas(s)+1
			st[ESCOLHA]=2 if feira else 1
			st[DECISAO]=s.day
			r.msg="+1 adubo · banca amanhã" if feira else "+2 sementes · banca amanhã"
		"mares_premio":
			var qtd:=3 if ciclos(s)==0 else 1
			if not s._receber("racao",qtd):
				falha.motivo="limite_quantidade"
				return falha
			if not st.has(PRIMEIRO):
				st[PRIMEIRO]=s.day
			st[ULTIMO]=s.day
			st[TOTAL]=ciclos(s)+1
			st[MEMORIA]=st[ESCOLHA]
			for chave in RODADA:
				st.erase(chave)
			r.msg="+3 rações · primeira feira" if qtd==3 else "+1 ração · feira concluída"
		_:
			return falha
	return r

## MM46 e anteriores não possuem chaves mares_. Histórico permanente e
## rodada em andamento são distintos. Nunca liberar o bônus por recarga.
static func validar(st:Dictionary,dia:int) -> bool:
	for chave in st:
		if chave.begins_with("mares_") and chave not in RODADA and chave not in HISTORICO:
			return false
	var inicio:=1
	if st.has(TOTAL):
		if not Solo.inteiro(st.get(PRIMEIRO),3,dia) or not Solo.inteiro(st.get(ULTIMO),int(st[PRIMEIRO]),dia):
			return false
		if not Solo.inteiro(st.get(MEMORIA),1,2) or not st.has(V.ABERTURA):
			return false
		if st[PRIMEIRO] < st[V.ABERTURA]+2:
			return false
		if st[MEMORIA]==2 and (not st.has(V.PRIMEIRA) or st[V.PRIMEIRA]>=st[ULTIMO]):
			return false
		# Separar o reinício e o pagamento por pelo menos duas noites.
		var intervalo:=int(st[ULTIMO])-int(st[PRIMEIRO])
		if not Solo.inteiro(st[TOTAL],1,1+floori(intervalo/2.0)) or (st[TOTAL]==1)!=(intervalo==0):
			return false
		inicio=int(st[ULTIMO])+1
	elif st.has(PRIMEIRO) or st.has(ULTIMO) or st.has(MEMORIA):
		return false
	if st.has(DECISAO)!=st.has(ESCOLHA):
		return false
	var interrompida:=false
	for k in [ABERTURA,PESCA,CALDO,DECISAO]:
		if not st.has(k):
			interrompida=true
			continue
		if interrompida or not Solo.inteiro(st[k],inicio,dia):
			return false
		inicio=int(st[k])
	if st.has(CALDO) and (not st.has(V.ABERTURA) or st[CALDO]<=st[V.ABERTURA]):
		return false
	if st.has(ESCOLHA):
		if not Solo.inteiro(st[ESCOLHA],1,2):
			return false
		if st[ESCOLHA]==2 and (st.get(V.ULTIMA,0)<st[DECISAO] or st.get(V.PRIMEIRA,dia)>st[DECISAO]):
			return false
		if st.get(V.PLANTIO,dia)<st[DECISAO]:
			return false
	return true
