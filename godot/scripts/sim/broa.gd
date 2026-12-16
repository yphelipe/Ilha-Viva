extends RefCounted
## Um lote por posto, entregue por inteiro. O prazo atravessa o sono e a virada do ano.
const Tx=preload("res://scripts/sim/estoque_tx.gd")
const AROMA="massa_baunilha"
const MEL="broa_com_mel"
const FORNO="fornada_praca"
const MOAGEM="moagem_ribeirao"
const PADARIA=[Rect2i(7,4,4,2)]
const MOINHO=[Rect2i(9,5,4,2),Rect2i(18,5,3,1)]
const FEIRA=Vector2i(53,18)

static func agora(s:Object)->int:
	return s.day*1440+s.minute

static func estado(s:Object,chave:String)->int:
	var fim:int=s.prog.stats.get(chave,0)
	return 0 if fim==0 else (1 if agora(s)<fim else 2)

static func validar(st:Dictionary)->bool:
	for chave in [FORNO,MOAGEM]:
		if st.has(chave) and (not Tx.quantidade_valida(st[chave]) or st[chave]==0): return false
	return true

static func dica(titulo:String,msg:String)->Dictionary:
	return {"tipo":"ler","ok":true,"rotulo":titulo,"texto":msg,"faixa":true}

static func contexto(s:Object,c:Vector2i)->Dictionary:
	var op:=""
	var rotulo:=""
	var preco:=0
	var st:Dictionary=s.prog.stats
	if s.loc=="padaria":
		if Rect2i(9,10,5,2).has_point(c) and c!=Vector2i(12,10):
			return dica("Receita de broa","Passe pelo vão. Asse 2 fubás e venda na lateral oeste da feira.")
		if Rect2i(1,4,2,1).has_point(c) or Rect2i(11,4,3,1).has_point(c):
			return dica("Bancada de massa","A moega do Ribeirão transforma 3 milhos em 2 fubás.")
		if not PADARIA[0].has_point(c): return {}
		match estado(s,FORNO):
			0:
				if s.inv.get("fuba",0)<2: return dica("Forno frio","Leve 3 milhos ao Moinho do Ribeirão.")
				op="assar"
				rotulo="Assar com mel · 2 fubás" if st.has(MEL) else "Assar broa · 2 fubás"
				if st.has(AROMA): rotulo="Assar com baunilha · 2 fubás"
			1:
				return dica("Assando · %d min"%(int(st[FORNO])-agora(s)),"Volte quando a broa dourar.")
			2:
				op="tirar"
				rotulo="Retirar 2 broas" if st.has(MEL) else "Retirar broa"
	elif s.loc=="moinho":
		if MOINHO[0].has_point(c):
			if st.has(MOAGEM): return dica("Moega ocupada","Retire os dois sacos de fubá à direita.")
			if s.inv.get("milho",0)<3: return dica("Moega · 3 milhos","Semeie milho na primavera ou verão. A colheita rende fubá.")
			op="moer"
			rotulo="Moer 3 milhos"
		elif MOINHO[1].has_point(c):
			if not st.has(MOAGEM): return dica("Saída de fubá","Coloque 3 milhos na moega no centro.")
			var faltam:int=int(st[MOAGEM])-agora(s)
			if faltam>0: return dica("Moendo · %d min"%faltam,"A roda continua girando mesmo se você sair.")
			op="levar"
			rotulo="Levar 2 fubás"
		else: return {}
	elif s.loc=="fazenda" and c==FEIRA and s.celula()==FEIRA+Vector2i.LEFT and s.inv.get("broa",0)>0:
		if s.lay.objeto_em(c)!="vmesa": return {}
		op="vender"
		preco=s.valor_item("broa",1)
		rotulo="Vender broa · %d"%preco
	else: return {}
	if s.tool_name()!="mao": return dica("Use a mão",rotulo)
	return {"tipo":"broa","op":op,"rotulo":rotulo,"ok":true,"alvo":c,"preco":preco,"qtd":s.inv.get("broa",0)}

static func usar(s:Object,ctx:Dictionary)->Dictionary:
	if ctx.get("tipo")!="broa" or ctx!=s.contexto() or not s._pe_livre(s.pos):
		return {"tipo":"broa","ok":false,"motivo":"nada_aqui"}
	var st:Dictionary=s.prog.stats
	var limite:={"tipo":"broa","ok":false,"motivo":"limite_quantidade"}
	var msg:=""
	match ctx.op:
		"moer":
			if not s._gastar("milho",3): return limite
			st[MOAGEM]=agora(s)+30
			msg="Moendo · retire à direita em 30 min"
		"levar":
			if not s._receber("fuba",2): return limite
			st.erase(MOAGEM)
			msg="Dois fubás · leve à Padaria da Praça"
		"assar":
			if not s._gastar("fuba",2): return limite
			st[FORNO]=agora(s)+60
			msg="Broa no forno · volte em uma hora"
		"tirar":
			var qtd:=2 if st.has(MEL) else 1
			var perfumada:=st.has(AROMA)
			if not s._receber("broa_flor" if perfumada else "broa",qtd): return limite
			st.erase(AROMA)
			if perfumada: s.prog.somar("beneficiou_broa_flor",qtd)
			st.erase(MEL)
			st.erase(FORNO)
			msg="Duas broas com mel!" if qtd==2 else "Broa quente · venda à esquerda da banca"
			if perfumada: msg="Duas broas · entregue à esquerda do balcão"
		"vender":
			var valor:int=ctx.preco
			if valor<=0 or not s._cabe_ouro(valor) or int(st.get("ouro_vendido",0))>s.MAX_OURO-valor: return limite
			if not s._gastar("broa",1): return limite
			s.gold+=valor
			s.mercado.broa=mini(Tx.MAX_PILHA,int(s.mercado.get("broa",0))+1)
			s.prog.somar("ouro_vendido",valor)
			msg="Broa vendida · +%d ouro"%valor
	if OS.has_feature("android") and OS.is_debug_build():
		print("ILHA_VIVA_BROA ",ctx.op," ",s.inv.get("broa",0))
	return {"tipo":"broa","ok":true,"msg":msg}
