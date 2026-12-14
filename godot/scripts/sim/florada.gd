extends RefCounted
## Uma florada por vez. Dá para começar de qualquer lado e
## voltar em qualquer data após a abertura, sem perder o trabalho.
const PLACA:=Vector2i(123,53)
const SUL:=Vector2i(120,47)
const NORTE:=Vector2i(112,41)
const PES:={SUL:"cabo_hibisco_120_47",NORTE:"cabo_hibisco_112_41"}
const ORIGEM:="cabo_origem"
const POLEN:="cabo_polen"
const CRUZA:="cabo_cruza"
const COLHEITA:="cabo_colheita"

static func receptor(st:Dictionary)->Vector2i:
	return NORTE if st.get(ORIGEM)==1 else SUL

static func espera(s:Object)->int:
	var st:Dictionary=s.prog.stats
	return maxi(0,int(st.get(COLHEITA,-3))+3-s.day)

static func pista(s:Object)->String:
	var st:Dictionary=s.prog.stats
	if espera(s)>0: return "Nova florada em %d dia(s) · Tramas no quadro da vila"%espera(s)
	if not st.has(POLEN): return "Siga ao norte pelo istmo. Leve pólen entre os hibiscos."
	var lado:="norte" if receptor(st)==NORTE else "sul"
	if not st.has(CRUZA): return "Polinize o hibisco "+lado+" com a mão."
	if st[CRUZA]==s.day: return "O botão do "+lado+" abre amanhã."
	return "Colha a flor do hibisco "+lado+"."

static func contexto(s:Object,c:Vector2i)->Dictionary:
	if s.loc!="fazenda" or s.tool_name()!="mao" or s.lay.objeto_em(c)!=PES.get(c): return {}
	var st:Dictionary=s.prog.stats
	var acao:="polen"
	var texto:="Colher pólen · levar ao outro hibisco"
	if espera(s)>0:
		acao="pausa"
		texto="Nova florada em %d dia(s)"%espera(s)
	elif st.has(POLEN):
		if c!=receptor(st):
			acao="guia"
			texto="Guiar ao hibisco "+("do norte" if c==SUL else "do sul")
		elif not st.has(CRUZA):
			acao="cruzar"
			texto="Polinizar o hibisco à mão"
		elif st[CRUZA]==s.day:
			acao="botao"
			texto="Botões fechados · volte amanhã"
		else:
			acao="colher"
			texto="Colher a florada · 1 flor silvestre"
	return {"tipo":"florada","acao":acao,"ok":true,"alvo":c,"rotulo":texto,"dia":s.day}

static func usar(s:Object,ctx:Dictionary)->Dictionary:
	if ctx.get("tipo")!="florada" or ctx!=s.contexto() or not s._pe_livre(s.pos):
		return {"ok":false,"tipo":"florada","motivo":"nada_aqui"}
	var st:Dictionary=s.prog.stats
	var msg:String=ctx.rotulo
	match ctx.acao:
		"polen":
			st[POLEN]=s.day
			st[ORIGEM]=1 if ctx.alvo==SUL else 2
		"cruzar":
			st[CRUZA]=s.day
			msg="Hibisco polinizado · volte amanhã"
			s.guia.definir(s,"")
		"colher":
			if not s._receber("flor",1):
				return {"ok":false,"tipo":"florada","motivo":"limite_quantidade"}
			st[COLHEITA]=s.day
			for k in [ORIGEM,POLEN,CRUZA]: st.erase(k)
			msg="+1 flor para receitas · volte em 3 dias"
			s.guia.definir(s,"")
	if ctx.acao in ["polen","guia"]:
		var alvo:=receptor(st)
		var nome:="Hibisco norte" if alvo==NORTE else "Hibisco sul"
		s.guia.marcar(s,alvo+Vector2i.DOWN,nome,"Mão para cima · "+nome)
		msg=nome+" · siga a trilha entre as flores"
	return {"ok":true,"tipo":"florada","msg":msg}

static func validar(st:Dictionary,dia:int)->bool:
	var ultima:int=st.get(COLHEITA,-3)
	if st.has(COLHEITA) and (ultima<2 or ultima>dia): return false
	if not st.has(POLEN): return not st.has(ORIGEM) and not st.has(CRUZA)
	if int(st.get(ORIGEM,0)) not in [1,2]: return false
	if st[POLEN]<maxi(1,ultima+3) or st[POLEN]>dia: return false
	return not st.has(CRUZA) or (st[CRUZA]>=st[POLEN] and st[CRUZA]<=dia)
