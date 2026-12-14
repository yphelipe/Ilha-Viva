extends RefCounted
## A encomenda pertence à oficina até a troca. Só flor e sementes vão na mochila.
const INICIO := "tinta_semeadura"
const PASSO := "tinta_passo"
const ENTREGA := "tinta_entrega"
const DICAS := ["Canteiro à esquerda · traga 1 flor", "Canteiro · corte amanhã", "Canteiro · colher pétalas",
	"Cuba · preparar o banho", "Tear · tramar a faixa", "Vitrine · trocar por sementes", "Nova muda amanhã"]

static func fase(s:Object) -> int:
	var st:Dictionary=s.prog.stats
	if not st.has(INICIO): return 6 if st.get(ENTREGA)==s.day else 0
	if st[PASSO]==1 and st[INICIO]<s.day: return 2
	return int(st[PASSO])

static func pista(s:Object) -> String:
	return DICAS[fase(s)]

static func bilhete(s:Object) -> String:
	return "Kanto · Deixei a receita na secagem, à direita. "+pista(s)+"."

static func fala(s:Object) -> String:
	return [
		"Amarro os feixes do cais com faixas de flores. Tem uma flor para o canteiro?",
		"Plantei assim com minha avó. Espere uma noite e corte as pétalas ao amanhecer.",
		"Já viu o canteiro? Corte as pétalas antes que o vento leve a cor.",
		"Leve as pétalas à cuba. A água parece escura, mas o fio sai claro.",
		"Agora é sua vez no tear. Deixe uma beirada firme para o nó.",
		"Uma faixa pronta! Na vitrine, junto ao tear, deixei duas sementes em troca.",
		"A faixa vai no primeiro barco. Amanhã podemos começar outra."
	][fase(s)]

static func contexto(s:Object,c:Vector2i) -> Dictionary:
	var vazio:={"tipo":"nada","ok":false,"rotulo":""}
	if s.tool_name()!="mao": return vazio
	if c.y==6 and c.x in [14,15,16,17] and absf(s.kanto.pos.x-(c.x*16+8))<=13:
		return {"tipo":"falar_kanto","ok":true,"rotulo":"Conversar com Kanto"}
	if c.y==4 and c.x in [14,15,16,17]:
		return {"tipo":"bilhete_kanto","ok":true,"rotulo":"Ler receita do varal",
			"texto":"Flor no dia anterior. Pétalas na cuba, fios no tear e faixa na vitrine. "+pista(s)+"."}
	if not ((c.y==7 and c.x in [1,2,3,4,9,10,11,12]) or (c.y==5 and c.x in [5,6])): return vazio
	var f:=fase(s)
	var posto:=0 if c.x<=4 else 3 if c.x<=6 else 4 if c.x<=11 else 5
	if not s.lay.sala_aberta(s.loc,s.minute):
		return {"tipo":"nada","ok":false,"rotulo":"Fechada · 6 às 22h"}
	if posto!=([0,0,0,3,4,5,0][f]) or f in [1,6]:
		return {"tipo":"bilhete_kanto","ok":true,"rotulo":"Bilhete de Kanto","texto":bilhete(s)}
	return {"tipo":"tinturaria","ok":true,"dia":s.day,"alvo":c,"etapa":f,
		"rotulo":{0:"Semear com 1 flor",2:"Colher pétalas",3:"Tingir os fios",4:"Tecer faixa de amarra",5:"Faixa por 2 sementes de nabo"}[f]}

static func usar(s:Object,ctx:Dictionary) -> Dictionary:
	if s.loc!="tinturaria" or ctx.get("tipo")!="tinturaria" or ctx!=s.contexto() or not s._pe_livre(s.pos):
		return {"tipo":"tinturaria","ok":false,"motivo":"nada_aqui"}
	var st:Dictionary=s.prog.stats
	match ctx.etapa:
		0:
			if not s._gastar("flor"): return {"tipo":"tinturaria","ok":false,"motivo":"sem_flor"}
			st[INICIO]=s.day
			st[PASSO]=1
		5:
			if not s._receber("semente_nabo",2):
				return {"tipo":"tinturaria","ok":false,"motivo":"limite_quantidade"}
			st.erase(INICIO)
			st.erase(PASSO)
			st[ENTREGA]=s.day
			if OS.has_feature("android") and OS.is_debug_build(): print("ILHA_VIVA_TINTURA +2 sementes")
		_: st[PASSO]=ctx.etapa+1
	return {"tipo":"tinturaria","ok":true,"msg":("+2 sementes · " if ctx.etapa==5 else "")+pista(s)}

static func validar(st:Dictionary,dia:int) -> bool:
	if st.has(ENTREGA) and (st[ENTREGA]<2 or st[ENTREGA]>dia): return false
	if not st.has(INICIO): return not st.has(PASSO)
	return st[INICIO]>st.get(ENTREGA,0) and st[INICIO]<=dia and int(st.get(PASSO,0)) in [1,3,4,5] and (st[PASSO]==1 or st[INICIO]<dia)
