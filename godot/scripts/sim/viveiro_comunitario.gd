extends RefCounted
## O canteiro é comunitário. A encomenda continua aberta se o jogador levar
## este lote para casa. Não depende do viveiro de peixes nem do posto de Soa.
const TRAVESSIA := Vector2i(37,57)
const CANTEIRO := Vector2i(27,64)
const ENTREGAS := Vector2i(33,64)
const ABERTURA := "horto_abertura"
const PLANTIO := "horto_plantio"
const PRIMEIRA := "horto_primeira"
const TOTAL := "horto_entregas"
const ULTIMA := "horto_ultima"
const Solo = preload("res://scripts/sim/manejo_solo.gd")

static func estado(s:Object) -> String:
	var st:Dictionary=s.prog.stats
	if not st.has(ABERTURA):
		return "fechado"
	if not st.has(PLANTIO):
		return "aberto"
	return "pronto" if s.day>st[PLANTIO] else "plantado"

static func entregas(s:Object) -> int:
	return int(s.prog.stats.get(TOTAL,0))

static func contexto(s:Object,c:Vector2i) -> Dictionary:
	if c not in [TRAVESSIA,CANTEIRO,ENTREGAS] or s.loc!="fazenda" or s.tool_name()!="mao":
		return {}
	var fase:=estado(s)
	var info:={"tipo":"viveiro_info","ok":false,"rotulo":"Abra o viveiro na travessia"}
	if fase=="fechado":
		if c==TRAVESSIA:
			return {"tipo":"viveiro_abrir","ok":true,"rotulo":"Abrir o viveiro comunitário"}
		return info
	if fase=="pronto":
		if c==CANTEIRO:
			return {"tipo":"viveiro_levar","ok":true,"rotulo":"Levar 2 mudas de nabo","detalhe_hud":"Ou entregue à vila a leste"}
		if c==ENTREGAS:
			return {"tipo":"viveiro_entregar","ok":true,"rotulo":"Entregar à vila · +1 adubo","detalhe_hud":"Usa as mudas do canteiro"}
		info.rotulo="Mudas prontas no canteiro"
	elif fase=="plantado":
		info.rotulo="Mudas prontas amanhã"
	elif c==CANTEIRO:
		return {"tipo":"viveiro_plantar","ok":true,"rotulo":"Semear nabo · 1 noite","detalhe_hud":"Sementes da comunidade"}
	else:
		info.rotulo="A vila pede mudas de nabo"
		info.detalhe_hud="Semeie no canteiro a oeste"
	return info

static func usar(s:Object,ctx:Dictionary) -> Dictionary:
	var st:Dictionary=s.prog.stats
	# Um toque antigo não pode reaplicar o mesmo pedido depois da retirada.
	if not ctx.get("ok",false) or contexto(s,s.alvo())!=ctx:
		return {"ok":false,"tipo":ctx.get("tipo","viveiro_info"),"motivo":"nada_aqui"}
	var resposta:={"ok":true,"tipo":ctx.tipo}
	match ctx.tipo:
		"viveiro_abrir":
			st[ABERTURA]=s.day
			resposta.msg="Viveiro aberto · canteiro a oeste"
		"viveiro_plantar":
			st[PLANTIO]=s.day
			resposta.msg="Nabo semeado · volte amanhã"
		"viveiro_entregar","viveiro_levar":
			var vila:bool=ctx.tipo=="viveiro_entregar"
			if not s._receber("adubo" if vila else "semente_nabo",1 if vila else 2):
				return {"ok":false,"tipo":ctx.tipo,"motivo":"limite_quantidade"}
			st.erase(PLANTIO)
			if vila:
				if not st.has(PRIMEIRA):
					st[PRIMEIRA]=s.day
				st[ULTIMA]=s.day
				st[TOTAL]=entregas(s)+1
			resposta.msg="Mudas entregues · +1 adubo" if vila else "+2 sementes de nabo para casa"
		_:
			return {"ok":false,"tipo":ctx.tipo,"motivo":"nada_aqui"}
	return resposta

## Saves anteriores não têm as chaves do horto. O pedido em aberto é
## permanente desde a primeira visita. Só um lote pode amadurecer por noite.
static func validar(st:Dictionary,dia:int) -> bool:
	for k in st:
		if k.begins_with("horto_") and k not in [ABERTURA,PLANTIO,PRIMEIRA,ULTIMA,TOTAL]:
			return false
	if not st.has(ABERTURA):
		return not (st.has(PLANTIO) or st.has(PRIMEIRA) or st.has(ULTIMA) or st.has(TOTAL))
	if not Solo.inteiro(st[ABERTURA],1,dia):
		return false
	var inicio:=int(st[ABERTURA])
	if st.has(TOTAL):
		if not Solo.inteiro(st.get(PRIMEIRA),inicio+1,dia):
			return false
		var primeira:=int(st[PRIMEIRA])
		if not Solo.inteiro(st.get(ULTIMA),primeira,dia):
			return false
		inicio=int(st[ULTIMA])
		if not Solo.inteiro(st[TOTAL],1,inicio-primeira+1):
			return false
		if (st[TOTAL]==1)!=(primeira==inicio):
			return false
	elif st.has(PRIMEIRA) or st.has(ULTIMA):
		return false
	return not st.has(PLANTIO) or Solo.inteiro(st[PLANTIO],inicio,dia)
