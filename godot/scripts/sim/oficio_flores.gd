extends RefCounted
## Duas encomendas de Lúcia. O tecido fica na fazenda como peneira.
const T=preload("res://scripts/sim/tramas.gd")
const F=preload("res://scripts/sim/florada.gd")
const BALCAO:=Vector2i(8,7)
const CANTEIROS:={Vector2i(10,8):"hibisco_q0",Vector2i(12,8):"hibisco_q1"}
const BANHO:="oficio_banho"
const FIO:="oficio_fio"
const TELA:="oficio_tela"
const USO:="oficio_uso"
const LOTE:="oficio_lote"
const RETIRADA:="oficio_retirada"

static func fase(s:Object)->String:
	var st:Dictionary=s.prog.stats
	if st.has(USO):
		if st.has(LOTE): return "retirar" if st[LOTE]<s.day else "curar"
		return "repor" if st[RETIRADA]+3<=s.day else "descanso"
	if st.has(TELA): return "instalar"
	if st.has(FIO): return "tecer"
	if st.has(BANHO): return "secar" if st[BANHO]==s.day else "fio"
	if st.has(F.COLHEITA) and T.fase(s)=="fim": return "banho"
	return ""

static func fala(s:Object)->String:
	match fase(s):
		"banho": return "Sua florada chegou! Ponha uma flor no cesto no meio do balcão. Quero tingir uma meada para a nossa vitrine."
		"secar": return "A cor pega durante a noite. Amanhã tire um fio no pandano da costa. Vou deixar a meada na vitrine."
		"fio": return "Viu a cor da vitrine? Falta um fio do pandano da costa. Vamos tecer uma peneira para a sua fazenda."
		"tecer": return "Trance os dois fios no cesto do balcão. O de hibisco marca a borda da peneira."
		"instalar": return "Estique a tela ao lado de casa. O arbusto da esquerda dá adubo, o da direita dá ração. A escolha é definitiva."
		"": return ""
		_: return "Como vai a peneira? Depois da retirada, deixe a trama descansar três dias antes de pôr outra flor."

static func contexto(s:Object,c:Vector2i)->Dictionary:
	if s.tool_name()!="mao": return {}
	var a:=fase(s)
	var st:Dictionary=s.prog.stats
	var texto:=""
	if s.loc=="mercearia" and c==BALCAO and s.lay.sala_aberta(s.loc,s.minute):
		match a:
			"banho": texto="Tingir a vitrine · gastar 1 flor"
			"tecer": texto="Tecer peneira · levar para casa"
			_: return {}
	elif s.loc=="fazenda" and c==T.COSTA and a=="fio":
		texto="Separar fio para a peneira"
	elif s.loc=="fazenda" and c in CANTEIROS:
		var uso:=1 if c.x==10 else 2
		if a!="instalar" and st.get(USO)!=uso: return {}
		var produto:="1 adubo" if uso==1 else "2 rações"
		match a:
			"instalar": texto="Fixar para sempre · "+produto
			"curar": texto="Secando · volte amanhã"
			"retirar": texto="Peneira · retirar "+produto
			"descanso": texto="Repor em %d dia(s)"%(st[RETIRADA]+3-s.day)
			"repor": texto="Secar 1 flor para "+produto
	else: return {}
	return {"tipo":"oficio_flores","acao":a,"ok":true,"alvo":c,"rotulo":texto,"dia":s.day}

static func usar(s:Object,ctx:Dictionary)->Dictionary:
	if ctx.get("tipo")!="oficio_flores" or ctx!=s.contexto() or not s._pe_livre(s.pos):
		return {"ok":false,"tipo":"oficio_flores","motivo":"nada_aqui"}
	var st:Dictionary=s.prog.stats
	var msg:String=ctx.rotulo
	match ctx.acao:
		"banho","repor":
			if not s._gastar("flor"):
				return {"ok":false,"tipo":"oficio_flores","motivo":"sem_flor"}
			if ctx.acao=="banho":
				st[BANHO]=s.day
				msg="Amanhã · fio no pandano da costa"
				T.guiar(s,T.COSTA)
			else:
				st[LOTE]=s.day
				msg="Flor na peneira · volte amanhã"
		"fio":
			st[FIO]=s.day
			s.guia.marcar(s,Vector2i(50,18),"Mercearia","Cesto no balcão · 8 às 20h")
			msg="Tecer no balcão da mercearia"
		"tecer":
			st[TELA]=s.day
			s.guia.marcar(s,Vector2i(11,9),"Peneira","Esquerda adubo · direita ração")
			msg="Junto à casa · adubo ou ração"
		"instalar":
			st[USO]=1 if ctx.alvo.x==10 else 2
			st[LOTE]=s.day
			s.guia.definir(s,"")
			msg="Aparas na peneira · volte amanhã"
		"retirar":
			var horta:bool=st[USO]==1
			if not s._receber("adubo" if horta else "racao",1 if horta else 2):
				return {"ok":false,"tipo":"oficio_flores","motivo":"limite_quantidade"}
			st.erase(LOTE)
			st[RETIRADA]=s.day
			msg=("+1 adubo" if horta else "+2 rações")+" · nova flor em 3 dias"
			if OS.has_feature("android") and OS.is_debug_build(): print("ILHA_VIVA_OFICIO ",msg)
	return {"ok":true,"tipo":"oficio_flores","msg":msg}

static func validar(st:Dictionary,dia:int)->bool:
	if st.has(BANHO) and (not st.has(F.COLHEITA) or st[BANHO]<maxi(2,st.get(T.CAIS,st.get(T.HORTA,dia+1))) or st[BANHO]>dia): return false
	if st.has(FIO) and (st[FIO]<=st.get(BANHO,dia) or st[FIO]>dia): return false
	if st.has(TELA) and (st[TELA]<st.get(FIO,dia+1) or st[TELA]>dia): return false
	if not st.has(USO): return not st.has(LOTE) and not st.has(RETIRADA)
	if not st.has(TELA) or int(st[USO]) not in [1,2]: return false
	if st.has(RETIRADA) and (st[RETIRADA]<=st[TELA] or st[RETIRADA]>dia): return false
	if not st.has(LOTE): return st.has(RETIRADA)
	return st[LOTE]>=maxi(st[TELA],st.get(RETIRADA,-3)+3) and st[LOTE]<=dia
