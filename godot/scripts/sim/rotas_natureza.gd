extends RefCounted
const R=preload("res://scripts/sim/rota_mudas.gd")
## A planta de sal volta na próxima vazante de outro dia. Nem o relógio
## nem as animações retiram a ponte do mapa.
const V=preload("res://scripts/sim/baunilha.gd")
const Tx=preload("res://scripts/sim/estoque_tx.gd")
const Broa=preload("res://scripts/sim/broa.gd")
const VISTA="vista_urze"
const CAIXAS=["poente_urze","nascente_urze"]
const FILTRO="mel_filtrado"
const RAMOS=[Vector2i(14,55),Vector2i(6,60)]
const LOJA=Vector2i(47,16)
const ENTREGA="salina_venda"
const CORTES=["salina_leste","salina_oeste"]
const PAGA=96

static func validar(st:Dictionary,dia:int)->bool:
	if not R.validar(st,dia) or not V.validar(st,dia): return false
	if st.has(FILTRO) and (not Tx.quantidade_valida(st[FILTRO]) or st[FILTRO]<=0 or st[FILTRO]>(dia+2)*1440): return false
	if not st.has(VISTA) and (st.has(FILTRO) or st.has(CAIXAS[0]) or st.has(CAIXAS[1])): return false
	for k in CORTES+CAIXAS+[ENTREGA,VISTA,Broa.MEL]:
		if st.has(k) and (not Tx.quantidade_valida(st[k]) or st[k]<=0 or st[k]>dia): return false
	return true

static func livre(s:Object,i:int)->bool:
	return s.prog.stats.get(CORTES[i],0)!=s.day

static func dica(t:String,corpo:String)->Dictionary:
	return {"tipo":"ler","rotulo":t,"texto":corpo,"ok":true,"faixa":true}

static func pedido(s:Object)->String:
	if s.prog.stats.get(ENTREGA,0)==s.day: return "Lúcia recebeu os ramos. Novo pedido amanhã."
	if s.inv.get("salicornia",0)>=2: return "Leve 2 ramos à sacaria de Lúcia, das 8h às 20h."
	var falta:="Raízes da Foz" if livre(s,0) else "Banco da salicórnia"
	if not livre(s,0) and not livre(s,1): return "A salicórnia rebrota amanhã."
	return falta+" · colha das 6h às 12h ou das 18h às 24h."

static func contexto(s:Object,c:Vector2i)->Dictionary:
	if s.tool_name()!="mao": return {}
	if s.loc in R.SALAS: return R.contexto(s,c)
	var encosta:=V.contexto(s,c)
	if not encosta.is_empty(): return encosta
	if s.loc=="fazenda":
		var caixa:=indice(c)
		if c.y==14 and c.x in [87,88,89]:
			if not s.prog.stats.has(VISTA): return acao(s,"vista","Observar a florada")
			return dica("Mirante da Mata",trilha(s))
		if caixa>=0:
			if not s.prog.stats.has(VISTA): return dica("Colmeia","Observe a florada no mirante ao sul.")
			match fase(s,caixa):
				0: return acao(s,"quadro","Instalar quadro")
				1: return dica("Abelhas em trabalho",trilha(s))
				2: return acao(s,"favo","Colher favo")
		var i:=RAMOS.find(c)
		if i>=0:
			if not livre(s,i): return dica("Raiz preservada",pedido(s))
			if s.Mares.alta(s): return dica("Maré cheia",pedido(s))
			return acao(s,"cortar","Cortar salicórnia")
		if c==LOJA:
			if not s.lay.sala_aberta("mercearia",s.minute): return dica("Sacaria · 8h–20h",pedido(s))
			if s.inv.get("salicornia",0)<2 or s.prog.stats.get(ENTREGA,0)==s.day:
				return dica("Lúcia · salicórnia","Preciso de dois ramos para a conserva. Vá a oeste da Foz. "+pedido(s))
			return acao(s,"entregar","2 ramos · 96 moedas")
	elif s.loc=="apiario":
		if Rect2i(3,4,3,2).has_point(c):
			if s.inv.get("favo_serra",0)>=2 and not s.prog.stats.has(FILTRO):
				return acao(s,"extrair","Extrair · 2 favos")
			return dica("Centrífuga",trilha(s))
		if Rect2i(11,5,3,1).has_point(c):
			if Broa.estado(s,FILTRO)==2: return acao(s,"envasar","Envasar mel")
			return dica("Filtro de linho",trilha(s))
	elif s.loc=="padaria" and c==Vector2i(12,4):
		if s.prog.stats.has(Broa.MEL): return dica("Massa com mel",trilha(s))
		if s.inv.get("mel_serra",0)>0:
			if s.prog.stats.has(Broa.FORNO): return dica("Forno ocupado","Retire a broa antes de misturar o mel.")
			return acao(s,"adoçar","1 mel · assar em dobro")
	return {}

static func indice(c:Vector2i)->int:
	if c.y==11:
		if c.x in [88,89]: return 0
		if c.x in [92,93]: return 1
	return -1

static func alvo(c:Vector2i)->bool:
	return V.tutor(c)>=0 or V.mesa(c) or c==LOJA or c in RAMOS or indice(c)>=0 or (c.y==14 and c.x in [87,88,89])

static func fase(s:Object,i:int)->int:
	var dia:int=s.prog.stats.get(CAIXAS[i],0)
	return 0 if dia==0 else (1 if dia==s.day else 2)

static func trilha(s:Object)->String:
	var st:Dictionary=s.prog.stats
	if not st.has(VISTA): return "Veja a florada no Mirante da Mata."
	if st.has(Broa.MEL): return "Forno da praça · 2 fubás rendem 2 broas."
	if st.has(FILTRO):
		var faltam:int=st[FILTRO]-Broa.agora(s)
		if faltam>0: return "Filtrando · %d min. Volte ao envase à direita."%faltam
		return "Envase o mel na ala direita da casa."
	if s.inv.get("mel_serra",0)>0: return "Junte o mel à massa à direita do forno."
	if s.inv.get("favo_serra",0)>=2: return "Leve 2 favos à centrífuga a leste · 6h–22h."
	var caixas:=[fase(s,0),fase(s,1)]
	if 2 in caixas: return "Colha os favos maduros nas caixas."
	if 0 in caixas: return "Instale quadros nas duas caixas ao norte."
	return "Os favos amadurecem após dormir."

static func acao(s:Object,op:String,titulo:String)->Dictionary:
	return {"tipo":"natureza","op":op,"rotulo":titulo,"ok":true,"alvo":s.alvo(),"dia":s.day}

static func usar(s:Object,ctx:Dictionary)->Dictionary:
	var erro:={"tipo":"natureza","ok":false,"motivo":"nada_aqui"}
	if ctx.get("tipo")!="natureza" or ctx!=s.contexto() or not s._pe_livre(s.pos): return erro
	if s.loc in R.SALAS: return R.aplicar(s,ctx)
	var st:Dictionary=s.prog.stats
	var msg:=""
	var cheio:={"tipo":"natureza","ok":false,"motivo":"limite_quantidade"}
	match ctx.op:
		"vista":
			st[VISTA]=s.day
			msg="Urze em flor! "+trilha(s)
		"quadro":
			st[CAIXAS[indice(ctx.alvo)]]=s.day
			msg="Quadro colocado · "+trilha(s)
		"favo":
			if not s._receber("favo_serra",1): return cheio
			st.erase(CAIXAS[indice(ctx.alvo)])
			msg="+1 favo · "+trilha(s)
		"extrair":
			if not s._gastar("favo_serra",2): return erro
			st[FILTRO]=Broa.agora(s)+30
			msg=trilha(s)
		"envasar":
			if not s._receber("mel_serra",1): return cheio
			st.erase(FILTRO)
			msg="+1 mel · "+trilha(s)
		"adoçar":
			if not s._gastar("mel_serra",1): return erro
			st[Broa.MEL]=s.day
			msg=trilha(s)
		"cortar":
			if not s._receber("salicornia",1): return cheio
			st[CORTES[RAMOS.find(ctx.alvo)]]=s.day
			msg="+1 salicórnia · "+pedido(s)
		"entregar":
			if not s._cabe_ouro(PAGA): return cheio
			if not s._gastar("salicornia",2): return erro
			st[ENTREGA]=s.day
			s.gold+=PAGA
			msg="Lúcia · Uma pitada de mar! +96 moedas"
		_: return V.aplicar(s,ctx)
	if OS.has_feature("android") and OS.is_debug_build():
		print("ILHA_VIVA_NATUREZA ",ctx.op," ",s.inv.get("salicornia",0)," ",s.inv.get("mel_serra",0))
	return {"tipo":"natureza","ok":true,"msg":msg}
