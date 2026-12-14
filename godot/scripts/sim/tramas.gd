extends RefCounted
## Encomendas únicas. Pétalas, tintura e fibra são etapas de um mesmo
## trabalho, sem criar itens negociáveis ou concorrer com a banca de frutas.
const Mares=preload("res://scripts/sim/feira_mares.gd")
const POMAR:=Vector2i(16,39)
const VILA:=Vector2i(47,19)
const COSTA:=Vector2i(72,60)
const PLANTAS:={POMAR:"vs_baixo_16_39",VILA:"hibisco_v1",COSTA:"mares_pandano_72_60"}
const NOMES:={POMAR:"Hibisco do pomar",VILA:"Vaso da vila",COSTA:"Pandano da costa"}
const PETALAS:="trama_petalas"
const TINTA:="trama_tinta"
const FIBRA:="trama_fibra"
const MOLHADA:="trama_molhada"
const VARAL:="trama_varal"
const CESTO:="trama_cesto"
const HORTA:="trama_horta"
const CAIS:="trama_cais"

static func fase(s:Object)->String:
	var st:Dictionary=s.prog.stats
	if st.has(HORTA) or st.has(CAIS): return "fim"
	if st.has(CESTO): return "entrega"
	if st.has(VARAL): return "espera" if st[VARAL]==s.day else "tecer"
	if st.has(FIBRA): return "estender" if st.has(MOLHADA) else "tecer"
	if st.has(TINTA): return "folhas"
	if st.has(PETALAS): return "tingir"
	return "flores"

static func proximo(s:Object)->Vector2i:
	match fase(s):
		"flores","entrega": return POMAR
		"folhas": return COSTA
		"fim": return Vector2i(-1,-1)
		_: return VILA

static func pista(s:Object)->String:
	match fase(s):
		"flores": return "Junte pétalas caídas no hibisco do pomar do sul."
		"tingir": return "Leve as pétalas ao vaso em frente à mercearia."
		"folhas": return "Junte folhas no pandano a oeste da mesa da maré."
		"estender": return "Estenda a fibra úmida junto ao vaso da vila."
		"espera": return "A fibra seca durante a noite. Volte ao vaso amanhã."
		"tecer": return "Trance as folhas com a faixa tingida junto ao vaso da vila."
		"entrega": return "Um cesto, dois usos. Escolha onde entregar."
		_: return "Cesto de mudas no pomar." if s.prog.stats.has(HORTA) else "Cesto de pesca na costa."

static func guiar(s:Object,c:Vector2i):
	if c in PLANTAS:
		s.guia.marcar(s,c+Vector2i.DOWN,NOMES[c],"Mão para cima · "+NOMES[c])

static func contexto(s:Object,c:Vector2i)->Dictionary:
	if c not in PLANTAS or s.loc!="fazenda" or s.tool_name()!="mao" or s.lay.objeto_em(c)!=PLANTAS[c]:
		return {}
	var etapa:=fase(s)
	var acao:="guia"
	var texto:="Tramas · guiar até o próximo ponto"
	if etapa=="fim":
		return {}
	if etapa=="entrega":
		if c==POMAR:
			acao="horta"
			texto="Cesto de mudas · receber 1 adubo"
		elif c==COSTA:
			acao="cais"
			texto="Cesto de pesca · 1 semente de mandioca"
		else:
			texto="Guiar ao pomar · ou volte ao pandano"
	elif c==proximo(s):
		acao=etapa
		match etapa:
			"flores": texto="Juntar pétalas caídas · Tramas"
			"tingir": texto="Tingir a faixa · 1 semente de milho"
			"folhas": texto="Recolher folhas úmidas · maré alta" if Mares.alta(s) else "Recolher folhas secas · maré baixa"
			"estender": texto="Estender as fibras até amanhã"
			"espera": texto="Fibra no varal · volte amanhã"
			"tecer": texto="Trançar o cesto de pandano"
	return {"tipo":"trama","ok":true,"rotulo":texto,"acao":acao,"etapa":etapa,"alvo":c,"dia":s.day}

static func usar(s:Object,ctx:Dictionary)->Dictionary:
	if ctx.get("tipo")!="trama" or s.contexto()!=ctx or not s._pe_livre(s.pos):
		return {"ok":false,"tipo":"trama","motivo":"nada_aqui"}
	var st:Dictionary=s.prog.stats
	var resposta:={"ok":true,"tipo":"trama"}
	var item:String={"tingir":"semente_milho","horta":"adubo","cais":"semente_mandioca"}.get(ctx.acao,"")
	if item!="" and not s._receber(item,1):
		return {"ok":false,"tipo":"trama","motivo":"limite_quantidade"}
	match ctx.acao:
		"flores": st[PETALAS]=s.day
		"tingir":
			st[TINTA]=s.day
			resposta.msg="+1 semente de milho · procure o pandano"
		"folhas":
			st[FIBRA]=s.day
			if Mares.alta(s): st[MOLHADA]=s.day
		"estender": st[VARAL]=s.day
		"tecer":
			st[CESTO]=s.day
			resposta.msg="Pomar · adubo ou costa · semente de mandioca"
		"horta":
			st[HORTA]=s.day
			resposta.msg="Cesto para as mudas · +1 adubo"
		"cais":
			st[CAIS]=s.day
			resposta.msg="Cesto para a pesca · +1 semente de mandioca"
	if not resposta.has("msg"): resposta.msg=pista(s)
	if fase(s) in ["fim","espera"]:
		s.guia.definir(s,"")
	else:
		guiar(s,proximo(s))
	return resposta

## Progresso.validar já exige números inteiros. Recusar datas futuras,
## atalhos, segunda entrega e secagem sem pernoite antes de abrir o slot.
static func validar(st:Dictionary,dia:int)->bool:
	if st.has(HORTA) and st.has(CAIS): return false
	if st.has(MOLHADA) and st[MOLHADA]!=st.get(FIBRA,0): return false
	if st.has(VARAL) and not st.has(MOLHADA): return false
	var cadeia:=[PETALAS,TINTA,FIBRA]
	if st.has(MOLHADA): cadeia.append(VARAL)
	cadeia.append_array([CESTO,HORTA if st.has(HORTA) else CAIS])
	var minimo:=1
	for chave in cadeia:
		if not st.has(chave):
			minimo=dia+1
		else:
			if st[chave]<minimo or st[chave]>dia: return false
			minimo=int(st[chave])+int(chave==VARAL)
	return not st.has(MOLHADA) or st.has(FIBRA)
