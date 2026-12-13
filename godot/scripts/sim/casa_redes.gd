extends RefCounted
## O secador guarda um peixe real até a entrega. Ele não ocupa uma nova
## pilha no inventário e nunca avança pelo número de vezes que abrimos a cena.
const Tx=preload("res://scripts/sim/estoque_tx.gd")
const Solo=preload("res://scripts/sim/manejo_solo.gd")
const Mesa=preload("res://scripts/sim/mesa_mares.gd")
const Mares=preload("res://scripts/sim/feira_mares.gd")
const ALVO:=Vector2i(88,62)
const VENDA:=Vector2i(85,62)
const SECAGEM:=Vector2i(86,62)
const COLETA:=Vector2i(90,62)
const BANCA:=Mares.BANCA
const MATERIAIS:={"madeira":2,"pedra":1}
const BONUS:=24
const ESPECIES:=["bagre","carpa","truta"]
const OBRA:="redes_obra"
const MELHORIA:="redes_melhoria"
const PEIXE:="redes_peixe"
const INICIO:="redes_inicio"
const TOTAL:="redes_total"
const PRIMEIRA:="redes_primeira"
const ULTIMA:="redes_ultima"
const SOBRAS:="redes_sobras"
const VENDIDO:="redes_vendido"

static func estado(s:Object) -> String:
	var st:Dictionary=s.prog.stats
	if not st.has(OBRA):
		return "terreno"
	if st.has(MELHORIA):
		return "ampliada" if s.day>st[MELHORIA] else "ampliando"
	return "aberta" if s.day>st[OBRA] else "obra"

static func lote(s:Object) -> String:
	if not s.prog.stats.has(INICIO):
		return "vazio"
	return "pronto" if s.day>s.prog.stats[INICIO] else "secando"

static func entregas(s:Object) -> int:
	return int(s.prog.stats.get(TOTAL,0))

static func sobras(s:Object) -> int:
	return int(s.prog.stats.get(SOBRAS,0))

static func _acao(tipo:String,rotulo:String,dica:String) -> Dictionary:
	return {"tipo":"redes_"+tipo,"rotulo":rotulo,"detalhe_hud":dica,"ok":tipo!="info"}

static func _obra(s:Object,ampliar:bool) -> Dictionary:
	var rotulo:="Ampliar a Casa das Redes" if ampliar else "Erguer a Casa das Redes"
	if s.inv.get("madeira",0)<2 or s.inv.get("pedra",0)<1:
		return _acao("info",rotulo,"Traga 2 madeiras e 1 pedra")
	return _acao("ampliar" if ampliar else "construir",rotulo,"2 madeiras e 1 pedra · 1 noite")

static func contexto(s:Object,c:Vector2i) -> Dictionary:
	if s.loc!="fazenda" or s.tool_name()!="mao" or c not in [ALVO,VENDA,SECAGEM,COLETA,BANCA]:
		return {}
	# A banca só cede nos intervalos da Feira das Marés. O secador aceita
	# a mesma entrega mesmo com a banca ocupada pelas escolhas do capítulo.
	if c==BANCA and (lote(s)!="pronto" or Mares.estado(s) not in ["inicio","fim"]):
		return {}
	var fase:=estado(s)
	if fase=="terreno":
		return _obra(s,false) if c==ALVO else {}
	if fase=="obra":
		return _acao("info","Bento prepara os apoios","A casa abre amanhã")
	if c==ALVO:
		if fase=="ampliando":
			return _acao("info","Bento monta a prensa","Balcão e secador continuam abertos")
		if fase=="ampliada":
			return _acao("info","A prensa aproveita as sobras","Retire a ração à direita")
		if entregas(s)>0:
			return _obra(s,true)
		return _acao("info","Casa das Redes","Entregue peixe seco para ampliar")
	if c==COLETA:
		if fase!="ampliada":
			return _acao("info","Espaço da prensa","Amplie na entrada da casa")
		if sobras(s)==0:
			return _acao("info","Sem sobras na prensa","Entregue peixe seco à feira")
		return _acao("coletar","Retirar %d de ração"%sobras(s),"Feita das aparas do peixe")
	if c!=VENDA and lote(s)!="vazio":
		if lote(s)=="secando":
			return _acao("info","Peixe no secador coberto","Pronto amanhã, mesmo com chuva")
		var id:String=ESPECIES[int(s.prog.stats[PEIXE])-1]
		var pagar:int=s.preco_base_venda(id)+BONUS
		var entrega:=_acao("entregar","Entregar "+id+" à feira","+%d ouro e 1 adubo"%pagar)
		entrega.ouro=pagar
		entrega.peixe=id
		return entrega
	var peixe:=Mesa.peixe(s)
	if peixe=="":
		return _acao("info","Traga um peixe fresco","Pesque no baixio a oeste")
	var vender:=c==VENDA
	var preco:int=s.valor_item(peixe,1) if vender else s.preco_base_venda(peixe)
	var acao:=_acao("vender","Vender "+peixe+" agora","+%d ouro"%preco) if vender else _acao("secar","Secar "+peixe+" para a feira","+%d ouro e 1 adubo amanhã"%(preco+BONUS))
	acao.peixe=peixe
	acao.ouro=preco
	return acao

static func usar(s:Object,ctx:Dictionary) -> Dictionary:
	var falha:={"ok":false,"tipo":ctx.tipo,"motivo":"limite_quantidade"}
	if not ctx.ok or s.contexto()!=ctx or not s._pe_livre(s.pos):
		falha.motivo="nada_aqui"
		return falha
	var st:Dictionary=s.prog.stats
	var r:={"ok":true,"tipo":ctx.tipo}
	match ctx.tipo:
		"redes_construir","redes_ampliar":
			if not Tx.lotes(s,["inv"],[MATERIAIS],[{}]).ok:
				return falha
			var ampliar:bool=ctx.tipo=="redes_ampliar"
			st[MELHORIA if ampliar else OBRA]=s.day
			r.msg="Prensa pronta amanhã" if ampliar else "Casa das Redes abre amanhã"
		"redes_vender","redes_entregar":
			var venda:bool=ctx.tipo=="redes_vender"
			var valor:int=ctx.ouro
			if not s._cabe_ouro(valor) or int(st.get("ouro_vendido",0))>s.MAX_OURO-valor:
				return falha
			if venda:
				if not s._gastar(ctx.peixe):
					return falha
				if not s.carreira.is_empty():
					s.mercado[ctx.peixe]=mini(Tx.MAX_PILHA,int(s.mercado.get(ctx.peixe,0))+1)
				st[VENDIDO]=s.day
				r.msg="Venda de "+ctx.peixe+" · +%d ouro"%valor
			else:
				if not s._receber("adubo",1):
					return falha
				if not st.has(PRIMEIRA):
					st[PRIMEIRA]=s.day
				st[ULTIMA]=s.day
				st[TOTAL]=entregas(s)+1
				if estado(s)=="ampliada":
					st[SOBRAS]=sobras(s)+1
				st.erase(PEIXE)
				st.erase(INICIO)
				r.msg="Feira · +%d ouro e 1 adubo"%valor
			s.gold+=valor
			s.prog.somar("ouro_vendido",valor)
			r.ouro=valor
		"redes_secar":
			if not s._gastar(ctx.peixe):
				return falha
			st[PEIXE]=ESPECIES.find(ctx.peixe)+1
			st[INICIO]=s.day
			r.msg="Peixe seco amanhã · leve à banca"
		"redes_coletar":
			var quantidade:=sobras(s)
			if not s._receber("racao",quantidade):
				return falha
			st.erase(SOBRAS)
			r.msg="+%d de ração para o bando"%quantidade
		_:
			falha.motivo="nada_aqui"
			return falha
	return r

static func reacao(s:Object,id:String) -> String:
	var st:Dictionary=s.prog.stats
	match id:
		"bento":
			if estado(s)=="obra":
				return "Deixei as tábuas acima da linha da maré. Amanhã a gente já pendura as redes."
			if estado(s)=="ampliando":
				return "Uma volta na manivela e as aparas viram ração. Amanhã te mostro na ponta direita."
		"teo":
			if lote(s)=="secando":
				return "Puxei o toldo do secador. Pode chover à vontade que amanhã o peixe chega seco à feira."
			if st.get(VENDIDO,0)==s.day:
				return "O teu peixe já foi para a panela. Quando tiver tempo, deixa um no secador para a feira."
		"lucia":
			if st.get(ULTIMA,0)==s.day:
				return "Guardei o peixe seco em folhas de bananeira. Sobrou adubo para a tua horta."
			if sobras(s)>0:
				return "Ouvi a prensa girar lá do balcão. Passa na ponta direita do galpão antes de alimentar as galinhas."
	return ""

## Saves anteriores não têm chaves redes_. Obra e secagem contam noites
## pelo calendário, inclusive quando o jogador viaja ou muda de estação.
static func validar(st:Dictionary,dia:int) -> bool:
	for chave in st:
		if chave.begins_with("redes_") and chave not in [OBRA,MELHORIA,PEIXE,INICIO,TOTAL,PRIMEIRA,ULTIMA,SOBRAS,VENDIDO]:
			return false
	if not st.has(OBRA):
		for chave in [MELHORIA,PEIXE,INICIO,TOTAL,PRIMEIRA,ULTIMA,SOBRAS,VENDIDO]:
			if st.has(chave):
				return false
		return true
	if not Solo.inteiro(st[OBRA],1,dia):
		return false
	var abertura:=int(st[OBRA])+1
	if st.has(VENDIDO) and not Solo.inteiro(st[VENDIDO],abertura,dia):
		return false
	if st.has(PEIXE)!=st.has(INICIO):
		return false
	if st.has(INICIO):
		if not Solo.inteiro(st[PEIXE],1,ESPECIES.size()) or not Solo.inteiro(st[INICIO],abertura,dia):
			return false
	if not st.has(TOTAL):
		return not (st.has(PRIMEIRA) or st.has(ULTIMA) or st.has(MELHORIA) or st.has(SOBRAS))
	if not Solo.inteiro(st.get(PRIMEIRA),abertura+1,dia):
		return false
	var primeira:=int(st[PRIMEIRA])
	if not Solo.inteiro(st.get(ULTIMA),primeira,int(st.get(INICIO,dia))):
		return false
	var ultima:=int(st[ULTIMA])
	if not Solo.inteiro(st[TOTAL],1,ultima-primeira+1) or (st[TOTAL]==1)!=(primeira==ultima):
		return false
	if not st.has(MELHORIA):
		return not st.has(SOBRAS)
	if not Solo.inteiro(st[MELHORIA],primeira,dia):
		return false
	if not st.has(SOBRAS):
		return true
	var limite:=mini(int(st[TOTAL])-1,ultima-int(st[MELHORIA]))
	return Solo.inteiro(st[SOBRAS],1,limite)
