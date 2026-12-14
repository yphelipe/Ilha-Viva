extends RefCounted
## As fibras pertencem ao pedido, como a faixa de tintura. A troca usa a mochila.
const Secador=preload("res://scripts/sim/secador.gd")
const MARCOS:=["fibra_pedido","fibra_corte","fibra_tendal","fibra_seca","fibra_aula","fibra_faixa"]
const ULTIMA:="fibra_ultima"
const TOTAL:="fibra_total"
const JUNCO:=Vector2i(80,49)
enum {CONVITE, CORTAR, PENDURAR, MOLHADA, RETIRAR, AULA, REPOUSO, TRANCAR, TROCAR, AMANHA}
const DICAS:=["Fale com Kanto na Tinturaria","Juncal · colha as hastes","Galpão · pendure no tendal",
	"Fibra úmida · volte amanhã","Galpão · retire a fibra dourada","Leve a fibra seca a Bako",
	"Deixe a trança firmar até amanhã","Casa de trançado · use a bancada","Entregue a faixa a Kanto","Kanto volta a pedir amanhã"]

static func fase(s:Object)->int:
	var st:Dictionary=s.prog.stats
	if st.get(ULTIMA)==s.day: return AMANHA
	if st.has(MARCOS[5]): return TROCAR
	if st.has(MARCOS[4]): return TRANCAR if s.day>st[MARCOS[4]] else REPOUSO
	if st.has(MARCOS[3]): return AULA
	if st.has(MARCOS[2]): return RETIRAR if Secador.pronto(s.day,st[MARCOS[2]]) else MOLHADA
	if st.has(MARCOS[1]): return PENDURAR
	return CORTAR if st.has(MARCOS[0]) else CONVITE

static func pista(s:Object)->String:
	return DICAS[fase(s)]

static func fala(s:Object)->String:
	match fase(s):
		AULA: return "Está ouvindo esse estalo? A fibra secou. Segure o centro enquanto passo a ponta por baixo."
		REPOUSO: return "Uma noite sob o peso de madeira. Amanhã, termine a faixa na bancada da janela."
		TRANCAR: return "A trança já segura sozinha. Siga a fileira de losangos da bancada à esquerda."
		TROCAR: return "É assim que se prende um fardo no barco. Mostre a faixa a Kanto, do outro lado da ponte."
		CONVITE: return "Kanto precisa de uma faixa para os fardos do cais. Pergunte pela encomenda na Tinturaria."
		_:
			if s.minute<660: return "Separo os cestos pelo peso de manhã. "+pista(s)+"."
			if s.minute>=1020: return "Guardo os cestos antes do sereno. "+pista(s)+"."
			return "O vento aqui faz metade do trabalho. "+pista(s)+"."

static func convite(s:Object,id:String)->String:
	if id=="bako" and fase(s)==AULA: return "Entregar junco e aprender"
	if id=="kanto":
		if fase(s)==CONVITE: return "Aceitar pedido de faixa"
		if fase(s)==TROCAR: return "Trocar faixa por 3 adubos"
	return ""

static func conversar(s:Object,id:String,etapa:int,dia:int)->String:
	if s.day!=dia or etapa!=fase(s) or convite(s,id)=="" or s.contexto().tipo!="falar_"+id or not s.lay.sala_aberta(s.loc,s.minute):
		return "Aproxime-se de novo."
	var st:Dictionary=s.prog.stats
	match etapa:
		CONVITE:
			st[MARCOS[0]]=dia
			return "Quero uma faixa para os fardos. Cruze a ponte e siga ao sul até o juncal. Dou três adubos por ela."
		AULA:
			st[MARCOS[4]]=dia
			return "Esquerda sobre o meio. Direita por baixo. Fizemos a primeira trama! Termine amanhã na bancada."
		TROCAR:
			if not s._receber("adubo",3): return "Guarde a faixa. Abra espaço para três adubos antes da troca."
			for chave in MARCOS: st.erase(chave)
			st[ULTIMA]=dia
			st[TOTAL]=int(st.get(TOTAL,0))+1
			return "O nó não escorrega! Aqui estão três adubos para sua terra. Amanhã chega outro barco."
	return ""

static func contexto(s:Object,c:Vector2i)->Dictionary:
	if s.tool_name()!="mao": return {}
	var f:=fase(s)
	var acao:=""
	if s.loc=="fazenda" and c==JUNCO:
		if f==CORTAR: acao="Colher junco maduro"
	elif s.loc=="secagem" and (c.y==6 and c.x>=8 and c.x<=12 or c.y==4 and c.x in [1,2,3]):
		if c.y==6 and f==PENDURAR: acao="Pendurar hastes úmidas"
		if c.y==6 and f==RETIRAR: acao="Retirar fibra seca"
	elif s.loc=="trancado":
		if c.y==6 and absf(c.x*16+8-s.bako.pos.x)<=13:
			return {"tipo":"falar_bako","ok":true,"rotulo":"Conversar com Bako"}
		if not (c.y==6 and c.x>=1 and c.x<=5): return {}
		if f==TRANCAR: acao="Terminar a faixa"
	else: return {}
	if acao=="":
		return {"tipo":"bilhete_kanto","ok":true,"rotulo":pista(s),"texto":pista(s)+". Veja o Diário."}
	return {"tipo":"fibras","ok":true,"rotulo":acao,"dia":s.day,"etapa":f,"alvo":c,"local":s.loc}

static func usar(s:Object,ctx:Dictionary)->Dictionary:
	var erro:={"tipo":"fibras","ok":false,"motivo":"nada_aqui"}
	if ctx.get("tipo")!="fibras" or ctx!=s.contexto() or not s._pe_livre(s.pos): return erro
	if s.loc!="fazenda" and not s.lay.sala_aberta(s.loc,s.minute): return erro
	var chave:int={CORTAR:1,PENDURAR:2,RETIRAR:3,TRANCAR:5}[ctx.etapa]
	s.prog.stats[MARCOS[chave]]=s.day
	if OS.has_feature("android") and OS.is_debug_build() and ctx.etapa==RETIRAR:
		print("ILHA_VIVA_FIBRAS secagem retirada")
	return {"tipo":"fibras","ok":true,"msg":pista(s)}

static func validar(st:Dictionary,dia:int)->bool:
	var ultima:=int(st.get(ULTIMA,0))
	if st.has(TOTAL)!=st.has(ULTIMA): return false
	if st.has(ULTIMA) and (st[TOTAL]<1 or 3*st[TOTAL]>ultima or ultima>dia): return false
	var anterior:=ultima
	var lacuna:=false
	for i in MARCOS.size():
		if not st.has(MARCOS[i]):
			lacuna=true
			continue
		var data:=int(st[MARCOS[i]])
		if lacuna or data>dia or data<anterior or (i in [0,3,5] and data==anterior): return false
		anterior=data
	return true
