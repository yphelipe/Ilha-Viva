extends RefCounted
## As mesmas duas laranjas viajam entre quatro pontos da ilha. Só a triagem
## retira da mochila. Um lote aberto conserva a quantidade mesmo entre safras.
const Solo=preload("res://scripts/sim/manejo_solo.gd")
const Tx=preload("res://scripts/sim/estoque_tx.gd")
const TRIAGEM:=Vector2i(25,4)
const CESTA:=Vector2i(26,4)
const BANCA:=Vector2i(53,18)
const PEDIDO:=Vector2i(55,18)
const LOTE:=2
const RACAO:=2
const ADICIONAL_VAREJO:=6
const ADICIONAL_PEDIDO:=4
const INICIO:="frutos_inicio"
const FASE:="frutos_fase"
const FIM:="frutos_fim"
const MODO:="frutos_modo"
# Datas opcionais na tabela de estatísticas, legíveis por saves da MM49.
const CAFE:="cafe_banca_servido"
const BILHETE:="cafe_banca_bilhete"
const MEIO_DIA:=720
const ENERGIA:=18
const OVOS:=2
const EXTRA_OVOS:=8
enum Etapa { LIVRE, MESA, CESTO, DUAS, UMA }
enum Destino { VAREJO=1, LUCIA }

static func estado(s:Object) -> String:
	match int(s.prog.stats.get(FASE,Etapa.LIVRE)):
		Etapa.MESA: return "mesa"
		Etapa.CESTO: return "cesta"
		Etapa.DUAS, Etapa.UMA: return "exposto"
	return "vendido" if s.prog.stats.get(FIM,0)==s.day else "vazio"

static func estoque(s:Object) -> int:
	match int(s.prog.stats.get(FASE,Etapa.LIVRE)):
		Etapa.DUAS: return LOTE
		Etapa.UMA: return 1
	return 0

static func encomenda(s:Object) -> bool:
	return int(s.prog.stats.get(MODO,0))==Destino.LUCIA

static func _acao(tipo:String,rotulo:String,dica:String) -> Dictionary:
	return {"tipo":"frutos_"+tipo,"ok":tipo!="info","rotulo":rotulo,"detalhe_hud":dica}

## A ponta direita atende a visita até o meio-dia ou até expor outro lote.
## Separar ou transportar o lote seguinte ainda permite aproveitar a visita.
static func cafe_aberto(s:Object) -> bool:
	return s.prog.stats.get(FIM,-1)==s.day-1 and s.minute>=360 and s.minute<MEIO_DIA \
		and not s.prog.stats.has(CAFE) and estoque(s)==0

static func _cafe(s:Object) -> Dictionary:
	var ctx:Dictionary
	if encomenda(s):
		var ganho:=mini(ENERGIA,s.energia_max()-s.energy)
		if ganho<=0:
			return _acao("info","Energia cheia","Guarde a geleia até antes das 12h")
		ctx=_acao("geleia","Provar geleia · +%d energia"%ganho,"Pão da Lúcia · +%d energia até 12h"%ganho)
		ctx.ganho=ganho
		ctx.energia_antes=s.energy
	else:
		var valor:int=s.valor_item("ovo",OVOS)+EXTRA_OVOS
		if not s.prog.stats.has(BILHETE):
			ctx=_acao("bilhete","Ler pedido de Bento","Ler bilhete · 2 ovos por %d ouro"%valor)
		elif s.inv.get("ovo",0)<OVOS:
			return _acao("info","Bento pediu 2 ovos","Busque no ninho antes das 12h")
		else:
			ctx=_acao("ovos","Vender 2 ovos · +%d ouro"%valor,"Confirmar 2 ovos · +%d ouro até 12h"%valor)
		ctx.ouro=valor
	ctx.dia=s.day
	return ctx

static func contexto(s:Object,c:Vector2i) -> Dictionary:
	if s.loc!="fazenda" or s.facing!="cima" or s.tool_name()!="mao":
		return {}
	if c not in [TRIAGEM,CESTA,BANCA,PEDIDO]:
		return {}
	var pomar:=c==TRIAGEM or c==CESTA
	if s.lay.objeto_em(c)!=("triagem_pomar" if pomar else "vmesa"):
		return {}
	var lote:=estado(s)
	if not pomar and cafe_aberto(s):
		if c==PEDIDO:
			return _cafe(s)
		if lote=="vazio":
			return _acao("info","Café à direita até 12h","Geleia à direita até 12h" if encomenda(s) else "Bento à direita · 2 ovos até 12h")
	if lote=="vendido":
		return _acao("info","Banca esgotada","Amanhã cedo tem geleia à direita" if encomenda(s) else "Amanhã cedo traga 2 ovos à direita")
	if lote=="vazio":
		if not pomar:
			return _acao("info","Lúcia pediu 2 laranjas","Separe a cesta ao lado do galinheiro")
		if c==CESTA:
			return _acao("info","Cesta vazia","Separe 2 laranjas à esquerda")
		if s.inv.get("laranja",0)<LOTE:
			return _acao("info","Traga 2 laranjas","Colha no verão e no outono")
		return _acao("triar","Separar 2 laranjas","Separar 2 laranjas · 1 cesta por dia")
	if lote=="mesa":
		if c==CESTA:
			return _acao("levar","Levar a cesta","Exponha à esquerda da cozinha da praça")
		return _acao("info","Cesta pronta","Retire à direita da mesa do pomar")
	if lote=="cesta":
		if c==BANCA:
			return _acao("expor","Expor 2 laranjas","Expor encerra o café à direita" if cafe_aberto(s) else "Venda aqui ou atenda Lúcia à direita")
		return _acao("info","A cesta está com você","Exponha à esquerda da cozinha da praça")
	if pomar:
		return _acao("info","Laranjas na praça","Passe na banca para vender")
	if c==PEDIDO and estoque(s)<LOTE:
		return _acao("info","Lúcia precisa de 2","Venda a última à esquerda")
	var pedido:=c==PEDIDO
	var qtd:=LOTE if pedido else 1
	var valor:int=s.valor_item("laranja",qtd)+(ADICIONAL_PEDIDO if pedido else ADICIONAL_VAREJO)
	var acao:=_acao("entregar","Pedido de Lúcia · 2 laranjas","Lúcia · 2 por %d ouro e %d rações"%[valor,RACAO]) if pedido else _acao("vender","Vender 1 laranja · +%d ouro"%valor,"1 por %d ouro · Lúcia pede as 2 à direita"%valor if estoque(s)==LOTE else "Última laranja · +%d ouro"%valor)
	acao.ouro=valor
	acao.qtd=qtd
	acao.expostas=estoque(s)
	return acao

static func usar(s:Object,ctx:Dictionary) -> Dictionary:
	# Nunca liquidar uma cotação guardada após mudar o alvo ou o estoque.
	if not ctx.get("ok",false) or s.contexto()!=ctx or not s._pe_livre(s.pos):
		return {"ok":false,"tipo":ctx.get("tipo",""),"motivo":"nada_aqui"}
	var st:Dictionary=s.prog.stats
	var falha:={"ok":false,"tipo":ctx.tipo,"motivo":"limite_quantidade"}
	var r:={"ok":true,"tipo":ctx.tipo}
	match ctx.tipo:
		"frutos_geleia":
			s.energy+=ctx.ganho
			st[CAFE]=s.day
			r.ganho=ctx.ganho
			r.msg="Pão com geleia · +%d energia"%ctx.ganho
		"frutos_bilhete":
			st[BILHETE]=s.day
			r.msg="Bento quer 2 ovos · %d ouro até 12h"%ctx.ouro
		"frutos_ovos":
			var preco:int=ctx.ouro
			if not s._cabe_ouro(preco):
				return falha
			for chave in ["ouro_vendido","receita_animal"]:
				if int(st.get(chave,0))>s.MAX_OURO-preco:
					return falha
			if not s._gastar("ovo",OVOS):
				return falha
			if not s.carreira.is_empty():
				s.mercado.ovo=mini(Tx.MAX_PILHA,int(s.mercado.get("ovo",0))+OVOS)
			s.gold+=preco
			s.prog.somar("ouro_vendido",preco)
			s.prog.somar("receita_animal",preco)
			st.erase(BILHETE)
			st[CAFE]=s.day
			r.ouro=preco
			r.msg="Ovos para Bento · +%d ouro"%preco
		"frutos_triar":
			if not s._gastar("laranja",LOTE):
				return falha
			st[INICIO]=s.day
			st[FASE]=Etapa.MESA
			r.msg="2 separadas · pegue a cesta à direita"
		"frutos_levar":
			st[FASE]=Etapa.CESTO
			r.msg="Cesta na mão · siga para a cozinha da praça"
		"frutos_expor":
			st[FASE]=Etapa.DUAS
			r.msg="Esquerda vende · direita atende Lúcia"
		"frutos_vender","frutos_entregar":
			var pedido:bool=ctx.tipo=="frutos_entregar"
			var valor:int=ctx.ouro
			for total in ["ouro_vendido","receita_coleta"]:
				if int(st.get(total,0))>s.MAX_OURO-valor:
					return falha
			if not s._cabe_ouro(valor):
				return falha
			if pedido and not s._receber("racao",RACAO):
				return falha
			if not s.carreira.is_empty():
				s.mercado.laranja=mini(Tx.MAX_PILHA,int(s.mercado.get("laranja",0))+int(ctx.qtd))
			s.gold+=valor
			s.prog.somar("ouro_vendido",valor)
			s.prog.somar("receita_coleta",valor)
			if estoque(s)==ctx.qtd:
				st.erase(INICIO)
				st.erase(FASE)
				st.erase(CAFE)
				st.erase(BILHETE)
				st[FIM]=s.day
				st[MODO]=Destino.LUCIA if pedido else Destino.VAREJO
			else:
				st[FASE]=Etapa.UMA
			r.ouro=valor
			r.msg="Lúcia · +%d ouro e %d rações"%[valor,RACAO] if pedido else "+%d ouro · %s"%[valor,"resta 1 laranja" if estoque(s)>0 else "banca esgotada"]
			if estoque(s)==0:
				r.msg="+%d e 2 rações · geleia amanhã"%valor if pedido else "+%d ouro · amanhã traga 2 ovos"%valor
		_:
			return {"ok":false,"tipo":ctx.tipo,"motivo":"nada_aqui"}
	return r

static func reacao(s:Object,id:String) -> String:
	var lote:=estado(s)
	if id=="bento" and not encomenda(s):
		if s.prog.stats.get(CAFE,0)==s.day:
			return "A primeira omelete grudou na frigideira. A segunda saiu inteira. Ainda bem que você trouxe dois ovos!"
		if cafe_aberto(s):
			return "O pessoal que comprou suas laranjas voltou para o café. Deixei um pedido de dois ovos à direita da banca. Passa lá antes do meio-dia?"
	if id=="lucia":
		if lote=="cesta":
			return "Essa cesta cheira a verão! Ponha as laranjas à esquerda da cozinha. Quero as duas para a geleia."
		if lote=="exposto" and estoque(s)==LOTE:
			return "Separei ração para as suas aves. Se quiser trocar, traga as duas laranjas ao lado direito da banca."
		if lote=="vendido":
			return "Hoje vou tirar a casca fininha, sem a parte branca. A geleia fica mais doce assim." if encomenda(s) else "Vi a última laranja sair da sua banca. Amanhã eu chego mais cedo!"
		if s.prog.stats.get(FIM,-1)==s.day-1:
			if encomenda(s):
				if s.prog.stats.get(CAFE,0)==s.day:
					return "O segredo da geleia de ontem? Uma tirinha de casca no fim. Vi que não sobrou nem uma migalha de pão."
				if cafe_aberto(s):
					return "A geleia de ontem deu dois potes. Deixei pão para você à direita da banca. Passe antes do meio-dia, antes de expor outra cesta."
				return "Passei a manhã etiquetando a geleia de ontem. Guardei o segundo pote para o inverno."
			return "Já vieram perguntar pelas laranjas de ontem. Se tiver mais, a mesa está livre."
	if id=="bento" and lote=="mesa":
		return "Deixei a alça virada para o caminho. É só pegar a cesta no canto direito da mesa do pomar."
	if id=="teo" and estoque(s)==1:
		return "Sabe a última laranja da banca? Um gomo espremido sobre a truta muda o prato inteiro."
	return ""

## O lote e o último fechamento são opcionais e independentes nos saves antigos.
## Um novo lote exige pelo menos uma noite após o fechamento anterior.
static func validar(st:Dictionary,dia:int) -> bool:
	for chave in st:
		if chave.begins_with("frutos_") and chave not in [INICIO,FASE,FIM,MODO]:
			return false
	if st.has(INICIO)!=st.has(FASE) or st.has(FIM)!=st.has(MODO):
		return false
	if st.has(FIM) and (not Solo.inteiro(st[FIM],1,dia) or not Solo.inteiro(st[MODO],Destino.VAREJO,Destino.LUCIA)):
		return false
	if st.has(BILHETE) and (st.has(CAFE) or st.get(MODO,0)!=Destino.VAREJO):
		return false
	for marca in [CAFE,BILHETE]:
		if st.has(marca):
			if not st.has(FIM) or int(st[FIM])>=dia:
				return false
			var manha:=int(st[FIM])+1
			if not Solo.inteiro(st[marca],manha,manha):
				return false
	if not st.has(FASE):
		return true
	return Solo.inteiro(st[INICIO],int(st.get(FIM,0))+1,dia) and Solo.inteiro(st[FASE],Etapa.MESA,Etapa.UMA)
