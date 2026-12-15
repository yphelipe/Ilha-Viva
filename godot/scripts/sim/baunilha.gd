extends RefCounted
## Um par de tutores independentes e uma arca para um lote por vez.
## O relógio é o dia absoluto do save, inclusive no último dia da estação.
const Tx=preload("res://scripts/sim/estoque_tx.gd")
const B=preload("res://scripts/sim/broa.gd")
const FLORES=["orquidea_poente","orquidea_leste"]
const CORTE=["corte_poente","corte_leste"]
const TINA="vagem_escaldada"
const ARCA="vagem_abafada"
const SOL="vagem_estendida"
const PAGO="pedido_orquidea"
const PRECO=900

static func validar(st:Dictionary,dia:int)->bool:
	for k in FLORES+CORTE+[TINA,ARCA,SOL,PAGO,B.AROMA]:
		if st.has(k) and (not Tx.quantidade_valida(st[k]) or st[k]<=0 or st[k]>dia): return false
	if st.has(B.AROMA) and not st.has(B.MEL): return false
	if int(st.has(TINA))+int(st.has(ARCA))+int(st.has(SOL))>1: return false
	for i in 2:
		if st.has(FLORES[i]) and st.has(CORTE[i]): return false
	return true

static func tutor(c:Vector2i)->int:
	if c.y!=16: return -1
	if c.x in [101,102]: return 0
	if c.x in [104,105]: return 1
	return -1

static func mesa(c:Vector2i)->bool:
	return c.y==17 and c.x>=113 and c.x<=114

static func fase(s:Object,i:int)->String:
	var st:Dictionary=s.prog.stats
	if st.get(CORTE[i],0)==s.day: return "repouso"
	if not st.has(FLORES[i]): return "flor"
	return "verde" if st[FLORES[i]]<s.day else "polen"

static func pista(s:Object)->String:
	var st:Dictionary=s.prog.stats
	if s.inv.get("broa_flor",0)>=2: return "Balcão da padaria · entregue o par por 900."
	if st.has(B.AROMA): return "Forno da praça · asse a massa." if not st.has(B.FORNO) else "Retire as broas do forno da praça."
	if st.has(SOL):
		return "Terreiro · recolha a baunilha." if st[SOL]<s.day else "Seque sob a esteira até amanhã."
	if st.has(ARCA):
		return "Estenda no terreiro a leste da casa." if st[ARCA]<s.day else "Aguarde uma noite na arca."
	if st.has(TINA): return "Guarde na arca à direita da tina."
	if s.inv.get("baunilha",0)>0:
		return "Bancada à esquerda antes de assar." if st.has(B.MEL) else "Misture mel à direita do forno."
	if s.inv.get("vagem_verde",0)>0: return "Casa de Cura · escalde na tina (6h–22h)."
	for i in 2:
		if fase(s,i)=="verde": return "Colha as vagens verdes nos tutores."
	if s.day in [st.get(FLORES[0]),st.get(FLORES[1])]: return "Volte aos tutores amanhã para colher."
	if st.get(PAGO)==s.day: return "Pedido entregue. Outra fornada amanhã."
	return "Polinize as flores a sudeste do apiário."

static func contexto(s:Object,c:Vector2i)->Dictionary:
	var st:Dictionary=s.prog.stats
	var op:=""
	var titulo:=""
	if s.loc=="fazenda":
		var i:=tutor(c)
		if i>=0:
			match fase(s,i):
				"repouso": return B.dica("Tutor em descanso","Outra flor se abre amanhã.")
				"flor":
					op="polinizar"
					titulo="Polinizar à mão"
				"polen": return B.dica("Flor polinizada","A vagem estará pronta amanhã.")
				"verde":
					op="colher_vagem"
					titulo="Colher vagem verde"
		elif mesa(c):
			if st.has(SOL) and st[SOL]<s.day:
				op="recolher"
				titulo="Recolher baunilha"
			elif st.has(ARCA) and st[ARCA]<s.day:
				op="estender"
				titulo="Estender sob a esteira"
			else: return B.dica("Terreiro coberto",pista(s))
	elif s.loc=="cura":
		if Rect2i(5,4,3,2).has_point(c):
			if not s.inv.get("vagem_verde",0) or st.has(TINA) or st.has(ARCA) or st.has(SOL):
				return B.dica("Tina · 1 vagem",pista(s))
			op="escaldar"
			titulo="Escaldar 1 vagem"
		elif Rect2i(12,4,3,2).has_point(c):
			if not st.has(TINA): return B.dica("Arca de linho",pista(s))
			op="abafar"
			titulo="Abafar por uma noite"
	elif s.loc=="padaria":
		if c==Vector2i(2,4):
			if not st.has(B.MEL) or st.has(B.AROMA) or st.has(B.FORNO) or not s.inv.get("baunilha",0):
				return B.dica("Broa com baunilha","Junte mel à direita, baunilha aqui e asse 2 fubás.")
			op="perfumar"
			titulo="Misturar 1 baunilha"
		elif c in [Vector2i(9,10),Vector2i(9,11)]:
			if st.get(PAGO)==s.day: return B.dica("Pedido atendido","Aceito outro par amanhã.")
			if s.inv.get("broa_flor",0)<2:
				return B.dica("Pedido · 900 moedas","Duas broas de mel e baunilha. Use as bancadas à direita e à esquerda do forno.")
			op="encomenda"
			titulo="2 broas de baunilha · 900"
	if op=="": return {}
	return {"tipo":"natureza","op":op,"rotulo":titulo,"ok":true,"alvo":c,"dia":s.day}

# Chamado depois de revalidar o alvo e a posição em Natureza.usar.
static func aplicar(s:Object,ctx:Dictionary)->Dictionary:
	var st:Dictionary=s.prog.stats
	var cheio:={"tipo":"natureza","ok":false,"motivo":"limite_quantidade"}
	var msg:=""
	match ctx.op:
		"polinizar":
			var i:=tutor(ctx.alvo)
			st.erase(CORTE[i])
			st[FLORES[i]]=s.day
		"colher_vagem":
			if not s._receber("vagem_verde",1): return cheio
			var i:=tutor(ctx.alvo)
			st.erase(FLORES[i])
			st[CORTE[i]]=s.day
			msg="+1 vagem · "
		"escaldar":
			if not s._gastar("vagem_verde"): return cheio
			st[TINA]=s.day
		"abafar":
			st.erase(TINA)
			st[ARCA]=s.day
		"estender":
			st.erase(ARCA)
			st[SOL]=s.day
		"recolher":
			if not s._receber("baunilha",1): return cheio
			st.erase(SOL)
			s.prog.somar("beneficiou_baunilha",1)
			msg="+1 baunilha · "
		"perfumar":
			if not s._gastar("baunilha"): return cheio
			st[B.AROMA]=s.day
		"encomenda":
			if not s._cabe_ouro(PRECO) or st.get("ouro_vendido",0)>s.MAX_OURO-PRECO: return cheio
			if not s._gastar("broa_flor",2): return cheio
			s.gold+=PRECO
			s.prog.somar("ouro_vendido",PRECO)
			st[PAGO]=s.day
			msg="Pedido entregue · +900 moedas"
		_: return {"tipo":"natureza","ok":false,"motivo":"nada_aqui"}
	if ctx.op!="encomenda": msg+=pista(s)
	if OS.has_feature("android") and OS.is_debug_build(): print("ILHA_VIVA_BAUNILHA ",ctx.op)
	return {"tipo":"natureza","ok":true,"msg":msg}
