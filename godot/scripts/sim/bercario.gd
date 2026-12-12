extends RefCounted
## Uma baia reservada por vez. Sem despawn, cronômetro fatal ou cobrança automática.
const G = preload("res://scripts/sim/gado.gd")
const Tx = preload("res://scripts/sim/estoque_tx.gd")
const Solo = preload("res://scripts/sim/manejo_solo.gd")
const INICIO := "bercario_inicio"
const NOITES := "bercario_noites"
const LEITE := "bercario_leite"
const ULTIMA := "bercario_ultima"
const ADULTA := "bercario_adulta"

static func reservado(s: Object) -> bool:
	return s.prog.stats.has(INICIO)

static func ficha(s: Object) -> Dictionary:
	var st: Dictionary = s.prog.stats
	var n := int(st.get(NOITES,0))
	var mamadas := int(st.get(LEITE,0))
	var texto := ""
	var acao := ""
	if reservado(s):
		if n < 7:
			var dica := "A mãe já comeu hoje." if G.alimentada(s.gado[0],s.day) else "Alimente a mãe para avançar."
			texto = "Gestação %d/7 · %s" % [n,dica]
		elif mamadas==5:
			texto = "Amanhã ela sai com a mãe para o pasto."
		else:
			texto = "Bezerra %d/5 · Uma mamada por dia." % mamadas
			if st.get(ULTIMA,0) != s.day:
				if s.inv.get("leite",0)>0:
					acao = "Dar 1 leite"
				else:
					texto = "Bezerra %d/5 · Ordenhe para dar 1 leite." % mamadas
	elif s.gado.size()==1 and G.vagas(s.obras)==2 and not s.entregas.get("zebu",0) and not s.carreira.is_empty():
		var z: Dictionary = s.gado[0]
		texto = "Cria · 8 de afeto, alimento e escova hoje."
		if z.afeto >= 8 and G.alimentada(z,s.day) and z.carinho==s.day:
			texto = "Reservar a baia livre para uma cria?"
			acao = "Iniciar criação"
	return {"texto":texto,"acao":acao}

static func agir(s: Object, acao: String) -> bool:
	if acao=="" or ficha(s).acao!=acao:
		return false
	var st: Dictionary = s.prog.stats
	if not reservado(s):
		st[INICIO] = s.day
		st[NOITES] = 0
		st[LEITE] = 0
		return true
	if not Tx.lotes(s,["inv"],[{"leite":1}],[{}]).ok:
		return false
	st[LEITE] += 1
	st[ULTIMA] = s.day
	return true

static func amanhecer(s: Object) -> void:
	if not reservado(s):
		return
	var st: Dictionary = s.prog.stats
	if st[NOITES]<7:
		if G.alimentada(s.gado[0],s.day-1):
			st[NOITES] += 1
			if st[NOITES]==7:
				s.log.append("aviso:Nasceu uma bezerra! Dê leite em Animais → Zebus.")
	elif st[LEITE]==5:
		var vaga := 1-int(s.gado[0].id)
		s.gado.append(G.novo(vaga,s.day,true))
		s._sincroniza_gado()
		for k in [INICIO,NOITES,LEITE,ULTIMA]:
			st.erase(k)
		st[ADULTA] = s.day
		s.log.append("aviso:%s já acompanha a mãe no pasto." % G.nome(vaga))

static func validar(st: Dictionary, dia: int, carreira: bool, animais: Array, vagas: int, pedidos: int) -> bool:
	for k in st:
		if not k.begins_with("bercario_"):
			continue
		if not carreira or k not in [INICIO,NOITES,LEITE,ULTIMA,ADULTA] or not Solo.inteiro(st[k],0,dia):
			return false
		if k!=ADULTA and not st.has(INICIO):
			return false
	if st.has(ADULTA):
		return st[ADULTA]>=13 and animais.size()==2 and not st.has(INICIO)
	if not st.has(INICIO):
		return true
	if animais.size()!=1 or pedidos!=0 or vagas!=2 or not st.has(NOITES) or not st.has(LEITE):
		return false
	var n := int(st[NOITES])
	var m := int(st[LEITE])
	if st[INICIO]<1 or n>7 or st[INICIO]+n>dia or m>5:
		return false
	if m==0:
		return not st.has(ULTIMA)
	return n==7 and st.get(ULTIMA,0)>=st[INICIO]+6+m and (m<5 or st[ULTIMA]==dia)
