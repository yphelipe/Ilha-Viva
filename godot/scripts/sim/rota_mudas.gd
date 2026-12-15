extends RefCounted
## Uma estaca por tabuleiro. O entreposto guarda o vaso até o produtor
## decidir entre colher para a encomenda ou continuar vendendo na vila.
const Tx=preload("res://scripts/sim/estoque_tx.gd")
const Horto=preload("res://scripts/sim/viveiro_comunitario.gd")
const CORTE="muda_corte"
const REGA="muda_rega"
const PESO="muda_peso"
const ENVIO="muda_envio"
const PRIMEIRA="muda_primeira"
const COMENTARIO="muda_comentario"
const PRECO=165
const SALAS=["estufim","entreposto"]

static func validar(st:Dictionary,dia:int)->bool:
	for k in [CORTE,REGA,PESO,ENVIO,PRIMEIRA,COMENTARIO]:
		if not st.has(k): continue
		if not Tx.quantidade_valida(st[k]) or st[k]<=0 or st[k]>dia: return false
		if not st.has(Horto.ABERTURA) or st[k]<st[Horto.ABERTURA]: return false
	if st.has(REGA) and (not st.has(CORTE) or st[REGA]<st[CORTE]): return false
	if st.has(PESO) and st[PESO]<=st.get(ENVIO,0): return false
	if st.has(PRIMEIRA) and st[PRIMEIRA]>st.get(ENVIO,0): return false
	if st.has(COMENTARIO) and (not st.has(ENVIO) or st[COMENTARIO]<=st.get(PRIMEIRA,st[ENVIO])): return false
	return true

# Saves da primeira revisão só conheciam a última remessa.
static func vaso(s:Object)->bool:
	var st:Dictionary=s.prog.stats
	return st.has(ENVIO) and s.day>st.get(PRIMEIRA,st[ENVIO])

static func pista(s:Object)->String:
	var st:Dictionary=s.prog.stats
	if not st.has(Horto.ABERTURA): return "Abra o viveiro na Travessia do Rancho."
	if st.has(PESO):
		if s.loc=="entreposto": return "Despacho à direita · leve 1 nabo por %d moedas."%PRECO
		return "Reserva no Entreposto da Mata · 6h–22h · 1 nabo por %d moedas."%PRECO
	if s.inv.get("muda_salina",0)>0:
		if st.get(ENVIO,0)==s.day: return "A próxima pesagem abre amanhã."
		return "Pese a muda no Entreposto da Mata."
	if st.has(REGA):
		return "Enraizando · volte amanhã." if st[REGA]==s.day else "Busque a muda na mesa da Casa das Mudas."
	if st.has(CORTE): return "Regue na cisterna à direita."
	if s.inv.get("salicornia",0)>0: return "Plante 1 ramo na Casa das Mudas."
	if st.get(ENVIO,0)==s.day: return "Remessa recebida · novo pedido amanhã."
	return "Colha salicórnia na Foz na maré baixa."

static func contexto(s:Object,c:Vector2i)->Dictionary:
	var st:Dictionary=s.prog.stats
	var op:=""
	var titulo:=""
	if s.loc=="estufim":
		if Rect2i(3,5,3,2).has_point(c):
			titulo="Mesa de estaquia"
			if st.has(REGA) and st[REGA]<s.day:
				op="enraizada"
				titulo="Levar muda de salicórnia"
			elif st.has(Horto.ABERTURA) and not st.has(CORTE) and s.inv.get("salicornia",0)>0:
				op="estaquia"
				titulo="Plantar 1 salicórnia"
		elif Rect2i(13,4,2,2).has_point(c):
			titulo="Cisterna"
			if st.has(CORTE) and not st.has(REGA):
				op="irrigar"
				titulo="Regar a estaca"
	elif s.loc=="entreposto":
		if Rect2i(4,3,3,2).has_point(c):
			titulo="Balança de mudas"
			if st.has(Horto.ABERTURA) and not st.has(PESO) and st.get(ENVIO,0)!=s.day and s.inv.get("muda_salina",0)>0:
				op="pesar"
				titulo="Reservar 1 muda para a vila"
		elif Rect2i(14,6,3,2).has_point(c):
			titulo="Balcão de despacho"
			if st.has(PESO) and s.inv.get("nabo",0)>0:
				op="expedir"
				titulo="Muda + 1 nabo · +165 moedas"
	if titulo=="": return {}
	if op=="": return {"tipo":"ler","rotulo":titulo,"texto":pista(s),"ok":true,"faixa":true}
	return {"tipo":"natureza","op":op,"rotulo":titulo,"ok":true,"alvo":c,"dia":s.day}

# O despachante da natureza já conferiu alvo, dia, mão e posição livre.
static func aplicar(s:Object,ctx:Dictionary)->Dictionary:
	var st:Dictionary=s.prog.stats
	var cheio:={"tipo":"natureza","ok":false,"motivo":"limite_quantidade"}
	var msg:=""
	match ctx.op:
		"estaquia":
			if not s._gastar("salicornia",1): return cheio
			st[CORTE]=s.day
			msg="Estaca plantada. Regue na ala direita."
		"irrigar":
			st[REGA]=s.day
			msg="Terra úmida · volte à mesa amanhã."
		"enraizada":
			if not s._receber("muda_salina",1): return cheio
			st.erase(CORTE)
			st.erase(REGA)
			msg="+1 muda · "+pista(s)
		"pesar":
			if not s._gastar("muda_salina",1): return cheio
			st[PESO]=s.day
			msg="Muda pesada · junte 1 nabo no despacho."
		"expedir":
			if not s._cabe_ouro(PRECO) or not s._gastar("nabo",1): return cheio
			st.erase(PESO)
			if not st.has(PRIMEIRA): st[PRIMEIRA]=st.get(ENVIO,s.day)
			st[ENVIO]=s.day
			s.gold+=PRECO
			msg="Lúcia · Nabo para a sopa e muda para o quintal! +165"
		_: return {"tipo":"natureza","ok":false,"motivo":"nada_aqui"}
	if OS.has_feature("android") and OS.is_debug_build():
		print("ILHA_VIVA_MUDAS_ATO ",ctx.op," ",s.avatar," ",s.celula()," ",s.gold," ",s.inv.get("nabo",0))
	return {"tipo":"natureza","ok":true,"msg":msg}
