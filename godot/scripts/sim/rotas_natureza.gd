extends RefCounted
## A planta de sal volta na próxima vazante de outro dia. Nem o relógio
## nem as animações retiram a ponte do mapa.
const Tx=preload("res://scripts/sim/estoque_tx.gd")
const RAMOS=[Vector2i(14,55),Vector2i(6,60)]
const LOJA=Vector2i(47,16)
const ENTREGA="salina_venda"
const CORTES=["salina_leste","salina_oeste"]
const PAGA=96

static func validar(st:Dictionary,dia:int)->bool:
	for k in CORTES+[ENTREGA]:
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
	if s.loc=="fazenda":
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
	return {}

static func acao(s:Object,op:String,titulo:String)->Dictionary:
	return {"tipo":"natureza","op":op,"rotulo":titulo,"ok":true,"alvo":s.alvo(),"dia":s.day}

static func usar(s:Object,ctx:Dictionary)->Dictionary:
	var erro:={"tipo":"natureza","ok":false,"motivo":"nada_aqui"}
	if ctx.get("tipo")!="natureza" or ctx!=s.contexto() or not s._pe_livre(s.pos): return erro
	var st:Dictionary=s.prog.stats
	var msg:=""
	var cheio:={"tipo":"natureza","ok":false,"motivo":"limite_quantidade"}
	match ctx.op:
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
		_: return erro
	return {"tipo":"natureza","ok":true,"msg":msg}
