extends RefCounted
## A frente do secador fica sobre a água. O trabalhador permanece no cais.
## Um par de bandejas compartilha a cobertura e recebe só um lote por noite.
const Tx = preload("res://scripts/sim/estoque_tx.gd")
const Solo = preload("res://scripts/sim/manejo_solo.gd")
const ESQ := Vector2i(70,65)
const DIR := Vector2i(71,65)
const BASE := "secador_base"
const TETO := "secador_cobertura"
const LOTE := "secador_lote"
const DATA := "secador_inicio"
const ULTIMO := "secador_ultimo"
const TOTAL := "secador_ciclos"
const CUSTO := {"madeira":2, "pedra":1}
const RECEITAS := {
	"milho":{"codigo":1,"lado":ESQ,"sai":{"milho":1},"entra":{"racao":18},"produto":"18 rações"},
	"laranja":{"codigo":2,"lado":DIR,"sai":{"laranja":1},"entra":{"adubo":2},"produto":"2 adubos"},
}

static func ciclos(s:Object) -> int:
	return int(s.prog.stats.get(TOTAL,0))

static func receita(s:Object) -> String:
	match int(s.prog.stats.get(LOTE,0)):
		1: return "milho"
		2: return "laranja"
	return ""

static func pronto(dia:int,inicio:int)->bool:
	return dia>inicio

static func estado(s:Object) -> String:
	var st:Dictionary=s.prog.stats
	if not st.has(BASE):
		return "inicio"
	if not st.has(TETO):
		return "base"
	if not st.has(LOTE):
		return "livre"
	return "pronto" if pronto(s.day,st[DATA]) else "secando"

static func _acao(s:Object,tipo:String,rotulo:String,dica:String) -> Dictionary:
	# Vincular a ação ao dia e à colheita para recusar inclusive comandos
	# atrasados depois que um novo lote ocupar a mesma bandeja.
	return {"tipo":"secador_"+tipo,"ok":tipo!="info","rotulo":rotulo,
		"detalhe_hud":dica,"dia":s.day,"ciclos":ciclos(s),"lote":receita(s)}

static func contexto(s:Object,c:Vector2i) -> Dictionary:
	if c not in [ESQ,DIR] or s.loc!="fazenda" or s.tool_name()!="mao":
		return {}
	if s.celula()!=c+Vector2i.UP or s.alvo()!=c:
		return {}
	var fase:=estado(s)
	if fase in ["inicio","base"]:
		var base:=fase=="inicio"
		if base and c!=ESQ:
			return _acao(s,"info","Comece pela esquerda","2 madeiras e 1 pedra")
		if not base and c!=DIR:
			return _acao(s,"info","Cubra o lado direito","2 madeiras e 1 pedra")
		if s.inv.get("madeira",0)<2 or s.inv.get("pedra",0)<1:
			return _acao(s,"info","Traga 2 madeiras e 1 pedra","Base do secador" if base else "Cobertura do secador")
		return _acao(s,"base" if base else "cobrir","Assentar a base" if base else "Cobrir o secador","Base · 2 madeiras e 1 pedra" if base else "Cobrir · 2 madeiras e 1 pedra")
	if fase=="livre":
		var id:="milho" if c==ESQ else "laranja"
		var dica:="1 noite · "+String(RECEITAS[id].produto)
		if s.inv.get(id,0)<1:
			return _acao(s,"info","Traga 1 "+id,"Traga 1 "+id+" · "+dica)
		return _acao(s,id,"Secar 1 "+id,"Secar 1 "+id+" · "+dica)
	var lote:Dictionary=RECEITAS[receita(s)]
	if fase=="secando":
		return _acao(s,"info","Secando · volte amanhã",lote.produto+" à esquerda" if lote.lado==ESQ else lote.produto+" à direita")
	if c!=lote.lado:
		return _acao(s,"info","Retire à esquerda" if lote.lado==ESQ else "Retire à direita",lote.produto+(" à esquerda" if lote.lado==ESQ else " à direita"))
	return _acao(s,"recolher","Recolher "+lote.produto,"Recolher "+lote.produto)

static func usar(s:Object,ctx:Dictionary) -> Dictionary:
	var falha:={"tipo":ctx.get("tipo","secador_info"),"ok":false,"motivo":"nada_aqui"}
	if not ctx.get("ok",false) or contexto(s,s.alvo())!=ctx:
		return falha
	var st:Dictionary=s.prog.stats
	var retirar:Dictionary={}
	var receber:Dictionary={}
	var gravar:Dictionary={}
	var resultado:={"tipo":ctx.tipo,"ok":true}
	match ctx.tipo:
		"secador_base","secador_cobrir":
			var base:bool=ctx.tipo=="secador_base"
			retirar=CUSTO
			gravar[BASE if base else TETO]=s.day
			resultado.msg="Base feita · cubra à direita" if base else "Milho à esquerda · laranja à direita"
		"secador_milho","secador_laranja":
			var id:=String(ctx.tipo).trim_prefix("secador_")
			retirar=RECEITAS[id].sai
			gravar[LOTE]=RECEITAS[id].codigo
			gravar[DATA]=s.day
			resultado.msg="Amanhã · "+String(RECEITAS[id].produto)
		"secador_recolher":
			var lote:Dictionary=RECEITAS[receita(s)]
			receber=lote.entra
			gravar[ULTIMO]=s.day
			gravar[TOTAL]=ciclos(s)+1
			resultado.msg="+"+String(lote.produto)+" · bandeja livre"
		_:
			return falha
	# Só alterar a obra ou o lote após a transação integral de estoque e graus.
	var tx:=Tx.lotes(s,["inv"],[retirar],[receber])
	if not tx.ok:
		falha.motivo=tx.motivo
		return falha
	if ctx.tipo=="secador_recolher":
		st.erase(LOTE)
		st.erase(DATA)
	st.merge(gravar,true)
	return resultado

static func validar(st:Dictionary,dia:int) -> bool:
	for k in st:
		if String(k).begins_with("secador_") and k not in [BASE,TETO,LOTE,DATA,ULTIMO,TOTAL]:
			return false
	if st.has(BASE) and not Solo.inteiro(st[BASE],1,dia):
		return false
	if not st.has(TETO):
		return not (st.has(LOTE) or st.has(DATA) or st.has(ULTIMO) or st.has(TOTAL))
	if not st.has(BASE) or not Solo.inteiro(st[TETO],int(st[BASE]),dia):
		return false
	if st.has(TOTAL)!=st.has(ULTIMO) or st.has(DATA)!=st.has(LOTE):
		return false
	var inicio:=int(st[TETO])
	if st.has(TOTAL):
		if not Solo.inteiro(st[ULTIMO],inicio+1,dia):
			return false
		if not Solo.inteiro(st[TOTAL],1,int(st[ULTIMO])-inicio):
			return false
		inicio=int(st[ULTIMO])
	return not st.has(LOTE) or (Solo.inteiro(st[LOTE],1,2) and Solo.inteiro(st[DATA],inicio,dia))
